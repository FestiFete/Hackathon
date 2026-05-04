"""CloudWatch metrics emitter for monitoring system performance.

This module provides a centralized interface for emitting CloudWatch metrics
to track webhook processing, documentation generation, and error rates.

**Validates: Requirements 10.5**
"""

import boto3
from typing import Optional, Dict, Any
from datetime import datetime, timezone
import logging


class MetricsEmitter:
    """Emits CloudWatch metrics for system monitoring."""
    
    # Metric namespace
    NAMESPACE = "PRDocGenerator"
    
    # Metric names
    METRIC_WEBHOOK_RECEIVED = "WebhookReceived"
    METRIC_WEBHOOK_VALIDATION_FAILED = "WebhookValidationFailed"
    METRIC_DOCUMENTATION_GENERATED = "DocumentationGenerated"
    METRIC_PROCESSING_DURATION = "ProcessingDuration"
    METRIC_BEDROCK_CALL_DURATION = "BedrockCallDuration"
    METRIC_ERROR_COUNT = "ErrorCount"
    
    def __init__(self, region: str = "us-east-1"):
        """
        Initialize the metrics emitter.
        
        Args:
            region: AWS region for CloudWatch client
        """
        try:
            self.client = boto3.client('cloudwatch', region_name=region)
            self.logger = logging.getLogger(__name__)
        except Exception as e:
            # If CloudWatch is unavailable, log but don't fail
            self.client = None
            self.logger = logging.getLogger(__name__)
            self.logger.warning(f"Failed to initialize CloudWatch client: {e}")
    
    def emit_metric(
        self,
        metric_name: str,
        value: float,
        unit: str = "None",
        dimensions: Optional[Dict[str, str]] = None,
        timestamp: Optional[datetime] = None
    ) -> bool:
        """
        Emit a metric to CloudWatch.
        
        Args:
            metric_name: Name of the metric
            value: Metric value
            unit: CloudWatch unit (None, Count, Seconds, Milliseconds, Bytes, etc.)
            dimensions: Optional dimensions for the metric
            timestamp: Optional timestamp (defaults to current time)
            
        Returns:
            True if metric was emitted successfully, False otherwise
            
        **Validates: Requirements 10.5**
        """
        if self.client is None:
            self.logger.warning(f"CloudWatch client unavailable, skipping metric: {metric_name}")
            return False
        
        try:
            metric_data = {
                'MetricName': metric_name,
                'Value': value,
                'Unit': unit,
                'Timestamp': timestamp or datetime.now(timezone.utc)
            }
            
            if dimensions:
                metric_data['Dimensions'] = [
                    {'Name': key, 'Value': value}
                    for key, value in dimensions.items()
                ]
            
            self.client.put_metric_data(
                Namespace=self.NAMESPACE,
                MetricData=[metric_data]
            )
            
            self.logger.debug(f"Emitted metric: {metric_name}={value} {unit}")
            return True
            
        except Exception as e:
            # Don't fail the operation if metrics emission fails
            self.logger.warning(f"Failed to emit metric {metric_name}: {e}")
            return False
    
    def webhook_received(
        self,
        event_type: str,
        action: Optional[str] = None
    ) -> bool:
        """
        Emit metric for webhook received.
        
        Args:
            event_type: GitHub event type (e.g., "pull_request")
            action: GitHub action (e.g., "opened", "synchronize")
            
        Returns:
            True if metric was emitted successfully
            
        **Validates: Requirements 10.5**
        """
        dimensions = {'EventType': event_type}
        if action:
            dimensions['Action'] = action
        
        return self.emit_metric(
            self.METRIC_WEBHOOK_RECEIVED,
            value=1.0,
            unit='Count',
            dimensions=dimensions
        )
    
    def validation_failed(
        self,
        reason: str
    ) -> bool:
        """
        Emit metric for webhook validation failure.
        
        Args:
            reason: Reason for validation failure (e.g., "invalid_signature", "missing_header")
            
        Returns:
            True if metric was emitted successfully
            
        **Validates: Requirements 10.5**
        """
        return self.emit_metric(
            self.METRIC_WEBHOOK_VALIDATION_FAILED,
            value=1.0,
            unit='Count',
            dimensions={'Reason': reason}
        )
    
    def documentation_generated(
        self,
        repository: str,
        pr_number: int
    ) -> bool:
        """
        Emit metric for successful documentation generation.
        
        Args:
            repository: Repository name (e.g., "owner/repo")
            pr_number: Pull request number
            
        Returns:
            True if metric was emitted successfully
            
        **Validates: Requirements 10.5**
        """
        return self.emit_metric(
            self.METRIC_DOCUMENTATION_GENERATED,
            value=1.0,
            unit='Count',
            dimensions={
                'Repository': repository,
                'PRNumber': str(pr_number)
            }
        )
    
    def processing_duration(
        self,
        duration_seconds: float,
        repository: str,
        pr_number: int
    ) -> bool:
        """
        Emit metric for documentation processing duration.
        
        Args:
            duration_seconds: Processing duration in seconds
            repository: Repository name (e.g., "owner/repo")
            pr_number: Pull request number
            
        Returns:
            True if metric was emitted successfully
            
        **Validates: Requirements 10.5**
        """
        return self.emit_metric(
            self.METRIC_PROCESSING_DURATION,
            value=duration_seconds * 1000,  # Convert to milliseconds
            unit='Milliseconds',
            dimensions={
                'Repository': repository,
                'PRNumber': str(pr_number)
            }
        )
    
    def bedrock_call_duration(
        self,
        duration_seconds: float,
        model_id: str
    ) -> bool:
        """
        Emit metric for Bedrock API call duration.
        
        Args:
            duration_seconds: Call duration in seconds
            model_id: Bedrock model ID
            
        Returns:
            True if metric was emitted successfully
            
        **Validates: Requirements 10.5**
        """
        return self.emit_metric(
            self.METRIC_BEDROCK_CALL_DURATION,
            value=duration_seconds * 1000,  # Convert to milliseconds
            unit='Milliseconds',
            dimensions={'ModelId': model_id}
        )
    
    def error_count(
        self,
        component: str,
        error_type: str
    ) -> bool:
        """
        Emit metric for error occurrence.
        
        Args:
            component: Component where error occurred (e.g., "webhook_handler", "documentation_worker")
            error_type: Type of error (e.g., "GitHubError", "BedrockError")
            
        Returns:
            True if metric was emitted successfully
            
        **Validates: Requirements 10.5**
        """
        return self.emit_metric(
            self.METRIC_ERROR_COUNT,
            value=1.0,
            unit='Count',
            dimensions={
                'Component': component,
                'ErrorType': error_type
            }
        )
