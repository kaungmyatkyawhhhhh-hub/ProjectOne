# Living Legend v2 "ECLIPSE": the light art. python make_light.py
# corona_a/b.png 1024: light burning off the plate's groove (two moments, cross-faded in game); quad = 10 x 10 studs at scale 1, groove at r 2.2
# fall.png 512x1024: light pouring down, tiles along its length; pool.png 512: where it lands
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates
def grid(seed,n=64):
    return np.random.default_rng(seed).random((n,n))
def noise(g,x,y):
    n=g.shape[0]; return map_coordinates(np.pad(g,((0,1),(0,1)),mode="wrap"),[np.mod(y,n),np.mod(x,n)],order=1,mode="nearest")
def fbm(g,x,y,o=4):
    s=0;a=.5
    for i in range(o): s=s+a*noise(g,x*2**i+i*17,y*2**i+i*9); a*=.5
    return s/(1-.5**o)
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def ramp(k):   # k 0..1 heat -> colour: deep amber, gold, near white
    st=[(0,(196,92,14)),(.35,(255,160,32)),(.7,(255,206,96)),(1,(255,248,222))]
    out=np.zeros(k.shape+(3,))
    for c in range(3): out[...,c]=np.interp(k,[s[0] for s in st],[s[1][c] for s in st])
    return out
def save(n,rgb,a): Image.fromarray(np.dstack([rgb,np.clip(a,0,1)*255]).clip(0,255).astype("uint8"),"RGBA").save(n); print(n,round(float(a.max()),2),"border",round(float(max(a[0].max(),a[-1].max(),a[:,0].max(),a[:,-1].max())),3))
def corona(n,seed,t):
    S=1024; H=5.0; y,x=np.mgrid[0:S,0:S]; x=(x+.5)/S*2*H-H; y=H-(y+.5)/S*2*H
    r=np.hypot(x,y); a=np.arctan2(x,y)            # 0 = top
    g1,g2=grid(seed),grid(seed+1)
    d=r-2.2                                        # distance off the groove
    # strands leave the groove and bend upward, like heat
    lift=np.sin(a)*np.clip(d,0,3)*.20
    aw=a-lift+(fbm(g2,a*3+20,r*1.1+t,3)-.5)*.38*np.clip(d,0,1.6)
    P=64/(2*np.pi)
    st=fbm(g1,(aw/(2*np.pi)+.5)*64*.5,r*.55-t*2,4); st=1-np.abs(2*st-1)     # ridges = strands
    fine=fbm(g2,(aw/(2*np.pi)+.5)*64*1.25,r*.9+5,3); fine=1-np.abs(2*fine-1)
    reach=1.75+1.45*fbm(g1,(a/(2*np.pi)+.5)*64*.16+7,np.full_like(a,t+3),2)+.45*np.cos(a)  # uneven crown, taller at the top
    q=np.clip(d/reach,0,1)
    body=ss(.52+.44*q,.80+.30*q,st)*(1-q)**.9*(d>0)
    thin=ss(.70+.25*q,.93+.12*q,fine)*(1-q)**1.1*(d>0)*.7
    veil=np.exp(-np.clip(d,0,9)*1.9)*.30*(d>0)
    inner=np.exp(-np.clip(-d,0,9)*5.5)*.55*(d<=0)  # a little spill inwards, never over the face
    al=np.clip(np.maximum(body,thin)+veil,0,1)+inner
    gap=ss(R(150),R(122),np.abs(a))                # the plate is open at the bottom: no corona there
    edge=ss(4.95,4.3,r)
    al*=gap*edge
    k=np.clip(1.05-q*1.05+.25*thin,0,1)
    save(n,ramp(k),gaussian_filter(al,.6)*.95)
R=np.radians
corona("corona_a.png",11,0.0); corona("corona_b.png",29,4.0)
def fall():
    W,Hh=512,1024; y,x=np.mgrid[0:Hh,0:W]; u=(x+.5)/W*2-1; v=(y+.5)/Hh      # tiles in v
    g=grid(5); uw=u+.10*np.sin(2*np.pi*v+u*2)+.04*np.sin(4*np.pi*v+1)
    def layer(vv): return sum(w*noise(g,uw*f+40,vv*m) for f,w,m in((9,1.,3),(21,.7,6),(37,.35,8)))/2.05
    s=layer(v)*v+layer(v+1)*(1-v)                                          # bottom row = top row
    s=1-np.abs(2*((s-.5)*1.25+.5)-1)
    env=np.clip(1-np.abs(u)**1.8,0,1)*ss(.98,.6,np.abs(u))
    al=(ss(.74,.99,s)*.85+.10)*env
    save("fall.png",ramp(np.clip(.15+al*.95,0,1)),al)
fall()
def pool():
    S=512; y,x=np.mgrid[0:S,0:S]; x=(x+.5)/S*2-1; y=(y+.5)/S*2-1; r=np.hypot(x,y); a=np.arctan2(y,x); g=grid(8)
    rim=.66+.26*fbm(g,(a/(2*np.pi)+.5)*64*.17,r*0+2,3)
    st=fbm(g,(a/(2*np.pi)+.5)*64*.62,r*2.2,3); st=1-np.abs(2*st-1)
    al=(ss(1,.35,r/rim)*.28+ss(.72,.98,st)*.55*ss(1,.6,r/rim))*ss(.05,.5,r)
    save("pool.png",ramp(np.clip(1.0-r*1.1,0,1)),gaussian_filter(al,1.)*ss(1,.85,r))
pool()
bg=Image.new("RGB",(2048,1024),(58,50,46))
for i,n in enumerate(("corona_a.png","corona_b.png","fall.png","pool.png")):
    im=Image.open(n); im.thumbnail((512,1024)); bg.paste(im,(i*512,0),im)
bg.crop((0,0,2048,1024)).resize((1400,700)).save("sheet.jpg",quality=88)
