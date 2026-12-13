#!/usr/bin/env python3
"""Promote the complete 50-entry reviewed pack, never implicitly or piecemeal.
Review fields are attestations by maintainers, not independent proof of consent.
"""
import json, unicodedata, argparse
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
PACK=ROOT/'proverb_review/candidates.json'
ASSET=ROOT/'assets/proverbs/proverbs.json'
def norm(s):
    return ''.join(c.lower() for c in unicodedata.normalize('NFKD',s) if c.isalnum())
def prepare(original, candidates):
    if len(original)!=100 or [x['id'] for x in original]!=list(range(1,101)):
        raise ValueError('Expected unchanged 100-entry baseline; promotion is one-time.')
    if [x['id'] for x in candidates]!=list(range(101,151)):
        raise ValueError('Expected exactly IDs 101–150.')
    seen={norm(v) for x in original for v in [x['kikuyu'],*x['kikuyu'].split('/')]}
    out=[]
    for x in candidates:
        if x.get('linguisticReview')!='approved' or x.get('rightsReview')!='approved':
            raise ValueError(f"Entry {x['id']} is not approved for linguistic accuracy and reuse.")
        required=['reviewer','approvedKikuyu','rightsEvidence','meaning','whenToUse','example','community','sourceUrl','sourceLocator']
        if not all(isinstance(x.get(k),str) and x[k].strip() for k in required):
            raise ValueError(f"Entry {x['id']} has missing review, content or source evidence.")
        k=norm(x['approvedKikuyu'])
        if not k or k in seen: raise ValueError(f"Duplicate or empty approved spelling at {x['id']}")
        seen.add(k)
        out.append({k:x[k] for k in ['id','meaning','whenToUse','example','community','sourceUrl','sourceLocator','linguisticReview','rightsReview'] } | {'kikuyu':x['approvedKikuyu']})
    return original+out
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--apply',action='store_true',help='Write approved pack to learner asset after validation');a=p.parse_args()
    try: result=prepare(json.loads(ASSET.read_text()),json.loads(PACK.read_text()))
    except ValueError as e: p.exit(1,f'Not promoted: {e}\n')
    if a.apply:
        tmp=ASSET.with_suffix('.tmp');tmp.write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8');tmp.replace(ASSET)
        print('Promoted 50 approved entries. Update content-count verification and release notes; run Flutter tests.')
    else: print('Approval checks passed; no files changed. Use --apply only when evidence is documented.')
