import sys,json,numpy as np; S=sys.argv[1]; sys.path.insert(0,'tools/newcar/m3f80')
from curve3 import *
C={k:np.array(v,float) for k,v in json.load(open(S+'/window_contours.json')).items()}
f={'side15':lambda x,y:(y<397)&~((x>375)&(x<445)&(y>330)),
 'c02':lambda x,y:(x<1385)&(y<352)&~((x>1130)&(y>200)),'a02':lambda x,y:(x<1150)&(y<290)&~((x>760)&(y>200)),
 'c01':lambda x,y:((y<296)&(x<700)&~((x>255)&(y>230)&(x<600))|(x>690)&(y<388)&(y>230)),'w1':lambda x,y:(x>430)&(y<395)&~((y>330)&(x<560))&~((y>385)&(x<680))}
# outer edge only: keep contour points whose outward side is white: take, per view, points on the convex hull-ish
import cv2
ce={'side15':(655,350),'c02':(1290,250),'a02':(1000,220),'c01':(480,260),'w1':(600,300)}
seen={}
for k,c in C.items():
    m=f[k](c[:,0],c[:,1]); 
    a=np.degrees(np.arctan2(c[:,1]-ce[k][1],c[:,0]-ce[k][0])).round().astype(int); rr=np.hypot(*(c-ce[k]).T); mx={}
    for q,z in zip(a[m],rr[m]): mx[q]=max(mx.get(q,0),z)
    m=m&np.array([z>mx.get(q,0)-4 for q,z in zip(a,rr)])
    # split
    idx=np.where(m)[0]; runs=np.split(idx,np.where(np.diff(idx)>1)[0]+1); seen[k]=[c[r] for r in runs if len(r)>12]
    # drop inner edges: point must be the topmost / outermost: test pixel 4 px outward bright handled below
img={k:cv2.cvtColor(view(k).i,cv2.COLOR_BGR2GRAY) for k in C}
for k in seen:
    out=[]
    for r in seen[k]:
        d=r-np.array(ce[k]); d/=np.linalg.norm(d,axis=1,keepdims=True); q=(r+d*5).astype(int); b=img[k][np.clip(q[:,1],0,img[k].shape[0]-1),np.clip(q[:,0],0,img[k].shape[1]-1)]>150
        i=np.where(b)[0]; 
        for s in np.split(i,np.where(np.diff(i)>3)[0]+1):
            if len(s)>12: out.append(r[s])
    seen[k]=out; print(k,[ (len(r),r[0].tolist(),r[-1].tolist()) for r in out])
import pickle; pickle.dump(seen,open(S+'/frame_seen.pkl','wb'))
v=view('side15'); 
st=[(-.70,.90),(-.6,.98),(-.4,1.12),(-.2,1.23),(0,1.31),(.25,1.36),(.45,1.373),(.7,1.355),(1,1.29),(1.25,1.2),(1.42,1.10),(1.43,1.04),(1.38,1.0)]
st=[(.79-(z-.93)*.45,y,z) for y,z in st]
X=fit(seen,st,k=16,smooth=.01,say='frame',ends={0:(.790,-.70,.905),-1:(.757,1.363,1.0)}); np.save(S+'/frame.npy',X)
for p in X[::15]: print(p.round(3))
