# Elemental light: fire off the left half, frost off the right. python make_light.py (same layout as ../loaded/v2/make_light.py: 10 x 10 studs, groove r 2.2)
import numpy as np, sys, os
from PIL import Image
from scipy.ndimage import gaussian_filter
src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"../loaded/v2/make_light.py"),encoding="utf8").read()
exec(src[:src.index("def corona(")])          # grid, noise, fbm, ss, save
R=np.radians
def mk(st):
    def f(k): return np.stack([np.interp(k,[s[0] for s in st],[s[1][c] for s in st]) for c in range(3)],-1)
    return f
FIRE=mk([(0,(150,22,6)),(.30,(240,70,14)),(.62,(255,138,38)),(.86,(255,206,110)),(1,(255,244,214))])
ICE=mk([(0,(38,92,190)),(.32,(84,170,245)),(.65,(158,222,255)),(1,(240,252,255))])
def corona(n,seed,t):
    S=1024; H=5.0; y,x=np.mgrid[0:S,0:S]; x=(x+.5)/S*2*H-H; y=H-(y+.5)/S*2*H
    r=np.hypot(x,y); a=np.arctan2(x,y); g1,g2=grid(seed),grid(seed+1); d=r-2.2; T=a/(2*np.pi)+.5
    # fire: strands that curl upward
    aw=a-np.sin(a)*np.clip(d,0,3)*.24+(fbm(g2,a*3+20,r*1.1+t,3)-.5)*.42*np.clip(d,0,1.6)
    st=1-np.abs(2*fbm(g1,(aw/(2*np.pi)+.5)*32,r*.55-t*2,4)-1); fi=1-np.abs(2*fbm(g2,(aw/(2*np.pi)+.5)*80,r*.9+5,3)-1)
    reach=1.95+1.35*fbm(g1,T*10+7,np.full_like(a,t+3),2)+.45*np.cos(a); q=np.clip(d/reach,0,1)
    f=np.maximum(ss(.52+.44*q,.80+.30*q,st)*(1-q)**.9,ss(.70+.25*q,.93+.12*q,fi)*(1-q)**1.1*.7)*(d>0)+np.exp(-np.clip(d,0,9)*1.9)*.30*(d>0)
    kf=np.clip(1.0-q*1.1+.2*fi,0,1)
    # frost: heavy cold air rolling off in soft folds, sinking a little at the sides (never straight rays)
    wx=(fbm(g2,x*.9+4,y*.9+t,3)-.5)*2.4; wy=(fbm(g1,x*.9+9,y*.9-t,3)-.5)*2.4
    fold=1-np.abs(2*fbm(g1,(x+wx)*1.15+30,(y+wy)*1.5-t*1.5+12,3)-1); bank=fbm(g2,(x+wx)*1.0+11,(y+wy)*1.2+5,4)
    reach2=1.95+1.1*fbm(g2,T*9+3,np.full_like(a,t+6),2)+.30*np.cos(a); p=np.clip(d/reach2,0,1)
    mist=ss(.34+.30*p,.72+.24*p,bank)*(1-p)**1.0*.55; need=ss(.70+.22*p,.95+.05*p,fold)*(1-p)**.9*.80
    i=np.maximum(mist,need)*(d>0)+np.exp(-np.clip(d,0,9)*2.0)*.36*(d>0)
    ki=np.clip(1.0-p*1.1+.25*need,0,1)
    inner=np.exp(-np.clip(-d,0,9)*5.5)*.50*(d<=0)
    w=ss(-.10,.10,x+.10*np.sin(y*4+t))         # the seam: fire left, frost right
    al=(np.clip(f,0,1)*(1-w)+np.clip(i,0,1)*w+inner)*ss(R(152),R(126),np.abs(a))*ss(4.95,4.3,r)
    rgb=FIRE(kf)*(1-w)[...,None]+ICE(ki)*w[...,None]
    save(n,rgb,gaussian_filter(al,.6)*.95)
corona("corona_a.png",11,0.0); corona("corona_b.png",29,4.0)
# falls: the legend's strands recoloured (lava / cold air)
F=np.asarray(Image.open("../loaded/v2/fall.png")).astype(float); lum=F[...,:3].mean(-1)/255; k=np.clip((lum-lum.min())/(lum.max()-lum.min()),0,1)
save("fall_fire.png",FIRE(k),F[...,3]/255); save("fall_ice.png",ICE(k),F[...,3]/255)
S=512; y,x=np.mgrid[0:S,0:S]; x=(x+.5)/S*2-1; y=(y+.5)/S*2-1; r=np.hypot(x,y); a=np.arctan2(y,x); g=grid(8)
rim=.66+.26*fbm(g,(a/(2*np.pi)+.5)*11,r*0+2,3)
cr=1-np.abs(2*fbm(g,x*5+20,y*5+9,3)-1); crack=ss(.90,.985,cr)*ss(1,.6,r/rim)      # glowing cracks in the floor
frost=ss(.40,.70,fbm(g,x*7+40,y*7+3,4))*ss(1,.45,r/rim)*.55
w=ss(-.05,.05,x+.04*np.sin(y*9)); al=(ss(1,.3,r/rim)*.26+crack*.8)*(1-w)+(ss(1,.3,r/rim)*.22+frost)*w
save("pool.png",FIRE(np.clip(.45+crack*.6-r*.3,0,1))*(1-w)[...,None]+ICE(np.clip(.95-r*.8,0,1))*w[...,None],gaussian_filter(al,.8)*ss(1,.85,r)*ss(.02,.3,r))
