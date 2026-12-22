import bpy,math
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\VFX\loaded\legend_back.glb")
C={"PlateGold":((.72,.36,.05),1,.32),"PlateDark":((.012,.010,.008),.6,.35),"PlateLit":((1,.72,.32),0,.5),"WreathGold":((.60,.27,.035),1,.36),"WreathStem":((.12,.05,.01),1,.5)}
lo,hi=Vector((1e9,)*3),Vector((-1e9,)*3)
for o in [o for o in bpy.data.objects if o.type=="MESH"]:
    k=next((k for k in C if k in o.name),None); print("OBJ",o.name,k,tuple(round(v,2) for v in o.dimensions))
    if not k: continue
    c,m,r=C[k]; mat=bpy.data.materials.new(k); mat.use_nodes=True
    b=next(n for n in mat.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value=(*c,1); b.inputs["Metallic"].default_value=m; b.inputs["Roughness"].default_value=r
    if k=="PlateLit": b.inputs["Emission Color"].default_value=(1,.8,.45,1); b.inputs["Emission Strength"].default_value=3
    o.data.materials.clear(); o.data.materials.append(mat)
    for v in o.bound_box:
        w=o.matrix_world@Vector(v)
        for i in range(3): lo[i]=min(lo[i],w[i]); hi[i]=max(hi[i],w[i])
print("BOX",lo,hi); mid=(lo+hi)/2
S=bpy.context.scene; w=bpy.data.worlds.new("w"); S.world=w; w.use_nodes=True
bg=next(n for n in w.node_tree.nodes if n.type=="BACKGROUND"); bg.inputs[0].default_value=(1,.86,.66,1); bg.inputs[1].default_value=.55
def area(loc,e,size):
    l=bpy.data.lights.new("a","AREA"); l.energy=e; l.size=size; o=bpy.data.objects.new("a",l); o.location=mid+Vector(loc); o.rotation_euler=(-Vector(loc)).to_track_quat("-Z","Y").to_euler(); S.collection.objects.link(o)
area((-5,-7,7),900,4); area((6,-6,2),350,3)
cam=bpy.data.cameras.new("c"); cam.type="ORTHO"; cam.ortho_scale=8; co=bpy.data.objects.new("c",cam); co.location=mid+Vector((0,-20,0)); co.rotation_euler=(math.pi/2,0,0); S.collection.objects.link(co); S.camera=co
S.render.engine="CYCLES"; S.cycles.device="CPU"; S.cycles.samples=48; S.render.film_transparent=True
S.render.resolution_x=S.render.resolution_y=800; S.view_settings.view_transform="Standard"; S.render.filepath=r"C:\Users\kaung\AppData\Local\Temp\claude\s\366977622355\scratchpad\plate.png"
bpy.ops.render.render(write_still=True)
