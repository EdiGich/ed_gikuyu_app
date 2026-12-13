#!/usr/bin/env python3
"""Slice the Gĩkũyũ sketch grammar into per-section excerpt files.

usage: python tools/extract_excerpts.py kikuyu_grammar.md assets/curriculum/curriculum.json assets/grammar/excerpts
Each lesson lists `sourceSections` (e.g. "2.2.4.1"). We copy that section's text
(up to the next heading of equal/shallower depth) so Gemini can be grounded on it.
"""
import json, re, sys, pathlib

MAX_CHARS = 6000  # keep prompts small; the model only needs the tables + a few examples

def find_heading(lines, sec):
    pat = re.compile(rf'^\s*{re.escape(sec)}\s+[A-Z]')
    for i, l in enumerate(lines):
        if pat.match(l) and '.....' not in l:
            return i
    return None

def slice_section(lines, sec):
    start = find_heading(lines, sec)
    if start is None:
        return None
    depth = sec.count('.')
    nxt = re.compile(r'^\s*(\d+(?:\.\d+)*)\s+[A-Z]')
    end = len(lines)
    for j in range(start + 1, len(lines)):
        m = nxt.match(lines[j])
        if m and '.....' not in lines[j] and m.group(1).count('.') <= depth and m.group(1) != sec:
            end = j
            break
    text = '\n'.join(lines[start:end])
    text = re.sub(r'<!-- PDF page \d+ -->|```text|```', '', text)
    text = re.sub(r'\n{3,}', '\n\n', text).strip()
    return text[:MAX_CHARS]

def main(grammar, cur, out):
    lines = pathlib.Path(grammar).read_text(encoding='utf8').splitlines()
    curriculum = json.loads(pathlib.Path(cur).read_text(encoding='utf8'))
    outdir = pathlib.Path(out); outdir.mkdir(parents=True, exist_ok=True)
    secs = sorted({s for u in curriculum['units'] for l in u['lessons'] for s in l.get('sourceSections', [])})
    missing = []
    for s in secs:
        if s == 'Orthography':
            i = next(i for i, l in enumerate(lines) if l.strip() == 'Orthography')
            t = '\n'.join(lines[i:i + 40])
        else:
            t = slice_section(lines, s)
        if not t:
            missing.append(s); continue
        (outdir / f'{s}.txt').write_text(t, encoding='utf8')
        print(f'{s:10} {len(t):5} chars')
    if missing:
        print('MISSING:', missing); sys.exit(1)

if __name__ == '__main__':
    main(*sys.argv[1:4])