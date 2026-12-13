import json, pathlib
data = json.loads(pathlib.Path('assets/curriculum/curriculum.json').read_text(encoding='utf8'))
total = sum(len(u['lessons']) for u in data['units'])
print(f'Units: {len(data["units"])}, Lessons: {total}')
for u in data['units']:
    print(f'  Unit {u["id"]}: {len(u["lessons"])} lessons')
    for l in u['lessons']:
        seeds = len(l.get('seedItems', []))
        budget = l.get('cardBudget', 0)
        print(f'    {l["id"]}: {l["title"]} - seeds: {seeds}, budget: {budget}')