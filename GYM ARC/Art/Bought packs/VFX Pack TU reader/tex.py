from rb import *
import re,urllib.request,time,os
from concurrent.futures import ThreadPoolExecutor
d,C,inst,par,props,k=load("VFX Pack - TU.rbxm")
use=collections.Counter()
for r,P in props.items():
    if 'Texture' in P:
        m=re.search(rb'(\d{5,})',P['Texture']);use[(m.group(1).decode() if m else P['Texture'].decode())]+=1
json.dump(use,open('use.json','w'));print(len(use),[x for x in use if not x.isdigit()])
left=[i for i in use if i.isdigit() and not os.path.exists(f'tex/{i}.png')];st={}
t0=time.time()
def get(a):
    try: open(f'tex/{a[0]}.png','wb').write(urllib.request.urlopen(a[1],timeout=20).read())
    except Exception as e: st[a[0]]=str(e)
while left and time.time()-t0<45:
    try: D=json.load(urllib.request.urlopen('https://thumbnails.roblox.com/v1/assets?assetIds='+','.join(left[:100])+'&size=420x420&format=Png&isCircular=false',timeout=20))['data']
    except Exception as e: print(e);time.sleep(10);continue
    for r in D: st[str(r['targetId'])]=r['state']
    with ThreadPoolExecutor(6) as e:list(e.map(get,[(str(r['targetId']),r['imageUrl']) for r in D if r['state']=='Completed']))
    left=[i for i in left if not os.path.exists(f'tex/{i}.png') and st.get(i) in(None,'Pending')];time.sleep(3 if left else 0)
print('got',len(os.listdir('tex')),'states',collections.Counter(st.values()),[i for i in st if st[i]!='Completed'])
