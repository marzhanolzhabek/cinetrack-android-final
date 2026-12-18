from pathlib import Path
import xml.etree.ElementTree as ET
import re
p=Path('android/app/src/main/AndroidManifest.xml')
ns='http://schemas.android.com/apk/res/android'
ET.register_namespace('android',ns)
a=lambda x:f'{{{ns}}}{x}'
tree=ET.parse(p); root=tree.getroot()
if not any(x.get(a('name'))=='android.permission.INTERNET' for x in root.findall('uses-permission')):
    root.insert(0,ET.Element('uses-permission',{a('name'):'android.permission.INTERNET'}))
app=root.find('application'); app.set(a('label'),'CINETRACK')
activity=app.find('activity')
ET.SubElement(activity,'meta-data',{a('name'):'flutter_deeplinking_enabled',a('value'):'false'})
f=ET.SubElement(activity,'intent-filter')
ET.SubElement(f,'action',{a('name'):'android.intent.action.VIEW'})
for name in ['DEFAULT','BROWSABLE']:
    ET.SubElement(f,'category',{a('name'):'android.intent.category.'+name})
ET.SubElement(f,'data',{a('scheme'):'narxoz',a('host'):'cinema',a('pathPrefix'):'/show/'})
ET.indent(tree,space='    '); tree.write(p,encoding='utf-8',xml_declaration=True)
# secure storage recommends excluding encrypted data from Android backups.
app.set(a('allowBackup'),'false'); tree.write(p,encoding='utf-8',xml_declaration=True)

for gradle in (Path('android/app/build.gradle.kts'), Path('android/app/build.gradle')):
    if gradle.exists():
        s = gradle.read_text()
        s = re.sub(r'(minSdk\s*=\s*)flutter\.minSdkVersion', r'\g<1>24', s)
        s = re.sub(r'(minSdkVersion\s+)flutter\.minSdkVersion', r'\g<1>24', s)
        gradle.write_text(s)
