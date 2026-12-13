#!/usr/bin/env python3
"""Conservative source-derived teaching overlay and local practice bank.
Never replace original slides; only accept complete, recognisable source patterns.
"""
import argparse, hashlib, json, re, random
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
BUNDLE=json.loads((ROOT/'assets/lessons/lessons.json').read_text())
# Only lines that consist entirely of word/quoted-gloss pairs (no prose).
PAIR=re.compile(r"([\wĩũ’'\-:]+)\s+‘([^’\n]+)’(?:\s*\([^()]+\))?")
NUM=re.compile(r'^\s*(?:\(\d+[a-z]?\)|\d+\.)\s*')
WORD=re.compile(r"^[\wĩũ’'\-.,!?;:()\[\] ]+$")
GLOSS=re.compile(r'\b(?:FOC|NC\d+|SC\d+|FV|PST|PRES|FUT|SUBJ|OBJ|APP|PERF|NEG|IMP|RECIP|CAUS|HAB|DEM|SG|PL)\b')
items=[]; overlays={}; tables=[]
for lid,lesson in BUNDLE['lessons'].items():
 if lesson['referenceOnly']:continue
 for i,s in enumerate(lesson['slides']):
  body=s['body']; lines=body.splitlines(); cards=[]
  for line in lines:
   text=NUM.sub('',line).strip(); matches=list(PAIR.finditer(text))
   if matches and len(matches)<=6 and not PAIR.sub('',text).strip() and all(len(m[2])<=85 for m in matches):
    for m in matches:
     # No phonetic length markers or bare affixes in translation quizzes; still display them.
     cards.append(dict(kind='pair',form=m[1],meaning=m[2],evidence=line.strip()))
   # Strict noun class summary table rows.
   m=re.fullmatch(r"\s*(\d{1,2}[a-z]?)\s{2,}(\S+)\s{2,}(\S+)\s{2,}‘([^’]+)’\s*",line)
   if lid=='2.1.1' and m:
    cards.append(dict(kind='nounClass',form=m[3],meaning=m[4],prefix=m[2],nounClass=m[1],evidence=line.strip()))
   if lid=='2.2.4.1' and 'NUM.           STEM' in body and re.fullmatch(r'\s*\d+s?\s{2,}\S+(?:\s{2,}\d+s?\s{2,}\S+)?\s*',line):
    parts=re.split(r'\s{2,}',line.strip())
    for pos in range(0,len(parts),2):
     cards.append(dict(kind='numeral',form=parts[pos+1],meaning=parts[pos],evidence=line.strip()))
   if lid=='6.2':
    m=re.fullmatch(r'\s*(ũ|kĩĩ|rĩ|kũ|ha|nĩkĩ|atĩa|igana|rĩkũ)\s{2,}((?:who|whose|what|when|where \((?:in)?definite\)|why|how|how many|which))\s*',line)
    if m:cards.append(dict(kind='questionWord',form=m[1],meaning=m[2],evidence=line.strip()))
  # Recognise complete interlinear examples, not free text or partial glosses.
  for n,line in enumerate(lines):
   m=NUM.match(line)
   if not m:continue
   form=line[m.end():].strip(); start=n+1
   if not form or not WORD.fullmatch(form) or (form and form[0].isupper() and form.isascii() and not any(c in form for c in 'ĩũ')):
    # Caption on its own line is not automatically interpreted as Gikuyu.
    continue
   if len(form)>180 or len(form.split())>22 or '‘' in form:continue
   if start+2>=len(lines):continue
   morph,gloss,trans=[x.strip() for x in lines[start:start+3]]
   if not morph or not GLOSS.search(gloss) or not re.fullmatch(r'‘[^’]+’\.?',trans):continue
   if len(morph)>350 or len(gloss)>350:continue
   cards.append(dict(kind='example',form=form,meaning=trans.strip('.').strip('‘’'),morph=morph,gloss=gloss,evidence='\n'.join(lines[n:n+4]).strip()))
  # Only deduplicate display cards on this slide, preserve source layout in full below.
  unique=list({(c['kind'],c['form'],c['meaning'],c.get('nounClass','')):c for c in cards}.values())
  # The phonology source prints parallel minimal pairs in columns. Interleave
  # two consecutive equally-sized rows so paired cards sit beside each other.
  pair_cards=[c for c in unique if c['kind']=='pair']
  row_evidence=list(dict.fromkeys(c['evidence'] for c in pair_cards))
  if lid.startswith('1.') and len(row_evidence)==2:
   left=[c for c in pair_cards if c['evidence']==row_evidence[0]]
   right=[c for c in pair_cards if c['evidence']==row_evidence[1]]
   original_rows=[line.strip() for line in lines]
   if len(left)==len(right) and len(left)>1 and original_rows.index(row_evidence[1])==original_rows.index(row_evidence[0])+1:
    unique=[c for pair in zip(left,right) for c in pair]+[c for c in unique if c['kind']!='pair']
  if unique:overlays[f'{lid}:{i}']=unique
  for c in unique:
   if c['kind']=='nounClass':tables.append((lid,i,c))
   if c['kind']=='pair' and (lid.startswith('1.') or lid=='2.1.1') and not c['form'].startswith('-') and ':' not in c['form']:
    items.append((lid,i,c))
   if c['kind'] in ('example','numeral','questionWord'):items.append((lid,i,c))
   if c['kind']=='nounClass':items.append((lid,i,c))
# Avoid ambiguity in either translation direction. Distinct forms with the same gloss
# may be retained in the forward direction but not in reverse questions.
by_form={}; by_mean={}
for lid,i,c in items:
 by_form.setdefault(c['form'].casefold(),set()).add(c['meaning'].casefold())
 by_mean.setdefault(c['meaning'].casefold(),set()).add(c['form'].casefold())
questions=[]; seen=set()
def add(lid,i,kind,prompt,answer,distractors,evidence):
 key=(prompt.casefold(),answer.casefold())
 if key in seen:return
 distractors=list(dict.fromkeys(x for x in distractors if x.casefold()!=answer.casefold()))
 if len({x.casefold() for x in distractors})<3:return
 seen.add(key); seed=hashlib.sha256((lid+prompt+answer).encode()).hexdigest()[:20]; rng=random.Random(seed)
 opts=[answer]+rng.sample(distractors,3); rng.shuffle(opts)
 s=BUNDLE['lessons'][lid]['slides'][i]
 questions.append(dict(id=seed,lessonId=lid,slideIndex=i,kind=kind,prompt=prompt,options=opts,correctIndex=opts.index(answer),evidence=evidence,explanation=f'Source answer: {answer}\n\n{evidence}\n\nGrammar §{lid}, Markdown lines {s["startLine"]}–{s["endLine"]}.'))
for lid,i,c in items:
 form,meaning=c['form'],c['meaning']; kind=c['kind']
 # Similar kinds for distractors; prefer same chapter, no alternate known meaning.
 pool=[x for l,_,x in items if x['kind']==kind and l.split('.')[0]==lid.split('.')[0]]
 if len(pool)<5:pool=[x for _,_,x in items if x['kind']==kind]
 if len(by_form[form.casefold()])==1:
  prompt=f'In Table 13, which number corresponds to the stem “{form}”?' if kind=='numeral' else f'According to the grammar, what does “{form}” mean?'
  add(lid,i,'translation',prompt,meaning,[x['meaning'] for x in pool if x['meaning'].casefold() not in by_form[form.casefold()]],c['evidence'])
 if kind!='example' and len(by_mean[meaning.casefold()])==1:
  prompt=f'Which numeral stem is listed for {meaning} in Table 13?' if kind=='numeral' else f'Which Gĩkũyũ form is glossed “{meaning}” in the grammar?'
  add(lid,i,'reverse',prompt,form,[x['form'] for x in pool if x['form'].casefold() not in by_mean[meaning.casefold()]],c['evidence'])
 if kind=='nounClass' and len(by_form[form.casefold()])==1:
  add(lid,i,'nounClass',f'In Table 1, which noun class contains “{form}” ({meaning})?',c['nounClass'],[x['nounClass'] for _,_,x in tables],c['evidence'])
# Manually drafted comprehension checks; each exact evidence substring is located in its source slide.
authored=[
 ('1.3','How many syllable types does the grammar describe?','Seven',['Three','Five','Nine'],'Gĩkũyũ allows only open syllables with no complex onsets, with seven syllable types.'),
 ('1.4','Which two tones are described?','High and low',['Rising and falling only','High and mid','Mid and low'],'Gĩkũyũ has two tones (high and low, represented here as H and L respectively)'),
 ('2.1.1.2','Which prefix forms a regular Class 4 noun?','mĩ-',['mũ-','ma-','a-'],'Class 4: mĩ- + stem'),
 ('2.2.4.1','What is the base of the numeral system?','Ten',['Two','Five','Twenty'],'Gĩkũyũ numerals have a base-ten system.'),
 ('6.1.1','What distinguishes yes/no questions from statements in this description?','Intonation',['An obligatory question particle','Verb-fronting','A noun-class change'],'Yes/no questions differ from declarative statements only in intonation.'),
 ('3.3','Which other element is obligatory alongside the verb stem?','The final vowel',['The object prefix','The focus particle','The negative formative'],'the verb stem is one of two obligatory\nmembers of the Gĩkũyũ verb schema, the other being the final vowel.'),
 ('1.1.1','Which two voiceless stops contrast in Gĩkũyũ?','t and k',['p and b','m and n','w and y'],'Gĩkũyũ has two contrastive voiceless stops, alveolar (t) and velar (k).'),
 ('2.1.1','How many noun classes does the grammar describe?','17',['7','10','21'],'Gĩkũyũ participates in a noun class system of 17 classes'),
 ('2.1.1.1','Which prefix forms the regular Class 1 noun?','mũ-',['a-','ma-','tũ-'],'Class 1: mũ- + stem'),
 ('2.1.1.1','Which prefix forms the regular Class 2 noun?','a-',['mũ-','rũ-','kĩ-'],'Class 2: a- + stem'),
 ('3.1','What is the central unit of meaning in a verb?','Its stem',['Its subject concord','Its tense prefix','Its object concord'],'The central unit of meaning in a given verb is its stem.'),
 ('3.1','Which final vowel forms the imperative in the example ina?','-a',['-e','-ĩ','-o'],'(146) ina\n    in -a'),
 ('4.1','Which form is the copula stem for bounded recent past (BRP)?','uma',['rĩ','rarĩ','arĩ'],'The copula stem for the BRP tense is uma.'),
 ('5.1','How does Gĩkũyũ mark grammatical relations according to this section?','Participant reference marking and constituent order',['Noun case endings only','Tone only','Vowel length only'],'Gĩkũyũ\nmakes use of participant reference marking on verbs and constituent order to indicate\ngrammatical relations.'),
 ('7.1','Where does a relative clause occur?','As part of a noun phrase',['Only as an independent clause','Only as a verb suffix','Only as a numeral'],'A relative clause (RC) is a clause that occurs as part of a noun phrase'),
 ('8.1','Where do ideophones occur in the authors’ data?','At the end of the clause',['Before the subject in every clause','Inside a noun prefix','Only before a verb stem'],'ideophones always occur at the end of the clause'),
]
for lid,prompt,answer,distractors,evidence in authored:
 for i,s in enumerate(BUNDLE['lessons'][lid]['slides']):
  if evidence in s['body']:
   add(lid,i,'concept',prompt,answer,distractors,evidence);break
 else:raise ValueError(f'Authored evidence missing: {lid}: {evidence}')
# Strict evidence validation for both assets.
for key,cards in overlays.items():
 lid,i=key.split(':'); body=BUNDLE['lessons'][lid]['slides'][int(i)]['body']
 assert all(c['evidence'] in body for c in cards),key
for q in questions:
 assert q['evidence'] in BUNDLE['lessons'][q['lessonId']]['slides'][q['slideIndex']]['body']
 assert len(q['options'])==len(set(x.casefold() for x in q['options']))==4
 assert 0<=q['correctIndex']<4
assert len({q['id'] for q in questions})==len(questions)
assert len(questions)>=30
out={'version':1,'sourceSha256':BUNDLE['sourceSha256'],'slides':overlays,'questions':questions}
path=ROOT/'assets/lessons/study_content.json'; payload=json.dumps(out,ensure_ascii=False,indent=2)+'\n'
parser=argparse.ArgumentParser(); parser.add_argument('--check',action='store_true')
if parser.parse_args().check:
 assert path.read_text()==payload,'Study asset stale'
else:path.write_text(payload)
print(f'STUDY_CONTENT=PASS ({len(overlays)} structured slides, {len(questions)} questions, {len(set(q["lessonId"] for q in questions))} topics)')
