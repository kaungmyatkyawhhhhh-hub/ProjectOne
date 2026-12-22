# paint the three worn skins as ONE seamless tile each (MaterialVariant on every body part, clothes stay on top)
# python paint.py [size]  -> out/<skin>_Tile_{color,glow,normal,rough}.png   (v1 painted limb sheets: the limb UVs are stretched strips, it smeared)
import numpy as np,os,sys
from PIL import Image
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter,distance_transform_edt
H=os.path.dirname(os.path.abspath(__file__));SZ=int(sys.argv[1]) if len(sys.argv)>1 else 1024;SS=2;os.makedirs(H+'/out',exist_ok=True)
rng=np.random.default_rng(23)
def noise(P,scale,seed,per=None,oct=3):   # smooth value noise, periodic in x,y if per
    r=np.random.default_rng(seed);out=np.zeros(P.shape[:-1]);amp=1;tot=0
    for o in range(oct):
        s=scale*2**o;G=r.random((256,256,1));Q=P*s;n=int(round(per*s)) if per else 96;i=np.floor(Q).astype(int);f=Q-i;f=f*f*(3-2*f);v=0
        for dx in(0,1):
            for dy in(0,1):
                for dz in(0,):
                    I=[(i[...,0]+dx)%n,(i[...,1]+dy)%n,0];w=(f[...,0] if dx else 1-f[...,0])*(f[...,1] if dy else 1-f[...,1])*(f[...,2] if dz else 1-f[...,2]);v=v+w*G[I[0],I[1],I[2]]
        out+=amp*(v-.5)*2;tot+=amp;amp*=.5
    return out/tot
def cracks(P,cell,warp,seed,per=None,jag=0):   # distance to the nearest crack, in studs, + a random number per cell
    r=np.random.default_rng(seed);W=np.stack([noise(P,(round(1.1/cell*per)/per if per else 1.1/cell),seed+k,per) for k in(1,2,3)],-1)*warp*cell*[1,1,0]
    if jag: f=round(3.2/cell*per)/per;W=W+np.stack([noise(P,f,seed+k,per,2) for k in(4,5,6)],-1)*jag*cell*[1,1,0]
    Q=P+W
    if per:
        n=int(round(per/cell));c=(np.stack(np.meshgrid(*[np.arange(n)]*2,[0],indexing='ij'),-1).reshape(-1,3)+r.random((n*n,3))*[.86,.86,0])*(per/n);id0=np.arange(len(c))
        C=np.concatenate([c+[a*per,b*per,0] for a in(-1,0,1) for b in(-1,0,1)]);ids=np.tile(id0,9)
    else:
        lo,hi=Q.reshape(-1,3).min(0)-2*cell,Q.reshape(-1,3).max(0)+2*cell;n=np.ceil((hi-lo)/cell).astype(int);C=lo+(np.stack(np.meshgrid(*[np.arange(k) for k in n],indexing='ij'),-1).reshape(-1,3)+r.random((n.prod(),3))*.9)*cell;ids=np.arange(len(C))
    q=Q.reshape(-1,3);d,i=cKDTree(C).query(q,k=9,workers=-1);a=C[i[:,0]];e=np.full(len(q),9.)
    for k in range(1,9): b=C[i[:,k]];w=b-a;L=np.linalg.norm(w,axis=1);e=np.minimum(e,np.einsum('ij,ij->i',(a+b)/2-q,w)/np.maximum(L,1e-9))
    return e.reshape(P.shape[:-1]),r.random(len(id0) if per else len(C))[ids[i[:,0]]].reshape(P.shape[:-1])
def ramp(x,st):
    X=[s[0] for s in st];C=np.array([s[1] for s in st],float);return np.stack([np.interp(x,X,C[:,k]) for k in range(3)],-1)
srgb=lambda c:np.clip(np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055),0,1)
def look(k,P,per):   # linear colour, glow 0..1, height, roughness, metal
    z=np.zeros(P.shape[:-1])
    if k=='Inferno':
        e,c=cracks(P,.42,.30,11,per,.10);e2,_=cracks(P,.16,.35,12,per,.15);v=np.clip(noise(P,1.25,5,per,2)*1.5+.45,0,1);w=.006+.010*v;n=noise(P,5,7,per)
        heat=np.exp(-e/(.04+.035*v))*(.2+.7*v);rock=ramp(n*.5+.5,[(.25,(.014,.009,.009)),(.8,(.075,.036,.030))])*(.7+.6*c)[...,None]
        core=ramp(np.clip(e/w,0,3),[(0,(1,.42,.07)),(.5,(1,.19,.012)),(1,(.85,.075,.004))]);m=np.clip(1.9-e/w,0,1)**.8;hair=np.clip(1.6-e2/.0045,0,1)*np.clip(heat*2.2,0,1)*(1-m)
        col=rock*(1-m)[...,None]+core*m[...,None]+(heat*.42)[...,None]*np.array([.75,.085,.006])+hair[...,None]*np.array([.8,.10,.008])
        return col,np.clip(m*(.6+.4*v)+heat*.22+hair*.4,0,1),np.clip(e/.05,0,1)**.7+n*.12-hair*.3,.80-.2*m,z
    if k=='Frostbite':
        e,c=cracks(P,.27,.34,31,per,.16);e2,c2=cracks(P,.12,.45,33,per,.2);v=np.clip(noise(P,1.25,39,per,2)*1.4+.5,0,1);w=.004+.007*v;n=noise(P,2.5,37,per,5);fr=np.clip(n*1.5+.15,0,1)
        deep=ramp(np.clip(e/.11,0,1),[(0,(.34,.74,.95)),(.35,(.10,.42,.74)),(1,(.022,.17,.44))])*(.65+.75*c)[...,None]*(.85+.3*c2)[...,None]
        ice=deep+(fr**1.5*.42)[...,None]*(np.array([.62,.90,1.])-deep);m=np.clip(1.8-e/w,0,1);hair=np.clip(1.6-e2/.004,0,1)*np.clip(.25+fr,0,1)*.65*(1-m);halo=np.exp(-e/(.025+.04*v))*(.2+.32*v)
        return np.clip(ice*(1-m)[...,None]+np.array([.90,.985,1.])*m[...,None]+(halo*.5)[...,None]*np.array([.22,.70,.95])+hair[...,None]*np.array([.45,.75,.85]),0,1),np.clip(m*(.55+.45*v)+halo*.42+hair*.35,0,1),np.clip(e/.03,0,1)+c*.45+n*.12-hair*.3,.26+.25*m+.20*fr,z
    e,c=cracks(P,.80,.22,51,per,.20);n=noise(P,2.5,57,per);e2,_=cracks(P,.30,.40,61,per,.22);v=np.clip(noise(P,1.25,59,per,2)*1.6+.4,0,1);w=.0050+.0085*v**1.5;m=np.clip(1.6-e/w,0,1)
    near=np.exp(-e/.13);thin=np.clip(1.5-e2/.0038,0,1)*np.clip(near*1.5*np.clip(noise(P,2.5,63,per,1)+.45,0,1),0,1);m=np.maximum(m,thin);cloud=np.clip(noise(P,2.5,67,per,5),0,1)**1.3
    stone=np.array([.010,.010,.013])+cloud[...,None]*np.array([.060,.061,.070]);gold=ramp(n*.5+.5,[(.2,(.95,.52,.09)),(.8,(1,.76,.26))]);return stone*(1-m)[...,None]+gold*m[...,None],m*.9,1-m*.35,.16+.12*m,m*.8
def save(name,col,glow,h,r,metal,texel):
    N=col.shape[0]//SS;dn=lambda a:a.reshape(N,SS,N,SS,-1).mean((1,3))
    wrap=name.endswith('Tile');gx=(np.roll(h,-1,1)-np.roll(h,1,1))/2;gy=(np.roll(h,-1,0)-np.roll(h,1,0))/2;s=.030/texel;nn=np.stack([-gx*s,gy*s,np.ones_like(gx)],-1);nn/=np.linalg.norm(nn,axis=-1,keepdims=True)
    img=lambda a,f:Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1').squeeze()).save(f'{H}/out/{name}_{f}.png')
    img(srgb(dn(col)),'color');img(dn(glow),'glow');img(dn(nn)*.5+.5,'normal');img(np.repeat(dn(r),3,-1),'rough');img(np.repeat(dn(metal),3,-1),'metal')
if __name__=='__main__':
    TILE=2.4;N=SZ*SS;g=(np.arange(N)+.5)/N*TILE;X,Y=np.meshgrid(g,g);P=np.stack([X,Y,np.zeros_like(X)],-1)
    for k in(sys.argv[2:] or('Inferno','Frostbite','BlackMarble')): save(k+'_Tile',*look(k,P,TILE),TILE/N)
