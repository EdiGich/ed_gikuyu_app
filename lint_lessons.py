#!/usr/bin/env python3
"""Report readability problems in assets/lessons/lessons.json.
usage: python tools/lint_lessons.py assets/lessons/lessons.json [CATEGORY ...]
Slide numbers are the ones shown in the viewer ("n / total"): 1 = intro slide, first book slide = 2.
Goal of the QA pass: every category below reaches 0 (or is explained)."""
import json, re, sys, collections

SPECIAL = re.compile(r'[ɾɣβɔɛɸʒɲɹ✓∅]|\u0325|\u0300')
cats = collections.defaultdict(lambda: collections.defaultdict(list))

def add(c, lid, pg): cats[c][lid].append(pg)

def lint(path):
    L = json.load(open(path, encoding='utf8'))['lessons']
    for lid, v in L.items():
        if not v['slides']: add('EMPTY_LESSON', lid, 1)
        if len(v['slides']) > 14: add('LONG_LESSON', lid, len(v['slides']))
        for i, s in enumerate(v['slides']):
            pg = i + 2
            if s['t'] == 'text':
                b = s['body']
                if b[:1].islower() or re.search(r'\S {4,}\S', b): add('TEXT_LISTLIKE', lid, pg)
                if re.search(r'Class \d+:.*Class \d+:', b): add('TEXT_LISTLIKE', lid, pg)
                if len(b) >= 500: add('LONG_TEXT', lid, pg)
                if re.search(r'\s[a-d]\)\s|\b1\)\s', b): add('INLINE_LIST', lid, pg)
                if SPECIAL.search(b): add('SPECIAL_GLYPH', lid, pg)
                if len(b) < 45: add('ORPHAN_LINE', lid, pg)
            elif s['t'] == 'examples':
                for e in s['items']:
                    raw = e.get('raw')
                    if raw:
                        t = ' '.join([e['k']] + raw)
                        if len(re.findall(r'‘[^’]*’', t)) >= 2 and not re.search(r' = | \+ ', t): add('WORDLIST', lid, pg)
                        elif re.search(r' = | \+ |→', t): add('DERIVATION', lid, pg)
                        else: add('MULTILINE_EXAMPLE', lid, pg)
                        if SPECIAL.search(t): add('SPECIAL_GLYPH', lid, pg)
                    else:
                        if 'm' in e and len(e['m'].split()) != len(e['g'].split()): add('MISALIGNED', lid, pg)
                        if not e['tr']: add('NO_TRANSLATION', lid, pg)
                    if e['tr'] and e['tr'].count("'") % 2: add('UNCLOSED_QUOTE', lid, pg)
            elif s['t'] == 'table':
                if max(len(l) for l in s['lines']) > 70: add('TABLE_WIDE', lid, pg)
                if not s['caption']: add('TABLE_NO_CAPTION', lid, pg)
                if len(s['lines']) > 30: add('TABLE_LONG', lid, pg)
                if SPECIAL.search(''.join(s['lines'])): add('SPECIAL_GLYPH', lid, pg)

if __name__ == '__main__':
    lint(sys.argv[1]); want = set(sys.argv[2:])
    for c in sorted(cats):
        if want and c not in want: continue
        m = cats[c]
        print(f'\n{c}: {sum(len(set(x)) for x in m.values())} slides in {len(m)} lessons')
        print('  ' + '; '.join(f'{k}:{",".join(str(p) for p in sorted(set(v)))}' for k, v in m.items()))
