"""Lambda handler for GitHub webhook processing."""

import json
import os
import sys
from typing import Dict, Any
from uuid import uuid4

# Add parent directory to path for imports
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))

from shared.logger import StructuredLogger
from shared.metrics_emitter import MetricsEmitter
from shared.github_client import GitHubClient
from webhook_handler.webhook_validator import WebhookValidator
from webhook_handler.sqs_publisher import SQSPublisher


# Initialize components
logger = StructuredLogger("webhook_handler")
metrics = MetricsEmitter()

# Initialize validator without github_client (will be set per request)
validator = None


def get_webhook_secret() -> str:
    """
    Get GitHub webhook secret from AWS Secrets Manager.
    
    Returns:
        Webhook secret string
        
    Raises:
        ValueError: If secret not configured
    """
    secret_arn = os.environ.get("GITHUB_WEBHOOK_SECRET_ARN")
    if not secret_arn:
        logger.error("GITHUB_WEBHOOK_SECRET_ARN not configured")
        raise ValueError("GITHUB_WEBHOOK_SECRET_ARN must be set in environment")
    
    try:
        import boto3
        secrets_client = boto3.client('secretsmanager')
        response = secrets_client.get_secret_value(SecretId=secret_arn)
        return response['SecretString']
    except Exception as e:
        logger.error(f"Failed to retrieve webhook secret: {str(e)}")
        raise ValueError(f"Failed to retrieve webhook secret: {str(e)}")


def get_github_token() -> str:
    """
    Get GitHub token from AWS Secrets Manager.
    
    Returns:
        GitHub token string
        
    Raises:
        ValueError: If token not configured
    """
    secret_arn = os.environ.get("GITHUB_TOKEN_SECRET_ARN")
    if not secret_arn:
        logger.error("GITHUB_TOKEN_SECRET_ARN not configured")
        raise ValueError("GITHUB_TOKEN_SECRET_ARN must be set in environment")
    
    try:
        import boto3
        secrets_client = boto3.client('secretsmanager')
        response = secrets_client.get_secret_value(SecretId=secret_arn)
        return response['SecretString']
    except Exception as e:
        logger.error(f"Failed to retrieve GitHub token: {str(e)}")
        raise ValueError(f"Failed to retrieve GitHub token: {str(e)}")


def lambda_handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    Lambda handler for GitHub webhook processing.
    
    Validates webhook signature, extracts PR payload, and sends to SQS.
    
    Args:
        event: API Gateway event containing webhook payload and headers
        context: Lambda execution context
        
    Returns:
        API Gateway response with statusCode and body
    """
    # Generate correlation ID for request tracing
    correlation_id = str(uuid4())
    
    try:
        # Initialize GitHub client and validator
        try:
            github_token = get_github_token()
            github_client = GitHubClient(github_token)
            validator = WebhookValidator(github_client)
        except ValueError as e:
            logger.error("Configuration error", correlation_id=correlation_id, error=str(e))
            return {
                "statusCode": 500,
                "body": json.dumps({"error": "Internal configuration error"})
            }
        
        # Extract headers and body from API Gateway event
        headers = event.get("headers", {})
        body = event.get("body", "")
        
        # GitHub sends headers in lowercase
        github_event = headers.get("x-github-event") or headers.get("X-GitHub-Event")
        github_signature = headers.get("x-hub-signature-256") or headers.get("X-Hub-Signature-256")
        
        logger.info(
            "Received webhook",
            correlation_id=correlation_id,
            github_event=github_event,
            has_signature=bool(github_signature),
            body_length=len(body) if body else 0
        )
        
        # Emit webhook received metric
        action = None
        if github_event == "pull_request":
            try:
                webhook_data_temp = json.loads(body)
                action = webhook_data_temp.get("action")
            except:
                pass
        metrics.webhook_received(github_event or "unknown", action)
        
        # Validate required headers
        if not github_signature:
            logger.warning("Missing signature header", correlation_id=correlation_id)
            metrics.validation_failed("missing_signature")
            return {
                "statusCode": 401,
                "body": json.dumps({"error": "Missing X-Hub-Signature-256 header"})
            }
        
        # Get webhook secret
        try:
            webhook_secret = get_webhook_secret()
        except ValueError as e:
            logger.error("Configuration error", correlation_id=correlation_id, error=str(e))
            return {
                "statusCode": 500,
                "body": json.dumps({"error": "Internal configuration error"})
            }
        
        # Validate webhook signature
        if not validator.validate_signature(body, github_signature, webhook_secret):
            logger.warning(
                "Invalid webhook signature",
                correlation_id=correlation_id,
                github_event=github_event
            )
            metrics.validation_failed("invalid_signature")
            return {
                "statusCode": 401,
                "body": json.dumps({"error": "Invalid signature"})
            }
        
        # Parse webhook payload
        try:
            webhook_data = json.loads(body)
        except json.JSONDecodeError as e:
            logger.error("Invalid JSON payload", correlation_id=correlation_id, error=str(e))
            metrics.validation_failed("invalid_json")
            return {
                "statusCode": 400,
                "body": json.dumps({"error": "Invalid JSON payload"})
            }
        
        # Check if this is a pull_request event
        if github_event != "pull_request":
            logger.info(
                "Skipping non-pull_request event",
                correlation_id=correlation_id,
                github_event=github_event
            )
            return {
                "statusCode": 200,
                "body": json.dumps({"message": "Event type not supported, skipped"})
            }
        
        # Check if we should process this event (opened or synchronize action)
        if not validator.should_process_event(webhook_data):
            action = webhook_data.get("action", "unknown")
            logger.info(
                "Skipping pull_request event with unsupported action",
                correlation_id=correlation_id,
                action=action
            )
            return {
                "statusCode": 200,
                "body": json.dumps({"message": f"Action '{action}' not supported, skipped"})
            }
        
        # Extract PR payload
        pr_payload = validator.extract_pr_payload(webhook_data)
        if not pr_payload:
            logger.error("Failed to extract PR payload", correlation_id=correlation_id)
            metrics.validation_failed("invalid_pr_payload")
            return {
                "statusCode": 400,
                "body": json.dumps({"error": "Failed to extract PR payload"})
            }
        
        # Send to SQS
        try:
            publisher = SQSPublisher()
            message_id = publisher.send_message(pr_payload, correlation_id)
            
            logger.info(
                "Webhook processed successfully",
                correlation_id=correlation_id,
                pr_number=pr_payload.pr_number,
                message_id=message_id
            )
            
            return {
                "statusCode": 200,
                "body": json.dumps({
                    "message": "Webhook processed successfully",
                    "pr_number": pr_payload.pr_number,
                    "message_id": message_id
                })
            }
            
        except Exception as e:
            logger.error(
                "Failed to send message to SQS",
                correlation_id=correlation_id,
                pr_number=pr_payload.pr_number,
                error=str(e),
                error_type=type(e).__name__
            )
            return {
                "statusCode": 500,
                "body": json.dumps({"error": "Failed to queue message for processing"})
            }
    
    except Exception as e:
        logger.error(
            "Unexpected error in webhook handler",
            correlation_id=correlation_id,
            error=str(e),
            error_type=type(e).__name__
        )
        return {
            "statusCode": 500,
            "body": json.dumps({"error": "Internal server error"})
        }
