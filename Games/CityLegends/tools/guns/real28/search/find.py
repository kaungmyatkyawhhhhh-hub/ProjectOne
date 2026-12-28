import json,sys,urllib.request,urllib.parse,os,re,time
from concurrent.futures import ThreadPoolExecutor
S=os.path.dirname(os.path.abspath(__file__)); DB=S+'/db.json'
db=json.load(open(DB,encoding='utf-8')) if os.path.exists(DB) else {}
def one(q):
    out=[];tok=''
    for _ in range(3):
        u='https://apis.roblox.com/toolbox-service/v2/assets:search?searchCategoryType=Audio&maxPageSize=50&query='+urllib.parse.quote(q)+(('&pageToken='+urllib.parse.quote(tok)) if tok else '')
        for t in range(4):
            try: r=json.load(urllib.request.urlopen(u,timeout=25));break
            except Exception as e: err=e;time.sleep(2*(t+1))
        else: print('ERR',q,err);break
        for a in r.get('creatorStoreAssets',[]):
            x=a['asset']
            if 'Pro Sound Effects' in (x.get('artist') or '') and a['creator'].get('name')=='ProSoundEffects': out.append((x['id'],x['title'],x.get('durationSeconds'),(x.get('category')or'')+'/'+(x.get('subcategory')or''),x['description'].split('\n')[0]))
        tok=r.get('nextPageToken')
        if not tok:break
    return q,out
with ThreadPoolExecutor(3) as ex:
    for q,out in ex.map(one,sys.argv[1:]):
        print('##',q,len(out))
        for i,t,d,c,desc in out:
            if str(i) not in db:
                db[str(i)]=dict(name=t,sec=d,cat=c,desc=desc);print(' ',i,'|',t,'|',d,'|',desc[:150])
json.dump(db,open(DB,'w',encoding='utf-8'),indent=0)
