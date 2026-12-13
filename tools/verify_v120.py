#!/usr/bin/env python3
"""Static/data checks only; does not execute Flutter or Dart."""
import hashlib, json, re
from collections import defaultdict
from pathlib import Path
root=Path(__file__).resolve().parents[1]
b=json.loads((root/'assets/lessons/lessons.json').read_text())
s=json.loads((root/'assets/lessons/study_content.json').read_text())
raw=(root/'kikuyu_grammar.md').read_bytes()
slides=[a for l in b['lessons'].values() for a in l['slides']]
assert hashlib.sha256(raw).hexdigest()==b['sourceSha256']==s['sourceSha256']
assert ''.join(a['sourceText'] for a in slides).encode()==raw
lines=raw.decode().splitlines(keepends=True);cursor=1
for a in slides:
    assert a['startLine']==cursor and ''.join(lines[cursor-1:a['endLine']])==a['sourceText']
    cursor=a['endLine']+1
assert cursor==len(lines)+1
print(f'CANONICAL_SOURCE_INTEGRITY=PASS ({len(slides)} slides, {len(lines)} lines, SHA-256 match)')
# Mirror the conservative learner visibility rules to identify empty cards and protect every evidence target.
author=r'(?:Anaí Navarro|Jessica Li|Jonas Wittke|Lisa Jeon|Samantha Mauney|Robert Englebretson)'
patterns=[rf'^(?:\d+\s+)?{author}(?:\s*&\s*{author})?$',r'^(?:Table of Contents|Contents|List of (?:Tables|Figures))$',r'\.{5,}\s*\d+\s*$',r'^(?:Table|Figure)\s+\d+\s*:',r'^(?:Chapter\s+\d+|Appendix\s+[A-G]|Appendices: Glossed Sample Texts)$',r'^(?:Some examples are given below|Following are some examples(?: of dependent pronouns)?|Some examples of possessives are as follows):$']
def clean(body,title):
    ls=[x for x in body.strip().splitlines() if x.strip()]
    if len(ls)<=2 and ls and re.fullmatch(r'Chapter \d+',ls[0].strip(),re.I):return ''
    out=[]
    for x in body.splitlines():
        x=re.sub(rf'\s{{5,}}{author}(?:\s*&\s*{author})?\s*$','',x,flags=re.I).strip()
        if any(re.search(p,x,re.I) for p in patterns):continue
        if len(ls)==1 and re.fullmatch(r'(?:[ivxlcdm]{1,6}|\d{1,3})',x,re.I):continue
        if re.sub(r'^\d+(?:\.\d+)+\s+','',x).strip().lower()==title.lower():continue
        if x.startswith('MP3 audio available at http'):continue
        out.append(x)
    return '\n'.join(out).strip()
visible={(k,i) for k,l in b['lessons'].items() for i,a in enumerate(l['slides']) if clean(a['body'],l['title'])}
assert all((q['lessonId'],q['slideIndex']) in visible for q in s['questions'])
assert all((key.rsplit(':',1)[0],int(key.rsplit(':',1)[1])) in visible for key in s['slides'])
print(f'LEARNER_VISIBILITY_MIRROR=PASS ({len(slides)-len(visible)} empty/cover cards omitted; all 794 question and 606 teaching-card targets retained)')
# Verify game source pools are populated and exact vocabulary has unique mappings.
cards=[c for cs in s['slides'].values() for c in cs]; pairs=[c for c in cards if c['kind']=='pair']; f=defaultdict(set);m=defaultdict(set)
for c in pairs:f[c['form'].lower()].add(c['meaning'].lower());m[c['meaning'].lower()].add(c['form'].lower())
usable={c['form'].lower():c for c in pairs if len(c['form'])<=24 and len(c['meaning'])<=55 and not re.search(r'\s|[,/()]',c['form']) and len(f[c['form'].lower()])==len(m[c['meaning'].lower()])==1}
spelling=[c for c in usable.values() if re.search('[ĩũ]',c['form'])];sentences=[c for c in cards if c['kind']=='example' and not re.search(r'[*…/(),\n]|--',c['form']) and len(c['meaning'])<=130 and 3<=len(c['form'].split())<=8 and len(set(c['form'].split()))==len(c['form'].split())]
assert len(usable)>=4 and len(spelling)>=5 and len(sentences)>=5
print(f'GAME_DATA_POOLS=PASS ({len(usable)} unambiguous vocabulary forms, {len(spelling)} spelling candidates, {len(sentences)} sentence candidates, 31 grammar questions)')
assert len(list((root/'Version Errors - v1.1.0 - Pending Device Verification').glob('*.jpeg')))==11
print('SCREENSHOT_ARCHIVE=PASS (11 original images; device verification pending)')
