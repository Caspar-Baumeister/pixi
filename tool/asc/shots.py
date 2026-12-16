"""Replaces the 6.7 inch screenshots (en-US, de-DE) of a version in preparation.
Usage: python3 tool/asc/shots.py <appStoreVersion id>"""
import os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')) + '/'
import hashlib, glob
from asc import *
V=sys.argv[1]
for l in call(f"appStoreVersions/{V}/appStoreVersionLocalizations?limit=50")['data']:
    c=l['attributes']['locale']
    if c not in ('en-US','de-DE'): continue
    s=[x for x in call(f"appStoreVersionLocalizations/{l['id']}/appScreenshotSets?limit=50")['data'] if x['attributes']['screenshotDisplayType']=='APP_IPHONE_67'][0]['id']
    files=sorted(glob.glob(ROOT+f'ios/fastlane/screenshots/{c}/*.png'))
    assert len(files)==9
    old=call(f"appScreenshotSets/{s}/appScreenshots")['data']
    for o in old: call('appScreenshots/'+o['id'],'DELETE')       # the copies from 2.0.0 in this new version
    for f in files:
        d=open(f,'rb').read()
        r=call('appScreenshots','POST',{'data':{'type':'appScreenshots','attributes':{'fileName':os.path.basename(f),'fileSize':len(d)},'relationships':{'appScreenshotSet':{'data':{'type':'appScreenshotSets','id':s}}}}})['data']
        for o in r['attributes']['uploadOperations']:
            q=urllib.request.Request(o['url'],method=o['method'],data=d[o['offset']:o['offset']+o['length']],headers={h['name']:h['value'] for h in o['requestHeaders']})
            urllib.request.urlopen(q,timeout=120).read()
        call('appScreenshots/'+r['id'],'PATCH',{'data':{'type':'appScreenshots','id':r['id'],'attributes':{'uploaded':True,'sourceFileChecksum':hashlib.md5(d).hexdigest()}}})
        print(c,os.path.basename(f),flush=True)
