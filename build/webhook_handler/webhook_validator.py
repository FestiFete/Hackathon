"""Webhook validation and payload extraction for GitHub webhooks."""

import hmac
import hashlib
import json
import re
from typing import Optional, Dict, Any
import sys
import os

# Add parent directory to path for imports
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))

from shared.models import PRPayload
from shared.logger import StructuredLogger


class WebhookValidator:
    """Validates GitHub webhook signatures and extracts PR payloads."""
    
    def __init__(self, github_client=None):
        """
        Initialize webhook validator.
        
        Args:
            github_client: Optional GitHubClient instance for fetching commit details
        """
        self.logger = StructuredLogger("webhook_validator")
        self.github_client = github_client
    
    def validate_signature(self, payload: str, signature: str, secret: str) -> bool:
        """
        Validate GitHub webhook signature using HMAC-SHA256.
        
        Args:
            payload: Raw webhook payload as string
            signature: GitHub signature from X-Hub-Signature-256 header
            secret: GitHub webhook secret
            
        Returns:
            True if signature is valid, False otherwise
        """
        if not signature or not signature.startswith("sha256="):
            self.logger.warning("Invalid signature format", signature_prefix=signature[:10] if signature else None)
            return False
        
        # Extract the hash from the signature
        expected_signature = signature[7:]  # Remove "sha256=" prefix
        
        # Compute HMAC-SHA256
        computed_hmac = hmac.new(
            secret.encode('utf-8'),
            payload.encode('utf-8'),
            hashlib.sha256
        ).hexdigest()
        
        # Constant-time comparison to prevent timing attacks
        is_valid = hmac.compare_digest(computed_hmac, expected_signature)
        
        if not is_valid:
            self.logger.warning("Signature validation failed")
        
        return is_valid
    
    def extract_pr_payload(self, webhook_data: Dict[str, Any]) -> Optional[PRPayload]:
        """
        Extract relevant PR information from GitHub webhook.
        
        Args:
            webhook_data: Parsed GitHub webhook JSON
            
        Returns:
            PRPayload if extraction successful, None otherwise
        """
        try:
            # Extract event type and action
            action = webhook_data.get("action")
            pull_request = webhook_data.get("pull_request")
            repository = webhook_data.get("repository")
            
            if not pull_request or not repository:
                self.logger.warning("Missing pull_request or repository in webhook data")
                return None
            
            # Extract repository information
            repo_full_name = repository.get("full_name", "")
            repo_parts = repo_full_name.split("/")
            if len(repo_parts) != 2:
                self.logger.error("Invalid repository full_name format", repo_full_name=repo_full_name)
                return None
            
            repo_owner = repo_parts[0]
            repo_name = repo_parts[1]
            repo_url = repository.get("clone_url", "")
            
            # Extract PR information
            pr_number = pull_request.get("number")
            pr_title = pull_request.get("title", "")
            pr_description = pull_request.get("body", "")
            branch_name = pull_request.get("head", {}).get("ref", "")
            commit_sha = pull_request.get("head", {}).get("sha", "")
            
            # Validate required fields
            if not all([repo_owner, repo_name, repo_url, pr_number, branch_name, commit_sha]):
                self.logger.error("Missing required fields in webhook data", 
                                repo_owner=repo_owner, 
                                repo_name=repo_name,
                                pr_number=pr_number)
                return None
            
            # For now, we'll set modified_files as empty list
            # The actual file list will be fetched by the worker via GitHub API
            modified_files = []
            
            payload = PRPayload(
                repo_owner=repo_owner,
                repo_name=repo_name,
                repo_url=repo_url,
                pr_number=pr_number,
                pr_title=pr_title,
                pr_description=pr_description,
                branch_name=branch_name,
                commit_sha=commit_sha,
                modified_files=modified_files
            )
            
            self.logger.info("Successfully extracted PR payload", 
                           pr_number=pr_number,
                           repo=f"{repo_owner}/{repo_name}",
                           commit_sha=commit_sha[:8])
            
            return payload
            
        except Exception as e:
            self.logger.error("Failed to extract PR payload", error=str(e), error_type=type(e).__name__)
            return None
    
    def should_process_event(self, webhook_data: Dict[str, Any]) -> bool:
        """
        Determine if webhook event should be processed based on event type and action.
        
        Args:
            webhook_data: Parsed GitHub webhook JSON
            
        Returns:
            True if event should be processed (pull_request with opened/synchronize action)
        """
        # Check if this is a pull_request event
        # Note: The event type comes from X-GitHub-Event header, not the payload
        # This method checks the action within the payload
        
        action = webhook_data.get("action")
        has_pull_request = "pull_request" in webhook_data
        
        # For "opened" actions, always process
        if action == "opened" and has_pull_request:
            return True
        
        # For "synchronize" actions, check if it's a documentation commit
        if action == "synchronize" and has_pull_request:
            # Extract head commit SHA
            pull_request = webhook_data.get("pull_request", {})
            head_sha = pull_request.get("head", {}).get("sha")
            
            # Extract repository information
            repository = webhook_data.get("repository", {})
            repo_full_name = repository.get("full_name", "")
            repo_parts = repo_full_name.split("/")
            
            if len(repo_parts) == 2 and head_sha and self.github_client:
                repo_owner = repo_parts[0]
                repo_name = repo_parts[1]
                
                # Fetch commit details from GitHub API
                commit_details = self.github_client.get_commit_details(repo_owner, repo_name, head_sha)
                
                # If API call fails, log warning and return True (fail open)
                if commit_details is None:
                    self.logger.warning(
                        "Failed to fetch commit details, processing event anyway",
                        repo=f"{repo_owner}/{repo_name}",
                        commit_sha=head_sha
                    )
                    return True
                
                # Check if this is a documentation commit
                is_doc_commit = self.is_documentation_commit(
                    commit_details["message"],
                    commit_details["author_name"],
                    commit_details["author_email"]
                )
                
                if is_doc_commit:
                    self.logger.info(
                        "Skipping documentation commit to prevent infinite loop",
                        repo=f"{repo_owner}/{repo_name}",
                        commit_sha=head_sha,
                        commit_message=commit_details["message"][:100]
                    )
                    return False
                
                # Not a documentation commit, process it
                return True
            else:
                # Missing required data or no github_client, process the event
                if not self.github_client:
                    self.logger.warning("No GitHub client configured, processing event without commit check")
                return True
        
        # For other actions, don't process
        if not has_pull_request or action not in ["opened", "synchronize"]:
            self.logger.info("Skipping event", 
                           action=action, 
                           has_pull_request=has_pull_request,
                           reason="Not a pull_request opened/synchronize event")
        
        return False
    
    def is_documentation_commit(self, commit_message: str, author_name: str, author_email: str) -> bool:
        """
        Check if a commit is a documentation commit made by the system.
        
        Args:
            commit_message: The commit message
            author_name: The commit author name
            author_email: The commit author email
            
        Returns:
            True if all three conditions match (documentation commit pattern), False otherwise
        """
        # Check commit message pattern: ^docs: Add automated technical documentation for PR #\d+
        message_pattern = r'^docs: Add automated technical documentation for PR #\d+'
        message_matches = bool(re.match(message_pattern, commit_message))
        
        # Check author name
        author_name_matches = author_name == "PR Documentation Generator"
        
        # Check author email
        author_email_matches = author_email == "pr-doc-generator@github.com"
        
        # Return True only if all three conditions match
        return message_matches and author_name_matches and author_email_matches
