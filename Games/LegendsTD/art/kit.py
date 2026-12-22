# Ranch pieces for the plains map. Uses the drawing tools of silbon.py. Blender (x,y,z) = Roblox (-X, Z up, Y). GAME=kit blender -b -P kit.py -- outdir
import os,sys
src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"silbon.py"),encoding="utf-8").read()
exec(src[:src.index("# LEGS:")]); a=src.index("def onemat():"); exec(src[a:src.index('if "GAME" in os.environ')])
for k,c in dict(grass=(196,164,78),grass2=(176,150,66),grass3=(214,184,96),edge=(158,136,60),bush=(96,128,58),bush2=(76,108,54),iron=(58,54,66),road=(176,112,78),road2=(150,92,66),road3=(112,68,54),trunk=(146,106,74),trunk2=(112,78,56),leaf=(92,150,62),leaf2=(66,120,58),wood=(150,102,66),wood2=(112,72,48),wall=(250,240,220),wall2=(70,140,190),tile=(206,92,58),tile2=(170,68,46),rock=(196,120,92),rock2=(158,92,84),moss=(120,140,70),stone=(170,158,150),hay=(236,190,84),hay2=(202,150,60),glass=(255,214,120)).items(): M[k]=mat(k,c)
def box(c,s,m,rot=0,bev=.08):
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1)
    for v in bm.verts: v.co=V((v.co.x*s[0],v.co.y*s[1],v.co.z*s[2]))
    if bev: bmesh.ops.bevel(bm,geom=list(bm.edges),offset=min(bev,min(s)*.3),segments=1,affect="EDGES")
    o=obj("b",bm,[m],False); o.data.transform(__import__("mathutils").Matrix.Rotation(rot,4,"Z")); o.data.transform(__import__("mathutils").Matrix.Translation(c)); return o
# ROAD like TDS: sunk 1.2 into the ground with a rounded lip. Ground is one sheet with the road cut out
P=[(-150,22),(-55,22),(-55,-34),(-4,-34),(-4,26),(46,26),(46,-18),(84,-18)]
line=[V((*P[0],0))]
for i in range(1,len(P)-1):
    p=V((*P[i],0)); a=(V((*P[i-1],0))-p).normalized(); b=(V((*P[i+1],0))-p).normalized(); R=9; c=p+(a+b)*R
    line+=[c-b*R*math.cos(k/9*math.pi/2)-a*R*math.sin(k/9*math.pi/2) for k in range(10)]
line.append(V((*P[-1],0))); pts=[]
for a,b in zip(line,line[1:]):
    n=max(1,int((b-a).length/4)); pts+=[a.lerp(b,k/n) for k in range(n)]
pts.append(line[-1])
side=[]
for i in range(len(pts)):
    d=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized(); side.append(V((-d.y,d.x,0)))
def strip(n,cols,ms,pick):
    bm=bmesh.new(); prev=None
    for i,p in enumerate(pts):
        ring=[]
        for u,z in cols:
            q=p+side[i]*u; ring.append(bm.verts.new((-q.x,q.y,z+(.07*noise.noise(p*.35+V((u,0,0))) if abs(u)<5 else 0))))
        if prev:
            for k in range(len(cols)-1): bm.faces.new((prev[k],prev[k+1],ring[k+1],ring[k])).material_index=pick(k)
        prev=ring
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    if sum(f.normal.z*f.calc_area() for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    me=bpy.data.meshes.new(n); bm.to_mesh(me); bm.free()
    for m in ms: me.materials.append(M[m])
    for p in me.polygons: p.use_smooth=True
    o=bpy.data.objects.new(n,me); bpy.context.collection.objects.link(o)
strip("Road",[(-5.3,-1.15),(-3.4,-1.2),(-2.5,-1.34),(-1.6,-1.2),(1.6,-1.2),(2.5,-1.34),(3.4,-1.2),(5.3,-1.15)],["road","road2"],lambda k:1 if k in(1,2,4,5) else 0)
strip("BankL",[(5.2,-1.25),(5.7,-.9),(5.95,-.1),(6.3,.2),(6.8,.24),(7.4,0)],["road3","edge"],lambda k:0 if k<2 else 1)
strip("BankR",[(-7.4,0),(-6.8,.24),(-6.3,.2),(-5.95,-.1),(-5.7,-.9),(-5.2,-1.25)],["road3","edge"],lambda k:0 if k>2 else 1)
bm=bmesh.new(); hole=[p+s*7.4 for p,s in zip(pts,side)]+[p-s*7.4 for p,s in reversed(list(zip(pts,side)))]
def loop(ps):
    v=[bm.verts.new((-q[0],q[1],0)) for q in ps]; return [bm.edges.new((v[i],v[(i+1)%len(v)])) for i in range(len(v))]
G=600; E_=loop(hole)+loop([(-G,-G),(G,-G),(G,G),(-G,G)]); bmesh.ops.triangle_fill(bm,use_beauty=True,edges=E_)
for f in bm.faces:
    if f.normal.z<0: f.normal_flip()
me=bpy.data.meshes.new("Ground"); bm.to_mesh(me); bm.free(); me.materials.append(M["grass"]); o=bpy.data.objects.new("Ground",me); bpy.context.collection.objects.link(o)
print("GROUND area",sum(p.area for p in me.polygons),"of",4*G*G)
for n,m,sd in(("PatchA","grass2",1),("PatchB","grass3",9)):
    bm=bmesh.new(); bm.faces.new([bm.verts.new((math.cos(t/26*math.tau)*7*(1+.45*noise.noise(V((math.cos(t/26*math.tau)*1.3,math.sin(t/26*math.tau)*1.3,sd)))),math.sin(t/26*math.tau)*5*(1+.45*noise.noise(V((math.cos(t/26*math.tau)*1.3,math.sin(t/26*math.tau)*1.3,sd+4)))),.04)) for t in range(26)]); bmesh.ops.triangulate(bm,faces=bm.faces)
    me=bpy.data.meshes.new(n); bm.to_mesh(me); bm.free(); me.materials.append(M[m]); o=bpy.data.objects.new(n,me); bpy.context.collection.objects.link(o)
# SMALL THINGS that make a TDS map feel full
def tuft():
    r=[]
    for k in range(9):
        t=k*2.4; h=random.uniform(1.0,1.9); o_=V((math.cos(t),math.sin(t),0)); r.append(tube("b",[(*(o_*.18),.13),(*(o_*.32+V((0,0,h*.55))),.11),(*(o_*(.55+.3*h/2)+V((0,0,h))),.015)],["grass3" if k%3 else "hay"],5,.5))
    join("Tuft",r)
tuft()
join("Bush",[ball("b",c,(r,r,r*.86),"bush" if i%2 else "bush2",12) for i,(c,r) in enumerate([((0,0,1),1.5),((1.3,.3,.8),1.1),((-1.2,.4,.8),1.15),((.3,1.0,.7),1.0),((-.2,-.9,.7),1.0),((.4,.1,1.9),.95)])]+[ball("f",(math.cos(k*1.3)*1.35,math.sin(k*1.3)*1.2,1.1+.6*math.sin(k*2.1)),(.2,.2,.2),"band" if k%2 else "hay",7) for k in range(9)])
join("Lamp",[tube("p",[(0,0,-.3,.55),(0,0,.4,.42),(0,0,.7,.26),(0,0,8,.2),(0,0,8.4,.28)],["iron"],8),tube("a",[(0,0,8.1,.14),(.7,0,8.7,.13),(1.7,0,8.7,.12),(2,0,8.35,.1)],["iron"],7),tube("h",[(2,0,8.35,.15),(2,0,8.1,.75),(2,0,7.95,.8)],["iron"],6),box((2,0,6.55),(1.1,1.1,.22),"iron"),box((2,0,7.25),(.82,.82,1.3),"glass")]+[box((2+x*.45,y*.45,7.25),(.12,.12,1.4),"iron",0,0) for x in(-1,1) for y in(-1,1)])
join("Barrel",[tube("b",[(0,0,0,.95),(0,0,.8,1.15),(0,0,1.7,1.2),(0,0,2.6,1.12),(0,0,3.2,.92)],["wood","wood2"],14,1,0,0,lambda i,s:s%2)]+[tube("h",[(math.cos(t/14*math.tau)*r,math.sin(t/14*math.tau)*r,z,.09) for t in range(15)],["iron"],5) for z,r in((.7,1.15),(2.5,1.15))])
join("Crate",[box((0,0,1.4),(2.6,2.6,2.6),"wood")]+[box((x*1.2,y*1.2,1.4),(.45,.45,2.9),"wood2") for x in(-1,1) for y in(-1,1)]+[box((0,y*1.25,z),(2.6,.35,.42),"wood2") for y in(-1,1) for z in(.25,2.55)]+[box((x*1.25,0,z),(.35,2.6,.42),"wood2") for x in(-1,1) for z in(.25,2.55)])
w=[tube("l",[(x*2.6,y*2.6,0,.24),(x*.45,y*.45,22,.18)],["iron"],6) for x in(-1,1) for y in(-1,1)]+[tube("c",[(x0*(2.6-z*.098),y0*(2.6-z*.098),z,.11),(x1*(2.6-z*.098-.4),y1*(2.6-z*.098-.4),z+4.5,.11)],["iron"],4) for z in(1,6,11,16) for x0,y0,x1,y1 in((-1,-1,1,-1),(1,-1,1,1),(1,1,-1,1),(-1,1,-1,-1))]
join("PumpTower",w+[ball("g",(0,0,22.4),(.7,1.1,.7),"iron",10)]); 
bl=[ball("h",(0,-1.5,22.4),(.55,.4,.55),"band",10)]
for k in range(12):
    t=k/12*math.tau; d=V((math.cos(t),0,math.sin(t))); a=V((-math.sin(t),0,math.cos(t))); c=V((0,-1.5,22.4)); bm=bmesh.new()
    v=[bm.verts.new(c+d*r+a*w_+V((0,y,0))) for r,w_,y in((1,-.2,.1),(4.6,-.7,.3),(4.6,.7,-.3),(1,.2,-.1))]; f=bm.faces.new(v); x=bmesh.ops.extrude_face_region(bm,geom=[f]); [setattr(q,"co",q.co+V((0,.12,0))) for q in x["geom"] if isinstance(q,bmesh.types.BMVert)]; bl.append(obj("v",bm,["wall" if k%2 else "band"],False))
join("PumpWheel",bl)
# MORICHE PALM: straight trunk, round head of fan leaves
def palm():
    r=[tube("t",[(0,0,0,.95),(.1,0,1,.7),(.25,.1,8,.58),(.5,.1,15,.55),(.6,.1,20,.6),(.6,.1,21.5,.4)],["trunk","trunk2"],9,1,0,.1,lambda i,s:i%2)]
    for k in range(15):
        t=k*2.4; e=.95-1.5*(k/14); d=V((math.cos(t)*math.cos(e),math.sin(t)*math.cos(e),math.sin(e))); c=V((.6,.1,21)); q=c+d*3.6
        r.append(tube("s",[(*c,.12),(*q,.08)],["leaf2"],4,cap=False)); side=d.cross(V((0,0,1))); side=(side if side.length>.1 else V((1,0,0))).normalized(); n=side.cross(d).normalized(); bm=bmesh.new()
        for j in range(9):
            g=(j-4)*.33; f=d*math.cos(g)+side*math.sin(g); w=side*math.cos(g)-d*math.sin(g); L=4.2-.18*abs(j-4)
            a=bm.verts.new(q); b=bm.verts.new(q+f*L*.55+w*.42+n*.25); cc=bm.verts.new(q+f*L-V((0,0,1.0))); dd=bm.verts.new(q+f*L*.55-w*.42+n*.25); m=bm.verts.new(q+f*L*.55+n*-.05)
            for tri in((a,b,m),(b,cc,m),(cc,dd,m),(dd,a,m)): x=bm.faces.new(tri); x.material_index=j%2
        me=bpy.data.meshes.new("l"); bm.to_mesh(me); bm.free(); me.materials.append(M["leaf"]); me.materials.append(M["leaf2"]); o=bpy.data.objects.new("l",me); bpy.context.collection.objects.link(o); r.append(o)
    join("Palm",r)
palm()
join("Fence",[box((x,0,1.9),(.55,.55,4.2),"wood2",.1) for x in(-5,0)]+[tube("r",[(-5.6,-.25,z+.1,.2),(0,-.3,z-.12,.24),(5.2,-.25,z+.08,.2)],["wood"],7) for z in(1.5,3.1)])
def mesa():
    bm=bmesh.new(); N=26; prev=None
    for i,(r,z) in enumerate([(1.35,-.06),(1.12,.2),(.98,.32),(.93,.6),(.95,.64),(.86,.95),(.8,1.0),(.0,1.03)]):
        ring=[bm.verts.new((math.cos(s/N*math.tau)*r*70*(1+.3*noise.noise(V((math.cos(s/N*math.tau)*1.6,math.sin(s/N*math.tau)*1.6,3)))),math.sin(s/N*math.tau)*r*42*(1+.3*noise.noise(V((math.cos(s/N*math.tau)*1.6,math.sin(s/N*math.tau)*1.6,8)))),z*58)) for s in range(N)]
        if prev:
            for s in range(N): f=bm.faces.new((prev[s],prev[(s+1)%N],ring[(s+1)%N],ring[s])); f.material_index=[2,2,0,1,0,2,2][i-1]
        prev=ring
    bmesh.ops.remove_doubles(bm,verts=prev,dist=.5); obj("Mesa",bm,["rock","rock2","moss"],False)
mesa()
bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=2,radius=2)
for v in bm.verts: v.co=v.co*(1+.35*noise.noise(v.co*.6)); v.co.z=max(-.5,v.co.z*.75)
obj("Rock",bm,["stone"],False)
h=tube("h",[(-1.6,0,1.5,1.4),(-1.5,0,1.5,1.5),(1.5,0,1.5,1.5),(1.6,0,1.5,1.4)],["hay","hay2"],16,1,0,0,lambda i,s:s%2); join("Hay",[h]+[tube("k",[(x,math.cos(t/16*math.tau)*1.53,1.5+math.sin(t/16*math.tau)*1.53,.07) for t in range(17)],["wood2"],4) for x in(-.8,.8)])
# RANCH HOUSE: front looks to -Y
def house():
    r=[box((0,0,5),(24,14,10),"wall",0,.15),box((0,0,.9),(24.3,14.3,1.8),"wall2",0,.1),box((0,-7.05,3.4),(3.4,.4,6.8),"wood2"),box((0,-7.25,3.3),(2.7,.3,6.2),"wall2"),box((0,-9.5,.25),(25,6,.5),"wood")]
    for x in(-7.6,7.6): r+=[box((x,-7.05,5.4),(3.8,.4,3.8),"wood2"),box((x,-7.25,5.4),(3,.2,3),"glass"),box((x,-7.4,5.4),(.25,.2,3),"wood2"),box((x,-7.4,5.4),(3,.2,.25),"wood2"),box((x,-7.5,3.2),(4,.9,.7),"tile")]+[ball("f",(x-1.4+k*.95,-7.7,3.8),(.5,.4,.45),"band" if k%2 else "hay",8) for k in range(4)]
    for x in(-12,-4.5,4.5,12): r.append(box((x,-11.8,4),(.6,.6,8),"wood"))
    r.append(box((0,-11.8,8.1),(25.4,.8,.7),"wood2"))
    def slope(y0,z0,y1,z1,w):
        k=int(w/1.25)
        for i in range(k):
            x=-w/2+(i+.5)*w/k; r.append(tube("t",[(x,y0,z0,.68),(x,y0+(y1-y0)*.5,z0+(z1-z0)*.5,.62),(x,y1,z1,.66)],["tile","tile2"],6,.6,0,0,lambda a,s:i%2))
    slope(-12.8,8.4,-6.6,10.6,27); slope(-8,9.8,0,14.2,27); slope(8,9.8,0,14.2,27)
    r.append(tube("t",[(-13.8,0,14.4,.6),(13.8,0,14.4,.6)],["tile2"],8))
    for x in(-11.9,11.9):
        bm=bmesh.new(); a=[bm.verts.new(q) for q in((x,-7,9.8),(x,7,9.8),(x,0,14))]; bm.faces.new(a if x<0 else a[::-1]); me=bpy.data.meshes.new("g"); bm.to_mesh(me); bm.free(); me.materials.append(M["wall"]); o=bpy.data.objects.new("g",me); bpy.context.collection.objects.link(o); r.append(o)
    r.append(box((7,3,14),(2,2,5),"wall")); join("House",r)
house()
# GATE where they come from: two crooked trunks and a hanging board, along X
join("Gate",[tube("p",[(x,0,-.5,.8),(x*.98,0,6,.62),(x*1.01,0,13,.6)],["trunk"],9,1,0,.15) for x in(-8,8)]+[tube("p",[(-10,0,12.4,.55),(0,0,12.9,.62),(10,0,12.3,.5)],["trunk2"],9,1,0,.12),box((0,0,10.2),(9,.5,2.7),"wood")]+[tube("k",[(x,0,12.6,.09),(x,0,11.4,.09)],["rope"],5) for x in(-3.6,3.6)])
def splitby(n,groups):
    o=bpy.data.objects[n]
    for g,ms in groups.items():
        bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active=o
        ix={i for i,m in enumerate(o.data.materials) if m.name in ms}
        for p in o.data.polygons: p.select=p.material_index in ix
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.separate(type="SELECTED"); bpy.ops.object.mode_set(mode="OBJECT")
        [q for q in bpy.context.selected_objects if q is not o][0].name=n+"_"+g
splitby("House",{"Glow":("glass",),"Roof":("tile","tile2"),"Wood":("wood","wood2")}); splitby("Lamp",{"Glow":("glass",)})
one=onemat(); colour(one)
for n,x in(("KitRef",0),("KitRefX",100)):
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); q=obj(n,bm,["dark"]); q.location=(x,0,-30)
print("TRIS",{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects})
bpy.ops.export_scene.gltf(filepath=os.path.join(out,"kit.glb"),export_format="GLB",export_apply=True,export_vertex_color="ACTIVE",export_all_vertex_colors=False,export_yup=True)
