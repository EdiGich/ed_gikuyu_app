#!/usr/bin/env python3
"""Independent verification against the supplied Markdown (not generator helpers)."""
import hashlib
import json
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
source = (root / 'kikuyu_grammar.md').read_bytes()
lines = source.decode('utf-8').splitlines(keepends=True)
bundle = json.loads((root / 'assets/lessons/lessons.json').read_text())
path = json.loads((root / 'assets/curriculum/grammar_path.json').read_text())
content = json.loads((root / 'assets/curriculum/grammar_content.json').read_text())

def walk(nodes):
    for n in nodes:
        yield n['id']
        yield from walk(n['children'])

ids = [i for chapter in path['chapters'] for i in walk(chapter['topics'])]
assert len(ids) == len(set(ids)) == 184
assert set(ids) == {k for k,v in bundle['lessons'].items() if not v['referenceOnly']}
assert set(bundle['lessons']) == {s['id'] for s in content['sections']}
assert hashlib.sha256(source).hexdigest() == bundle['sourceSha256'] == content['sourceSha256']
all_slides = [s for lesson in bundle['lessons'].values() for s in lesson['slides']]
cursor = 1
for s in all_slides:
    assert s['startLine'] == cursor and s['endLine'] >= cursor
    expected = ''.join(lines[cursor-1:s['endLine']])
    assert expected == s['sourceText']
    display = ''.join(l for l in expected.splitlines(keepends=True) if not re.fullmatch(r'\s*(?:<!-- PDF page \d+ -->|```(?:text)?)\s*', l)).strip('\n')
    # The bundled generator also removes known page headers, standalone page
    # numbers and pure uppercase gloss rows, then normalizes blank lines.
    headers = {'Phonology','Nouns and Noun Phrases','Verbs','Grammatical Relations','Clause Combining','Texts','Glossing Abbreviations','Acknowledgements','Preface','List of Tables','List of Figures','Orthography','References','Appendices','Glossed Sample Texts'}
    def retained(line):
        text = line.strip()
        if re.fullmatch(r'\d+', text): return False
        if any(re.fullmatch(re.escape(h)+r'\s+\d+', text) for h in headers): return False
        if re.search(r'\.{4,}',line) and not re.search(r'[a-z]',line): return False
        if not re.search(r'[a-z]',line) and re.search(r'(?:^|\s)[A-Z]{2,}\d*[-.][A-Z]{2,}',line) and len(re.findall(r'[A-Z]{2,}\d*[-.][A-Z]{2,}',line)) >= 2: return False
        return True
    display = re.sub(r'\n{3,}', '\n\n', '\n'.join(line for line in display.splitlines() if retained(line))).strip()
    assert s['body'] == display and display.strip(), (s['startLine'],s['endLine'])
    cursor = s['endLine'] + 1
assert cursor == len(lines) + 1
assert ''.join(s['sourceText'] for s in all_slides).encode() == source
for k in 'ABCDEFG':
    slides = bundle['lessons'][k]['slides']
    assert re.search(fr'^\s*Appendix {k}\s*$', '\n'.join(s['body'] for s in slides), re.M)
    for other in 'ABCDEFG':
        if other != k:
            assert not re.search(fr'^\s*Appendix {other}\s*$', '\n'.join(s['body'] for s in slides), re.M)
example = next(s['body'] for s in bundle['lessons']['1.1.1']['slides'] if 'mbũtũ' in s['body'])
assert all(word in example for word in ('tua', 'kua', 'mbũtũ', 'mbũkũ', 'mata', 'maka'))
print(f'INDEPENDENT_SOURCE_ROUND_TRIP=PASS ({len(lines)} lines, {len(source)} bytes)')
print(f'PATH_IDS=PASS ({len(ids)} topics; {len(bundle["lessons"])} total sections)')
print(f'DISPLAY_COVERAGE=PASS ({len(all_slides)} slides)')
print('APPENDIX_ISOLATION=PASS MINIMAL_PAIR_REGRESSION=PASS')
