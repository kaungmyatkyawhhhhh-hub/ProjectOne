# GYM ARC "LOADED": Elemental back piece, half basalt + half ice (design_sheet.jpg). blender -b --factory-startup -P make_back.py
# x<0 = fire, x>0 = ice, z up, plate centre at 0; same scale as legend_back (ring r 1.86-2.6, so the head stays clear)
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix, noise
D=os.path.dirname(os.path.abspath(__file__)); R=math.radians
bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(n,c,m,r,e=0,vc=False):
    x=bpy.data.materials.new(n); x.use_nodes=True; nt=x.node_tree
    b=next(k for k in nt.nodes if k.type=="BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value=(*c,1); b.inputs["Metallic"].default_value=m; b.inputs["Roughness"].default_value=r
    if e: b.inputs["Emission Color"].default_value=(*c,1); b.inputs["Emission Strength"].default_value=e
    if vc:
        a=nt.nodes.new("ShaderNodeVertexColor"); a.layer_name="Col"; mx=nt.nodes.new("ShaderNodeMix"); mx.data_type="RGBA"; mx.blend_type="MULTIPLY"; mx.inputs[0].default_value=1
        mx.inputs[6].default_value=(*c,1); nt.links.new(a.outputs[0],mx.inputs[7]); nt.links.new(mx.outputs[2],b.inputs["Base Color"])
    return x
M=dict(basalt=mat("basalt",(.125,.120,.120),0,.75,0,True),molten=mat("molten",(1,.13,.01),0,.4,1.3),ice=mat("ice",(.50,.80,.95),0,.12,0,True),
 core=mat("core",(.62,.92,1),0,.3,2.2),steel=mat("steel",(.24,.24,.25),.85,.36,0,True))
def hull(pts):
    b=bmesh.new(); [b.verts.new(p) for p in pts]; bmesh.ops.convex_hull(b,input=b.verts); 
    bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context="VERTS"); return b
def cut(b,co,no,keep_pos):
    r=bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=co,plane_no=no,clear_inner=keep_pos,clear_outer=not keep_pos)
    e=[x for x in r["geom_cut"] if isinstance(x,bmesh.types.BMEdge)]
    if e: bmesh.ops.holes_fill(b,edges=e,sides=0)
def chunks(make,planes,gap):
    """split a solid by planes (co,normal) into pieces with a gap between: the glow inside shows through"""
    out=[]; n=len(planes)
    for i in range(n+1):
        b=make()
        if i>0: co,no=planes[i-1]; cut(b,co+no*gap/2,no,True)
        if i<n: co,no=planes[i]; cut(b,co-no*gap/2,no,False)
        if b.faces: out.append(b)
    return out
def shatter(make,seeds,seed,lo,hi):
    """break a solid into Voronoi cells with an uneven gap: jagged cracks that branch, wide in places and hair-thin in others"""
    rnd=random.Random(seed); n=len(seeds); g={}; out=[]
    for i in range(n):
        for j in range(i): g[i,j]=g[j,i]=lo+(hi-lo)*rnd.random()**1.6
    for i in range(n):
        b=make()
        for j in sorted((j for j in range(n) if j!=i),key=lambda j:(seeds[j]-seeds[i]).length):
            no=(seeds[j]-seeds[i]).normalized(); cut(b,(seeds[i]+seeds[j])/2-no*g[i,j]/2,no,False)
            if not b.faces: break
        if b.faces: out.append(b)
    return out
def crystal(root,tip,w,d,seed,shrink=1.0,mid=.42,blunt=.10):
    """a six-sided slab: narrow root, widest at mid, long chisel tip"""
    rnd=random.Random(seed); ax=(tip-root); L=ax.length; ax/=L; dep=Vector((0,1,0)); sd=ax.cross(dep).normalized()
    pts=[]
    for t,k in((0,.62),(mid*.55,.92),(mid,1),(.74,.70)):
        for j in range(6):
            a=R(60*j+30*0); q=1+rnd.uniform(-.13,.13); jt=rnd.uniform(-.035,.035)
            pts.append(root+ax*L*(t+jt*(t>0))+(sd*math.cos(a)*w*k*q+dep*math.sin(a)*d*k*q)*shrink)
    pts+= [root+ax*L*(1 if shrink==1 else .93)+sd*w*blunt,root+ax*L*(.955 if shrink==1 else .9)-sd*w*(blunt+.05)]
    return lambda: hull(pts)
P=[(1.86,-.15),(1.93,-.21),(2.06,-.21),(2.11,-.12),(2.34,-.12),(2.39,-.24),(2.55,-.24),(2.62,-.16),(2.62,.16),(2.55,.24),(2.39,.24),(2.34,.12),(2.11,.12),(2.06,.21),(1.93,.21),(1.86,.15)]
def ring(a0,a1,seg,prof,seed,jit,clip=R(7)):
    def make():
        rnd=random.Random(seed); b=bmesh.new(); k=len(prof); rows=[]
        for i in range(seg+1):
            t=i/seg; jr=rnd.uniform(-jit,jit); row=[]
            for r,y in prof:
                q=(r-1.86)/.76; a=a0*(1-t)+(a1+math.copysign(clip,a1)*q)*t; rr=r+(jr if r>2.5 else 0)
                row.append(b.verts.new((rr*math.sin(a),y,rr*math.cos(a))))
            rows.append(row)
        for i in range(seg):
            for j in range(k): b.faces.new((rows[i][j],rows[i][(j+1)%k],rows[i+1][(j+1)%k],rows[i+1][j]))
        b.faces.new(rows[0]); b.faces.new(rows[-1][::-1]); bmesh.ops.recalc_face_normals(b,faces=b.faces); return b
    return make
def pol(r,a,y=0): return Vector((r*math.sin(R(a)),y,r*math.cos(R(a))))
def ringplane(a,tilt):   # a cut across the ring at angle a, leaning by tilt; normal points along growing |angle|
    n=Vector((math.cos(R(a+tilt)),0,-math.sin(R(a+tilt))))*(1 if a>0 else -1); return (pol(2.24,a),n.normalized())
SL=[ # ring angle of the root, root r, tip angle, tip r, half width, half depth
 (49,2.30,40,5.10,.64,.36),(75,2.32,66,4.45,.54,.32),(100,2.34,92,3.65,.40,.26)]
G={k:[] for k in("BasaltRing","BasaltWing","MoltenRing","MoltenWing","IceRing","IceWing","CoreRing","CoreWing","Steel","SteelLit")}
# FIRE: the ring in 5 heavy chunks, the slabs in 3, a molten body inside
fire=ring(R(-8),R(-146),20,P,4,.05)
G["BasaltRing"]+=shatter(fire,[pol(r_,-a_) for r_,a_ in((2.30,18),(2.44,42),(2.02,50),(2.30,70),(2.50,88),(2.06,95),(2.30,113),(2.10,132),(2.46,134))],5,.03,.10)
G["MoltenRing"].append(ring(R(-9),R(-144),16,[(1.93,-.125),(2.05,-.15),(2.10,-.075),(2.35,-.075),(2.42,-.17),(2.55,-.15),(2.55,.15),(2.42,.17),(2.35,.075),(2.10,.075),(2.05,.15),(1.93,.125)],1,0)())
for i,(a,r,ta,tr,w,d) in enumerate(SL):
    ro,ti=pol(r,-a),pol(tr,-ta); ax=(ti-ro).normalized(); sd=Vector((ax.z,0,-ax.x)); L=(ti-ro).length
    q=[(.10,.1),(.30,-.55),(.36,.50),(.56,.05),(.70,-.75),(.86,.3)] if i<2 else [(.12,0),(.40,-.5),(.50,.5),(.80,0)]
    G["BasaltWing"]+=shatter(crystal(ro,ti,w,d,10+i,blunt=.24),[ro+ax*L*u_+sd*w*v_ for u_,v_ in q],20+i,.03,.105-.015*i)
    G["MoltenWing"].append(crystal(ro,ro+(ti-ro)*.90,w*.84,d*.78,10+i,1.0)())
# ICE: one clean half with a bright band in the web, three crystals and two small ones, each with a lit spine
G["IceRing"].append(ring(R(8),R(146),18,P,9,.07)())
for a0,a1 in((16,52),(58,98),(104,140)):
    G["CoreRing"].append(ring(R(a0),R(a1),7,[(2.15,-.150),(2.31,-.150),(2.31,.150),(2.15,.150)],2,0,R(1))())
for i,(a,r,ta,tr,w,d) in enumerate(SL+[(62,2.45,54,3.55,.19,.16),(86,2.45,80,3.25,.16,.14)]):
    ro,ti=pol(r,a),pol(tr,ta); G["IceWing"].append(crystal(ro,ti,w,d,30+i,1.0,.50)())
    if i<3:
        ax=(ti-ro); u=ax.normalized(); sd=Vector((u.z,0,-u.x)); L=ax.length
        for sy in(-1,1):
            c=ro+ax*.47; y=Vector((0,sy,0)); q=[ro+ax*.16+y*d*.62,c+sd*w*.20+y*d*.80,c-sd*w*.20+y*d*.80,ro+ax*.80+y*d*.42,c+y*(d*1.06)]
            G["CoreWing"].append(hull(q))
# STEEL clamp: two jaws with a split, bolts, knurled diamond (lit core behind it)
def block(x0,x1,z0,z1,d,ch,tap=.0):
    q=[]
    for x in(x0,x1):
        for z in(z0,z1):
            s=1 if x==x1 else -1; e=1 if z==z1 else -1; xx=x+(-tap*s if z==z0 else 0)
            for y in(-d,d):
                f=1 if y>0 else -1; q+=[(xx-s*ch,y,z),(xx,y-f*ch,z),(xx,y,z-e*ch)]
    return hull([Vector(p) for p in q])
for s in(-1,1):
    a,b=sorted((s*.045,s*.44)); G["Steel"]+=[block(a,b,1.74,2.92,.36,.05,.0),block(min(s*.20,s*.54),max(s*.20,s*.54),2.52,2.84,.30,.05)]
def dia(w,h,d,z,ch): return hull([Vector(p) for f in(-1,1) for k,y in((1,d-ch),(1-ch/w,d)) for p in((w*k,f*y,z),(-w*k,f*y,z),(0,f*y,z+h*k),(0,f*y,z-h*k))])
G["Steel"].append(dia(.33,.48,.40,2.30,.05)); G["SteelLit"].append(dia(.19,.29,.44,2.30,.04))
# corner colours: every face its own tone, darker towards the roots, bright tips on the ice
def finish(n,bs):
    me=bpy.data.meshes.new(n); b=bmesh.new()
    for x in bs:
        bmesh.ops.recalc_face_normals(x,faces=x.faces); t=bpy.data.meshes.new("t"); x.to_mesh(t); b.from_mesh(t); x.free()
    if n.startswith(("Basalt","Ice","Steel")) and n!="SteelLit":  # thin bevel so edges catch the light
        bmesh.ops.dissolve_limit(b,angle_limit=R(3),verts=b.verts,edges=b.edges)
        if n in("IceWing","Steel"):
            bmesh.ops.bevel(b,geom=[e for e in b.edges if e.is_manifold and e.calc_face_angle(0)>R(28)],offset=.022,segments=1,affect="EDGES",clamp_overlap=True)
    bmesh.ops.triangulate(b,faces=b.faces); bmesh.ops.dissolve_degenerate(b,dist=.0005,edges=b.edges); bmesh.ops.triangulate(b,faces=b.faces); b.normal_update()
    op=sum(1 for e in b.edges if not e.is_manifold)
    col=b.loops.layers.color.new("Col"); rnd=random.Random(3)
    tone={}
    for f in b.faces:
        key=tuple(round(x,1) for x in f.normal)+((round(f.calc_center_median().length,0),) if n.startswith("Basalt") else ()); tone.setdefault(key,rnd.uniform(-1,1)); t=tone[key]
        for l in f.loops:
            c=l.vert.co; r=math.hypot(c.x,c.z)
            if n.startswith("Basalt"): v=.62+.13*t+.25*min(1,max(0,(r-2.3)/2.4))*("Wing" in n)+.18*noise.noise(c*2.1); q=(v,v*.97,v*.95)
            elif n.startswith("Ice"):
                g=min(1,max(0,(r-2.4)/2.2)) if "Wing" in n else .35; v=.64+.17*t+.32*g; q=(v*(.70+.35*g),v*.97,min(1,v*1.10))
            else: v=.80+.14*t; q=(v,v,v)
            l[col]=tuple(min(1,max(.08,x)) for x in q)+(1,)
    b.to_mesh(me); b.free(); o=bpy.data.objects.new(n,me); bpy.context.collection.objects.link(o)
    k="basalt" if n.startswith("Basalt") else "molten" if n.startswith("Molten") else "ice" if n.startswith("Ice") else "core" if n.startswith("Core") or n=="SteelLit" else "steel"
    me.materials.append(M[k]); print("TRIS",n,len(me.polygons),"open edges",op); return o
OBJ={n:finish(n,b) for n,b in G.items()}
import sys; sys.path.insert(0,os.path.join(D,"..")); import aura_shade as AS
LIT=["MoltenRing","MoltenWing","CoreRing","CoreWing","SteelLit"]
AS.shade(OBJ,LIT,[{"BasaltRing","IceRing","Steel"},{"BasaltWing","IceWing"}],L=.42,tone={"BasaltRing":.12,"BasaltWing":.30})   # ring and wings move against each other
# Roblox turns the import half round: export it turned, so fire ends up on -X there too
for o in OBJ.values(): o.data.transform(Matrix.Rotation(math.pi,4,"Z"))
AS.export(OBJ,os.path.join(D,"elemental_back_v2.glb"),LIT)   # v2 = shaded; elemental_back.glb is the unshaded one in v4683
for o in OBJ.values(): o.data.transform(Matrix.Rotation(math.pi,4,"Z"))
bpy.context.view_layer.update()
import json; json.dump({n:[[round(v,4) for v in ((Vector(o.bound_box[0])+Vector(o.bound_box[6]))/2)],[round(v,4) for v in o.dimensions]] for n,o in OBJ.items()},open(os.path.join(D,"parts.json"),"w"),indent=1)
# ---- preview: clothed dummy, plate-only and body-only layers
body=[]
def cube(n,s,at,c):
    bpy.ops.mesh.primitive_cube_add(size=1,location=at); o=bpy.context.object; o.scale=s
    b=o.modifiers.new("b","BEVEL"); b.width=.09; b.segments=3; o.data.materials.append(mat(n,c,0,.7)); body.append(o)
skin=(.62,.38,.25); tee=(.08,.09,.11); sh=(.12,.12,.15); CY=-.95; Z0=-3.85
cube("torso",(2,.95,2),(0,CY,Z0+3),tee)
for s in(-1,1):
    cube("arm",(.92,.92,1.25),(1.48*s,CY,Z0+2.05),skin); cube("sleeve",(.98,.98,.85),(1.48*s,CY,Z0+3.55),tee); cube("leg",(.96,.96,1.1),(.52*s,CY,Z0+.55),skin); cube("short",(1,1,1),(.52*s,CY,Z0+1.55),sh)
cube("head",(1.15,1.15,1.15),(0,CY,Z0+4.62),skin)
s=bpy.context.scene; s.render.film_transparent=True
for e in("BLENDER_EEVEE","BLENDER_EEVEE_NEXT"):
    try: s.render.engine=e; break
    except TypeError: pass
w=bpy.data.worlds.new("w"); s.world=w; w.use_nodes=True
bg=next(k for k in w.node_tree.nodes if k.type=="BACKGROUND"); bg.inputs[0].default_value=(.95,.92,.88,1); bg.inputs[1].default_value=.8
for r,e in(((50,12,25),3.0),((65,0,-120),1.4)):
    l=bpy.data.lights.new("s","SUN"); l.energy=e; o=bpy.data.objects.new("s",l); o.rotation_euler=[R(q) for q in r]; bpy.context.collection.objects.link(o)
cd=bpy.data.cameras.new("c"); cam=bpy.data.objects.new("c",cd); bpy.context.collection.objects.link(cam); s.camera=cam; cd.type="ORTHO"; cd.ortho_scale=11
s.render.resolution_x=s.render.resolution_y=800; s.view_settings.view_transform="Standard"
def shot(n,az,plate=True,bod=True):
    for o in OBJ.values(): o.hide_render=not plate
    for o in body: o.hide_render=not bod
    a=R(az); p=Vector((20*math.sin(a),-20*math.cos(a),2.2 if az%180 else 0)); t=Vector((0,-.3,.2)); cam.location=p+t
    cam.rotation_euler=(-p).to_track_quat("-Z","Y").to_euler(); s.render.filepath=os.path.join(D,f"prev_{n}.png"); bpy.ops.render.render(write_still=True)
if "--export" in __import__("sys").argv: raise SystemExit
shot("front",0); shot("three",35); shot("back",180); shot("plate",0,True,False); shot("body",0,False,True); shot("side",90)
AS.proof(OBJ,D,lambda n:shot(n,0,True,False))
