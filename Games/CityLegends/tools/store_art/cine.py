import cv2, numpy as np
from PIL import Image
LOGO='../../imports/sync/logo/mc_logo_words.png'
def rd(n): return cv2.imread(n+'.png')
def grab(im, rect, sure=None, it=6):
    m=np.zeros(im.shape[:2],np.uint8); b=np.zeros((1,65)); f=np.zeros((1,65))
    cv2.grabCut(im,m,rect,b,f,it,cv2.GC_INIT_WITH_RECT)
    if sure is not None:
        m[sure>0]=cv2.GC_FGD; cv2.grabCut(im,m,None,b,f,3,cv2.GC_INIT_WITH_MASK)
    return ((m==1)|(m==3)).astype(np.uint8)*255
def biggest(m, close=9):
    m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((close,close),np.uint8))
    n,l,s,_=cv2.connectedComponentsWithStats(m); k=1+np.argmax(s[1:,4]); m=(l==k).astype(np.uint8)*255
    c,_=cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); o=np.zeros_like(m); cv2.drawContours(o,c,-1,255,-1); return o
def heal(im, boxes, r=5):
    m=np.zeros(im.shape[:2],np.uint8)
    for p in boxes: cv2.fillPoly(m,[np.array(p,np.int32)],255) if isinstance(p[0],(list,tuple)) else cv2.rectangle(m,(p[0],p[1]),(p[2],p[3]),255,-1)
    return cv2.inpaint(im,m,r,cv2.INPAINT_TELEA)
def blurbg(im, fg, ground, rad):
    """fg stays sharp; the rest goes soft above `ground` (y where the sharp ground starts)"""
    h,w=im.shape[:2]; a=fg.astype(np.float32)/255
    f=im.astype(np.float32); k=1-a                      # spread the background under the car first: no yellow halo
    num=cv2.GaussianBlur(f*k[...,None],(0,0),rad); den=cv2.GaussianBlur(k,(0,0),rad)[...,None]
    b=num/np.maximum(den,1e-3)
    y=np.arange(h)[:,None].astype(np.float32); t=np.clip((ground-y)/60,0,1)*(1-cv2.GaussianBlur(a,(0,0),1.1))
    return f*(1-t[...,None])+b*t[...,None]
def grade(f, fg, con=1.25, dark=1.0, vig=.55, warm=(1.10,1.0,.86), cool=(.88,1.0,1.16), sat=1.12, mid=.42, c=(.5,.6)):
    x=np.clip(f/255,0,1)**1.12*dark
    L=(x*[.114,.587,.299]).sum(2,keepdims=True)
    t=np.clip(L*1.5,0,1); wr=np.array(warm[::-1]); cr=np.array(cool[::-1]); x=x*(cr*(1-t)+wr*t)
    x=np.clip(x,0,1.4); x=mid+(x-mid)*con; x=np.clip(x,0.0,None); x=x/(1+np.maximum(x-.85,0)*.55)
    L=(x*[.114,.587,.299]).sum(2,keepdims=True); x=L+(x-L)*sat
    h,w=x.shape[:2]; Y,X=np.mgrid[0:h,0:w]; d=np.hypot((X/w-c[0])*1.15,(Y/h-c[1])*1.05); v=1-vig*np.clip((d-.25)/.6,0,1)**1.5
    return np.clip(x*v[...,None],0,1.2)
def glow(x, lamps, col=(1.0,.97,.90)):
    h,w=x.shape[:2]; Y,X=np.mgrid[0:h,0:w].astype(np.float32); g=np.zeros_like(x)
    for (cx,cy,r,p) in lamps:
        d=np.hypot(X-cx,Y-cy); s=np.exp(-(d/(r*.28))**2)*1.5+np.exp(-(d/r)**1.3)*.55+np.exp(-(np.abs(Y-cy)/(r*.035))-(np.abs(X-cx)/(r*2.2))**1.2)*.5
        g+=s[...,None]*p*np.array(col)
    return 1-(1-np.clip(x,0,1))*(1-np.clip(g,0,1))
def bloom(x,amt=.35,thr=.72,r=18):
    b=np.clip(x-thr,0,1).astype(np.float32); return x+cv2.GaussianBlur(b,(0,0),r)*amt*2
def crisp(x,a=.55,r=1.4): 
    x=x.astype(np.float32); return np.clip(x+(x-cv2.GaussianBlur(x,(0,0),r))*a,0,1)
def logo(x, cx, cy, w, over=None, a=1, shade=.55):
    l=Image.open(LOGO).convert('RGBA'); l=l.resize((w,round(l.height*w/l.width)),Image.LANCZOS); l=np.asarray(l).astype(np.float32)/255
    H,W=x.shape[:2]; lay=np.zeros((H,W,4),np.float32); y0=round(cy-l.shape[0]/2); x0=round(cx-w/2)
    ys,xs=max(0,y0),max(0,x0); ye,xe=min(H,y0+l.shape[0]),min(W,x0+w); lay[ys:ye,xs:xe]=l[ys-y0:ye-y0,xs-x0:xe-x0]
    al=lay[...,3]*a; sh=cv2.GaussianBlur(np.roll(al,round(w*.012),0),(0,0),w*.02)*shade
    keep=1-(over if over is not None else 0)
    x=x*(1-(sh*keep)[...,None]); al=al*keep
    return x*(1-al[...,None])+lay[...,:3][...,::-1]*al[...,None]
def save(x,n,size): 
    im=Image.fromarray((np.clip(x,0,1)[...,::-1]*255+.5).astype(np.uint8)); im.resize(size,Image.LANCZOS).save(n) if im.size!=size else im.save(n)
