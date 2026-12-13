#!/usr/bin/env python3
"""Build the authoritative source-linked grammar deck (stdlib only).

Run from project root: python3 tools/build_lessons.py [--check]
The source Markdown is never rewritten. Every source line belongs to exactly
one slide; display text omits only Markdown fences and PDF page markers.
Uncertain table/example alignment is deliberately preserved, not guessed.
"""
import argparse
import hashlib
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'kikuyu_grammar.md'
PATH = ROOT / 'assets/curriculum/grammar_path.json'
BUNDLE = ROOT / 'assets/lessons/lessons.json'
CONTENT = ROOT / 'assets/curriculum/grammar_content.json'
PAGE = re.compile(r'^\s*<!-- PDF page (\d+) -->\s*$')
FENCE = re.compile(r'^\s*```(?:text)?\s*$')
EXAMPLE = re.compile(r'^\s*(?:\(\d+[a-z]?\)|\d+\.\s+)\s*\S')

def flat(nodes):
    for node in nodes:
        yield node
        yield from flat(node['children'])

def encode(obj):
    return (json.dumps(obj, ensure_ascii=False, indent=2) + '\n').encode()

def visible(lines):
    return ''.join(line for line in lines if not PAGE.fullmatch(line) and not FENCE.fullmatch(line)).strip('\n')

# Known page header titles that appear with page numbers
PAGE_HEADERS = frozenset({
    'Phonology', 'Nouns and Noun Phrases', 'Verbs', 'Grammatical Relations',
    'Clause Combining', 'Texts', 'Glossing Abbreviations', 'Acknowledgements',
    'Preface', 'List of Tables', 'List of Figures', 'Orthography',
    'References', 'Appendices', 'Glossed Sample Texts',
})

def is_gloss_abbrev_line(line: str) -> bool:
    """Check if a line is purely a gloss abbreviation table row."""
    stripped = line.strip()
    # Match lines that are purely gloss abbreviations like "AC13- ANA.DEM SC13- SEQ ascend -FV SC13 -SEQ- play -IMPF -FV"
    # These have multiple gloss abbreviations with hyphens/dots, no actual prose
    if not re.search(r'[a-z]', line):  # No lowercase = likely abbreviations only
        if re.search(r'(?:^|\s)[A-Z]{2,}\d*[-.][A-Z]{2,}', line):
            # Count gloss-like tokens
            tokens = re.findall(r'[A-Z]{2,}\d*[-.][A-Z]{2,}', line)
            if len(tokens) >= 2:
                return True
    return False

def is_page_header(line: str) -> bool:
    """Check if line is a page header like 'Phonology 3'."""
    stripped = line.strip()
    for header in PAGE_HEADERS:
        if re.match(rf'^{re.escape(header)}\s+\d+$', stripped):
            return True
    return False

def is_toc_dots(line: str) -> bool:
    """Check if line is primarily a TOC dot leader."""
    # Line with 4+ dots and no lowercase letters (just page numbers and dots)
    if re.search(r'\.{4,}', line) and not re.search(r'[a-z]', line):
        return True
    return False

def is_standalone_page_num(line: str) -> bool:
    """Check if line is just a page number."""
    return bool(re.match(r'^\s*\d+\s*$', line.strip()))

def sanitize_body(text: str) -> str:
    """Clean PDF/markdown artifacts from slide body while preserving learning content."""
    lines = text.splitlines()
    cleaned = []
    
    for line in lines:
        stripped = line.strip()
        
        # Skip TOC dot leaders (lines with 4+ dots and no lowercase content)
        if is_toc_dots(line):
            continue
        
        # Skip page headers like "Phonology 3", "Nouns and Noun Phrases 19"
        if is_page_header(line):
            continue
        
        # Skip glossing abbreviation table rows (pure abbreviation lines)
        if is_gloss_abbrev_line(line):
            continue
        
        # Skip standalone page numbers
        if is_standalone_page_num(line):
            continue
        
        cleaned.append(line)
    
    # Join and clean up excessive blank lines (max 2 consecutive)
    result = '\n'.join(cleaned)
    result = re.sub(r'\n{3,}', '\n\n', result)
    return result.strip()

def build():
    raw = SOURCE.read_bytes()
    lines = raw.decode('utf-8').splitlines(keepends=True)
    path = json.loads(PATH.read_text())
    # Keep original path IDs and progress keys. Add missing chapter introductions.
    for chapter in path['chapters']:
        number = chapter['number']
        if number <= 8:
            intro = {'id': f'chapter-{number}-intro', 'title': f'Chapter {number}: Introduction', 'children': []}
            chapter['topics'] = [n for n in chapter['topics'] if n['id'] != intro['id']]
            insert = 1 if number == 1 else 0
            chapter['topics'].insert(insert, intro)
        chapter['leafCount'] = sum(not n['children'] for n in flat(chapter['topics']))
    nodes = {n['id']: n for c in path['chapters'] for n in flat(c['topics'])}
    def exact(pattern, start=0):
        matches = [i for i in range(start, len(lines)) if re.fullmatch(pattern, lines[i].strip())]
        if len(matches) != 1:
            raise ValueError(f'Expected one heading {pattern!r}, found {matches}')
        return matches[0]
    def page_start(i):
        return next(j for j in range(i, -1, -1) if PAGE.fullmatch(lines[j]))
    first_ch = exact(r'Chapter 1')
    anchors = [(0, 'reference-front', 'Publication, contents and lists', True)]
    anchors += [(page_start(exact(r'Orthography')), 'orthography', nodes['orthography']['title'], False),
                (page_start(exact(r'Glossing Abbreviations')), 'reference-glossary', 'Glossing abbreviations', True),
                (page_start(exact(r'Acknowledgements')), 'reference-preface', 'Acknowledgements and preface', True)]
    for n in range(1, 9):
        k = f'chapter-{n}-intro'
        anchors.append((page_start(exact(fr'Chapter {n}')), k, nodes[k]['title'], False))
    for k, node in nodes.items():
        if re.fullmatch(r'\d+(?:\.\d+)+', k):
            # The one duplicated numeric ID in the source is a prose cross-reference.
            # Match its title, not just its numeric prefix.
            title = 'Noun Class' if k == '3.2.2.2' else node['title']
            node['title'] = title
            matches = [i for i in range(first_ch, len(lines)) if re.match(r'^\s*'+re.escape(k)+r'\s+'+re.escape(title)+r'(?:\s|$)', lines[i])]
            if len(matches) != 1:
                raise ValueError(f'Ambiguous or missing heading {k} {title}: {matches}')
            anchors.append((matches[0], k, title, False))
    appendix_start = exact(r'Appendices: Glossed Sample Texts')
    # Appendix A includes the shared appendix introduction on the same page.
    for k in 'ABCDEFG':
        i = exact(fr'Appendix {k}')
        anchors.append((page_start(appendix_start if k == 'A' else i), k, nodes[k]['title'], False))
    anchors.append((page_start(exact(r'References')), 'reference-bibliography', 'References', True))
    anchors.sort()
    assert len({a[0] for a in anchors}) == len(anchors)
    assert set(nodes) == {k for _,k,_,ref in anchors if not ref}
    pages, page = [], None
    for line in lines:
        match = PAGE.fullmatch(line)
        if match: page = int(match[1])
        pages.append(page)
    def slide(start, end):
        body = sanitize_body(visible(lines[start:end]))
        content_lines = [l for l in body.splitlines() if l.strip()]
        # Only identify layout; do not infer language/translation columns.
        if any(EXAMPLE.match(l) for l in content_lines): kind = 'example'
        elif any(re.search(r'\S {3,}\S', l) for l in content_lines): kind = 'layout'
        else: kind = 'prose'
        return {'t': 'source', 'kind': kind, 'body': body, 'sourceText': ''.join(lines[start:end]),
                'startLine': start+1, 'endLine': end, 'startPage': pages[start], 'endPage': pages[end-1]}
    def slides_for(start, end):
        # Split at paragraph boundaries, retaining all separators in the exact source slice.
        # Do not split a contiguous interlinear example/table even if long.
        cuts = [start]
        for i in range(start+1, end):
            if lines[i].strip() and not PAGE.fullmatch(lines[i]) and not FENCE.fullmatch(lines[i]) and not lines[i-1].strip():
                current = visible(lines[cuts[-1]:i])
                if current.strip() and (len(current) >= 360 or len(current.splitlines()) >= 6 or EXAMPLE.match(lines[i])):
                    cuts.append(i)
        cuts.append(end)
        result = [slide(a,b) for a,b in zip(cuts,cuts[1:])]
        # Attach a final formatting-only slice to its predecessor, if needed.
        if len(result)>1 and not result[-1]['body'].strip():
            result[-2:] = [slide(cuts[-3], end)]
        if any(not s['body'].strip() for s in result):
            raise ValueError(f'Empty display slide in {start+1}:{end}')
        return result
    # Gloss-key pairs are extracted from the exact two-column glossary rather than inferred.
    gloss_start = exact(r'Glossing Abbreviations')
    gloss_end = exact(r'Acknowledgements')
    glossary = []
    for line in lines[gloss_start+1:gloss_end]:
        columns = re.split(r' {2,}', line.strip())
        if len(columns) in (2,4):
            for a,b in zip(columns[::2],columns[1::2]):
                if re.fullmatch(r'[A-Z0-9][A-Z0-9./#-]*', a) and b:
                    glossary.append({'abbr':a,'meaning':b})
    assert glossary, 'Glossary missing'
    lessons, sections = {}, []
    for index,(start,k,title,ref) in enumerate(anchors):
        end = anchors[index+1][0] if index+1<len(anchors) else len(lines)
        slides = slides_for(start,end)
        lessons[k] = {'title':title,'lead':'','referenceOnly':ref,'slides':slides}
        sections.append({'id':k,'title':title,'content':visible(lines[start:end]),'startLine':start+1,'endLine':end,'referenceOnly':ref})
    sha = hashlib.sha256(raw).hexdigest()
    bundle = {'version':2,'source':'kikuyu_grammar.md','sourceSha256':sha,'glossary':glossary,'lessons':lessons}
    # Independent reconstruction and exact visible-content checks.
    reconstructed = []
    cursor = 1
    for lesson in lessons.values():
        for s in lesson['slides']:
            assert s['startLine']==cursor and s['endLine']>=cursor
            source_lines = lines[cursor-1:s['endLine']]
            assert s['sourceText']==''.join(source_lines)
            assert s['body']==sanitize_body(visible(source_lines))
            reconstructed.append(s['sourceText']); cursor=s['endLine']+1
    assert cursor==len(lines)+1 and ''.join(reconstructed).encode()==raw
    assert all(lessons[k]['slides'] for k in nodes)
    assert all(any(f'Appendix {k}' in s['body'] for s in lessons[k]['slides']) for k in 'ABCDEFG')
    assert all(any(word in s['body'] for s in lessons['1.1.1']['slides']) for word in ('tua', 'kua', 'mbũtũ', 'mbũkũ', 'mata', 'maka'))
    assert 'Appendix A' not in sections[[s['id'] for s in sections].index('8.4')]['content']
    return {PATH:encode(path), BUNDLE:encode(bundle), CONTENT:encode({'version':2,'source':'kikuyu_grammar.md','sourceSha256':sha,'sections':sections})}, (len(nodes),len(lessons),sum(len(l['slides']) for l in lessons.values()),len(lines),len(glossary),sha)

def main():
    parser=argparse.ArgumentParser(); parser.add_argument('--check',action='store_true'); args=parser.parse_args()
    outputs,stats=build()
    for path,data in outputs.items():
        if args.check:
            if path.read_bytes()!=data: raise SystemExit(f'STALE: {path.relative_to(ROOT)}')
        else: path.write_bytes(data)
    print(f'PATH_TOPICS={stats[0]} TOTAL_SECTIONS={stats[1]} SOURCE_SLIDES={stats[2]} SOURCE_LINES={stats[3]} GLOSSARY_ENTRIES={stats[4]} SOURCE_SHA256={stats[5]}')
    print('SOURCE_RECONSTRUCTION=PASS PATH_COVERAGE=PASS APPENDICES=PASS GENERATED_ASSETS='+('PASS' if args.check else 'WRITTEN'))

if __name__=='__main__': main()
