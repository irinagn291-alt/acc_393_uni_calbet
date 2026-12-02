from pathlib import Path
import re,json,subprocess
r=Path(__file__).resolve().parents[1]
ours=list((r/'Aster').glob('*.swift'))+list((r/'Cards').glob('*.swift'))+list((r/'Checks').glob('*.swift'));names=set()
for p in ours:names.update(re.findall(r'\b(?:struct|class|enum)\s+([A-Za-z_][A-Za-z_0-9]*)',p.read_text()))
files=subprocess.check_output(['rg','--files',str(r.parents[3]/'output/concepts15nov'),'-g','*.swift','-g','!**/Artifacts/**','-g','!**/DerivedData/**','-g','!**/QA/**','-g','!**/tools/**','-g','!**/build/**'],text=True).splitlines()
funcs={n for p in ours for n in re.findall(r'\bfunc\s+(zM6p_[0-9]+)',p.read_text())}
hits={};fnhits={};funhits={}
for f in files:
 p=Path(f).resolve()
 if r in p.parents:continue
 other=set(re.findall(r'\b(?:struct|class|enum)\s+([A-Za-z_][A-Za-z_0-9]*)',p.read_text()))
 for n in funcs & set(re.findall(r'\bfunc\s+([A-Za-z_][A-Za-z_0-9]*)',p.read_text())):funhits.setdefault(n,[]).append(str(p.relative_to(r.parents[3])))
 for n in names & other:hits.setdefault(n,[]).append(str(p.relative_to(r.parents[3])))
 if p.name in [q.name for q in ours]:fnhits.setdefault(p.name,[]).append(str(p.relative_to(r.parents[3])))
report={'own_types':sorted(names),'type_name_collisions':hits,'file_name_collisions':fnhits,'own_functions':sorted(funcs),'function_name_collisions':funhits}
(r/'QA/source-identity.json').write_text(json.dumps(report,indent=2));assert not hits and not fnhits and not funhits,report
print('PASS:',len(names),'unique types;',len(ours),'unique Swift source filenames')
