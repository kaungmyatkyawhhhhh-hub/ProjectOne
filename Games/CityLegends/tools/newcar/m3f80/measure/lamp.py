import sys,cv2,numpy as np,json
S=sys.argv[1]; R='build/new4/bnw_m3_f80/ref/'
J={'w1':(780,390,1130,560),'w1*':(1560,390,1830,545),'c02':(585,390,950,540),'c02*':(100,390,260,530),'a02':(280,325,530,440),'a02*':(50,365,115,445)}
out={}; r=[]
for k,b in J.items():
    i=cv2.imread(R+k.rstrip('*')+'.jpg'); x0,y0,x1,y1=b; c=i[y0:y1,x0:x1].astype(int); h=cv2.cvtColor(i[y0:y1,x0:x1],cv2.COLOR_BGR2HSV); m=(((c[...,2]-c[...,1])>45)|(c.sum(2)<230)).astype(np.uint8); m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((7,7))); m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((9,9)))
    n,L,st,_=cv2.connectedComponentsWithStats(m); l=1+st[1:,4].argmax(); q,_=cv2.findContours((L==l).astype(np.uint8),cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); q=max(q,key=len)[:,0]+[x0,y0]; out[k]=q.tolist(); cv2.polylines(i,[q],True,(0,255,0),1); z=i[y0:y1,x0:x1]; r.append(cv2.resize(z,(900,int(900*z.shape[0]/z.shape[1])),interpolation=cv2.INTER_CUBIC))
json.dump(out,open(S+'/lamp.json','w'))
h=min(1,1); a=np.vstack(r[0::2]); b=np.vstack(r[1::2]); H=max(len(a),len(b)); cv2.imwrite(S+'/k.png',np.hstack([np.pad(q,((0,H-len(q)),(0,0),(0,0))) for q in (a,b)]))
