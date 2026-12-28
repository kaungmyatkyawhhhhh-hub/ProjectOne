"""quick look: shaded triangles with numba. scene = {name:(P[n,3,3],N[n,3,3],rgb,alpha,rough,metal)}"""
import numpy as np, numba as nb
from PIL import Image
@nb.njit(cache=True)
def zb(S,W,H,zbuf,idb,uu,vv,tid,mode,own):
    for t in range(len(S)):
        x0,y0,z0=S[t,0]; x1,y1,z1=S[t,1]; x2,y2,z2=S[t,2]
        if z0<=0.02 or z1<=0.02 or z2<=0.02: continue
        A=(x1-x0)*(y2-y0)-(x2-x0)*(y1-y0)
        if A==0: continue
        if mode==1 and A>0: continue
        a=max(0,int(np.floor(min(x0,x1,x2)))); b=min(W-1,int(np.ceil(max(x0,x1,x2)))); c=max(0,int(np.floor(min(y0,y1,y2)))); d=min(H-1,int(np.ceil(max(y0,y1,y2))))
        i0,i1,i2=1/z0,1/z1,1/z2
        for y in range(c,d+1):
            for x in range(a,b+1):
                w1=((x-x0)*(y2-y0)-(x2-x0)*(y-y0))/A; w2=((x1-x0)*(y-y0)-(x-x0)*(y1-y0))/A; w0=1-w1-w2
                if w0<-1e-9 or w1<-1e-9 or w2<-1e-9: continue
                iz=w0*i0+w1*i1+w2*i2
                if iz>zbuf[y,x]*(1+1e-7): zbuf[y,x]=iz; idb[y,x]=tid[t]; uu[y,x]=w1*i1/iz; vv[y,x]=w2*i2/iz
def look(eye,at,up=(0,0,1)):
    e,a=np.array(eye,float),np.array(at,float); f=a-e; f/=np.linalg.norm(f); r=np.cross(f,up); r/=np.linalg.norm(r); return e,np.stack([r,np.cross(r,f),f])
def env(d,rough):
    z=d[:,2]; sky=np.clip(.5+z*1.2,0,1)[:,None]*np.array([.75,.82,.95])+np.clip(-z*3,0,1)[:,None]*np.array([-.2,-.22,-.25]); 
    s=.02+.3*rough; h=1/(1+np.exp(-(z-.02)/s))[:,None]; g=np.array([.16,.15,.14]); c=g*(1-h)+h*(np.array([.95,.95,.95])*(1-np.clip(z,0,1)[:,None])+np.array([.42,.5,.62])*np.clip(z,0,1)[:,None])
    c=c+np.exp(-((z-.75)/ (.12+rough*.4))**2)[:,None]*.5*(np.abs(d[:,0])<.7)[:,None]; return c
def render(scene,eye,at,fov=30,size=(1280,853),ss=2,path=None,cull=True,bg=(.55,.57,.6),shift=(0,0),cam=None,crop=None):
    W,H=size[0]*ss,size[1]*ss
    if cam is None: e,R=look(eye,at); f=W/2/np.tan(np.radians(fov)/2); ox,oy=W/2+shift[0]*W,H/2+shift[1]*H
    else:
        import cv2
        q,c=cam; R=cv2.Rodrigues(np.array(q[:3]))[0]; e=-R.T@np.array(q[3:6]); R=R*np.array([1,-1,1])[:,None]; f=np.exp(q[6])*ss; ox,oy=c[0]*ss,c[1]*ss
        if crop: k=1280/crop[2]; f*=k; ox=(c[0]-crop[0])*k*ss; oy=(c[1]-crop[1])*k*ss  # crop: x0,y0,width in photo pixels
    names=list(scene); T=[]; N=[]; M=[]
    for i,k in enumerate(names): T.append(scene[k][0]); N.append(scene[k][1]); M.append(np.full(len(T[-1]),i))
    T=np.concatenate(T).astype(float); N=np.concatenate(N).astype(float); M=np.concatenate(M)
    C=(T-e)@R.T; S=np.empty_like(C); z=C[:,:,2]; zz=np.where(np.abs(z)<1e-6,1e-6,z); S[:,:,0]=ox+f*C[:,:,0]/zz; S[:,:,1]=oy-f*C[:,:,1]/zz; S[:,:,2]=z
    al=np.array([scene[k][3] for k in names]); col=np.array([[ (c/255)**2.2 for c in scene[k][2]] for k in names]); ro=np.array([scene[k][4] for k in names]); me=np.array([scene[k][5] for k in names])
    img=np.tile(np.array(bg)**2.2,(H*W,1)); yy,xx=np.mgrid[0:H,0:W]; zprev=None
    def layer(sel,zmin=None):
        zb0=np.zeros((H,W)); 
        idb=np.full((H,W),-1); u=np.zeros((H,W)); v=np.zeros((H,W)); 
        zb(S[sel],W,H,zb0,idb,u,v,np.flatnonzero(sel),1 if cull else 0,0); return zb0.ravel(),idb.ravel(),u.ravel(),v.ravel()
    def shade(idb,u,v):
        k=np.flatnonzero(idb>=0); t=idb[k]; w=np.stack([1-u[k]-v[k],u[k],v[k]],1)
        n=(N[t]*w[:,:,None]).sum(1); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); p=(T[t]*w[:,:,None]).sum(1); V=e-p; V/=np.linalg.norm(V,axis=1,keepdims=True)
        nv=(n*V).sum(1,keepdims=True); 
        if not cull: n=np.where(nv<0,-n,n); nv=np.abs(nv)
        r=2*nv*n-V; m=M[t]; F=.04+.96*(1-np.clip(nv,0,1))**5; ds=np.clip(.55+.45*n[:,2:3],0,1)*.8+np.clip((n@np.array([-.4,-.5,.75]))[:,None],0,1)*.35
        mm=me[m][:,None]; c=(1-mm)*(col[m]*ds+env(r,0.0)*F*(1-ro[m])[:,None]**2)+mm*col[m]*env(r,.3); return k,c,F[:,0],m
    z0,i0,u,v=layer(al[M]>=1); k,c,_,_=shade(i0,u,v); img[k]=c
    if (al<1).any():
        z1,i1,u,v=layer(al[M]<1); 
        ok=(i1>=0)&(z1>z0); i1[~ok]=-1; k,c,F,m=shade(i1,u,v); a=np.clip(al[m]+F,0,1)[:,None]; tint=col[m]; img[k]=img[k]*(1-a)*(.35+.65*np.clip(tint*4,0,1))+c*np.maximum(a,.3)
    im=(np.clip(img,0,1)**(1/2.2)*255).astype(np.uint8).reshape(H,W,3); im=Image.fromarray(im).resize(size,Image.LANCZOS)
    if path: im.save(path,quality=92)
    return im
