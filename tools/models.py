from pathlib import Path
import subprocess,os
r=Path(__file__).resolve().parents[1]
s=(r/'Aster/FolioNacre7.swift').read_text();source='import Foundation\n'+s[s.index('struct qH8z1_16:'):s.index('func zM6p_1(')]
source+='''
var a=qH8z1_17(),b=qH8z1_17()
a.chapters=["possession"];b.chapters=["xg"]
a.marks=["possession":1];b.marks=["possession":2]
let first=qH8z1_16(id:"first",score:9,total:12,date:Date(timeIntervalSince1970:100))
let second=qH8z1_16(id:"second",score:10,total:12,date:Date(timeIntervalSince1970:200))
a.attempts=[first];b.attempts=[first,second]
var left=a;left.zM6p_5(b);var right=b;right.zM6p_5(a)
assert(left == right);assert(left.marks["possession"] == 2);assert(left.attempts.count == 2)
let before=left;left.zM6p_5(b);assert(left == before)
let today=Calendar.current.startOfDay(for:Date());let yesterday=Calendar.current.date(byAdding:.day,value:-1,to:today)!;let earlier=Calendar.current.date(byAdding:.day,value:-2,to:today)!
left.days=[zM6p_0(today),zM6p_0(yesterday),zM6p_0(earlier)];assert(left.zM6p_6(today)==3)
left.days=[zM6p_0(yesterday),zM6p_0(earlier)];assert(left.zM6p_6(today)==2)
left.days=[zM6p_0(earlier)];assert(left.zM6p_6(today)==0)
assert(!left.eligible);left.chapters=["possession","xg","shots","press","sample","compare"];left.studies=["harbour","meadow","ridge"];assert(left.eligible)
left.attempts=[first];assert(!left.eligible)
let legacy=try JSONDecoder().decode(qH8z1_17.self,from:Data(#"{"chapters":[],"studies":[],"days":[],"marks":{},"attempts":[]}"#.utf8))
assert(legacy.firstChapters == nil)
let prior=Date(timeIntervalSince1970:100)
let later=Date(timeIntervalSince1970:200)
left.recordFirstChapter("possession",answers:["p1":0,"p2":0],score:0,date:prior)
left.recordFirstChapter("possession",answers:["p1":1,"p2":2],score:2,date:later)
assert(left.firstChapters?["possession"]?.score==0)
var newer=qH8z1_17()
newer.recordFirstChapter("possession",answers:["p1":1,"p2":2],score:2,date:later)
newer.zM6p_5(left)
assert(newer.firstChapters?["possession"]?.answers==["p1":0,"p2":0])
let saved=try JSONEncoder().encode(left);let restored=try JSONDecoder().decode(qH8z1_17.self,from:saved);assert(left==restored)
var ta=qH8z1_17(),tb=qH8z1_17()
ta.attempts=[qH8z1_16(id:"left",score:10,total:12,date:Date(timeIntervalSince1970:400))]
tb.attempts=[qH8z1_16(id:"right",score:11,total:12,date:Date(timeIntervalSince1970:400))]
var tc=ta;tc.zM6p_5(tb);var td=tb;td.zM6p_5(ta)
print("Equal-time merge commutes:",tc==td)
print("PASS: merge commutativity, idempotence, maximum score, attempt deduplication, current/yesterday/expired streak, certificate threshold, first chapter attempt, legacy progress and persistence round trip")
'''
p=r/'Artifacts/model-validation.swift';p.write_text(source)
env=dict(os.environ,DEVELOPER_DIR='/Applications/Xcode.app/Contents/Developer')
run=subprocess.run(['swift','-module-cache-path',str(r/'Artifacts/module-cache'),str(p)],env=env,text=True,capture_output=True)
(r/'QA/model-validation.log').write_text(run.stdout+run.stderr);print(run.stdout+run.stderr);raise SystemExit(1 if "Equal-time merge commutes: false" in run.stdout else run.returncode)
