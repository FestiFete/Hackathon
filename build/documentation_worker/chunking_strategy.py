"""Chunking strategy for large prompts exceeding token limits.

This module provides utilities to split large prompts into manageable chunks
and aggregate results from multiple Bedrock API calls.

**Validates: Requirements 6.4**
"""

from typing import List, Dict, Tuple
import sys
import os

# Add shared modules to path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'shared'))

from shared.models import AnalysisResult, CodeChunk, ChangesSummary

try:
    import tiktoken
except ImportError:
    tiktoken = None


class PromptChunker:
    """Handles chunking of large prompts for Bedrock API calls."""
    
    # Maximum tokens per prompt (100k as per requirements)
    MAX_PROMPT_TOKENS = 100000
    
    # Reserve tokens for system prompt and instructions
    RESERVED_TOKENS = 5000
    
    def __init__(self):
        """Initialize the prompt chunker with token encoder."""
        if tiktoken:
            try:
                self.encoder = tiktoken.get_encoding("cl100k_base")
            except Exception:
                self.encoder = None
        else:
            self.encoder = None
    
    def count_tokens(self, text: str) -> int:
        """
        Count tokens in text.
        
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
    
    def chunk_prompt(
        self,
        pr_title: str,
        pr_description: str,
        analysis_result: AnalysisResult,
        base_prompt: str
    ) -> List[Tuple[str, List[str]]]:
        """
        Split prompt into chunks if it exceeds token limit.
        
        Strategy:
        1. Calculate total tokens for the complete prompt
        2. If under limit, return single chunk
        3. If over limit, split by files and create multiple batches
        4. Each batch includes: base info + subset of files
        
        Args:
            pr_title: PR title
            pr_description: PR description
            analysis_result: Complete analysis result
            base_prompt: Base prompt text (without file details)
            
        Returns:
            List of tuples: (prompt_text, list_of_file_paths_in_chunk)
            
        **Validates: Requirements 6.4**
        """
        # Count tokens in base prompt
        base_tokens = self.count_tokens(base_prompt)
        
        # If base prompt alone exceeds limit, we have a problem
        if base_tokens > self.MAX_PROMPT_TOKENS - self.RESERVED_TOKENS:
            # Return single chunk anyway, let Bedrock handle it
            return [(base_prompt, analysis_result.summary.file_paths)]
        
        # Calculate available tokens for file content
        available_tokens = self.MAX_PROMPT_TOKENS - base_tokens - self.RESERVED_TOKENS
        
        # Group files with their content and token counts
        file_contents: List[Tuple[str, str, int]] = []
        
        for file_path in analysis_result.summary.file_paths:
            # Get diff for this file
            diff_content = analysis_result.file_diffs.get(file_path, "")
            
            # Get code chunks for this file
            file_chunks = [
                chunk for chunk in analysis_result.code_chunks
                if chunk.file_path == file_path
            ]
            
            # Build file section
            file_section = self._build_file_section(file_path, diff_content, file_chunks)
            file_tokens = self.count_tokens(file_section)
            
            file_contents.append((file_path, file_section, file_tokens))
        
        # Calculate total tokens
        total_file_tokens = sum(tokens for _, _, tokens in file_contents)
        
        # If everything fits in one chunk, return it
        if total_file_tokens <= available_tokens:
            return [(base_prompt, analysis_result.summary.file_paths)]
        
        # Need to split into multiple chunks
        chunks: List[Tuple[str, List[str]]] = []
        current_batch: List[Tuple[str, str, int]] = []
        current_batch_tokens = 0
        
        for file_path, file_section, file_tokens in file_contents:
            # Check if adding this file would exceed limit
            if current_batch and current_batch_tokens + file_tokens > available_tokens:
                # Create chunk from current batch
                batch_prompt = self._build_batch_prompt(
                    pr_title,
                    pr_description,
                    current_batch,
                    len(chunks) + 1,
                    len(file_contents)
                )
                batch_files = [fp for fp, _, _ in current_batch]
                chunks.append((batch_prompt, batch_files))
                
                # Start new batch
                current_batch = []
                current_batch_tokens = 0
            
            # Add file to current batch
            current_batch.append((file_path, file_section, file_tokens))
            current_batch_tokens += file_tokens
        
        # Add remaining batch
        if current_batch:
            batch_prompt = self._build_batch_prompt(
                pr_title,
                pr_description,
                current_batch,
                len(chunks) + 1,
                len(file_contents)
            )
            batch_files = [fp for fp, _, _ in current_batch]
            chunks.append((batch_prompt, batch_files))
        
        return chunks
    
    def _build_file_section(
        self,
        file_path: str,
        diff_content: str,
        code_chunks: List[CodeChunk]
    ) -> str:
        """
        Build the section for a single file.
        
        Args:
            file_path: Path to the file
            diff_content: Git diff content
            code_chunks: Code chunks for this file
            
        Returns:
            Formatted file section as string
        """
        sections = []
        
        # File header
        sections.append(f"### Fichier : `{file_path}`\n")
        
        # Diff
        if diff_content:
            sections.append("**Différences (git diff)** :\n")
            sections.append("```diff")
            sections.append(diff_content)
            sections.append("```\n")
        
        # Code chunks
        if code_chunks:
            sections.append("**Contexte du code** :\n")
            for chunk in code_chunks:
                if chunk.total_chunks > 1:
                    sections.append(
                        f"Partie {chunk.chunk_index + 1}/{chunk.total_chunks} "
                        f"(lignes {chunk.start_line}-{chunk.end_line}):\n"
                    )
                else:
                    sections.append(f"Contenu (lignes {chunk.start_line}-{chunk.end_line}):\n")
                
                # Detect language
                file_ext = file_path.split('.')[-1] if '.' in file_path else ''
                language_map = {
                    'swift': 'swift', 'py': 'python', 'js': 'javascript',
                    'ts': 'typescript', 'java': 'java', 'kt': 'kotlin',
                    'go': 'go', 'rs': 'rust', 'md': 'markdown',
                    'yml': 'yaml', 'yaml': 'yaml', 'json': 'json'
                }
                language = language_map.get(file_ext, '')
                
                sections.append(f"```{language}")
                sections.append(chunk.content)
                sections.append("```\n")
        
        return "\n".join(sections)
    
    def _build_batch_prompt(
        self,
        pr_title: str,
        pr_description: str,
        batch_files: List[Tuple[str, str, int]],
        batch_number: int,
        total_files: int
    ) -> str:
        """
        Build prompt for a batch of files.
        
        Args:
            pr_title: PR title
            pr_description: PR description
            batch_files: List of (file_path, file_section, token_count)
            batch_number: Current batch number (1-indexed)
            total_files: Total number of files across all batches
            
        Returns:
            Complete prompt for this batch
        """
        prompt_parts = []
        
        # Header
        prompt_parts.append("# Analyse de Pull Request (Batch)\n")
        prompt_parts.append(f"**Batch {batch_number}** - Analyse partielle\n")
        prompt_parts.append(f"## Titre de la PR\n{pr_title}\n")
        
        if pr_description and pr_description.strip():
            prompt_parts.append(f"## Description de la PR\n{pr_description}\n")
        
        # Batch info
        prompt_parts.append("## Informations sur ce batch\n")
        prompt_parts.append(f"- Ce batch contient {len(batch_files)} fichiers sur {total_files} au total")
        prompt_parts.append(
            "- Analyse uniquement les fichiers de ce batch"
        )
        prompt_parts.append(
            "- Les résultats seront agrégés avec d'autres batches\n"
        )
        
        # Files in this batch
        prompt_parts.append("## Fichiers dans ce batch\n")
        for file_path, _, _ in batch_files:
            prompt_parts.append(f"- `{file_path}`")
        prompt_parts.append("")
        
        # File details
        prompt_parts.append("## Détails des fichiers\n")
        for _, file_section, _ in batch_files:
            prompt_parts.append(file_section)
        
        # Instructions
        prompt_parts.append("---\n")
        prompt_parts.append("## Instructions\n")
        prompt_parts.append(
            "Analyse les fichiers de ce batch et génère une documentation partielle "
            "couvrant uniquement ces fichiers. Utilise le format Markdown avec les sections :\n"
        )
        prompt_parts.append("1. **Résumé des changements** (pour ces fichiers)")
        prompt_parts.append("2. **Description technique** (pour ces fichiers)")
        prompt_parts.append("3. **Impact potentiel** (pour ces fichiers)")
        prompt_parts.append("4. **Points d'attention** (pour ces fichiers)\n")
        
        return "\n".join(prompt_parts)
    
    def aggregate_results(self, batch_results: List[str]) -> str:
        """
        Aggregate multiple Bedrock responses into a single documentation.
        
        Strategy:
        1. Extract sections from each batch result
        2. Combine similar sections
        3. Create a unified documentation structure
        
        Args:
            batch_results: List of documentation strings from each batch
            
        Returns:
            Aggregated documentation as a single Markdown string
            
        **Validates: Requirements 6.4**
        """
        if not batch_results:
            return ""
        
        if len(batch_results) == 1:
            return batch_results[0]
        
        # Simple aggregation: concatenate with separators
        aggregated_parts = []
        
        aggregated_parts.append("# Documentation Technique - Analyse Complète\n")
        aggregated_parts.append(
            "_Note: Cette documentation a été générée en plusieurs parties "
            "en raison de la taille importante des changements._\n"
        )
        
        for i, result in enumerate(batch_results, 1):
            aggregated_parts.append(f"## Partie {i}\n")
            # Remove any existing top-level title from batch result
            cleaned_result = result
            if cleaned_result.startswith("#"):
                # Skip first line if it's a title
                lines = cleaned_result.split("\n")
                cleaned_result = "\n".join(lines[1:])
            
            aggregated_parts.append(cleaned_result)
            aggregated_parts.append("\n---\n")
        
        return "\n".join(aggregated_parts)
