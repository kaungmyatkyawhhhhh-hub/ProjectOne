import numpy as np,cv2,math
from PIL import Image,ImageDraw,ImageFont,ImageFilter
A="C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/";W,H=700,770;rg=np.random.default_rng
L=lambda n:np.asarray(Image.open(f'bd/{n}.png').convert('RGBA')).astype(np.float32)/255
def noise(seed,sx,sy,oc=4,sh=(H,W)):
    r=rg(seed);o=np.zeros(sh,np.float32);a=1;t=0
    for i in range(oc):n=cv2.resize(r.random((max(int(sh[0]/sy),2)+3,max(int(sh[1]/sx),2)+3)).astype(np.float32),(sh[1],sh[0]),interpolation=cv2.INTER_CUBIC);o+=n*a;t+=a;a*=.5;sx=max(sx/2,2);sy=max(sy/2,2)
    return o/t
ss=lambda a,b,x:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
B={v:L('b'+v) for v in 'fb'}
def flame(mask,up,side,seed,thr=.42):   # light that hugs the body and licks upwards
    o=np.zeros((H,W),np.float32);n=noise(seed,46,150);w=(noise(seed+9,70,120)-.5)*2
    for i in range(12):
        t=i/11;m=cv2.GaussianBlur(mask,(0,0),side*(1-.45*t)+2);mx=xx+w*38*t*(up/150);my=yy+up*t
        o=np.maximum(o,cv2.remap(m,mx,my,cv2.INTER_LINEAR)*(1-t)**.75)
    return ss(thr*.35,1.1,o*(.45+1.1*n))
def ramp(i,cols):
    i=i[...,None];k=len(cols)-1;o=np.zeros((H,W,3),np.float32);p=np.clip(i,0,1)*k
    for j in range(k):f=np.clip(p-j,0,1);o=np.where(p>=j,np.array(cols[j])*(1-f)+np.array(cols[j+1])*f,o)
    return o*np.clip(i*1.6,0,1)
scr=lambda a,b:1-(1-np.clip(a,0,1))*(1-np.clip(b,0,1))
over=lambda a,b:a*(1-b[...,3:])+b[...,:3]*b[...,3:]
def bg():
    im=np.zeros((H,W,3),np.float32);hz=int(H*.80);t=(yy/hz)[...,None];im[:]=np.array([.125,.135,.16])*(1.1-.35*np.abs(t-.5));fl=yy>=hz;im[fl]=(np.array([.17,.18,.20])*(1-.35*((yy-hz)/(H-hz)))[...,None])[fl]
    for x in(90,350,610):im[:hz]+=(np.exp(-((xx-x)/3)**2)*.05)[:hz,:,None]
    return cv2.GaussianBlur(im,(0,0),2)
CX,FEET,HEAD=345,668,196
def ribbon(cols,R,turns,ph,w,y0=.12,y1=.95,d=1,sharp=.8,stripes=None):   # light ribbon round the body -> behind, front
    out=[]
    for fr in(0,1):
        im=np.zeros((H*2,W*2,3),np.float32);N=260;a=[ph+d*turns*2*math.pi*i/N for i in range(N+1)];P=[(2*(CX+math.cos(q)*R),2*(FEET-(FEET-HEAD)*(y0+(y1-y0)*i/N)+math.sin(q)*R*.16)) for i,q in enumerate(a)]
        for i in range(N):
            if (math.sin(a[i])>0)!=bool(fr):continue
            u=i/N;ww=w*2*(.15+.85*math.sin(math.pi*min(u*1.02,1))**.8);c=(stripes[int(u*14)%2] if stripes else np.array(cols[0])*(1-u)+np.array(cols[1])*u);fade=min(u*5,1)*min((1-u)*5,1);cv2.line(im,tuple(int(v) for v in P[i]),tuple(int(v) for v in P[i+1]),tuple(float(v*fade) for v in c),max(int(ww),1),cv2.LINE_AA)
        im=cv2.resize(im,(W,H),interpolation=cv2.INTER_AREA);out.append(np.clip(im*sharp+cv2.GaussianBlur(im,(0,0),7)*.9,0,1))
    return out
def sparks(n,cols,seed,box,s=(1.5,4),star=0,keep=None):
    im=np.zeros((H,W,3),np.float32);r=rg(seed)
    for i in range(n):
        for _ in range(30):
            x,y=r.uniform(box[0],box[2]),r.uniform(box[1],box[3])
            if keep is None or keep[int(y),int(x)]<.3:break
        c=np.array(cols[i%len(cols)],np.float32);q=r.uniform(*s);x,y=int(x),int(y)
        cv2.circle(im,(x,y),max(int(q*.6),1),tuple(float(v) for v in c),-1,cv2.LINE_AA)
        if star:
            z=q*star
            for dx,dy in((z,0),(0,z*1.35)):
                for g in(-1,1):cv2.fillConvexPoly(im,np.array([[x+g*dx,y+g*dy],[x+(1.6 if dy else 0),y+(1.6 if dx else 0)],[x-(1.6 if dy else 0),y-(1.6 if dx else 0)]],np.int32),tuple(float(v) for v in c),cv2.LINE_AA)
    return np.clip(im+cv2.GaussianBlur(im,(0,0),4)*1.6,0,1)
def bolt(seed,p,q,c,w=2.2):
    r=rg(seed);P=[np.array(p,float),np.array(q,float)];a=np.linalg.norm(P[1]-P[0])*.16
    for _ in range(6):
        N=[P[0]]
        for u,v in zip(P,P[1:]):n=np.array([-(v-u)[1],(v-u)[0]]);n/=np.linalg.norm(n)+1e-6;N+=[(u+v)/2+n*r.uniform(-a,a),v]
        P=N;a*=.52
    im=np.zeros((H,W,3),np.float32);cv2.polylines(im,[np.array(P,np.int32)],False,c,2,cv2.LINE_AA);return np.clip(im*1.2+cv2.GaussianBlur(im,(0,0),6)*2.2,0,1)
def tex(f,w,h,x,y,flip=0,g=1.):
    t=Image.open(A+f).convert('RGBA').resize((w,h),1);t=np.asarray(t).astype(np.float32)/255;t=t[:,::-1] if flip else t;o=np.zeros((H,W,3),np.float32);x0,y0=max(x,0),max(y,0);x1,y1=min(x+w,W),min(y+h,H);p=t[y0-y:y1-y,x0-x:x1-x];o[y0:y1,x0:x1]=p[...,:3]*p[...,3:]*g;return o
def startlight(cx,cy,r,c):   # an eight-point star made of light only
    dx,dy=xx-cx,yy-cy;d=np.hypot(dx,dy)+1e-3;a=np.arctan2(dy,dx);o=0
    for k,l,wd in((0,1.,.050),(math.pi/4,.62,.055)):
        for i in range(4):
            q=np.abs((a-k-i*math.pi/2+math.pi)%(2*math.pi)-math.pi);ln=r*l*(1.25 if (k==0 and i%2) else 1);o=o+np.exp(-(q*d/(wd*r*np.clip(1-d/ln,.02,1)+1.5))**2)*np.clip(1-d/ln,0,1)**.8
    return (np.clip(o,0,1)+.55*np.exp(-(d/(r*.33))**2))[...,None]*np.array(c,np.float32)
def wing(g,seed,warp):   # a wing made of light: broad soft feathers of flame from the shoulder, g=-1 left +1 right
    o=np.zeros((H,W),np.float32);r=rg(seed);n1=(noise(seed+1,60,60)-.5)*warp;n2=(noise(seed+2,45,80)-.5)*warp
    for a,l in((80,250),(63,290),(46,295),(29,265),(11,215),(-8,160)):
        a=math.radians(a+r.uniform(-3,3));p0=np.array([CX+g*48,335.]);p2=p0+l*np.array([g*math.cos(a),-math.sin(a)]);p1=p0+l*.55*np.array([g*math.cos(a-.5),-math.sin(a-.5)]);T=np.linspace(0,1,70)[:,None];P=(1-T)**2*p0+2*T*(1-T)*p1+T*T*p2;D=np.gradient(P,axis=0);D/=np.linalg.norm(D,axis=1,keepdims=True);Nn=np.stack([-D[:,1],D[:,0]],1);w=((l/270)*(7+27*np.sin(np.pi*np.clip(T**.75,0,1)))*(1-T)**.35)
        poly=np.concatenate([P+Nn*w,(P-Nn*w)[::-1]]);m=np.zeros((H*2,W*2),np.uint8);cv2.fillPoly(m,[(poly*2).astype(np.int32)],255,cv2.LINE_AA);m=cv2.resize(m,(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255
        m=cv2.remap(m,xx+n1,yy+n2,cv2.INTER_LINEAR);u=np.clip(np.hypot(xx-p0[0],yy-p0[1])/l,0,1);edge=np.clip(m-cv2.GaussianBlur(m,(0,0),7),0,1)*1.5;k=(cv2.GaussianBlur(m,(0,0),2.2)*(.30+.35*(1-u))+edge*.75)*(1-ss(.72,1.05,u)*.8);o=np.maximum(o,k)+np.minimum(o,k)*.25
    return np.clip(o*(.7+.55*noise(seed+3,26,70))+cv2.GaussianBlur(o,(0,0),20)*.5,0,1)
def aurora(seed):   # northern lights: soft hanging curtains
    o=np.zeros((H,W,3),np.float32)
    for j,(y0,a,h,c,c2) in enumerate(((255,34,170,(.12,1,.62),(.30,.35,1)),(300,28,145,(.25,.85,1),(.55,.3,1)))):
        base=y0+a*np.sin(xx/62+j*2.1)+a*.6*np.sin(xx/27+j)+60*((xx-CX)/300)**2;t=(base-yy)/h;ray=.35+.95*cv2.GaussianBlur(noise(seed+j,9,2000,3),(0,0),1.2);v=np.where(t>0,np.exp(-t*2.3),np.exp(-(t*h/9)**2))*ray*ss(1,.25,np.abs(xx-CX)/(265+50*np.sin(yy/60+j)))
        f=np.clip(t,0,1)[...,None];o=scr(o,v[...,None]*(np.array(c)*(1-f)+np.array(c2)*f)*1.25)
    return o.astype(np.float32)
def swirl(cx,cy,R):   # four candy stripes made of light, red and white bands, turning round the body and fading out
    dx,dy=xx-cx,yy-cy;d=np.hypot(dx,dy)+1e-3;t=d/R;o=np.zeros((H,W,3),np.float32)
    for i in range(4):
        a=np.arctan2(dy,dx)-t*1.75-i*math.pi/2+.35;q=(a+math.pi)%(2*math.pi)-math.pi;w=.33*np.clip(1.25-t*.55,.15,1);m=ss(1.,.72,np.abs(q)/w)*np.exp(-(t*.80)**4)*ss(.1,.4,t);b=ss(-.25,.25,np.sin(d/9.5+q*7))[...,None]
        o=np.maximum(o,m[...,None]*(np.array((1,.04,.10))*b+np.array((1,.90,.90))*(1-b)))
    return np.clip(cv2.GaussianBlur(o,(0,0),1.6)*.85+cv2.GaussianBlur(o,(0,0),16)*.55,0,1).astype(np.float32)
def rim(b,c,s,k):m=b[...,3];e=np.clip(m-cv2.GaussianBlur(m,(0,0),s),0,1)*2;o=b.copy();o[...,:3]=scr(o[...,:3],(e*k)[...,None]*np.array(c));return o
RED,WH,MINT=(1,.12,.16),(1,1,1),(.6,1,.85);GOLD,CREAM,ICE=(1,.72,.22),(1,.95,.75),(.55,.82,1)
box=(90,60,610,650)
def shot(k,v,new):
    b=B[v];m=b[...,3];im=bg();fl=1 if v=='b' else 0;S=lambda x:W-x if fl else x
    sh=np.zeros((H,W),np.float32);cv2.ellipse(sh,(CX,FEET-6),(120,24),0,0,360,.5,-1);im*=1-cv2.GaussianBlur(sh,(0,0),10)[...,None]
    body=b if new else L(k+v)
    if k=='c':
        if new:im=scr(im,swirl(CX,310,172));im=scr(im,ramp(flame(m,20,12,3),[(.25,0,.02),(.9,.08,.12),(1,.55,.55)])*.75)
        else:im=scr(im,cv2.GaussianBlur(m,(0,0),16)[...,None]*np.array(RED)*.35)
        q=[ribbon(None,150,.95,p,13 if new else 9,stripes=(RED,WH)) for p in(() if new else (.2,.2+math.pi))]
        for a in q:im=scr(im,a[0])
        im=over(im,rim(body,RED,7,.5 if new else .25))
        for a in q:im=scr(im,a[1]*(1-ss(330,250,yy)[...,None]*(np.abs(xx-CX)<70)[...,None]))
        im=scr(im,sparks(17 if new else 16,(WH,MINT,RED),5,box,(1.5,3.2),2.6 if new else 0,m))
    if k=='n':
        if new:
            im=scr(im,aurora(41));im=scr(im,startlight(CX,290,225,(1,.84,.45))*1.35);im=scr(im,ramp(flame(m,60,24,11),[(.22,.10,0),(1,.62,.12),(1,.93,.65)])*.95)
        else:im=scr(im,cv2.GaussianBlur(m,(0,0),22)[...,None]*np.array(GOLD)*.4)
        q=[ribbon((GOLD,CREAM),175,1.1,.4+p,11 if new else 9) for p in(() if new else (0,))]
        for a in q:im=scr(im,a[0])
        im=over(im,rim(body,GOLD,8,.7 if new else .3))
        for a in q:im=scr(im,a[1]*(1-ss(330,250,yy)[...,None]*(np.abs(xx-CX)<70)[...,None]))
        im=scr(im,sparks(13 if new else 9,(CREAM,GOLD,WH),8,box,(2.2,4.6),4.6,m))
    if k=='e':
        half=ss(-40,40,(xx-CX)*(1 if not fl else -1))[...,None]
        fr,ic=[(.25,.03,0),(1,.36,.05),(1,.86,.45)],[(0,.05,.25),(.18,.55,1),(.85,.97,1)]
        if new:
            im=scr(im,ramp(wing(1 if fl else -1,51,34),fr)*1.0);im=scr(im,ramp(wing(-1 if fl else 1,61,9),ic)*1.0)
            f=flame(m,30,24,21,.36);f2=flame(m,20,18,31);im=scr(im,cv2.GaussianBlur(m,(0,0),45)[...,None]*(np.array((1,.35,.08))*(1-half)+np.array((.15,.5,1))*half)*.8)
            for z in(f,f2):im=scr(im,ramp(z,fr)*(1-half)+ramp(z,ic)*half)
        else:c=560;im=scr(im,tex('VFX/elemental/corona_a.png',c,c,(332 if v=='f' else 378)-c//2,(275 if v=='f' else 262)-c//2,fl,1.1))
        for x,t in((S(CX-135),'fire'),(S(CX+135),'ice')):im=scr(im,tex(f'VFX/elemental/fall_{t}.png',90,330,x-45,345,fl,.75)*(np.clip((FEET+10-yy)/60,0,1)*np.clip((yy-350)/90,0,1))[...,None])
        im=scr(im,tex('VFX/elemental/pool.png',430,110,CX-215,FEET-62,fl,.8));im=over(im,body)if not new else over(im,scr(b[...,:3],(np.clip(m-cv2.GaussianBlur(m,(0,0),9),0,1)*1.8)[...,None]*(np.array((1,.5,.15))*(1-half)+np.array((.35,.75,1))*half))) if False else over(im,np.dstack([scr(body[...,:3],(np.clip(body[...,3]-cv2.GaussianBlur(body[...,3],(0,0),9),0,1)*(1.8 if new else .5))[...,None]*(np.array((1,.5,.15))*(1-half)+np.array((.35,.75,1))*half)),body[...,3]]))
        if new:
            for s,p,q,c in((1,(S(478),330),(S(520),480),(.8,.95,1)),(2,(S(205),330),(S(165),470),(1,.75,.4))):im=scr(im,bolt(s,p,q,c))
        lo=(40,30,CX-20,640);hi=(CX+20,30,660,640);lo,hi=(hi,lo) if fl else (lo,hi);n=22 if new else 14
        im=scr(im,sparks(n,((1,.6,.2),(1,.85,.5)),4,lo,(1.5,4),0,m));im=scr(im,sparks(n*2//3,((.8,.95,1),WH),6,hi,(1.8,3.6),3,m))
    return Image.fromarray((np.clip(im,0,1)*255).astype(np.uint8))
if __name__=='__main__':
    F=lambda z:ImageFont.truetype('fonts/Montserrat-Black.ttf',z);cw,ch=590,649;G=12;gap=36;SW=cw*4+G*4+gap;hd=104;lab=84
    S=Image.new('RGB',(SW,hd+(ch+lab)*3+8),(238,240,243));d=ImageDraw.Draw(S);mid=G+cw*2+G+gap//2
    d.rectangle((0,0,mid-3,hd-10),fill=(200,36,28));d.rectangle((mid+3,0,SW,hd-10),fill=(22,132,62));d.text((mid//2,hd//2-5),'NOW',font=F(66),fill='white',anchor='mm');d.text(((mid+SW)//2,hd//2-5),'ONLY LIGHT',font=F(66),fill='white',anchor='mm')
    for r,(k,t,c) in enumerate((('n','NORTH STAR','#ffd257'),('e','ELEMENTAL','#8fd0ff'),('c','CANDY CANE','#ff7a80'))):
        y=hd+r*(ch+lab);d.rectangle((0,y,SW,y+lab-10),fill=(16,18,22));d.text((SW//2,y+(lab-10)//2),t,font=F(52),fill=c,anchor='mm')
        for i,(n,v) in enumerate(((0,'f'),(0,'b'),(1,'f'),(1,'b'))):S.paste(shot(k,v,n).resize((cw,ch),1),(G+i*(cw+G)+(gap-G if i>1 else 0),y+lab-4))
    S.save('aura_sheet.jpg',quality=93);print(S.size);S.resize((1500,S.height*1500//SW),1).save('v.jpg',quality=92)
