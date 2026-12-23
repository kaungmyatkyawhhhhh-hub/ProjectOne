# worn skins v3: painted FROM THE BODY. A person first: own face, hair, skin tone. The material grows up from hands and feet and fades
# out at the shoulders; a few hand-placed splits / veins on shoulder, forearm, calf; the rest calm. Works on any mesh: position in, paint out.
import numpy as np,os,sys
from PIL import Image
from scipy.ndimage import distance_transform_edt
from scipy.spatial import cKDTree
H=os.path.dirname(os.path.abspath(__file__));SK=np.array([.78,.47,.27])
def noise(P,scale,seed,oct=3):
    r=np.random.default_rng(seed);G=r.random((48,48,48));out=0;amp=1;tot=0
    for o in range(oct):
        Q=P*scale*2**o+seed*3.7;i=np.floor(Q).astype(int);f=Q-i;f=f*f*(3-2*f);v=0
        for d in np.ndindex(2,2,2): v=v+np.prod(np.where(d,f,1-f),-1)*G[tuple(((i+d)%48).T)]
        out=out+amp*(v-.5)*2;tot+=amp;amp*=.5
    return out/tot
S=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1));mix=lambda a,b,m:a*(1-m[:,None])+b*m[:,None]
def path(a,b,seed,jag,it=5):   # jagged line in (arc, height)
    r=np.random.default_rng(seed);L=[np.array(a,float),np.array(b,float)];k=jag*np.linalg.norm(L[1]-L[0])
    for _ in range(it): L=[q for i in range(len(L)-1) for q in(L[i],(L[i]+L[i+1])/2+r.normal(size=2)*k*[1,.6])]+[L[-1]];k*=.52
    return np.array(L)
def seg(Q,L,w0,w1):   # signed closeness: 1 on the line, 0 at its edge, width tapers w0 -> w1
    best=np.full(len(Q),9.);n=len(L)-1
    for i in range(n):
        a,d=L[i],L[i+1]-L[i];t=np.clip(((Q-a)@d)/(d@d+1e-9),0,1);D=np.linalg.norm(Q-a-t[:,None]*d,axis=1);s=(i+t)/n;w=w0+(w1-w0)*s;w=w*np.minimum(1,.25+s*6);best=np.minimum(best,D/np.maximum(w,1e-4))
    return best
ARM=[((70,4.86),(42,4.30),.85),((104,3.86),(62,2.98),1.),((-70,3.90),(-34,3.10),.8),((-50,4.84),(-85,4.40),.65)]
LEG=[((12,1.55),(48,.80),.9),((-78,1.58),(-40,.90),.85)]
def lines(k,side,limb,Q,r):   # distance (in line widths) to the few placed lines, main + thin branches
    d=np.full(len(Q),9.);W=dict(Inferno=.034,Frostbite=.012,BlackMarble=.021)[k];sd=dict(Inferno=1,Frostbite=2,BlackMarble=3)[k]
    for i,(a,b,s) in enumerate(ARM if limb=='Arm' else LEG):
        if (k,side,i) in SKIP: continue
        j=sd*100+i*10+(side=='L')*5;R=np.random.default_rng(j);A=np.array([np.radians(a[0]+R.normal()*9)*r,a[1]]);B=np.array([np.radians(b[0]+R.normal()*9)*r,b[1]]);M=path(A,B,j,.10 if k!='BlackMarble' else .13);d=np.minimum(d,seg(Q,M,W*s,W*s*.25))
        for q in range(dict(Inferno=1,Frostbite=2,BlackMarble=2)[k]):
            h=M[int(len(M)*(.18+.19*q+R.random()*.08))];v=B-A;v/=np.linalg.norm(v);ang=(1 if q%2 else -1)*(.6+R.random()*.5);u=np.array([v[0]*np.cos(ang)-v[1]*np.sin(ang),v[0]*np.sin(ang)+v[1]*np.cos(ang)]);d=np.minimum(d,seg(Q,path(h,h+u*(.20+.20*R.random())*s,j+q+1,.11,4),W*s*.5,W*s*.10))
    return d
def cells(P,size,seed,warp=.25):   # chunky plates: (distance to the gap in studs, a random tone per plate)
    r=np.random.default_rng(seed);Q=P+np.stack([noise(P,1.6/size,seed+i,2) for i in(1,2,3)],-1)*warp*size;lo=Q.min(0)-size*2;n=np.ceil((Q.max(0)+size*2-lo)/size).astype(int);C=lo+(np.stack(np.meshgrid(*map(np.arange,n),indexing='ij'),-1).reshape(-1,3)+r.random((n.prod(),3)))*size
    D,I=cKDTree(C).query(Q,k=6,workers=-1);e=np.full(len(Q),9.)
    for k in range(1,6): w=C[I[:,k]]-C[I[:,0]];e=np.minimum(e,np.einsum('ij,ij->i',(C[I[:,k]]+C[I[:,0]])/2-Q,w)/np.linalg.norm(w,axis=1))
    return e,r.random(len(C))[I[:,0]]
SKIP={('Inferno','L',0),('Frostbite','L',0),('BlackMarble','L',3)}   # one side is painted, the other side mirrors it
def look(k,B,limb,xc,fc,r):   # B = body position (x = outward from the middle, front = -y, z up). returns colour, how much material (0 = own skin), glow mask, roughness, metal, height
    B=B*[1,1,1.];x,f,z=np.abs(B[:,0]),-B[:,1],B[:,2];B[:,0]=x;side='L';n=len(B);Q=np.stack([np.arctan2(f-fc,x-xc)*r,z],-1);metal=np.zeros(n)
    # crisp broken edge at the shoulder, 1 = material, 0 = own skin
    d=lines(k,side,limb,Q,r);big,fine=noise(B,1.1,41),noise(B,7,42,4);ce,ct=cells(B,.30,77);top=z+.16*noise(B,1.5,21)+.10*(ct-.5)+.05*noise(B,8,22);ed=(4.78-top) if limb=='Arm' else np.full(n,9.);up=S(-.012,.012,ed);seam=np.exp(-(ed/.016)**2)
    on=np.clip(1.25-d,0,1)**.7*up;tip=1-S(2.30,2.95,z) if limb=='Arm' else 1-S(.02,.60,z)
    if k=='Inferno':
        rock=mix(np.tile([.034,.026,.024],(n,1)),np.array([.088,.066,.058]),np.clip(.5+.45*big+.55*(ct-.5),0,1))*(1+.28*fine)[:,None];gap=np.exp(-ce/.020)
        ce2,_=cells(B,.40 if limb=='Arm' else .46,81,.12 if limb=='Arm' else .35);heat=np.clip((1-S(2.34,2.84,z) if limb=='Arm' else (1-S(.0,.34,z))*.55)*(.85+.5*noise(B,1.6,51)),0,1);melt=np.exp(-ce2/(.005+(.009 if limb=='Arm' else .016)*heat))*S(.10,.70,heat);core=np.clip(on+melt,0,1);rim=np.exp(-np.maximum(d-1,0)/1.6)*(d<9)*up
        hz=np.clip(rim*.30+heat**1.5*(.50 if limb=='Arm' else .30)+seam*.55,0,1);m=mix(mix(rock,np.array([.62,.075,.012]),hz),np.array([1,.34,.045]),core)   # the glow is colour x mask in Roblox, so the heat haze is in the colour too
        return m,up,np.clip(core+hz*.45,0,1)*up,.55*(1-up)+up*(.74+.08*fine),metal,up*(.55*ct+.35*fine-.55*gap)-on*1.6
    if k=='Frostbite':
        fz=np.clip(np.maximum(np.exp(-np.maximum(ed,0)/.17),tip*.9)+.42*noise(B,2.4,61,4)*np.maximum(tip,np.exp(-np.maximum(ed,0)/.4))+.10*S(.2,.8,big),0,1);deep=mix(np.tile([.055,.27,.47],(n,1)),np.array([.33,.68,.84]),np.clip(.5+.55*big+.45*(ct-.5),0,1))
        plane=np.exp(-ce/.012)*(.50 if limb=='Arm' else .30)*S(-.3,.4,noise(B,1.3,63));ice=mix(deep,np.array([.70,.90,.97]),np.clip(plane,0,1));ice=mix(ice,np.array([.88,.95,.98])*1,S(.25,.85,fz+.22*fine*fz));hz=np.exp(-np.maximum(d-1,0)/2.6)*(d<14);ice=mix(ice,np.array([.90,.98,1.]),np.clip(on*.9+hz*.38,0,1))
        return ice,up,on*.18*up,.55*(1-up)+up*(.17+.48*S(.25,.8,fz)),metal,up*(.45*ct+.35*fine*fz+.35*on)
    vein=np.clip(1.25-d,0,1)*up;WB=B+np.stack([noise(B,1.3,90+i,4) for i in(1,2,3)],-1)*.45;cl=noise(WB*[1,1,.6],1.5,71,5);w2=np.abs(noise(WB*[1,1,.7],1.25,73,3));grey=np.exp(-w2/.016)*S(-.35,.35,noise(B,1.2,75))*.9+np.exp(-w2/.09)*.22;st=mix(np.tile([.013,.013,.017],(n,1)),np.array([.34,.34,.37]),np.clip(S(-.05,.7,cl)*.13+grey*.70,0,1));gold=np.array([1.,.66,.20]);au=np.clip(vein*(d<1.25)+seam*.95,0,1)
    return mix(st,gold,au),np.maximum(up,au),au*.12,.55*(1-up)+up*(.17+.03*fine+.06*grey)+au*.10,au*.80,au*.45
GLOW=dict(Inferno=9.,Frostbite=1.,BlackMarble=1.)   # EmissiveStrength to start from in Studio (the picture uses the same sum: colour x mask x strength)
def sheets(layout):   # sheet -> [(corner positions, corner uv, limb, centre x, centre front, radius)]
    d=np.load(layout);g=lambda n:np.stack([np.abs(d[n+'_P'][...,0]),-d[n+'_P'][...,2],d[n+'_P'][...,1]],-1);o={}
    for n in('UpperArm','LowerArm','LowerLeg'): P=g(n);l='Arm' if 'Arm' in n else 'Leg';o[n]=[(P,d[n+'_UV'],l,*((2.2,0,.78) if l=='Arm' else (.68,.0,.66)))]
    q=np.load(H+'/kit/stock.npz');K=1.36;o['Stock']=[(q[n+'_P']*K,q[n+'_UV'],l,(1.94 if l=='Arm' else .59),.03,.55) for n,l in(('UpperArm','Arm'),('LowerArm','Arm'),('Hand','Arm'),('LowerLeg','Leg'),('Foot','Leg'))];return o
def bake(k,name,parts,N,under):
    i=None;ch={c:np.zeros((N,N,m)) for c,m in dict(c=3,a=1,g=1,r=1,m=1,h=1,s=1).items()};ok=np.zeros((N,N),bool)
    for P,UV,limb,xc,fc,rad in parts:
        M=np.full((N,N,3),np.nan);uv=UV*N-.5;px=np.zeros((N,N))
        for p,t in zip(P,uv):
            a=np.clip(np.floor(t.min(0)).astype(int)-1,0,N-1);b=np.clip(np.ceil(t.max(0)).astype(int)+1,0,N-1);X,Y=np.meshgrid(np.arange(a[0],b[0]+1),np.arange(a[1],b[1]+1));e1,e2=t[1]-t[0],t[2]-t[0];d=e1[0]*e2[1]-e1[1]*e2[0]
            if abs(d)<1e-9: continue
            q0,q1=X-t[0,0],Y-t[0,1];u=(q0*e2[1]-q1*e2[0])/d;v=(q1*e1[0]-q0*e1[1])/d;m=(u>=-.02)&(v>=-.02)&(u+v<=1.02);M[Y[m],X[m]]=p[0]+u[m][:,None]*(p[1]-p[0])+v[m][:,None]*(p[2]-p[0]);px[Y[m],X[m]]=np.sqrt(abs(d)/max(np.linalg.norm(np.cross(p[1]-p[0],p[2]-p[0])),1e-9))
        w=~np.isnan(M[...,0]);res=look(k,M[w],limb,xc,fc,rad);ok|=w
        for c,v in zip('cagrmh',res): ch[c][w]=v.reshape(len(v),-1)
        ch['s'][w]=px[w][:,None]
    i=distance_transform_edt(~ok,return_distances=False,return_indices=True);A={c:v[i[0],i[1]] for c,v in ch.items()};hh=A['h'][...,0]*.016;sc=A['s'][...,0];n=np.stack([-np.gradient(hh,axis=1)*sc,-np.gradient(hh,axis=0)*sc,np.ones((N,N))],-1);n[...,:2]=np.clip(n[...,:2],-1.5,1.5)
    if under: u=np.asarray(Image.open(under).convert('RGB').resize((N,N),Image.LANCZOS))[::-1]/127.5-1;n[...,:2]+=u[...,:2]/np.maximum(u[...,2:],.2)   # the body's own muscle detail stays underneath
    n/=np.linalg.norm(n,axis=-1,keepdims=True);c=np.clip(A['c'],0,1);c=np.where(c<=.0031308,c*12.92,1.055*np.maximum(c,1e-9)**(1/2.4)-.055)
    os.makedirs(f'{H}/kit/{k}',exist_ok=True);sv=lambda a,f:Image.fromarray((np.clip(a,0,1)[::-1]*255+.5).astype('u1').squeeze()).save(f'{H}/kit/{k}/{name}_{f}.png')
    sv(np.concatenate([c,A['a']],-1),'color');sv(n*.5+.5,'normal');sv(A['r'],'rough')
    if A['m'].max()>.05: sv(A['m'],'metal')
    sv(A['g'],'glow')
if __name__=='__main__':   # python paint.py <Skin> [size] [layout.npz] [folder with <Part>_n.png]
    T=H+'/../BodyAI/out/stock_grow_20dec/r54/';k=sys.argv[1];N=int(sys.argv[2]) if len(sys.argv)>2 else 1024;L=sys.argv[3] if len(sys.argv)>3 else T+'bare_y.npz';U=sys.argv[4] if len(sys.argv)>4 else T+'micro'
    for n,p in sheets(L).items(): f=f'{U}/{n}_n.png';bake(k,n,p,N,f if os.path.exists(f) else None)
