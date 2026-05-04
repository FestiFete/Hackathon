"""Prompt construction utilities for AWS Bedrock documentation generation.

This module provides utilities to construct system and user prompts for
generating technical documentation via AWS Bedrock (Claude).

**Validates: Requirements 6.1, 6.2, 6.3, 6.5**
"""

from typing import Dict, List
import sys
import os

# Add shared modules to path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'shared'))

from shared.models import AnalysisResult, CodeChunk


def build_system_prompt() -> str:
    """
    Build system prompt with role definition in French.
    
    The system prompt defines the AI's role as a technical documentation expert
    specializing in software architecture and development.
    
    Returns:
        str: System prompt in French defining the role
        
    **Validates: Requirements 6.1**
    """
    return """Tu es un expert en architecture logicielle et en développement Swift/iOS. 
Tu analyses les changements de code introduits dans les Pull Requests et génères une documentation technique claire, structurée et complète.

Ton rôle est de :
- Analyser l'architecture, s'assurer qu'elle respecte bien la clean architecture et les principes S.O.L.I.D
- Analyser les modifications de code et identifier leur impact
- Expliquer les changements de manière technique mais accessible
- Identifier les impacts architecturaux et les dépendances
- Créer des diagrammes Mermaid pertinents pour visualiser l'architecture
- Signaler les points d'attention et les risques potentiels

Tu dois produire une documentation en français, bien structurée en Markdown, avec des sections claires et des exemples de code formatés."""


def build_user_prompt(
    pr_title: str,
    pr_description: str,
    analysis_result: AnalysisResult
) -> str:
    """
    Build user prompt including PR details, files, and diffs.
    
    The user prompt contains:
    - PR title and description
    - Summary of changes (files modified, lines added/deleted)
    - List of modified files with their diffs
    - Code chunks for context
    - Instructions for required documentation sections
    - Markdown format requirements
    
    Args:
        pr_title: Title of the Pull Request
        pr_description: Description/body of the Pull Request
        analysis_result: Analysis result containing diffs, chunks, and summary
        
    Returns:
        str: Complete user prompt with all context and instructions
        
    **Validates: Requirements 6.2, 6.3, 6.5**
    """
    summary = analysis_result.summary
    
    # Build the prompt sections
    prompt_parts = []
    
    # Header with PR information
    prompt_parts.append("# Analyse de Pull Request\n")
    prompt_parts.append(f"## Titre de la PR\n{pr_title}\n")
    
    if pr_description and pr_description.strip():
        prompt_parts.append(f"## Description de la PR\n{pr_description}\n")
    
    # Summary of changes
    prompt_parts.append("## Résumé des modifications\n")
    prompt_parts.append(f"- **Fichiers modifiés** : {summary.total_files}")
    prompt_parts.append(f"- **Lignes ajoutées** : +{summary.total_lines_added}")
    prompt_parts.append(f"- **Lignes supprimées** : -{summary.total_lines_deleted}\n")
    
    # List of modified files
    prompt_parts.append("## Fichiers modifiés\n")
    for file_path in summary.file_paths:
        prompt_parts.append(f"- `{file_path}`")
    prompt_parts.append("")
    
    # Diffs for each file
    prompt_parts.append("## Différences de code (git diff)\n")
    for file_path, diff_content in analysis_result.file_diffs.items():
        prompt_parts.append(f"### Fichier : `{file_path}`\n")
        prompt_parts.append("```diff")
        prompt_parts.append(diff_content)
        prompt_parts.append("```\n")
    
    # Code chunks for additional context
    if analysis_result.code_chunks:
        prompt_parts.append("## Contexte du code\n")
        
        # Group chunks by file
        chunks_by_file: Dict[str, List[CodeChunk]] = {}
        for chunk in analysis_result.code_chunks:
            if chunk.file_path not in chunks_by_file:
                chunks_by_file[chunk.file_path] = []
            chunks_by_file[chunk.file_path].append(chunk)
        
        for file_path, chunks in chunks_by_file.items():
            prompt_parts.append(f"### Fichier : `{file_path}`\n")
            
            for chunk in chunks:
                if chunk.total_chunks > 1:
                    prompt_parts.append(
                        f"**Partie {chunk.chunk_index + 1}/{chunk.total_chunks}** "
                        f"(lignes {chunk.start_line}-{chunk.end_line}):\n"
                    )
                else:
                    prompt_parts.append(f"**Contenu complet** (lignes {chunk.start_line}-{chunk.end_line}):\n")
                
                # Detect file extension for syntax highlighting
                file_ext = file_path.split('.')[-1] if '.' in file_path else ''
                language_map = {
                    'swift': 'swift',
                    'py': 'python',
                    'js': 'javascript',
                    'ts': 'typescript',
                    'java': 'java',
                    'kt': 'kotlin',
                    'go': 'go',
                    'rs': 'rust',
                    'md': 'markdown',
                    'yml': 'yaml',
                    'yaml': 'yaml',
                    'json': 'json'
                }
                language = language_map.get(file_ext, '')
                
                prompt_parts.append(f"```{language}")
                prompt_parts.append(chunk.content)
                prompt_parts.append("```\n")
    
    # Instructions for documentation generation
    prompt_parts.append("---\n")
    prompt_parts.append("## Instructions de génération de documentation\n")
    prompt_parts.append(
        "Génère une documentation technique complète en français pour cette Pull Request. "
        "La documentation doit être structurée en Markdown avec les sections suivantes :\n"
    )
    
    prompt_parts.append("### Sections requises :\n")
    prompt_parts.append("1. **Résumé des changements** : Vue d'ensemble concise des modifications")
    prompt_parts.append("2. **Description technique détaillée** : Explication approfondie des changements de code")
    prompt_parts.append("3. **Impact sur l'architecture** : Analyse de l'impact sur l'architecture globale du projet")
    prompt_parts.append(
        "4. **Diagrammes** : Diagrammes Mermaid pertinents (diagrammes de classes, de séquence, "
        "ou de composants) si les changements affectent l'architecture"
    )
    prompt_parts.append(
        "5. **Points d'attention** : Risques potentiels, dépendances, points à surveiller lors de la revue\n"
    )
    
    prompt_parts.append("### Format Markdown requis :\n")
    prompt_parts.append("- Utilise des titres de niveau 2 (##) pour les sections principales")
    prompt_parts.append("- Utilise des blocs de code avec triple backticks (```) et l'identifiant de langage approprié")
    prompt_parts.append("- Pour les diagrammes Mermaid, utilise : ```mermaid")
    prompt_parts.append("- Utilise des listes à puces pour énumérer les points")
    prompt_parts.append("- Utilise du texte en gras (**texte**) pour mettre en évidence les éléments importants")
    prompt_parts.append("- Assure-toi que le Markdown est valide et bien formaté\n")
    
    prompt_parts.append("Génère maintenant la documentation complète en suivant ces instructions.")
    
    return "\n".join(prompt_parts)
