from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
import json,hashlib
r=Path(__file__).resolve().parents[1]
out=r/'Artifacts';out.mkdir(exist_ok=True)
files=[p for folder in ['Aster','Cards','Checks','Support','tools','AnalyticsSchool.xcodeproj'] for p in (r/folder).rglob('*') if p.is_file() and not any(x in p.parts for x in ['__pycache__','xcuserdata'])]
files += [r/'REPORT.md',r/'.gitignore',r/'QA/audit.json',r/'QA/model-validation.log',r/'QA/source-identity.json',out/'Icon.png']
with ZipFile(out/'AnalyticsSchool-source.zip','w',ZIP_DEFLATED) as z:
 for p in files:z.write(p,'AnalyticsSchool/'+str(p.relative_to(r)))
app=out/'DeviceDerivedData/Build/Products/Release-iphoneos/AsterCourse.app'
with ZipFile(out/'AnalyticsSchool-device-unsigned.zip','w',ZIP_DEFLATED) as z:
 for p in app.rglob('*'):
  if p.is_file():z.write(p,'AsterCourse.app/'+str(p.relative_to(app)))
manifest={p.name:{'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in [out/'AnalyticsSchool-source.zip',out/'AnalyticsSchool-device-unsigned.zip']}
(out/'packages.json').write_text(json.dumps(manifest,indent=2));print(json.dumps(manifest,indent=2))
