# blender -b --factory-startup -P scene.py -- out.png line|back|close[:skin]   three PEOPLE wearing the skins, game camera distance
import bpy,sys,os,math,random,numpy as np
from mathutils import Vector
H=os.path.dirname(os.path.abspath(__file__));A=sys.argv[sys.argv.index('--')+1:];OUT,MODE=A[0],A[1]
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene
def N(nt,t,**k):
    n=nt.nodes.new(t);[setattr(n,a,v) for a,v in k.items()];return n
def plain(name,c,r=.6,bump=0):
    m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED');b.inputs['Base Color'].default_value=(*c,1);b.inputs['Roughness'].default_value=r
    if bump: z=N(nt,'ShaderNodeTexNoise');z.inputs['Scale'].default_value=bump;p=N(nt,'ShaderNodeBump');p.inputs['Strength'].default_value=.15;nt.links.new(z.outputs[0],p.inputs['Height']);nt.links.new(p.outputs[0],b.inputs['Normal'])
    return m
def worn(k,part):
    m=bpy.data.materials.new(k+part);m.use_nodes=True;nt=m.node_tree;L=nt.links.new;b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
    def im(f,cs): t=N(nt,'ShaderNodeTexImage');t.image=bpy.data.images.load(f'{H}/work/{k}_{part}_{f}.png');t.image.colorspace_settings.name=cs;return t.outputs[0]
    L(im('color','sRGB'),b.inputs['Base Color']);L(im('glow','Non-Color'),b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=3
    s=N(nt,'ShaderNodeSeparateColor');L(im('rmh','Non-Color'),s.inputs[0]);L(s.outputs[0],b.inputs['Roughness']);L(s.outputs[1],b.inputs['Metallic']);p=N(nt,'ShaderNodeBump');p.inputs['Strength'].default_value=.8;p.inputs['Distance'].default_value=.09;L(s.outputs[2],p.inputs['Height']);L(p.outputs[0],b.inputs['Normal']);return m
def tank(X):   # normal gym tank: cloth below a round neck with two straps, own skin above
    m=plain('tank',(.55,.54,.52),.8,60);nt=m.node_tree;L=nt.links.new;out=next(n for n in nt.nodes if n.type=='OUTPUT_MATERIAL');b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED');s=N(nt,'ShaderNodeBsdfPrincipled');s.inputs['Base Color'].default_value=(.78,.47,.27,1);s.inputs['Roughness'].default_value=.55
    x=N(nt,'ShaderNodeSeparateXYZ');g=N(nt,'ShaderNodeNewGeometry');L(g.outputs['Position'],x.inputs[0])
    def M(op,a,q=0):
        n=N(nt,'ShaderNodeMath',operation=op)
        for i,v in zip(n.inputs,(a,q)):
            if isinstance(v,(int,float)): i.default_value=v
            else: L(v,i)
        return n.outputs[0]
    ax=M('ABSOLUTE',M('SUBTRACT',x.outputs[0],X));neck=M('ADD',4.86,M('MULTIPLY',M('POWER',M('DIVIDE',ax,.62),2.6),.55));arm=M('SUBTRACT',1.02,M('MULTIPLY',M('MAXIMUM',M('SUBTRACT',4.95,x.outputs[2]),0),-2.2));cloth=M('MULTIPLY',M('LESS_THAN',x.outputs[2],neck),M('LESS_THAN',ax,arm))
    mx=N(nt,'ShaderNodeMixShader');L(cloth,mx.inputs[0]);L(s.outputs[0],mx.inputs[1]);L(b.outputs[0],mx.inputs[2]);L(mx.outputs[0],out.inputs['Surface']);return m
def hair(X,c,seed):
    m=plain('hair',c,.5);R=random.Random(seed)
    bpy.ops.mesh.primitive_cube_add(size=1,location=(X,.07,6.60));q=bpy.context.object;q.dimensions=(1.28,1.20,.46);bpy.ops.object.transform_apply(scale=True);v=q.modifiers.new('b','BEVEL');v.width=.2;v.segments=5;q.data.materials.append(m);bpy.ops.object.shade_smooth()
    bpy.ops.mesh.primitive_cube_add(size=1,location=(X,.42,6.30));q=bpy.context.object;q.dimensions=(1.27,.46,.95);bpy.ops.object.transform_apply(scale=True);v=q.modifiers.new('b','BEVEL');v.width=.16;v.segments=5;q.data.materials.append(m);bpy.ops.object.shade_smooth()
    for i in range(9):   # swept fringe
        bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,location=(X-.56+.14*i,-.50-.05*math.sin(i*.4),6.56+R.uniform(-.02,.03)));o=bpy.context.object;o.scale=(.15,.13,.24);o.rotation_euler=(.25,.55,0);o.data.materials.append(m);bpy.ops.object.shade_smooth()
    for i in range(14):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,location=(X-.48+.32*(i%4)+R.uniform(-.05,.05),-.32+.26*(i//4),6.80));o=bpy.context.object;o.scale=(.24,.34,.13);o.rotation_euler=(R.uniform(0,.2),R.uniform(-.1,.1),.35);o.data.materials.append(m);bpy.ops.object.shade_smooth()
def head(X):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(X,0,6.08));q=bpy.context.object;q.dimensions=(1.2,1.2,1.2);bpy.ops.object.transform_apply(scale=True);v=q.modifiers.new('b','BEVEL');v.width=.24;v.segments=8;q.data.materials.append(plain('skin',(.78,.47,.27),.55));bpy.ops.object.shade_smooth();ink=plain('ink',(.012,.010,.010),.4)
    for t in(-1,1): bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=16,location=(X+t*.17,-.598,6.17));o=bpy.context.object;o.scale=(.058,.006,.115);o.data.materials.append(ink)
    cu=bpy.data.curves.new('s','CURVE');cu.dimensions='3D';cu.bevel_depth=.024;p=cu.splines.new('POLY');p.points.add(24)
    for i,q in enumerate(p.points): t=math.radians(-132+84*i/24);q.co=(X+.32*math.cos(t),-.598,6.16+.32*math.sin(t),1)
    o=bpy.data.objects.new('s',cu);sc.collection.objects.link(o);cu.materials.append(ink)
def person(k,X,hc,seed):
    tk=tank(X);sh=plain('sh',(.030,.031,.038),.7,40)
    for f in sorted(os.listdir(H+'/work')):
        if not f.endswith('.npz'): continue
        n=f[:-4]
        if n=='Head': continue
        d=np.load(H+'/work/'+f);me=bpy.data.meshes.new(n);me.from_pydata(d['V'].tolist(),[],d['T'].tolist());u=me.uv_layers.new();u.data.foreach_set('uv',d['uv'].ravel());[setattr(p,'use_smooth',True) for p in me.polygons];o=bpy.data.objects.new(n,me);sc.collection.objects.link(o);o.location.x=X
        o.data.materials.append(tk if n=='UpperTorso' else sh if n in('LowerTorso','LeftUpperLeg','RightUpperLeg') else worn(k,n))
    hair(X,hc,seed);head(X)
def lamp(loc,to,e,s,c):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=s;l.color=c;o=bpy.data.objects.new('l',l);sc.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector(to)-Vector(loc)).to_track_quat('-Z','Y').to_euler()
K=('Inferno','Frostbite','BlackMarble');HC=((.030,.014,.008),(.10,.050,.020),(.012,.010,.010));only=MODE.split(':')[1] if ':' in MODE else None
for i,k in enumerate(K):
    if not only or only==k: person(k,0 if only else (i-1)*5.0,HC[i],i+3)
sg=1 if MODE!='back' else -1
lamp((-6,-9*sg,12),(0,0,3),1500,5,(1,.93,.84));lamp((9,-7*sg,7),(0,0,3),520,5,(.86,.92,1));lamp((0,9*sg,9),(0,0,3.5),1000,8,(1,.90,.78))
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;b=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND');b.inputs[0].default_value=(.16,.15,.145,1);b.inputs[1].default_value=1
bpy.ops.mesh.primitive_plane_add(size=80);bpy.context.object.data.materials.append(plain('floor',(.060,.058,.056),.55,8))
cd=bpy.data.cameras.new('c');c=bpy.data.objects.new('c',cd);sc.collection.objects.link(c);sc.camera=c;r=sc.render
if only: a,R,t,cd.lens,r.resolution_x,r.resolution_y=math.radians(28),9.2,(.1,0,4.55),50,1100,1100;h=5.4
else: a,R,t,cd.lens,r.resolution_x,r.resolution_y=math.radians(16 if sg>0 else 196),21,(0,0,3.3),45,1700,850;h=6.2
c.location=(math.sin(a)*R,-math.cos(a)*R,h);c.rotation_euler=(Vector(t)-c.location).to_track_quat('-Z','Y').to_euler()
r.engine='CYCLES';sc.cycles.samples=72;sc.cycles.use_denoising=True;sc.view_settings.view_transform='Standard';r.filepath=os.path.join(H,OUT)
p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='OPTIX';p.get_devices();[setattr(x,'use',x.type!='CPU') for x in p.devices];sc.cycles.device='GPU';bpy.ops.render.render(write_still=True)
