"""Documentation orchestrator for coordinating the complete workflow.

This module orchestrates the entire documentation generation process:
idempotence check → clone → analyze → generate → commit → push

**Validates: Requirements 10.3, 10.4**
"""

import os
import shutil
import time
from typing import Optional
import sys

# Add shared modules to path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'shared'))

from shared.models import PRPayload, DocumentationResult
from shared.github_client import GitHubClient, GitHubError
from shared.bedrock_client import BedrockClient, BedrockError
from shared.repo_analyzer import RepoAnalyzer
from shared.logger import StructuredLogger
from shared.metrics_emitter import MetricsEmitter

# Import local modules
from prompt_builder import build_system_prompt, build_user_prompt
from chunking_strategy import PromptChunker
from documentation_formatter import DocumentationFormatter


class DocumentationOrchestrator:
    """Orchestrates the complete documentation generation workflow."""
    
    def __init__(
        self,
        github_token: str,
        bedrock_model_id: str = "anthropic.claude-3-sonnet-20240229-v1:0",
        bedrock_region: str = "us-east-1"
    ):
        """
        Initialize the orchestrator with required clients.
        
        Args:
            github_token: GitHub authentication token
            bedrock_model_id: AWS Bedrock model ID
            bedrock_region: AWS region for Bedrock
        """
        self.github_client = GitHubClient(github_token)
        self.bedrock_client = BedrockClient(bedrock_model_id, bedrock_region)
        self.repo_analyzer = RepoAnalyzer()
        self.prompt_chunker = PromptChunker()
        self.formatter = DocumentationFormatter()
        self.logger = StructuredLogger("documentation_orchestrator")
        self.metrics = MetricsEmitter(bedrock_region)
        self.bedrock_model_id = bedrock_model_id
    
    def process_pr(self, pr_payload: PRPayload) -> DocumentationResult:
        """
        Main orchestration method for processing a PR.
        
        Workflow:
        1. Check idempotence (doc already exists?)
        2. Clone repository
        3. Analyze code changes
        4. Generate documentation via Bedrock
        5. Format and validate documentation
        6. Commit and push to GitHub
        
        Args:
            pr_payload: PR information from webhook
            
        Returns:
            DocumentationResult with success status and details
            
        **Validates: Requirements 10.3, 10.4**
        """
        start_time = time.time()
        correlation_id = self.logger._generate_correlation_id()
        
        self.logger.info(
            f"Starting documentation generation for PR #{pr_payload.pr_number}",
            pr_number=pr_payload.pr_number,
            correlation_id=correlation_id,
            commit_sha=pr_payload.commit_sha
        )
        
        try:
            # Step 1: Check idempotence
            if self._check_idempotence(pr_payload, correlation_id):
                duration = time.time() - start_time
                self.logger.info(
                    f"Documentation already exists for PR #{pr_payload.pr_number}, skipping",
                    pr_number=pr_payload.pr_number,
                    correlation_id=correlation_id
                )
                return DocumentationResult(
                    success=True,
                    documentation_content="",
                    file_path=f"docs/pr-{pr_payload.pr_number}.md",
                    commit_sha=None,
                    error_message="Documentation already exists (idempotent skip)",
                    processing_duration_seconds=duration
                )
            
            # Step 2: Clone repository
            repo_path = self._clone_repository(pr_payload, correlation_id)
            
            try:
                # Step 3: Analyze code changes
                analysis_result = self._analyze_changes(pr_payload, repo_path, correlation_id)
                
                # Step 4: Generate documentation
                documentation_content = self._generate_documentation(
                    pr_payload,
                    analysis_result,
                    correlation_id
                )
                
                # Step 5: Format and validate
                formatted_content, is_valid, validation_msg = self.formatter.format_for_file_write(
                    documentation_content,
                    pr_payload.pr_number,
                    pr_payload.commit_sha
                )
                
                if not is_valid:
                    self.logger.error(
                        f"Documentation validation failed: {validation_msg}",
                        pr_number=pr_payload.pr_number,
                        correlation_id=correlation_id,
                        validation_error=validation_msg
                    )
                    # Continue anyway with formatted content
                
                if validation_msg:
                    self.logger.warning(
                        f"Documentation validation warning: {validation_msg}",
                        pr_number=pr_payload.pr_number,
                        correlation_id=correlation_id
                    )
                
                # Step 6: Write file and commit/push
                doc_file_path = f"docs/pr-{pr_payload.pr_number}.md"
                commit_sha = self._commit_and_push(
                    pr_payload,
                    repo_path,
                    doc_file_path,
                    formatted_content,
                    correlation_id
                )
                
                duration = time.time() - start_time
                
                self.logger.info(
                    f"Successfully generated documentation for PR #{pr_payload.pr_number}",
                    pr_number=pr_payload.pr_number,
                    correlation_id=correlation_id,
                    commit_sha=commit_sha,
                    file_path=doc_file_path,
                    duration_seconds=duration
                )
                
                # Emit metrics for successful documentation generation
                repository = f"{pr_payload.repo_owner}/{pr_payload.repo_name}"
                self.metrics.documentation_generated(repository, pr_payload.pr_number)
                self.metrics.processing_duration(duration, repository, pr_payload.pr_number)
                
                return DocumentationResult(
                    success=True,
                    documentation_content=formatted_content,
                    file_path=doc_file_path,
                    commit_sha=commit_sha,
                    error_message=None,
                    processing_duration_seconds=duration
                )
                
            finally:
                # Cleanup: Remove cloned repository
                self._cleanup_repository(repo_path, correlation_id)
        
        except Exception as e:
            duration = time.time() - start_time
            error_msg = str(e)
            
            self.logger.error(
                f"Failed to generate documentation for PR #{pr_payload.pr_number}: {error_msg}",
                pr_number=pr_payload.pr_number,
                correlation_id=correlation_id,
                error=error_msg,
                error_type=type(e).__name__
            )
            
            # Emit error metric
            self.metrics.error_count("documentation_worker", type(e).__name__)
            
            return DocumentationResult(
                success=False,
                documentation_content="",
                file_path=f"docs/pr-{pr_payload.pr_number}.md",
                commit_sha=None,
                error_message=error_msg,
                processing_duration_seconds=duration
            )
    
    def _check_idempotence(self, pr_payload: PRPayload, correlation_id: str) -> bool:
        """
        Check if documentation already exists for this commit.
        
        Args:
            pr_payload: PR information
            correlation_id: Correlation ID for logging
            
        Returns:
            True if documentation exists and should skip, False otherwise
            
        **Validates: Requirements 10.3, 10.4**
        """
        try:
            doc_file_path = f"docs/pr-{pr_payload.pr_number}.md"
            
            # Check if file exists
            file_exists = self.github_client.check_file_exists(
                pr_payload.repo_owner,
                pr_payload.repo_name,
                pr_payload.branch_name,
                doc_file_path
            )
            
            if not file_exists:
                self.logger.info(
                    "Documentation file does not exist, proceeding with generation",
                    pr_number=pr_payload.pr_number,
                    correlation_id=correlation_id
                )
                return False
            
            # File exists, check if it's for the same commit
            content = self.github_client.get_file_content(
                pr_payload.repo_owner,
                pr_payload.repo_name,
                pr_payload.branch_name,
                doc_file_path
            )
            
            # Extract commit SHA from content
            existing_commit_sha = self.github_client.extract_commit_sha_from_content(content)
            
            if existing_commit_sha == pr_payload.commit_sha:
                self.logger.info(
                    f"Documentation already exists for commit {pr_payload.commit_sha}",
                    pr_number=pr_payload.pr_number,
                    correlation_id=correlation_id,
                    commit_sha=pr_payload.commit_sha
                )
                return True
            else:
                self.logger.info(
                    f"Documentation exists but for different commit, regenerating",
                    pr_number=pr_payload.pr_number,
                    correlation_id=correlation_id,
                    existing_commit=existing_commit_sha,
                    new_commit=pr_payload.commit_sha
                )
                return False
        
        except Exception as e:
            self.logger.warning(
                f"Error checking idempotence: {str(e)}, proceeding with generation",
                pr_number=pr_payload.pr_number,
                correlation_id=correlation_id,
                error=str(e)
            )
            # If we can't check, proceed with generation
            return False
    
    def _clone_repository(self, pr_payload: PRPayload, correlation_id: str) -> str:
        """
        Clone the repository to /tmp.
        
        Args:
            pr_payload: PR information
            correlation_id: Correlation ID for logging
            
        Returns:
            Path to cloned repository
            
        Raises:
            GitHubError: If clone fails
        """
        repo_path = f"/tmp/repo-{pr_payload.pr_number}-{int(time.time())}"
        
        self.logger.info(
            f"Cloning repository to {repo_path}",
            pr_number=pr_payload.pr_number,
            correlation_id=correlation_id,
            repo_url=pr_payload.repo_url
        )
        
        self.github_client.clone_repository(
            pr_payload.repo_url,
            pr_payload.branch_name,
            pr_payload.commit_sha,
            repo_path
        )
        
        return repo_path
    
    def _analyze_changes(
        self,
        pr_payload: PRPayload,
        repo_path: str,
        correlation_id: str
    ):
        """
        Analyze code changes in the repository.
        
        Args:
            pr_payload: PR information
            repo_path: Path to cloned repository
            correlation_id: Correlation ID for logging
            
        Returns:
            AnalysisResult with diffs, chunks, and summary
        """
        self.logger.info(
            f"Analyzing changes for {len(pr_payload.modified_files)} files",
            pr_number=pr_payload.pr_number,
            correlation_id=correlation_id,
            file_count=len(pr_payload.modified_files)
        )
        
        analysis_result = self.repo_analyzer.analyze_changes(
            repo_path,
            pr_payload.modified_files
        )
        
        self.logger.info(
            f"Analysis complete: {analysis_result.summary.total_files} files analyzed",
            pr_number=pr_payload.pr_number,
            correlation_id=correlation_id,
            files_analyzed=analysis_result.summary.total_files,
            lines_added=analysis_result.summary.total_lines_added,
            lines_deleted=analysis_result.summary.total_lines_deleted
        )
        
        return analysis_result
    
    def _generate_documentation(
        self,
        pr_payload: PRPayload,
        analysis_result,
        correlation_id: str
    ) -> str:
        """
        Generate documentation using Bedrock.
        
        Args:
            pr_payload: PR information
            analysis_result: Analysis result
            correlation_id: Correlation ID for logging
            
        Returns:
            Generated documentation content
            
        Raises:
            BedrockError: If generation fails
        """
        self.logger.info(
            "Generating documentation via Bedrock",
            pr_number=pr_payload.pr_number,
            correlation_id=correlation_id
        )
        
        # Build prompts
        system_prompt = build_system_prompt()
        user_prompt = build_user_prompt(
            pr_payload.pr_title,
            pr_payload.pr_description,
            analysis_result
        )
        
        # Check if prompt needs chunking
        prompt_tokens = self.prompt_chunker.count_tokens(user_prompt)
        
        self.logger.info(
            f"User prompt size: {prompt_tokens} tokens",
            pr_number=pr_payload.pr_number,
            correlation_id=correlation_id,
            prompt_tokens=prompt_tokens
        )
        
        if prompt_tokens > self.prompt_chunker.MAX_PROMPT_TOKENS:
            # Need to chunk
            self.logger.info(
                "Prompt exceeds token limit, chunking required",
                pr_number=pr_payload.pr_number,
                correlation_id=correlation_id
            )
            
            chunks = self.prompt_chunker.chunk_prompt(
                pr_payload.pr_title,
                pr_payload.pr_description,
                analysis_result,
                user_prompt
            )
            
            self.logger.info(
                f"Split into {len(chunks)} chunks",
                pr_number=pr_payload.pr_number,
                correlation_id=correlation_id,
                chunk_count=len(chunks)
            )
            
            # Generate documentation for each chunk
            batch_results = []
            for i, (chunk_prompt, file_paths) in enumerate(chunks, 1):
                self.logger.info(
                    f"Processing chunk {i}/{len(chunks)}",
                    pr_number=pr_payload.pr_number,
                    correlation_id=correlation_id,
                    chunk_index=i,
                    files_in_chunk=len(file_paths)
                )
                
                # Time Bedrock call
                bedrock_start = time.time()
                result = self.bedrock_client.generate_documentation(
                    system_prompt,
                    chunk_prompt
                )
                bedrock_duration = time.time() - bedrock_start
                
                # Emit Bedrock call duration metric
                self.metrics.bedrock_call_duration(bedrock_duration, self.bedrock_model_id)
                
                batch_results.append(result)
            
            # Aggregate results
            documentation = self.prompt_chunker.aggregate_results(batch_results)
        else:
            # Single call - time it
            bedrock_start = time.time()
            documentation = self.bedrock_client.generate_documentation(
                system_prompt,
                user_prompt
            )
            bedrock_duration = time.time() - bedrock_start
            
            # Emit Bedrock call duration metric
            self.metrics.bedrock_call_duration(bedrock_duration, self.bedrock_model_id)
        
        self.logger.info(
            f"Documentation generated ({len(documentation)} characters)",
            pr_number=pr_payload.pr_number,
            correlation_id=correlation_id,
            doc_length=len(documentation)
        )
        
        return documentation
    
    def _commit_and_push(
        self,
        pr_payload: PRPayload,
        repo_path: str,
        doc_file_path: str,
        content: str,
        correlation_id: str
    ) -> str:
        """
        Write documentation file and commit/push to GitHub.
        
        Args:
            pr_payload: PR information
            repo_path: Path to cloned repository
            doc_file_path: Relative path for documentation file
            content: Documentation content
            correlation_id: Correlation ID for logging
            
        Returns:
            Commit SHA
            
        Raises:
            GitHubError: If commit/push fails
        """
        # Ensure docs directory exists
        docs_dir = os.path.join(repo_path, "docs")
        os.makedirs(docs_dir, exist_ok=True)
        
        # Write file
        full_file_path = os.path.join(repo_path, doc_file_path)
        with open(full_file_path, 'w', encoding='utf-8') as f:
            f.write(content)
        
        self.logger.info(
            f"Wrote documentation to {doc_file_path}",
            pr_number=pr_payload.pr_number,
            correlation_id=correlation_id,
            file_path=doc_file_path
        )
        
        # Commit and push
        commit_message = f"docs: Add automated technical documentation for PR #{pr_payload.pr_number}"
        
        commit_sha = self.github_client.commit_and_push(
            repo_path,
            doc_file_path,
            commit_message,
            pr_payload.branch_name,
            pr_payload.repo_url
        )
        
        self.logger.info(
            f"Successfully pushed documentation",
            pr_number=pr_payload.pr_number,
            correlation_id=correlation_id,
            commit_sha=commit_sha,
            file_path=doc_file_path
        )
        
        return commit_sha
    
    def _cleanup_repository(self, repo_path: str, correlation_id: str) -> None:
        """
        Clean up cloned repository.
        
        Args:
            repo_path: Path to repository to remove
            correlation_id: Correlation ID for logging
        """
        try:
            if os.path.exists(repo_path):
                shutil.rmtree(repo_path)
                self.logger.info(
                    f"Cleaned up repository at {repo_path}",
                    correlation_id=correlation_id
                )
        except Exception as e:
            self.logger.warning(
                f"Failed to cleanup repository: {str(e)}",
                correlation_id=correlation_id,
                error=str(e)
            )
