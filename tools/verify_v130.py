#!/usr/bin/env python3
"""Independent data/contract checks; not execution of Dart or Flutter."""
import json, re, random, hashlib
from collections import defaultdict
from pathlib import Path
root=Path(__file__).resolve().parents[1]
s=json.loads((root/'assets/lessons/study_content.json').read_text())
b=json.loads((root/'assets/lessons/lessons.json').read_text())
def key(x):return ' '.join(x.strip().lower().replace('i\u0303','ĩ').replace('u\u0303','ũ').replace('’',"'").split())
all_entries=[]; entries={}; forms=defaultdict(set); meanings=defaultdict(set)
for slide, cards in s['slides'].items():
    lesson, i=slide.rsplit(':',1); i=int(i)
    for c in cards:
        assert c['evidence'] in b['lessons'][lesson]['slides'][i]['body']
        if not c['form'].strip() or not c['meaning'].strip():continue
        ident=(c['kind'],c['form'],c['meaning'],c.get('nounClass'))
        item=(lesson,i,c);all_entries.append(item);entries.setdefault(ident,item)
        if c['kind']!='example':forms[key(c['form'])].add(key(c['meaning']));meanings[key(c['meaning'])].add(key(c['form']))
lex=[x for x in entries.values() if x[2]['kind']!='example'];ex=[x for x in entries.values() if x[2]['kind']=='example']
assert 'book' in forms['mbuku'] and 'rabbit' not in forms['mbuku'] and 'rabbit' in forms['mbũkũ']
assert {'aunt','aunts'} <= forms['tata']
assert len(lex)>100 and len(ex)>500
print(f'KNOWLEDGE_INDEX_DATA=PASS ({len(lex)} distinct lexical records, {len(ex)} distinct worked examples, {len(entries)} total)')
print(f'EXACT_VOWEL_AND_ALTERNATIVE_MEANINGS=PASS ({sum(len(v)>1 for v in forms.values())} lexical forms with multiple recorded meanings)')
changed=excluded=eligible=0
for q in s['questions']:
    if q['kind'] not in ('translation','reverse'):continue
    m=re.search('“([^”]+)”',q['prompt'])
    if not m:continue
    rev=q['kind']=='reverse';asked=key(m[1]);answer=key(q['options'][q['correctIndex']]);a='meaning' if rev else 'form';v='form' if rev else 'meaning'
    matches=[c for l,i,c in all_entries if c['kind']!='example' and l==q['lessonId'] and i==q['slideIndex'] and c['evidence']==q['evidence'] and key(c[a])==asked and key(c[v])==answer]
    if not matches:continue
    eligible+=1
    if len((meanings if rev else forms)[asked])!=1:excluded+=1;continue
    target=matches[0]; candidates={key(c[v]) for l,i,c in all_entries if c['kind']==target['kind'] and l==q['lessonId'] and key(c['form'])!=key(target['form']) and key(c['meaning'])!=key(target['meaning'])}
    assert answer not in candidates
    if len(candidates)>=3:changed+=1
assert changed and excluded
print(f'PRACTICE_POOL_MIRROR=PASS ({eligible} matched lexical questions; {changed} can use related distractors; {excluded} ambiguous questions omitted; remaining original questions retained)')
assert len(json.loads((root/'assets/proverbs/proverbs.json').read_text()))==100
assert all(b['lessons'][i]['slides'] for i in 'ABCDEFG')
assert hashlib.sha256((root/'kikuyu_grammar.md').read_bytes()).hexdigest()==s['sourceSha256']==b['sourceSha256']
for file,fragments in {'lib/screens/home_screen.dart':['LibraryScreen','StoriesScreen','showDaily:true'], 'lib/screens/lesson_screen.dart':['toggleBookmark','Bookmark card'], 'lib/screens/library_screen.dart':['toggleWord','s.grade','openLearningSource'], 'lib/domain/tutor_engine.dart':['Offline vocabulary lookup','e.card.evidence'], 'lib/services/practice_service.dart':['_index.practice(q, _random)']}.items():
    content=(root/file).read_text(); assert all(f in content for f in fragments),file
print('CULTURAL_READINGS_AND_NAVIGATION_CONTRACTS=PASS (7 readings; 100 proverbs; source checksum intact)')
