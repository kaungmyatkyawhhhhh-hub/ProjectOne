import sys,numpy as np
sys.path.insert(0,'build/swarm31/floor');import ground as g
T,N=g.drawn('build/swarm31/final/work',23,29)
T=T.astype(float);cx,cz=35996.,45118.
m=(np.hypot(T[:,:,0]-cx,T[:,:,2]-cz).min(1)<190)&(N>=4);T,N=T[m],N[m]
A,B,C=T[:,0],T[:,1],T[:,2]
def hit(x,z):
    d=(B[:,2]-C[:,2])*(A[:,0]-C[:,0])+(C[:,0]-B[:,0])*(A[:,2]-C[:,2]);d=np.where(abs(d)<1e-9,1e-9,d)
    a=((B[:,2]-C[:,2])*(x-C[:,0])+(C[:,0]-B[:,0])*(z-C[:,2]))/d;b=((C[:,2]-A[:,2])*(x-C[:,0])+(A[:,0]-C[:,0])*(z-C[:,2]))/d
    i=np.where((a>-1e-6)&(b>-1e-6)&(a+b<1+1e-6))[0]
    return max((a[j]*A[j,1]+b[j]*B[j,1]+(1-a[j]-b[j])*C[j,1] for j in i),default=None)
P=[]
for a in np.arange(0,360,.5):
    s,c=np.sin(np.radians(a)),np.cos(np.radians(a));last=None
    for d in np.arange(118,185,.1):
        y=hit(cx+c*d,cz+s*d)
        if y is not None:last=(d,y)
        elif last and d-last[0]>.6:break
    P.append((a,)+(last or (0,0)))
P=np.array(P);print(P[::20].round(2).tolist());print(P[:,1].min(),P[:,1].max(),abs(np.diff(P[:,1])).max())
# walk the outline in 3.02 steps
Q=np.c_[cx+np.cos(np.radians(P[:,0]))*P[:,1],P[:,2],cz+np.sin(np.radians(P[:,0]))*P[:,1]];Q=np.r_[Q,Q[:1]]
s=np.r_[0,np.cumsum(np.hypot(*(np.diff(Q[:,[0,2]],axis=0).T)))];n=int(s[-1]//3);step=s[-1]/n
o=[]
for i in range(n):
    p,q=[np.array([np.interp(t,s,Q[:,k]) for k in range(3)]) for t in (i*step,(i+1)*step)]
    o.append([*((p+q)/2).round(3),*((q-p)/np.linalg.norm(q-p)).round(4)])
print(n,step);open('build/swarm31/rings/sule_kerb.txt','w').write(';'.join(','.join(map(str,x)) for x in o))
