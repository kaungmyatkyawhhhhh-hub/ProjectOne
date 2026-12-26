# the menu picture of every aura: light only, no person, each its own shape and colour -> portrait/<aura id>.png (512). Run after light.py
import os
os.makedirs('tex',exist_ok=True)
src=open('light.py',encoding='utf8').read().split('FL=np.zeros')[0];exec(src)
CY=385;d=np.hypot(xx-CX,yy-CY);an=np.arctan2(yy-CY,xx-CX);Z=lambda:np.zeros((H,W,3),np.float32)
A=lambda *c:np.array(c,np.float32)
def glow(c,r,k=.5,x=CX,y=CY):q=np.hypot(xx-x,yy-y)/r;return (np.exp(-q**2*1.3)*ss(1.4,.4,q)*k)[...,None]*A(*c)
def tongues(L,cols,seed):   # flames: (x, foot y, width, height, bend)
    f=np.zeros((H,W),np.float32);n1=(noise(seed,70,90)-.5)*60
    for x,y,w,h,b in L:
        t=np.clip((y-yy)/h,-.3,1.2);cx=x+b*np.clip(t,0,1)**1.6*h*.5+n1*np.clip(t,0,1);ww=w*np.sqrt(np.clip(t+.18,0,1))*np.clip(1-t,0,1)**.75*1.5+1
        k=np.exp(-((xx-cx)/ww)**2*1.6)*ss(-.18,.06,t)*ss(1.02,.7,t)*(1.05-.45*np.clip(t,0,1));f=np.maximum(f,k)+np.minimum(f,k)*.3
    f=np.clip(f*(.72+.5*noise(seed+2,40,80)),0,1.1);return np.clip(ramp(f,cols)+cv2.GaussianBlur(ramp(f,cols),(0,0),22)*.4,0,1)
def ringl(r,w,c,k=1,sq=1,dy=0):q=np.hypot(xx-CX,(yy-CY-dy)/sq);return ((np.exp(-((q-r)/w)**2)+np.exp(-((q-r)/(w*6))**2)*.4)*k)[...,None]*A(*c)
def many(*L):
    o=Z()
    for l in L:o=scr(o,l)
    return o
def smoke(seed,c,c2,r=250):
    n=noise(seed,130,130,5);n2=noise(seed+3,60,60,4);m=ss(.38,.72,n*.65+n2*.35)*ss(1,.25,d/r);return np.clip(m[...,None]*(A(*c)*(1-n2[...,None])+A(*c2)*n2[...,None])*1.5,0,1)
def snow(R,c,w=5):   # a snow star of light, six arms
    o=np.zeros((H*2,W*2),np.float32)
    for i in range(6):
        a=math.radians(60*i-90);u=np.array([math.cos(a),math.sin(a)]);p=np.array([CX,CY],float)
        cv2.line(o,tuple(int(v*2) for v in p+u*18),tuple(int(v*2) for v in p+u*R),1.,int(w*2),cv2.LINE_AA)
        for f,l in((.45,.30),(.70,.22)):
            for g in(-1,1):b=a+g*math.pi/3;e=p+u*R*f;cv2.line(o,tuple(int(v*2) for v in e),tuple(int(v*2) for v in e+np.array([math.cos(b),math.sin(b)])*R*l),1.,int(w*1.5),cv2.LINE_AA)
    o=cv2.resize(o,(W,H),interpolation=cv2.INTER_AREA);return np.clip(cv2.GaussianBlur(o,(0,0),1.5)[...,None]*(A(*c)*.5+.5)+cv2.GaussianBlur(o,(0,0),13)[...,None]*A(*c)*1.5,0,1)
def star4(R,c,k=1.2,x=CX,y=CY):return np.clip(startlight(x,y,R,c)*k,0,1)
def spiral(cols,turn,R=270,arms=2):
    o=Z();t=d/R
    for i in range(arms):
        a=an-turn*np.log(t+.12)-i*2*math.pi/arms;q=(a+math.pi)%(2*math.pi)-math.pi;m=np.exp(-(q/(.62-.2*np.clip(t,0,1)))**2)*ss(1.05,.35,t);o=scr(o,(m*(.55+.75*noise(90+i,26,26)))[...,None]*A(*cols[i%len(cols)]))
    return np.clip(o,0,1)
box=(110,130,580,640)
P={}
P['Ember']=many(tongues([(CX,560,72,330,.10),(CX-62,560,38,190,-.25),(CX+60,560,40,220,.22)],[(.35,.03,0),(1,.36,.04),(1,.78,.30)],3),sparks(14,((1,.6,.2),),2,(200,180,500,480)))
P['Frost']=many(snow(205,(.45,.78,1)),glow((.25,.6,1),190,.35))
P['Storm']=many(bolt(3,(CX-70,150),(CX-20,620),(.75,.88,1)),bolt(8,(CX+110,170),(CX+30,560),(.60,.78,1)),bolt(12,(CX-150,240),(CX-60,520),(.55,.72,1)),glow((.25,.5,1),200,.38))
P['Golden']=many(rays(CX,CY,30,270,12,2,(1,.93,.62),(1,.62,.10)),glow((1,.78,.28),110,.9))
P['Titan']=many(tongues([(CX,600,85,470,0),(CX-95,600,60,330,-.30),(CX+95,600,60,330,.30),(CX-165,600,40,200,-.45),(CX+165,600,40,200,.45)],[(.42,0,.02),(1,.12,.06),(1,.74,.20)],14),bolt(5,(CX-150,190),(CX-60,470),(1,.80,.35)),bolt(6,(CX+160,180),(CX+70,470),(1,.80,.35)))
P['AlterHuman']=many(ringl(200,5,(1,.72,.42),.9),ringl(150,3,(1,.88,.66),.6),glow((1,.70,.40),150,.62),sparks(12,((1,.86,.6),),6,(170,200,520,570)))
P['AlterStone']=many(arcs(CX,CY,[(240,95,.3,2.9,15,.25),(215,82,3.4,2.8,13,.25),(150,56,.9,2.6,10,.25),(120,42,4.0,2.5,8,.25)],(.80,.68,.50),5,18),sparks(60,((.92,.82,.66),(.7,.6,.46)),9,box,(2,5)))
P['AlterMetal']=many(bolt(21,(120,CY+40),(570,CY-30),(.95,.97,1)),bolt(24,(CX-40,150),(CX+50,620),(.9,.94,1)),bolt(28,(170,210),(530,560),(.85,.9,1)),glow((1,.42,.08),130,1.0),glow((1,.8,.5),50,.9))
P['AlterGem']=many(*[(np.exp(-(np.abs(np.abs((xx-CX)*math.cos(a)+(yy-CY)*math.sin(a))-r)/3.)**1.5)*(np.abs((xx-CX)*math.sin(a)-(yy-CY)*math.cos(a))<r*.577))[...,None]*A(*c) for r,c in((190,(.62,.35,1)),(120,(.45,.9,1))) for a in(0,math.pi/3,2*math.pi/3)],glow((.50,.25,.95),170,.75),star4(110,(.8,.95,1)))
P['AlterGem']=np.clip(cv2.GaussianBlur(P['AlterGem'],(0,0),2)*.8+cv2.GaussianBlur(P['AlterGem'],(0,0),14)*.55,0,1)
P['StarSilver']=many(star4(235,(.80,.86,.95)),glow((.55,.62,.75),120,.5))
P['StarGold']=many(star4(235,(1,.74,.22)),star4(95,(1,.85,.5),1,CX+165,CY-165),star4(95,(1,.85,.5),1,CX-165,CY+165),ringl(150,3,(1,.72,.25),.8))
P['StarDiamond']=many(star4(240,(.55,.92,1)),*[star4(80,(.78,.62,1),1.1,CX+190*math.cos(a),CY+190*math.sin(a)) for a in(.785,2.356,3.927,5.498)],ringl(190,3,(.62,.55,1),.7),glow((.35,.7,1),150,.45))
P['Inferno']=many(tongues([(CX+g*x,590,w,h,g*b) for g in(-1,1) for x,w,h,b in((60,55,400,.12),(125,50,330,.32),(185,38,230,.5))],[(.40,0,0),(1,.13,.02),(1,.52,.10)],31))
_m=np.hypot(xx-CX-62,yy-CY+38)
P['BloodMoon']=many((ss(196,186,d)*ss(160,186,_m)*(.7+.4*noise(4,40,40)))[...,None]*A(.92,.06,.09),cv2.GaussianBlur((ss(196,186,d)*ss(160,186,_m))[...,None]*A(1,.05,.08),(0,0),26)*.8,smoke(5,(.42,.01,.04),(.7,.03,.06),290)*.5)
P['Void']=many(ringl(135,7,(.62,.25,1),1.1),ringl(150,20,(.45,.10,.95),.6),arcs(CX,CY,[(265,62,.2,2.7,7,-.3),(265,62,3.3,2.7,7,-.3),(225,48,.6,2.0,4,-.3)],(.68,.36,1),2,16))*(ss(100,128,d)[...,None]*.95+.05)
P['Neon']=many(arcs(CX,CY,[(235,105,q,4.7,7,g) for g in(.7,-.7) for q in(0,3.14)],(1,.15,.80),1.8,14),ringl(150,6,(.15,.93,1),1))
P['Galaxy']=many(spiral([(.32,.45,1),(.62,.55,1)],1.7),glow((.9,.92,1),46,1),sparks(34,((.9,.93,1),(.6,.7,1)),8,box,(1.2,2.6),3))
_q=np.clip((yy-150)/420,0,1)
P['Royal']=many(*[tongues([(CX+x,560,20,h,b)],[(.6,.32,.02),(1,.72,.18),(1,.95,.72)],40+i)*.0+(np.exp(-((xx-CX-x-(560-yy)*b)/(17*np.clip((yy-560+h)/h,0,1)+1.5))**2)*ss(560-h,560-h+60,yy)*ss(575,545,yy))[...,None]*A(1,.78,.28) for i,(x,h,b) in enumerate(((-160,250,-.12),(-80,330,-.06),(0,410,0),(80,330,.06),(160,250,.12)))],*[star4(48,(1,.94,.75),1.2,CX+x+h*b,560-h) for x,h,b in((-160,250,-.12),(-80,330,-.06),(0,410,0),(80,330,.06),(160,250,.12))],arcs(CX,560,[(205,26,0,6.28,7,0)],(1,.74,.24),2,14))
_r=rg(17);_b=Z()
for i in range(17):
    x,y=CX+_r.normal(0,95),_r.uniform(190,560);r=_r.uniform(14,44)*(1.1-(560-y)/700);q=np.hypot(xx-x,yy-y);_b=scr(_b,((np.exp(-((q-r)/2.6)**2)*.95+np.exp(-(q/r)**4)*.20)+np.exp(-(np.hypot(xx-x+r*.35,yy-y+r*.35)/(r*.16+1))**2)*.9)[...,None]*A(.45,1,.20))
P['Toxic']=many(_b,glow((.2,.8,.08),210,.42))
P['Shadow']=many(smoke(61,(.34,.33,.46),(.66,.64,.82),300),glow((.30,.28,.42),210,.4))
P['roll']=many(*[arcs(CX,CY,[(70+i*36,(70+i*36)*.92,i*1.15,4.0,8+i*1.6,0)],c,2.4,16) for i,c in enumerate(((1,.86,.35),(1,.36,.30),(.85,.35,1),(.30,.62,1),(.30,1,.55)))],star4(70,(1,.96,.85)))
def put(k,im,strength=.8):
    im=np.clip(im,0,1).astype(np.float32);al=im.max(2);ys,xs=np.where(al>.10);x0,x1,y0,y1=xs.min(),xs.max(),ys.min(),ys.max();h=max(x1-x0,y1-y0)//2+16;cx,cy=(x0+x1)//2,(y0+y1)//2;p=400
    C=im/np.maximum(al[...,None],1e-3);R=cv2.copyMakeBorder(np.dstack([C[...,::-1],al**strength]).astype(np.float32),p,p,p,p,cv2.BORDER_CONSTANT)[cy-h+p:cy+h+p,cx-h+p:cx+h+p];R=cv2.resize(R,(512,512),interpolation=cv2.INTER_AREA)
    y,x=np.mgrid[0:512,0:512]/511.;f=np.clip(np.minimum.reduce([x,1-x,y,1-y])/.04,0,1);R[...,3]*=f*f*(3-2*f);cv2.imwrite(f'portrait/{k}.png',(np.clip(R,0,1)*255).round().astype(np.uint8))
for k,v in P.items():put(k,v)
# the six that are light alone in the game: their own layers together
ns={};exec([l for l in open('mock.py',encoding='utf8').read().split('\n') if l.startswith('LAY=')][0],ns)
for k,n in dict(north_star='NorthStar',elemental='AlterElements',living_legend='AlterLegend',candy_cane='CandyCaneAura',blizzard='BlizzardAura',fairy_lights='FairyLightsAura').items():
    L=ns['LAY'][k];cm=np.mean([c for _,_,c,_ in L]);O=np.zeros((1000,1000,3),np.float32)
    for f,s,c,g in L:
        S=int(s*472);t=cv2.resize(cv2.imread(f'tex/{f}.png',-1).astype(np.float32)/255,(S,S));y=int(500-(c-cm)*472-S/2);x=(1000-S)//2;O[y:y+S,x:x+S]=scr(O[y:y+S,x:x+S],t[...,2::-1]*t[...,3:]*g*1.1)
    put(n,O)
ORDER='Ember Frost Toxic Storm Shadow Golden AlterHuman Inferno BloodMoon Void Neon Galaxy Royal AlterStone AlterMetal Titan StarSilver AlterGem StarGold StarDiamond CandyCaneAura FairyLightsAura BlizzardAura AlterElements AlterLegend NorthStar roll'.split()
# candy cane: soft slanted stripes of red and white light in one round glow (27 Dec: turning arms could be read as a forbidden sign)
u_=(xx-CX)*.80+(yy-CY)*.60+14*np.sin((yy-CY)/46.);q_=np.hypot(xx-CX,(yy-CY)*.86)/250;m_=ss(1.05,.35,q_);st=np.cos(u_/33.);r_=ss(.1,.75,st);w_=ss(.1,.75,-st)
put('CandyCaneAura',many((r_*m_)[...,None]*A(1,.10,.14),(w_*m_*.82)[...,None]*A(1,.94,.92),glow((1,.35,.35),230,.35)))
def tile(s):
    w=9;o=np.zeros((((len(ORDER)+w-1)//w)*(s+22),w*(s+6),3))+.08
    for i,k in enumerate(ORDER):
        a=cv2.resize(cv2.imread(f'portrait/{k}.png',-1),(s,s),interpolation=cv2.INTER_AREA)/255.;y,x=i//w*(s+22),i%w*(s+6);b=np.zeros((s,s,3))+np.array((123,102,91))/255;o[y:y+s,x:x+s]=b*(1-a[...,3:])+a[...,:3]*a[...,3:]
    o=(o*255).clip(0,255).astype(np.uint8)
    if s>90:
        for i,k in enumerate(ORDER):cv2.putText(o,k,(i%w*(s+6)+4,i//w*(s+22)+s+15),0,.42,(255,255,255),1,cv2.LINE_AA)
    return o
cv2.imwrite('portraits.png',tile(170));cv2.imwrite('portraits_60.png',tile(60))
