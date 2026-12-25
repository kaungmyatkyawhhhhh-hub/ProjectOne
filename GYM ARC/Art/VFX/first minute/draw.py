# draws FirstMinuteFX offline from the numbers check.luau writes (film.json): a sketch, not a Studio picture
import json,math,os,sys,numpy as np,cv2
from PIL import Image,ImageDraw,ImageFont
from scipy.optimize import least_squares
S='C:/Users/kaung/AppData/Local/Temp/claude/s/366977622355/scratchpad/';N='C:/Users/kaung/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8a77ca2e-88c8-4488-a221-ca3ac3b8e9a3/'
P='../../Bought packs/files/VFX Pack TU/pictures by id/';film=json.load(open(S+'film.json'));T={}
def tex(i):
    if i not in T:T[i]=np.asarray(Image.open(f'{P}{i}.png').convert('RGBA')).astype(np.float32)/255
    return T[i]
def seq(k,t):return float(np.interp(t,[a for a,_ in k],[b for _,b in k]))
class Cam:
    def __init__(s,x,W,H,fov=70):
        s.p=np.array(x[:3]);y,p,r=x[3:];cy,sy,cp,sp,cr,sr=math.cos(y),math.sin(y),math.cos(p),math.sin(p),math.cos(r),math.sin(r)
        s.R=np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])@np.array([[1,0,0],[0,cp,-sp],[0,sp,cp]])@np.array([[cr,-sr,0],[sr,cr,0],[0,0,1]]);s.W,s.H=W,H;s.f=H/2/math.tan(math.radians(fov/2))
    def __call__(s,w):
        q=(np.asarray(w)-s.p)@s.R;z=-q[...,2];return np.stack([s.W/2+q[...,0]*s.f/z,s.H/2-q[...,1]*s.f/z,z],-1)
def solve(w,i,W,H,start):
    w=np.array(w,float);i=np.array(i,float);best=None
    for yaw in np.linspace(0,2*math.pi,12,False):
        for pitch in (-1.4,-.8,-.2):
            r=least_squares(lambda x:(Cam(x,W,H)(w)[:,:2]-i).ravel() if (Cam(x,W,H)(w)[:,2]>.5).all() else np.full(i.size,3e3),[*start(yaw,pitch),yaw,pitch,0])
            if best is None or r.cost<best.cost:best=r
    print('fit, px off:',np.round(np.abs(best.fun).max(),1));return Cam(best.x,W,H)
def stamp(img,spr,x,y,px,rot,col,alpha,le,sy=1):
    if px<2:return
    w,h=max(2,int(px*(sy if sy<1 else 1))),max(2,int(px));sp=cv2.resize(spr,(w,h),interpolation=cv2.INTER_AREA if h<spr.shape[0] else cv2.INTER_LINEAR)
    if rot:
        d=int(math.hypot(w,h))+2;M=cv2.getRotationMatrix2D((w/2,h/2),-math.degrees(rot),1);M[:,2]+=[(d-w)/2,(d-h)/2];sp=cv2.warpAffine(sp,M,(d,d));w=h=d
    x0,y0=int(x-w/2),int(y-h/2);a,b,c,e=max(0,x0),max(0,y0),min(img.shape[1],x0+w),min(img.shape[0],y0+h)
    if a>=c or b>=e:return
    sp=sp[b-y0:e-y0,a-x0:c-x0];A=sp[...,3:]*alpha;rgb=sp[...,:3]*np.array(col);bg=img[b:e,a:c]
    img[b:e,a:c]=np.clip(rgb*A+bg*(1-A*(1-le)),0,1)
def particles(img,cam,emits,t,seed=3):
    rng=np.random.default_rng(seed)
    for e in emits:
        a=np.array(e['at']);p0=a[:3];M=a[3:].reshape(3,3);d0=M@np.array({'Right':[1,0,0],'Front':[0,0,-1],'Top':[0,1,0]}[e['dir']])
        sp=tex(''.join(c for c in e['tex'] if c.isdigit()));g={'None':1,'Grid4x4':4,'Grid8x8':8}[e['grid']]
        for _ in range(int(e['n'])):
            life=rng.uniform(*e['life']);v=rng.uniform(*e['speed']);sx,sy=[math.radians(rng.uniform(-q,q)) for q in e['spread']];rot=rng.uniform(-3,3);age=t-e['t']
            if e['dir']=='Front':d=np.array([math.sin(sy)*math.cos(sx),math.sin(sx),-math.cos(sy)*math.cos(sx)])
            else:
                u=np.cross(d0,[0,1,0.01]);u/=np.linalg.norm(u);w=np.cross(u,d0);d=d0*math.cos(sx)*math.cos(sy)+u*math.sin(sx)+w*math.sin(sy)*math.cos(sx);d/=np.linalg.norm(d)
            if e['dir']=='Top':p0=a[:3]+M@(np.array([4.2,3,.4])*rng.uniform(-.5,.5,3))
            if age<0 or age>=life:continue
            k=e['drag'];pos=lambda q:p0+d*v*((1-2**(-k*q))/(k*math.log(2)) if k else q)+np.array([0,e['acc'],0])*q*q/2*(.5 if k else 1)
            f=age/life;s0=seq(e['size'],f);tr=seq(e['fade'],f);q=cam(pos(age));
            if q[2]<.6:continue
            col=[(x+(y-x)*f)*min(e['br'],1.5) for x,y in zip(e['c0'],e['c1'])];spr=sp
            if g>1:i=min(int(f*g*g),g*g-1);h=sp.shape[0]/g;spr=sp[int(i//g*h):int((i//g+1)*h),int(i%g*h):int((i%g+1)*h)]
            if e['along']:q2=cam(pos(age+.01));rot=math.atan2(q2[1]-q[1],q2[0]-q[0])+math.pi/2
            stamp(img,spr,q[0],q[1],s0*cam.f/q[2],rot,col,1-tr,e['le'])
def coins(img,cam,pts,t,studs=.75,star=False):
    sp=tex(13030806457 if star else 79545767470771)
    for i,p in enumerate(pts):
        q=cam(p)
        if q[2]<.5:continue
        if star:spr,col=sp,(1,.84,.31)
        else:f=int(i*13+t*40)%64;h=sp.shape[0]/8;spr=sp[int(f//8*h):int((f//8+1)*h),int(f%8*h):int((f%8+1)*h)];col=(1,1,1)
        stamp(img,spr,q[0],q[1],studs*cam.f/q[2],0,col,1,0)
def glow(img,x,y,r,col,a):stamp(img,tex(13580351149),x,y,2*r,0,col,a,1)
def load(f):return np.asarray(Image.open(f).convert('RGB')).astype(np.float32)/255
F=lambda s:ImageFont.truetype('C:/Windows/Fonts/ariblk.ttf',s)
rows=[]
# 1 the first rep
bg=load(N+'first_minute/frames/f2.png');H,W=bg.shape[:2]
cam=solve([[-1.4,4.2,1],[1.4,4.2,1],[0,2.4,2],[0,2.2,0]],[[468,228],[722,187],[608,315],[575,165]],W,H,lambda y,p:(0,10,1))
r=[]
for t in (.05,.15,.3,.6):
    im=bg.copy();a=np.interp(t,[0,.1,.5],[0,1,0])
    for x,y in ((520,235),(675,215)):glow(im,x,y,75,(1,.78,.3),.55*a)
    particles(im,cam,film['repEmits'],t);coins(im,cam,film['rep'][min(41,int(t*60))],t);r.append((im,f'{t:.2f} s'))
rows.append(('First rep, top of the lift',r))
# 2 the first growth, with the real bodies of size 0 and size 1
sheet=cv2.imread(N+'bodies in the game 25 Dec/1 front.jpg')
A0=[[[75,40],[88,22],[105,20],[128,20],[143,30],[154,50],[157,70],[143,74],[141,86],[134,91],[158,95],[178,101],[187,114],[190,140],[200,176],[199,194],[188,204],[181,199],[182,184],[161,177],[159,140],[150,150],[149,172],[155,176],[156,262],[159,286],[140,290],[119,288],[117,200],[116,288],[95,290],[78,287],[82,262],[81,176],[85,170],[84,152],[72,140],[69,179],[52,181],[47,200],[40,203],[25,190],[26,172],[42,140],[43,113],[50,100],[72,94],[96,91],[88,84],[86,72],[76,66]]]
A1=[[[288,40],[298,20],[305,17],[340,19],[356,30],[364,50],[366,68],[353,71],[351,82],[344,88],[364,91],[388,97],[399,110],[400,150],[407,180],[406,200],[395,204],[391,196],[392,183],[370,177],[370,140],[358,150],[359,172],[364,180],[366,262],[364,288],[345,290],[327,286],[324,268],[322,287],[305,289],[288,286],[287,262],[290,176],[294,168],[291,146],[280,140],[279,178],[262,184],[258,203],[252,204],[245,192],[247,160],[250,115],[258,100],[286,90],[305,87],[299,78],[297,70],[287,62]]]
def cut(poly):
    c=sheet[505:804,97:532];m=np.zeros(c.shape[:2],np.uint8);cv2.fillPoly(m,[np.int32(p) for p in poly],255);m=cv2.GaussianBlur(cv2.erode(m,np.ones((2,2))),(3,3),0).astype(np.float32)/255;x0=min(q[0] for q in poly[0])-3;x1=max(q[0] for q in poly[0])+3
    return np.dstack([c[...,::-1].astype(np.float32)/255,m])[:,x0:x1]
b0,b1=cut(A0),cut(A1)
floor=cv2.resize(np.concatenate([sheet[454:804,532:540],sheet[454:804,1040:1130]],1)[...,::-1],(1280,674),interpolation=cv2.INTER_CUBIC)[:674].astype(np.float32)/255;floor=cv2.GaussianBlur(floor,(0,0),16)*.7
W,H=1280,720;gc=Cam([0]*6,W,H)
def at(t):
    g=film['growFilm'][min(len(film['growFilm'])-1,int(t*60))];gc.p=np.array(g['cam'][:3]);gc.R=np.array(g['cam'][3:]).reshape(3,3);return g['old']
bg=np.zeros((720,1280,3),np.float32);bg[:674]=floor;bg[674:]=floor[-1]
def person(im,b,x,grey):
    foot,head=gc([x,0,0]),gc([x,5.2,0]);h=foot[1]-head[1];ys=np.where(b[...,3].max(1)>.5)[0];y0,y1=ys[0],ys[-1];k=h/(y1-y0);s=cv2.resize(b,None,fx=k,fy=k,interpolation=cv2.INTER_CUBIC);xs=np.where(s[...,3].max(0)>.5)[0];cx=(xs[0]+xs[-1])/2
    if grey:l=s[...,:3].mean(2,keepdims=True);s[...,:3]=l*.65*.55+np.array([96,98,104])/255*.35+l*.2
    else:s[...,:3]=np.clip(s[...,:3]*np.array([1.18,1.1,.95]),0,1)
    X,Y=int(foot[0]-cx),int(foot[1]-y1*k);a,b_,c,d=max(0,X),max(0,Y),min(W,X+s.shape[1]),min(H,Y+s.shape[0]);q=s[b_-Y:d-Y,a-X:c-X];A=np.clip(q[...,3:],0,1);im[b_:d,a:c]=np.clip(q[...,:3]*A+im[b_:d,a:c]*(1-A),0,1)
def ring(im,rad,al):
    if al<=0:return
    s=tex(9973574373);n=s.shape[0];c=[gc([sx*rad,.13,sz*rad])[:2] for sx,sz in((-1,1),(1,1),(1,-1),(-1,-1))];M=cv2.getPerspectiveTransform(np.float32([[0,0],[n,0],[n,n],[0,n]]),np.float32(c));w=cv2.warpPerspective(s,M,(W,H));A=w[...,3:]*al;im[:]=np.clip(im+w[...,:3]*np.array([1,.78,.27])*A,0,1)
r=[]
for t in (.1,.4,1.1,2.1):
    x=at(t);z=6.8/np.linalg.norm(gc.p-np.array([0,3,0]));im=bg.copy()
    if z>1.1:im=cv2.resize(im,None,fx=min(z,2),fy=min(z,2));im=im[40:760,(im.shape[1]-1280)//2:][:, :1280]
    sg=gc.R[:,0][0];c=gc([0,2.75,1.8]);q=gc.f/c[2];glow(im,c[0],c[1],4.25*q,(1,.78,.27),np.interp(t,[0,.25],[0,.55]))
    for i in (1,2):
        u=(t-(i-1)*.16)/.75
        if 0<=u<1:ring(im,(2+(11+4*i)*(1-(1-u)**4))/2,1-u*u)
    rise=[e for e in film['growEmits'] if e['dir']=='Top'];rest=[e for e in film['growEmits'] if e['dir']!='Top']
    particles(im,gc,rise,t);person(im,b0,x,True);particles(im,gc,rest,t);person(im,b1,0,False)
    for i,sd in enumerate((-1,1)):
        u=t-1.4-.3*i
        if 0<u<.55:g2=gc([sg*sd*1.8,3.9,-.6]);stamp(im,tex(12386386944),g2[0],g2[1],1.7*min(1,u/.16)*gc.f/g2[2],0,(1,.94,.78),1-max(0,(u-.2)/.35),.8)
    im=Image.fromarray((im*255).astype(np.uint8));d=ImageDraw.Draw(im)
    for s_,xx,cc,hh,t0 in (('BEFORE',x,(205,208,214),.55,1.3),('NOW!',0,(255,214,80),.8,1.5)):
        if t>t0:p=gc([xx,1.8,-.9]);d.text((p[0],p[1]),s_,font=F(int(hh*.8*gc.f/p[2])),fill=cc,anchor='mm',stroke_width=7,stroke_fill=(16,16,20))
    r.append((np.asarray(im).astype(np.float32)/255,f'{t:.2f} s'))
rows.append(('The first growth: real bodies of size 0 and size 1',r))
# 3 Ned
bg=load(N+'first_minute/frames/f7.png');bg[:115,840:]=bg[120:121,840:];H,W=bg.shape[:2]
cam=solve([[0,4.4,0],[0,2.6,0],[3.2,4.4,-3.2],[3.2,2.6,-3.2]],[[560,215],[545,480],[985,265],[1000,450]],W,H,lambda y,p:(math.sin(y)*7,5,math.cos(y)*7))
r=[]
for t in (.15,.35,.6,1.0):
    im=bg.copy();particles(im,cam,film['nedEmits'],t);s=film['ned'][int(t*60)-1];coins(im,cam,s['star'],t,.55,True);coins(im,cam,s['coin'],t);r.append((im,f'{t:.2f} s'))
rows.append(('Ned loses (his slump and the flight into the counter are not drawn)',r))
w=620;hs=[int(w*r[0][0].shape[0]/r[0][0].shape[1]) for _,r in rows];o=Image.new('RGB',(4*w+50,sum(hs)+3*62+10),(20,20,24));d=ImageDraw.Draw(o);y=0
for (n,r),h in zip(rows,hs):
    d.text((10,y+12),n,font=F(30),fill=(255,220,120));y+=62
    for i,(im,l) in enumerate(r):
        o.paste(Image.fromarray((im*255).astype(np.uint8)).resize((w,h),Image.LANCZOS),(10+i*(w+10),y));d.text((22+i*(w+10),y+8),l,font=F(22),fill='white',stroke_width=3,stroke_fill='black')
    y+=h
o.save(sys.argv[1],quality=90);print(o.size)
