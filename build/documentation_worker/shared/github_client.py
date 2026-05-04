"""GitHub client for repository operations and API interactions."""

import os
import re
import subprocess
import shutil
from typing import List, Optional, Dict, Any
from .logger import StructuredLogger


class GitHubError(Exception):
    """Base exception for GitHub operations."""
    pass


class GitHubClient:
    """Client for interacting with GitHub API and Git operations."""
    
    def __init__(self, token: str):
        """
        Initialize GitHub client with authentication token.
        
        Args:
            token: GitHub personal access token
        """
        self.token = token
        self.logger = StructuredLogger("github_client")
    
    def _get_auth_headers(self) -> Dict[str, str]:
        """
        Get authentication headers for GitHub API calls.
        
        Returns:
            Dictionary with Authorization header
        """
        return {
            "Authorization": f"Bearer {self.token}",
            "Accept": "application/vnd.github+json",
            "X-GitHub-Api-Version": "2022-11-28"
        }

    def clone_repository(self, repo_url: str, branch: str, commit_sha: str, target_dir: str) -> None:
        """
        Clone repository with shallow depth and checkout specific commit.
        
        Args:
            repo_url: GitHub repository URL (e.g., https://github.com/owner/repo)
            branch: Branch name to clone
            commit_sha: Specific commit SHA to checkout
            target_dir: Local directory path (typically /tmp/repo)
            
        Raises:
            GitHubError: If clone fails or disk space exceeded
        """
        try:
            # Clean up target directory if it exists
            if os.path.exists(target_dir):
                shutil.rmtree(target_dir)
            
            # Inject token into URL for authentication
            # Convert https://github.com/owner/repo to https://token@github.com/owner/repo
            auth_url = repo_url.replace("https://", f"https://{self.token}@")
            
            # Shallow clone with depth 1
            clone_cmd = [
                "git", "clone",
                "--depth", "1",
                "--branch", branch,
                auth_url,
                target_dir
            ]
            
            self.logger.info(
                f"Cloning repository from {repo_url} (branch: {branch})",
                repo_url=repo_url,
                branch=branch
            )
            
            result = subprocess.run(
                clone_cmd,
                capture_output=True,
                text=True,
                timeout=300  # 5 minute timeout
            )
            
            if result.returncode != 0:
                error_msg = result.stderr.replace(self.token, "[REDACTED]")
                self.logger.error(
                    f"Failed to clone repository: {error_msg}",
                    repo_url=repo_url,
                    error=error_msg
                )
                raise GitHubError(f"Git clone failed: {error_msg}")
            
            # Checkout specific commit SHA
            checkout_cmd = ["git", "checkout", commit_sha]
            result = subprocess.run(
                checkout_cmd,
                cwd=target_dir,
                capture_output=True,
                text=True,
                timeout=60
            )
            
            if result.returncode != 0:
                error_msg = result.stderr
                self.logger.error(
                    f"Failed to checkout commit {commit_sha}: {error_msg}",
                    commit_sha=commit_sha,
                    error=error_msg
                )
                raise GitHubError(f"Git checkout failed: {error_msg}")
            
            # Validate disk space (fail if > 400MB)
            repo_size = self._get_directory_size(target_dir)
            repo_size_mb = repo_size / (1024 * 1024)
            
            self.logger.info(
                f"Repository cloned successfully, size: {repo_size_mb:.2f}MB",
                repo_size_mb=repo_size_mb,
                commit_sha=commit_sha
            )
            
            if repo_size_mb > 400:
                self.logger.error(
                    f"Repository size ({repo_size_mb:.2f}MB) exceeds 400MB limit",
                    repo_size_mb=repo_size_mb
                )
                # Clean up
                shutil.rmtree(target_dir)
                raise GitHubError(f"Repository size ({repo_size_mb:.2f}MB) exceeds 400MB limit")
            
        except subprocess.TimeoutExpired as e:
            self.logger.error(
                f"Git operation timed out: {str(e)}",
                error=str(e)
            )
            raise GitHubError(f"Git operation timed out: {str(e)}")
        except Exception as e:
            self.logger.error(
                f"Unexpected error during clone: {str(e)}",
                error=str(e)
            )
            raise GitHubError(f"Clone operation failed: {str(e)}")
    
    def _get_directory_size(self, path: str) -> int:
        """
        Calculate total size of directory in bytes.
        
        Args:
            path: Directory path
            
        Returns:
            Total size in bytes
        """
        total_size = 0
        for dirpath, dirnames, filenames in os.walk(path):
            for filename in filenames:
                filepath = os.path.join(dirpath, filename)
                if os.path.exists(filepath):
                    total_size += os.path.getsize(filepath)
        return total_size

    def get_commit_details(self, repo_owner: str, repo_name: str, commit_sha: str) -> Optional[Dict[str, str]]:
        """
        Fetch commit details from GitHub API.
        
        Args:
            repo_owner: Repository owner (username or organization)
            repo_name: Repository name
            commit_sha: Commit SHA to fetch details for
            
        Returns:
            Dictionary with commit details: {"message": str, "author_name": str, "author_email": str}
            Returns None if API call fails
        """
        import requests
        
        url = f"https://api.github.com/repos/{repo_owner}/{repo_name}/commits/{commit_sha}"
        headers = self._get_auth_headers()
        
        try:
            self.logger.info(
                f"Fetching commit details for {repo_owner}/{repo_name}@{commit_sha}",
                repo_owner=repo_owner,
                repo_name=repo_name,
                commit_sha=commit_sha
            )
            
            response = requests.get(url, headers=headers, timeout=30)
            
            if response.status_code != 200:
                error_msg = f"GitHub API returned status {response.status_code}: {response.text}"
                self.logger.warning(
                    f"Failed to fetch commit details: {error_msg}",
                    status_code=response.status_code,
                    commit_sha=commit_sha
                )
                return None
            
            commit_data = response.json()
            
            # Extract commit details
            commit_message = commit_data.get("commit", {}).get("message", "")
            author_name = commit_data.get("commit", {}).get("author", {}).get("name", "")
            author_email = commit_data.get("commit", {}).get("author", {}).get("email", "")
            
            self.logger.info(
                f"Retrieved commit details for {commit_sha}",
                commit_sha=commit_sha,
                author_name=author_name
            )
            
            return {
                "message": commit_message,
                "author_name": author_name,
                "author_email": author_email
            }
            
        except requests.RequestException as e:
            self.logger.warning(
                f"Request failed while fetching commit details: {str(e)}",
                error=str(e),
                commit_sha=commit_sha
            )
            return None

    def get_pr_files(self, repo_owner: str, repo_name: str, pr_number: int) -> List[str]:
        """
        Fetch list of modified files in PR via GitHub API.
        
        Args:
            repo_owner: Repository owner (username or organization)
            repo_name: Repository name
            pr_number: Pull request number
            
        Returns:
            List of file paths modified in the PR
            
        Raises:
            GitHubError: If API call fails
        """
        import requests
        
        url = f"https://api.github.com/repos/{repo_owner}/{repo_name}/pulls/{pr_number}/files"
        headers = self._get_auth_headers()
        
        try:
            self.logger.info(
                f"Fetching PR files for {repo_owner}/{repo_name}#{pr_number}",
                repo_owner=repo_owner,
                repo_name=repo_name,
                pr_number=pr_number
            )
            
            response = requests.get(url, headers=headers, timeout=30)
            
            if response.status_code != 200:
                error_msg = f"GitHub API returned status {response.status_code}: {response.text}"
                self.logger.error(
                    f"Failed to fetch PR files: {error_msg}",
                    status_code=response.status_code,
                    pr_number=pr_number
                )
                raise GitHubError(error_msg)
            
            files_data = response.json()
            file_paths = [file_info["filename"] for file_info in files_data]
            
            self.logger.info(
                f"Retrieved {len(file_paths)} files from PR",
                pr_number=pr_number,
                file_count=len(file_paths)
            )
            
            return file_paths
            
        except requests.RequestException as e:
            self.logger.error(
                f"Request failed while fetching PR files: {str(e)}",
                error=str(e),
                pr_number=pr_number
            )
            raise GitHubError(f"Failed to fetch PR files: {str(e)}")

    def check_file_exists(self, repo_owner: str, repo_name: str, branch: str, file_path: str) -> bool:
        """
        Check if documentation file already exists (idempotence check).
        
        Args:
            repo_owner: Repository owner
            repo_name: Repository name
            branch: Branch name
            file_path: Path to file (e.g., docs/pr-123.md)
            
        Returns:
            True if file exists, False otherwise
        """
        import requests
        
        url = f"https://api.github.com/repos/{repo_owner}/{repo_name}/contents/{file_path}"
        headers = self._get_auth_headers()
        params = {"ref": branch}
        
        try:
            self.logger.info(
                f"Checking if file exists: {file_path}",
                repo_owner=repo_owner,
                repo_name=repo_name,
                branch=branch,
                file_path=file_path
            )
            
            response = requests.get(url, headers=headers, params=params, timeout=30)
            
            if response.status_code == 200:
                self.logger.info(f"File exists: {file_path}", file_path=file_path)
                return True
            elif response.status_code == 404:
                self.logger.info(f"File does not exist: {file_path}", file_path=file_path)
                return False
            else:
                # For other status codes, log warning but assume file doesn't exist
                self.logger.warning(
                    f"Unexpected status code {response.status_code} when checking file existence",
                    status_code=response.status_code,
                    file_path=file_path
                )
                return False
                
        except requests.RequestException as e:
            self.logger.warning(
                f"Request failed while checking file existence: {str(e)}",
                error=str(e),
                file_path=file_path
            )
            # Assume file doesn't exist if we can't check
            return False
    
    def get_file_content(self, repo_owner: str, repo_name: str, branch: str, file_path: str) -> str:
        """
        Read existing documentation file content.
        
        Args:
            repo_owner: Repository owner
            repo_name: Repository name
            branch: Branch name
            file_path: Path to file
            
        Returns:
            File content as string
            
        Raises:
            GitHubError: If file doesn't exist or API call fails
        """
        import requests
        import base64
        
        url = f"https://api.github.com/repos/{repo_owner}/{repo_name}/contents/{file_path}"
        headers = self._get_auth_headers()
        params = {"ref": branch}
        
        try:
            self.logger.info(
                f"Fetching file content: {file_path}",
                repo_owner=repo_owner,
                repo_name=repo_name,
                branch=branch,
                file_path=file_path
            )
            
            response = requests.get(url, headers=headers, params=params, timeout=30)
            
            if response.status_code != 200:
                error_msg = f"GitHub API returned status {response.status_code}: {response.text}"
                self.logger.error(
                    f"Failed to fetch file content: {error_msg}",
                    status_code=response.status_code,
                    file_path=file_path
                )
                raise GitHubError(error_msg)
            
            file_data = response.json()
            
            # GitHub API returns content as base64 encoded
            content_base64 = file_data.get("content", "")
            content = base64.b64decode(content_base64).decode("utf-8")
            
            self.logger.info(
                f"Successfully fetched file content ({len(content)} bytes)",
                file_path=file_path,
                content_size=len(content)
            )
            
            return content
            
        except requests.RequestException as e:
            self.logger.error(
                f"Request failed while fetching file content: {str(e)}",
                error=str(e),
                file_path=file_path
            )
            raise GitHubError(f"Failed to fetch file content: {str(e)}")
    
    def extract_commit_sha_from_content(self, content: str) -> Optional[str]:
        """
        Extract commit SHA from HTML comment in documentation.
        
        Args:
            content: Documentation file content
            
        Returns:
            Commit SHA if found, None otherwise
        """
        # Look for HTML comment: <!-- Generated for commit: abc123 -->
        match = re.search(r'<!-- Generated for commit: ([a-f0-9]{40}) -->', content)
        if match:
            commit_sha = match.group(1)
            self.logger.info(f"Extracted commit SHA from content: {commit_sha}", commit_sha=commit_sha)
            return commit_sha
        
        self.logger.warning("No commit SHA found in documentation content")
        return None

    def commit_and_push(
        self,
        repo_path: str,
        file_path: str,
        commit_message: str,
        branch: str,
        repo_url: str
    ) -> str:
        """
        Add file, commit, and push to remote branch.
        
        Args:
            repo_path: Local repository path
            file_path: Path to file to commit (relative to repo root)
            commit_message: Commit message
            branch: Branch name to push to
            repo_url: Repository URL for push
            
        Returns:
            Commit SHA
            
        Raises:
            GitHubError: If commit or push fails
        """
        try:
            # Configure git user (required for commits)
            subprocess.run(
                ["git", "config", "user.email", "pr-doc-generator@github.com"],
                cwd=repo_path,
                check=True,
                capture_output=True,
                timeout=10
            )
            subprocess.run(
                ["git", "config", "user.name", "PR Documentation Generator"],
                cwd=repo_path,
                check=True,
                capture_output=True,
                timeout=10
            )
            
            # Add file
            add_cmd = ["git", "add", file_path]
            result = subprocess.run(
                add_cmd,
                cwd=repo_path,
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if result.returncode != 0:
                error_msg = result.stderr
                self.logger.error(
                    f"Failed to add file: {error_msg}",
                    file_path=file_path,
                    error=error_msg
                )
                raise GitHubError(f"Git add failed: {error_msg}")
            
            # Commit
            commit_cmd = ["git", "commit", "-m", commit_message]
            result = subprocess.run(
                commit_cmd,
                cwd=repo_path,
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if result.returncode != 0:
                error_msg = result.stderr
                self.logger.error(
                    f"Failed to commit: {error_msg}",
                    commit_message=commit_message,
                    error=error_msg
                )
                raise GitHubError(f"Git commit failed: {error_msg}")
            
            # Get commit SHA
            sha_cmd = ["git", "rev-parse", "HEAD"]
            result = subprocess.run(
                sha_cmd,
                cwd=repo_path,
                capture_output=True,
                text=True,
                timeout=10
            )
            commit_sha = result.stdout.strip()
            
            # Push with authentication
            auth_url = repo_url.replace("https://", f"https://{self.token}@")
            push_cmd = ["git", "push", auth_url, f"HEAD:{branch}"]
            
            self.logger.info(
                f"Pushing commit to {branch}",
                branch=branch,
                commit_sha=commit_sha
            )
            
            result = subprocess.run(
                push_cmd,
                cwd=repo_path,
                capture_output=True,
                text=True,
                timeout=120
            )
            
            if result.returncode != 0:
                error_msg = result.stderr.replace(self.token, "[REDACTED]")
                
                # Check if it's a conflict error
                if "rejected" in error_msg.lower() or "non-fast-forward" in error_msg.lower():
                    self.logger.warning(
                        "Push rejected due to conflict, attempting pull with rebase",
                        error=error_msg
                    )
                    
                    # Pull with rebase and retry
                    if self._pull_and_retry_push(repo_path, auth_url, branch):
                        # Get the new commit SHA after rebase
                        result = subprocess.run(
                            sha_cmd,
                            cwd=repo_path,
                            capture_output=True,
                            text=True,
                            timeout=10
                        )
                        commit_sha = result.stdout.strip()
                        
                        self.logger.info(
                            f"Successfully pushed after conflict resolution",
                            commit_sha=commit_sha
                        )
                        return commit_sha
                    else:
                        raise GitHubError("Failed to push after conflict resolution")
                else:
                    self.logger.error(
                        f"Failed to push: {error_msg}",
                        error=error_msg
                    )
                    raise GitHubError(f"Git push failed: {error_msg}")
            
            self.logger.info(
                f"Successfully pushed commit {commit_sha}",
                commit_sha=commit_sha,
                file_path=file_path
            )
            
            return commit_sha
            
        except subprocess.TimeoutExpired as e:
            self.logger.error(
                f"Git operation timed out: {str(e)}",
                error=str(e)
            )
            raise GitHubError(f"Git operation timed out: {str(e)}")
        except Exception as e:
            self.logger.error(
                f"Unexpected error during commit and push: {str(e)}",
                error=str(e)
            )
            raise GitHubError(f"Commit and push failed: {str(e)}")
    
    def _pull_and_retry_push(self, repo_path: str, auth_url: str, branch: str) -> bool:
        """
        Pull with rebase and retry push once.
        
        Args:
            repo_path: Local repository path
            auth_url: Authenticated repository URL
            branch: Branch name
            
        Returns:
            True if retry successful, False otherwise
        """
        try:
            # Pull with rebase
            pull_cmd = ["git", "pull", "--rebase", auth_url, branch]
            result = subprocess.run(
                pull_cmd,
                cwd=repo_path,
                capture_output=True,
                text=True,
                timeout=120
            )
            
            if result.returncode != 0:
                error_msg = result.stderr.replace(self.token, "[REDACTED]")
                self.logger.error(
                    f"Failed to pull with rebase: {error_msg}",
                    error=error_msg
                )
                return False
            
            # Retry push
            push_cmd = ["git", "push", auth_url, f"HEAD:{branch}"]
            result = subprocess.run(
                push_cmd,
                cwd=repo_path,
                capture_output=True,
                text=True,
                timeout=120
            )
            
            if result.returncode != 0:
                error_msg = result.stderr.replace(self.token, "[REDACTED]")
                self.logger.error(
                    f"Failed to push after rebase: {error_msg}",
                    error=error_msg
                )
                return False
            
            return True
            
        except subprocess.TimeoutExpired as e:
            self.logger.error(
                f"Pull/push retry timed out: {str(e)}",
                error=str(e)
            )
            return False
        except Exception as e:
            self.logger.error(
                f"Unexpected error during pull/push retry: {str(e)}",
                error=str(e)
            )
            return False
