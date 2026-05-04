"""Bedrock client for generating documentation via AWS Bedrock (Claude).

This module provides a client for interacting with AWS Bedrock to generate
technical documentation using Anthropic Claude models.

**Validates: Requirements 7.1, 7.2, 7.3, 7.4, 7.5, 7.6**
"""

import json
import time
import boto3
from typing import Optional
from botocore.exceptions import ClientError


class BedrockError(Exception):
    """Exception raised for Bedrock API errors."""
    pass


class BedrockClient:
    """Client for AWS Bedrock API with retry logic and error handling."""
    
    # Retry configuration
    MAX_RETRIES = 3
    RETRY_DELAYS = [2, 4, 8]  # Exponential backoff in seconds
    TIMEOUT_SECONDS = 120
    
    # Model configuration
    MAX_TOKENS = 4096
    TEMPERATURE = 0.3
    
    def __init__(
        self,
        model_id: str = "anthropic.claude-3-sonnet-20240229-v1:0",
        region: str = "us-east-1"
    ):
        """
        Initialize Bedrock client.
        
        Args:
            model_id: Anthropic Claude model ID (sonnet or haiku)
            region: AWS region for Bedrock service
        """
        self.model_id = model_id
        self.region = region
        self.client = boto3.client(
            "bedrock-runtime",
            region_name=region,
            config=boto3.session.Config(
                read_timeout=self.TIMEOUT_SECONDS,
                connect_timeout=10
            )
        )
    
    def generate_documentation(
        self,
        system_prompt: str,
        user_prompt: str
    ) -> str:
        """
        Generate documentation using AWS Bedrock.
        
        Args:
            system_prompt: System role definition
            user_prompt: User request with code context
            
        Returns:
            str: Generated documentation in Markdown format
            
        Raises:
            BedrockError: After all retries exhausted or non-retryable error
        """
        # Construct request payload based on model type
        if self.model_id.startswith('amazon.nova') or self.model_id.startswith('eu.amazon.nova'):
            # Amazon Nova models use the Converse API format
            payload = {
                "schemaVersion": "messages-v1",
                "messages": [
                    {
                        "role": "user",
                        "content": [
                            {
                                "text": f"{system_prompt}\n\n{user_prompt}"
                            }
                        ]
                    }
                ],
                "inferenceConfig": {
                    "maxTokens": self.MAX_TOKENS,
                    "temperature": self.TEMPERATURE
                }
            }
        else:
            # Anthropic Claude models use the Messages API format
            payload = {
                "anthropic_version": "bedrock-2023-05-31",
                "max_tokens": self.MAX_TOKENS,
                "temperature": self.TEMPERATURE,
                "system": system_prompt,
                "messages": [
                    {
                        "role": "user",
                        "content": user_prompt
                    }
                ]
            }
        
        # Invoke with retry logic
        response = self._invoke_with_retry(payload)
        
        # Parse response to extract generated text
        return self._parse_response(response)
    
    def _invoke_with_retry(self, payload: dict, max_retries: int = MAX_RETRIES) -> dict:
        """
        Invoke Bedrock API with exponential backoff retry logic.
        
        Retries on throttling errors with delays: 2s, 4s, 8s
        
        Args:
            payload: Request payload for Bedrock API
            max_retries: Maximum number of retry attempts (default: 3)
            
        Returns:
            dict: Bedrock API response
            
        Raises:
            BedrockError: After max retries or non-retryable error
        """
        last_error = None
        
        for attempt in range(max_retries):
            try:
                # Convert payload to JSON
                body = json.dumps(payload)
                
                # Invoke Bedrock model
                response = self.client.invoke_model(
                    modelId=self.model_id,
                    body=body,
                    contentType="application/json",
                    accept="application/json"
                )
                
                # Parse response body
                response_body = json.loads(response['body'].read())
                
                return response_body
                
            except ClientError as e:
                error_code = e.response.get('Error', {}).get('Code', '')
                request_id = e.response.get('ResponseMetadata', {}).get('RequestId', 'unknown')
                
                # Check if error is throttling-related
                if error_code in ['ThrottlingException', 'TooManyRequestsException', 'ServiceQuotaExceededException']:
                    last_error = e
                    
                    # If we have retries left, wait and retry
                    if attempt < max_retries - 1:
                        # Use exponential backoff, capping at last delay if we exceed the list
                        delay_index = min(attempt, len(self.RETRY_DELAYS) - 1)
                        delay = self.RETRY_DELAYS[delay_index]
                        time.sleep(delay)
                        continue
                    else:
                        # Max retries exhausted
                        raise BedrockError(
                            f"Bedrock API throttled after {max_retries} retries. "
                            f"Request ID: {request_id}"
                        ) from e
                else:
                    # Non-retryable error
                    raise BedrockError(
                        f"Bedrock API error: {error_code}. "
                        f"Request ID: {request_id}. "
                        f"Message: {str(e)}"
                    ) from e
                    
            except Exception as e:
                # Unexpected error
                raise BedrockError(
                    f"Unexpected error invoking Bedrock: {str(e)}"
                ) from e
        
        # Should not reach here, but just in case
        if last_error:
            raise BedrockError(
                f"Bedrock API failed after {max_retries} retries"
            ) from last_error
        else:
            raise BedrockError("Bedrock API invocation failed")
    
    def _parse_response(self, response_body: dict) -> str:
        """
        Parse Bedrock response to extract generated text.
        
        Args:
            response_body: Bedrock API response body
            
        Returns:
            str: Extracted text content
            
        Raises:
            BedrockError: If response format is invalid
        """
        try:
            # Check if this is a Nova model response (has 'output' field)
            if 'output' in response_body:
                # Amazon Nova response format: {"output": {"message": {"content": [{"text": "..."}]}}}
                output = response_body.get('output', {})
                message = output.get('message', {})
                content_blocks = message.get('content', [])
                
                if not content_blocks:
                    raise BedrockError("No content in Bedrock Nova response")
                
                # Concatenate all text blocks
                text_parts = []
                for block in content_blocks:
                    if 'text' in block:
                        text_parts.append(block['text'])
                
                if not text_parts:
                    raise BedrockError("No text content in Bedrock Nova response")
                
                return ''.join(text_parts)
            else:
                # Anthropic Claude response format: {"content": [{"type": "text", "text": "..."}]}
                content_blocks = response_body.get('content', [])
                
                if not content_blocks:
                    raise BedrockError("No content in Bedrock response")
                
                # Concatenate all text blocks
                text_parts = []
                for block in content_blocks:
                    if block.get('type') == 'text':
                        text_parts.append(block.get('text', ''))
                
                if not text_parts:
                    raise BedrockError("No text content in Bedrock response")
                
                return ''.join(text_parts)
            
        except (KeyError, TypeError) as e:
            raise BedrockError(
                f"Failed to parse Bedrock response: {str(e)}"
            ) from e
