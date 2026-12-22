"""sizes for the Legendary back pieces, measured from the Gemini tracing pictures -> <look>/build_spec.json (unit = ring outer radius). python trace.py"""
import numpy as np,json
from PIL import Image
from scipy import ndimage as ni, optimize as op
def mask(im):
    a=np.asarray(im.convert('RGB')).astype(int); m=~((a[...,0]>170)&(a[...,2]>170)&(a[...,1]<90)); m=ni.binary_opening(m,iterations=1); return a,m
def comps(m,n=400):
    l,k=ni.label(m); return [(l==i) for i in range(1,k+1) if (l==i).sum()>n]
def ring(m):
    """circle fit: outermost points and hole edge of the ring drawn alone"""
    f=ni.binary_fill_holes(m); ys,xs=np.nonzero(m); x0,x1,y0=xs.min(),xs.max(),ys.min(); cx=(x0+x1)/2; R=(x1-x0+1)/2; cy=y0+R
    H=[];O=[]
    for d in range(-120,121,4):
        t=np.radians(d); r=np.arange(5,R*1.15,.5); X=np.round(cx+r*np.sin(t)).astype(int); Y=np.round(cy-r*np.cos(t)).astype(int); q=m[Y.clip(0,m.shape[0]-1),X.clip(0,m.shape[1]-1)]; w=np.nonzero(q)[0]
        if len(w): H.append(r[w[0]]); O.append(r[w[-1]])
    gap=[d for d in range(90,181) for t in[np.radians(d)] if not m[int(cy-.80*R*np.cos(t)),int(cx+.80*R*np.sin(t))]]
    e=[]
    for k in(.65,.80,.95):
        g=[d for d in np.arange(110,180,.5) for t in[np.radians(d)] if not m[int(cy-k*R*np.cos(t)),int(cx+k*R*np.sin(t))]]; e.append((k,float(min(g)) if g else None))
    return dict(cx=float(cx),cy=float(cy),R=float(R),hole=float(np.median(H)/R),outer_spread=float(np.std(O)/R),end_angle=e)
def rows(m,R):
    ys,xs=np.nonzero(m); out=[]
    for y in range(ys.min(),ys.max()+1):
        q=np.nonzero(m[y])[0]; out.append((float((y-ys.min())/R),float((q.max()-q.min()+1)/2/R)))
    return out
def simp(p,e):
    if len(p)<3: return p
    a,b=np.array(p[0]),np.array(p[-1]); d=b-a; q=np.array(p)-a; h=np.abs(d[0]*q[:,1]-d[1]*q[:,0])/max(1e-9,np.hypot(*d)); i=int(h.argmax())
    return simp(p[:i+1],e)[:-1]+simp(p[i:],e) if h[i]>e else [p[0],p[-1]]
def bands(a,g,ang):
    """brightness along the radius: where rim, web and lip change"""
    v=[]
    for k in np.linspace(g['hole']-.03,1.02,60):
        s=[a[int(g['cy']-k*g['R']*np.cos(np.radians(d))),int(g['cx']+k*g['R']*np.sin(np.radians(d)))].mean() for d in ang]; v.append((round(float(k),3),round(float(np.mean(s)))))
    return v
for w in(('forged','gemstone') if __name__=='__main__' else ()):
    A=Image.open(f'{w}/trace_whole.png'); B=Image.open(f'{w}/trace_parts.png'); a,m=mask(B); C=sorted(comps(m),key=lambda c:np.nonzero(c)[1].min()); S={}
    print(w,'parts',[(int(np.nonzero(c)[1].min()),int(np.nonzero(c)[0].min()),int(np.nonzero(c)[1].max()),int(np.nonzero(c)[0].max())) for c in C])
    if w=='forged': r,hf,hs=C[0],C[1],C[2]
    else:
        C=sorted(C,key=lambda c:np.nonzero(c)[0].min()); r=C[0]; gf,gs=sorted(C[1:3],key=lambda c:np.nonzero(c)[1].min())
    g=ring(r); print(' ring',{k:(round(v,3) if isinstance(v,float) else v) for k,v in g.items()}); print(' profile',bands(a,g,list(range(-75,-20,3))+list(range(20,75,3))))
    S['ring']=g
    if w=='forged':
        S['hammer_front']=simp(rows(hf,g['R']),.012); S['hammer_side']=simp(rows(hs,g['R']),.012); print(' hammer front',[(round(x,3),round(y,3)) for x,y in S['hammer_front']]); print(' hammer side',[(round(x,3),round(y,3)) for x,y in S['hammer_side']])
    else:
        L=np.ptp(np.nonzero(gf)[0]); S['gem_front']=simp(rows(gf,L),.008); ys,xs=np.nonzero(gs); S['gem_side']=[(float((y-ys.min())/L),float((np.nonzero(gs[y])[0].min()-xs.min())/L),float((np.nonzero(gs[y])[0].max()-xs.min())/L)) for y in range(ys.min(),ys.max()+1,8)]
        print(' gem front',[(round(x,3),round(y,3)) for x,y in S['gem_front']]); print(' gem side',[tuple(round(q,2) for q in t) for t in S['gem_side']])
    a2,m2=mask(A); ys,xs=np.nonzero(m2); S['whole_box']=[int(xs.min()),int(ys.min()),int(xs.max()),int(ys.max())]; print(' whole',A.size,S['whole_box'])
    json.dump(S,open(f'{w}/build_spec.json','w'),indent=1)
