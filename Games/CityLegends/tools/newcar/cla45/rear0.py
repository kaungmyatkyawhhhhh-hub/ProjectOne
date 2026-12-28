"""Rear bumper: its smooth outline and helper surfaces (like front0)."""
from kit import *; import photo
class Tail:
    def __init__(s,P,z=.50,n=110):
        a=np.radians(np.linspace(0,60,n)); D=np.c_[np.sin(a),np.cos(a),a*0]; O=np.array([1e-5,1.0,z])+D*3; t,_=cast(P,O,-D); L=O-D*t[:,None]; L=L[(t<1e8)&(L[:,1]>1.70)]; s.L=spline(L,100); s.L[0,0]=0
    def at(s,z,inset=0.):
        L=s.L.copy(); L[:,2]=z; T=np.gradient(L,axis=0); N=np.c_[-T[:,1],T[:,0],T[:,0]*0]; N/=np.linalg.norm(N,axis=1,keepdims=True); N*=np.sign(N[:,1:2]+1e-9); X=L-N*np.broadcast_to(inset,len(L))[:,None]; X[0,0]=0; return X
    def sheet(s,zi): g=grid(np.array([s.at(z,i) for z,i in zi])); return g if flat(g)[:,1].mean()>0 else g[:,::-1]
def edge(P):
    """the lower edge of the rear bumper's paint, from the middle to the wheel arch"""
    from isl2 import loops
    for l in loops(P):
        k=(l[:,1]>1.72)&(l[:,2]<.48)&(l[:,0]>-.02)
        if k.sum()>15 and l[:,1].min()<0: i=np.flatnonzero(k); q=l[i]; q=q if q[0,2]>q[-1,2] else q[::-1]; return q
if __name__=='__main__':
    import sys; sys.path.append('build/new4/bentz_cla45/w'); np.set_printoptions(suppress=True,precision=3,linewidth=170)
    d=np.load('build/new4/bentz_cla45/w/body.npz'); P=np.concatenate([d['Body_Paint_p1'],d['Body_Paint_p2']]); t=Tail(P); e=edge(P); print(len(e),e[::3])
    M=t.sheet([(.60,.0),(.40,.012),(.34,.02),(.28,.05),(.18,.10)]); S=t.sheet([(.15,0),(.9,0)])
    for v,n,q in (('rearlow','mesh low',[(385,588),(590,578),(700,570),(900,555)]),('diffuser','mesh low',[(960,412),(700,390),(500,360),(300,325)]),('rearlow','pipe',[(378,640),(410,612),(540,607),(543,615),(520,650),(383,658)]),('diffuser','pipe',[(770,425),(910,440),(960,470),(985,495),(940,503),(850,492),(800,480)]),
        ('rearlow','tip',[(328,652),(345,625)]),('diffuser','tip',[(1070,497),(1030,470),(965,412)]),('rearlow','arch',[(545,640),(590,590),(620,580),(900,556)]),('diffuser','arch',[(790,475),(755,430),(700,392)]),('diffuser','bottom',[(740,455),(640,440),(580,440),(370,400),(240,370),(160,350)]),('rearlow','bottom',[(560,640),(700,635),(880,622),(1010,612)])): print(v,n,photo.on(v,q,M).round(3).tolist())
    B=P[P.mean(1)[:,1]>1.6]
    print('slot',photo.on('rearcorner',[(938,268),(960,268),(1010,320),(1060,430),(1090,550),(1102,650),(1090,670),(1062,650),(1050,560),(1010,430),(970,340)],B)); print('crease',photo.on('rearcorner',[(690,225),(800,238),(880,248),(940,265),(1115,665),(1090,700),(980,712),(870,712)],B)); print('slot low',photo.on('rearlow',[(312,428),(290,450),(276,500),(272,560),(277,580),(288,575),(290,500),(300,455),(340,415),(275,590),(300,600)],B))
