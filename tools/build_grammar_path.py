#!/usr/bin/env python3
"""Turn the table of contents of kikuyu_grammar.md into assets/curriculum/grammar_path.json.

usage: python tools/build_grammar_path.py kikuyu_grammar.md assets/curriculum/grammar_path.json
Chapter -> topic -> subtopic -> sub-subtopic tree, exactly as in the grammar's TOC, plus a
learner-friendly title, blurb, level and icon per chapter (the META table below).
"""
import json, re, sys

AUTHORS = ["Jessica Li & Anaí Navarro", "Lisa Jeon & Samantha Mauney", "Jonas Wittke & Jessica LI",
           "Anaí Navarro", "Jessica Li", "Jonas Wittke", "Lisa Jeon", "Samantha Mauney",
           "Robert Englebretson", "Class"]

META = {  # chapter number -> (friendly title, blurb, level, icon)
 1: ("Sounds & Spelling", "How Gĩkũyũ is pronounced: consonants, vowels, tone and sound changes.", "Foundation", "record_voice_over"),
 2: ("Nouns & Noun Classes", "Naming things: noun classes, pronouns, adjectives, numbers and quantifiers.", "Foundation", "category"),
 3: ("Verbs", "Building a verb: prefixes, tense, the stem and the suffixes that change meaning.", "Core", "directions_run"),
 4: ("Being, Where & Having", "Saying who or what something is, where it is, who has it, and that it exists.", "Core", "place"),
 5: ("Who Does What", "Subjects, objects, giving verbs with two objects, and extra details.", "Core", "swap_horiz"),
 6: ("Questions, No & Commands", "Yes/no and wh-questions, saying no, giving commands, and emphasis.", "Core", "help_outline"),
 7: ("Joining Ideas", "Relative clauses, 'that' clauses, and time, reason and condition clauses.", "Advanced", "account_tree"),
 8: ("Colours, Sounds & Imagery", "Ideophones, colour words, animal characters and landscape metaphors.", "Advanced", "palette"),
 9: ("Reading Texts", "Glossed sample stories and narratives to read with the grammar.", "Reading", "menu_book"),
}

def clean(title):
    t = re.sub(r'[\s.…]*\d*\s*$', '', title)          # trailing dots / page number
    t = re.sub(r'\.{2,}.*$', '', t)
    for a in AUTHORS:
        t = re.sub(r'\s+' + re.escape(a) + r'\s*$', '', t)
    return t.strip()

def main(src, out):
    lines = open(src, encoding='utf8').read().splitlines()
    start = next(i for i, l in enumerate(lines) if l.strip() == 'Table of Contents')
    end = next(i for i, l in enumerate(lines) if i > start and l.strip() == 'List of Tables')
    nodes = {}
    chapters = []
    for l in lines[start:end]:
        m = re.match(r'^\s*Chapter\s+(\d+)\s+(.*)$', l)
        if m:
            chapters.append({"number": int(m.group(1)), "title": clean(m.group(2)), "topics": []}); continue
        m = re.match(r'^\s*Appendix\s+([A-G])\s+(.*)$', l)
        if m:
            if not chapters or chapters[-1]["number"] != 9:
                chapters.append({"number": 9, "title": "Appendices: Glossed Sample Texts", "topics": []})
            chapters[-1]["topics"].append({"id": m.group(1), "title": f"Text {m.group(1)}: " + clean(m.group(2)), "children": []}); continue
        m = re.match(r'^\s*(\d+(?:\.\d+)+)\s+(.*)$', l)
        if not m: continue
        nid, title = m.group(1), clean(m.group(2))
        if not title: continue
        node = {"id": nid, "title": title, "children": []}
        nodes[nid] = node
        parent = nid.rsplit('.', 1)[0]
        if '.' not in parent:   # 1.1 -> child of chapter 1
            next(c for c in chapters if c["number"] == int(parent))["topics"].append(node)
        else:
            nodes[parent]["children"].append(node)
    # The book's front-matter Orthography page is the best first lesson for a beginner.
    chapters[0]["topics"].insert(0, {"id": "orthography", "title": "Orthography: how Gĩkũyũ is written", "children": []})
    def leaves(n): return [n] if not n["children"] else [x for c in n["children"] for x in leaves(c)]
    for c in chapters:
        t, blurb, level, icon = META[c["number"]]
        c.update({"id": f"ch{c['number']}", "friendlyTitle": t, "blurb": blurb, "level": level, "icon": icon})
        c["leafCount"] = sum(len(leaves(x)) for x in c["topics"])
    json.dump({"version": 1, "source": "Englebretson (ed.) 2015, A Basic Sketch Grammar of Gĩkũyũ", "chapters": chapters},
              open(out, 'w', encoding='utf8'), ensure_ascii=False, indent=1)
    for c in chapters:
        print(c["number"], c["friendlyTitle"], '| topics', len(c["topics"]), '| learnable items', c["leafCount"])

if __name__ == '__main__':
    main(*sys.argv[1:3])
