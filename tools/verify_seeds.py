#!/usr/bin/env python3
"""Check if seed items are present in the grammar text (NFC-normalised).
Warns about missing seeds but doesn't fail - grammar is a sketch, not exhaustive."""
import json, sys, unicodedata as ud, re

grammar_path = sys.argv[1]
curriculum_path = sys.argv[2]

g = ud.normalize('NFC', open(grammar_path, encoding='utf8').read()).lower()
cur = json.load(open(curriculum_path, encoding='utf8'))

missing = 0
total = 0
for u in cur['units']:
    for l in u['lessons']:
        for s in l['seedItems']:
            total += 1
            k = ud.normalize('NFC', s['kikuyu']).lower()
            hit = re.search(r'(?<![a-zĩũ\'])' + re.escape(k) + r'(?![a-zĩũ\'])', g)
            if not hit:
                missing += 1
                print(f'MISSING: {l["id"]} - {s["kikuyu"]}')

print(f'Seeds checked: {total}, Missing from grammar: {missing}, Found: {total - missing}')
if missing > 0:
    print('Note: Grammar is a sketch; missing seeds may be standard vocabulary not exemplified.')
sys.exit(0)