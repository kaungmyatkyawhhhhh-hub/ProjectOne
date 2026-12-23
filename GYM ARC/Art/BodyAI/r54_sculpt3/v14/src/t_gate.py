# t_gate.py <file.glb> : THE map gate. Reads the exported glb the way Roblox does (own normals, own uv, OpenGL green-up, tangent = +u, bitangent = +v) and compares with the sculpt. FAIL = do not upload.
# checks per fitted part: (1) relief sign along u and along v (bump = +1, dent = -1), (2) mean error with the map < without, (3) no hard normal split across a uv-continuous edge, (4) roughness .80-.95, (5) parts that may not carry a sheet carry none
import os,sys,io,json,numpy as np,trimesh
H=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,H); import sculpt54 as S
unit=lambda g:g/np.maximum(np.linalg.norm(g,axis=-1,keepdims=True),1e-9); I3=np.eye(3); ang=lambda a,b:np.degrees(np.arccos(np.clip((a*b).sum(-1),-1,1))); rng=np.random.default_rng(7); bad=0
BD=np.load(f'{H}/body_y.npz'); FIT=('UpperArm','LowerArm','LowerLeg')
def samp(im,uv):
    h,w=im.shape[:2];u=np.clip(uv[:,0]*w-.5,0,w-1.001);v=np.clip((1-uv[:,1])*h-.5,0,h-1.001);a,d=u.astype(int),v.astype(int);fu,fv=(u-a)[:,None],(v-d)[:,None]
    return (im[d,a]*(1-fu)+im[d,a+1]*fu)*(1-fv)+(im[d+1,a]*(1-fu)+im[d+1,a+1]*fu)*fv
for nm,g in trimesh.load(sys.argv[1],process=False).geometry.items():
    k=nm.split('_',1)[1]; n=k.replace('Right','').replace('Left',''); mt=getattr(g.visual,'material',None); nt=getattr(mt,'normalTexture',None)
    if n not in FIT:
        x=nt is not None or getattr(mt,'baseColorTexture',None) is not None; bad+=x; print(f'{k:14s} sheet on it: {x}  {"FAIL" if x else "ok"}'); continue
    if nt is None: print(k,'has no normal map FAIL'); bad+=1; continue
    F=np.asarray(g.faces); c0=(BD[k+'_V'].max(0)+BD[k+'_V'].min(0))/2; P=(np.asarray(g.vertices)+c0)[F]; N=unit(np.asarray(g.vertex_normals))[F]; UV=np.asarray(g.visual.uv)[F]; im=np.asarray(nt.convert('RGB')).astype(float)/255*2-1; ro=np.asarray(mt.metallicRoughnessTexture)[...,1]/255.
    # edges
    _,wi=np.unique(np.round(P,4).reshape(-1,3),axis=0,return_inverse=True); wi=wi.ravel().reshape(-1,3); yy=P[:,:,1]; cap=np.abs(yy-yy.min()).max(1)<.012; E={}
    for t in range(len(P)):
        for i in range(3): a,b=wi[t,i],wi[t,(i+1)%3]; E.setdefault((min(a,b),max(a,b)),[]).append((t,i,(i+1)%3) if a<b else (t,(i+1)%3,i))
    hard=0
    for v in E.values():
        if len(v)==2:
            (t,a,b),(u,c,d)=v
            if max(np.abs(UV[t,a]-UV[u,c]).max(),np.abs(UV[t,b]-UV[u,d]).max())<1e-4 and max(ang(N[t,a],N[u,c]),ang(N[t,b],N[u,d]))>8 and not (cap[t] or cap[u]): hard+=1
    ar=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1); ar=np.where(cap,0,ar); M=30000; ti=rng.choice(len(P),M,p=ar/ar.sum()); w=rng.dirichlet((1,1,1),M)[...,None]; p=(P[ti]*w).sum(1); n0=unit((N[ti]*w).sum(1)); tn=samp(im,(UV[ti]*w).sum(1))
    e1,e2=P[:,1]-P[:,0],P[:,2]-P[:,0]; a,b=UV[:,1]-UV[:,0],UV[:,2]-UV[:,0]; det=(a[:,0]*b[:,1]-b[:,0]*a[:,1])[:,None]; sg=np.where(det<0,-1.,1.); tu=unit((e1*b[:,1:]-e2*a[:,1:])*sg)[ti]; tv=unit((e2*a[:,:1]-e1*b[:,:1])*sg)[ti]      # surface directions of +u and +v, no handedness guess
    T=unit(tu-(tu*n0).sum(-1,keepdims=True)*n0); Bt=np.cross(n0,T); Bt*=np.sign((Bt*tv).sum(-1,keepdims=True)); dec=unit(T*tn[:,:1]+Bt*tn[:,1:2]+n0*tn[:,2:3])
    mir=np.array([1 if k.startswith('Left') else -1,1,1.]); f=lambda x:S.surf(n,x); g3=lambda x,h:np.stack([f(x+I3[q]*h)-f(x-I3[q]*h) for q in range(3)],-1)/(2*h); q_=p*mir
    for _ in range(4): gg=g3(q_,.008); st=-f(q_)[:,None]*gg/np.maximum((gg*gg).sum(-1,keepdims=True),.05); l=np.linalg.norm(st,axis=-1,keepdims=True); q_=q_+st*np.minimum(1,.06/np.maximum(l,1e-9))
    ok=np.linalg.norm(q_-p*mir,axis=1)<.04; tr=unit(g3(q_,.006))*mir; co=lambda d:np.corrcoef((dec*d).sum(-1)[ok],(tr*d).sum(-1)[ok])[0,1]; cu,cv=co(T),co(Bt); e,e0=ang(dec,tr)[ok].mean(),ang(n0,tr)[ok].mean()
    r=(cu>.5 and cv>.5 and e<e0 and hard<=2 and np.percentile(ro,1)>=.795 and np.percentile(ro,99)<=.955); bad+=not r
    print(f'{k:14s} relief sign u {cu:+.2f} v {cv:+.2f} | error with map {e:4.1f} without {e0:4.1f} deg | hard splits inside a chart {hard} | roughness {np.percentile(ro,1):.2f}..{np.percentile(ro,99):.2f}  {"ok" if r else "FAIL"}',flush=True)
print('MAP GATE','FAIL' if bad else 'PASS',bad); sys.exit(bool(bad))
