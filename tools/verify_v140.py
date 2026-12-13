"""Independent source contracts, not Dart execution. Optional previous ZIP checks exact asset identity."""
import json
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
def read(path):
    return (ROOT / path).read_text(encoding='utf-8')

backup = read('lib/services/learning_backup.dart')
stores = set(re.findall(r"'([\w_]+\.json)': (?:true|false),", backup))
expected = {'grammar_progress.json', 'grammar_reading_v1.json', 'proverb_favorites.json', 'games_v1.json', 'personal_library_v1.json', 'tutor_history_v1.json'}
assert stores == expected
for name in expected:
    assert any(name in p.read_text(encoding='utf-8') for p in (ROOT/'lib').rglob('*.dart') if p.name != 'learning_backup.dart')
db = read('lib/data/app_database.dart')
tables = {'practiceSessions','practiceQuestions','units','lessons','flashcards','savedTutorNotes'}
assert set(re.findall(r"'([A-Za-z]+)': \(await select\(\w+\)\.get\(\)\)", db)) == tables
assert all(f'await delete({table}).go()' in db for table in tables)
assert 'replace:true' in backup and 'NativeDatabase.memory()' in backup
assert backup.index('await _write(recovery,await capture(db))') < backup.index('await db.importJson')
assert backup.index('await db.importJson') < backup.index('await pending.delete()')
assert 'secure_storage' not in backup and 'gemini_api_key' not in backup
assert 'applyPending(db)' in read('lib/main.dart')
print('BACKUP_STATIC_CONTRACTS=PASS (six persisted JSON stores; all six tables; validation and startup journal wiring)')
keys = read('lib/services/secure_storage.dart')
assert "key == 'DEFAULT_API_KEY_PLACEHOLDER' ? null : key" in keys
assert '_defaultKeyInitProvider' not in read('lib/providers.dart')
assert 'ref.watch(lessonApiKeyProvider.future)' in read('lib/providers.dart')
assert 'await tmp.rename(f.path)' in read('lib/proverbs/proverbs_data.dart')
assert '_readFailed' in read('lib/proverbs/proverbs_data.dart')
print('KEY_AND_FAVOURITES_STATIC_CONTRACTS=PASS')
review = read('lib/screens/vocabulary_review_screen.dart')
assert 'dueVocabulary(' in review and 'due.take(10)' in review and 'libraryStoreProvider).grade(' in review
assert 'VocabularyReviewScreen' in read('lib/screens/home_screen.dart') and 'VocabularyReviewScreen' in read('lib/screens/library_screen.dart')
assert 'index.practice(q,rng)' in read('lib/games/game_content.dart')
print('GUIDED_REVIEW_AND_GAME_STATIC_CONTRACTS=PASS')
for path in (ROOT/'lib').rglob('*.dart'):
    for rel in re.findall(r"(?:import|export|part)\s+['\"]([^'\"]+)['\"]",path.read_text(encoding='utf-8')):
        if not rel.startswith(('package:','dart:')): assert (path.parent/rel).exists(), (path,rel)
print('RELATIVE_IMPORTS=PASS')
if len(sys.argv)>1:
    with zipfile.ZipFile(sys.argv[1]) as old:
        count=0
        for name in old.namelist():
            if name.endswith('/'): continue
            rel=name.split('/',1)[1]
            if rel.startswith(('assets/','Version Errors - ')) or rel=='kikuyu_grammar.md':
                assert (ROOT/rel).read_bytes()==old.read(name),rel
                count+=1
        print(f'ORIGINAL_ASSET_AND_SCREENSHOT_BYTES=PASS ({count} files)')
version = re.search(r'^version: (.+)$', read('pubspec.yaml'), re.M).group(1)
assert version in {'1.4.0+5','1.5.0+6','1.5.1+7','1.6.0+8'}
print('VERSION='+version)
