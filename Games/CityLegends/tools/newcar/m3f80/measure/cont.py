import sys,cv2,numpy as np,json
R='build/new4/bnw_m3_f80/ref/'
# photo, seed, box, threshold
J={'side15':((655,350),(330,270,960,420),75),'c02':((1380,300),(1060,110,1700,380),95),'a02':((1090,200),(690,70,1500,310),110),'c01':((520,300),(230,115,760,400),110),'w1':((520,340),(330,120,760,440),105)}
out={}
for k,(sd,b,t) in J.items():
    i=cv2.imread(R+k+'.jpg'); g=cv2.cvtColor(i,cv2.COLOR_BGR2GRAY); x0,y0,x1,y1=b; m=(g[y0:y1,x0:x1]<t).astype(np.uint8); m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((3,3)))
    n,L=cv2.connectedComponents(m); l=L[sd[1]-y0,sd[0]-x0]; 
    if l==0:
        d=np.argwhere(L>0); q=d[np.argmin(((d-[sd[1]-y0,sd[0]-x0])**2).sum(1))]; l=L[tuple(q)]
    c,_=cv2.findContours((L==l).astype(np.uint8),cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); c=max(c,key=len)[:,0]+[x0,y0]; out[k]=c.tolist(); cv2.polylines(i,[c],True,(0,0,255),1); cv2.imwrite(sys.argv[1]+'/k_'+k+'.png',cv2.resize(i[y0:y1,x0:x1],None,fx=1.5,fy=1.5))
json.dump(out,open(sys.argv[1]+'/window_contours.json','w'))
