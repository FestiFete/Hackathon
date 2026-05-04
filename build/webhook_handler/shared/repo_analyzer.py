"""Repository analyzer for extracting and analyzing code changes."""

import os
import re
import subprocess
from pathlib import Path
from typing import List, Dict, Tuple
from fnmatch import fnmatch

try:
    import tiktoken
except ImportError:
    tiktoken = None

from .models import CodeChunk, ChangesSummary, AnalysisResult
from .logger import StructuredLogger


class RepoAnalyzer:
    """Analyzes repository changes and extracts relevant code information."""
    
    # Supported file extensions for analysis
    SUPPORTED_EXTENSIONS = {
        ".swift", ".py", ".js", ".ts", ".java", ".kt", 
        ".go", ".rs", ".md", ".yml", ".yaml", ".json"
    }
    
    # Patterns to ignore (binary files, build artifacts, etc.)
    IGNORED_PATTERNS = [
        "*.xcodeproj", "*.xcworkspace", "*.framework", 
        "*.a", "*.dylib", "DerivedData/*", ".build/*", "Pods/*"
    ]
    
    # Maximum tokens per chunk
    MAX_CHUNK_TOKENS = 4000
    
    def __init__(self, logger: StructuredLogger = None):
        """
        Initialize RepoAnalyzer.
        
        Args:
            logger: Optional structured logger instance
        """
        self.logger = logger or StructuredLogger("repo_analyzer")
        
        # Initialize tiktoken encoder for token counting
        if tiktoken:
            try:
                self.encoder = tiktoken.get_encoding("cl100k_base")
            except Exception as e:
                self.logger.warning(f"Failed to initialize tiktoken encoder: {e}")
                self.encoder = None
        else:
            self.logger.warning("tiktoken not available, token counting will be approximate")
            self.encoder = None
    
    def filter_files(self, files: List[str]) -> List[str]:
        """
        Filter files to include only supported types and exclude ignored patterns.
        
        Args:
            files: List of file paths to filter
            
        Returns:
            List of filtered file paths
        """
        filtered = []
        
        for file_path in files:
            # Check if file has supported extension
            file_ext = Path(file_path).suffix
            if file_ext not in self.SUPPORTED_EXTENSIONS:
                self.logger.info(f"Skipping file with unsupported extension: {file_path}")
                continue
            
            # Check if file matches any ignored pattern
            is_ignored = False
            for pattern in self.IGNORED_PATTERNS:
                if fnmatch(file_path, pattern):
                    self.logger.info(f"Skipping ignored file: {file_path} (matches {pattern})")
                    is_ignored = True
                    break
            
            if not is_ignored:
                filtered.append(file_path)
        
        self.logger.info(f"Filtered {len(files)} files to {len(filtered)} files")
        return filtered
    
    def get_git_diff(self, repo_path: str, file_path: str) -> str:
        """
        Get git diff for a specific file.
        
        Args:
            repo_path: Path to the repository root
            file_path: Relative path to the file within the repository
            
        Returns:
            Git diff output as string
            
        Raises:
            subprocess.CalledProcessError: If git command fails
        """
        try:
            # Execute git diff command
            result = subprocess.run(
                ["git", "diff", "HEAD~1", "HEAD", "--", file_path],
                cwd=repo_path,
                capture_output=True,
                text=True,
                check=True,
                timeout=30
            )
            
            diff_output = result.stdout
            self.logger.info(f"Extracted diff for {file_path}", 
                           diff_lines=len(diff_output.splitlines()))
            
            return diff_output
            
        except subprocess.CalledProcessError as e:
            self.logger.error(f"Failed to get git diff for {file_path}: {e.stderr}")
            raise
        except subprocess.TimeoutExpired:
            self.logger.error(f"Git diff command timed out for {file_path}")
            raise
    
    def count_tokens(self, text: str) -> int:
        """
        Count tokens in text using tiktoken.
        
        Args:
            text: Text to count tokens for
            
        Returns:
            Number of tokens (approximate if tiktoken unavailable)
        """
        if self.encoder:
            return len(self.encoder.encode(text))
        else:
            # Approximate: 1 token ≈ 4 characters
            return len(text) // 4
    
    def chunk_large_file(self, file_content: str, file_path: str) -> List[CodeChunk]:
        """
        Split large files into chunks at function/class boundaries.
        
        Args:
            file_content: Content of the file
            file_path: Path to the file
            
        Returns:
            List of CodeChunk objects
        """
        total_tokens = self.count_tokens(file_content)
        
        # If file is small enough, return as single chunk
        if total_tokens <= self.MAX_CHUNK_TOKENS:
            return [CodeChunk(
                file_path=file_path,
                content=file_content,
                start_line=1,
                end_line=len(file_content.splitlines()),
                token_count=total_tokens,
                chunk_index=0,
                total_chunks=1
            )]
        
        # File needs chunking
        self.logger.info(f"Chunking large file {file_path} ({total_tokens} tokens)")
        
        # Get file extension to determine parsing strategy
        file_ext = Path(file_path).suffix
        
        if file_ext == ".py":
            return self._chunk_python_file(file_content, file_path)
        else:
            # For other languages, use simple line-based chunking
            return self._chunk_by_lines(file_content, file_path)
    
    def _chunk_python_file(self, content: str, file_path: str) -> List[CodeChunk]:
        """
        Chunk Python file at function/class boundaries using AST.
        
        Args:
            content: File content
            file_path: Path to the file
            
        Returns:
            List of CodeChunk objects
        """
        import ast
        
        try:
            tree = ast.parse(content)
            lines = content.splitlines(keepends=True)
            
            # Find all top-level functions and classes
            boundaries = [1]  # Start with line 1
            
            for node in ast.walk(tree):
                if isinstance(node, (ast.FunctionDef, ast.ClassDef, ast.AsyncFunctionDef)):
                    # Only consider top-level or class-level definitions
                    if hasattr(node, 'lineno'):
                        boundaries.append(node.lineno)
            
            boundaries.append(len(lines) + 1)  # End boundary
            boundaries = sorted(set(boundaries))
            
            # Create chunks based on boundaries
            chunks = []
            current_chunk_lines = []
            current_start_line = 1
            chunk_index = 0
            
            for i, line in enumerate(lines, start=1):
                current_chunk_lines.append(line)
                chunk_content = ''.join(current_chunk_lines)
                chunk_tokens = self.count_tokens(chunk_content)
                
                # Check if we should split at next boundary
                next_boundary = next((b for b in boundaries if b > i), None)
                
                if chunk_tokens >= self.MAX_CHUNK_TOKENS and next_boundary and i >= next_boundary:
                    # Create chunk
                    chunks.append(CodeChunk(
                        file_path=file_path,
                        content=chunk_content,
                        start_line=current_start_line,
                        end_line=i,
                        token_count=chunk_tokens,
                        chunk_index=chunk_index,
                        total_chunks=0  # Will update later
                    ))
                    
                    # Reset for next chunk
                    current_chunk_lines = []
                    current_start_line = i + 1
                    chunk_index += 1
            
            # Add remaining content as final chunk
            if current_chunk_lines:
                chunk_content = ''.join(current_chunk_lines)
                chunks.append(CodeChunk(
                    file_path=file_path,
                    content=chunk_content,
                    start_line=current_start_line,
                    end_line=len(lines),
                    token_count=self.count_tokens(chunk_content),
                    chunk_index=chunk_index,
                    total_chunks=0
                ))
            
            # Update total_chunks for all chunks
            total_chunks = len(chunks)
            for chunk in chunks:
                chunk.total_chunks = total_chunks
            
            self.logger.info(f"Chunked Python file {file_path} into {total_chunks} chunks")
            return chunks
            
        except SyntaxError as e:
            self.logger.warning(f"Failed to parse Python file {file_path}: {e}, falling back to line-based chunking")
            return self._chunk_by_lines(content, file_path)
    
    def _chunk_by_lines(self, content: str, file_path: str) -> List[CodeChunk]:
        """
        Chunk file by lines when AST parsing is not available.
        
        Args:
            content: File content
            file_path: Path to the file
            
        Returns:
            List of CodeChunk objects
        """
        lines = content.splitlines(keepends=True)
        chunks = []
        current_chunk_lines = []
        current_start_line = 1
        chunk_index = 0
        
        for i, line in enumerate(lines, start=1):
            current_chunk_lines.append(line)
            chunk_content = ''.join(current_chunk_lines)
            chunk_tokens = self.count_tokens(chunk_content)
            
            # If we exceed max tokens, create a chunk
            if chunk_tokens >= self.MAX_CHUNK_TOKENS:
                chunks.append(CodeChunk(
                    file_path=file_path,
                    content=chunk_content,
                    start_line=current_start_line,
                    end_line=i,
                    token_count=chunk_tokens,
                    chunk_index=chunk_index,
                    total_chunks=0
                ))
                
                current_chunk_lines = []
                current_start_line = i + 1
                chunk_index += 1
        
        # Add remaining content
        if current_chunk_lines:
            chunk_content = ''.join(current_chunk_lines)
            chunks.append(CodeChunk(
                file_path=file_path,
                content=chunk_content,
                start_line=current_start_line,
                end_line=len(lines),
                token_count=self.count_tokens(chunk_content),
                chunk_index=chunk_index,
                total_chunks=0
            ))
        
        # Update total_chunks
        total_chunks = len(chunks)
        for chunk in chunks:
            chunk.total_chunks = total_chunks
        
        self.logger.info(f"Chunked file {file_path} into {total_chunks} chunks (line-based)")
        return chunks
    
    def compute_summary(self, diffs: Dict[str, str]) -> ChangesSummary:
        """
        Compute summary statistics from git diffs.
        
        Args:
            diffs: Dictionary mapping file paths to their diff content
            
        Returns:
            ChangesSummary with statistics
        """
        total_lines_added = 0
        total_lines_deleted = 0
        file_paths = list(diffs.keys())
        
        for file_path, diff_content in diffs.items():
            # Parse unified diff format
            for line in diff_content.splitlines():
                if line.startswith('+') and not line.startswith('+++'):
                    total_lines_added += 1
                elif line.startswith('-') and not line.startswith('---'):
                    total_lines_deleted += 1
        
        summary = ChangesSummary(
            total_files=len(file_paths),
            total_lines_added=total_lines_added,
            total_lines_deleted=total_lines_deleted,
            file_paths=file_paths
        )
        
        self.logger.info(
            f"Computed summary: {summary.total_files} files, "
            f"+{summary.total_lines_added}/-{summary.total_lines_deleted} lines"
        )
        
        return summary
    
    def analyze_changes(self, repo_path: str, modified_files: List[str]) -> AnalysisResult:
        """
        Analyze modified files and extract relevant information.
        
        Args:
            repo_path: Path to the repository root
            modified_files: List of modified file paths
            
        Returns:
            AnalysisResult containing diffs, chunks, and summary
        """
        self.logger.info(f"Analyzing {len(modified_files)} modified files")
        
        # Filter files to supported types
        filtered_files = self.filter_files(modified_files)
        
        if not filtered_files:
            self.logger.warning("No files to analyze after filtering")
            return AnalysisResult(
                file_diffs={},
                code_chunks=[],
                summary=ChangesSummary(
                    total_files=0,
                    total_lines_added=0,
                    total_lines_deleted=0,
                    file_paths=[]
                )
            )
        
        # Extract diffs for each file
        file_diffs = {}
        for file_path in filtered_files:
            try:
                diff = self.get_git_diff(repo_path, file_path)
                file_diffs[file_path] = diff
            except Exception as e:
                self.logger.error(f"Failed to get diff for {file_path}: {e}")
                # Continue with other files
                continue
        
        # Read file contents and create chunks
        code_chunks = []
        for file_path in filtered_files:
            full_path = os.path.join(repo_path, file_path)
            
            try:
                # Check if file exists
                if not os.path.exists(full_path):
                    self.logger.warning(f"File not found: {full_path}")
                    continue
                
                # Read file content
                with open(full_path, 'r', encoding='utf-8', errors='ignore') as f:
                    content = f.read()
                
                # Chunk the file if necessary
                chunks = self.chunk_large_file(content, file_path)
                code_chunks.extend(chunks)
                
            except Exception as e:
                self.logger.error(f"Failed to process file {file_path}: {e}")
                continue
        
        # Compute summary
        summary = self.compute_summary(file_diffs)
        
        result = AnalysisResult(
            file_diffs=file_diffs,
            code_chunks=code_chunks,
            summary=summary
        )
        
        self.logger.info(
            f"Analysis complete: {len(file_diffs)} diffs, "
            f"{len(code_chunks)} chunks, {summary.total_files} files"
        )
        
        return result
