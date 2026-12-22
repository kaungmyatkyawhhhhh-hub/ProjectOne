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
zone([(0,745),(0,452),(262,446),(300,458),(478,400),(0,722)],B,2.9,.82)           # leg zone floor
zone([(0,725),(478,402),(700,440),(975,745),(0,745)],'#5a5f78',2.6,.75)               # walkway, clean grey
zone([(722,470),(1219,470),(1219,745),(978,745)],G,2.7,.80)                              # arm zone floor
glow([(0,728),(478,404)],Or,10,.8,5);glow([(716,462),(978,745)],Or,10,.8,5)
zone([(0,228),(265,262),(265,410),(0,410)],B,1.9,.55);glow([(0,232),(262,266)],B,12,.9,5)
zone([(320,292),(452,292),(452,398),(320,398)],R,2.6,.85);glow([(322,300),(450,300),(450,396),(322,396)],R,26,.75)
zone([(728,310),(940,270),(940,440),(728,460)],G,1.7,.45)
for (x,y,a,b),c in(((157,433,31,27),R),((105,367,21,19),Y),((18,433,24,24),R),((132,398,13,11),G),((212,366,11,14),G),((173,408,13,14),B),((285,411,13,19),Y),((343,399,9,14),R),((0,368,18,20),B),((389,394,6,11),Y)):
    m=np.zeros((H,W),np.float32);cv2.ellipse(m,(x,y),(a,b),0,0,360,1,-1);m=cv2.GaussianBlur(m,(0,0),1)[:,:,None]*(1-F[:,:,None]);L=O.mean(2,keepdims=True)/255;O=O*(1-m)+np.clip(hx(c)*(.50+L*1.3)+np.clip(L-.7,0,1)*250,0,255)*m
def tint(x0,y0,x1,y1,c,th=150):
    global O
    r=O[y0:y1,x0:x1];L=r.mean(2);m=cv2.GaussianBlur((L>th).astype(np.float32),(0,0),1)[:,:,None]*(1-F[y0:y1,x0:x1,None]);O[y0:y1,x0:x1]=r*(1-m)+(hx(c)*.62+95)*m;g=np.zeros((H,W),np.float32);g[y0:y1,x0:x1]=m[:,:,0];g=cv2.GaussianBlur(g,(0,0),16);O=O+hx(c)*g[:,:,None]*.55
tint(0,0,400,215,B);tint(700,0,1219,130,G,170);tint(402,112,697,224,Or,185);tint(400,0,700,105,P,170)
O=O*1.06+4;O=np.clip(O,0,255)*(1-F[:,:,None])+np.clip(I*1.05,0,255)*F[:,:,None]
cv2.imwrite('hall_fun.jpg',np.clip(O,0,255).astype(np.uint8),[1,94]);cv2.imwrite('_fg.png',(F*255).astype(np.uint8))
