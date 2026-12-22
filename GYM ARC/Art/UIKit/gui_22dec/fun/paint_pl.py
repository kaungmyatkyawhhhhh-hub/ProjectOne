# paintover: the same hall, but fun: one bright colour per training zone, coloured plates, neon. python paint.py
import cv2,numpy as np
I=cv2.imread('../ironhouse/walk.jpg');H,W=I.shape[:2]
def fg(r):
    m=np.zeros((H,W),np.uint8);cv2.grabCut(I,m,r,np.zeros((1,65)),np.zeros((1,65)),4,cv2.GC_INIT_WITH_RECT);return np.isin(m,(1,3)).astype(np.float32)
F=np.maximum(fg((468,200,275,544)),fg((806,240,413,504)))
box=np.zeros((H,W),np.float32);cv2.fillPoly(box,[np.array([(470,400),(540,300),(560,200),(690,200),(690,300),(745,400),(735,590),(680,745),(510,745),(535,600),(470,590)]),np.array([(806,440),(950,400),(985,240),(1219,240),(1219,745),(1000,745),(1000,590),(806,555)])],1)
F=cv2.GaussianBlur(cv2.morphologyEx(F*box,cv2.MORPH_CLOSE,np.ones((7,7))),(0,0),1.2)
O=I.astype(np.float32);hx=lambda c:np.array([int(c[k:k+2],16) for k in(5,3,1)],np.float32)
def zone(poly,c,gain,amt,feather=1.5):
    global O
    m=np.zeros((H,W),np.float32);cv2.fillPoly(m,[np.array(poly)],1);m=cv2.GaussianBlur(m,(0,0),feather)[:,:,None]*(1-F[:,:,None])*amt;L=O.mean(2,keepdims=True)/255;col=np.clip(hx(c)*L*gain+np.clip(L-.75,0,1)*300,0,255);O=O*(1-m)+col*m
def glow(poly,c,s,a,line=0):
    global O
    m=np.zeros((H,W),np.float32)
    (cv2.polylines(m,[np.array(poly)],False,1,line,cv2.LINE_AA) if line else cv2.fillPoly(m,[np.array(poly)],1));g=cv2.GaussianBlur(m,(0,0),s);g=g/max(g.max(),1e-6);O=O+hx(c)*g[:,:,None]*a*(1-F[:,:,None]*.75)
    if line: k=np.clip(m,0,1)[:,:,None]*(1-F[:,:,None]);O=O*(1-k)+(hx(c)*.45+140)*k
B,G,R,Y,Or,P='#2f8dff','#22d68a','#ff4a5a','#ffc526','#ff8a2a','#a45bff'
zone([(0,725),(478,402),(700,440),(975,745),(0,745)],'#6a6a72',2.4,.55)
for (x,y,a,b),c in(((157,433,31,27),R),((105,367,21,19),Y),((18,433,24,24),R),((132,398,13,11),G),((212,366,11,14),G),((173,408,13,14),B),((285,411,13,19),Y),((343,399,9,14),R),((0,368,18,20),B),((389,394,6,11),Y)):
    m=np.zeros((H,W),np.float32);cv2.ellipse(m,(x,y),(a,b),0,0,360,1,-1);m=cv2.GaussianBlur(m,(0,0),1)[:,:,None]*(1-F[:,:,None]);L=O.mean(2,keepdims=True)/255;O=O*(1-m)+np.clip(hx(c)*(.50+L*1.3)+np.clip(L-.7,0,1)*250,0,255)*m
def tint(x0,y0,x1,y1,c,th=150):
    global O
    r=O[y0:y1,x0:x1];L=r.mean(2);m=cv2.GaussianBlur((L>th).astype(np.float32),(0,0),1)[:,:,None]*(1-F[y0:y1,x0:x1,None]);O[y0:y1,x0:x1]=r*(1-m)+(hx(c)*.62+95)*m;g=np.zeros((H,W),np.float32);g[y0:y1,x0:x1]=m[:,:,0];g=cv2.GaussianBlur(g,(0,0),16);O=O+hx(c)*g[:,:,None]*.55
# green floor arrows to the rack, like a path a kid can follow
P0,P1=np.array([560.,700.]),np.array([300.,452.])
for k in range(8):
    t=1-(1-k/7.5)**1.0;t=k/8;q=1/(1+2.0*t);c=P0+(P1-P0)*(1-q)/(1-1/3.0);w=46*q;u=(P1-P0)/np.linalg.norm(P1-P0);n=np.array([-u[1]*1.5,u[0]*.62]);tip=c+u*w*.75
    glow([tuple((c-n*w-u*w*.1).astype(int)),tuple(tip.astype(int)),tuple((c+n*w-u*w*.1).astype(int))],G,7,.6,max(3,int(15*q)))
O=O*1.06+4;O=np.clip(O,0,255)*(1-F[:,:,None])+np.clip(I*1.05,0,255)*F[:,:,None]
cv2.imwrite('hall_pl.jpg',np.clip(O,0,255).astype(np.uint8),[1,94]);
