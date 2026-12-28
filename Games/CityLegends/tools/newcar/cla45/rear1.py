"""CLA 45 rear, left half: wire band and diffuser under the bumper, the square twin pipe."""
from kit import *; from rear0 import Tail, edge
F=frame((-.35,-.94,0))
def pts(t,xz,inset=0.):
    out=[]
    for x,z in xz: L=t.at(z,inset); i=np.argmax(L[:,0]>x) if (L[:,0]>x).any() else len(L)-1; a,b=L[i-1],L[i]; k=np.clip((x-a[0])/max(b[0]-a[0],1e-9),0,1) if i else 0; out.append((a+(b-a)*k) if i else L[0])
    X=np.array(out); X[:,0]=np.where(np.array(xz)[:,0]==0,0,X[:,0]); return X
def surf_on(M,d=F):
    if d is F: M=both(M)
    return lambda q:drape(q[:,:1]*d[0]+q[:,1:]*d[1]-d[2]*4+[2e-5,0,0],M,d[2],back=0)
ML=[(0,.372),(.17,.3715),(.30,.3705),(.435,.3680),(.56,.3615),(.65,.3545),(.692,.347)]      # under the wire band
ARCH=[(.425,.3650),(.455,.358),(.474,.341),(.483,.312),(.488,.277)]                          # where the diffuser's middle ends
def fin(x,t):
    y=pts(t,[(x,.35)],.02)[0,1]; o=np.array([[y-.004,.362],[y+.004,.340],[y-.004,.300],[y-.016,.276],[y-.024,.271],[y-.05,.271],[y-.13,.285],[y-.13,.33]]); w=np.array([.0035,.0045,.0055,.006,.006,.006,.006,.0045])
    A=np.c_[np.full(8,x)-w,o]; B=np.c_[np.full(8,x)+w,o]; return outward(cat(fan(A),fan(B[::-1]),grid(np.concatenate([np.stack([A,B],1),np.stack([A,B],1)[:1]]))))
def lower(t,E):
    """black insert below the paint: wire band, plastic body, ridge lines, floor"""
    out={}; ML3=pts(t,ML,.004); far=E[(E[:,2]>.243)]; far=far[:np.argmax(far[:,1]<1.96)+1] if (far[:,1]<1.96).any() else far
    e=flatten(far,F); c=np.array([e[:,0].mean(),.30]); k=np.gradient(e,axis=0); n=np.stack([-k[:,1],k[:,0]],1); n/=np.linalg.norm(n,axis=1,keepdims=True); n*=np.sign((n*(e-c)).sum(1))[:,None]; hid=e+n*.012; hid[0]=e[0]+[.06,.012]
    m=flatten(ML3,F); hid[0,0]=m[0,0]; mesh=Polygon(np.vstack([hid[hid[:,1]>.338],m[::-1]])).buffer(0)
    G=t.sheet([(.55,.016),(.44,.016),(.36,.018),(.30,.03)]); w=wires(mesh,F,surf_on(G),(.030,.0150),.0019,.004,.04); out['Body_Grille']=half(w[~np.isnan(w).any((1,2))])
    out['Body_Under']=half(fill(mesh.buffer(.01),F,surf_on(t.sheet([(.60,.032),(.25,.05)])),.06,.04))
    # plastic body
    S=t.sheet([(.42,.004),(.365,.006),(.34,.010),(.30,.026),(.26,.048),(.20,.085)]); LB=[(0,.286),(.30,.285),(.44,.281),(.505,.262),(.55,.246),(.62,.236),(.68,.231),(.725,.229)]
    lb=flatten(pts(t,LB,.03),F); lb[0,0]=m[0,0]; hid[0,0]=m[0,0]; tail=hid[(hid[:,1]<.362)&(hid[:,1]>.231)]; body=Polygon(np.vstack([m,tail,lb[::-1]])).buffer(0)
    a=flatten(pts(t,ARCH,.01),F); mid=Polygon(np.vstack([m[ML3[:,0]<.42],a,[a[-1,0],.20],[m[0,0]+.01,.20],[m[0,0]+.01,m[0,1]]])).buffer(0); S2=t.sheet([(.42,.016),(.365,.018),(.34,.024),(.30,.045),(.26,.070),(.20,.11)])
    P1=[(.4965,.3375),(.652,.3255),(.6725,.2470),(.510,.2690)]; hole=Polygon(flatten(pts(t,P1,.02),F)).buffer(-.004)
    q=body.difference(mid).difference(hole); q2=body.intersection(mid); b1=half(fill(q,F,surf_on(S),.022,.012)); b2=half(fill(q2,F,surf_on(S2),.03,.02))
    ar=pts(t,ARCH,.012); ar=spline(ar,16); rd=lambda r:[(r*np.cos(x),r*np.sin(x)) for x in np.linspace(0,2*np.pi,9)[:-1]]
    r1=sweep(ar+[0,-.004,0],rd(.0085),(0,1,0)); r2=sweep(spline(ML3,40)+[0,-.001,0],rd(.0048),(0,0,1))
    fl=[]; L=pts(t,LB,.03); L=spline(L,30); L[:,1]-=np.interp(L[:,2],[.23,.286],[.04,.022]); L[0,0]=0; V=grid(np.array([L+[0,.02,0],L+[0,.004,-.003],L+[0,-.05,.0],L+[0,-.45,.03]])); V=V if flat(V)[:,2].mean()<0 else V[:,::-1]
    out['Body_Trim_Rear']=cat(b1,b2,r1,r2,V,fin(.115,t),fin(.305,t)); return out
def pipe(t):
    """one frame, two square openings"""
    c=pts(t,[(.4985,.3365),(.6495,.3250),(.6700,.2485),(.5120,.2700)],.0); c[:,1]+=[.004,.004,.004,.004]; TI,TO,BO,BI=c; n=np.cross(TO-TI,BI-TI); n/=np.linalg.norm(n); n*=np.sign(n[1]); inw=np.array([-.25,-.97,0]); inw/=np.linalg.norm(inw)
    f=lambda uv,d:(TI*(1-uv[:,:1])+TO*uv[:,:1])*(1-uv[:,1:])+(BI*(1-uv[:,:1])+BO*uv[:,:1])*uv[:,1:]+inw*np.broadcast_to(d,len(uv))[:,None]
    W,H=.152,.072; ring=lambda x0,x1,y0,y1,r,k=6: round_corners(np.array([(x0,y0),(x1,y0),(x1,y1),(x0,y1)]),r,k)/[W,H]
    o=lambda i:ring(i,W-i,i,H-i,.018-i); q=[ring(.0062+i,W/2-.0030-i,.0062+i,H-.0062-i,.012) if s else ring(W/2+.0030+i,W-.0062-i,.0062+i,H-.0062-i,.012) for s in (0,1) for i in (0,.0014,.0022)]
    P=[grid(np.array([f(np.vstack([L,L[:1]]),d) for L,d in ((o(.0004),.016),(o(0),.006),(o(.0006),.0022),(o(.0020),0))]))]
    face=Polygon(o(.0020)*[W,H],[q[0]*[W,H],q[3]*[W,H]]); x,y=[],[]; F2=(np.array([1.,0,0]),np.array([0,1.,0]),np.array([0,0,1.])); P.append(fill(face,F2,lambda p:f(p/[W,H],np.zeros(len(p))),.05,.004)); dark=[]
    for k in (0,3):
        lp=lambda L:np.vstack([L,L[:1]]); P.append(grid(np.array([f(lp(q[k]),0),f(lp(q[k+1]),.0022),f(lp(q[k+2]),.007),f(lp(q[k+2]),.045)]))); dark.append(grid(np.array([f(lp(q[k+2]),.045),f(lp(q[k+2]),.11)]))); dark.append(fan(f(q[k+2],.108)))
    ob=grid(np.array([f(np.vstack([L,L[:1]]),d) for L,d in ((o(.0025),.10),(o(.0004),.016))]))
    fx=lambda A,s:A if (flat(A)*s(A)).sum()>0 else A[:,::-1]; m=c.mean(0); ax=lambda A,c0=m:(A.mean(1)-c0)-((A.mean(1)-c0)@inw)[:,None]*inw
    P[0]=fx(P[0],ax); P[1]=fx(P[1],lambda A:np.broadcast_to(-inw,(len(A),3)));
    for i,k in ((2,0),(3,3)): c0=f(q[k],0).mean(0); P[i]=fx(P[i],lambda A:-ax(A,c0)); j=(i-2)*2; dark[j]=fx(dark[j],lambda A:-ax(A,c0)); dark[j+1]=fx(dark[j+1],lambda A:np.broadcast_to(-inw,(len(A),3)))
    dark.append(fx(ob,ax)); return cat(*P),cat(*dark)
