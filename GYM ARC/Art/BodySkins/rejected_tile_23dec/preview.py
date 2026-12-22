# the skins on the LIVE stage-25 body: one seamless tile per skin on every bare part (MaterialVariant, box projection)
# blender -b --factory-startup -P preview.py -- <out.png> [angle]
import bpy,sys,os,math,numpy as np
from mathutils import Vector
H=os.path.dirname(os.path.abspath(__file__));A=sys.argv[sys.argv.index('--')+1:];OUT=A[0];ANG=float(A[1]) if len(A)>1 else 24;TILE=2.4
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene
PS={l.split(':')[0]:l.split(':')[1:3] for l in open(H+'/live/pos25.txt').read().strip().split('|')};V=lambda s:np.array([float(x) for x in s.split(',')])
def N(nt,t,**k):
    n=nt.nodes.new(t);[setattr(n,a,v) for a,v in k.items()];return n
def mat(name,skin,sheet,glow,cloth=None,X0=0):
    m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED');L=nt.links.new
    if skin is None: b.inputs['Base Color'].default_value=(*cloth,1);b.inputs['Roughness'].default_value=.7;return m
    co=N(nt,'ShaderNodeTexCoord');box=sheet=='Tile'
    if box: mp=N(nt,'ShaderNodeMapping');mp.inputs['Scale'].default_value=(1/TILE,)*3;L(co.outputs['Object'],mp.inputs[0]);src=mp.outputs[0]
    else: src=co.outputs['UV']
    def im(f,cs):
        t=N(nt,'ShaderNodeTexImage');t.image=bpy.data.images.load(f'{H}/out/{skin}_{sheet}_{f}.png');t.image.colorspace_settings.name=cs
        if box: t.projection='BOX';t.projection_blend=.25
        L(src,t.inputs[0]);return t.outputs[0]
    c=im('color','sRGB');L(c,b.inputs['Base Color']);L(im('rough','Non-Color'),b.inputs['Roughness']);L(im('metal','Non-Color'),b.inputs['Metallic'])
    mu=N(nt,'ShaderNodeMath',operation='MULTIPLY');L(im('glow','Non-Color'),mu.inputs[0]);mu.inputs[1].default_value=glow;L(c,b.inputs['Emission Color']);L(mu.outputs[0],b.inputs['Emission Strength'])
    nm=N(nt,'ShaderNodeNormalMap');L(im('normal','Non-Color'),nm.inputs['Color']);L(nm.outputs[0],b.inputs['Normal'])
    if cloth:   # neckline: skin above, tank below
        out=next(n for n in nt.nodes if n.type=='OUTPUT_MATERIAL');t=N(nt,'ShaderNodeBsdfPrincipled');t.inputs['Base Color'].default_value=(*cloth,1);t.inputs['Roughness'].default_value=.7
        x=N(nt,'ShaderNodeSeparateXYZ');g=N(nt,'ShaderNodeNewGeometry');L(g.outputs['Position'],x.inputs[0])
        def M(op,a,q=0):
            n=N(nt,'ShaderNodeMath',operation=op)
            for i,v in zip(n.inputs,(a,q)):
                if isinstance(v,(int,float)): i.default_value=v
                else: L(v,i)
            return n.outputs[0]
        e=M('POWER',M('ABSOLUTE',M('DIVIDE',M('SUBTRACT',x.outputs[0],X0),.80)),2.4);z=M('SUBTRACT',x.outputs[2],M('ADD',4.72,M('MULTIPLY',e,.55)));cl=N(nt,'ShaderNodeClamp');L(M('MULTIPLY',z,60),cl.inputs[0]);mx=N(nt,'ShaderNodeMixShader');L(cl.outputs[0],mx.inputs[0]);L(t.outputs[0],mx.inputs[1]);L(b.outputs[0],mx.inputs[2]);L(mx.outputs[0],out.inputs['Surface'])
    return m
GLOW=dict(Inferno=2.6,Frostbite=1.4,BlackMarble=.8);RIM=dict(Inferno=(1,.28,.06),Frostbite=(.3,.75,1),BlackMarble=(1,.75,.35))
def body(k,X):
    cl=(.010,.010,.012);tl=mat(k+'t',k,'Tile',GLOW[k]);tk=mat(k+'n',k,'Tile',GLOW[k],(.62,.61,.58),X);ck=mat(k+'c',None,None,0,(.027,.027,.034))
    for n,(p,s) in PS.items():
        if n=='HumanoidRootPart': continue
        p,s=V(p),V(s);p[1]-=.24*(n=='Head');f=f'{H}/live/GS25_{n}.npz';mir=1
        if not os.path.exists(f): f=f"{H}/live/GS25_{n.replace('Left','#').replace('Right','Left').replace('#','Right')}.npz";mir=-1
        d=np.load(f);P=d['P']*s*[mir,1,1];F=d['F'] if mir>0 else d['F'][:,::-1];me=bpy.data.meshes.new(n);Q=np.stack([-P[:,0],P[:,2],P[:,1]],-1) # Roblox x,y,z(-front) -> Blender (front = -y)
        me.from_pydata(Q.tolist(),[],F.tolist());uv=me.uv_layers.new();li=np.zeros(len(me.loops),int);me.loops.foreach_get('vertex_index',li);u=d['uv'][li].copy();u[:,1]=1-u[:,1];uv.data.foreach_set('uv',u.ravel())
        import bmesh;bm=bmesh.new();bm.from_mesh(me);bm.normal_update();bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me)
        try: me.normals_split_custom_set_from_vertices([(0,0,0)]*len(me.vertices))
        except Exception: pass
        o=bpy.data.objects.new(n,me);sc.collection.objects.link(o);o.location=(X-p[0],p[2],p[1]);[setattr(q,'use_smooth',True) for q in me.polygons]
        w=o.modifiers.new('w','WELD');w.merge_threshold=1e-4
        o.data.materials.append(tk if n=='UpperTorso' else ck if n in('LowerTorso','LeftUpperLeg','RightUpperLeg') else tl)
        if n in('LeftUpperLeg','RightUpperLeg','LowerTorso'): pass
def lamp(loc,to,e,s,c):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=s;l.color=c;o=bpy.data.objects.new('l',l);sc.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector(to)-Vector(loc)).to_track_quat('-Z','Y').to_euler()
for i,k in enumerate(('Inferno','Frostbite','BlackMarble')):
    X=(i-1)*5.6;body(k,X);lamp((X+3,4,6),(X,0,3.4),300,2,RIM[k]);lamp((X-3,4,4),(X,0,3.4),220,2,RIM[k])
lamp((-6,-10,11),(0,0,3),1500,6,(1,.95,.88));lamp((8,-9,6),(0,0,3),500,6,(.8,.88,1))
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;b=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND');b.inputs[0].default_value=(.05,.055,.065,1);b.inputs[1].default_value=1
bpy.ops.mesh.primitive_plane_add(size=60);bpy.context.object.data.materials.append(mat('floor',None,None,0,(.03,.03,.034)))
cd=bpy.data.cameras.new('c');cd.lens=50;c=bpy.data.objects.new('c',cd);sc.collection.objects.link(c);sc.camera=c;a=math.radians(ANG);R=24.5;c.location=(math.sin(a)*R,-math.cos(a)*R,5);c.rotation_euler=(Vector((0,0,3.35))-c.location).to_track_quat('-Z','Y').to_euler()
r=sc.render;r.resolution_x,r.resolution_y=1500,800;r.engine='CYCLES';sc.cycles.samples=64;sc.cycles.use_denoising=True;sc.view_settings.view_transform='Standard';r.filepath=os.path.join(H,OUT)
p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='OPTIX';p.get_devices();[setattr(x,'use',x.type!='CPU') for x in p.devices];sc.cycles.device='GPU';bpy.ops.render.render(write_still=True)
