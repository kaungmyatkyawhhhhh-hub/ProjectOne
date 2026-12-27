# a real popsicle skateboard as a distance field, ray marched in numpy (no Blender needed). python sk.py out.png yaw pitch roll size
import sys,numpy as np
from PIL import Image
out=sys.argv[1];yaw,pit,rol=[np.radians(float(a)) for a in sys.argv[2:5]];S=int(sys.argv[5]);F=np.float32
L,W,T=3.45,1.22,.12          # half length, half width, half thickness; x = along, y = across, z = up
def bend(x):                 # kicked nose and tail, soft
    a=np.abs(x);k=np.clip(a-2.05,0,None);return .30*k*k/(k*.55+.35)
def deck(p):
    x,y,z=p.T;z=z-bend(x)-.10*(y/W)**2          # light concave
    r=1.0;qx=np.abs(x)-(L-r);qy=np.abs(y)-(W-r);d2=np.hypot(np.maximum(qx,0),np.maximum(qy,0))+np.minimum(np.maximum(qx,qy),0)-r
    dz=np.abs(z)-T;return (np.minimum(np.maximum(d2+.03,dz+.03),0)+np.hypot(np.maximum(d2+.03,0),np.maximum(dz+.03,0))-.03)*.8,d2
def cyl(p,c,ax,r,h,b):       # capped cylinder, rounded edge b
    q=p-np.array(c,F);a=np.abs(q[:,ax])-h+b;o=[i for i in range(3) if i!=ax];ra=np.hypot(q[:,o[0]],q[:,o[1]])-r+b
    return np.minimum(np.maximum(a,ra),0)+np.hypot(np.maximum(a,0),np.maximum(ra,0))-b
def box(p,c,h,b):
    q=np.abs(p-np.array(c,F))-np.array(h,F)+b;return np.linalg.norm(np.maximum(q,0),axis=1)+np.minimum(q.max(1),0)-b
def smin(a,b,k):h=np.clip(.5+.5*(b-a)/k,0,1);return b+(a-b)*h-k*h*(1-h)
WZ,WR=-.92,.52
def scene(p):
    ds=[];m=[];d,_=deck(p);ds.append(d);m.append(0)
    q=p.copy();s=np.sign(q[:,0]);s[s==0]=1;q[:,0]=np.abs(q[:,0])-1.72;q[:,1]=np.abs(q[:,1])     # mirror: both trucks, both sides
    base=box(q,(0,0,-.21),(.52,.42,.08),.04)
    hang=smin(cyl(q,(0,0,WZ+.03),1,.20,.80,.06),cyl(q,(0,0,-.50),2,.17,.30,.06),.22)
    ds.append(smin(base,hang,.12)*.9);m.append(1)
    ds.append(cyl(q,(0,0,-.42),2,.30,.09,.05));m.append(4)                                    # bushing in the board colour
    ds.append(cyl(q,(0,1.04,WZ),1,.10,.38,.02));m.append(1)                                   # axle end
    w=cyl(q,(0,1.04,WZ),1,WR,.30,.14);w=np.maximum(w,-cyl(q,(0,1.36,WZ),1,.27,.09,.02));ds.append(w);m.append(2)
    ds.append(cyl(q,(0,1.27,WZ),1,.25,.03,.01));m.append(3)
    b=q.copy();b[:,0]=np.abs(b[:,0])-.36;ds.append(cyl(b,(0,.22,T+.02),2,.055,.03,.01)+0);m.append(1)      # deck bolts
    D=np.stack(ds);i=D.argmin(0);return D[i,np.arange(len(p))],np.array(m)[i]
def rot():
    cy,sy,cp,sp,cr,sr=np.cos(yaw),np.sin(yaw),np.cos(pit),np.sin(pit),np.cos(rol),np.sin(rol)
    Z=np.array([[cy,-sy,0],[sy,cy,0],[0,0,1]]);X=np.array([[1,0,0],[0,cp,-sp],[0,sp,cp]]);Y=np.array([[cr,0,sr],[0,1,0],[-sr,0,cr]]);return (Y@X@Z).astype(F)
R=rot()                       # object -> view; view: x right, z up, camera looks along +y
EX=4.1;xs=np.linspace(-EX,EX,S,dtype=F);X,Z=np.meshgrid(xs,xs[::-1]);n=S*S
cam=np.array([0,-26,0],F);tgt=np.stack([X.ravel(),np.zeros(n,F),Z.ravel()],1);dv=tgt-cam;dv/=np.linalg.norm(dv,axis=1,keepdims=True)
def march(o,d,tmax,steps,eps):
    t=np.zeros(len(o),F);live=np.arange(len(o));hit=np.zeros(len(o),bool);near=np.full(len(o),9.,F)
    for _ in range(steps):
        if not len(live):break
        dd,_m=scene((o[live]+d[live]*t[live,None]));dd=dd.astype(F);near[live]=np.minimum(near[live],dd*9/np.maximum(t[live],.15));h=dd<eps;hit[live[h]]=True;t[live]+=np.maximum(dd,eps*.6);live=live[(~h)&(t[live]<tmax)]
    return t,hit,near
o0=(np.repeat(cam[None],n,0)+dv*19)@R;d0=dv@R          # into object space
img=np.zeros((n,4),F);C=60000
key=np.array([-.60,-1.05,.62],F);key/=np.linalg.norm(key);key=key@R
RED=np.array([.62,.012,.018],F)
def env(d):                   # a soft studio: big light top left, cool rim right, dark floor
    v=d@R.T;g=np.clip(v[:,2]*.5+.5,0,1);e=(.05+.30*g[:,None]**2)*np.array([1,1.02,1.08],F)
    a=np.clip((v@np.array([-.50,-.45,.74],F)-.72)/.12,0,1);e=e+a[:,None]*1.9
    b=np.clip((v@np.array([.93,.05,.30],F)-.80)/.10,0,1);return e+b[:,None]*np.array([.75,.95,1.25],F)
for i in range(0,n,C):
    o,d=o0[i:i+C],d0[i:i+C];t,h,_=march(o,d,14,140,.0022);k=np.where(h)[0]
    if not len(k):continue
    p=o[k]+d[k]*t[k,None];_,m=scene(p);e=.004;N=np.stack([scene(p+np.eye(3,dtype=F)[a]*e)[0]-scene(p-np.eye(3,dtype=F)[a]*e)[0] for a in range(3)],1).astype(F);N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9
    ao=np.ones(len(p),F)
    for s in(.08,.2,.45):ao-=np.clip(s-scene(p+N*s)[0],0,None).astype(F)/s*.24
    ao=np.clip(ao,.12,1);_,sh,ne=march(p+N*.02,np.repeat(key[None],len(p),0),7,46,.004);vis=np.where(sh,0,np.clip(ne,0,1))
    x,y,z=p.T;alb=np.zeros((len(p),3),F);ro=np.full(len(p),.5,F);me=np.zeros(len(p),F);z0=z-bend(x)-.10*(y/W)**2;_,d2=deck(p)
    top=(m==0)&(z0>T*.45);bot=(m==0)&(z0<-T*.45);side=(m==0)&~top&~bot
    alb[top]=(.022,.023,.026);ro[top]=.85
    alb[side]=RED;ro[side]=.3
    alb[bot]=(.020,.021,.024);ro[bot]=.25
    band=bot&(np.abs(x+.45*y)<1.12)&(np.abs(np.abs(x+.45*y)-.74)>.09);alb[band]=RED                   # one red band with two thin gaps
    st=m==1;alb[st]=(.62,.64,.68);me[st]=1;ro[st]=.25
    alb[m==2]=(np.array([.80,.78,.72],F) if len(sys.argv)>6 and sys.argv[6]=='w' else RED*1.05);ro[m==2]=.3;alb[m==3]=(.70,.72,.76);me[m==3]=1;ro[m==3]=.2;alb[m==4]=RED
    grain=np.random.default_rng(1+i).random(len(p)).astype(F);alb[top]*=(.55+.9*grain[top])[:,None]
    V=-d[k];nl=np.clip(N@key,0,1);H=V+key;H/=np.linalg.norm(H,axis=1,keepdims=True);nv=np.clip((N*V).sum(1),0,1);f=.04+.96*(1-nv)**5
    pw=2/(ro**3+1e-3);sp=np.clip((N*H).sum(1),0,1)**pw*(pw+8)/60
    amb=(.42+.20*np.clip((N@R.T)[:,2],-1,1))[:,None]*np.array([1,1.03,1.1],F);rf=env(d[k]-2*(d[k]*N).sum(1)[:,None]*N)
    c=alb*(1-me)[:,None]*(amb*ao[:,None]+(nl*vis*2.1)[:,None])
    c+=rf*((1-me)*f*(1-ro)*1.1)[:,None]*ao[:,None]+(sp*vis*(1-me)*(1-ro)*.5)[:,None]
    c+=alb*me[:,None]*(rf*1.0*(.35+.65*ao[:,None])+(sp*vis*.6)[:,None])
    c=np.clip(c,0,None);c=c*(2.51*c+.03)/(c*(2.43*c+.59)+.14);img[i+k,:3]=np.clip(c,0,1)**(1/2.2);img[i+k,3]=1
a=img.reshape(S,S,4);a[...,:3]*=a[...,3:];im=Image.fromarray((a*255).astype(np.uint8),'RGBa').convert('RGBa').resize((S//2,S//2),Image.BOX).convert('RGBA');im.save(out)
