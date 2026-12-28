import numpy as np, numba as nb
@nb.njit(parallel=True,cache=True)
def hit(O,D,A,E1,E2):
    n=len(O); T=np.full(n,1e9); I=np.full(n,-1)
    for i in nb.prange(n):
        ox,oy,oz=O[i]; dx,dy,dz=D[i]
        for j in range(len(A)):
            ax,ay,az=E1[j]; bx,by,bz=E2[j]
            px=dy*bz-dz*by; py=dz*bx-dx*bz; pz=dx*by-dy*bx; det=ax*px+ay*py+az*pz
            if abs(det)<1e-14: continue
            tx=ox-A[j,0]; ty=oy-A[j,1]; tz=oz-A[j,2]; u=(tx*px+ty*py+tz*pz)/det
            if u<-1e-7 or u>1+1e-7: continue
            qx=ty*az-tz*ay; qy=tz*ax-tx*az; qz=tx*ay-ty*ax; v=(dx*qx+dy*qy+dz*qz)/det
            if v<-1e-7 or u+v>1+1e-7: continue
            t=(bx*qx+by*qy+bz*qz)/det
            if t>1e-6 and t<T[i]: T[i]=t; I[i]=j
    return T,I
def cast(P,O,D):
    O=np.atleast_2d(np.asarray(O,float)); D=np.broadcast_to(np.asarray(D,float),O.shape).copy(); P=P.astype(float)
    return hit(O.copy(),D,P[:,0].copy(),P[:,1]-P[:,0],P[:,2]-P[:,0])
