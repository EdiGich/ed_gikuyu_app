#!/usr/bin/env python3
"""Independent asset and wiring checks. Does not run Flutter."""
import json, sys, zipfile, hashlib
from pathlib import Path
from collections import defaultdict
root=Path(__file__).resolve().parents[1]
def read(p): return (root/p).read_text(encoding='utf-8')
s=json.loads(read('assets/lessons/study_content.json'))
b=json.loads(read('assets/lessons/lessons.json'))
assert len(s['questions'])==794 and sum(map(len,s['slides'].values()))==729
assert hashlib.sha256((root/'kikuyu_grammar.md').read_bytes()).hexdigest()==s['sourceSha256']==b['sourceSha256']
rows=defaultdict(list)
for slide,cards in s['slides'].items():
    lesson,i=slide.rsplit(':',1)
    for c in cards:
        if c['kind']=='example': rows[lesson].append(c)
        assert c['evidence'] in b['lessons'][lesson]['slides'][int(i)]['body']
assert all(rows[id] for id in 'ABCDEFG')
assert sum(len(rows[id]) for id in 'ABCDEFG')==217
print('SOURCE_AND_BILINGUAL_EXCERPTS=PASS (217 excerpts across seven readings)')
nouns=[c for cards in s['slides'].values() for c in cards if c['kind']=='nounClass' and c.get('nounClass') and c.get('prefix')]
assert len({c['nounClass'] for c in nouns})>=4 and len({c['prefix'] for c in nouns})>=4
print('GRAMMAR_GAME_DATA=PASS (noun class and prefix pools)')
for path, tokens in {
 'lib/services/practice_service.dart':['PracticeSource.challenge','PracticeSource.mistakes','dailyChallengeFor','latestMistakes'],
 'lib/learning/adaptive_practice.dart':['practiceIdentity','challengeDay','latestMistakes'],
 'lib/screens/home_screen.dart':['PronunciationScreen','PracticeSource.challenge','PracticeSource.mistakes'],
 'lib/screens/stories_screen.dart':['Show English translations','study.cardsFor','Reveal English'],
 'lib/games/game_content.dart':['GameMode.nounClasses','GameMode.prefixes'],
 'lib/main.dart':['AppTheme.dark','themeMode:'],
 'lib/audio/pronunciation.dart':['AssetManifest','vocabularyIds.contains','reviewed'],
}.items():
    assert all(t in read(path) for t in tokens),path
assert json.loads(read('assets/audio/manifest.json'))=={'version':1,'recordings':[]}
assert any('version: '+v in read('pubspec.yaml') for v in ('1.5.0+6','1.5.1+7','1.6.0+8'))
if any('version: '+v in read('pubspec.yaml') for v in ('1.5.1+7','1.6.0+8')):
    home=read('lib/screens/home_screen.dart')
    gate='if (showPronunciationEntry(ref.watch(pronunciationProvider))) ...['
    assert gate in home and home.index(gate)<home.index('const PronunciationScreen()')
    assert home.count('const PronunciationScreen()')==1
    assert 'state.value.isNotEmpty' in read('lib/audio/pronunciation.dart')
    print('AUDIO_ENTRY_GATE=PASS (static check; runtime pending)')
print('ADAPTIVE_THEME_AUDIO_WIRING=PASS (static only; zero bundled recordings)')
if len(sys.argv)>1:
    with zipfile.ZipFile(sys.argv[1]) as old:
        count=0
        for name in old.namelist():
            if name.endswith('/'): continue
            rel=name.split('/',1)[1]
            if rel.startswith(('assets/','Version Errors - ')) or rel=='kikuyu_grammar.md':
                assert (root/rel).read_bytes()==old.read(name),rel
                count+=1
    print(f'ORIGINAL_BYTES=PASS ({count} previous assets, grammar and screenshots)')
