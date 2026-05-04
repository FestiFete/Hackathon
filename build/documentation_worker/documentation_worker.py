"""Documentation Worker Lambda entry point.

This Lambda function processes SQS messages containing PR information,
generates technical documentation via AWS Bedrock, and commits the result
to the GitHub repository.

**Validates: Requirements 2.4, 2.5, 3.2, 3.5**
"""

import json
import os
import sys
import boto3
from typing import Dict, Any

# Add shared modules to path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'shared'))

from shared.models import PRPayload, DocumentationResult
from shared.logger import StructuredLogger

# Import local modules
from orchestrator import DocumentationOrchestrator


# Initialize logger
logger = StructuredLogger("documentation_worker")


def lambda_handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    Lambda entry point for documentation worker.
    
    Processes SQS messages containing PR payloads, generates documentation,
    and deletes messages on success.
    
    Args:
        event: SQS event containing PR payload messages
        context: Lambda execution context
        
    Returns:
        dict: Processing result with success/failure status
        
    **Validates: Requirements 2.4, 2.5, 3.2, 3.5**
    """
    correlation_id = logger._generate_correlation_id()
    
    logger.info(
        "Documentation worker invoked",
        correlation_id=correlation_id,
        record_count=len(event.get('Records', []))
    )
    
    # Get environment variables
    github_secret_arn = os.environ.get('GITHUB_SECRET_ARN')
    bedrock_model_id = os.environ.get('BEDROCK_MODEL_ID', 'anthropic.claude-3-sonnet-20240229-v1:0')
    bedrock_region = os.environ.get('BEDROCK_REGION', 'us-east-1')
    
    if not github_secret_arn:
        logger.error(
            "GITHUB_SECRET_ARN environment variable not set",
            correlation_id=correlation_id
        )
        raise ValueError("GITHUB_SECRET_ARN environment variable is required")
    
    # Retrieve GitHub token from Secrets Manager
    try:
        github_token = get_github_token(github_secret_arn, correlation_id)
    except Exception as e:
        logger.error(
            f"Failed to retrieve GitHub token: {str(e)}",
            correlation_id=correlation_id,
            error=str(e)
        )
        # Don't retry - this is a configuration error
        raise
    
    # Initialize orchestrator
    orchestrator = DocumentationOrchestrator(
        github_token=github_token,
        bedrock_model_id=bedrock_model_id,
        bedrock_region=bedrock_region
    )
    
    # Initialize SQS client for message deletion
    sqs_client = boto3.client('sqs')
    
    # Process each record
    results = []
    for record in event.get('Records', []):
        try:
            # Parse SQS message
            message_body = record['body']
            receipt_handle = record['receiptHandle']
            
            logger.info(
                "Processing SQS message",
                correlation_id=correlation_id,
                message_id=record.get('messageId')
            )
            
            # Deserialize PR payload
            pr_payload = PRPayload.from_sqs_message(message_body)
            
            logger.info(
                f"Processing PR #{pr_payload.pr_number}",
                pr_number=pr_payload.pr_number,
                correlation_id=correlation_id,
                repo=f"{pr_payload.repo_owner}/{pr_payload.repo_name}",
                commit_sha=pr_payload.commit_sha
            )
            
            # Process the PR
            result = orchestrator.process_pr(pr_payload)
            
            if result.success:
                # Delete message from queue on success
                queue_url = get_queue_url_from_event_source_arn(record['eventSourceARN'])
                
                try:
                    sqs_client.delete_message(
                        QueueUrl=queue_url,
                        ReceiptHandle=receipt_handle
                    )
                    
                    logger.info(
                        f"Successfully processed and deleted message for PR #{pr_payload.pr_number}",
                        pr_number=pr_payload.pr_number,
                        correlation_id=correlation_id,
                        commit_sha=result.commit_sha,
                        file_path=result.file_path,
                        duration_seconds=result.processing_duration_seconds
                    )
                except Exception as e:
                    logger.error(
                        f"Failed to delete SQS message: {str(e)}",
                        pr_number=pr_payload.pr_number,
                        correlation_id=correlation_id,
                        error=str(e)
                    )
                    # Don't fail the entire process if deletion fails
                    # The message will be reprocessed, but idempotence will handle it
            else:
                # Processing failed - log error and let SQS retry
                logger.error(
                    f"Failed to process PR #{pr_payload.pr_number}: {result.error_message}",
                    pr_number=pr_payload.pr_number,
                    correlation_id=correlation_id,
                    error=result.error_message
                )
                # Don't delete message - let it retry
            
            results.append({
                'pr_number': pr_payload.pr_number,
                'success': result.success,
                'error_message': result.error_message
            })
            
        except Exception as e:
            logger.error(
                f"Unexpected error processing SQS record: {str(e)}",
                correlation_id=correlation_id,
                error=str(e),
                error_type=type(e).__name__
            )
            # Don't delete message - let it retry
            results.append({
                'success': False,
                'error_message': str(e)
            })
    
    # Return summary
    success_count = sum(1 for r in results if r.get('success'))
    failure_count = len(results) - success_count
    
    logger.info(
        f"Batch processing complete: {success_count} succeeded, {failure_count} failed",
        correlation_id=correlation_id,
        success_count=success_count,
        failure_count=failure_count
    )
    
    return {
        'statusCode': 200 if failure_count == 0 else 207,  # 207 = Multi-Status
        'body': json.dumps({
            'processed': len(results),
            'succeeded': success_count,
            'failed': failure_count,
            'results': results
        })
    }


def get_github_token(secret_arn: str, correlation_id: str) -> str:
    """
    Retrieve GitHub token from AWS Secrets Manager.
    
    Args:
        secret_arn: ARN of the secret in Secrets Manager
        correlation_id: Correlation ID for logging
        
    Returns:
        GitHub token as string
        
    Raises:
        Exception: If retrieval fails
        
    **Validates: Requirements 3.2**
    """
    logger.info(
        "Retrieving GitHub token from Secrets Manager",
        correlation_id=correlation_id,
        secret_arn=secret_arn
    )
    
    secrets_client = boto3.client('secretsmanager')
    
    try:
        response = secrets_client.get_secret_value(SecretId=secret_arn)
        
        # Secret can be either string or binary
        if 'SecretString' in response:
            secret = response['SecretString']
            # If it's JSON, parse it
            try:
                secret_dict = json.loads(secret)
                # Assume the token is under 'token' key
                token = secret_dict.get('token', secret)
            except json.JSONDecodeError:
                # Not JSON, use as-is
                token = secret
        else:
            # Binary secret
            token = response['SecretBinary'].decode('utf-8')
        
        logger.info(
            "Successfully retrieved GitHub token",
            correlation_id=correlation_id
        )
        
        return token
        
    except Exception as e:
        logger.error(
            f"Failed to retrieve secret: {str(e)}",
            correlation_id=correlation_id,
            error=str(e),
            secret_arn=secret_arn
        )
        raise


def get_queue_url_from_event_source_arn(event_source_arn: str) -> str:
    """
    Extract SQS queue URL from event source ARN.
    
    Args:
        event_source_arn: ARN like arn:aws:sqs:region:account:queue-name
        
    Returns:
        Queue URL like https://sqs.region.amazonaws.com/account/queue-name
    """
    # Parse ARN: arn:aws:sqs:region:account-id:queue-name
    parts = event_source_arn.split(':')
    if len(parts) < 6:
        raise ValueError(f"Invalid event source ARN: {event_source_arn}")
    
    region = parts[3]
    account_id = parts[4]
    queue_name = parts[5]
    
    queue_url = f"https://sqs.{region}.amazonaws.com/{account_id}/{queue_name}"
    
    return queue_url
