# Before / after pictures of two game files, same camera and light.  blender -b -P ao_compare.py -- before.glb after.glb outdir
import bpy,sys,os,math; from mathutils import Vector as V
a,b,out=sys.argv[-3:]; os.makedirs(out,exist_ok=True)
for tag,f in(("before",a),("after",b)):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f); sc=bpy.context.scene
    for o in [o for o in bpy.data.objects if o.name.startswith("KitRef")]: bpy.data.objects.remove(o)
    m=bpy.data.materials.new("v"); m.use_nodes=True; t=m.node_tree; p=next(x for x in t.nodes if x.type=="BSDF_PRINCIPLED"); p.inputs["Roughness"].default_value=.9
    g=t.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value=2.2; c=t.nodes.new("ShaderNodeVertexColor"); t.links.new(c.outputs[0],g.inputs[0]); t.links.new(g.outputs[0],p.inputs["Base Color"])
    for o in bpy.data.objects:
        if o.type=="MESH": c.layer_name=o.data.color_attributes[0].name; o.data.materials.clear(); o.data.materials.append(m)
    sc.view_settings.view_transform="Standard"; w=bpy.data.worlds.new("w"); sc.world=w; w.use_nodes=True; bg=next(x for x in w.node_tree.nodes if x.type=="BACKGROUND"); bg.inputs[0].default_value=(.5,.52,.58,1); bg.inputs[1].default_value=.75
    l=bpy.data.lights.new("s","SUN"); l.energy=2.2; o=bpy.data.objects.new("s",l); o.rotation_euler=(math.radians(50),0,math.radians(-35)); sc.collection.objects.link(o)
    cam=bpy.data.objects.new("c",bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera=cam
    for n,e,at,lens,rx,ry in((1,(0,-40,8),(0,-.6,8.9),62,460,760),(2,(24,-30,9),(0,-.6,8.9),62,460,760),(3,(-5,-13,15),(0,-1.9,15),50,640,560),(4,(16,14,13),(1,0,11.5),50,640,560)):
        sc.render.resolution_x,sc.render.resolution_y=rx,ry; cam.data.lens=lens; cam.location=e; cam.rotation_euler=(V(at)-V(e)).to_track_quat("-Z","Y").to_euler(); sc.render.filepath=os.path.join(out,f"{tag}{n}.png"); bpy.ops.render.render(write_still=True)
