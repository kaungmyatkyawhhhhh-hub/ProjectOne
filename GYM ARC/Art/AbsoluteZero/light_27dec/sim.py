import sys,math,random,glob,importlib,numpy as np,cv2
from looks import LOOKS
SP=sys.argv[1]; which=sys.argv[2].split(',') if len(sys.argv)>2 else list(LOOKS); seed=int(sys.argv[3]) if len(sys.argv)>3 else 3
G="C:/ObsidianOne/Claude+Obsidian/GYM ARC/"
def tex(t):
    f=G+"Art/VFX/elemental/%s.png"%t if isinstance(t,str) else G+"Art/Bought packs/files/VFX Pack TU/pictures by id/%d.png"%t
    im=cv2.imdecode(np.fromfile(f,np.uint8),cv2.IMREAD_UNCHANGED).astype(np.float32)/255
    if im.ndim==2: im=cv2.merge([im,im,im,np.ones_like(im)])
    if im.shape[2]==3: im=np.dstack([im,np.ones(im.shape[:2],np.float32)])
    return im
C={}
def T(t):
    if t not in C: C[t]=tex(t)
    return C[t]
def key(k,t):
    for (a,x),(b,y) in zip(k,k[1:]):
        if a<=t<=b: return x+(y-x)*(t-a)/max(b-a,1e-6)
    return k[-1][1]
VIEW={'front':('front.jpg',(1.5,6.5,-11),(0,4.6,-20),1),'back':('back.jpg',(3,11.5,-27),(0,5,-20),-1)}
ROOT=np.array([0,0,-20.])
class Cam:
    def __init__(s,pos,at,w,h,fov=70):
        s.p=np.array(pos,float);f=np.array(at,float)-s.p;f/=np.linalg.norm(f);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);s.f,s.r,s.u=f,r,np.cross(r,f);s.k=h/2/math.tan(math.radians(fov/2));s.w,s.h=w,h
    def __call__(s,q):
        d=np.asarray(q,float)-s.p;z=d@s.f;return s.w/2+d@s.r/z*s.k,s.h/2-d@s.u/z*s.k,s.k/z
def world(q): # body looks toward +z of the world in the captures: its right is -x, behind is -z
    return ROOT+np.array([-q[0],q[1],-q[2]])
def add(img,t,cx,cy,sz,ang,col,a,br,le,sq=0):
    if sz<2 or a<=.005: return
    sx=sz*(1+sq if sq<0 else 1);h,w=t.shape[:2];M=cv2.getRotationMatrix2D((w/2,h/2),ang,1);S=np.array([[sx/w,0,0],[0,sz/h,0],[0,0,1]]);R=np.vstack([M,[0,0,1]]);c=S@R;c[0,2]+=cx-sx/2;c[1,2]+=cy-sz/2
    q=cv2.warpAffine(t,c[:2],(img.shape[1],img.shape[0]),flags=cv2.INTER_AREA)
    al=q[...,3:]*a;src=q[...,:3]*(np.array(col[::-1],np.float32)/255)*br
    img[:]=img*(1-al*(1-le))+src*al*(1 if le>0 else 1)
def emit(img,cam,L,t0,rnd):
    n=int(L['rate']*L['life'][1])+1;tx=T(L['tex']);A={'sh':(2.7,6.7,.3),'back':(0,6,1),'body':(0,4.4,.3),'head':(0,7.8,0),'feet':(0,.3,0)}[L['at']]
    sides=(-1,1) if L['at']=='sh' else (1,)
    for sd in sides:
        for i in range(n):
            life=rnd.uniform(*L['life']);age=rnd.uniform(0,L['life'][1])
            if age>life: continue
            o=L.get('off',(0,0,0));b=L['box'];p=np.array([sd*(A[0]+o[0])+rnd.uniform(-.5,.5)*b[0],A[1]+o[1]+rnd.uniform(-.5,.5)*b[1],A[2]+o[2]+rnd.uniform(-.5,.5)*b[2]])
            d=np.array(L.get('dir',(0,1,0)),float);d[0]*=sd;d/=np.linalg.norm(d);sp=math.radians(L.get('spread',0));d+=np.array([rnd.uniform(-1,1)for _ in'xyz'])*math.tan(sp);v=d*rnd.uniform(*L.get('speed',(0,0)));dr=L.get('drag',0)
            tt=(1-math.exp(-dr*age))/dr if dr else age;p=p+v*tt+.5*np.array(L.get('accel',(0,0,0)))*age*age
            x,y,k=cam(world(p));u=age/life;tq=tx
            if L.get('grid'):
                g=L['grid'];f=min(int(u*g*g),g*g-1);h=tx.shape[0]//g;tq=tx[f//g*h:(f//g+1)*h,f%g*h:(f%g+1)*h]
            add(img,tq,x,y,key(L['size'],u)*k,rnd.uniform(-1,1)*L.get('rot',0),L['color'],1-key(L['alpha'],u),L.get('br',1),L.get('le',1),L.get('squash',0))
def beam(img,cam,L,t0,rnd):
    p=[np.array(q,float) for q in L['pts']];tx=T(L['tex']);N=90;h,w=tx.shape[:2]
    if 'sway' in L:
        ph=rnd.uniform(0,6.28);p[2]=p[2]+np.array([L['sway'][0]*math.sin(ph),0,0]);p[3]=p[3]+np.array([L['sway'][0]*1.4*math.sin(ph+1),0,0])
    B=lambda s:(1-s)**3*p[0]+3*(1-s)**2*s*p[1]+3*(1-s)*s*s*p[2]+s**3*p[3]
    P2=[cam(world(B(i/N))) for i in range(N+1)];ln=sum(np.linalg.norm(B((i+1)/N)-B(i/N)) for i in range(N));off=rnd.random()
    E=[]
    for i,(x,y,k) in enumerate(P2):
        a=P2[max(i-1,0)];b=P2[min(i+1,N)];d=np.array([b[0]-a[0],b[1]-a[1]]);d/=max(np.linalg.norm(d),1e-6);wd=(L['width'][0]+(L['width'][1]-L['width'][0])*i/N)*k/2;m=np.array([-d[1],d[0]])*wd;E.append((np.array([x,y])-m,np.array([x,y])+m))
    acc=np.zeros_like(img)
    for i in range(N):
        s=(i+.5)/N;al=1-key(L['alpha'],s);v0=(i/N*ln/L['tile']+off)%1*h;hh=max(ln/L['tile']/N*h,2);src=np.float32([[0,v0],[w,v0],[w,v0+hh],[0,v0+hh]]);dst=np.float32([E[i][0],E[i][1],E[i+1][1],E[i+1][0]])
        rows=np.arange(int(v0),int(v0+hh)+3)%h;st=tx[rows];src[:,1]-=int(v0);M=cv2.getPerspectiveTransform(src,dst)
        x0,y0=np.floor(dst.min(0)).astype(int)-1;x1,y1=np.ceil(dst.max(0)).astype(int)+1;x0,y0=max(x0,0),max(y0,0);x1,y1=min(x1,img.shape[1]),min(y1,img.shape[0])
        if x1<=x0 or y1<=y0: continue
        M=np.array([[1,0,-x0],[0,1,-y0],[0,0,1.]])@M;q=cv2.warpPerspective(st,M,(x1-x0,y1-y0));mask=np.zeros((y1-y0,x1-x0),np.float32);cv2.fillConvexPoly(mask,np.int32((dst-[x0,y0])*16),1.,cv2.LINE_AA,4)
        z=acc[y0:y1,x0:x1];np.maximum(z,q[...,:3]*q[...,3:]*(np.array(L['color'][::-1],np.float32)/255)*L.get('br',1)*al*mask[...,None],out=z)
    img+=acc
def mask(name,im):
    f=SP+'/'+name+'_mask.png';m=cv2.imread(f,0)
    return (m if m is not None else np.zeros(im.shape[:2],np.uint8)).astype(np.float32)/255
rows=[]
for lk in which:
    r=[]
    for v,(f,p,a,_) in VIEW.items():
        im=cv2.imread(SP+'/'+f).astype(np.float32)/255;cam=Cam(p,a,im.shape[1],im.shape[0]);out=im.copy();rnd=random.Random(seed)
        for L in LOOKS[lk]: (emit if L['kind']=='p' else beam)(out,cam,L,0,rnd)
        m=cv2.GaussianBlur(mask(v,im),(3,3),0)[...,None];out=np.clip(out*(1-m)+im*m,0,1);x=int(im.shape[1]/2);out=(out[:, x-430:x+430]*255).astype(np.uint8).copy();cv2.putText(out,lk+' '+v,(8,26),0,.8,(255,255,255),2);r.append(out)
    rows.append(np.hstack(r))
cv2.imwrite(SP+'/sim.jpg',np.vstack(rows),[1,90])
