#!/usr/bin/env python3
"""Independent offline content and known regression checks (does not import builder)."""
import json
from pathlib import Path
from collections import Counter
root=Path(__file__).resolve().parents[1]
bundle=json.loads((root/'assets/lessons/lessons.json').read_text())
study=json.loads((root/'assets/lessons/study_content.json').read_text())
assert study['sourceSha256']==bundle['sourceSha256']
assert study['version']==1
for key,cards in study['slides'].items():
    lid,index=key.split(':')
    lesson=bundle['lessons'][lid]
    assert not lesson['referenceOnly']
    body=lesson['slides'][int(index)]['body']
    assert cards
    for c in cards:
        assert c['evidence'] in body and c['form'] and c['meaning']
        if c['kind']=='numeral':
            assert lid=='2.2.4.1' and 'NUM.           STEM' in body
        if c['kind']=='example':
            assert c['form'] in c['evidence'] and c['meaning'] in c['evidence']
ids=set(); prompts=set()
for q in study['questions']:
    assert q['id'] not in ids; ids.add(q['id'])
    key=(q['prompt'].casefold(),q['options'][q['correctIndex']].casefold())
    assert key not in prompts; prompts.add(key)
    body=bundle['lessons'][q['lessonId']]['slides'][q['slideIndex']]['body']
    assert q['evidence'] in body and q['evidence'] in q['explanation']
    assert q['prompt'].strip() and len(q['options'])==4
    assert 0<=q['correctIndex']<4 and len({x.casefold() for x in q['options']})==4
    assert all(x.strip() and not x.startswith('Option ') for x in q['options'])
assert [c['form'] for c in study['slides']['1.1.1:1'] if c['kind']=='pair']==['tua','kua','mbũtũ','mbũkũ','mata','maka']
assert all(any(q['lessonId']==k for q in study['questions']) for k in 'ABCDEFG')
assert len(study['questions'])>=750
print('STUDY_SOURCE_IDENTITY=PASS')
print('STRUCTURED_CARD_EVIDENCE=PASS')
print('QUESTION_EVIDENCE_AND_OPTIONS=PASS')
print('MINIMAL_PAIR_ORDER_AND_NUMERAL_TABLE=PASS')
print('ALL_SEVEN_APPENDIX_QUESTION_COVERAGE=PASS')
print('STRUCTURED_SLIDES=',len(study['slides']), 'CARDS=',sum(map(len,study['slides'].values())), 'QUESTIONS=',len(ids),'TOPICS=',len({q['lessonId'] for q in study['questions']}),sep='')
print('QUESTION_TYPES=',dict(Counter(q['kind'] for q in study['questions'])))
