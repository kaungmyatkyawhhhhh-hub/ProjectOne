import bpy,sys,math
from mathutils import Vector
p,out,az,paint=sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=p)
sc=bpy.context.scene;bpy.context.view_layer.update()
ms=[o for o in bpy.data.objects if o.type=='MESH']
from mathutils import Matrix
q0=[o.matrix_world@Vector(c) for o in ms for c in o.bound_box];L0=max(max(q[i] for q in q0)-min(q[i] for q in q0) for i in(0,1));F=4.4/L0
for o in [o for o in bpy.data.objects if o.parent is None]: o.matrix_world=Matrix.Scale(F,4)@o.matrix_world
bpy.context.view_layer.update()
pts=[o.matrix_world@Vector(c) for o in ms for c in o.bound_box]
lo=Vector([min(q[i] for q in pts) for i in range(3)]);hi=Vector([max(q[i] for q in pts) for i in range(3)])
print('BOX',lo,hi,len(ms));print('MATS',[m.name for m in bpy.data.materials][:60])
for o in ms:
    for sl in o.material_slots:
        if sl.material and ('badge' in sl.material.name.lower()): o.hide_render=True;print('HID',o.name)
for m in bpy.data.materials: print('M',m.name.split('2020')[-1])
c=(lo+hi)/2;L=max(hi.x-lo.x,hi.y-lo.y);k=L/4.4
if paint!='-':
    n0,rgb=paint.split(':');rgb=[float(x) for x in rgb.split(',')]
    for m in bpy.data.materials:
        if any(z in m.name.lower() for z in n0.lower().split('|')) and m.node_tree:
            for n in m.node_tree.nodes:
                if n.type=='BSDF_PRINCIPLED':
                    i=n.inputs['Base Color']
                    for l in list(i.links): m.node_tree.links.remove(l)
                    i.default_value=(*rgb,1);n.inputs['Coat Weight'].default_value=1;n.inputs['Roughness'].default_value=.22;n.inputs['Metallic'].default_value=.35;print('PAINTED',m.name)
a=math.radians(float(az));d=Vector((math.sin(a),math.cos(a),0));s=Vector((d.y,-d.x,0))
def light(v,size,e,col=(1,1,1)):
    l=bpy.data.lights.new('a','AREA');l.energy=e*k*k;l.size=size*k;l.color=col;o=bpy.data.objects.new('a',l);sc.collection.objects.link(o);o.location=c+v*k;o.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler()
light(Vector((0,0,3.6)),3.5,260);light(d*4+s*3+Vector((0,0,1.8)),1.4,420);light(d*3-s*4+Vector((0,0,1.2)),1.2,300,(.75,.85,1));light(-d*4-s*3+Vector((0,0,2)),2,520,(1,.75,.4));light(-d*3+s*4+Vector((0,0,1.6)),2,420,(1,.8,.5))
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND');bg.inputs[0].default_value=(.4,.43,.5,1);bg.inputs[1].default_value=.25
cd=bpy.data.cameras.new('c');cd.lens=26;cam=bpy.data.objects.new('c',cd);sc.collection.objects.link(cam);cam.location=c+(d*3.9+Vector((0,0,.42)))*k;cam.rotation_euler=(c-cam.location).to_track_quat('-Z','Y').to_euler();sc.camera=cam
r=sc.render;r.film_transparent=True;r.resolution_x,r.resolution_y=1300,760;r.image_settings.file_format='PNG';r.image_settings.color_mode='RGBA'
for e in('BLENDER_EEVEE','BLENDER_EEVEE_NEXT'):
    try: r.engine=e;break
    except TypeError: pass
try: sc.eevee.taa_render_samples=40;sc.eevee.use_raytracing=True
except Exception as e: print(e)
sc.view_settings.view_transform='Standard'
G=[n for m in bpy.data.materials if m.node_tree and any(z in m.name.lower() for z in n0.lower().split('|')) for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED']
for nm,col in(('gold',(1,.40,.01)),('red',(.75,.012,.02))):
    for n in G:n.inputs['Base Color'].default_value=(*col,1)
    r.filepath=out+'_'+nm+'.png';bpy.ops.render.render(write_still=True);print('DONE')
