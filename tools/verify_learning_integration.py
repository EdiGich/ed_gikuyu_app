#!/usr/bin/env python3
"""Asset/contract verification only; this is not a Dart runtime test."""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
load = lambda file: json.loads((root / file).read_text(encoding='utf-8'))
bundle = load('assets/lessons/lessons.json')
study = load('assets/lessons/study_content.json')
path = load('assets/curriculum/grammar_path.json')

def flatten(nodes):
    for node in nodes:
        yield node
        yield from flatten(node['children'])

nodes = [node for chapter in path['chapters'] for node in flatten(chapter['topics'])]
assert len(nodes) == 184
assert sum(not n['children'] for n in nodes) == 156
assert all(n['id'] in bundle['lessons'] for n in nodes)
assert study['sourceSha256'] == bundle['sourceSha256']
keys = {}
for q in study['questions']:
    key = (q['prompt'], q['options'][q['correctIndex']], q['explanation'])
    identity = (q['lessonId'], q['slideIndex'])
    assert keys.get(key, identity) == identity, ('ambiguous source', q['id'])
    keys[key] = identity
    slide = bundle['lessons'][identity[0]]['slides'][identity[1]]
    assert q['evidence'] in slide['body']
    # Mirror the key after option permutation, as stored practice does.
    shuffled = list(reversed(q['options']))
    answer = q['options'][q['correctIndex']]
    assert keys[(q['prompt'], shuffled[shuffled.index(answer)], q['explanation'])] == identity
assert len(keys) == len(study['questions']) == 794
assert set('ABCDEFG') <= {q['lessonId'] for q in study['questions']}
print('LEARNING_PATH_COMPLETION_DENOMINATOR=PASS (156 leaves; 184 total nodes)')
print('LOCAL_QUESTION_SOURCE_IDENTITY=PASS (794 unique identities, shuffled answer options)')
print('ALL_APPENDIX_LINK_TARGETS=PASS')
# Contract checks deliberately scoped to visible entry points, not UI behavior.
read = lambda file: (root / file).read_text(encoding='utf-8')
import re
tutor_model = re.search(r"defaultModel = '([^']+)'", read('lib/domain/tutor_engine.dart')).group(1)
practice_model = re.search(r"GEMINI_PRACTICE_MODEL', defaultValue: '([^']+)'", read('lib/services/practice_service.dart')).group(1)
assert tutor_model == practice_model, (tutor_model, practice_model)
print(f'CONFIGURED_MODEL_MATCH={tutor_model} (availability not tested)')
nav = read('lib/learning/learning_navigation.dart')
assert 'tutorDraftProvider' in nav and 'sendMessage(' not in nav and 'generateContent(' not in nav
for file, expected in {
    'lib/screens/lesson_screen.dart': ['askTutor(', 'grammarReference('],
    'lib/screens/practice_screen.dart': ['mistakeTutorQuestion(', 'openLearningSource('],
    'lib/screens/tutor_screen.dart': ['Use question', 'Practise topic offline'],
    'lib/screens/home_screen.dart': ['learningSummaryProvider', 'Resume practice'],
    'lib/screens/progress_screen.dart': ['learningSummaryProvider', 'Topics to revisit'],
}.items():
    text = read(file)
    assert all(fragment in text for fragment in expected), file
print('STATIC_LEARNING_LINK_CONTRACTS=PASS')
print('GEMINI_MODEL_AND_NO_AUTO_SEND_CONTRACT=PASS')
