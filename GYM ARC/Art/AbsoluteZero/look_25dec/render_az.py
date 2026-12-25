# blender -b -P render_az.py -- OUT.png IDEA(halo|wings) YAW [none]   Offline picture only: nothing uploaded, nothing in the game.
# Existing 3D only: AbsoluteZeroHalo.glb, the ice shards of AbsoluteZeroVFX.glb, a stock-size body, the stock head and bacon hair.
import bpy,sys,glob,math,random,os
from mathutils import Vector,Matrix
a=sys.argv[sys.argv.index('--')+1:];OUT,IDEA,YAW=a[0],a[1],float(a[2])
A='C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/'
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;random.seed(4)
lin=lambda c:c/12.92 if c<.04045 else((c+.055)/1.055)**2.4
def hx(h):return tuple(lin(int(h[i:i+2],16)/255) for i in(0,2,4))+(1,)
def mat(n,col,rough=.55,em=0,alpha=1,emc=None):
    m=bpy.data.materials.new(n);m.use_nodes=True;b=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value=hx(col);b.inputs['Roughness'].default_value=rough;b.inputs['Alpha'].default_value=alpha
    b.inputs['Emission Color'].default_value=hx(emc or col);b.inputs['Emission Strength'].default_value=em
    if alpha<1:
        m.surface_render_method='BLENDED';m.use_transparency_overlap=False
    return m
SKIN,TOP,PANT,SHOE=mat('skin','E8B98C'),mat('top','56575C',.7),mat('pant','17181B',.7),mat('shoe','0E0F11',.4)
def obj(f,**k):
    n=set(S.objects);bpy.ops.wm.obj_import(filepath=f,**k);return[o for o in S.objects if o not in n]
def paint(o,m):o.data.materials.clear();o.data.materials.append(m)
for f in glob.glob(A+'BodyMid/sdf/r15v26/gs00_*.obj'):
    o=obj(f,forward_axis='Y',up_axis='Z')[0];n=o.name
    paint(o,TOP if 'UpperTorso' in n else SKIN if('Arm' in n or 'Hand' in n) else SHOE if 'Foot' in n else PANT)
    for p in o.data.polygons:p.use_smooth=True
bpy.context.view_layer.update()
hd=obj(A+'BodyAI/head.obj',forward_axis='NEGATIVE_Z',up_axis='Y')[0];paint(hd,SKIN);hd.location.z=3.98
for p in hd.data.polygons:p.use_smooth=True
# hair: only the hair handle of the bacon model
h=obj('C:/Users/kaung/Downloads/baconhair.obj',forward_axis='NEGATIVE_Z',up_axis='Y')[0]
bpy.ops.object.select_all(action='DESELECT');h.select_set(True);bpy.context.view_layer.objects.active=h
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.separate(type='MATERIAL');bpy.ops.object.mode_set(mode='OBJECT')
hs=[o for o in bpy.context.selected_objects];hair=None
for o in hs:
    v=[o.matrix_world@w.co for w in o.data.vertices];lo=[min(p[i] for p in v) for i in range(3)];hi=[max(p[i] for p in v) for i in range(3)]
    nm=o.data.materials[0].name if o.data.materials else '?';print('PIECE',o.name,nm,[round(x,2) for x in lo],[round(x,2) for x in hi])
    if nm.startswith('Handle1'):hair=(o,lo,hi)
    else:bpy.data.objects.remove(o)
o,lo,hi=hair;k=1.66/(hi[0]-lo[0]);c=[(lo[i]+hi[i])/2 for i in range(3)]
FL=float(os.environ.get('HAIRFLIP','180'))
o.matrix_world=Matrix.Translation((0,-.02,3.98+1.42))@Matrix.Rotation(math.radians(FL),4,'Z')@Matrix.Scale(k,4)@Matrix.Translation((-c[0],-c[1],-hi[2]))@o.matrix_world
hm=mat('hair','7A3B17',.5);N=hm.node_tree;b=next(x for x in N.nodes if x.type=='BSDF_PRINCIPLED')
t=N.nodes.new('ShaderNodeTexNoise');t.inputs['Scale'].default_value=2.2;r=N.nodes.new('ShaderNodeValToRGB');r.color_ramp.elements[0].position=.35;r.color_ramp.elements[1].position=.68;r.color_ramp.elements[0].color=hx('4A1F0C');r.color_ramp.elements[1].color=hx('B5622A')
N.links.new(t.outputs[0],r.inputs[0]);N.links.new(r.outputs[0],b.inputs['Base Color']);paint(o,hm)
# face: stock smile
FM=mat('face','15100E',.6)
def tube(pts,rad):
    cu=bpy.data.curves.new('t','CURVE');cu.dimensions='3D';cu.bevel_depth=rad;s=cu.splines.new('POLY');s.points.add(len(pts)-1)
    for p,q in zip(s.points,pts):p.co=(*q,1)
    cu.use_fill_caps=True;cu.materials.append(FM);S.collection.objects.link(bpy.data.objects.new('t',cu))
hy=-.6;hz=4.58
tube([(.27*t,hy+.02*t*t,hz-.13-.14*(1-t*t)) for t in[i/8-1 for i in range(17)]],.02)
for s in(-1,1):tube([(s*.17,hy+.0,hz+.06+.14*t/5) for t in range(6)],.038)
# ---- ice
ICE=mat('ice','7CCBF0',.1,.22,.86,'3FA6E0');PALE=mat('pale','D6F1FC',.12,.35,.95,'9FDDF7');CORE=mat('core','CFF4FF',.3,1.1);RIM=mat('rim','E8FCFF',.3,3.5);DEEP=mat('deep','3E9BDC',.1,.2,.84,'1E78C4')
def glb(f):
    n=set(S.objects);bpy.ops.import_scene.gltf(filepath=A+f);return{o.name:o for o in S.objects if o not in n and o.type=='MESH'}
def add(src,M,m):
    o=bpy.data.objects.new(src.name,src.data.copy());o.matrix_world=M;S.collection.objects.link(o);o.data.materials.clear();o.data.materials.append(m)
    for p in o.data.polygons:p.use_smooth=False
    return o
V=glb('AbsoluteZero/aura/mesh/AbsoluteZeroVFX.glb')
def shard(kind,pos,rot,sc,m=None):
    M=Matrix.Translation(pos)@rot.to_4x4()@Matrix.Diagonal((*sc,1));add(V['AZ_Shard'+kind],M,m or ICE);add(V['AZ_Shard'+kind+'Core'],M,CORE)
if IDEA=='halo':
    H=glb('AbsoluteZero/halo/mesh/AbsoluteZeroHalo.glb');M=Matrix.Translation((0,.62*1.2+.24,4.58+.28*1.2))@Matrix.Rotation(math.radians(0),4,'Y')@Matrix.Scale(1.25,4)
    for n,o in H.items():
        if 'Chip' not in n:add(o,M@Matrix(o.matrix_world),RIM if 'Rim' in n else CORE if 'Core' in n else ICE)
    for o in H.values():o.hide_render=True
    for i in range(6):
        t=i*math.pi/3+.4;shard('LMS'[i%3],(math.cos(t)*2.7,math.sin(t)*1.6+.4,1.2+.55*i),Matrix.Rotation(.2*(i%3-1),3,'Y'),(1.1,1.1,1.1))
if IDEA=='wings':
    # a real wing outline: a wing arm goes up and out from the shoulder blade, ice feathers hang from it. Every piece is a stretched shard.
    arm=[Vector(p) for p in((.40,.78,3.15),(1.15,1.05,4.55),(2.05,1.20,5.35),(3.05,1.22,5.75))];Z=.85;arm=[arm[0]+(p-arm[0])*Z for p in arm]
    def on(t):
        k=min(int(t*3),2);return arm[k].lerp(arm[k+1],t*3-k)
    def feather(s,t,an,L,w,back,m):
        L*=Z;w*=Z
        r=math.radians(an);d=Vector((s*math.cos(r),.10,math.sin(r))).normalized();q=on(t);rt=Vector((s*q.x,q.y+back,q.z))-d*.18
        x=Vector((0,1,0)).cross(d).normalized();y=d.cross(x);shard('L',rt+d*(L*.5),Matrix((x,y,d)).transposed(),(w,.55,L/.94),m)
    for s in(-1,1):
        n=9
        for i in range(n):                       # long feathers: near the body they point down, at the tip up and out
            t=i/(n-1);feather(s,t,-72+t*118,1.55+1.75*math.sin(math.pi*(.25+.62*t)),1.75,.10+.012*i,DEEP)
        for i in range(8):                       # short feathers over their roots, paler
            t=.04+.88*i/7;feather(s,t,-66+t*112,.85+.65*math.sin(math.pi*(.2+.6*t)),1.45,-.06+.012*i,ICE)
        for a0,a1 in zip(arm,arm[1:]):           # the wing arm itself
            p0,p1=Vector((s*a0.x,a0.y-.14,a0.z)),Vector((s*a1.x,a1.y-.14,a1.z));d=(p1-p0);L=d.length*1.25;d.normalize();x=Vector((0,1,0)).cross(d).normalized();y=d.cross(x)
            shard('L',(p0+p1)/2,Matrix((x,y,d)).transposed(),(1.35*Z,.8*Z,L/.94),PALE)
for o in V.values():o.hide_render=True
# snow, few and only beside and behind the body
SN=mat('snow','F2FBFF',.4,2.6)
for i in range(46):
    x,z=random.uniform(-4,4),random.uniform(.2,6.6)
    if abs(x)<1.5 and z<6.1:continue
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=random.choice((.02,.03,.045)),location=(x,random.uniform(-.2,2),z));paint(bpy.context.object,SN)
# light, floor, camera
def area(p,e,s,col,t):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=s;l.color=col;o=bpy.data.objects.new('l',l);S.collection.objects.link(o);o.location=p;o.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler()
y=math.radians(YAW);RZ=Matrix.Rotation(y,3,'Z')
area(RZ@Vector((-4,-8,8)),620,3,(1,.97,.94),(0,0,3));area(RZ@Vector((6,-5,4)),220,5,(.8,.9,1),(0,0,3));area(RZ@Vector((3,6,7)),380,2,(.5,.82,1),(0,0,4));area(RZ@Vector((-3,6,7)),380,2,(.5,.82,1),(0,0,4))
bpy.ops.mesh.primitive_plane_add(size=80);paint(bpy.context.object,mat('floor','2B2D33',.8))
bpy.ops.mesh.primitive_plane_add(size=80,location=RZ@Vector((0,9,0)),rotation=(math.radians(90),0,y));paint(bpy.context.object,mat('wall','2B2D33',.9))
w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;bg=next(x for x in w.node_tree.nodes if x.type=='BACKGROUND');bg.inputs[0].default_value=(.030,.033,.042,1);bg.inputs[1].default_value=1
cd=bpy.data.cameras.new('c');cam=bpy.data.objects.new('c',cd);S.collection.objects.link(cam);S.camera=cam;cd.lens=62;t=Vector((0,0,3.35));cam.location=t+RZ@Vector((0,-17.5,1.0));cam.rotation_euler=(t-cam.location).to_track_quat('-Z','Y').to_euler()
r=S.render;r.resolution_x,r.resolution_y=1000,1000;r.image_settings.file_format='PNG'
for e in('BLENDER_EEVEE','BLENDER_EEVEE_NEXT'):
    try:r.engine=e;break
    except TypeError:pass
S.view_settings.view_transform='Standard';r.filepath=OUT;bpy.ops.render.render(write_still=True)
