# Store pictures for look E: our own 3D body in the skin's real material, or a real 3D object. No boxes, no face art.
# blender -b --factory-startup -P render.py -- inferno frost marble vip
import bpy,sys,os,math
from mathutils import Vector
H=os.path.dirname(os.path.abspath(__file__));GLB=os.path.join(H,'../../../BodyAI/r54_sculpt3/stage25.glb')
POS=dict(UpperTorso=(0,4.2058,-.0243),RightUpperArm=(2.2613,4.3517,.0248),RightLowerArm=(2.2408,3.6703,-.0121),RightUpperLeg=(.8356,2.5049,-.0052),RightLowerLeg=(.7336,1.3564,.0750),LowerTorso=(0,2.8249,0))   # stage 25, Body54S3.luau (Roblox axes)
RIM=dict(inferno=(1,.22,.04),frost=(.25,.75,1),marble=(1,.72,.3),vip=(1,.6,.15),royal=(.62,.2,1),north=(.45,.8,1),star=(.4,.75,1),dex=(1,.62,.3),**{k:(1,.95,.88) for k in 'red purple blue green orange'.split()})
PC=dict(red=(.78,.035,.06),purple=(.27,.06,.72),blue=(.03,.20,.80),green=(.02,.48,.17),orange=(.95,.30,.01))
def N(nt,t,**k):
    n=nt.nodes.new(t)
    for a,v in k.items(): setattr(n,a,v)
    return n
def ramp(nt,src,stops):
    r=N(nt,'ShaderNodeValToRGB');e=r.color_ramp.elements
    while len(e)<len(stops): e.new(.5)
    for x,(p,c) in zip(e,stops): x.position=p;x.color=(*c,1)
    nt.links.new(src,r.inputs[0]);return r.outputs[0]
def mat(name,base=(.02,.02,.022),rough=.6,metal=0):
    m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value=(*base,1);b.inputs['Roughness'].default_value=rough;b.inputs['Metallic'].default_value=metal;return m,nt,b
def skin(k,S):
    m,nt,b=mat(k);co=N(nt,'ShaderNodeTexCoord');mp=N(nt,'ShaderNodeMapping');mp.inputs['Scale'].default_value=(1/S,)*3;L=nt.links.new;L(co.outputs['Object'],mp.inputs[0]);P=mp.outputs[0]
    nz=N(nt,'ShaderNodeTexNoise');nz.inputs['Scale'].default_value=9;nz.inputs['Detail'].default_value=8;L(P,nz.inputs['Vector'])
    ad=N(nt,'ShaderNodeVectorMath',operation='MULTIPLY_ADD');L(nz.outputs['Color'],ad.inputs[0]);ad.inputs[1].default_value=(.10,)*3;L(P,ad.inputs[2])
    vo=N(nt,'ShaderNodeTexVoronoi',feature='DISTANCE_TO_EDGE');L(ad.outputs[0],vo.inputs['Vector'])
    bp=N(nt,'ShaderNodeBump');bp.inputs['Strength'].default_value=.55;bp.inputs['Distance'].default_value=S*.01;L(bp.outputs[0],b.inputs['Normal'])
    if k=='inferno':
        vo.inputs['Scale'].default_value=3.4;c=ramp(nt,vo.outputs[0],[(0,(1,1,1)),(.035,(.75,.75,.75)),(.10,(0,0,0))])
        L(ramp(nt,nz.outputs[0],[(.35,(.022,.013,.012)),(.7,(.11,.055,.045))]),b.inputs['Base Color'])
        L(ramp(nt,vo.outputs[0],[(0,(1,.42,.05)),(.022,(1,.13,.008)),(.06,(.22,.008,0)),(.11,(0,0,0))]),b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=2.6
        h=ramp(nt,vo.outputs[0],[(0,(0,0,0)),(.12,(1,1,1))]);L(h,bp.inputs['Height']);b.inputs['Roughness'].default_value=.62
    elif k=='frost':
        vo.inputs['Scale'].default_value=2.8
        L(ramp(nt,vo.outputs[0],[(0,(.92,.98,1)),(.03,(.42,.78,.95)),(.16,(.07,.36,.66)),(.5,(.03,.20,.46))]),b.inputs['Base Color'])
        L(ramp(nt,vo.outputs[0],[(0,(.55,.9,1)),(.05,(.02,.16,.3)),(.3,(0,.03,.07))]),b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=.9
        b.inputs['Roughness'].default_value=.13;b.inputs['Coat Weight'].default_value=.6;L(ramp(nt,vo.outputs[0],[(0,(0,0,0)),(.07,(1,1,1))]),bp.inputs['Height'])
    elif k=='dex':
        b.inputs['Base Color'].default_value=(.135,.050,.022,1);b.inputs['Roughness'].default_value=.42;bp.inputs['Strength'].default_value=0
    elif k=='north':   # an aura, so the body stays a neutral mannequin
        b.inputs['Base Color'].default_value=(.060,.068,.085,1);b.inputs['Roughness'].default_value=.34;bp.inputs['Strength'].default_value=0
    else:
        nz.inputs['Scale'].default_value=2.2;ad.inputs[1].default_value=(.55,)*3;vo.inputs['Scale'].default_value=1.5
        L(ramp(nt,vo.outputs[0],[(0,(.95,.72,.34)),(.012,(.75,.52,.22)),(.026,(.03,.03,.034)),(.5,(.012,.012,.015))]),b.inputs['Base Color']);b.inputs['Roughness'].default_value=.12;b.inputs['Coat Weight'].default_value=1
        L(ramp(nt,vo.outputs[0],[(0,(1,1,1)),(.02,(0,0,0))]),b.inputs['Metallic']);bp.inputs['Strength'].default_value=0
    if k=='royal':
        for n in nt.nodes:
            if n.type=='VALTORGB' and len(n.color_ramp.elements)==4: n.color_ramp.elements[2].color=(.10,.018,.22,1);n.color_ramp.elements[3].color=(.045,.008,.12,1)
    return m
def collar(m,top):   # one torso material: skin above a smooth round neckline, black tank below
    nt=m.node_tree;L=nt.links.new;b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED');out=next(n for n in nt.nodes if n.type=='OUTPUT_MATERIAL');t=N(nt,'ShaderNodeBsdfPrincipled');t.inputs['Base Color'].default_value=(.80,.10,.03,1) if m.name.startswith('dex') else (.013,.013,.016,1);t.inputs['Roughness'].default_value=.55
    g=N(nt,'ShaderNodeNewGeometry');x=N(nt,'ShaderNodeSeparateXYZ');L(g.outputs['Position'],x.inputs[0])
    def M(op,a,b=0):
        n=N(nt,'ShaderNodeMath',operation=op)
        for q,v in zip(n.inputs,(a,b)):
            if isinstance(v,(int,float)): q.default_value=v
            else: L(v,q)
        return n.outputs[0]
    e=M('POWER',M('ABSOLUTE',M('DIVIDE',x.outputs[0],.78)),2.4);z=M('SUBTRACT',x.outputs[2],M('ADD',top-.82,M('MULTIPLY',e,.62)));f=M('MULTIPLY',z,60);cl=N(nt,'ShaderNodeClamp');L(f,cl.inputs[0])
    mx=N(nt,'ShaderNodeMixShader');L(cl.outputs[0],mx.inputs[0]);L(t.outputs[0],mx.inputs[1]);L(b.outputs[0],mx.inputs[2]);L(mx.outputs[0],out.inputs['Surface']);return m
def light(loc,to,e,s,c):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=s;l.color=c;o=bpy.data.objects.new('l',l);bpy.context.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector(to)-Vector(loc)).to_track_quat('-Z','Y').to_euler()
def crown(up,sc=1):
    old=set(bpy.data.objects)
    gold,_,_=mat('gold',(1,.60,.16),.24,1);red,_,b=mat('gem',(.55,.0,.03),.05);b.inputs['Coat Weight'].default_value=1;b.inputs['Emission Color'].default_value=(.6,0,.02,1);b.inputs['Emission Strength'].default_value=.5
    vel,_,b=mat('velvet',(.16,.0,.03),.9);n=5;R=1;vs=[];fs=[];M=160
    for i in range(M):
        a=2*math.pi*i/M;t=(i*n/M)%1;pk=abs(2*t-1)**1.25;top=.42+.62*pk;fl=1+.13*pk
        for z,r in((-.02,1),(top,fl),(top,fl-.075),(-.02,.925)): vs.append((r*math.cos(a)*.82,r*math.sin(a)*.82,z))
    for i in range(M):
        j=(i+1)%M
        for e in range(4): fs.append((i*4+e,j*4+e,j*4+(e+1)%4,i*4+(e+1)%4))
    me=bpy.data.meshes.new('crown');me.from_pydata(vs,[],fs);o=bpy.data.objects.new('crown',me);bpy.context.collection.objects.link(o);me.materials.append(gold);bm=o.modifiers.new('b','BEVEL');bm.width=.018;bm.segments=3
    def tor(z,r,mr): bpy.ops.mesh.primitive_torus_add(location=(0,0,z),major_radius=r,minor_radius=mr,major_segments=96,minor_segments=20);bpy.context.object.data.materials.append(gold);bpy.ops.object.shade_smooth()
    tor(0,.80,.075);tor(.27,.80,.045)
    def ball(l,r,m,s=(1,1,1)): bpy.ops.mesh.primitive_uv_sphere_add(radius=r,location=l,segments=40,ring_count=20);u=bpy.context.object;u.scale=s;u.data.materials.append(m);bpy.ops.object.shade_smooth();return u
    for i in range(n):
        a=2*math.pi*i/n;ball((.82*1.13*math.cos(a),.82*1.13*math.sin(a),1.10),.095,gold)
    for i in range(10):
        a=2*math.pi*(i+.5)/10-math.pi/2;ball((.84*math.cos(a),.84*math.sin(a),.135),.072 if i%2 else .095,red,(1,1,.8))
    ball((0,0,.12),.76,vel,(1,1,.62))
    for o in set(bpy.data.objects)-old: o.scale*=sc;o.location=o.location*sc+Vector((0,0,up))
def shot(k):
    bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND');bg.inputs[0].default_value=(.35,.4,.5,1);bg.inputs[1].default_value=.28 if k!='vip' else .9
    if k=='star':
        bpy.ops.import_scene.gltf(filepath=os.path.join(H,'../../NorthStar/vfx_v3/mesh/PolarisCompass_v3.glb'));O=[o for o in bpy.data.objects if o.type=='MESH'];st,nt,b=mat('st',(.35,.62,.95),.18,.6);b.inputs['Emission Color'].default_value=(.10,.42,1,1);b.inputs['Emission Strength'].default_value=.55
        for o in O: o.data.materials.clear();o.data.materials.append(st)
        V=[o.matrix_world@v.co for o in O for v in o.data.vertices];lo=Vector(map(min,zip(*V)));hi=Vector(map(max,zip(*V)));print('STAR',lo,hi);c=(lo+hi)/2;R=max(hi-lo)/2*.92;th=hi
    elif k in PC:   # one bumper plate, turned a little so the thickness shows
        def lathe(P,m,M=128):
            vs=[];fs=[]
            for i in range(M):
                a=2*math.pi*i/M
                for r0,y in P: vs.append((r0*math.cos(a),y,r0*math.sin(a)))
            n=len(P)
            for i in range(M):
                j=(i+1)%M
                for e in range(n-1): fs.append((i*n+e,j*n+e,j*n+e+1,i*n+e+1))
            me=bpy.data.meshes.new('p');me.from_pydata(vs,[],fs);o=bpy.data.objects.new('p',me);bpy.context.collection.objects.link(o);me.materials.append(m)
            for q in me.polygons: q.use_smooth=True
            o.modifiers.new('e','EDGE_SPLIT').split_angle=.6;o.rotation_euler=(0,0,math.radians(-16));return o
        rb,_,b=mat('rubber',PC[k],.36);b.inputs['Coat Weight'].default_value=.35;b.inputs['Coat Roughness'].default_value=.25;st,_,_=mat('steel',(.62,.64,.68),.22,1)
        lathe([(.0,.20),(1,.20),(1.04,.16),(1.04,-.16),(1,-.20),(.80,-.20),(.77,-.115),(.0,-.115)],rb);lathe([(.80,-.202),(.785,-.206),(.77,-.13)],st);c=Vector((0,0,0));R=1.10;th=None
        light((-1.2,-6,3.4),c,360,3.2,(1,.98,.95))
    elif k!='vip':
        bpy.ops.import_scene.gltf(filepath=GLB);O=[o for o in bpy.data.objects if o.type=='MESH'];
        for o in O:
            n=o.name.split('_',1)[1].split('.')[0];q=POS[n.replace('Left','Right')];x=q[0]*(-1 if n.startswith('Left') else 1);w=[o.matrix_world@v.co for v in o.data.vertices];m=(Vector(map(min,zip(*w)))+Vector(map(max,zip(*w))))/2;o.location+=Vector((-x,q[2],q[1]))-m
        bpy.context.view_layer.update();V=[o.matrix_world@v.co for o in O for v in o.data.vertices];lo=Vector(map(min,zip(*V)));hi=Vector(map(max,zip(*V)));S=(hi.z-lo.z)/3
        T=next(o for o in O if 'UpperTorso' in o.name);tv=[T.matrix_world@v.co for v in T.data.vertices];tl=Vector(map(min,zip(*tv)));th=Vector(map(max,zip(*tv)));print('BOX',lo,hi,tl,th)
        sk=skin(k,S);tank,_,_=mat('tank',(.013,.013,.016),.55)
        for o in O:
            o.data.materials.clear();o.data.materials.append(tank if 'Torso' in o.name or 'UpperLeg' in o.name else sk)
            for p in o.data.polygons: p.use_smooth=True
            if o is T: o.data.materials.clear();o.data.materials.append(collar(skin(k,S),th.z))
        c=(tl+th)/2;hw=(th.x-tl.x);bpy.ops.mesh.primitive_cube_add(size=1);q=bpy.context.object;q.dimensions=(1.47,1.47,1.47);q.location=(0,0,th.z+.62);bpy.ops.object.transform_apply(scale=True);bm=q.modifiers.new('b','BEVEL');bm.width=.34;bm.segments=8;q.data.materials.append(sk)
        if k=='royal': crown(th.z+1.36,.80)
        for p in q.data.polygons: p.use_smooth=True
        c.z=th.z-.20;R=(hi.x-lo.x)*.5*.74;fr=-1 # front is -Y after gltf import when the body faces +Z in the file
    else:
        crown(0);c=Vector((0,0,.45));R=1.12;light((0,-6,1.2),c,420,4,(1,.96,.88));hw=1.6
        for x in bpy.data.objects:
            if x.type=='MESH': x.rotation_euler.z+=0
    s=R;light((c.x-2.2*s,c.y-3.2*s,c.z+2.6*s),c,(150 if k!='marble' else 260)*s*s,1.6*s,(1,.95,.88));light((c.x+3*s,c.y+1.7*s,c.z+1.4*s),c,520*s*s,1.1*s,RIM[k]);light((c.x-3*s,c.y+2*s,c.z+.9*s),c,430*s*s,1.1*s,RIM[k] if k!='marble' else (.6,.75,1));light((c.x,c.y-3*s,c.z-2.4*s),c,30*s*s,2*s,RIM[k])
    cd=bpy.data.cameras.new('c');cd.lens=70;cam=bpy.data.objects.new('c',cd);bpy.context.collection.objects.link(cam);d=70/36*2*R*(1.12 if k!='vip' else 1.22);a=math.radians(0 if k in PC or k in('vip','star') else -20 if k=='dex' else 22);cam.location=c+Vector((math.sin(a)*d,-math.cos(a)*d,d*(.30 if k=='vip' else 0 if k in PC else .05)));cam.rotation_euler=(c-cam.location).to_track_quat('-Z','Y').to_euler();sc.camera=cam
    r=sc.render;r.film_transparent=True;r.resolution_x=r.resolution_y=768;r.image_settings.file_format='PNG';r.image_settings.color_mode='RGBA';r.filepath=os.path.join(H,k+'.png')
    try: r.engine='CYCLES'
    except TypeError: pass
    sc.cycles.samples=72;sc.cycles.use_denoising=True;sc.view_settings.view_transform='Standard'
    try:
        p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='OPTIX';p.get_devices();[setattr(x,'use',x.type!='CPU') for x in p.devices];sc.cycles.device='GPU'
    except Exception as e: print('cpu',e)
    bpy.ops.render.render(write_still=True)
for k in sys.argv[sys.argv.index('--')+1:]: shot(k)
