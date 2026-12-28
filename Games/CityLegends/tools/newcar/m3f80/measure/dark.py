import sys,cv2,numpy as np,json
S=sys.argv[1]; R='build/new4/bnw_m3_f80/ref/'
J={'c02':((700,250),(300,90,1300,330),120),'a02':((500,200),(200,70,1000,300),110),'c01':((900,250),(620,100,1420,370),150),'w1':((1100,200),(760,140,1660,345),165)}
out={}
for k,(sd,b,t) in J.items():
    i=cv2.imread(R+k+'.jpg'); g=cv2.cvtColor(i,cv2.COLOR_BGR2GRAY); x0,y0,x1,y1=b; m=(g[y0:y1,x0:x1]<t).astype(np.uint8); m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((5,5)))
    n,L=cv2.connectedComponents(m); l=L[sd[1]-y0,sd[0]-x0]; q=(L==l).astype(np.uint8)
    c,_=cv2.findContours(q,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); c=max(c,key=len)[:,0]+[x0,y0]; out[k]=c.tolist(); cv2.polylines(i,[c],True,(0,0,255),1); z=cv2.resize(i[y0:y1,x0:x1],None,fx=1.4,fy=1.4); cv2.imwrite(S+'/k_'+k+'.png',z)
json.dump(out,open(S+'/dark.json','w')); r=[cv2.imread(S+'/k_%s.png'%k) for k in J]; w=max(i.shape[1] for i in r); cv2.imwrite(S+'/k.png',np.vstack([np.pad(i,((0,0),(0,w-i.shape[1]),(0,0))) for i in r]))
