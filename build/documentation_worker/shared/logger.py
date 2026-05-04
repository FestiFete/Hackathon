"""Structured logger utility with JSON formatting and token sanitization."""

import json
import logging
import re
from datetime import datetime, timezone
from uuid import uuid4
from typing import Optional, Dict, Any


class StructuredLogger:
    """Logger that outputs structured JSON logs with security sanitization."""
    
    # Patterns to detect and sanitize GitHub tokens
    TOKEN_PATTERNS = [
        r'ghp_[a-zA-Z0-9]{36}',  # GitHub Personal Access Token
        r'gho_[a-zA-Z0-9]{36}',  # GitHub OAuth Token
        r'ghu_[a-zA-Z0-9]{36}',  # GitHub User-to-Server Token
        r'ghs_[a-zA-Z0-9]{36}',  # GitHub Server-to-Server Token
        r'ghr_[a-zA-Z0-9]{36}',  # GitHub Refresh Token
        r'github_pat_[a-zA-Z0-9_]{82}',  # GitHub Fine-grained PAT
        r'Bearer\s+[a-zA-Z0-9\-._~+/]+=*',  # Bearer tokens
        r'token["\s:=]+[a-zA-Z0-9\-._~+/]+',  # Generic token patterns
    ]
    
    def __init__(self, component: str):
        """
        Initialize structured logger.
        
        Args:
            component: Name of the component (e.g., 'webhook_handler', 'documentation_worker')
        """
        self.component = component
        self.logger = logging.getLogger(component)
        self.logger.setLevel(logging.INFO)
        
        # Ensure we have a handler
        if not self.logger.handlers:
            handler = logging.StreamHandler()
            handler.setFormatter(logging.Formatter('%(message)s'))
            self.logger.addHandler(handler)
    
    def _sanitize_sensitive_data(self, data: Any) -> Any:
        """
        Recursively sanitize sensitive data (GitHub tokens) from logs.
        
        Args:
            data: Data to sanitize (can be str, dict, list, or other types)
            
        Returns:
            Sanitized data with tokens replaced by [REDACTED]
        """
        if isinstance(data, str):
            # Replace all token patterns with [REDACTED]
            sanitized = data
            for pattern in self.TOKEN_PATTERNS:
                sanitized = re.sub(pattern, '[REDACTED]', sanitized, flags=re.IGNORECASE)
            return sanitized
        elif isinstance(data, dict):
            return {k: self._sanitize_sensitive_data(v) for k, v in data.items()}
        elif isinstance(data, list):
            return [self._sanitize_sensitive_data(item) for item in data]
        else:
            return data
    
    def _generate_correlation_id(self) -> str:
        """Generate a unique correlation ID for request tracing."""
        return str(uuid4())
    
    def log(
        self,
        level: str,
        message: str,
        pr_number: Optional[int] = None,
        correlation_id: Optional[str] = None,
        **context
    ) -> None:
        """
        Log a structured message with JSON formatting.
        
        Args:
            level: Log level (INFO, WARNING, ERROR)
            message: Log message
            pr_number: Optional PR number for context
            correlation_id: Optional correlation ID (generated if not provided)
            **context: Additional context data
        """
        # Generate correlation ID if not provided
        if correlation_id is None:
            correlation_id = self._generate_correlation_id()
        
        # Sanitize message and context
        sanitized_message = self._sanitize_sensitive_data(message)
        sanitized_context = self._sanitize_sensitive_data(context)
        
        # Build log entry
        log_entry = {
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "level": level.upper(),
            "component": self.component,
            "correlation_id": correlation_id,
            "pr_number": pr_number,
            "message": sanitized_message,
            "context": sanitized_context
        }
        
        # Log as JSON
        log_json = json.dumps(log_entry)
        
        # Route to appropriate log level
        if level.upper() == "ERROR":
            self.logger.error(log_json)
        elif level.upper() == "WARNING":
            self.logger.warning(log_json)
        else:
            self.logger.info(log_json)
    
    def info(self, message: str, pr_number: Optional[int] = None, 
             correlation_id: Optional[str] = None, **context) -> None:
        """Log an INFO level message."""
        self.log("INFO", message, pr_number, correlation_id, **context)
    
    def warning(self, message: str, pr_number: Optional[int] = None,
                correlation_id: Optional[str] = None, **context) -> None:
        """Log a WARNING level message."""
        self.log("WARNING", message, pr_number, correlation_id, **context)
    
    def error(self, message: str, pr_number: Optional[int] = None,
              correlation_id: Optional[str] = None, **context) -> None:
        """Log an ERROR level message."""
        self.log("ERROR", message, pr_number, correlation_id, **context)
