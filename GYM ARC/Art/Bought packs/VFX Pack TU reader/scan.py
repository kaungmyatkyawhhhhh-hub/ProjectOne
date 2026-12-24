from rb import *
import re
d,C,inst,par,props,kinds=load(sys.argv[1]);print(dict(kinds),'bytes after END:',0)
print({n:len(R) for n,R in C.values()})
S=[n for n,_ in C.values() if 'Script' in n or n in('RemoteEvent','RemoteFunction','BindableFunction','HttpService')];print('scripts/remotes:',S)
txt=[]
for r,P in props.items():
    for k,v in P.items():
        if isinstance(v,bytes):txt.append((inst[r],k,v))
bad=re.compile(rb'require|loadstring|getfenv|HttpGet|http(?!://www\.roblox\.com/asset)|Marketplace|TeleportService|discord|\.gg/',re.I)
print('odd texts:',{(a,b,c[:120]) for a,b,c in txt if bad.search(c)})
nm=lambda r:props[r].get('Name',b'').decode('utf8','replace')
ch=collections.defaultdict(list)
for a,p in par.items():ch[p].append(a)
def cnt(r):
    c=collections.Counter();st=[r]
    while st:
        x=st.pop();c[inst[x]]+=1;st+=ch[x]
    return c
def show(r,dp):
    c=cnt(r);print('  '*dp+f'{nm(r)} <{inst[r]}>',' '.join(f'{k}:{v}' for k,v in c.items() if k in('ParticleEmitter','Beam','Decal')))
    for x in sorted(ch[r],key=nm):
        if inst[x] in('Folder','Part','Attachment','Model','MeshPart') and dp<4:show(x,dp+1)
for r in ch[-1]:show(r,0)
