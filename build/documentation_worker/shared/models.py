"""Core data models for PR Documentation Generator."""

import json
from dataclasses import dataclass, asdict
from typing import List, Dict, Optional, Any
from datetime import datetime


@dataclass
class PRPayload:
    """Data extracted from GitHub webhook."""
    repo_owner: str
    repo_name: str
    repo_url: str
    pr_number: int
    pr_title: str
    pr_description: str
    branch_name: str
    commit_sha: str
    modified_files: List[str]
    
    def to_sqs_message(self) -> str:
        """Serialize to JSON for SQS."""
        return json.dumps(asdict(self))
    
    @classmethod
    def from_sqs_message(cls, message: str) -> 'PRPayload':
        """Deserialize from SQS message."""
        return cls(**json.loads(message))


@dataclass
class CodeChunk:
    """A segment of code with metadata."""
    file_path: str
    content: str
    start_line: int
    end_line: int
    token_count: int
    chunk_index: int  # 0-based index if file is split
    total_chunks: int  # Total number of chunks for this file


@dataclass
class ChangesSummary:
    """Summary statistics of code changes."""
    total_files: int
    total_lines_added: int
    total_lines_deleted: int
    file_paths: List[str]


@dataclass
class AnalysisResult:
    """Complete analysis of PR changes."""
    file_diffs: Dict[str, str]  # file_path -> diff content
    code_chunks: List[CodeChunk]
    summary: ChangesSummary


@dataclass
class DocumentationResult:
    """Result of documentation generation."""
    success: bool
    documentation_content: str
    file_path: str  # docs/pr-{PR_NUMBER}.md
    commit_sha: Optional[str]
    error_message: Optional[str]
    processing_duration_seconds: float


@dataclass
class LogEntry:
    """Structured log format for CloudWatch."""
    timestamp: str  # ISO 8601
    level: str  # INFO, WARNING, ERROR
    component: str  # webhook_handler, documentation_worker, github_client, etc.
    pr_number: Optional[int]
    correlation_id: str  # UUID for tracing
    message: str
    context: Dict[str, Any]  # Additional context data
    
    def to_json(self) -> str:
        """Serialize to JSON for CloudWatch."""
        return json.dumps(asdict(self))
