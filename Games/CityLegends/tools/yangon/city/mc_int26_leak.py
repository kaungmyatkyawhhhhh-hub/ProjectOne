# Blender: blender -b --factory-startup --python mc_int26_leak.py -- <scene.json>
# rays from eye points inside the Melia lobby; a ray that meets no front face before it leaves the hall is a hole
# (west and floor counts are the real entrance and street glass, which are not in this file)
import json,math,sys,collections
from mathutils import Vector
from mathutils.bvhtree import BVHTree
S=json.load(open(sys.argv[sys.argv.index("--")+1]))
V,F,G=[],[],[]
for g,t,_,_ in S["items"]:
    if sum(p[2] for p in t)/3<=27640: continue
    i=len(V); V+= [Vector(p) for p in t]; F.append((i,i+1,i+2)); G.append(g)
xs=[v.x for v in V]; ys=[v.y for v in V]; zs=[v.z for v in V]
print("LEAK box",[round(v,1) for v in (min(xs),max(xs),min(ys),max(ys),min(zs),max(zs))],len(F))
T=BVHTree.FromPolygons(V,F)
eyes=[(34700,49,27800),(34740,49,27760),(34764,49,27745),(34764,49,27770),(34764,49,27800),(34740,49,27735),(34772,50,27757),(34715,49,27750),(34725,49,27825)]
hits=collections.Counter(); sides=collections.Counter(); tot=0
N=60000; ga=math.pi*(3-math.sqrt(5))
for e in eyes:
    for k in range(N):
        y=1-2*(k+.5)/N; r=math.sqrt(1-y*y); d=Vector((math.cos(ga*k)*r,y,math.sin(ga*k)*r))
        o=Vector(e); tot+=1; back=None
        for _ in range(12):
            loc,n,i,dist=T.ray_cast(o,d)
            if loc is None:
                # last back face crossed, or the point 60 studs out
                lo,hi=(34668.8,43.0,27685.5),(34799.0,74.7,27837.7)
                t=min(((hi[a] if d[a]>0 else lo[a])-e[a])/d[a] for a in range(3) if abs(d[a])>1e-6)
                a=min(range(3),key=lambda a:((hi[a] if d[a]>0 else lo[a])-e[a])/d[a] if abs(d[a])>1e-6 else 1e9)
                p=Vector(e)+d*t
                side=("east" if d.x>0 else "west") if a==0 else ("ceiling" if d.y>0 else "floor") if a==1 else ("south" if d.z>0 else "north")
                sides[side]+=1
                hits[(side,round(p.x/2)*2,round(p.y/4)*4,round(p.z/2)*2)]+=1; break
            if n.dot(d)<0: break
            back=loc; o=loc+d*0.002
print("LEAK rays",tot,"escaped",sum(hits.values()))
print("LEAK",dict(sides))
for sd in ("east","south","north","ceiling","floor","west"):
    print("LEAK",sd,[(k[1:],v) for k,v in hits.most_common() if k[0]==sd][:14])
