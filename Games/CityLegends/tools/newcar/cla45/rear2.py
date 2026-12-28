"""CLA 45 rear, left half: the corner scoop with its slot, the lip on the boot, and all rear pieces together."""
from kit import *; from rear0 import Tail, edge; from rear1 import *
C=frame((-.75,-.66,0))
SO=[(.772,2.0935,.5665),(.7795,2.074,.553),(.7875,2.046,.530),(.796,2.016,.471),(.803,2.000,.404),(.8115,2.002,.352),(.809,2.012,.340)]   # slot: outer edge down
SI=[(.801,2.034,.3395),(.7905,2.060,.350),(.7885,2.057,.400),(.787,2.052,.456),(.780,2.071,.521),(.7725,2.092,.558)]                       # inner edge up
def harmonic(T,val):
    """soft membrane over a flat triangle net: val = fixed heights (nan = free)"""
    from scipy.sparse import coo_matrix,diags; from scipy.sparse.linalg import spsolve
    n=len(val); e=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]); e=np.unique(np.sort(e,1),axis=0); W=coo_matrix((np.ones(2*len(e)),(np.r_[e[:,0],e[:,1]],np.r_[e[:,1],e[:,0]])),(n,n)).tocsr(); L=diags(np.asarray(W.sum(1)).ravel())-W
    f=np.isnan(val); x=np.where(f,0,val); x[f]=spsolve(L[f][:,f].tocsc(),-L[f][:,~f]@x[~f]); return x
def membrane(T,val,nb):
    """the same, but it leaves the outer edge without a crease"""
    from scipy.sparse import coo_matrix,diags; from scipy.sparse.linalg import spsolve
    n=len(val); e=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]); e=np.unique(np.sort(e,1),axis=0); W=coo_matrix((np.ones(2*len(e)),(np.r_[e[:,0],e[:,1]],np.r_[e[:,1],e[:,0]])),(n,n)).tocsr(); k=np.asarray(W.sum(1)).ravel(); L=diags(1/np.maximum(k,1))@(diags(k)-W)
    f=np.isnan(val); r=f|((np.arange(n)<nb)&(val==0)); A=L[r]; B=A[:,f]; H=diags(np.where(f[r],1.,.35)); x=np.where(f,0,val); x[f]=spsolve((B.T@H@B).tocsc(),-(B.T@H@(A[:,~f]@x[~f]))); x=.5*x+.5*harmonic(T,val); S=diags(1/np.maximum(k,1))@W
    for _ in range(8): x[f]=.4*x[f]+.6*(S@x)[f]
    return np.clip(x,-.001,.030)
def corner(paint_all):
    a=lambda L:flatten(np.array(L),C); so=spline(a(SO),30); k=np.gradient(so,axis=0); n=np.stack([k[:,1],-k[:,0]],1); n/=np.linalg.norm(n,axis=1,keepdims=True); i0=a([SI[2]])[0]; n*=np.sign(n[15]@(i0-so[15])); s=np.linspace(0,1,30); si=so+n*np.interp(s,[0,.08,.3,.6,.9,1],[.004,.013,.020,.0235,.0245,.022])[:,None]
    slot=Polygon(np.vstack([so,si[::-1]])).buffer(-.003).buffer(.003); top=[(.680,2.226,.600),(.696,2.206,.5965),(.734,2.163,.587),(.758,2.125,.579)]; bot=[(.807,2.004,.3260),(.777,2.060,.3245),(.752,2.112,.334),(.728,2.150,.354),(.706,2.186,.386)]; left=a([(.676,2.228,.42),(.660,2.24,.50)])
    reg=Polygon(np.vstack([a(top),so,a(bot),left])).buffer(0).union(slot); base=surf_on(paint_all,C); D=.027; ps=np.linspace(0,1,30)
    q=reg.difference(slot); q=max(shapely.get_parts(q),key=lambda g:g.area); from scipy.spatial import Delaunay
    b=np.array(q.exterior.segmentize(.005).coords)[:-1]; x0,y0,x1,y1=q.bounds; xs,ys=np.meshgrid(np.arange(x0,x1,.0085),np.arange(y0,y1,.0074)); xs=xs+(np.arange(len(ys))%2)[:,None]*.00425; g=np.c_[xs.ravel(),ys.ravel()]; g=g[shapely.contains_xy(q.buffer(-.0038),g)]; pt=np.vstack([b,g]); T=Delaunay(pt).simplices; T=T[shapely.contains_xy(q,pt[T].mean(1))]
    val=np.full(len(pt),np.nan); val[:len(b)]=0; sl=LineString(si); P0=shapely.points(b); near=shapely.distance(slot,P0)<.0012; far=shapely.distance(LineString(so),P0)>.004; w=shapely.line_locate_point(sl,P0,normalized=True); ok=near&far; val[:len(b)][ok]=D*np.interp(w[ok],[0,.05,.25,.5,.72,.88,1],[0,.25,.8,1,.9,.45,0])
    h=membrane(T,val,len(b)); X=base(pt)+C[2]*h[:,None]; e=pt[T]; ar=np.abs((e[:,1,0]-e[:,0,0])*(e[:,2,1]-e[:,0,1])-(e[:,1,1]-e[:,0,1])*(e[:,2,0]-e[:,0,0])); T=T[ar>2e-4*np.linalg.norm(e-np.roll(e,1,1),axis=2).max(1)]; new=X[T]; e=pt[T]; sg=(e[:,1,0]-e[:,0,0])*(e[:,2,1]-e[:,0,1])-(e[:,1,1]-e[:,0,1])*(e[:,2,0]-e[:,0,0]); new[sg<0]=new[sg<0][:,::-1]
    r=np.array(slot.exterior.segmentize(.006).coords)[:-1]; P1=shapely.points(r); w=shapely.line_locate_point(sl,P1,normalized=True); dep=np.where(shapely.distance(LineString(so),P1)>.004,D*np.interp(w,[0,.05,.25,.5,.72,.88,1],[0,.25,.8,1,.9,.45,0]),0); lp=np.r_[np.arange(len(r)),0]; r,dep=r[lp],dep[lp]; Y=base(r)
    c=np.array(slot.centroid.coords[0]); o=(r-c); W=lambda d0,out=0.:Y+C[2]*(dep+d0)[:,None]; fin=Y+C[2]*.052
    def inn(A):
        m=A.mean(1); v=np.zeros_like(m); uv=flatten(m,C); near_=np.array([p.coords[0] for p in shapely.line_interpolate_point(LineString((so+si)/2),shapely.line_locate_point(LineString((so+si)/2),shapely.points(uv)))]); d=near_-uv; v=d[:,:1]*C[0]+d[:,1:]*C[1]; f=(flat(A)*v).sum(1)<0; A=A.copy(); A[f]=A[f][:,::-1]; return A
    wall=inn(grid(np.array([W(0),W(.0015)]))); dark=inn(grid(np.array([W(.0015),fin]))); bk=lambda x:(lambda q:base(q)+C[2]*x); wr=wires(slot.buffer(.001),C,bk(.036),(.020,.011),.0016,.003)
    return reg,clean(new),wall,wr[~np.isnan(wr).any((1,2))],cat(dark,fill(slot.buffer(.004),C,bk(.050),.03,.02))
def bootlip(paint_all):
    """a slim painted lip along the boot's edge"""
    X=np.linspace(0,.505,30); L=[]
    for x in X:
        y=np.linspace(1.9,2.35,226); t,_=cast(paint_all,np.c_[y*0+x+1e-5,y,y*0+2],[0,0,-1]); z=2-t; k=z>.80; y,z=y[k],z[k]; i=np.argmax(z+.55*y); L.append([x,y[i],z[i]])
    L=np.array(L); from scipy.ndimage import gaussian_filter1d as g; M=np.vstack([(L*[-1,1,1])[::-1],L[1:]]); R0=M.copy(); M[:,1:]=g(M[:,1:],2,axis=0); e8=(np.abs(M[:,0])/.505)[:,None]**8; M=M*(1-e8)+(R0-[0,.0010,.0025])*e8; T=np.gradient(M,axis=0); s=np.abs(M[:,0])/.505; h=.0165*(1-s**4)**1.6+.0001; w=1-.97*s**6
    sec=np.array([(-.050,-.0015),(-.044,.10),(-.026,.42),(-.008,.86),(.001,1.0),(.0065,.97),(.0085,.80),(.0060,.45),(.0010,-.05),(-.002,-.35)]); N=np.c_[-T[:,1],T[:,0],T[:,0]*0]; N/=np.linalg.norm(N,axis=1,keepdims=True); N*=np.sign(N[:,1:2])
    G=np.array([M+N*(u*w)[:,None]+np.array([0,0,1.])*((h*v if abs(v)>=.01 else h*0+v)+np.clip(-u,0,1)*.085)[:,None] for u,v in sec]); P=grid(G); return P if flat(P)[:,2].mean()>0 else P[:,::-1]
def build(paint,E_all):
    al=np.concatenate(paint); t=Tail(al); out=lower(t,E_all); p,dk=pipe(t); reg,new,wall,w,bk=corner(al); out={k:both(v) for k,v in out.items()}
    out['Body_Chrome_Pipe']=both(p); out['Body_Under']=cat(out['Body_Under'],both(dk),both(bk)); out['Body_Grille']=cat(out['Body_Grille'],both(w)); Cm=tuple(v*np.array([-1,1,1]) for v in C); res=[]
    for P in paint:
        for Fr,s in ((C,1),(Cm,-1)): c=P.mean(1); f=flat(P); P=clip(P,Fr,reg,False,(c[:,1]>1.75)&(c[:,0]*s>.5)&(f@Fr[2]<0))
        res.append(P)
    out['paint_new']=cat(both(cat(new,wall)),bootlip(al)); return res,out
