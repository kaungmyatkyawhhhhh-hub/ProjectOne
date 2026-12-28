"""Small tools for building car pieces from plain triangles (numpy). A piece = P[n,3,3] in metres, front -Y, left +X, up +Z.
Outside of a face = counter-clockwise from outside."""
import numpy as np, shapely
from shapely.geometry import Polygon, LineString
from shapely import constrained_delaunay_triangles as cdt
from cast import cast
def flat(P):
    n=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]); return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-15)
def clean(P,a=1e-10): return P[np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1)>a]
def smooth(P,ang=35,tol=1e-4):
    n=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]); a=np.linalg.norm(n,axis=1); fn=n/np.maximum(a,1e-15)[:,None]
    _,ix=np.unique(np.round(P.reshape(-1,3)/tol).astype(np.int64),axis=0,return_inverse=True); ix=ix.ravel(); fi=np.repeat(np.arange(len(P)),3); o=np.argsort(ix,kind='stable'); st=np.r_[0,np.flatnonzero(np.diff(ix[o]))+1,len(o)]
    e1=P[:,[1,2,0]]-P; e2=P[:,[2,0,1]]-P; w=np.arctan2(np.linalg.norm(np.cross(e1,e2),axis=2),(e1*e2).sum(2)).ravel()   # corner angle
    out=np.empty((len(P)*3,3)); c=np.cos(np.radians(ang))
    for s,t in zip(st[:-1],st[1:]):
        q=o[s:t]; F=fn[fi[q]]; out[q]=((F@F.T>c)[:,:,None]*(F*(w[q]*a[fi[q]]**.5)[:,None])[None]).sum(1)
    out/=np.maximum(np.linalg.norm(out,axis=1,keepdims=True),1e-15); return out.reshape(-1,3,3)
def islands(P,tol=2e-4):
    _,ix=np.unique(np.round(P.reshape(-1,3)/tol).astype(np.int64),axis=0,return_inverse=True); ix=ix.reshape(-1,3); lab=np.arange(ix.max()+1)
    while True:
        m=lab[ix].min(1); new=lab.copy()
        for c in range(3): np.minimum.at(new,ix[:,c],m)
        new=new[new]
        if (new==lab).all(): return np.unique(lab[ix[:,0]],return_inverse=True)[1]
        lab=new
def boxes(P,g):
    lo=np.full((g.max()+1,3),9e9); hi=-lo
    for c in range(3): np.minimum.at(lo,g,P[:,c]); np.maximum.at(hi,g,P[:,c])
    return lo,hi
def mirror(P): return (P*[-1,1,1])[:,::-1]
def both(P): return np.concatenate([P,mirror(P)])
def cat(*a): return np.concatenate([x for x in a if x is not None and len(x)])
def resample(L,n,closed=False):
    L=np.asarray(L,float); L=np.vstack([L,L[:1]]) if closed else L; s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(L,axis=0),axis=1))]; t=np.linspace(0,s[-1],n+1)[:-1] if closed else np.linspace(0,s[-1],n)
    return np.stack([np.interp(t,s,L[:,c]) for c in range(L.shape[1])],1)
def spline(L,n,closed=False):
    """a soft curve through the points, n points evenly along it"""
    from scipy.interpolate import splprep,splev
    L=np.asarray(L,float); L=np.vstack([L,L[:1]]) if closed else L; k=min(3,len(L)-1); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(L,axis=0),axis=1)**.5)]
    tck,_=splprep(L.T,u=d/d[-1],s=0,k=k,per=closed); return resample(np.stack(splev(np.linspace(0,1,40*len(L)),tck),1),n,False) if not closed else resample(np.stack(splev(np.linspace(0,1,40*len(L)),tck),1)[:-1],n,True)
def round_corners(L,r,n=5,closed=True):
    """polygon (2D or 3D) with its corners rounded (r = one size or one per corner)"""
    L=np.asarray(L,float); m=len(L); r=np.broadcast_to(r,m); out=[]
    for i in range(m):
        if not closed and i in (0,m-1): out.append(L[i]); continue
        a,b,c=L[i-1],L[i],L[(i+1)%m]; u,v=a-b,c-b; lu,lv=np.linalg.norm(u),np.linalg.norm(v); k=min(r[i],lu*.49,lv*.49)
        if k<1e-6: out.append(b); continue
        p,q=b+u/lu*k,b+v/lv*k
        for t in np.linspace(0,1,n): out.append((1-t)**2*p+2*t*(1-t)*b+t*t*q)
    return np.array(out)
def grid(G,flip=False,closed=False):
    """G[i,j,3] -> triangles; closed: the first index goes round"""
    G=np.asarray(G,float); H=np.concatenate([G,G[:1]]) if closed else G; a,b,c,d=H[:-1,:-1],H[1:,:-1],H[1:,1:],H[:-1,1:]
    s=(np.linalg.norm(a-c,axis=2)<=np.linalg.norm(b-d,axis=2))[...,None,None]
    A=np.where(s,np.stack([a,b,c],2),np.stack([a,b,d],2)).reshape(-1,3,3); B=np.where(s,np.stack([a,c,d],2),np.stack([b,c,d],2)).reshape(-1,3,3)
    P=clean(np.concatenate([A,B])); return P[:,::-1] if flip else P
def sweep(path,sec,up,cap=True,scale=None,closed=False):
    """section (k,2) = (out, up) along a path; up = one direction or one per point; out = side of the path"""
    path=np.asarray(path,float); n=len(path); T=np.gradient(path,axis=0) if not closed else np.roll(path,-1,0)-np.roll(path,1,0); T/=np.linalg.norm(T,axis=1,keepdims=True)
    U=np.broadcast_to(np.asarray(up,float),(n,3)).copy(); S=np.cross(T,U); S/=np.linalg.norm(S,axis=1,keepdims=True); U=np.cross(S,T)
    sec=np.asarray(sec,float); sec=np.broadcast_to(sec,(n,)+sec.shape[-2:]).copy(); 
    if scale is not None: sec=sec*np.asarray(scale,float).reshape(n,-1,1 if np.ndim(scale)<3 else 2)
    G=path[:,None]+sec[:,:,:1]*S[:,None]+sec[:,:,1:]*U[:,None]; P=grid(np.concatenate([G,G[:,:1]],1),closed=closed)
    if cap and not closed: P=cat(P,fan(G[0][::-1]),fan(G[-1]))
    return outward(P)
def fan(L): c=L.mean(0); return clean(np.stack([np.broadcast_to(c,L.shape),L,np.roll(L,-1,0)],1))
def outward(P):
    """closed piece: faces look out (by its volume)"""
    return P if np.einsum('ij,ij->i',P[:,0],np.cross(P[:,1],P[:,2])).sum()>0 else P[:,::-1]
def frame(d,up=(0,0,1)):
    """2D axes of a view along d (looking direction): right, up"""
    d=np.asarray(d,float); d=d/np.linalg.norm(d); r=np.cross(d,up); r/=np.linalg.norm(r); return r,np.cross(r,d),d
def flatten(X,F): X=np.asarray(X,float); return np.stack([X@F[0],X@F[1]],-1)
def clip(P,F,poly,keep_in,mask=None,N=None):
    """triangles cut along a polygon seen along F[2]; the part inside (or outside) stays. mask = which triangles may be cut"""
    A=flatten(P,F); poly=poly if isinstance(poly,shapely.Geometry) else Polygon(poly); poly=poly.buffer(0); shapely.prepare(poly); T=shapely.polygons(A); mask=np.ones(len(P),bool) if mask is None else mask
    inn=shapely.contains_properly(poly,T); cross=shapely.intersects(poly,T)&~inn&mask; keep=np.where(mask,(inn if keep_in else ~inn),True)&~cross; out=[P[keep]]; on=[N[keep]] if N is not None else None; add=[];an=[]
    for i in np.flatnonzero(cross):
        t=T[i]
        if not t.is_valid or t.area<1e-12:
            if not keep_in: add.append(P[i]); an.append(N[i] if N is not None else None)
            continue
        g=t.intersection(poly) if keep_in else t.difference(poly); a,b,c=A[i]; M=np.linalg.inv(np.array([[a[0],b[0],c[0]],[a[1],b[1],c[1]],[1,1,1]]))
        for q in shapely.get_parts(g):
            if q.geom_type!='Polygon' or q.area<1e-10: continue
            for tr in shapely.get_parts(cdt(q)):
                k=np.array(tr.exterior.coords)[:3]; w=np.c_[k,np.ones(3)]@M.T; X=w@P[i]
                fl=np.dot(np.cross(X[1]-X[0],X[2]-X[0]),np.cross(P[i,1]-P[i,0],P[i,2]-P[i,0]))<0
                add.append(X[::-1] if fl else X)
                if N is not None: n=w@N[i]; n/=np.linalg.norm(n,axis=1,keepdims=True); an.append(n[::-1] if fl else n)
    if add: out.append(np.array(add))
    if N is not None:
        if add: on.append(np.array(an))
        return np.concatenate(out),np.concatenate(on)
    return np.concatenate(out)
def drape(X,P,d,back=1.0,lift=0.):
    """points thrown along d on to P; no hit = nan. lift = metres back towards where they came from"""
    d=np.asarray(d,float); d=d/np.linalg.norm(d); X=np.asarray(X,float); t,_=cast(P,X.reshape(-1,3)-d*back,d); Y=X.reshape(-1,3)+d*(t-back-lift)[:,None]; Y[t>1e8]=np.nan; return Y.reshape(X.shape)
def fill(poly,F,surf,step=.02,edge=.01):
    """polygon in the view F filled with even triangles, each point laid on surf(points2d)->3D"""
    import shapely; poly=poly if isinstance(poly,shapely.Geometry) else Polygon(poly); from scipy.spatial import Delaunay
    out=[]
    for q in shapely.get_parts(poly.buffer(0)):
        if q.area<2e-5: continue
        rings=[np.array(r.segmentize(edge).coords)[:-1] for r in [q.exterior,*q.interiors]]; b=np.vstack(rings); x0,y0,x1,y1=q.bounds
        xs,ys=np.meshgrid(np.arange(x0,x1,step),np.arange(y0,y1,step*.866)); xs=xs+(np.arange(len(ys))%2)[:,None]*step/2; g=np.c_[xs.ravel(),ys.ravel()]; g=g[shapely.contains_xy(q.buffer(-step*.45),g)] if len(g) else g
        pts=np.vstack([b,g]); D=Delaunay(pts).simplices; c=pts[D].mean(1); D=D[shapely.contains_xy(q.buffer(1e-7),c)]; X=surf(pts); T=X[D]
        e=pts[D]; s=(e[:,1,0]-e[:,0,0])*(e[:,2,1]-e[:,0,1])-(e[:,1,1]-e[:,0,1])*(e[:,2,0]-e[:,0,0]); T[s<0]=T[s<0][:,::-1]; out.append(T)
    return clean(np.concatenate(out))     # looks towards the viewer
def wires(poly,F,surf,cell=(.022,.011),r=.0016,depth=.004,seg=.02):
    """diamond wire mesh inside a polygon: two sets of crossing ribs, each with a ridge towards the viewer"""
    from shapely.affinity import translate; x0,y0,x1,y1=poly.bounds; m=cell[1]/cell[0]; out=[]; d=F[2]
    for s in (1,-1):
        c0,c1=(y0-m*x1,y1-m*x0) if s>0 else (y0+m*x0,y1+m*x1)
        for c in np.arange(np.floor(c0/cell[1])*cell[1],c1,cell[1]):
            for q in shapely.get_parts(LineString([(x0,s*m*x0+c),(x1,s*m*x1+c)]).intersection(poly)):
                if q.geom_type!='LineString' or q.length<r*2: continue
                a=np.array(q.coords)[[0,-1]]; n=max(2,int(np.ceil(q.length/seg))+1); L=a[0]+(a[1]-a[0])*np.linspace(0,1,n)[:,None]; v=(a[1]-a[0])/q.length; w=np.array([-v[1],v[0]])*r
                C=surf(L)-d*depth; A,B=surf(L+w),surf(L-w); out.append(grid(np.stack([B,C,A],1)))
    return np.concatenate(out)
def loops(P,tol=2e-4):
    """open edges of a triangle set as ordered loops of points"""
    u,ix=np.unique(np.round(P.reshape(-1,3)/tol).astype(np.int64),axis=0,return_inverse=True); ix=ix.reshape(-1,3); pt=np.zeros((len(u),3)); pt[ix.ravel()]=P.reshape(-1,3)
    e={}
    for t in ix:
        if len(set(t))<3: continue
        for a,b in ((t[0],t[1]),(t[1],t[2]),(t[2],t[0])): e[(a,b)]=e.get((a,b),0)+1
    nx={}
    for (a,b) in e:
        if (b,a) not in e: nx.setdefault(a,[]).append(b)
    out=[]
    while nx:
        s=next(iter(nx)); L=[s]; c=s
        while c in nx:
            n=nx[c].pop(); 
            if not nx[c]: del nx[c]
            if n==s: break
            L.append(n); c=n
        out.append(pt[L])
    return sorted(out,key=len,reverse=True)
def half(P):
    """only the left half (x > 0), cut clean at the middle"""
    a=P[:,:,0]; F=frame((0,1,0)); out=[P[a.min(1)>=-1e-9]]; m=(a.min(1)<-1e-9)&(a.max(1)>1e-9)
    for t in P[m]:
        q=[]
        for i in range(3):
            u,v=t[i],t[(i+1)%3]
            if u[0]>=0: q.append(u)
            if (u[0]>=0)!=(v[0]>=0): w=u+(v-u)*(u[0]/(u[0]-v[0])); w[0]=0; q.append(w)
        for i in range(1,len(q)-1): out.append(np.array([[q[0],q[i],q[i+1]]]))
    return clean(np.concatenate(out))
def weld_normals(P,N,OP,ON,lim=.0012,ang=30):
    """where new skin touches the old one, it takes the old normals: no seam in the shine"""
    X=P.reshape(-1,3); n=N.reshape(-1,3).copy(); t,i=cast(OP,X+n*.01,-n); ok=(np.abs(t-.01)<lim); j=i[ok]; h=X[ok]+n[ok]*.01-n[ok]*t[ok][:,None]; a,b,c=OP[j,0],OP[j,1],OP[j,2]
    A=np.linalg.norm(np.cross(b-a,c-a),axis=1); u=np.linalg.norm(np.cross(b-h,c-h),axis=1)/A; v=np.linalg.norm(np.cross(c-h,a-h),axis=1)/A; w=np.clip(1-u-v,0,1); m=ON[j,0]*u[:,None]+ON[j,1]*v[:,None]+ON[j,2]*w[:,None]; m/=np.linalg.norm(m,axis=1,keepdims=True)
    k=(m*n[ok]).sum(1)>np.cos(np.radians(ang)); f=np.flatnonzero(ok)[k]; n[f]=m[k]; return n.reshape(-1,3,3)
