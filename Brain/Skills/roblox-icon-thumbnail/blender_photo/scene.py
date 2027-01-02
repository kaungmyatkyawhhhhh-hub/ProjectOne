import bpy,json,math,sys,os
from mathutils import Vector as V,Matrix as M
A=sys.argv[sys.argv.index('--')+1:];MODE=A[0];W,H,SP=int(A[1]),int(A[2]),int(A[3]);OUT=A[4]
G='C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/';HERE=os.path.dirname(os.path.abspath(__file__))+'/'
T=json.load(open('C:/Users/kaung/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8a77ca2e-88c8-4488-a221-ca3ac3b8e9a3/october_body/source/game/table.json'))
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;sc.render.engine='CYCLES'
def srgb(h):
    c=[int(h[i:i+2],16)/255 for i in(1,3,5)];return tuple(x/12.92 if x<=.04045 else((x+.055)/1.055)**2.4 for x in c)+(1,)
def mat(n,col,rough=.5,metal=0,**k):
    m=bpy.data.materials.new(n);m.use_nodes=True;b=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED');b.inputs['Base Color'].default_value=srgb(col);b.inputs['Roughness'].default_value=rough;b.inputs['Metallic'].default_value=metal
    for a,v in k.items():b.inputs[a.replace('_',' ')].default_value=v
    return m,m.node_tree,b
def noise(nt,scale,detail=6,co='Object'):
    t=nt.nodes.new('ShaderNodeTexCoord');n=nt.nodes.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=scale;n.inputs['Detail'].default_value=detail;nt.links.new(t.outputs[co],n.inputs['Vector']);return n.outputs[0]
def bump(nt,b,h,s,d=.02,prev=None):
    u=nt.nodes.new('ShaderNodeBump');u.inputs['Strength'].default_value=s;u.inputs['Distance'].default_value=d;nt.links.new(h,u.inputs['Height'])
    if prev:nt.links.new(prev,u.inputs['Normal'])
    nt.links.new(u.outputs[0],b.inputs['Normal']);return u.outputs[0]
def ramp(nt,src,lo,hi,a=.35,z=.65):
    r=nt.nodes.new('ShaderNodeMapRange');r.inputs['From Min'].default_value=a;r.inputs['From Max'].default_value=z;r.inputs['To Min'].default_value=lo;r.inputs['To Max'].default_value=hi;nt.links.new(src,r.inputs['Value']);return r.outputs[0]
def img(nt,f,data=False,scale=None,box=True):
    i=nt.nodes.new('ShaderNodeTexImage');i.image=bpy.data.images.load(f,check_existing=True)
    if data:i.image.colorspace_settings.name='Non-Color'
    if scale:
        t=nt.nodes.new('ShaderNodeTexCoord');p=nt.nodes.new('ShaderNodeMapping');p.inputs['Scale'].default_value=(scale,)*3;nt.links.new(t.outputs['Object'],p.inputs[0]);nt.links.new(p.outputs[0],i.inputs[0])
        if box:i.projection='BOX';i.projection_blend=.15
    return i
def skin(n='skin',face=None):
    m,nt,b=mat(n,'#E3AE86',.42,0,Subsurface_Weight=.22,Subsurface_Scale=.07,Coat_Weight=.12,Coat_Roughness=.28)
    b.inputs['Subsurface Radius'].default_value=(1,.38,.2)
    nt.links.new(ramp(nt,noise(nt,2.2),.30,.55),b.inputs['Roughness']);v=nt.nodes.new('ShaderNodeTexVoronoi');v.inputs['Scale'].default_value=46;t=nt.nodes.new('ShaderNodeTexCoord');nt.links.new(t.outputs['Object'],v.inputs['Vector'])
    p=bump(nt,b,v.outputs['Distance'],.16,.01);bump(nt,b,noise(nt,90),.12,.01,p)
    mx=nt.nodes.new('ShaderNodeMix');mx.data_type='RGBA';mx.inputs[6].default_value=srgb('#E3AE86');mx.inputs[7].default_value=srgb('#CF8B66');nt.links.new(ramp(nt,noise(nt,1.3,3),0,.55),mx.inputs[0]);out=mx.outputs[2]
    if face:
        g=nt.nodes.new('ShaderNodeTexCoord');q=nt.nodes.new('ShaderNodeMapping');q.inputs['Location'].default_value=(.5,.47,0);q.inputs['Scale'].default_value=(1/1.42,1/1.42,1/1.42)
        s=nt.nodes.new('ShaderNodeSeparateXYZ');c=nt.nodes.new('ShaderNodeCombineXYZ');nt.links.new(g.outputs['Object'],s.inputs[0]);nt.links.new(s.outputs[0],c.inputs[0]);nt.links.new(s.outputs[2],c.inputs[1]);nt.links.new(c.outputs[0],q.inputs[0])
        i=img(nt,HERE+f'face_{face}.png',True);i.extension='CLIP';nt.links.new(q.outputs[0],i.inputs[0])
        lt=nt.nodes.new('ShaderNodeMath');lt.operation='LESS_THAN';lt.inputs[1].default_value=-.1;nt.links.new(s.outputs[1],lt.inputs[0]);mu=nt.nodes.new('ShaderNodeMath');mu.operation='MULTIPLY';nt.links.new(lt.outputs[0],mu.inputs[0]);nt.links.new(i.outputs[0],mu.inputs[1])
        m2=nt.nodes.new('ShaderNodeMix');m2.data_type='RGBA';m2.inputs[7].default_value=(.006,.005,.005,1);nt.links.new(mu.outputs[0],m2.inputs[0]);nt.links.new(out,m2.inputs[6]);out=m2.outputs[2]
    nt.links.new(out,b.inputs['Base Color']);return m
def cloth(n,col,s):
    m,nt,b=mat(n,col,.82,0,Sheen_Weight=.35,Sheen_Roughness=.45)
    t=nt.nodes.new('ShaderNodeTexCoord');hs=[]
    for ax in('X','Z'):
        w=nt.nodes.new('ShaderNodeTexWave');w.bands_direction=ax;w.inputs['Scale'].default_value=s;w.inputs['Distortion'].default_value=.6;nt.links.new(t.outputs['Object'],w.inputs['Vector']);hs.append(w.outputs[1])
    a=nt.nodes.new('ShaderNodeMath');a.operation='MULTIPLY';nt.links.new(hs[0],a.inputs[0]);nt.links.new(hs[1],a.inputs[1])
    p=bump(nt,b,noise(nt,3.2,4),.35,.06);bump(nt,b,a.outputs[0],.35,.012,p)
    mx=nt.nodes.new('ShaderNodeMix');mx.data_type='RGBA';c=srgb(col);mx.inputs[6].default_value=c;mx.inputs[7].default_value=tuple(x*.55 for x in c[:3])+(1,);nt.links.new(ramp(nt,noise(nt,2.1,5),0,1),mx.inputs[0]);nt.links.new(mx.outputs[2],b.inputs['Base Color']);return m
def pbr(n,base,scale,tint=None,rough=None,nstr=1):
    m,nt,b=mat(n,'#808080',.6);c=img(nt,base+'_color.png',False,scale);o=c.outputs[0]
    if tint:
        x=nt.nodes.new('ShaderNodeMix');x.data_type='RGBA';x.blend_type='MULTIPLY';x.inputs[0].default_value=1;x.inputs[7].default_value=tint;nt.links.new(o,x.inputs[6]);o=x.outputs[2]
    nt.links.new(o,b.inputs['Base Color']);f=base+'_normal.png';u=nt.nodes.new('ShaderNodeNormalMap');u.inputs[0].default_value=nstr;nt.links.new(img(nt,f,True,scale).outputs[0],u.inputs[1]);nt.links.new(u.outputs[0],b.inputs['Normal'])
    nt.links.new(ramp(nt,noise(nt,.5),*(rough or(.35,.7))),b.inputs['Roughness']);return m
def box(n,loc,size,m,bev=.03,rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc,rotation=rot);o=bpy.context.object;o.name=n;o.scale=size;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bev:d=o.modifiers.new('b','BEVEL');d.width=bev;d.segments=4;o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons));o.modifiers.new('w','WEIGHTED_NORMAL')
    if m:o.data.materials.append(m)
    return o
def glb(f):
    old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=f);return[o for o in bpy.data.objects if o not in old]
# ---------- lifter
def R2B(p):return V((-p[0],p[2],p[1]))
def lifter(size,face,pose,top='#5A5D63',pants='#1E1E22'):
    t=T[str(size)];J=t['joint'];sk=skin('skin'+face);tp=cloth('top'+face,top,34);pn=cloth('pants'+face,pants,34);P={}
    for o in glb(f'C:/ObsidianOne/_upload october body/back 28 Dec/Avatar_o{size:02d}.glb'):
        if o.type!='MESH' or o.name.split('.')[0].endswith('_L'):bpy.data.objects.remove(o,do_unlink=True);continue
        n=o.name.split('.')[0].split('_',1)[1];o.data.materials.clear();o.data.materials.append(tp if n=='UpperTorso' else pn if('Leg' in n or n=='LowerTorso')else sk);d=o.modifiers.new('s','SUBSURF');d.levels=1;d.render_levels=1;P[n]=o
    shoe=mat('shoe'+face,'#0D0D0F',.38,0,Coat_Weight=.25)[0]
    for s,g in(('Right',1),('Left',-1)):
        for k,mm in(('Hand',sk),('Foot',shoe)):
            c=t['mid'][k];e=t['ext'][k];P[s+k]=box(s+k+face,R2B((c[0]*g,c[1],c[2])),(e[0],e[2],e[1]),mm,.13)
    # head + bacon hair
    vs=[];uv=[];cur=None;F={};
    for l in open('C:/Users/kaung/Downloads/baconhair.obj'):
        if l.startswith('v '):vs.append([float(x)for x in l.split()[1:4]])
        elif l.startswith('vt '):uv.append([float(x)for x in l.split()[1:3]])
        elif l[:2]=='g ':cur=l[2:].strip()
        elif l[:2]=='f ':F.setdefault(cur,[]).append([tuple(int(a or 0)for a in q.split('/')[:2])for q in l.split()[1:]])
    hm,nt,b=mat('hair'+face,'#8A4A20',.42,0,Coat_Weight=.2);i=img(nt,HERE+'hair.png');nt.links.new(i.outputs[0],b.inputs['Base Color']);w=nt.nodes.new('ShaderNodeTexNoise');w.inputs['Scale'].default_value=60;bump(nt,b,w.outputs[0],.25,.01)
    C=V((-20,4.475,14.5));nk=R2B((0,J['Neck'][1]+.575,J['Neck'][2]))
    for g,nm,mm in(('BaconHairBoy6','Head',skin('face'+face,face)),('Handle1','Hair',hm)):
        ids=sorted({q[0]for f in F[g]for q in f});mp={a:k for k,a in enumerate(ids)};me=bpy.data.meshes.new(nm);me.from_pydata([R2B(V(vs[a-1])-C)*(FL:=1) for a in ids],[],[[mp[q[0]]for q in f]for f in F[g]]);l=me.uv_layers.new();k=0
        for f in F[g]:
            for q in f:l.data[k].uv=uv[q[1]-1];k+=1
        o=bpy.data.objects.new(nm+face,me);sc.collection.objects.link(o);o.location=nk;me.materials.append(mm);me.polygons.foreach_set('use_smooth',[True]*len(me.polygons));P[nm]=o
        if nm=='Head':
            d=o.modifiers.new('w','WELD');d.merge_threshold=.002
    bpy.context.view_layer.update()
    # pose: rotation about joints, blender axes (x = pitch: + leans the top backwards, i.e. swings hands forward when hanging)
    Mx={}
    def j(k,s=1):q=J[k];return R2B((q[0]*s,q[1],q[2]))
    def rot(c,e):return M.Translation(c)@(M.Rotation(math.radians(e[2]),4,'Z')@M.Rotation(math.radians(e[1]),4,'Y')@M.Rotation(math.radians(e[0]),4,'X'))@M.Translation(-c)
    g=lambda k:pose.get(k,(0,0,0));base=M.Translation(V(pose.get('at',(0,0,0))))
    Mx['LowerTorso']=base@rot(j('Hip')*0+V((0,j('Hip').y,j('Hip').z)),g('Root'));Mx['UpperTorso']=Mx['LowerTorso']@rot(j('Waist'),g('Waist'));Mx['Head']=Mx['Hair']=Mx['UpperTorso']@rot(j('Neck'),g('Neck'))
    for s,q in(('Right',1),('Left',-1)):
        f=lambda e:(e[0],e[1]*q,e[2]*q)
        for par,ch,jn in(('UpperTorso',s+'UpperArm','Shoulder'),(s+'UpperArm',s+'LowerArm','Elbow'),(s+'LowerArm',s+'Hand','Wrist'),('LowerTorso',s+'UpperLeg','Hip'),(s+'UpperLeg',s+'LowerLeg','Knee'),(s+'LowerLeg',s+'Foot','Ankle')):Mx[ch]=Mx[par]@rot(j(jn,q),f(g(jn)))
    lo=min((Mx['RightFoot']@P['RightFoot'].matrix_world@V(c)).z for c in P['RightFoot'].bound_box);dz=M.Translation((0,0,.26-lo))
    for n,o in P.items():o.matrix_world=dz@Mx[n]@o.matrix_world
    h=dz@Mx['RightHand']@R2B((t['mid']['Hand'][0],t['mid']['Hand'][1]-.25,t['mid']['Hand'][2]));return h,P
def bar(y,z,x=0,n=4,bend=0):
    for o in glb(G+'Bars/mesh/Bar_T1_GYMBAR.glb'):o.location+=V((x,y,z));
    pm,nt,b=mat('plate%d'%len(bpy.data.materials),'#0F3F8F',.55);i=img(nt,G+'Plates/tex/bumper_45.png');mm=nt.nodes.new('ShaderNodeMix');mm.data_type='RGBA';mm.inputs[6].default_value=srgb('#123E86');mm.inputs[7].default_value=srgb('#E8E6DF');nt.links.new(ramp(nt,i.outputs[0],0,1,.3,.6),mm.inputs[0]);nt.links.new(mm.outputs[2],b.inputs['Base Color']);nt.links.new(ramp(nt,noise(nt,5),.3,.62),b.inputs['Roughness']);bump(nt,b,noise(nt,60),.15,.01)
    src=[o for o in glb(G+'Plates/mesh/GymArcPlate_45.glb')if o.type=='MESH'][0];src.data.materials.clear();src.data.materials.append(pm)
    import random;random.seed(4)
    for s in(1,-1):
        for k in range(n):
            o=src.copy();sc.collection.objects.link(o);o.rotation_mode='XYZ';o.scale=(2.2,)*3;o.rotation_euler=(random.uniform(0,6.28),0,0 if s>0 else math.pi);o.location=(x+s*(3.26+.19*k),y,z)
    bpy.data.objects.remove(src)
# ---------- gym
MP=G+'Architecture/maps/'
import shutil
fl=pbr('floor',MP+'antislip_rubber',.22,(.42,.42,.45,1),(.12,.42));wood=pbr('wood',MP+'bench_timber',.16,(.62,.46,.33,1),(.12,.4))
brick=pbr('brick',MP+'dark_brick',.14,(1.25,.55,.4,1),(.55,.9),1.4);steel=mat('steel','#3A3D42',.34,.85)[0];ceil=mat('ceil','#0B0A0A',.8)[0]
box('floor',(0,4,-.5),(60,40,1),fl,0);box('plat',(0,0,.06),(13,7.4,.34),wood,.03);box('padL',(-4.4,0,.07),(3.6,7.2,.36),fl,.03);box('padR',(4.4,0,.07),(3.6,7.2,.36),fl,.03)
box('wall',(0,15,7),(60,1,16),brick,0);box('ceil',(0,4,13.2),(60,40,.4),ceil,0)
for x in(-14,-5,4,13):box('beam',(x,4,12.6),(.7,40,.9),wood,.05)
def area(loc,to,size,e,col,sy=None):
    l=bpy.data.lights.new('a','AREA');l.energy=e;l.size=size;l.color=col
    if sy:l.shape='RECTANGLE';l.size_y=sy
    o=bpy.data.objects.new('a',l);sc.collection.objects.link(o);o.location=loc;o.rotation_euler=(V(to)-V(loc)).to_track_quat('-Z','Y').to_euler();return o
bulb=mat('bulb','#000000')[0];bb=next(x for x in bulb.node_tree.nodes if x.type=='BSDF_PRINCIPLED');bb.inputs['Emission Color'].default_value=(1,.72,.42,1);bb.inputs['Emission Strength'].default_value=45
for x in(-11,-5.5,0,5.5,11):
    for y in(6,11):
        bpy.ops.mesh.primitive_cone_add(radius1=.75,radius2=.25,depth=.8,location=(x,y,9.1));bpy.context.object.data.materials.append(steel)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=.3,location=(x,y,8.75));bpy.context.object.data.materials.append(bulb);box('c',(x,y,11.2),(.05,.05,3.6),steel,0)
        l=bpy.data.lights.new('p','SPOT');l.energy=520;l.spot_size=1.7;l.spot_blend=.9;l.color=(1,.74,.48);l.shadow_soft_size=.3;o=bpy.data.objects.new('p',l);sc.collection.objects.link(o);o.location=(x,y,8.4)
def place(f,loc,h,rz=0):
    obs=glb(f);bpy.context.view_layer.update();bad=[o for o in obs if (o.matrix_world@(sum((V(c)for c in o.bound_box),V())/8)).length>20];obs=[o for o in obs if o not in bad];[bpy.data.objects.remove(o,do_unlink=True)for o in bad];pts=[o.matrix_world@V(c)for o in obs if o.type=='MESH'for c in o.bound_box];lo=V([min(p[i]for p in pts)for i in range(3)]);hi=V([max(p[i]for p in pts)for i in range(3)]);s=h/(hi.z-lo.z);print('place',os.path.basename(f),lo,hi,len(obs),[o.parent and o.parent.name for o in obs][:3]);X=M.Translation(loc)@M.Rotation(rz,4,'Z')@M.Scale(s,4)@M.Translation(-V(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z)))
    for o in obs:
        if o.parent is None or o.parent not in obs:o.matrix_world=X@o.matrix_world
        if o.type=='MESH':o.data.materials.clear();o.data.materials.append(steel)
for x in(-7.5,7.5):place(G+'PowerRack/PowerRack.glb',(x,9.5,0),7.8)
place(G+'Dumbbells/DumbbellRack.glb',(0,13,0),3.6)
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.05,.06,.08,1);w.node_tree.nodes['Background'].inputs[1].default_value=.35
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c'));sc.collection.objects.link(cam);sc.camera=cam
def aim(loc,to,lens,foc,fs):cam.location=loc;cam.rotation_euler=(V(to)-V(loc)).to_track_quat('-Z','Y').to_euler();cam.data.lens=lens;cam.data.dof.use_dof=True;cam.data.dof.focus_distance=foc;cam.data.dof.aperture_fstop=fs
if MODE=='strong':
    h,P=lifter(22,'smile',dict(Shoulder=(-20,-3,0),Elbow=(-6,0,0),Neck=(4,0,0),Waist=(3,0,0),Hip=(0,-4,0),Ankle=(0,4,0)));bar(h.y,h.z)
    area((-4.5,-7,9.5),(0,0,4.9),2.2,900,(1,.95,.88));area((7.5,4.5,7.5),(0,0,4.8),2,1900,(1,.62,.30),6);area((-7.5,4.5,7),(0,0,4.5),2,1300,(.60,.76,1),6);area((2,-10,1.4),(0,0,3.2),5,60,(1,.9,.8))
    aim((-1.5,-9.6,1.5),(-.05,0,4.35),35,9.3,.2)
else:
    h,P=lifter(1,'sad',dict(Root=(60,0,0),Hip=(-105,-5,0),Knee=(62,0,0),Ankle=(-17,5,0),Shoulder=(-54,-2,0),Neck=(-46,0,0),at=(0,0,0)));print('hand',h);bar(h.y,1.37,n=4)
    area((-3,-10,6.5),(0,-1,3),3,620,(.90,.95,1));area((6,5,7),(0,0,3),2,420,(.7,.84,1),5)
    aim((1.7,-13.2,2.0),(0,-.6,3.55),40,11.6,.2)
print('hand',h)
sc.render.resolution_x,sc.render.resolution_y=W,H;sc.render.resolution_percentage=100;sc.cycles.samples=SP;sc.cycles.use_adaptive_sampling=True;sc.cycles.use_denoising=True;sc.cycles.max_bounces=6;sc.cycles.sample_clamp_indirect=6
try:sc.view_settings.view_transform='AgX';sc.view_settings.look='AgX - Medium High Contrast'
except Exception as e:print(e)
p=bpy.context.preferences.addons['cycles'].preferences
for t in('OPTIX','CUDA'):
    try:p.compute_device_type=t;p.get_devices();[setattr(d,'use',d.type==t)for d in p.devices];sc.cycles.device='GPU';break
    except Exception as e:print(e)
sc.render.image_settings.file_format='PNG';sc.render.filepath=OUT;bpy.ops.render.render(write_still=True)
