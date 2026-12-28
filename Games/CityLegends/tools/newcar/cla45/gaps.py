"""The model's shut lines are shallow V grooves in one skin. Real ones are open and dark: the V goes, both rims get a flange into the
car, and a black strip lies behind. The doors, bonnet and boot lid come loose from each other that way."""
from kit import *; import shapely.ops; from scipy.spatial import cKDTree
def table(P):
    v,ix=np.unique(np.round(P.reshape(-1,3),4),axis=0,return_inverse=True); ix=ix.reshape(-1,3); e=np.concatenate([ix[:,[0,1]],ix[:,[1,2]],ix[:,[2,0]]]); t=np.tile(np.arange(len(P)),3); s=np.sort(e,1); o=np.lexsort((s[:,1],s[:,0])); return v,ix,s[o],t[o]
def valleys(P,ok,cos=.8,length=.05):
    """edges where two steep walls meet at the bottom: [(a, b, up)]"""
    v,ix,s,t=table(P); k=np.flatnonzero((s[1:]==s[:-1]).all(1)); n=flat(P); c=P.mean(1); a,b=t[k],t[k+1]; d=(n[a]*n[b]).sum(1); w=((c[b]-c[a])*n[a]).sum(1)>1e-5; z=(c[a]+c[b])/2; m=(d<cos)&w&ok[a]&ok[b]&(z[:,2]<1.2)&~((np.abs(z[:,0])<.63)&(z[:,1]>2.10)&(z[:,1]<2.21)&(z[:,2]>.82)&(np.abs(np.diff(v[s[k]],axis=1)[:,0,2])<.4*np.linalg.norm(np.diff(v[s[k]],axis=1)[:,0],axis=1))); k,a,b=k[m],a[m],b[m]; E=s[k]; up=n[a]+n[b]; up/=np.maximum(np.linalg.norm(up,axis=1,keepdims=True),1e-9)
    # chains long enough
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc
    if not len(E): return np.zeros((0,2,3)),up,np.zeros(0,int)
    _,l=cc(coo_matrix((np.ones(len(E)),(E[:,0],E[:,1])),(len(v),len(v))),False); g=l[E[:,0]]; L=np.linalg.norm(v[E[:,0]]-v[E[:,1]],axis=1); tot=np.bincount(g,L,minlength=l.max()+1); m=tot[g]>length
    for q in np.unique(g[m]): r=v[E[g==q]].reshape(-1,3); print('  shut line %.2f m'%tot[q],r.min(0).round(2),r.max(0).round(2))
    # the rear doors' rear line: there the model's two walls were never joined, so it is two open edges side by side
    same=(s[1:]==s[:-1]).all(1); lone=np.flatnonzero(~np.r_[False,same]&~np.r_[same,False]); A,B=v[s[lone,0]],v[s[lone,1]]; q=(A+B)/2; dz=np.abs(A-B); x=np.abs(q[:,0]); r=np.hypot(q[:,1]-1.352,q[:,2]-.32)
    j=ok[t[lone]]&(x>.7)&(q[:,1]>.90)&(q[:,1]<1.285)&(q[:,2]>.265)&(q[:,2]<.99)&(r>.402)&(dz[:,2]>.45*dz[:,1]); print('  rear door line',j.sum(),np.linalg.norm((A-B)[j],axis=1).sum().round(2)); u=n[t[lone[j]]]; u=np.where(np.abs(u[:,:1])>.2,u,np.c_[np.sign(q[j][:,0]),u[:,1]*0,u[:,2]*0])
    return np.concatenate([v[E[m]],np.stack([A[j],B[j]],1)]),np.concatenate([up[m],u]),np.r_[g[m],np.full(j.sum(),-1)]
REAR=np.array([(.80,1.2640,.921),(.80,1.2665,.930),(.80,1.2678,.941),(.79,1.2595,.965),(.775,1.2545,.986),(.77,1.2520,.998)])
def open_up(P,N,ok,extra=(),half=.0020,deep=.015,back=.0165,wide=.013):
    """every shut line cut open to one even width, a flange down from both rims, a black strip behind"""
    V,up,g=valleys(P,ok)
    for sg in (1,-1): r=REAR*[sg,1,1]; V=np.concatenate([V,np.stack([r[:-1],r[1:]],1)]); up=np.concatenate([up,np.tile([sg*.94,0,.34],(5,1))]); g=np.r_[g,[-1]*5]
    for q in extra: V=np.concatenate([V,np.stack([q[:-1],q[1:]],1)]); n=len(q)-1; j=np.argmin(np.linalg.norm(V[:-n].mean(1)-q[0],axis=1)); up=np.concatenate([up,np.tile(up[j],(n,1))]); g=np.r_[g,[g[j]]*n]
    mid=V.mean(1); door=(np.abs(mid[:,0])>.7)&(mid[:,1]>-1.0)&(mid[:,1]<1.3); g=np.where(door|(g<0),np.where(mid[:,0]>0,-1,-2),g); T=cKDTree(mid); K=[];Q=[]
    U=lambda x:(lambda u:u/np.linalg.norm(u,axis=1,keepdims=True))(up[T.query(x,k=8)[1]].mean(1))
    for q in np.unique(g):
        v,u=V[g==q],up[g==q].mean(0); u/=np.linalg.norm(u); F=frame(-u,(0,0,1) if abs(u[2])<.9 else (0,1,0)); L=shapely.unary_union([LineString(flatten(e,F)) for e in v]); hw=.0012 if v[:,:,2].max()<.6 and v[:,:,1].max()<-1.9 else half; B=L.buffer(hw,quad_segs=4); lo,hi=v.min((0,1))-.03,v.max((0,1))+.03
        near=ok&(P.min(1)<hi).all(1)&(P.max(1)>lo).all(1); far=shapely.distance(L,shapely.points(flatten(P[near].mean(1),F))); idx=np.flatnonzero(near); n0=len(P); k=np.zeros(n0,bool); k[idx]=True
        s0=set(r.tobytes() for r in np.round(P[k].reshape(-1,9),6)); okk=ok.copy(); A,AN=clip(P,F,B,False,k,N); keep=np.zeros(len(A),bool); print(q,len(v),'cut',k.sum(),n0,'->',len(A))
        # which triangles may still be cut by the next line: same rule as before, by place
        ok=np.ones(len(A),bool); P,N=A,AN; c=P.mean(1); m=((c>lo)&(c<hi)).all(1); R=P[m]; vv,ix,ss,tt=table(R); same=(ss[1:]==ss[:-1]).all(1); lone=np.flatnonzero(~np.r_[False,same]&~np.r_[same,False]); a,b=vv[ss[lone,0]],vv[ss[lone,1]]
        ring=B.exterior if B.geom_type=='Polygon' else B.boundary; f=[shapely.distance(B.boundary,shapely.points(flatten(x,F)))<2e-4 for x in (a,b,(a+b)/2)]; z=f[0]&f[1]&f[2]; a,b=a[z],b[z]
        if not len(a): continue
        ua,ub=U(a),U(b); W=np.concatenate([np.stack([a,b,b-ub*deep],1),np.stack([a,b-ub*deep,a-ua*deep],1)]); h=flatten(W.mean(1),F); pt=shapely.points(h); cl=np.array([L.interpolate(L.project(p)).coords[0] for p in pt]) if L.geom_type=='LineString' else np.array([shapely.ops.nearest_points(L,p)[0].coords[0] for p in pt]); to=(cl-h); fl=(flatten(flat(W),F)*to).sum(1)<0; W[fl]=W[fl][:,::-1]; Q.append(W)
        a,b=v[:,0],v[:,1]; ua,ub=U(a),U(b); w=np.cross(b-a,ua); w/=np.maximum(np.linalg.norm(w,axis=1,keepdims=True),1e-9); x=(b-a)/np.maximum(np.linalg.norm(b-a,axis=1,keepdims=True),1e-9)*.004; a,b=a-x-ua*back,b+x-ub*back; k=np.concatenate([np.stack([a-w*wide,b-w*wide,b+w*wide],1),np.stack([a-w*wide,b+w*wide,a+w*wide],1)]); fl=(flat(k)*np.tile(ua,(2,1))).sum(1)<0; k[fl]=k[fl][:,::-1]; K.append(k)
    c=islands(P); f=np.bincount(c)[c]<9; P,N=P[~f],N[~f]
    Q=np.concatenate(Q); return np.concatenate([P,Q]),np.concatenate([N,smooth(Q,60)]),np.concatenate(K)
