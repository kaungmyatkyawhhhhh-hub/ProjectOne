from full import *
import random,sys,numpy as np
from PIL import Image,ImageDraw,ImageFont
inst,par,props=loadfull("VFX Pack - TU.rbxm")
ch=collections.defaultdict(list)
for a,p in par.items():ch[p].append(a)
nm=lambda r:props[r].get('Name',b'').decode('utf8','replace')
def seq(s,t):
    for a,b in zip(s,s[1:]):
        if a[0]<=t<=b[0]:
            f=0 if b[0]==a[0] else (t-a[0])/(b[0]-a[0]);return [x+(y-x)*f for x,y in zip(a[1:],b[1:])]
    return list(s[-1][1:])
T={}
def tex(P,rng,age):
    m=''.join(c for c in P['Texture'].decode() if c.isdigit());L=[1,2,4,8][min(3,P.get('FlipbookLayout',0))]
    if m not in T:
        try:T[m]=Image.open(f'tex/{m}.png').convert('RGBA')
        except Exception:T[m]=None
    im=T[m]
    if im is None:return None
    if L>1:
        f=int(age*L*L)%(L*L) if P.get('FlipbookMode',0)==1 else int(rng.random()*L*L);w=im.width/L;x,y=f%L,f//L;im=im.crop((int(x*w),int(y*w),int((x+1)*w),int((y+1)*w)))
    return im
FA=[(1,0,0),(0,1,0),(0,0,1),(-1,0,0),(0,-1,0),(0,0,-1)]
def world(r):
    c=[]
    x=r
    while x in par and x!=-1:
        if 'CFrame' in props[x]:c.append(props[x]['CFrame'])
        if inst[x]=='Part':break
        x=par[x]
    M,p=I3,(0,0,0)
    for m,q in c[::-1]:
        w=mv(M,q);p=tuple(a+b for a,b in zip(p,w));M=mm(M,rot(m))
    return M,p
def scene(root,S,sec=None,seed=3,cap=60):
    R0=world(root)[1] if inst[root] in('Part','Attachment') else (0,0,0)
    rng=random.Random(seed);ps=[];st=[root];E=[];B=[]
    while st:
        x=st.pop();st+=ch[x]
        if inst[x]=='ParticleEmitter':E.append(x)
        if inst[x]=='Beam':B.append(x)
    for e in E:
        P=props[e];h=par[e]
        if inst[h]=='Part':size=props[h].get('size',props[h].get('Size',(4,4,4)));M,o=world(h)
        elif inst[h]=='Attachment':size=(0,0,0);M,o=world(h)
        else:size=(0,0,0);M,o=I3,(0,0,0)
        lo,hi=P['Lifetime'];burst=sec is not None
        n=int(min(cap,max(1,P['Rate']*(lo+hi)/2))) if not burst else 0
        if burst:n=min(30,max(1,int(P['Rate']*.3)) if P['Rate']<200 else 20)
        for _ in range(n):
            life=max(.05,rng.uniform(lo,hi));a=rng.random() if not burst else sec/life
            if a>1:continue
            t=a*life;d=mv(M,FA[P.get('EmissionDirection',1)]);sp=P.get('SpreadAngle',(0,0));sx,sy=[math.radians(rng.uniform(-abs(v),abs(v))) for v in sp]
            v=mv(M,(math.sin(sy),math.cos(sx)*math.cos(sy),math.sin(sx))) if P.get('EmissionDirection',1)==1 else tuple(q+rng.uniform(-1,1)*math.sin(max(abs(sx),abs(sy))) for q in d)
            s=rng.uniform(*P['Speed']);dr=P.get('Drag',0);k=t if abs(dr)<1e-3 else (1-2**(-dr*t))/(dr*.693)
            p0=mv(M,tuple(rng.uniform(-.5,.5)*z for z in size));A=P.get('Acceleration',(0,0,0))
            p=[o[i]-R0[i]+p0[i]+v[i]*s*k+A[i]*t*t/2 for i in range(3)]
            z=seq(P['Size'],a);sz=max(0,z[0]+rng.uniform(-1,1)*z[1]);al=1-seq(P['Transparency'],a)[0]
            if sz<.01 or al<.02:continue
            im=tex(P,rng,a)
            if im is None:continue
            ps.append((p[2]+P.get('ZOffset',0),p,sz,al,seq(P['Color'],a)[:3],P,im,rng.uniform(*P['Rotation'])+rng.uniform(*P['RotSpeed'])*t,seq(P['Squash'],a)[0] if 'Squash' in P else 0,d))
    ps.sort(key=lambda q:q[0]);return ps,len(E),len(B)
def render(root,W=300,span=None,sec=None,bg=(30,34,46),fig=True):
    ps,ne,nb=scene(root,W,sec)
    if span is None:
        r=sorted(max(abs(q[1][0]),abs(q[1][1]))+q[2]/2 for q in ps) or [4];span=max(6,min(20,r[int(len(r)*.85)]*2.1))
    px=W/span;buf=np.zeros((W,W,3),np.float32)+np.array(bg,np.float32)/255
    ys=[q[1][1] for q in ps];cy=0
    if fig:
        D0=ImageDraw.Draw(fi:=Image.fromarray((buf*255).astype('uint8')));q=lambda a,b,c,d:D0.rounded_rectangle((W/2+a*px,W/2-d*px,W/2+c*px,W/2-b*px),max(1,.15*px),fill=(74,80,96))
        q(-1,-1,1,1);q(-2,-1,-1.05,1);q(1.05,-1,2,1);q(-1,-3,-.05,-1.05);q(.05,-3,1,-1.05);q(-.6,1.05,.6,2.25);buf=np.asarray(fi,np.float32)/255
    for _,p,sz,al,col,P,im,ro,sq,d in ps:
        w=max(2,min(int(sz*px),W*2));q2=2**max(-3,min(3,sq));hh=max(1,int(w*q2));ww=max(1,int(w/q2)) if sq else w
        if P.get('Orientation',0)==3 and abs(d[1])>.7:hh=max(1,int(hh*.35))
        g=im.resize((ww,hh)).rotate(ro if P.get('Orientation',0)<2 else 0,expand=True);a=np.asarray(g,np.float32)/255
        x=int(W/2+p[0]*px-g.width/2);y=int(W/2-(p[1]-cy)*px-g.height/2);x0,y0=max(0,x),max(0,y);x1,y1=min(W,x+g.width),min(W,y+g.height)
        if x1<=x0 or y1<=y0:continue
        a=a[y0-y:y1-y,x0-x:x1-x];A=a[...,3:]*al;br=P.get('Brightness',1);le=min(1,max(0,P.get('LightEmission',0)));c=a[...,:3]*np.array(col)*max(.6,min(br,4))
        D=buf[y0:y1,x0:x1];buf[y0:y1,x0:x1]=D*(1-A*(1-le))+c*A
    return Image.fromarray((np.clip(buf,0,1)*255).astype('uint8')),ne,nb,span
F=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf',22);f2=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',14)
vfx=ch[-1][0];G={nm(x):x for x in ch[vfx]}
def sheet(items,cols,W,out):
    rows=-(-len(items)//cols);o=Image.new('RGB',(cols*(W+10)+10,rows*(W+54)+10),'#12151d');dr=ImageDraw.Draw(o)
    for i,(t,x,kw) in enumerate(items):
        im,ne,nb,sp=render(x,W,**kw);X,Y=10+i%cols*(W+10),10+i//cols*(W+54);o.paste(im,(X,Y+44));dr.text((X,Y),t,font=F,fill='white');dr.text((X,Y+25),f'{ne} particle effects'+(f' + {nb} beams (not drawn)' if nb else ''),font=f2,fill='#aab')
    o.save(out,quality=88)
if __name__=='__main__':
    if sys.argv[1]=='a':sheet([(nm(x),x,dict(span=13)) for x in sorted([x for x in ch[G['Auras']] if nm(x)!='Normal'],key=nm)],4,360,'auras.jpg')
    else:
        L=[]
        for x in sorted(ch[G['Effect']],key=nm)+[G['MoneyCollect']]+ch[G['Upgrade']]:
            for t in(.12,.4):L.append((f'{nm(x)}  {t} s',x,dict(sec=t,span=16,fig=False)))
        print([nm(x) for x in ch[G['Effect']]]);sheet(L,4,360,'effects.jpg')
