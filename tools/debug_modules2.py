import json, pathlib
data = json.loads(pathlib.Path('assets/curriculum/v1/curriculum.json').read_text(encoding='utf8'))
print(f"Total modules: {len(data['modules'])}")
for i, m in enumerate(data['modules']):
    print(f"\nModule {i}: {m['id']}")
    print(f"  Order: {m.get('order')}")
    print(f"  Title: {m.get('titleEn')}")
    print(f"  Lessons: {len(m['lessons'])}")
    for l in m['lessons']:
        print(f"  - {l['id']}: {l.get('titleEn')}, vocab: {l.get('vocab', [])}")