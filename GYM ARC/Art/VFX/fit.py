"""fits the assembly to trace_whole.png and adds it to build_spec.json. python fit.py"""
import json,numpy as np
from PIL import Image,ImageDraw
from scipy import optimize as op, ndimage as ni
from trace import mask,comps
def iou(a,b): return (a&b).sum()/(a|b).sum()
S=json.load(open('forged/build_spec.json')); im=Image.open('forged/trace_whole.png'); a,m=mask(im); m=max(comps(m),key=lambda c:c.sum()); H,W=m.shape
hf=np.array(S['hammer_front'])
def poly(p,sh,sw,L):   # hammer outline in ring units: head keeps its shape (scale sh), handle width sw, total length L
    o=[]
    for y,h in hf:
        if y<=.531: o.append((y*sh,h*sh if h>.2 else h*sw))
        else: o.append((.531*sh+(y-.531)*(L-.531*sh)/(2.466-.531),h*sw))
    return o
def draw(v,only=None):
    cx,cy,R,th,top,sh,sw,L,zc,ea=v; I=Image.new('1',(W,H)); d=ImageDraw.Draw(I)
    for s in(-1,1):
        ax=np.array([-s*np.sin(th),np.cos(th)]); n=np.array([np.cos(th),s*np.sin(th)]); c=np.array([cx,cy+zc*R])
        o=poly(None,sh,sw,L); q=[c+ax*(y-top)*R+n*h*R for y,h in o]+[c+ax*(y-top)*R-n*h*R for y,h in o[::-1]]; d.polygon([tuple(x) for x in q],fill=1)
    J=Image.new('1',(W,H)); e=ImageDraw.Draw(J); t=np.linspace(-ea,ea,120); ho=S['ring']['hole']
    e.polygon([(cx+R*np.sin(x),cy-R*np.cos(x)) for x in t]+[(cx+ho*R*np.sin(x),cy-ho*R*np.cos(x)) for x in t[::-1]],fill=1)
    return np.array(I)|np.array(J)
x0=[326,388,197,.76,1.55,.95,1.2,3.15,0,2.86]
f=lambda v:-iou(draw(v),m)
b=op.minimize(f,x0,method='Nelder-Mead',options=dict(maxiter=1500,initial_simplex=[x0]+[[x+(d if i==j else 0) for j,x in enumerate(x0)] for i,d in enumerate((4,4,4,.05,.1,.08,.15,.12,.05,.06))]))
v=b.x; S['assembly']=dict(zip('cx cy R angle top head_scale handle_scale length cross_z end_angle'.split(),map(float,v))); print('forged IoU',round(-b.fun,3),{k:round(q,3) for k,q in S['assembly'].items()}); json.dump(S,open('forged/build_spec.json','w'),indent=1)
Image.fromarray((np.dstack([m,draw(v),m&draw(v)])*255).astype('uint8')).save('forged/fit.png')
# GEMSTONE: ring circle from the lower rim, gems from their own violet pixels, bezel = silver round them
S=json.load(open('gemstone/build_spec.json')); a,m=mask(Image.open('gemstone/trace_whole.png')); m=max(comps(m),key=lambda c:c.sum()); H,W=m.shape
ys,xs=np.nonzero(m); lo=[(np.nonzero(m[y])[0].min(),np.nonzero(m[y])[0].max(),y) for y in range(380,560,4)]
P=np.array([(l,y) for l,_,y in lo]+[(r,y) for _,r,y in lo],float); r=op.least_squares(lambda p:np.hypot(P[:,0]-p[0],P[:,1]-p[1])-p[2],[312,375,205],loss='soft_l1').x; cx,cy,R=r
hole=[next(k for k in np.arange(20,R,.5) if m[int(cy-k*np.cos(t)),int(cx+k*np.sin(t))])/R for t in np.radians(np.arange(-120,121,6))]
S['whole']=dict(cx=cx,cy=cy,R=R,hole=float(np.median(hole)),gap=float((lambda q:(q.max()-q.min()+1)/2/R)(np.nonzero(~m[int(cy+.8*R),int(cx-.3*R):int(cx+.3*R)])[0])))
vio=(a[...,2]-a[...,1]>28)&(a[...,2]>60)&m; vio&=(a[...,2]-a[...,0]>8)&ni.binary_erosion(m,iterations=3); vio=ni.binary_opening(vio,iterations=1); vio=ni.binary_closing(vio,iterations=4); vio=ni.binary_fill_holes(vio); vio=ni.binary_opening(vio,iterations=3); G=[]
gf=np.array(S['gem_front'])
for c in comps(vio,1500):
    y,x=np.nonzero(c); X,Y=(x-cx)/R,(cy-y)/R; ang=np.arctan2(X.mean(),Y.mean())
    def pear(v):
        r0,an,L,wd,tw=v; u=np.array([np.sin(an),np.cos(an)]); w_=an+tw; u2=np.array([np.sin(w_),np.cos(w_)]); n=np.array([u2[1],-u2[0]]); I=Image.new('1',(W,H)); o=[(1-t,h) for t,h in gf]
        q=[u*r0+u2*(t-.5)*L+n*h*L*wd for t,h in o]+[u*r0+u2*(t-.5)*L-n*h*L*wd for t,h in o[::-1]]; ImageDraw.Draw(I).polygon([(cx+p[0]*R,cy-p[1]*R) for p in q],fill=1); return np.array(I)
    x0=[np.hypot(X.mean(),Y.mean()),ang,.62,1.,0]; b=op.minimize(lambda v:-iou(pear(v),c),x0,method='Nelder-Mead',options=dict(initial_simplex=[x0]+[[q+(d if i==j else 0) for j,q in enumerate(x0)] for i,d in enumerate((.05,.05,.08,.1,.1))]))
    G.append(dict(zip('r angle length width twist'.split(),map(float,b.x)))); print('gem IoU',round(-b.fun,3),{k:round(q,3) for k,q in G[-1].items()})
S['gems']=sorted(G,key=lambda g:g['angle']); print({k:round(q,3) for k,q in S['whole'].items()})
json.dump(S,open('gemstone/build_spec.json','w'),indent=1)
