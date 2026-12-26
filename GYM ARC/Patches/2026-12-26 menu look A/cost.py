# instances and an estimate of UI draw work per screen, today (s0) against look A (sA): from the drawn trees
import json,glob,os,collections
def walk(n,c):
    if isinstance(n,dict):
        k=n.get('c') or n.get('class') or n.get('ClassName') or n.get('k')
        if k:c[k]+=1
        for v in n.values():
            if isinstance(v,(list,dict)):walk(v,c)
    elif isinstance(n,list):
        for v in n:walk(v,c)
T=[collections.Counter(),collections.Counter()];rows=[]
for p in sorted(glob.glob('s0/*_phone.json')):
    a=[collections.Counter(),collections.Counter()]
    for i,d in enumerate(('s0','sA')):walk(json.load(open(d+'/'+os.path.basename(p),encoding='utf8')),a[i]);T[i]+=a[i]
    rows.append((os.path.basename(p)[:-11],sum(a[0].values()),sum(a[1].values())))
print(rows);print(T[0]);print(T[1])
