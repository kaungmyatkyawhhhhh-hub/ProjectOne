# Four pictures of an exported model with its own corner colours: blender -b -P views.py -- model.glb outdir name [only,these,objects]
import bpy,sys,os,math
from mathutils import Vector as V
a=sys.argv[sys.argv.index("--")+1:]; bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=a[0])
only=a[3].split(",") if len(a)>3 else None; os.makedirs(a[1],exist_ok=True)
ob=[o for o in bpy.data.objects if o.type=="MESH"]
for o in ob: o.hide_render=o.name.startswith("KitRef") or (only is not None and not any(o.name==k or o.name.startswith(k+"_") for k in only))
ob=[o for o in ob if not o.hide_render]
m=bpy.data.materials.new("v"); m.use_nodes=True; n=m.node_tree; b=next(x for x in n.nodes if x.type=="BSDF_PRINCIPLED"); b.inputs["Roughness"].default_value=.8
c=n.nodes.new("ShaderNodeVertexColor"); g=n.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value=2.2; n.links.new(c.outputs[0],g.inputs[0]); n.links.new(g.outputs[0],b.inputs["Base Color"]) # stored as screen colours
for o in ob:
    o.data.materials.clear(); o.data.materials.append(m)
P=[o.matrix_world@V(q) for o in ob for q in o.bound_box]; lo=V([min(p[i] for p in P) for i in range(3)]); hi=V([max(p[i] for p in P) for i in range(3)]); mid=(lo+hi)/2; r=(hi-lo).length/2
s=bpy.context.scene
for e in("BLENDER_EEVEE_NEXT","BLENDER_EEVEE"):
    try: s.render.engine=e; break
    except TypeError: pass
s.view_settings.view_transform="Standard"; w=bpy.data.worlds.new("w"); s.world=w; w.use_nodes=True; bg=next(x for x in w.node_tree.nodes if x.type=="BACKGROUND"); bg.inputs[0].default_value=(.52,.62,.78,1); bg.inputs[1].default_value=.75
for rot,p,col in(((50,0,-35),3,(1,.93,.82)),((60,0,150),1.2,(.7,.8,1))):
    l=bpy.data.lights.new("s","SUN"); l.energy=p; l.color=col; o=bpy.data.objects.new("s",l); o.rotation_euler=[math.radians(x) for x in rot]; s.collection.objects.link(o)
cam=bpy.data.objects.new("c",bpy.data.cameras.new("c")); s.collection.objects.link(cam); s.camera=cam; cam.data.lens=60; cam.data.clip_end=5000; s.render.resolution_x=s.render.resolution_y=560
for nm,az,el in(("front",0,6),("threequarter",38,16),("side",90,6),("back",180,10)):
    t,u=math.radians(az),math.radians(el); d=V((math.sin(t)*math.cos(u),-math.cos(t)*math.cos(u),math.sin(u))); cam.location=mid+d*r*2.15*1.75; cam.rotation_euler=(mid-cam.location).to_track_quat("-Z","Y").to_euler()
    s.render.filepath=os.path.join(a[1],a[2]+"_"+nm+".png"); bpy.ops.render.render(write_still=True)
