#!/usr/bin/env python3
"""
Generate slide JSON from grammar content and curriculum structure.
Produces assets/curriculum/slides/{lessonId}.json and slide_index.json
"""

import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Any


def detect_slide_type(content: str, title: str, section_id: str) -> str:
    """Determine slide type from content patterns."""
    content_lower = content.lower()
    
    # Minimal pair tables / pronunciation discrimination
    if 'minimal pair' in content.lower() or 'minimal pair' in section_id.lower() or \
       re.search(r'\((?:[0-9]+)\)\s+\w+', content) and 'minimal' in content.lower():
        return 'minimalPair'
    
    # Tables with examples -> cloze or drill
    if '|' in content and ('---' in content or '|' in content[:200]):
        if 'correct' in content.lower() or 'answer' in content.lower():
            return 'drill'
        return 'cloze'
    
    # Questions with options
    if re.search(r'options?\s*[:\[]', content, re.IGNORECASE) or \
       'options' in content.lower() and '[' in content:
        return 'drill'
    
    # Cloze / fill-in-the-blank
    if 'cloze' in content.lower() or 'fill' in content.lower() and 'blank' in content.lower():
        return 'cloze'
    
    # Dialogue / conversation
    if 'dialogue' in content.lower() or 'conversation' in content.lower() or \
       'dialogue' in section_id:
        return 'dialogue'
    
    # Cultural / proverb
    if 'proverb' in content.lower() or 'cultural' in content.lower() or \
       'proverb' in section_id.lower():
        return 'cultural'
    
    # Review / summary
    if 'review' in content.lower() or 'summary' in content.lower() or \
       'summary' in section_id:
        return 'review'
    
    return 'concept'


def load_data():
    """Load grammar content and curriculum structure."""
    with open('assets/curriculum/grammar_content.json', 'r', encoding='utf-8') as f:
        grammar_content = json.load(f)
    
    with open('assets/curriculum/grammar_path.json', 'r', encoding='utf-8') as f:
        toc = json.load(f)
    
    return grammar_content, toc


def detect_slide_type(content: str, title: str, section_id: str) -> str:
    """Determine slide type from content patterns."""
    content_lower = content.lower()
    
    # Minimal pair tables / pronunciation discrimination
    if 'minimal pair' in content.lower() or 'minimal pair' in section_id.lower() or \
       re.search(r'\((?:[0-9]+)\)\s+\w+', content) and 'minimal' in content.lower():
        return 'minimalPair'
    
    # Tables with examples -> cloze or drill
    if '|' in content and ('---' in content or '|' in content[:200]):
        if 'correct' in content.lower() or 'answer' in content.lower():
            return 'drill'
        return 'cloze'
    
    # Questions with options
    if re.search(r'options?\s*[:\[]', content, re.IGNORECASE) or \
       'options' in content.lower() and '[' in content:
        return 'drill'
    
    # Cloze / fill-in-the-blank
    if 'cloze' in content.lower() or 'fill' in content.lower() and 'blank' in content.lower():
        return 'cloze'
    
    # Dialogue / conversation
    if 'dialogue' in content.lower() or 'conversation' in content.lower() or \
       'dialogue' in section_id:
        return 'dialogue'
    
    # Cultural / proverb
    if 'proverb' in content.lower() or 'cultural' in content.lower() or \
       'proverb' in section_id.lower():
        return 'cultural'
    
    # Review / summary
    if 'review' in content.lower() or 'summary' in content.lower() or \
       'summary' in section_id:
        return 'review'
    
    return 'concept'


def generate_slides_for_section(section: dict) -> List[dict]:
    """Generate slides for a single grammar section."""
    slides = []
    section_id = section['id']
    title = section['title']
    content = section['content']
    
    slide_type = detect_slide_type(section['content'], section['title'], section['id'])
    
    # For long content, split into multiple concept slides
    if len(section['content']) > 1500 and slide_type == 'concept':
        paragraphs = [p.strip() for p in section['content'].split('\n\n') if p.strip()]
        chunks = []
        current = []
        current_len = 0
        for p in paragraphs:
            if current_len + len(p) > 1200 and current:
                chunks.append('\n\n'.join(current))
                current = [p]
                current_len = len(p)
            else:
                current.append(p)
                current_len += len(p)
        if current:
            chunks.append('\n\n'.join(current))
        
        slides = []
        for i, chunk in enumerate(chunks):
            slides.append({
                'id': f"{section['id']}_slide{i+1}",
                'lessonId': section['id'],
                'order': i,
                'type': 'concept',
                'title': section['title'] if i == 0 else '',
                'contentMarkdown': chunk,
                'grammarRef': section['id'],
                'xpReward': 5,
            })
        return slides
    
    # Single slide for other types or short content
    slide_type = detect_slide_type(section['content'], section['title'], section['id'])
    return [{
        'id': f"{section['id']}_slide1",
        'lessonId': section['id'],
        'order': 0,
        'type': slide_type,
        'title': section['title'],
        'contentMarkdown': section['content'],
        'grammarRef': section['id'],
        'xpReward': 10,
    }]


def generate_all_lessons():
    """Generate all lesson files from grammar content."""
    # Load data
    with open('assets/curriculum/grammar_content.json', 'r', encoding='utf-8') as f:
        grammar_content = json.load(f)
    
    with open('assets/curriculum/grammar_path.json', 'r', encoding='utf-8') as f:
        toc = json.load(f)
    
    # Create output directory
    slides_dir = Path('assets/curriculum/slides')
    slides_dir.mkdir(parents=True, exist_ok=True)
    
    all_lessons = []
    slide_index = {}
    
    for section in grammar_content['sections']:
        # Only process leaf nodes that have content
        if not section['content'].strip():
            continue
            
        lesson_data = {
            'lessonId': section['id'],
            'title': section['title'],
            'slides': [],
        }
        
        slide_type = detect_slide_type(section['content'], section['title'], section['id'])
        
        if len(section['content']) > 1500:
            # Split long content into multiple slides
            paragraphs = [p.strip() for p in section['content'].split('\n\n') if p.strip()]
            chunks = []
            current = []
            current_len = 0
            for p in paragraphs:
                if current_len + len(p) > 1200 and current:
                    chunks.append('\n\n'.join(current))
                    current = [p]
                    current_len = len(p)
                else:
                    current.append(p)
                    current_len += len(p)
            if current:
                chunks.append('\n\n'.join(current))
            
            slides = []
            for i, chunk in enumerate(chunks):
                slides.append({
                    'id': f"{section['id']}_slide{i+1}",
                    'lessonId': section['id'],
                    'order': i,
                    'type': 'concept',
                    'title': section['title'] if i == 0 else '',
                    'contentMarkdown': chunk,
                    'grammarRef': section['id'],
                    'xpReward': 5,
                })
        else:
            # Single slide
            slide_type = detect_slide_type(section['content'], section['title'], section['id'])
            slides = [{
                'id': f"{section['id']}_slide1",
                'lessonId': section['id'],
                'order': 0,
                'type': slide_type,
                'title': section['title'],
                'contentMarkdown': section['content'],
                'grammarRef': section['id'],
                'xpReward': 10,
            }]
        
        lesson_data = {
            'lessonId': section['id'],
            'title': section['title'],
            'slides': slides,
            'totalSlides': len(slides),
        }
        
        # Write lesson file
        lesson_file = Path('assets/curriculum/slides') / f"{section['id']}.json"
        with open(lesson_file, 'w', encoding='utf-8') as f:
            json.dump(lesson_data, f, ensure_ascii=False, indent=1)
        
        all_lessons.append({
            'id': section['id'],
            'title': section['title'],
            'slideCount': len(slides),
        })
    
    # Write slide index
    index_file = Path('assets/curriculum/slides') / 'slide_index.json'
    with open(index_file, 'w', encoding='utf-8') as f:
        json.dump({
            'version': 1,
            'lessons': all_lessons,
        }, f, ensure_ascii=False, indent=1)
    
    print(f"Generated {len(all_lessons)} lessons with slides")


def main():
    generate_all_lessons()


if __name__ == '__main__':
    main()