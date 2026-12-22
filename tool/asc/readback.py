"""Compares texts, names and screenshots at Apple with the files in the repo."""
import os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')) + '/'
from asc import *
M=ROOT+'ios/fastlane/metadata/'
rd=lambda l,f: open(M+l+'/'+f+'.txt').read().strip()
v=[x for x in call(f'apps/{APP}/appStoreVersions?limit=5')['data'] if x['attributes']['versionString']==(sys.argv[1] if len(sys.argv)>1 else '2.1.1')][0]
print(v['id'],v['attributes']['appStoreState'],v['attributes']['releaseType'])
locs=call(f"appStoreVersions/{v['id']}/appStoreVersionLocalizations?limit=50")['data']
bad=[]
for l in locs:
    a=l['attributes']; c=a['locale']
    for k,f in (('description','description'),('keywords','keywords'),('whatsNew','release_notes'),('promotionalText','promotional_text')):
        if (a[k] or '').strip()!=rd(c,f): bad.append((c,k))
    if c in('en-US','de-DE'):
        for s in call(f"appStoreVersionLocalizations/{l['id']}/appScreenshotSets?include=appScreenshots&limit=50")['data']:
            sh=call(f"appScreenshotSets/{s['id']}/appScreenshots")['data']
            print(c,s['attributes']['screenshotDisplayType'],[(x['attributes']['fileName'],x['attributes']['assetDeliveryState']['state']) for x in sh])
print(len(locs),'locales, differences:',bad)
for i in call(f'apps/{APP}/appInfos')['data']:
    print('info',i['attributes'].get('appStoreState') or i['attributes'].get('state'))
    if (i['attributes'].get('appStoreState') or '')!='READY_FOR_SALE':
        il=call(f"appInfos/{i['id']}/appInfoLocalizations?limit=50")['data']
        print(len(il),'names, differences:',[x['attributes']['locale'] for x in il if x['attributes']['name']!=rd(x['attributes']['locale'],'name') or x['attributes']['subtitle']!=rd(x['attributes']['locale'],'subtitle')])
