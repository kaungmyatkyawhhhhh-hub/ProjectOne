# clean hall without Ned (right half = mirrored left), coloured plates, a warm spotlight on the goal machine
import cv2,numpy as np
I=cv2.imread('../ironhouse/walk.jpg');H,W=I.shape[:2];m=np.zeros((H,W),np.uint8);cv2.grabCut(I,m,(468,200,275,544),np.zeros((1,65)),np.zeros((1,65)),4,cv2.GC_INIT_WITH_RECT);F=np.isin(m,(1,3)).astype(np.float32)
b=np.zeros((H,W),np.float32);cv2.fillPoly(b,[np.array([(470,400),(540,300),(540,200),(690,200),(690,300),(745,400),(735,590),(680,745),(510,745),(535,600),(470,590)])],1);F=cv2.GaussianBlur(cv2.morphologyEx(F*b,cv2.MORPH_CLOSE,np.ones((7,7))),(0,0),1.1)[:,:,None]
O=I.astype(np.float32);M=O[:,::-1].copy();M[286:306,W-452:W-318]=O[286:306,318:452]
bd=O[300:372,274:336].copy();M[300:372,W-336:W-274]=bd
s=np.clip((np.arange(W)-738)/10,0,1)[None,:,None]*(1-F);O=O*(1-s)+M*s
hx=lambda c:np.array([int(c[k:k+2],16) for k in(5,3,1)],np.float32)
B,G,R,Y='#2f8dff','#22d68a','#ff4a5a','#ffc526'
E=[(157,433,31,27,R),(105,367,21,19,Y),(18,433,24,24,R),(132,398,13,11,G),(212,366,11,14,G),(173,408,13,14,B),(285,411,13,19,Y),(343,399,9,14,R),(0,368,18,20,B),(389,394,6,11,Y)]
for x,y,p,q,c in E+[(W-1-x,y,p,q,{R:B,B:R,Y:G,G:Y}[c]) for x,y,p,q,c in E]:
    k=np.zeros((H,W),np.float32);cv2.ellipse(k,(x,y),(p,q),0,0,360,1,-1);k=cv2.GaussianBlur(k,(0,0),1)[:,:,None]*(1-F);L=O.mean(2,keepdims=True)/255;O=O*(1-k)+np.clip(hx(c)*(.42+L*1.15)+np.clip(L-.7,0,1)*250,0,255)*k
O=O*(1-F)*.92+O*F
c=np.zeros((H,W),np.float32);cv2.fillPoly(c,[np.array([(1010,150),(1052,150),(1190,470),(880,470)])],1);v=np.clip((np.arange(H)-150)/320,0,1)[:,None];c=cv2.GaussianBlur(c*(1-.55*v),(0,0),9)[:,:,None]*(1-F);O=O+hx('#ffb15a')*c*.34
e=np.zeros((H,W),np.float32);cv2.ellipse(e,(1040,455),(168,34),0,0,360,1,-1);e=cv2.GaussianBlur(e,(0,0),13)[:,:,None]*(1-F);O=O*(1+e*.9)+hx('#ff9a3d')*e*.30
O=np.clip(O,0,255).astype(np.uint8);q=np.zeros((H,W),np.uint8);q[288:610,732:760]=255;q[(F[:,:,0]>.02)]=0;q=cv2.dilate(q,np.ones((3,3)));q[F[:,:,0]>.5]=0;O=cv2.inpaint(O,q,5,cv2.INPAINT_TELEA).astype(np.float32)
cv2.imwrite('hall.jpg',np.clip(O,0,255).astype(np.uint8),[1,94])
