from pathlib import Path
import re,subprocess,sys
root=Path(__file__).resolve().parents[1]
html=(root/'app/src/main/assets/index.html').read_text()
assert 'AlzahraAndroid.saveCsv(csv)' in html
scripts=re.findall(r'<script[^>]*>(.*?)</script>',html,re.S)
assert scripts
for script in scripts:
    if script.strip():
        result=subprocess.run(['node','--input-type=module','--check'],input=script,text=True,capture_output=True)
        if result.returncode: print(result.stderr);sys.exit(1)
assert 'setAllowUniversalAccessFromFileURLs(false)' in (root/'app/src/main/java/eg/alzahra/nursery/MainActivity.java').read_text()
assert 'appassets.androidplatform.net' in (root/'app/src/main/java/eg/alzahra/nursery/MainActivity.java').read_text()
assert 'android.permission.INTERNET' in (root/'app/src/main/AndroidManifest.xml').read_text()
assert 'assembleDebug' in (root/'.github/workflows/build-apk.yml').read_text()
print('PASS: HTML script syntax, Android manifest, build workflow, CSV bridge')

# Verify release-critical consistency, not runtime functionality.
import xml.etree.ElementTree as ET
manifest=ET.parse(root/'app/src/main/AndroidManifest.xml').getroot()
ns='{http://schemas.android.com/apk/res/android}'
assert any(el.attrib.get(ns+'name')=='android.permission.INTERNET' for el in manifest.findall('uses-permission'))
app=manifest.find('application')
assert app is not None and app.attrib.get(ns+'usesCleartextTraffic')=='false'
assert app.attrib.get(ns+'allowBackup')=='false'
gradle=(root/'app/build.gradle').read_text()
assert "applicationId 'eg.alzahra.nursery'" in gradle
assert "compileSdk 35" in gradle
assert "targetSdk 35" in gradle
assert not re.search(r'(?i)(?:service_role|sb_secret_)[A-Za-z0-9_-]{16,}', html)
assert 'sb_publishable_' in html
print('PASS: manifest XML, app ID, API levels, no service-role key in HTML')
