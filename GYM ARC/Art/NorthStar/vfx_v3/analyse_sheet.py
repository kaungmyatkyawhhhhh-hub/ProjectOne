# Polaris Compass v3: key the magenta on the Gemini parts sheet and measure every FRONT and SIDE view.
import cv2, numpy as np, json, os
H=os.path.dirname(os.path.abspath(__file__)); im=cv2.imread(H+'/sheet/polaris_sheet_v3_gemini.jpg')
b,g,r=[im[:,:,i].astype(int) for i in range(3)]; m=(~((r>150)&(b>130)&(g<110)&(abs(r-b)<90))).astype(np.uint8)*255
m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((3,3),np.uint8)); n,lab,st,_=cv2.connectedComponentsWithStats(m)
hh,ww=m.shape; print('sheet',ww,hh); out={}
names=['STAR','STAR_SIDE','CORE','CORE_SIDE','RING_A','RING_A_SIDE','RING_B','RING_B_SIDE','SHARD','SHARD_SIDE','SIGIL','SIGIL_SIDE']
c=[]
for i in range(1,n):
    x,y,w,h,a=st[i]
    if a>700 and max(w,h)>0.08*ww*0.8 and w<0.2*ww and a/(w*h)>0.06 and not(w>h*3 and h>14 and g[lab==i].mean()<110): c.append((x,y,w,h,a,i))
for q in c: print(q)
np.save(H+'/gate/_lab.npy',lab.astype(np.int32)); json.dump([list(map(int,q)) for q in c],open(H+'/gate/_comp.json','w'))
