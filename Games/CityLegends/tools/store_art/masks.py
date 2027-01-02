from cine import *
A,B=rd('icA'),rd('icB'); d=cv2.absdiff(A,B).max(2); m=(d>14).astype(np.uint8)*255; m[:, :212]=0; m[:,922:]=0; m[:466]=0; m[758:]=0
m=biggest(m,7); cv2.imwrite('m_ic.png',m)
S=rd('sule8'); hsv=cv2.cvtColor(S,cv2.COLOR_BGR2HSV); sure=((hsv[...,0]>14)&(hsv[...,0]<32)&(hsv[...,1]>150)&(hsv[...,2]>150)).astype(np.uint8); sure[:490]=0; sure[:,:520]=0; sure=cv2.erode(sure,np.ones((5,5),np.uint8))
m=biggest(grab(S,(430,444,852,302),sure),11); cv2.imwrite('m_s8.png',m)
C=rd('ch3'); hsv=cv2.cvtColor(C,cv2.COLOR_BGR2HSV); sure=((hsv[...,0]>18)&(hsv[...,0]<32)&(hsv[...,1]>170)&(hsv[...,2]>120)).astype(np.uint8); sure[:,:445]=0; sure[:,900:]=0; sure[:480]=0; sure=cv2.erode(sure,np.ones((5,5),np.uint8))
m=biggest(grab(C,(436,436,474,252),sure),11); cv2.imwrite('m_ch3.png',m)
v=[]
for p,q in((A,'m_ic'),(S,'m_s8'),(C,'m_ch3')):
    k=cv2.imread(q+'.png',0); z=p.copy(); z[k==0]=z[k==0]//4+np.array([90,0,90],np.uint8); v.append(cv2.resize(z,(677,405)))
cv2.imwrite('v_masks.png',np.vstack(v))
