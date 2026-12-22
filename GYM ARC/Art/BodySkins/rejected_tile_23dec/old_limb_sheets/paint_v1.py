# paint the three worn skins from a 3D crack field, so cracks run unbroken across a limb and its joints
# python paint.py [size]  -> out/<skin>_<sheet>_{color,glow,normal,rough}.png   sheets: ArmR ArmL LegR LegL (UV of the live bodies) + Tile (seamless)
import numpy as np,os,sys
from PIL import Image
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter,distance_transform_edt
H=os.path.dirname(os.path.abspath(__file__));SZ=int(sys.argv[1]) if len(sys.argv)>1 else 1024;SS=2;os.makedirs(H+'/out',exist_ok=True)
POS={'RightUpperArm':((1.7938,4.7531,-.0265),(1.2579,1.0709,1.5512)),'RightLowerArm':((1.8052,3.6753,-.0559),(1.0980,1.1661,1.1482)),'RightUpperLeg':((.7302,2.4458,-.1258),(1.4391,1.3725,1.38)),'RightLowerLeg':((.5923,1.075,-.0602),(1.1833,1.3941,1.014)),'RightFoot':((.6591,.3395,-.393),(.9594,.679,1.554))}
SHEETS={'ArmR':['RightUpperArm','RightLowerArm'],'ArmL':['LeftUpperArm','LeftLowerArm'],'LegR':['RightLowerLeg','RightFoot'],'LegL':['LeftLowerLeg','LeftFoot']}
def place(n):
    (c,s)=POS[n.replace('Left','Right')];c=np.array(c)
    if n[0]=='L': c=c*[-1,1,1]
    d=np.load(f'{H}/live/GS25_{n}.npz');return d['P']*np.array(s)+c,d['uv'],d['F']
def raster(parts,N):   # position map: which spot of the body each texel shows
    M=np.full((N,N,3),np.nan);hit=np.zeros((N,N),int)
    for n in parts:
        P,uv,F=place(n);T=uv*N-.5
        for f in F:
            t=T[f];a=np.maximum(np.floor(t.min(0)).astype(int)-1,0);b=np.minimum(np.ceil(t.max(0)).astype(int)+1,N-1)
            if (b<a).any(): continue
            X,Y=np.meshgrid(np.arange(a[0],b[0]+1),np.arange(a[1],b[1]+1));e1,e2=t[1]-t[0],t[2]-t[0];D=e1[0]*e2[1]-e1[1]*e2[0]
            if abs(D)<1e-9: continue
            q0,q1=X-t[0,0],Y-t[0,1];u=(q0*e2[1]-q1*e2[0])/D;v=(q1*e1[0]-q0*e1[1])/D;k=(u>=-1e-3)&(v>=-1e-3)&(u+v<=1.001)
            if k.any(): p=P[f[0]]+u[k][:,None]*(P[f[1]]-P[f[0]])+v[k][:,None]*(P[f[2]]-P[f[0]]);M[Y[k],X[k]]=p;hit[Y[k],X[k]]+=1
    m=~np.isnan(M[...,0]);i=distance_transform_edt(~m,return_distances=False,return_indices=True);return M[i[0],i[1]],m,hit
rng=np.random.default_rng(23)
def noise(P,scale,seed,per=None,oct=3):   # smooth value noise, periodic in x,y if per
    r=np.random.default_rng(seed);out=np.zeros(P.shape[:-1]);amp=1;tot=0
    for o in range(oct):
        s=scale*2**o;G=r.random((64,64,64));Q=P*s;n=int(round(per*s)) if per else 64;i=np.floor(Q).astype(int);f=Q-i;f=f*f*(3-2*f);v=0
        for dx in(0,1):
            for dy in(0,1):
                for dz in(0,1):
                    I=[(i[...,0]+dx)%n%64,(i[...,1]+dy)%n%64,(i[...,2]+dz)%64];w=(f[...,0] if dx else 1-f[...,0])*(f[...,1] if dy else 1-f[...,1])*(f[...,2] if dz else 1-f[...,2]);v=v+w*G[I[0],I[1],I[2]]
        out+=amp*(v-.5)*2;tot+=amp;amp*=.5
    return out/tot
def cracks(P,cell,warp,seed,per=None):   # distance to the nearest crack, in studs, + a random number per cell
    r=np.random.default_rng(seed);W=np.stack([noise(P,1.1/cell,seed+k,per) for k in(1,2,3)],-1)*warp*cell;Q=P+W
    if per:
        n=int(round(per/cell));c=(np.stack(np.meshgrid(*[np.arange(n)]*2,np.arange(-2,3),indexing='ij'),-1).reshape(-1,3)+r.random((n*n*5,3))*.9)*(per/n);id0=np.arange(len(c))
        C=np.concatenate([c+[a*per,b*per,0] for a in(-1,0,1) for b in(-1,0,1)]);ids=np.tile(id0,9)
    else:
        lo,hi=Q.reshape(-1,3).min(0)-2*cell,Q.reshape(-1,3).max(0)+2*cell;n=np.ceil((hi-lo)/cell).astype(int);C=lo+(np.stack(np.meshgrid(*[np.arange(k) for k in n],indexing='ij'),-1).reshape(-1,3)+r.random((n.prod(),3))*.9)*cell;ids=np.arange(len(C))
    q=Q.reshape(-1,3);d,i=cKDTree(C).query(q,k=9,workers=-1);a=C[i[:,0]];e=np.full(len(q),9.)
    for k in range(1,9): b=C[i[:,k]];w=b-a;L=np.linalg.norm(w,axis=1);e=np.minimum(e,np.einsum('ij,ij->i',(a+b)/2-q,w)/np.maximum(L,1e-9))
    return e.reshape(P.shape[:-1]),r.random(len(id0) if per else len(C))[ids[i[:,0]]].reshape(P.shape[:-1])
def ramp(x,st):
    X=[s[0] for s in st];C=np.array([s[1] for s in st],float);return np.stack([np.interp(x,X,C[:,k]) for k in range(3)],-1)
srgb=lambda c:np.clip(np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055),0,1)
def look(k,P,per=None):   # linear colour, glow 0..1, height, roughness
    if k=='Inferno':
        e,c=cracks(P,.36,.20,11,per);w=.020+.012*noise(P,1.5 if not per else 2/per*1.0,5,per,1);n=noise(P,6 if not per else 6,7,per)
        rock=ramp(n*.5+.5,[(.25,(.016,.010,.010)),(.8,(.085,.040,.032))])*(.75+.5*c)[...,None];h=np.exp(-np.clip(e-w,0,9)/.020)
        core=ramp(np.clip(e/w,0,3),[(0,(1,.72,.22)),(.5,(1,.36,.035)),(1,(.95,.12,.008)),(1.8,(.35,.02,.002)),(3,(.05,.004,.002))]);m=np.clip(1.9-e/w,0,1)**.8
        halo=np.exp(-e/.045)*.30;return rock*(1-m)[...,None]+core*m[...,None]+halo[...,None]*np.array([.55,.045,.004]),np.clip(m+halo*.45,0,1),np.clip(e/.05,0,1)**.7+n*.10,.78-.2*m
    if k=='Frostbite':
        e,c=cracks(P,.40,.10,31,per);w=.017;n=noise(P,4,37,per)
        ice=ramp(np.clip(e/.17,0,1),[(0,(.30,.66,.92)),(.25,(.10,.42,.76)),(1,(.030,.20,.50))])*(.72+.62*c)[...,None]*(1+.22*n)[...,None];m=np.clip(1.7-e/w,0,1)
        halo=np.exp(-e/.04)*.32;return np.clip(ice*(1-m)[...,None]+np.array([.86,.97,1.])*m[...,None]+halo[...,None]*np.array([.10,.45,.75]),0,1),np.clip(m*.95+halo*.5,0,1),np.clip(e/.03,0,1)+c*.35,.16+.25*m
    e,c=cracks(P,.74,.62,51,per);n=noise(P,2,57,per);e2,_=cracks(P,.42 if not per else .4,.70,61,per);w=.0085+.007*np.clip(noise(P,2,59,per,1)+.3,0,1);m=np.clip(1.6-e/w,0,1);thin=np.clip(1.5-e2/.0045,0,1)*np.clip(noise(P,1,63,per,1)*3,0,1)*.75
    m=np.maximum(m,thin);cloud=np.clip(noise(P,3,67,per),0,1)**1.4
    stone=np.array([.011,.011,.014])+cloud[...,None]*np.array([.055,.056,.064]);gold=ramp(n*.5+.5,[(.2,(.62,.36,.09)),(.8,(1,.74,.30))]);return stone*(1-m)[...,None]+gold*m[...,None],m*.55,1-m*.35,.20+.12*m
def save(name,col,glow,h,r,texel):
    N=col.shape[0]//SS;dn=lambda a:a.reshape(N,SS,N,SS,-1).mean((1,3))
    wrap=name.endswith('Tile');gx=(np.roll(h,-1,1)-np.roll(h,1,1))/2;gy=(np.roll(h,-1,0)-np.roll(h,1,0))/2;s=.030/texel;nn=np.stack([-gx*s,gy*s,np.ones_like(gx)],-1);nn/=np.linalg.norm(nn,axis=-1,keepdims=True)
    img=lambda a,f:Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1').squeeze()).save(f'{H}/out/{name}_{f}.png')
    img(srgb(dn(col)),'color');img(dn(glow),'glow');img(dn(nn)*.5+.5,'normal');img(np.repeat(dn(r),3,-1),'rough')
if __name__=='__main__':
    TILE=2.4;N=SZ*SS;g=(np.arange(N)+.5)/N*TILE;X,Y=np.meshgrid(g,g);maps={'Tile':(np.stack([X,Y,np.full_like(X,.37)],-1),TILE,TILE/N)}
    for s,p in SHEETS.items():
        M,m,hit=raster(p,N);dx=np.linalg.norm(np.diff(M,axis=1),axis=-1);tx=np.median(dx[m[:,1:]&(dx>0)]);maps[s]=(M,None,tx);print(s,'covered',m.mean().round(3),'studs/texel',tx.round(5))
    for k in('Inferno','Frostbite','BlackMarble'):
        for s,(M,per,tx) in maps.items(): save(f'{k}_{s}',*look(k,M,per),tx)
        print(k)
