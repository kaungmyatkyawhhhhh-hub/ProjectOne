# GYM ARC "LOADED": Living Legend back piece. blender -b -P make_arc.py
# plate = broken weight-plate arc (open at the bottom, 45 deg clipped ends); inlay = the lit groove; wreath_L/R = champion's wreath
import bpy, math, os
from mathutils import Vector, Matrix
D=os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(n,c,m,r,e=0):
    x=bpy.data.materials.new(n); x.use_nodes=True
    b=next(k for k in x.node_tree.nodes if k.type=="BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value=(*c,1); b.inputs["Metallic"].default_value=m; b.inputs["Roughness"].default_value=r
    if e: b.inputs["Emission Color"].default_value=(*c,1); b.inputs["Emission Strength"].default_value=e
    return x
GOLD=mat("gold",(.95,.52,.09),1,.28); DARK=mat("dark",(.030,.024,.018),.9,.42); LIT=mat("lit",(1,.86,.50),0,.4,5)
def obj(n,v,f,m):
    me=bpy.data.meshes.new(n); me.from_pydata(v,[],f); me.validate(); o=bpy.data.objects.new(n,me); bpy.context.collection.objects.link(o)
    me.materials.append(m); bpy.context.view_layer.objects.active=o; o.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT")
    o.select_set(False); return o
def arc(n,prof,a0,a1,seg,m,clip=.0):
    """sweep a closed (r,z) profile; clip = how far the outer radius runs past the inner one (the clipped corner)"""
    rs=[p[0] for p in prof]; r0,r1=min(rs),max(rs); v=[];f=[];k=len(prof)
    for i in range(seg+1):
        t=i/seg
        for r,z in prof:
            q=(r-r0)/(r1-r0+1e-9); a=(a0-clip*q)*(1-t)+(a1+clip*q)*t
            v.append((r*math.sin(a),z,r*math.cos(a)))
    for i in range(seg):
        for j in range(k):
            f.append((i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j))
    f+= [tuple(range(k)),tuple(reversed(range(seg*k,seg*k+k)))]
    return obj(n,v,f,m)
R=math.radians
# plate: raised rims, recessed web (y = depth, -y faces the viewer behind the player)
P=[(1.86,-.13),(1.90,-.17),(2.02,-.17),(2.06,-.09),(2.34,-.09),(2.38,-.19),(2.54,-.19),(2.60,-.13),(2.60,.13),(2.54,.19),(2.38,.19),(2.34,.09),(2.06,.09),(2.02,.17),(1.90,.17),(1.86,.13)]
gold=arc("plate",P,R(-140),R(140),44,GOLD,R(9))
web=[(2.05,-.100),(2.35,-.100),(2.35,.100),(2.05,.100)]
dark=arc("web",web,R(-138),R(138),44,DARK,R(5))
# lit inlay: loading marks, like a gauge filling to the top
v=0
lits=[]
for i,(a,b) in enumerate([(-128,-96),(-90,-58),(-52,-20),(20,52),(58,90),(96,128)]):
    lits.append(arc(f"lit{i}",[(2.15,-.125),(2.25,-.125),(2.25,.125),(2.15,.125)],R(a),R(b),8,LIT,R(1.2)))
# top crest block: a bevelled plate marker with a knurl diamond
def box(n,w,d,h,at,m,taper=.8):
    s=[(-w,-h),(w,-h),(w*taper,h),(-w*taper,h)]; v=[(x+at[0],y+at[1],z+at[2]) for y in(-d,d) for x,z in s]
    return obj(n,v,[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],m)
crest=box("crest",.34,.25,.36,(0,0,2.26),GOLD); crest2=box("crestin",.23,.27,.25,(0,0,2.26),DARK)
def dia(n,w,h,d,at,m):
    v=[(w,0,0),(0,0,h),(-w,0,0),(0,0,-h),(0,-d,0),(0,d,0)]; v=[tuple(Vector(p)+Vector(at)) for p in v]
    return obj(n,v,[(0,1,4),(1,2,4),(2,3,4),(3,0,4),(1,0,5),(2,1,5),(3,2,5),(0,3,5)],m)
gem=dia("crestgem",.13,.20,.33,(0,0,2.26),LIT)
# wreath: chunky folded leaves in pairs climbing each side, biggest at the shoulder, open at the top
def leaf(L,W,T):
    o=[(0,0),(W*.75,L*.28),(W,L*.52),(W*.62,L*.80),(0,L)]; v=[];f=[]
    ring=o+[(-x,y) for x,y in reversed(o[1:-1])]
    n=len(ring); v=[(x,0,y) for x,y in ring]+[(0,-T,L*.30),(0,-T*.8,L*.62),(0,T,L*.30),(0,T*.8,L*.62)]
    for i in range(n):
        j=(i+1)%n; my=(ring[i][1]+ring[j][1])/2; c=n if my<L*.46 else n+1
        f.append((i,j,c)); f.append((j,i,c+2))
        if ring[i][1]<L*.46<=ring[j][1] or ring[j][1]<L*.46<=ring[i][1]: pass
    # close the ridge between the two centres
    ri=[i for i in range(n)]
    def side(sgn):
        idx=[i for i in range(n) if (ring[i][0]*sgn>0)]; idx.sort(key=lambda i:ring[i][1]); 
        for a,b in zip(idx,idx[1:]):
            m=(ring[a][1]+ring[b][1])/2
        # vertex where the fan switches centre
        for i in range(n):
            j=(i+1)%n; k=(i+2)%n
            c1=(ring[i][1]+ring[j][1])/2<L*.46; c2=(ring[j][1]+ring[k][1])/2<L*.46
            if c1!=c2 and ring[j][0]*sgn>0: return j
    for s in(1,-1):
        j=side(s); f.append((j,n,n+1)); f.append((j,n+3,n+2))
    return v,f
def wreath(n,sg):
    V=[];F=[]
    for i in range(9):
        q=i/8; a=R(122-q*104)*sg; L=(.62+.50*math.sin(math.pi*(q*.8+.14)))
        for k,(out,r,z) in enumerate(((34,2.86,-.03),(-16,2.78,.10))):
            if k and i==8: continue
            v,f=leaf(L*(1 if k==0 else .78),L*.235,.075)
            p=Vector((r*math.sin(a),z,r*math.cos(a)))
            tang=a-sg*math.pi/2+sg*R(out)          # climbs toward the top, fanned outwards
            M=Matrix.Translation(p)@Matrix.Rotation(tang,4,"Y")
            b=len(V); V+=[tuple(M@Vector(x)) for x in v]; F+=[tuple(b+t for t in g) for g in f]
    o=obj(n,V,F,GOLD)
    st=arc(n+"_stem",[(2.80,-.05),(2.88,-.05),(2.88,.05),(2.80,.05)],R(18)*sg,R(126)*sg,18,DARK)
    return o,st
WL=wreath("wreathL",-1); WR=wreath("wreathR",1)
def join(n,os_):
    bpy.ops.object.select_all(action="DESELECT")
    for o in os_: o.select_set(True)
    bpy.context.view_layer.objects.active=os_[0]; bpy.ops.object.join(); os_[0].name=n; return os_[0]
parts={"PlateGold":join("PlateGold",[gold,crest]),"PlateDark":join("PlateDark",[dark,crest2]),"PlateLit":join("PlateLit",lits+[gem]),
 "WreathGold":join("WreathGold",[WL[0],WR[0]]),"WreathStem":join("WreathStem",[WL[1],WR[1]])}
for n,o in parts.items():
    o.data.name=n; o.data.calc_loop_triangles(); print("TRIS",n,len(o.data.loop_triangles))
import sys; sys.path.insert(0,os.path.join(D,"..")); import aura_shade as AS
AS.shade(parts,["PlateLit"],[{"PlateGold","PlateDark"},{"WreathGold","WreathStem"}])
AS.export(parts,os.path.join(D,"legend_back_v2.glb"),["PlateLit"])   # v2 = shaded; legend_back.glb is the unshaded one in the place
# ---- preview: a clothed blocky dummy, 5.5 studs, bright gym-like light
def cube(n,s,at,c):
    bpy.ops.mesh.primitive_cube_add(size=1,location=at); o=bpy.context.object; o.scale=s
    b=o.modifiers.new("b","BEVEL"); b.width=.09; b.segments=3; o.data.materials.append(mat(n,c,0,.7)); return o
skin=(.62,.38,.25); tee=(.08,.09,.11); sh=(.12,.12,.15)
CY=-.95; Z0=-3.85   # the arc centre sits at neck height
cube("torso",(2,.95,2),(0,CY,Z0+3),tee)
for s in(-1,1):
    cube("arm",(.92,.92,1.25),(1.48*s,CY,Z0+2.05),skin); cube("sleeve",(.98,.98,.85),(1.48*s,CY,Z0+3.55),tee)
    cube("leg",(.96,.96,1.1),(.52*s,CY,Z0+.55),skin); cube("short",(1.0,1.0,1.0),(.52*s,CY,Z0+1.55),sh)
cube("head",(1.15,1.15,1.15),(0,CY,Z0+4.62),skin)
s=bpy.context.scene; s.render.film_transparent=True
for e in("BLENDER_EEVEE","BLENDER_EEVEE_NEXT"):
    try: s.render.engine=e; break
    except TypeError: pass
w=bpy.data.worlds.new("w"); s.world=w; w.use_nodes=True
bg=next(k for k in w.node_tree.nodes if k.type=="BACKGROUND"); bg.inputs[0].default_value=(.95,.90,.82,1); bg.inputs[1].default_value=.75
for r,e in(((50,12,25),3.2),((65,0,-120),1.4)):
    l=bpy.data.lights.new("s","SUN"); l.energy=e; o=bpy.data.objects.new("s",l); o.rotation_euler=[math.radians(q) for q in r]; bpy.context.collection.objects.link(o)
cd=bpy.data.cameras.new("c"); cam=bpy.data.objects.new("c",cd); bpy.context.collection.objects.link(cam); s.camera=cam; cd.type="ORTHO"; cd.ortho_scale=9
s.render.resolution_x=s.render.resolution_y=700; s.view_settings.view_transform="Standard"
def shot(n,az):
    a=math.radians(az); p=Vector((20*math.sin(a),-20*math.cos(a),3)); t=Vector((0,-.3,-.35)); cam.location=p+t
    cam.rotation_euler=(-p).to_track_quat("-Z","Y").to_euler(); s.render.filepath=os.path.join(D,f"prev_{n}.png"); bpy.ops.render.render(write_still=True)
for n,az in(("front",0),("three",38),("back",180),("side",90)): shot(n,az)
for o in list(bpy.data.objects):
    if o.type=="MESH" and o.name not in parts: o.hide_render=True
AS.proof(parts,D,lambda n:shot(n,0))
