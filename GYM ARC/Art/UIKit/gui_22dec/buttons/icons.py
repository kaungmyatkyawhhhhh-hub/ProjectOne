# Body = back.png, cut from ../glow/m_body_v.png (owner 23 Dec: "this looks good"). Never a bare torso with a head: "might get me banned".
# Design sheet for the five HUD buttons: one 3D set, one light. Pictures only, no mesh goes into the game.
# blender -b --factory-startup -P icons.py -- shop aura gift more
import bpy,sys,os,math
from mathutils import Vector
H=os.path.dirname(os.path.abspath(__file__));GLB=os.path.join(H,'../../../BodyAI/r54_sculpt3/stage25.glb')
POS=dict(UpperTorso=(0,4.2058,-.0243),RightUpperArm=(2.2613,4.3517,.0248),RightLowerArm=(2.2408,3.6703,-.0121))
def mat(n,c,r=.32,e=0,coat=.5):
    m=bpy.data.materials.new(n);m.use_nodes=True;b=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED');b.inputs['Base Color'].default_value=(*c,1);b.inputs['Roughness'].default_value=r;b.inputs['Coat Weight'].default_value=coat;b.inputs['Coat Roughness'].default_value=.12
    if e: b.inputs['Emission Color'].default_value=(*c,1);b.inputs['Emission Strength'].default_value=e
    return m
def smooth(o,m):
    o.data.materials.clear();o.data.materials.append(m)
    if o.type=='MESH':
        for p in o.data.polygons: p.use_smooth=True
    return o
def cube(l,d,bv,m,taper=1,rot=0):
    bpy.ops.mesh.primitive_cube_add(size=1);o=bpy.context.object;o.dimensions=d;bpy.ops.object.transform_apply(scale=True)
    for v in o.data.vertices:
        if v.co.z>0: v.co.x*=taper;v.co.y*=taper
    o.location=l;o.rotation_euler[1]=rot;b=o.modifiers.new('b','BEVEL');b.width=bv;b.segments=8;return smooth(o,m)
def tube(pts,r,m,cyc=False):
    c=bpy.data.curves.new('t','CURVE');c.dimensions='3D';c.bevel_depth=r;c.bevel_resolution=8;c.resolution_u=24;s=c.splines.new('BEZIER');s.bezier_points.add(len(pts)-1);s.use_cyclic_u=cyc
    for p,q in zip(s.bezier_points,pts): p.co=q;p.handle_left_type=p.handle_right_type='AUTO'
    o=bpy.data.objects.new('t',c);bpy.context.collection.objects.link(o);c.materials.append(m);return o
def puff(pts,depth,bev,m,y=0):   # filled outline, rounded like a balloon
    c=bpy.data.curves.new('p','CURVE');c.dimensions='2D';c.fill_mode='BOTH';c.extrude=depth;c.bevel_depth=bev;c.bevel_resolution=10;c.offset=-bev;c.resolution_u=24;s=c.splines.new('BEZIER');s.bezier_points.add(len(pts)-1);s.use_cyclic_u=True
    for p,(x,z,k) in zip(s.bezier_points,pts): p.co=(x,z,0);p.handle_left_type=p.handle_right_type='VECTOR' if k else 'AUTO'
    o=bpy.data.objects.new('p',c);bpy.context.collection.objects.link(o);o.rotation_euler[0]=math.pi/2;o.location[1]=y;c.materials.append(m);return o
WHITE=(.86,.87,.9)
def star(R,r): return [((R if i%2==0 else r)*math.sin(i*math.pi/5),(R if i%2==0 else r)*math.cos(i*math.pi/5),1) for i in range(10)]
def shop():
    a=mat('red',(.80,.030,.050));w=mat('w',WHITE);cube((0,0,-.25),(2.1,1.0,1.9),.20,a,.84)
    for y in(-.34,.34): tube([(-.48,y,.55),(-.42,y,1.12),(0,y,1.42),(.42,y,1.12),(.48,y,.55)],.095,w)
    s=puff(star(.62,.29),.06,.05,w,-.56);s.location[2]=-.28;s.rotation_euler[0]=math.pi/2-.08
def aura():
    F=[(.10,1.50,0),(.30,1.05,0),(.86,.20,0),(.98,-.60,0),(0,-1.35,0),(-.98,-.60,0),(-.90,.12,0),(-.66,.50,0),(-.40,.18,0),(-.20,.80,0)]
    puff(F,.14,.09,mat('a',(.0,.36,.80),.25,.35));puff([(x*.60,z*.60-.42,k) for x,z,k in F],.12,.07,mat('b',(.10,.80,1.),.25,.9),-.30);puff([(x*.30,z*.32-.72,k) for x,z,k in F],.08,.04,mat('c',(.9,1,1),.25,1.2),-.52)
def gift():
    g=mat('g',(.015,.46,.13));w=mat('w',(1.,.70,.06),.28);cube((0,0,-.42),(1.9,1.9,1.45),.12,g);cube((0,0,.45),(2.12,2.12,.50),.12,g)
    cube((0,0,-.42),(.42,1.96,1.40),.05,w);cube((0,0,-.42),(1.96,.42,1.40),.05,w);cube((0,0,.45),(.46,2.18,.55),.06,w);cube((0,0,.45),(2.18,.46,.55),.06,w)
    for s in(-1,1): tube([(0,0,.76),(s*.45,-.1,1.28),(s*.92,-.1,1.16),(s*.62,0,.80)],.15,w,True)
    cube((0,-.05,.86),(.38,.38,.34),.12,w)
def more():
    w=mat('w',(.62,.66,.74));o=mat('o',(1.,.36,.02))
    for x in(-.62,.62):
        for z in(-.62,.62): cube((x,0,z),(1.04,.62,1.04),.24,o if x<0<z*-1 or (x>0 and z>0) else w)
ANG=dict(shop=(24,12),aura=(18,6),gift=(34,24),more=(24,14))
def light(l,e,s,c,t=(0,0,0)):
    d=bpy.data.lights.new('l','AREA');d.energy=e;d.size=s;d.color=c;o=bpy.data.objects.new('l',d);bpy.context.collection.objects.link(o);o.location=l;o.rotation_euler=(Vector(t)-o.location).to_track_quat('-Z','Y').to_euler()
def shot(k):
    bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND');bg.inputs[0].default_value=(.7,.78,.95,1);bg.inputs[1].default_value=.55
    globals()[k]();bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();P=[]
    for o in bpy.data.objects:
        if o.type in('MESH','CURVE'):
            e=o.evaluated_get(dg);me=e.to_mesh();P+=[o.matrix_world@v.co for v in me.vertices];e.to_mesh_clear()
    lo=Vector(map(min,zip(*P)));hi=Vector(map(max,zip(*P)));c=(lo+hi)/2;R=max((p-c).length for p in P);f=R/1.9
    for l,e,s,col in(((-3.2,-5,5.5),620,3,(1,.97,.92)),((4.5,-2.5,1),160,4,(.75,.85,1)),((3.5,4.5,4),900,2.5,(1,1,1)),((-4.5,3.5,2),500,2.5,(.8,.88,1))): light(c+Vector(l)*f,e*f*f,s*f,col,c)
    a,b=(math.radians(x) for x in ANG[k]);d=Vector((math.sin(a)*math.cos(b),-math.cos(a)*math.cos(b),math.sin(b)));cd=bpy.data.cameras.new('c');cd.type='ORTHO';cam=bpy.data.objects.new('c',cd);bpy.context.collection.objects.link(cam);cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler();bpy.context.view_layer.update()
    M=cam.matrix_world.to_3x3();X=[M.col[0].dot(p) for p in P];Y=[M.col[1].dot(p) for p in P];cd.ortho_scale=1.06*max(max(X)-min(X),max(Y)-min(Y));cam.location=M.col[0]*(max(X)+min(X))/2+M.col[1]*(max(Y)+min(Y))/2+d*(d.dot(c)+20*f);cd.clip_end=100*f;sc.camera=cam
    r=sc.render;r.film_transparent=True;r.resolution_x=r.resolution_y=420;r.image_settings.file_format='PNG';r.image_settings.color_mode='RGBA';r.filepath=os.path.join(H,k+'.png');r.engine='CYCLES';sc.cycles.samples=40;sc.cycles.use_denoising=True;sc.view_settings.view_transform='Standard';bpy.ops.render.render(write_still=True)
for k in sys.argv[sys.argv.index('--')+1:]: shot(k)
