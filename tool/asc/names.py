"""Sets name and subtitle of the version in preparation from ios/fastlane/metadata."""
import os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')) + '/'
from asc import *
M=ROOT+'ios/fastlane/metadata/'
rd=lambda l,f: open(M+l+'/'+f+'.txt').read().strip()
i=[x for x in call(f'apps/{APP}/appInfos')['data'] if x['attributes'].get('appStoreState')=='PREPARE_FOR_SUBMISSION'][0]
n=0
for x in call(f"appInfos/{i['id']}/appInfoLocalizations?limit=50")['data']:
    c=x['attributes']['locale']; w={'name':rd(c,'name'),'subtitle':rd(c,'subtitle')}
    if all(x['attributes'][k]==v for k,v in w.items()): continue
    call('appInfoLocalizations/'+x['id'],'PATCH',{'data':{'type':'appInfoLocalizations','id':x['id'],'attributes':w}}); n+=1
print(n,'names set')
