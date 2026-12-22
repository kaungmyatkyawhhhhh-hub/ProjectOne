# GYM ARC "LOADED" sprites (22 Dec 2026): hard cel shapes, colours baked per aura (a tint can't keep a white core).
# python make_sprites.py  -> <name>_mantle.png (4x4 loop), <name>_tongue.png (4x4 one-shot), chip.png, chalk.png (4x4)
import numpy as np, sys
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates, distance_transform_edt
SS=2; C=256*SS; N=16
rng=np.random.default_rng(7)
def hexc(h): return np.array([int(h[i:i+2],16) for i in (1,3,5)],float)
PAL={"legend":dict(core="#FFF9E0",body="#FFC23C",mid="#F08A1C",edge="#7A3A0A")}
# periodic noise: scrolls exactly one tile in N frames, so the loop has no seam
def tile(seed,cells):
    r=np.random.default_rng(seed); g=r.random((cells,cells)); return g
def noise(g,x,y):
    n=g.shape[0]; return map_coordinates(g,[(y*n)%n,(x*n)%n],order=3,mode="grid-wrap")
yy,xx=np.mgrid[0:C,0:C]; u=(xx+.5)/C*2-1; v=1-(yy+.5)/C      # u -1..1, v 0 bottom..1 top
G1,G2,G3=tile(1,5),tile(2,9),tile(3,4)
def cel(field,pal,outline=0.012):
    """field>0 inside; bigger = deeper. Four flat bands, antialiased by the downsample."""
    out=np.zeros((C,C,4)); 
    inside=field>0
    d=distance_transform_edt(inside)/C
    col=np.zeros((C,C,3)); col[:]=hexc(pal["edge"])
    col[d>outline]=hexc(pal["mid"]); col[(d>outline+0.012)&(field>.16)]=hexc(pal["body"]); col[(d>outline+0.02)&(field>.46)]=hexc(pal["core"])
    out[...,:3]=col; out[...,3]=inside*255.
    return out
def down(a):
    al=a[...,3:]/255.; p=a[...,:3]*al
    f=lambda z:z.reshape(C//SS,SS,C//SS,SS,-1).mean((1,3))
    al2=f(al); rgb=f(p)/np.maximum(al2,1e-4)
    # bleed edge colour outwards so filtering never shows black
    rgb[al2[...,0]<.02]=a[...,:3][a[...,3]>0].mean(0)*.5 if (a[...,3]>0).any() else 0
    return np.concatenate([rgb,al2*255],-1).clip(0,255).astype(np.uint8)
def sheet(frames,name):
    c=C//SS; S=np.zeros((c*4,c*4,4),np.uint8)
    for i,f in enumerate(frames): S[(i//4)*c:(i//4+1)*c,(i%4)*c:(i%4+1)*c]=f
    Image.fromarray(S).save(name); print(name,S.shape,"max alpha on cell border",max(int(f[0,:,3].max()) for f in frames))
# heat ramp instead of ink: sharp silhouette, dark amber rim melting to gold, a small cream heart low in the flame
def heat(field,pal,low):
    ks=np.array([0,.10,.26,.50,.85]); cs=np.stack([hexc(pal[k]) for k in("edge","mid","body","body","core")])
    f=np.clip(field*low,0,1); out=np.zeros((C,C,4))
    for k in range(3): out[...,k]=np.interp(f,ks,cs[:,k])
    out[...,3]=(field>0)*255.; return out
# MANTLE: separate slim tongues round the body, tall at the shoulders' outside, low in the middle; tips curl OUT; each
# one is born and dies inside the loop (rises, thins, breaks off), so nothing slides like a curtain
TONGUES=[(-.78,.36,.085,.10),(-.62,.60,.105,.55),(-.44,.80,.115,.02),(-.27,.52,.09,.70),(-.08,.30,.075,.33),(.11,.34,.075,.85),(.28,.56,.09,.24),(.45,.78,.115,.48),(.63,.56,.105,.95),(.79,.34,.085,.64)]
def mantle(t):
    f=np.full((C,C),-1.); wob=noise(G1,u*.5,v*.7-t)*.6+noise(G2,u*.5,v*.7-t)*.4-.5
    for i,(cx,h,w,ph) in enumerate(TONGUES):
        p=(t+ph)%1; k=np.sin(np.pi*p)**.6                      # life 0..1..0
        hh=h*(.50+.50*k)*1.05; base=.03+.16*max(0,p-.62)/.38   # lifts off the floor as it dies
        s=(v-base)/max(hh-base,.05); ss=np.clip(s,0,1); sg=np.sign(cx)
        x=(u-(cx*(.90+.10*k)+sg*(-.05*np.sin(np.pi*ss)+.13*ss**2.6)+.030*np.sin(2*np.pi*p-ss*5)*ss))/(w*(.45+.55*k))
        prof=np.clip(np.sin(np.pi*ss**.52),0,None)**.62*(1-.30*ss)
        g=np.where((s>0)&(s<1),prof-np.abs(x+wob*.9*ss),-1)
        f=np.maximum(f,g)
    return f
# TONGUE: one flame licking up, breaking off and shrinking to a point (it leaves by shrinking, not fading)
def tongue(t):
    # a real teardrop: pointed root, fat belly a third of the way up, one curled tip; then the root lets go of the floor
    grow=min(1,.42+t*2.2); h=.90*grow; base=.03+max(0,(t-.40)/.60)**1.3*.60
    s=(v-base)/max(h-base+.02,.05); w=.40*(1-max(0,t-.45)*1.45)
    if w<=.02: return np.full((C,C),-1.)
    ss=np.clip(s,0,1); x=(u-(.30*ss**2.4*np.sin(2.0+t*3.2)+.07*np.sin(5*ss-7*t)*ss))/w
    f=np.where((s>0)&(s<1),np.clip(np.sin(np.pi*ss**.70),0,None)**.85*(1-.25*ss)-np.abs(x),-1)
    return f+(noise(G1,u*.35,v*.6-t*.8)-.5)*.26*np.clip(ss*2,0,1)*(f>-.5)
def rooted(a,t):   # the lowest part melts into the floor instead of ending in a flat cut
    base=.03+max(0,(t-.40)/.60)**1.3*.60; a[...,3]*=np.clip((v-base)/.24,0,1)**.8; return a
# CHALK: uneven lobes that swell, then thin out into separate bits
LB=[(2*np.pi*i/10+rng.uniform(-.25,.25),rng.uniform(.10,.46) if i%3 else .08,rng.uniform(.17,.33)) for i in range(10)]
def chalk(t):
    e=1-(1-t)**3; f=np.full((C,C),-1.); y=v*2-1
    for a,d,r in LB:
        rr=r*(.55+.75*e)*(1-max(0,t-.45)*1.65)
        if rr<=.01: continue
        f=np.maximum(f,1-np.hypot(u-np.cos(a)*d*(.4+1.15*e),y-np.sin(a)*d*.8*(.4+1.15*e))/rr)
    return f
if __name__=="__main__":
    for n,p in PAL.items():
        sheet([down(heat(mantle(i/N),p,np.clip(1.15-v*.75,.3,1))) for i in range(N)],f"{n}_mantle.png")
        sheet([down(rooted(heat(tongue(i/N),p,np.clip(1.25-v*.6,.4,1)),i/N)) for i in range(N)],f"{n}_tongue.png")
    ch=dict(core="#FFFFFF",body="#EFE9DF",mid="#CFC6B8",edge="#8E8477")
    sheet([down(cel(chalk(i/N),ch)) for i in range(N)],"chalk.png")
    # CHIP: knurl diamond, 2:1, split in a light and a dark facet (white: tinted in game)
    y=v*2-1; f=1-(np.abs(u)/.40+np.abs(y)/.82)
    a=np.zeros((C,C,4)); a[...,:3]=np.where((u+y*.12<0)[...,None],255.,175.); a[f<.16,:3]=95.; a[...,3]=(f>0)*255.
    Image.fromarray(down(a)).resize((128,128),Image.LANCZOS).save("chip.png")
