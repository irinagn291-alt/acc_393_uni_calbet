from pathlib import Path
from zipfile import ZipFile
import re,subprocess,json
r=Path(__file__).resolve().parents[1]
report={}
for n in ['AsterCourse','PlugIns/AsterCards.appex/AsterCards']:
 s=subprocess.check_output(['strings',str(r/'Artifacts/DeviceDerivedData/Build/Products/Release-iphoneos/AsterCourse.app'/n)],text=True)
 assert not re.search(r'/Users/[A-Za-z0-9_.-]+/',s)
 report[n]='no personal path strings'
with ZipFile(r/'Artifacts/AnalyticsSchool-source.zip') as z:
 assert not any('DerivedData' in n or 'xcuserdata' in n or '.DS_Store' in n for n in z.namelist())
 sources=[n for n in z.namelist() if n.endswith('.swift')];assert len(sources)==6,sources
 for n in z.namelist():
  if n.endswith(('.swift','.md','.json','.pbxproj','.plist','.entitlements','.py','.sh','.xcscheme')):
   assert not re.search(r'/Users/[A-Za-z0-9_.-]+/',z.read(n).decode()),n
 report['source_archive_entries']=len(z.namelist());report['swift_source_files']=6
(r/'QA/package-validation.json').write_text(json.dumps(report,indent=2));print(json.dumps(report))
