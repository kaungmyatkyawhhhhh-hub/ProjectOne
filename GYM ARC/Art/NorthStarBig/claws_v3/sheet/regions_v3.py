# claws v3: side-view colour regions from the Gemini sheet -> regions_v3.json (pixel coords, y down)
import numpy as np, cv2, json
from PIL import Image
from shapely.geometry import Polygon, MultiPolygon, LineString
from shapely.ops import unary_union
im=np.asarray(Image.open("sheet_gemini.png").convert("RGB")).astype(int)
r,g,b=im[...,0],im[...,1],im[...,2]
fg=~((r>170)&(b>170)&(g<130))
side=np.zeros_like(fg); side[50:510,30:1160]=fg[50:510,30:1160]; side[395:450,60:200]=False
side=cv2.morphologyEx(side.astype(np.uint8)*255,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))>0
hsv=cv2.cvtColor(im.astype(np.uint8),cv2.COLOR_RGB2HSV).astype(int)
H,S=hsv[...,0],hsv[...,1]
gold=side&(H>=12)&(H<=35)&(S>60)
n,lab,st,_=cv2.connectedComponentsWithStats(gold.astype(np.uint8))
big=1+np.argmax(st[1:,4])
yy,xx=np.mgrid[0:im.shape[0],0:im.shape[1]]
headm=(lab==big)|(side&(xx>745))
headm=cv2.morphologyEx(headm.astype(np.uint8)*255,cv2.MORPH_CLOSE,np.ones((9,9),np.uint8))>0
rings=np.isin(lab,[i for i in range(1,n) if i!=big and st[i,4]>300])
spine=side&~headm&(xx<760)
spine=spine|rings  # the bar runs under the rings
def polys(mask,eps):
    m=mask.astype(np.uint8)*255
    cs,_=cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)
    out=[]
    for c in cs:
        if cv2.contourArea(c)<200: continue
        p=cv2.approxPolyDP(c,eps,True)[:,0,:]
        P=Polygon(p).buffer(0)
        if P.geom_type=="MultiPolygon": P=max(P.geoms,key=lambda q:q.area)
        out.append(P)
    return out
head=polys(headm,1.6)[0]
mount=head.intersection(Polygon([(600,0),(800,0),(800,212),(600,212)])).buffer(0)
blade=head.difference(mount).buffer(0)
if blade.geom_type=="MultiPolygon": blade=max(blade.geoms,key=lambda q:q.area)
if mount.geom_type=="MultiPolygon": mount=max(mount.geoms,key=lambda q:q.area)
spineP=polys(spine,1.6); spineP=max(spineP,key=lambda q:q.area)
ringP=polys(rings,1.0)
# blade edges: walk the dense outline; the mount cut (x <= 802) splits it, the tip (max y) splits outer from inner
L=blade.exterior
D=np.array([L.interpolate(t,normalized=True).coords[0] for t in np.linspace(0,1,1600,endpoint=False)])
tipI=int(np.argmax(D[:,1])); tip=D[tipI]
cut=np.where(D[:,0]<=802)[0]
topI=int(cut[np.argmin(D[cut,1])]); botI=int(cut[np.argmax(D[cut,1])])
def walk(a,b,avoid):
    n=len(D); f=[(a+k)%n for k in range((b-a)%n+1)]
    if avoid in f: f=[(a-k)%n for k in range((a-b)%n+1)]
    return D[f]
outer=walk(topI,tipI,botI)   # mount top -> tip (convex back edge)
inner=walk(botI,tipI,topI)   # mount bottom -> tip (concave cutting edge)
C=np.array([0.0,0.0]); cx=cy=0.0
def stripe(edge,inset,width,frac,shrink):
    # offset the edge polyline INTO the blade by inset px (shapely offset side picked by which stays inside)
    n=len(edge); m=max(3,int(n*frac)); e=LineString(edge[2:m]).simplify(0.8)
    best=None
    for side in ("left","right"):
        o=e.parallel_offset(abs(inset),side)
        if o.is_empty: continue
        g=o.buffer(width/2,cap_style=2).intersection(blade.buffer(-1.0)).buffer(0)
        if best is None or g.area>best.area: best=g
    return best
core=stripe(inner,6,7,0.82,1)    # inner edge: away from the arc centre = into the blade
rim=stripe(outer,4,4,0.96,1)     # outer edge: toward the arc centre = into the blade
def big1(g):
    if g.geom_type=="MultiPolygon": return max(g.geoms,key=lambda q:q.area)
    return g
core,rim=big1(core),big1(rim)
def ring(P): return [list(map(float,c)) for c in P.exterior.coords[:-1]]
out={"spine":ring(spineP.simplify(7.0)),"rings":[ring(p.minimum_rotated_rectangle) for p in ringP],"mount":ring(mount.simplify(3.0)),
     "blade":ring(blade.simplify(1.8)),"core":ring(core.simplify(1.6)),"rim":ring(rim.simplify(2.0)),
     "tip":list(map(float,tip)),"inner":inner[::8].tolist(),"outer":outer[::8].tolist()}
json.dump(out,open("regions_v3.json","w"))
for k,v in out.items():
    if isinstance(v,list) and v and isinstance(v[0],list) and isinstance(v[0][0],float): print(k,len(v))
print("rings",[len(x) for x in out["rings"]],"tip",tip)
vis=np.zeros(im.shape,np.uint8)
def fill(poly,col):
    cv2.fillPoly(vis,[np.array(poly,np.int32)],col)
fill(out["spine"],(140,20,40))
for rr in out["rings"]: fill(rr,(200,150,40))
fill(out["mount"],(110,75,20)); fill(out["blade"],(255,212,90)); fill(out["rim"],(176,122,16)); fill(out["core"],(255,255,255))
Image.fromarray(vis).save("regions_v3.png")
