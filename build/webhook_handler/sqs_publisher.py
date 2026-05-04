"""SQS message publisher for PR payloads."""

import boto3
import json
from typing import Optional
import sys
import os

# Add parent directory to path for imports
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))

from shared.models import PRPayload
from shared.logger import StructuredLogger


class SQSPublisher:
    """Publishes PR payloads to SQS FIFO queue."""
    
    def __init__(self, queue_url: Optional[str] = None):
        """
        Initialize SQS publisher.
        
        Args:
            queue_url: SQS queue URL (if None, will use environment variable)
        """
        self.queue_url = queue_url or os.environ.get("QUEUE_URL")
        self.sqs_client = boto3.client('sqs')
        self.logger = StructuredLogger("sqs_publisher")
        
        if not self.queue_url:
            self.logger.error("QUEUE_URL not configured")
            raise ValueError("QUEUE_URL must be provided or set in environment")
    
    def send_message(self, payload: PRPayload, correlation_id: Optional[str] = None) -> str:
        """
        Send PRPayload to SQS FIFO queue.
        
        Args:
            payload: PRPayload to send
            correlation_id: Optional correlation ID for tracing
            
        Returns:
            Message ID from SQS
            
        Raises:
            Exception: If SQS send fails
        """
        try:
            # Serialize payload to JSON
            message_body = payload.to_sqs_message()
            
            # Use repository as message group ID for FIFO ordering
            # This ensures PRs from the same repo are processed in order
            message_group_id = f"{payload.repo_owner}/{payload.repo_name}"
            
            # Use commit SHA as deduplication ID to prevent duplicate processing
            deduplication_id = payload.commit_sha
            
            self.logger.info(
                "Sending message to SQS",
                pr_number=payload.pr_number,
                correlation_id=correlation_id,
                queue_url=self.queue_url,
                message_group_id=message_group_id
            )
            
            # Send message to SQS
            response = self.sqs_client.send_message(
                QueueUrl=self.queue_url,
                MessageBody=message_body,
                MessageGroupId=message_group_id,
                MessageDeduplicationId=deduplication_id,
                MessageAttributes={
                    'pr_number': {
                        'StringValue': str(payload.pr_number),
                        'DataType': 'Number'
                    },
                    'repo': {
                        'StringValue': f"{payload.repo_owner}/{payload.repo_name}",
                        'DataType': 'String'
                    },
                    'commit_sha': {
                        'StringValue': payload.commit_sha,
                        'DataType': 'String'
                    }
                }
            )
            
            message_id = response.get('MessageId', '')
            
            self.logger.info(
                "Successfully sent message to SQS",
                pr_number=payload.pr_number,
                correlation_id=correlation_id,
                message_id=message_id
            )
            
            return message_id
            
        except Exception as e:
            self.logger.error(
                "Failed to send message to SQS",
                pr_number=payload.pr_number,
                correlation_id=correlation_id,
                error=str(e),
                error_type=type(e).__name__
            )
            raise
