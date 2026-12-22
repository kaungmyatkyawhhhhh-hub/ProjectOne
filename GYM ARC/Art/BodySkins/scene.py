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
def worn(k,sheet):   # same sum as Roblox: own skin colour under the see-through part of the colour map, glow = colour x mask x strength
    m=bpy.data.materials.new(k+sheet);m.use_nodes=True;nt=m.node_tree;L=nt.links.new;b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
    def im(f,cs):
        t=N(nt,'ShaderNodeTexImage');t.image=bpy.data.images.load(f'{H}/kit/{k}/{sheet}_{f}.png');t.image.colorspace_settings.name=cs;t.image.alpha_mode='CHANNEL_PACKED';return t
    c=im('color','sRGB');x=N(nt,'ShaderNodeMix',data_type='RGBA');I=[s for s in x.inputs if s.type=='RGBA'];L(c.outputs[1],x.inputs[0]);I[0].default_value=(.78,.47,.27,1);L(c.outputs[0],I[1]);co=next(s for s in x.outputs if s.type=='RGBA');L(co,b.inputs['Base Color']);L(co,b.inputs['Emission Color'])
    g=N(nt,'ShaderNodeMath',operation='MULTIPLY');L(im('glow','Non-Color').outputs[0],g.inputs[0]);g.inputs[1].default_value=dict(Inferno=2.6,Frostbite=1,BlackMarble=1)[k];L(g.outputs[0],b.inputs['Emission Strength'])
    L(im('rough','Non-Color').outputs[0],b.inputs['Roughness'])
    if os.path.exists(f'{H}/kit/{k}/{sheet}_metal.png'): L(im('metal','Non-Color').outputs[0],b.inputs['Metallic'])
    p=N(nt,'ShaderNodeNormalMap');L(im('normal','Non-Color').outputs[0],p.inputs['Color']);L(p.outputs[0],b.inputs['Normal']);return m
def body(st):   # part -> (corner positions, corner uv or None, sheet or None), Blender axes. 25 / 8 = the bodies' test build, 0 = the plain stock body
    q=np.load(H+'/kit/stock.npz');o={};fl=lambda P,U:(P[:,::-1]*[-1,1,1],U[:,::-1])
    if st:
        G=H+'/../BodyAI/out/stock_grow_20dec/r54/';d=np.load(G+f"body_{dict([(25,'y'),(8,'h')])[st]}.npz");u=np.load(G+'bare_y.npz')
        for n in[k[:-2] for k in d.files if k.endswith('_F') and k!='Head_F']:
            V=d[n+'_V'];P=np.stack([V[:,0],-V[:,2],V[:,1]],-1)[d[n+'_F']];s=n.replace('Left','').replace('Right','');w=s in('UpperArm','LowerArm','LowerLeg') and not(st==8 and s=='LowerLeg');o[n]=(P,(u[s+'_UV'][:,::-1] if n[0]=='L' else u[s+'_UV']) if w else None,s if w else None)
        a,l=o['LeftLowerArm'][0],o['LeftLowerLeg'][0];k=dict([(25,1.35),(8,1.12)])[st];hx=(a[...,0].max()+a[...,0].min())/2;fx=(l[...,0].max()+l[...,0].min())/2
        for n,cx,z in(('Hand',hx,a[...,2].min()-.51*k),('Foot',fx,0)):
            P=q[n+'_P']*k;P=P-[(P[...,0].max()+P[...,0].min())/2,0,P[...,2].min()]+[cx,0,z];o['Left'+n]=(P,q[n+'_UV'],'Stock');o['Right'+n]=(*fl(P,q[n+'_UV']),'Stock')
        return o,d['Head_V'][:,1].min()
    for n in('UpperArm','LowerArm','Hand','LowerLeg','Foot'): o['Left'+n]=(q[n+'_P'],q[n+'_UV'],'Stock');o['Right'+n]=(*fl(q[n+'_P'],q[n+'_UV']),'Stock')
    V=[];F={};c=0
    for L in open('C:/Users/kaung/Downloads/robloxian2.obj'):
        if L.startswith('v '): V.append([float(x) for x in L.split()[1:4]])
        elif L[0] in 'go': c=int(L.split()[1].replace('Robloxian2export',''))
        elif L.startswith('f '): t=[int(x.split('/')[0])-1 for x in L.split()[1:]];[F.setdefault(c,[]).append((t[0],t[i],t[i+1])) for i in range(1,len(t)-1)]
    V=np.array(V)-[0,32.346,-250.05]
    for i,n in{1:'RightUpperLeg',4:'LeftUpperLeg',13:'LowerTorso',14:'UpperTorso'}.items(): o[n]=(np.stack([V[:,0],V[:,2],V[:,1]],-1)[np.array(F[i])],None,None)
    return o,3.96
def tank(X,kx,kz,dz):   # normal gym tank: cloth below a round neck with two straps, own skin above
    m=plain('tank',(.55,.54,.52),.8,60);nt=m.node_tree;L=nt.links.new;out=next(n for n in nt.nodes if n.type=='OUTPUT_MATERIAL');b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED');s=N(nt,'ShaderNodeBsdfPrincipled');s.inputs['Base Color'].default_value=(.78,.47,.27,1);s.inputs['Roughness'].default_value=.55
    x=N(nt,'ShaderNodeSeparateXYZ');g=N(nt,'ShaderNodeNewGeometry');L(g.outputs['Position'],x.inputs[0])
    def M(op,a,q=0):
        n=N(nt,'ShaderNodeMath',operation=op)
        for i,v in zip(n.inputs,(a,q)):
            if isinstance(v,(int,float)): i.default_value=v
            else: L(v,i)
        return n.outputs[0]
    ax=M('DIVIDE',M('ABSOLUTE',M('SUBTRACT',x.outputs[0],X)),kx);zz=M('DIVIDE',M('SUBTRACT',x.outputs[2],dz),kz);neck=M('ADD',4.86,M('MULTIPLY',M('POWER',M('DIVIDE',ax,.62),2.6),.55));arm=M('SUBTRACT',1.02,M('MULTIPLY',M('MAXIMUM',M('SUBTRACT',4.95,zz),0),-2.2));cloth=M('MULTIPLY',M('LESS_THAN',zz,neck),M('LESS_THAN',ax,arm))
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
def person(k,X,hc,seed,st=25):
    o,hz=body(st);T=o['UpperTorso'][0];top,w=T[...,2].max(),T[...,0].max();kz=(top-T[...,2].min())/2.94;tk=tank(X,w/1.75,kz,top-5.54*kz);sh=plain('sh',(.030,.031,.038),.7,40);wm={}
    for n,(P,U,s) in o.items():
        q,inv=np.unique(np.round(P.reshape(-1,3),4),axis=0,return_inverse=True);F=inv.reshape(-1,3);good=(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2]);F=F[good];me=bpy.data.meshes.new(n);me.from_pydata(q.tolist(),[],F.tolist())
        if U is not None: me.uv_layers.new().data.foreach_set('uv',U[good].ravel())
        [setattr(p,'use_smooth',True) for p in me.polygons];ob=bpy.data.objects.new(n,me);sc.collection.objects.link(ob);ob.location.x=X
        if st==0 or s=='Stock':
            C=bpy.context;C.view_layer.objects.active=ob;ob.select_set(True);bpy.ops.object.shade_auto_smooth(angle=math.radians(50));ob.select_set(False)
        if s and s not in wm: wm[s]=worn(k,s)
        ob.data.materials.append(tk if n=='UpperTorso' else wm[s] if s else sh if n!='LowerTorso' and 'UpperLeg' in n or n=='LowerTorso' else plain('skin',(.78,.47,.27),.55))
    before=set(bpy.data.objects);hair(X,hc,seed);head(X);up=hz-5.48+.0
    for ob in set(bpy.data.objects)-before: ob.location.z+=up
def lamp(loc,to,e,s,c):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=s;l.color=c;o=bpy.data.objects.new('l',l);sc.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector(to)-Vector(loc)).to_track_quat('-Z','Y').to_euler()
K=('Inferno','Frostbite','BlackMarble');HC=((.030,.014,.008),(.10,.050,.020),(.012,.010,.010));only=MODE.split(':')[1] if ':' in MODE else None;ST=int(A[2]) if len(A)>2 else 25
for i,k in enumerate(K):
    if not only or only==k: person(k,0 if only else (i-1)*(7.4 if ST else 4.4),HC[i],i+3,ST)
sg=1 if MODE!='back' else -1
lamp((-6,-9*sg,12),(0,0,3),1500,5,(1,.93,.84));lamp((9,-7*sg,7),(0,0,3),520,5,(.86,.92,1));lamp((0,9*sg,9),(0,0,3.5),1000,8,(1,.90,.78))
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;b=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND');b.inputs[0].default_value=(.16,.15,.145,1);b.inputs[1].default_value=1
bpy.ops.mesh.primitive_plane_add(size=80);bpy.context.object.data.materials.append(plain('floor',(.060,.058,.056),.55,8))
cd=bpy.data.cameras.new('c');c=bpy.data.objects.new('c',cd);sc.collection.objects.link(c);sc.camera=c;r=sc.render
if only: a,R,t,cd.lens,r.resolution_x,r.resolution_y=math.radians(24),10.5,(.4,0,3.9),50,1100,1100;h=5.4
elif ST==0: a,R,t,cd.lens,r.resolution_x,r.resolution_y=math.radians(14),17,(0,0,2.55),45,1700,850;h=4.4
else: a,R,t,cd.lens,r.resolution_x,r.resolution_y=math.radians(16 if sg>0 else 196),27,(0,0,3.2),45,1700,850;h=6.2
if MODE.startswith('hand'): a,R,t,cd.lens,r.resolution_x,r.resolution_y,h=math.radians(20),5.2,(1.45,0,2.1),50,1000,850,2.9
c.location=(math.sin(a)*R,-math.cos(a)*R,h);c.rotation_euler=(Vector(t)-c.location).to_track_quat('-Z','Y').to_euler()
r.engine='CYCLES';sc.cycles.samples=72;sc.cycles.use_denoising=True;sc.view_settings.view_transform='Standard';r.filepath=os.path.join(H,OUT)
p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='OPTIX';p.get_devices();[setattr(x,'use',x.type!='CPU') for x in p.devices];sc.cycles.device='GPU';bpy.ops.render.render(write_still=True)
