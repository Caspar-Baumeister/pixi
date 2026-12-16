"""Small App Store Connect client, key from ios/fastlane/.env (never print it).
Repeats a call when Apple wrongly answers 'A required agreement is missing' or 5xx."""
import os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')) + '/'
import os,json,time,base64,subprocess,urllib.request,sys
R=ROOT+'ios/fastlane/'
env=dict(l.strip().split('=',1) for l in open(R+'.env') if '=' in l and not l.startswith('#'))
env={k.replace('export ',''):v.strip('"\'') for k,v in env.items()}
b=lambda x: base64.urlsafe_b64encode(x).rstrip(b'=')
def token():
    h=b(json.dumps({"alg":"ES256","kid":env['ASC_KEY_ID'],"typ":"JWT"}).encode())
    n=int(time.time()); p=b(json.dumps({"iss":env['ASC_ISSUER_ID'],"iat":n,"exp":n+900,"aud":"appstoreconnect-v1"}).encode())
    key=os.path.normpath(os.path.join(R,env['ASC_KEY_PATH']))
    der=subprocess.run(['openssl','dgst','-sha256','-sign',key],input=h+b'.'+p,capture_output=True,check=True).stdout
    i=2 if der[1]<128 else 3; out=b''
    for _ in range(2):
        l=der[i+1]; v=der[i+2:i+2+l].lstrip(b'\0').rjust(32,b'\0'); out+=v; i+=2+l
    return (h+b'.'+p+b'.'+b(out)).decode()
class Err(Exception): pass
def call(path,method='GET',body=None,tries=12):
    for t in range(tries):
        r=urllib.request.Request(path if path.startswith('http') else 'https://api.appstoreconnect.apple.com/v1/'+path,method=method,data=json.dumps(body).encode() if body else None,
          headers={'Authorization':'Bearer '+token(),'Content-Type':'application/json'})
        try:
            d=urllib.request.urlopen(r,timeout=60).read(); return json.loads(d) if d else {}
        except urllib.error.HTTPError as e:
            m=e.read().decode()
            if 'AGREEMENTS' in m or e.code>=500:
                print('retry',t,method,path[:60],e.code,flush=True); time.sleep(4+2*t); continue
            raise Err(f'{e.code} {m[:800]}')
    raise Err('gave up '+path)
APP='6814462515'
