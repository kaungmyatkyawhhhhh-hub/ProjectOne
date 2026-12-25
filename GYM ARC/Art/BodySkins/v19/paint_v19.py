# python paint_v19.py <Skin> [size]   the approved painting (../paint.py, look()) laid on body v19: same colours, same lines, new texture layout.
# v19 arms wrap round like a sleeve (u runs past 1 = the picture repeats), one layout for stages 1 to 25, left and right the same.
# Hidden round joint ends share texels with the skin above them: they are painted first, so the outside wins. Long trousers: no leg sheet.
import sys,os,json,numpy as np
H=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,H+'/..')
import paint
from PIL import Image,ImageDraw
from scipy.ndimage import distance_transform_edt,label,binary_dilation
OUT=H+'/kit'
def layout():
    import subprocess
    f=H+'/arms25.npz';d=np.load(f);o={}
    for n in('UpperArm','LowerArm'):
        P,U,N=d[n+'_P'],d[n+'_UV'],d[n+'_N'].mean(1);o[n]=(P,U,N)
    return o
def tris(P,UV,N,cap):
    M=np.full((N,N,3),np.nan);px=np.zeros((N,N))
    for i in np.argsort(-cap):   # joint ends first, outside last
        p,t=P[i],UV[i]*N-.5;a=np.floor(t.min(0)).astype(int)-1;b=np.ceil(t.max(0)).astype(int)+1;X,Y=np.meshgrid(np.arange(a[0],b[0]+1),np.arange(a[1],b[1]+1));e1,e2=t[1]-t[0],t[2]-t[0];d=e1[0]*e2[1]-e1[1]*e2[0]
        if abs(d)<1e-9:continue
        q0,q1=X-t[0,0],Y-t[0,1];u=(q0*e2[1]-q1*e2[0])/d;v=(q1*e1[0]-q0*e1[1])/d;m=(u>=-.02)&(v>=-.02)&(u+v<=1.02)&(Y>=0)&(Y<N);y,x=Y[m],X[m]%N;M[y,x]=p[0]+u[m][:,None]*(p[1]-p[0])+v[m][:,None]*(p[2]-p[0]);px[y,x]=np.sqrt(abs(d)/max(np.linalg.norm(np.cross(p[1]-p[0],p[2]-p[0])),1e-9))
    return M,px
def inside(C,T):   # share of the full turn the other piece makes round each point (winding number): near 1 = buried in it
    w=np.zeros(len(C))
    for i,c in enumerate(C):
        a,b,d=(T[:,j]-c for j in range(3));A,B,D=(np.linalg.norm(q,axis=1) for q in(a,b,d));w[i]=2*np.arctan2(np.einsum('ij,ij->i',a,np.cross(b,d)),A*B*D+(a*b).sum(1)*D+(b*d).sum(1)*A+(d*a).sum(1)*B).sum()/(4*np.pi)
    return abs(w)>.5
def bake(k,name,P,UV,Nn,N,xc,rad,other):
    cap=inside(P.mean(1),other);print(k,name,'buried triangles',int(cap.sum()),'of',len(P));M,px=tris(P,UV,N,cap.astype(float)+1e-6*np.arange(len(P)))
    w=~np.isnan(M[...,0]);B=M[w].copy()
    if name=='LowerArm':B[:,2]=np.minimum(B[:,2],4.35)   # the top of the forearm is buried in the upper arm: plain material there, no shoulder edge (25 Dec: a fresh viewer took that blotch for raw flesh)
    res=paint.look(k,B,'Arm',xc,0,rad);A={}
    i=distance_transform_edt(~w,return_distances=False,return_indices=True)
    for c,v in zip('cagrmh',res):
        z=np.zeros((N,N,v.shape[1] if v.ndim>1 else 1));z[w]=v.reshape(len(v),-1);A[c]=z[i[0],i[1]]
    if name=='LowerArm':A['a'][:]=1          # the own skin only shows at the shoulder
    else:                                    # one clean edge: no loose crumbs above it, no holes below it (the picture repeats sideways)
        a=A['a'][...,0]>.5
        for want in(True,False):
            l,n=label(np.hstack([a==want]*3));l=l[:,N:2*N];keep=np.argmax(np.bincount(l[l>0]));bad=(a==want)&(l!=keep);bad=binary_dilation(bad,iterations=7)&((a==want)&(l!=keep)|~((a==want)&(l==keep)))if want else bad
            if want:
                j=distance_transform_edt(bad|(a==want),return_distances=False,return_indices=True)
                for c in A:A[c][bad]=A[c][j[0],j[1]][bad]
                A['a'][bad]=0;a=A['a'][...,0]>.5
            else:A['a'][bad]=1
    s=px[i[0],i[1]];hh=A['h'][...,0]*.016;gx=(np.roll(hh,-1,1)-np.roll(hh,1,1))/2;n=np.stack([-gx*s,-np.gradient(hh,axis=0)*s,np.ones((N,N))],-1);n[...,:2]=np.clip(n[...,:2],-1.5,1.5);MM=M[i[0],i[1]];jump=np.maximum(np.linalg.norm(MM-np.roll(MM,1,1),axis=-1),np.linalg.norm(MM-np.roll(MM,1,0),axis=-1))>.06;n[binary_dilation(jump,iterations=3)]=[0,0,1];n/=np.linalg.norm(n,axis=-1,keepdims=True)
    c=np.clip(A['c'],0,1);c=np.where(c<=.0031308,c*12.92,1.055*np.maximum(c,1e-9)**(1/2.4)-.055);os.makedirs(f'{OUT}/{k}',exist_ok=True)
    sv=lambda a,f:Image.fromarray((np.clip(a,0,1)[::-1]*255+.5).astype('u1').squeeze()).save(f'{OUT}/{k}/{name}_{f}.png')
    sv(np.concatenate([c,A['a']],-1),'color');sv(n*.5+.5,'normal');sv(A['r'],'rough')
    if A['m'].max()>.05:sv(A['m'],'metal')
    sv(A['g'],'glow')
if __name__=='__main__':
    import shutil
    k=sys.argv[1];N=int(sys.argv[2]) if len(sys.argv)>2 else 1024;L=layout()
    for n,xc in(('UpperArm',2.15),('LowerArm',2.03)):bake(k,n,*L[n],N,xc,.85,L['LowerArm' if n=='UpperArm' else 'UpperArm'][0])
    # hands, feet, small-size arms: the game's OWN stock parts (BodyStagesR15.GS0). stock_real_uv.npz = their print layout, measured in Studio (25 Dec): every limb has a whole sheet, left and right differ.
    # P_ = right, N_ = left. No thin cracks here, only the glow / frost / stone.
    own=np.load(H+'/stock_real_uv.npz');paint.H=H;ln=paint.lines;paint.lines=lambda k_,sd,lb,Q,r:np.full(len(Q),9.) if r==.5501 else ln(k_,sd,lb,Q,r)
    yy,xx=np.mgrid[:N,:N]/110.;wall=np.clip(paint.look(k,np.stack([20+xx,-20-.3*yy,20+yy],-1).reshape(-1,3),'Leg',0,0,1)[0].reshape(N,N,3),0,1);wall=(np.where(wall<=.0031308,wall*12.92,1.055*np.maximum(wall,1e-9)**(1/2.4)-.055)*255+.5).astype('u1')
    for a,side in(('P_','Right'),('N_','Left')):
        for sheet,parts,l in(('Arm',('UpperArm','LowerArm','Hand'),'Arm'),('Foot',('Foot',),'Leg')):
            nm='Stock'+side+sheet;paint.bake(k,nm,[(own[a+n+'_P']*1.36,own[a+n+'_UV'],l,(1.94 if l=='Arm' else .59),.03,.5501) for n in parts],N*2,None)
            u=Image.new('1',(N,N));dr=ImageDraw.Draw(u)
            for n in parts:
                for m in own[a+n+'_UV']*N:dr.polygon([(float(x),float(N-y)) for x,y in m],fill=1)
            free=~binary_dilation(np.asarray(u),iterations=3)   # nobody sees these places in the game, previews do: plain material, empty maps (left-over smears looked like blades and figures to a viewer)
            for t in('color','normal','rough','metal','glow'):
                f=f'{OUT}/{k}/{nm}_{t}.png'
                if not os.path.exists(f):continue
                im=Image.open(f);A=np.asarray(Image.merge(im.mode,[c.resize((N,N),Image.BOX) for c in im.split()])).copy()
                if t=='color':z=free|(A[...,3]<128)&(distance_transform_edt(A[...,3]<128)>5);A[...,:3][z]=wall[z]
                else:A[free]=(128,128,255) if t=='normal' else 0 if t!='rough' else np.median(A[~free],axis=0).astype('u1')
                Image.fromarray(A).save(f)
