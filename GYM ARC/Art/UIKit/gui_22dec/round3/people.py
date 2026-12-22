# full-body figures: blender -b --factory-startup -P people.py -- you inferno frost marble galaxy
import bpy,sys,os,math
H=os.path.dirname(os.path.abspath(__file__));S0=open(os.path.join(H,'../own/render.py'),encoding='utf-8').read();S0=S0[:S0.index('def shot(k):')].replace("os.path.abspath(__file__)","os.path.join(H0,'../own/x.py')");H0=H;exec(S0);H=H0
from mathutils import Vector
RIM.update(you=(1,.86,.7),galaxy=(.75,.25,1))
def full(k):
    bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND');bg.inputs[0].default_value=(.55,.6,.72,1);bg.inputs[1].default_value=.34
    bpy.ops.import_scene.gltf(filepath=GLB.replace('stage25','stage8') if k=='you' else GLB);O=[o for o in bpy.data.objects if o.type=='MESH']
    P=POS if k!='you' else dict(UpperTorso=(0,4.0784,-.029),RightUpperArm=(1.7659,4.3929,.0328),RightLowerArm=(1.7562,3.7287,-.0025),RightUpperLeg=(.6327,2.4199,.0038),RightLowerLeg=(.5805,1.3083,.0681),LowerTorso=(0,2.7295,0))
    for o in O:
        n=o.name.split('_',1)[1].split('.')[0];q=P[n.replace('Left','Right')];x=q[0]*(-1 if n.startswith('Left') else 1);v=[o.matrix_world@v.co for v in o.data.vertices];m=(Vector(map(min,zip(*v)))+Vector(map(max,zip(*v))))/2;o.location+=Vector((-x,q[2],q[1]))-m
    bpy.context.view_layer.update();T=next(o for o in O if 'UpperTorso' in o.name);top=max((T.matrix_world@v.co).z for v in T.data.vertices)
    def sk():
        if k in('you','galaxy'):
            m=skin('marble' if k=='galaxy' else 'north',1.);b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
            if k=='you': b.inputs['Base Color'].default_value=(.80,.50,.30,1);b.inputs['Roughness'].default_value=.5
            else:
                R=[n for n in m.node_tree.nodes if n.type=='VALTORGB'];e=R[0].color_ramp.elements;[setattr(e[i],'color',c) for i,c in enumerate(((1,.75,1,1),(.9,.3,1,1),(.10,.01,.30,1),(.03,.005,.16,1)))];m.node_tree.links.new(R[0].outputs[0],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=1.6
            return m
        return skin(k,1.)
    s=sk();col=collar(sk(),top);tk=next(n for n in col.node_tree.nodes if n.type=='BSDF_PRINCIPLED' and n.inputs['Roughness'].default_value>.54);tk.inputs['Base Color'].default_value=(.72,.72,.74,1) if k=='you' else (.012,.012,.015,1);sh,_,_=mat('shorts',(.014,.014,.018),.5)
    for o in O:
        o.data.materials.clear();o.data.materials.append(col if o is T else sh if 'UpperLeg' in o.name or 'LowerTorso' in o.name else s)
        for p in o.data.polygons: p.use_smooth=True
    def cube(l,d,bv,m):
        bpy.ops.mesh.primitive_cube_add(size=1);q=bpy.context.object;q.dimensions=d;q.location=l;bpy.ops.object.transform_apply(scale=True);b=q.modifiers.new('b','BEVEL');b.width=bv;b.segments=6;q.data.materials.append(m)
        for p in q.data.polygons: p.use_smooth=True
    g=.8 if k=='you' else 1;ax,ay=(1.7364,2.72) if k=='you' else (2.2045,2.60);fx=.5465 if k=='you' else .6308
    for t in(-1,1): cube((t*ax,0,ay),(.98*g,.92*g,.90*g),.22*g,s);cube((t*fx,-.22,.30),(1.05*g+.1,1.75*g+.1,.60),.20,s)
    cube((0,0,top+.62),(1.47,1.47,1.47),.34,s)
    if k=='you':
        hair,_,_=mat('hair',(.050,.020,.008),.62);cube((0,.10,top+1.02),(1.60,1.60,.86),.30,hair);cube((0,.46,top+.66),(1.58,.86,1.2),.28,hair)
        import random as R_;q=R_.Random(3)
        for t in range(26):   # messy tufts
            a=q.uniform(0,6.283);r=q.uniform(.25,.78);bpy.ops.mesh.primitive_cone_add(vertices=7,radius1=.24,radius2=.02,depth=q.uniform(.5,.8),location=(r*math.cos(a),.12+r*math.sin(a)*.9,top+1.42-.45*r));o=bpy.context.object;o.rotation_euler=(-math.sin(a)*r*1.5,math.cos(a)*r*1.5,0);o.data.materials.append(hair)
        for t in range(12): bpy.ops.mesh.primitive_cone_add(vertices=7,radius1=.22,radius2=.02,depth=q.uniform(.6,.85),location=(-.72+.13*t,.86,top+.10+q.uniform(-.06,.12)),rotation=(math.pi*.96,0,q.uniform(-.2,.2)));bpy.context.object.data.materials.append(hair)
    z1=top+1.4;c=Vector((0,0,z1/2));R=z1/2
    light((-3.6,(6 if k=='you' else -7),8),c,900,4,(1,.96,.9));light((6,(-3 if k=='you' else 4),5),c,1500,3,RIM[k]);light((-6,(-3 if k=='you' else 4),3.5),c,1200,3,RIM[k])
    cd=bpy.data.cameras.new('c');cd.lens=60;cam=bpy.data.objects.new('c',cd);bpy.context.collection.objects.link(cam);a=math.radians(180 if k=='you' else 24 if k in('inferno','marble') else -24);d=60/36*2*R*1.10;cam.location=c+Vector((math.sin(a)*d,-math.cos(a)*d,1.0));cam.rotation_euler=(c-cam.location).to_track_quat('-Z','Y').to_euler();sc.camera=cam
    r=sc.render;r.film_transparent=True;r.resolution_x=r.resolution_y=1000;r.image_settings.file_format='PNG';r.image_settings.color_mode='RGBA';r.filepath=os.path.join(H,k+'.png');r.engine='CYCLES';sc.cycles.samples=56;sc.cycles.use_denoising=True;sc.view_settings.view_transform='Standard'
    p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='OPTIX';p.get_devices();[setattr(x,'use',x.type!='CPU') for x in p.devices];sc.cycles.device='GPU';bpy.ops.render.render(write_still=True)
for k in sys.argv[sys.argv.index('--')+1:]: full(k)
