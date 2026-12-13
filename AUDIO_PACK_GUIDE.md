# Reviewed offline pronunciation packs

The application includes a local audio player using the existing just_audio dependency. The Home audio entry is hidden until a non-empty pack passes validation. The manifest is intentionally empty: there are no verified recordings in this project. Do not use a synthetic voice or another language as a substitute for a reviewed Gĩkũyũ recording.

1. Obtain consent and distribution rights from a fluent speaker. Record a word or phrase with its intended meaning, and have another qualified speaker review it (including diacritics, tone, dialect and context as appropriate).
2. Store the reviewed audio under `assets/audio/` using a filename containing only ASCII letters, numbers, underscores or hyphens, and `.mp3`, `.wav`, `.m4a` or `.ogg`. Verify playback on target devices; format support can vary.
3. Add one manifest entry per exact lexical record. `entryId` is the compact JSON encoding of `[kind, form, meaning, nounClass]` from a source-backed teaching card. Preserve exact Unicode spelling and meaning, and use null when nounClass is absent. The helper below lists the IDs.
4. Include a nonempty speaker credit and license, and set reviewed to true only after review. The parser checks metadata and asset identity, not linguistic quality. It rejects unknown IDs, duplicate IDs and missing audio. Keep consent and review documentation separately.

Example manifest structure (placeholder values, not a valid recording):

```json
{"version":1,"recordings":[{"entryId":"COPY EXACT ID HERE","asset":"assets/audio/example.mp3","speakerCredit":"Consenting speaker credit","license":"Verified redistribution terms","reviewed":true}]}
```

List lexical IDs (from the project root):

```python
import json
s=json.load(open('assets/lessons/study_content.json',encoding='utf-8'))
ids=set()
for cards in s['slides'].values():
    for c in cards:
        if c['kind']!='example' and c['form'].strip() and c['meaning'].strip():
            ids.add(json.dumps([c['kind'],c['form'],c['meaning'],c.get('nounClass')],ensure_ascii=False,separators=(',',':')))
for id in sorted(ids): print(id)
```

Rebuild the app to bundle the pack. Test offline play, stop, navigation away, invalid manifests, attribution and device codec support. Listening games and speech assessment are not included.
