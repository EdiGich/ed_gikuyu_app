#!/usr/bin/env python3
"""Convert current UI curriculum JSON to AGENT_PROMPT lesson-generation format.

Reads: assets/curriculum/v1/curriculum.json
Writes: assets/curriculum/curriculum.json
"""
import json, pathlib, re
from collections import OrderedDict

# Load current curriculum
src = pathlib.Path('assets/curriculum/v1/curriculum.json')
data = json.loads(src.read_text(encoding='utf8'))

# Map current modules to units (1-6)
unit_map = {
    'phonology-foundation': 1,
    'consonants-core': 2,
    'noun-classes-core': 3,
}

# Seed glosses extracted from kikuyu_grammar.md
SEED_GLOSSES = {
    # Unit 1: Phonology
    'ini': 'liver',
    'ĩnĩ': 'in/at/by',
    'mũno': 'much',
    'mũnõ': 'small (diminutive)',
    'kũra': 'to grow old',
    'kũrã': 'to run away',
    'mwega': 'good/thank you',
    'mwẽga': 'sharp/pointed',
    'mbũkũ': 'rabbit',
    'mboko': 'whips',
    'mbogo': 'buffalo',
    'thũra': 'hate',
    # Unit 2: Consonants
    'mbũri': 'goat',
    'ndũri': 'piercer',
    'njũri': 'always gets lost',
    'ngũũri': 'tweezer',
    'mbata': 'duck',
    'mata': 'saliva',
    'ndoro': 'mud',
    'toro': 'sleep',
    'mbogo': 'buffalo',
    'mboko': 'whips',
    'maitho': 'eyes',
    'maitũ': 'mother',
    'njogoo': 'rooster',
    'njũng\'ũa': '3-legged chair',
    'njina': 'burn me!',
    'nũgũ': 'monkey',
    'thũng\'ũa': 'ankle',
    'cina': 'burn!',
    # Unit 3: Noun Classes 1-2
    'mũndũ': 'person',
    'andũ': 'people',
    'mwarĩ': 'daughter',
    'arĩ': 'daughters',
    'mũtimia': 'woman',
    'atĩmia': 'women',
    'mũrimi': 'farmer',
    'arimi': 'farmers',
    'mũhana': 'child',
    'ciana': 'children',
    # Unit 4: Noun Classes 3-4
    'mũri': 'root',
    'mĩri': 'roots',
    'mũaki': 'fire',
    'mĩaki': 'fires',
    'mũtĩ': 'tree',
    'mĩtĩ': 'trees',
    'mũkwa': 'yam',
    'mĩkwa': 'yams',
    # Unit 5: Noun Classes 5-6
    'ihũa': 'flower',
    'mahũa': 'flowers',
    'rĩinabu': 'pineapple',
    'mainabu': 'pineapples',
    'rĩciria': 'thought',
    'meciria': 'thoughts',
    'rĩtũa': 'name',
    'marĩtũa': 'names',
    # Unit 6: Noun Classes 7-10
    'kĩimba': 'corpse',
    'cimba': 'corpses',
    'kĩboko': 'whip',
    'iboko': 'whips',
    'mbata': 'duck',
    'ndahi': 'grasshopper',
    'nyamũ': 'animal',
    'thia': 'antelope',
    'batĩ': 'party',
    'cerobu': 'shelf',
}

def get_gloss(kikuyu):
    return SEED_GLOSSES.get(kikuyu, '')

def infer_source_sections(module_id, lesson_order):
    sections_map = {
        'phonology-foundation': {
            1: ['1.2.1', '1.2.2', '1.2.3'],
            2: ['1.1.1', '1.1.5'],
            3: ['1.1.1', '1.2.2'],
        },
        'consonants-core': {
            1: ['1.1.1'],
        },
        'noun-classes-core': {
            1: ['2.1.1.1'],
            2: ['2.1.1.2'],
        },
    }
    return sections_map.get(module_id, {}).get(lesson_order, ['1.1'])

def infer_depends_on(module_id, lesson_order):
    deps = []
    if lesson_order > 1:
        # Same unit, previous lesson
        deps.append(f'u{unit_map.get(module_id, 1)}l{lesson_order-1}')
    return deps

def extract_seed_items(lesson, module_id):
    """Extract seed items from lesson vocab and cards."""
    seed_items = []
    vocab = lesson.get('vocab', [])
    cards = lesson.get('cards', [])
    
    for word in vocab:
        gloss = SEED_GLOSSES.get(word, '')
        if not gloss:
            # Try to find in cards
            for card in cards:
                examples = card.get('front', {}).get('examples', [])
                for ex in examples:
                    if ex.get('kikuyu') == word:
                        gloss = ex.get('english', '')
                        break
                if gloss:
                    break
        if not gloss:
            gloss = word  # fallback
        seed_items.append({'kikuyu': word, 'en': gloss})
    return seed_items

def get_card_types(lesson):
    card_types = ['vocab']
    for card in lesson.get('cards', []):
        ctype = card.get('type', '')
        if ctype == 'conceptReveal':
            card_types.append('grammar')
        elif ctype == 'dialogue':
            card_types.append('phrase')
        elif ctype == 'drill':
            card_types.append('cloze')
        elif ctype == 'minimalPair':
            card_types.append('sound')
        elif ctype == 'cultural':
            card_types.append('cultural')
    return list(dict.fromkeys(card_types))  # dedupe

def convert():
    units_out = []
    
    # Define all 6 units
    unit_defs = [
        {'id': 1, 'titleKikuyu': 'Matare ma Gĩkũyũ', 'titleEn': 'Sounds of Gĩkũyũ', 'titleSw': 'Sauti za Gĩkũyũ', 'level': 'A1'},
        {'id': 2, 'titleKikuyu': 'Matoki na Sauti Maalum', 'titleEn': 'Consonants & Special Sounds', 'titleSw': 'Matoki na Sauti Maalum', 'level': 'A1'},
        {'id': 3, 'titleKikuyu': 'Ngeli 1-2: Andũ', 'titleEn': 'Noun Classes 1-2: People', 'titleSw': 'Ngeli 1-2: Watu', 'level': 'A1'},
        {'id': 4, 'titleKikuyu': 'Ngeli 3-6', 'titleEn': 'Noun Classes 3-6', 'titleSw': 'Ngeli 3-6', 'level': 'A1'},
        {'id': 5, 'titleKikuyu': 'Ngeli 7-10', 'titleEn': 'Noun Classes 7-10', 'titleSw': 'Ngeli 7-10', 'level': 'A2'},
        {'id': 6, 'titleKikuyu': 'Mĩambo na Mĩendero', 'titleEn': 'Verbs & Sentences', 'titleSw': 'Mĩambo na Mĩendero', 'level': 'A2'},
    ]
    
    unit_map = {
        'phonology-foundation': 1,
        'consonants-core': 2,
        'noun-classes-core': 3,
    }
    
    for module in data['modules']:
        module_id = module['id']
        unit_num = unit_map.get(module_id)
        if not unit_num:
            continue
        unit_def = unit_defs[unit_num - 1]
        
        lessons_out = []
        for pos, lesson in enumerate(module['lessons'], 1):
            lesson_id = f'u{unit_num}l{pos}'
            
            # Extract seed items
            seed_items = extract_seed_items(lesson, module_id)
            
            # Card types
            card_types = get_card_types(lesson)
            
            # Card budget
            card_budget = len(seed_items) + 8
            
            # Needs native review
            needs_native = any(kw in lesson.get('titleEn', '').lower() for kw in ['greeting', 'market', 'number'])
            
            # Dependencies
            deps = infer_depends_on(module_id, pos)
            
            lessons_out.append({
                'id': lesson_id,
                'title': lesson['titleEn'],
                'objectives': [f"Learn: {lesson.get('concept', '')}"] if lesson.get('concept') else ["Practice vocabulary"],
                'sourceSections': infer_source_sections(module_id, pos),
                'seedItems': seed_items,
                'cardTypes': card_types,
                'cardBudget': card_budget,
                'needsNativeReview': needs_native,
                'dependsOn': deps,
                'teachingNotes': lesson.get('concept', ''),
            })
        
        units_out.append({
            'id': unit_num,
            'titleKikuyu': unit_def['titleKikuyu'],
            'titleEn': unit_def['titleEn'],
            'titleSw': unit_def['titleSw'],
            'level': unit_def['level'],
            'lessons': lessons_out,
        })
    
    # Add placeholder units 4, 5, 6 with minimal structure (to be authored later)
    for unit_num in [4, 5, 6]:
        unit_def = unit_defs[unit_num - 1]
        units_out.append({
            'id': unit_num,
            'titleKikuyu': unit_def['titleKikuyu'],
            'titleEn': unit_def['titleEn'],
            'titleSw': unit_def['titleSw'],
            'level': unit_def['level'],
            'lessons': [
                {
                    'id': f'u{unit_num}l1',
                    'title': unit_def['titleEn'] + ' - Lesson 1',
                    'objectives': ['TODO: Add objectives'],
                    'sourceSections': ['TODO'],
                    'seedItems': [],
                    'cardTypes': ['vocab'],
                    'cardBudget': 10,
                    'needsNativeReview': False,
                    'dependsOn': [],
                    'teachingNotes': 'TODO: Author this unit',
                }
            ],
        })
    
    output = {
        'version': 1,
        'orthography': {
            'rules': [
                'Use precomposed ĩ (U+0129) and ũ (U+0169), not combining tildes',
                'Use curly apostrophe ng\' (U+2019) for ng\', not straight apostrophe',
                'Never mark tone; standard orthography does not represent it',
                'Vowel length is phonemic but not written',
            ]
        },
        'units': units_out,
    }
    
    out_path = pathlib.Path('assets/curriculum/curriculum.json')
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(output, ensure_ascii=False, indent=2), encoding='utf8')
    total_lessons = sum(len(u['lessons']) for u in units_out)
    print(f'Written to {out_path}')
    print(f'Converted {len(units_out)} units, {total_lessons} lessons')
    print('NOTE: Units 4-6 have placeholder lessons - need manual authoring')

if __name__ == '__main__':
    convert()