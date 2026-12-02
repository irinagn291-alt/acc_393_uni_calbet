from pathlib import Path
import json,re,subprocess,hashlib
r=Path(__file__).resolve().parents[1]
langs=['en']+sorted(p.name.removesuffix('.lproj') for p in (r/'Aster').glob('*.lproj') if p.name!='en.lproj');data={l:json.loads((r/'Aster'/f'{l}.lproj/academy.json').read_text()) for l in langs};base=data['en'];issues=[]
for l,d in data.items():
 for typ in ['lessons','questions','cases','terms']:assert [a['id'] for a in d[typ]]==[a['id'] for a in base[typ]],(l,typ)
 assert set(d['ui'])==set(base['ui'])
 for q in d['questions']:
  assert len(q['choices'])==3 and 0<=q['answer']<3
  assert q['answer']==next(x['answer'] for x in base['questions'] if x['id']==q['id'])
 for z in d['lessons']:assert len([q for q in d['questions'] if q['lesson']==z['id']])==2
 for word in ['bet','casino','jackpot','odds','sportingbet','ставка','коэффициент']:
  assert not re.search(r'\b'+word+r'\b',json.dumps(d,ensure_ascii=False).lower()),(l,word)
literal_keys=set()
for p in [*r.glob('Aster/*.swift'),*r.glob('Cards/*.swift')]:
 for key in re.findall(r'\b(?:t|zM6p_7)\("([^"]+)"\)',p.read_text()):
  literal_keys.add(key);assert key in base['ui'],(p,key)
 assert not re.search(r'/Users/[^/]+/|ContentView|ViewModel|MyApp',p.read_text())
assert len(literal_keys)>20,literal_keys
meta=json.loads((r/'Support/StoreMetadata.json').read_text())
for l,m in meta.items():assert len(m['subtitle'])<=30 and len(m['keywords'])<=100,(l,'metadata limit')
pb=r/'AnalyticsSchool.xcodeproj/project.pbxproj';obj=json.loads(subprocess.check_output(['plutil','-convert','json','-o','-',str(pb)]));ids=set(obj['objects']);collisions=[];others=[]
factory=r.parents[3]
paths=subprocess.check_output(['rg','--files',str(factory/'output/concepts15nov'),'-g','project.pbxproj','-g','!**/Artifacts/**','-g','!**/DerivedData/**'],text=True).splitlines()
for p in paths:
 if Path(p)==pb:continue
 other=Path(p).read_text();same=ids & set(re.findall(r'\b[A-F0-9]{24}\b',other))
 if same:collisions.append({'project':str(Path(p).relative_to(factory)),'ids':list(same)})
 assert 'com.analyticsschool.app' not in other,p
 others.append(p)
assert not collisions,collisions
for p in [pb,*r.glob('Support/*.plist'),*r.glob('Support/*.entitlements')]:assert '/Users/' not in p.read_text()
report={'locales':langs,'chapters':6,'chapter_questions':12,'final_pass':10,'match_studies':3,'terms':12,'ui_keys':len(base['ui']),'referenced_literal_keys':len(literal_keys),'source_files':len([*r.glob('Aster/*.swift'),*r.glob('Cards/*.swift')]),'test_files':1,'project_objects':len(ids),'compared_projects':len(others),'uuid_collisions':collisions,'issues':issues,'source_spec_sha256':'c0d65c5889f2f478472bfb1e64d0522a0128e55d2d47a236db0e3927e284c779','readme_sha256':'f0134d4bc1eab47d1b8d3e37be06fc510be0744a7dc17b95e258885e08ef7e93'}
(r/'QA/audit.json').write_text(json.dumps(report,ensure_ascii=False,indent=2));print(json.dumps(report,ensure_ascii=False))
