"""3D gate: does a model follow the 3D skill (roblox-3d-model-from-sheet, 1e)?   python model_gate.py a.glb [b.glb ...] [--max-tris 12000] [--glow star,arc]
Checks what a file can prove. FAIL = a rule was skipped, LOOK = a person must judge. It never says a model looks good.
  Sheet    a design sheet picture is in the model's own folder or its sheet/ folder (one level up only from mesh/, glb/, out/)
  Shade    (solid parts only; glowing parts are skipped) baked shadows exist: corner colours (COLOR_0) that vary inside one material, or a colour/AO texture
  Tris     triangle count, against --max-tris when given
  Views    front, back, side and three-quarter pictures exist next to it
Several models in one folder: only pictures that start with the model's own name are a PASS, a neighbour's is LOOK. Views older than the model are LOOK too."""
import sys,json,struct,os,re,array
def load(p):
    b=open(p,'rb').read();assert b[:4]==b'glTF','not a glb';o=12;J=B=None
    while o<len(b):
        n,t=struct.unpack_from('<II',b,o);c=b[o+8:o+8+n];o+=8+n
        if t==0x4E4F534A: J=json.loads(c)
        elif B is None: B=c
    return J,B
GLOW='glow|neon|emis'
NC=dict(SCALAR=1,VEC2=2,VEC3=3,VEC4=4);CT={5121:('B',1,255.),5123:('H',2,65535.),5125:('I',4,1.),5126:('f',4,1.)}
def acc(J,B,i):
    a=J['accessors'][i];v=J['bufferViews'][a['bufferView']];c,s,d=CT[a['componentType']];n=NC[a['type']];st=v.get('byteStride') or n*s;o=v.get('byteOffset',0)+a.get('byteOffset',0)
    return [tuple(x/d for x in struct.unpack_from(f'<{n}{c}',B,o+k*st)) for k in range(a['count'])]
def gate(p,mx):
    J,B=load(p);R=[];tris=0;vary=[];tex=0;n=glow=0
    for m in J.get('meshes',[]):
        for q in m['primitives']:
            i=q.get('indices');tris+=J['accessors'][i if i is not None else q['attributes']['POSITION']]['count']//3
            mt=J['materials'][q['material']] if 'material' in q else {}
            if max(mt.get('emissiveFactor',[0])+[0])>.05 or 'emissiveTexture' in mt or re.search(GLOW,mt.get('name','').lower()): glow+=1;continue
            n+=1;tex+=('baseColorTexture' in mt.get('pbrMetallicRoughness',{})) or ('occlusionTexture' in mt)
            if 'COLOR_0' in q['attributes']:
                L=sorted(.3*c[0]+.59*c[1]+.11*c[2] for c in acc(J,B,q['attributes']['COLOR_0']));lo,hi=L[len(L)//10],L[len(L)*9//10];vary.append((hi-lo)/max(hi,1e-6))
    good=sum(v>.10 for v in vary)
    if not n: R.append(('PASS','Shade',f'all {glow} parts glow, no shadows needed'))
    elif tex: R.append(('LOOK','Shade',f'{tex}/{n} parts have a texture; check by eye that soft shadows are in it, never as lines'))
    elif good>=max(1,n*.5): R.append(('PASS','Shade',f'corner shading varies on {good}/{n} parts'))
    else: R.append(('FAIL','Shade',f'no baked shadows: {len(vary)}/{n} solid parts have corner colours, {good} vary, 0 textures ({glow} glowing parts skipped)'))
    d=os.path.dirname(os.path.abspath(p));P=[d]+([os.path.dirname(d)] if os.path.basename(d).lower() in('mesh','meshes','glb','out','export','models') else []);base=len(P);P+=[os.path.join(x,f) for x in P for f in os.listdir(x) if 'sheet' in f.lower() and os.path.isdir(os.path.join(x,f))]
    F=[('sheet/' if x not in P[:base] else '')+f.lower() for x in P for f in os.listdir(x) if re.search(r'\.(png|jpe?g|webp)$',f.lower())]
    s=[f for f in F if 'sheet' in f and not f.startswith('prev')]
    stem=re.sub(r'_look$','',os.path.splitext(os.path.basename(p))[0].lower());mark=lambda f:bool(re.match(re.escape(stem)+r'(?![a-z0-9])',os.path.basename(f).lower()));many=sum(f.lower().endswith('.glb') for f in os.listdir(d))>1;own=[f for f in s if mark(f)]
    R.append(('FAIL','Sheet','no design sheet picture found') if not s else ('LOOK','Sheet',f'{s[0]} is not named after this model: is it really its sheet?') if many and not own else ('PASS','Sheet',(own or s)[0]))
    W=dict(front='front',back='_back.(png|jpg)|back34',side='side',threequarter='three|_34');here=[f for f in os.listdir(d) if re.search(r'\.(png|jpe?g)$',f.lower())]
    hit={k:[f for f in here if re.search(w,f.lower())] for k,w in W.items()};mine={k:[f for f in v if mark(f)] for k,v in hit.items()};miss=[k for k,v in hit.items() if not v]
    other=[k for k,v in mine.items() if not v] if many else [];t=os.path.getmtime(p)-60;old=[k for k,v in hit.items() if v and max(os.path.getmtime(os.path.join(d,f)) for f in (mine[k] or v))<t]
    R.append(('FAIL','Views','missing: '+', '.join(miss)) if miss else ('LOOK','Views',"another model's pictures: "+', '.join(other)) if other else ('LOOK','Views','older than the model, make them again: '+', '.join(old)) if old else ('PASS','Views','all four'))
    R.append(('FAIL' if mx and tris>mx else 'PASS' if mx else 'LOOK','Tris',f'{tris:,}'+(f' (limit {mx:,})' if mx else ' (no limit given)')))
    print(f'\n{p}');[print(f'  {a:4} {b:6} {c}') for a,b,c in R];return any(r[0]=='FAIL' for r in R)
if __name__=='__main__':
    a=sys.argv[1:];mx=0
    if '--glow' in a: i=a.index('--glow');GLOW+='|'+a[i+1].lower().replace(',','|');del a[i:i+2]   # material names lit in the game, not in the file
    if '--max-tris' in a: i=a.index('--max-tris');mx=int(a[i+1]);del a[i:i+2]
    sys.exit(1 if sum([gate(p,mx) for p in a]) else 0)
