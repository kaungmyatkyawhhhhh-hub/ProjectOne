# the aura picture: only light. Ribbons of light turning round an empty middle, a soft glow behind -> <out>/aura.png (512)
import numpy as np,cv2,sys
S=1024;y,x=np.mgrid[0:S,0:S]/S;I=np.zeros((S,S,3))
def blob(cx,cy,r,c,p=2):global I;d=np.hypot((x-cx)/r[0],(y-cy)/r[1]);I+=np.exp(-d**p)[...,None]*np.array(c)
blob(.5,.52,(.26,.36),(.20,.06,.62));blob(.5,.62,(.12,.24),(.22,.12,.55))
for ph,c in((0,(.62,.25,1.)),(2.1,(.36,.30,1.)),(4.2,(.95,.45,1.))):
    L=np.zeros((S,S));t=np.linspace(0,1,900);a=ph+t*5.2;R=.15+.15*np.sin(t*np.pi)**.8;px=.5+R*np.cos(a);py=.90-t*.80+.035*np.sin(a);w=.030*np.sin(t*np.pi)**.7*(.55+.45*np.sin(a))+.004;f=np.sin(t*np.pi)**.6*(.55+.45*np.sin(a))
    for X,Y,W_,F in zip(px,py,w,f):cv2.circle(L,(int(X*S),int(Y*S)),max(1,int(W_*S)),float(max(F,L[int(Y*S),int(X*S)]*0)),-1,cv2.LINE_AA)
    I+=cv2.GaussianBlur(L,(0,0),7)[...,None]*np.array(c)*.95+cv2.GaussianBlur(L,(0,0),38)[...,None]*np.array(c)*.75+cv2.GaussianBlur(np.clip(L-.45,0,1),(0,0),4)[...,None]*.9
rn=np.random.default_rng(4)
for _ in range(16):blob(.5+rn.normal(0,.17),rn.uniform(.12,.85),(.0065*rn.uniform(.7,1.7),)*2,(1.1,.95,1.2),1.3)
I=1-np.exp(-I*1.25);A=np.clip(I.max(2)*1.12,0,1);C=I/np.maximum(I.max(2,keepdims=True),1e-4)
e=np.clip(np.minimum.reduce([x,1-x,y,1-y])/.05,0,1);A*=e
o=np.dstack([C[...,::-1]*255,A*255]).astype(np.uint8);cv2.imwrite(sys.argv[1]+'/aura.png',cv2.resize(o,(512,512),interpolation=cv2.INTER_AREA))
