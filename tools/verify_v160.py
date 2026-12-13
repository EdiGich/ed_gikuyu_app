import json, sys, zipfile, unicodedata
from pathlib import Path
from promote_proverbs import prepare,norm
r=Path(__file__).resolve().parents[1]
def read(p):return (r/p).read_text(encoding='utf-8')
old=json.loads(read('assets/proverbs/proverbs.json')); pack=json.loads(read('proverb_review/candidates.json'))
assert [x['id'] for x in old]==list(range(1,101))
assert [x['id'] for x in pack]==list(range(101,151))
seen={norm(v) for x in old for v in [x['kikuyu'],*x['kikuyu'].split('/')]}
for x in pack:
    k=norm(x['kikuyu']);assert k not in seen;seen.add(k)
    assert x['linguisticReview']==x['rightsReview']=='pending'
    assert not x['approvedKikuyu'] and not x['reviewer'] and not x['rightsEvidence']
    for field in ['meaning','whenToUse','example','sourceUrl','sourceLocator','community']:assert x[field].strip()
try:prepare(old,pack)
except ValueError:pass
else:raise AssertionError('Unreviewed pack should fail promotion')
assert 'proverb_review/' not in read('pubspec.yaml')
assert 'AboutSourcesScreen()' in read('lib/screens/settings_screen.dart') and 'AboutSourcesScreen()' in read('lib/screens/progress_screen.dart')
assert 'https://github.com/EdiGich/ed_gikuyu_app' in read('lib/screens/about_sources_screen.dart')
assert 'showPronunciationEntry(ref.watch(pronunciationProvider))' in read('lib/screens/home_screen.dart')
assert json.loads(read('assets/audio/manifest.json'))['recordings']==[]
assert 'version: 1.6.0+8' in read('pubspec.yaml')
if len(sys.argv)>1:
    with zipfile.ZipFile(sys.argv[1]) as z:
        n=0
        for f in z.namelist():
            if f.endswith('/'):continue
            rel=f.split('/',1)[1]
            if rel.startswith(('assets/','Version Errors - ')) or rel=='kikuyu_grammar.md':
                assert (r/rel).read_bytes()==z.read(f),rel;n+=1
        print(f'Original asset/source/screenshot bytes preserved: {n}')
print('PASS: 50 distinct draft candidates, 100 original proverbs, release gate, About page, audio gate (static).')
