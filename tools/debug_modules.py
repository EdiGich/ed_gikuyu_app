import json, pathlib
data = json.loads(pathlib.Path('assets/curriculum/v1/curriculum.json').read_text(encoding='utf8'))
for m in data['modules']:
    print(f'Module: {m["id"]}, lessons: {len(m["lessons"])}')
    for l in m['lessons']:
        print(f'  Lesson: {l["id"]}, vocab: {l.get("vocab", [])}')