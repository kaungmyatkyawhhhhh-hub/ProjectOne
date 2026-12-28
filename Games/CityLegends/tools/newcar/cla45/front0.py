"""Front bumper: the smooth outline of the car's own bumper (without its intakes) and helper surfaces."""
from kit import *
import photo
def outline(P,zs,n=80,c=(0,-1.0)):
    """rows of points [z][angle] round the nose from the middle to the wheel arch"""
    th=np.linspace(0,1,n)**1.0; a=np.radians(th*62); D=np.c_[np.sin(a),-np.cos(a),a*0]; R=[]
    for z in zs:
        O=np.array([c[0],c[1],z])+D*3; t,_=cast(P,O,-D); X=O-D*t[:,None]; X[t>1e8]=np.nan; R.append(X)
    return np.array(R)
class Nose:
    def __init__(s,P):
        r=outline(P,[.252,.455]); r=[np.where(np.isnan(x),0,x) for x in r]; ok=(r[0][:,1]<-1.68)&(r[1][:,1]<-1.68); s.lo,s.hi=[spline(x[ok],90) for x in r]
        s.lo[0,0]=s.hi[0,0]=0
    def at(s,z,inset=0.):
        """one row of the smooth nose at height z, set back by inset (level, square to the outline)"""
        k=(z-.252)/(.455-.252); L=s.lo*(1-k)+s.hi*k; L[:,2]=z; T=np.gradient(L,axis=0); N=np.c_[T[:,1],-T[:,0],T[:,0]*0]; N/=np.linalg.norm(N,axis=1,keepdims=True); N*=np.sign((N*[1,-1,0]).sum(1))[:,None]; X=L-N*np.broadcast_to(inset,len(L))[:,None]; X[0,0]=0; return X
    def sheet(s,zi,ext=.15):
        """helper surface from rows (z, inset), longer than the nose at the wheel arch"""
        R=[]
        for z,i in zi: L=s.at(z,i); v=L[-1]-L[-4]; R.append(np.vstack([L,L[-1]+v/np.linalg.norm(v)*ext]))
        return grid(np.array(R))
if __name__=='__main__':
    d=np.load('build/new4/bentz_cla45/w/body.npz'); P=np.concatenate([d['Body_Paint_p1'],d['Body_Paint_p2']]); n=Nose(P); np.set_printoptions(suppress=True,precision=3)
    print(n.lo[::12],n.hi[::12]); M=n.sheet([(.15,0),(.6,0)])
    print('centre top',photo.on('front',[(270,455),(690,460),(738,465),(760,485)],M)); print('crease',photo.on('front',[(800,460),(852,455)],M)); print('corner',photo.on('front',[(828,583),(812,560)],M),photo.on('intake',[(1210,612)],M))
    print('lip top',photo.on('front',[(820,585),(1000,580),(1170,570),(1202,600),(640,572),(440,565)],M)); print('lip bot',photo.on('front',[(1200,610),(1150,620),(850,626),(790,610),(640,625),(440,612)],M))
    print('tray',photo.on('intake',[(265,385),(300,455),(340,520),(390,555),(450,572),(700,590),(1000,603)],M)); print('strip',photo.on('intake',[(1185,347),(1000,305),(800,262),(560,213),(400,198),(330,202),(275,228),(240,262),(228,290)],M))
    print('grille',photo.on('front',[(195,225),(195,280),(500,212),(500,390),(845,235),(845,290),(800,345),(700,375)],M))
