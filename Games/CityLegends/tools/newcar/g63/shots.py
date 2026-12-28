"""blender -b -P shots.py -- <out prefix> <samples> <width> name[,name]: the finished car on its wheels, lit and seen like the photos (Cycles)."""
import bpy, sys, os, math, json, numpy as np
from mathutils import Vector
a = sys.argv[sys.argv.index('--')+1:]; HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE+'/../../..'); OUT = ROOT+'/build/new4/bentz_g63/'
bpy.ops.wm.open_mainfile(filepath=OUT+'body2.blend'); sc = bpy.context.scene
#        eye, target, lens, paint, sun azimuth/height
S = json.load(open(HERE+'/shots.json')); 
def node(m): return next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
for m in bpy.data.materials:
    b = node(m)
    if m.name.startswith('Body_Paint'): b.inputs['Clearcoat'].default_value = 1; b.inputs['Clearcoat Roughness'].default_value = .02
    if m.name.startswith('SeeThrough'):
        dark = 'Window' in m.name; b.inputs['Transmission'].default_value = 0; b.inputs['Specular'].default_value = .8; b.inputs['Alpha'].default_value = .84 if dark else (.62 if 'Red' in m.name else .30 if 'Clear' in m.name else .07); m.blend_method = 'BLEND'
    t = m.node_tree; 
    if not m.name.startswith(('SeeThrough', 'LampFx')):
        v = t.nodes.new('ShaderNodeVertexColor'); v.layer_name = 'Shade'; x = t.nodes.new('ShaderNodeMixRGB'); x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 1; x.inputs[1].default_value = b.inputs['Base Color'].default_value; t.links.new(v.outputs[0], x.inputs[2]); t.links.new(x.outputs[0], b.inputs['Base Color'])
TYRE = [([(-.10, .262), (-.128, .275), (-.139, .320), (-.134, .362), (-.118, .388), (-.100, .3965), (-.0705, .3985), (-.070, .391), (-.060, .391), (-.0595, .3995), (-.0255, .400), (-.025, .392), (-.013, .392), (-.0125, .400), (.0125, .400), (.013, .392), (.025, .392), (.0255, .400), (.0595, .3995), (.060, .391), (.070, .391), (.0705, .3985), (.100, .3965), (.118, .388), (.134, .362), (.139, .320), (.128, .275), (.10, .262)], (.012, .012, .013), .75), ([(-.125, .266), (-.12, .245), (.05, .235), (.112, .252), (.116, .264)], (.16, .16, .17), .35), ([(-.03, .0), (-.03, .185), (.0, .185), (.0, .0)], (.25, .25, .25), .3), ([(-.09, .0), (-.09, .24)], (.01, .01, .01), .9)]
def ring(p, c, r, n=96):
    me = bpy.data.meshes.new('t'); v = [(x, q*math.cos(2*math.pi*i/n), q*math.sin(2*math.pi*i/n)) for i in range(n) for x, q in p]; k = len(p); me.from_pydata(v, [], [(i*k+j, i*k+j+1, ((i+1) % n)*k+j+1, ((i+1) % n)*k+j) for i in range(n) for j in range(k-1)]); me.polygons.foreach_set('use_smooth', [True]*len(me.polygons)); me.use_auto_smooth = True; me.auto_smooth_angle = .6
    m = bpy.data.materials.new('t'); m.use_nodes = True; b = node(m); b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Roughness'].default_value = r; b.inputs['Metallic'].default_value = 0 if r > .5 else .9; me.materials.append(m); return me
w = ROOT+'/build/wheels4/bentz_g63/BentzG63.glb'; old = set(bpy.data.objects)
if os.path.exists(w):
    bpy.ops.import_scene.gltf(filepath=w); new = [o for o in bpy.data.objects if o not in old]; bpy.context.view_layer.update(); ms = [o for o in new if o.type == 'MESH']
    C = np.array([tuple(o.matrix_world@Vector(c)) for o in ms for c in o.bound_box]); lo, hi = C.min(0), C.max(0); print('WHEEL', lo, hi, [o.name for o in ms])
    ms = [o for o in ms if not o.name.endswith('D') and 'Blur' not in o.name]; ax = 0; s = .262; mid = Vector((lo+hi)/2); ps = [(o.data, o.matrix_world.copy()) for o in ms]; ps = ps+[(ring(p_, c_, r_), None) for p_, c_, r_ in TYRE]
    from mathutils import Matrix
    for x in (1, -1):
        for y in (-1.425, 1.425):
            R = Matrix.Identity(4) if ax == 0 else Matrix.Rotation(math.radians(90), 4, 'Z' if ax == 1 else 'Y'); face = json.loads(os.environ.get('FACE', '1')); F = Matrix.Rotation(math.pi if x*face < 0 else 0, 4, 'Z'); T = Matrix.Translation((x*.755, y, .400))
            for me, M in ps: o = bpy.data.objects.new('w', me); sc.collection.objects.link(o); o.matrix_world = T@F@(Matrix.Translation((.018, 0, 0))@Matrix.Scale(s, 4)@Matrix.Translation(-mid)@M if M else Matrix.Identity(4))
    for o in new: bpy.data.objects.remove(o)
bpy.ops.mesh.primitive_plane_add(size=400); g = bpy.context.object; gm = bpy.data.materials.new('g'); gm.use_nodes = True; t = gm.node_tree; b = node(gm); n = t.nodes.new('ShaderNodeTexNoise'); co = t.nodes.new('ShaderNodeTexCoord'); t.links.new(co.outputs['Object'], n.inputs['Vector']); n.inputs['Scale'].default_value = 60; n.inputs['Detail'].default_value = 8; r = t.nodes.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].color = (.11, .108, .10, 1); r.color_ramp.elements[1].color = (.30, .29, .27, 1); t.links.new(n.outputs[0], r.inputs[0]); t.links.new(r.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .85; g.data.materials.append(gm)
# a street to mirror itself in: a hedge line, a pale building, trees as rough green walls
def wall(x, y, l, h, rot, c, sc_=3):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, h/2), rotation=(0, 0, math.radians(rot))); o = bpy.context.object; o.scale = (l, .4, h); m = bpy.data.materials.new('w'); m.use_nodes = True; t = m.node_tree; b = node(m); n = t.nodes.new('ShaderNodeTexNoise'); co = t.nodes.new('ShaderNodeTexCoord'); mp = t.nodes.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (l, 1, h); t.links.new(co.outputs['Object'], mp.inputs[0]); t.links.new(mp.outputs[0], n.inputs['Vector']); n.inputs['Scale'].default_value = sc_; n.inputs['Detail'].default_value = 12; r = t.nodes.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position = .35; r.color_ramp.elements[1].position = .68; r.color_ramp.elements[0].color = tuple(q*.25 for q in c)+(1,); r.color_ramp.elements[1].color = tuple(c)+(1,); t.links.new(n.outputs[0], r.inputs[0]); t.links.new(r.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = 1; o.data.materials.append(m)
for q in ((0, 13, 34, 1.5, 0, (.10, .16, .04), 9), (13, 0, 30, 5, 90, (.10, .15, .05), 5), (-13, 4, 30, 1.6, 90, (.09, .15, .04), 9), (-22, 0, 40, 9, 90, (.42, .40, .37), 1), (0, -26, 40, 7, 0, (.35, .34, .32), 1), (2, 24, 50, 8, 0, (.11, .16, .06), 4)): wall(*q)
wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; t = wd.node_tree; bg = next(n for n in t.nodes if n.type == 'BACKGROUND'); sky = t.nodes.new('ShaderNodeTexSky'); sky.sun_disc = False; t.links.new(sky.outputs[0], bg.inputs[0]); bg.inputs[1].default_value = .24
sun = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sc.collection.objects.link(sun)
sc.render.engine = 'CYCLES'; c = sc.cycles; c.samples = int(a[1]); c.use_denoising = True; c.device = 'CPU'; sc.render.threads_mode = 'FIXED'; sc.render.threads = 4; sc.view_settings.view_transform = 'Filmic'; sc.view_settings.look = 'Medium High Contrast'; c.max_bounces = 8; c.transparent_max_bounces = 16
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam
for k in a[3].split(','):
    q = S[k]; e, l = Vector(q['eye']), Vector(q['look']); cam.location = e; cam.rotation_euler = (l-e).to_track_quat('-Z', 'Y').to_euler(); cam.data.lens = q['lens']; W = int(a[2]); sc.render.resolution_x, sc.render.resolution_y = W, int(W*q.get('ratio', .68))
    az, h = q.get('sun', [40, 50]); d = Vector((math.sin(math.radians(az))*math.cos(math.radians(h)), -math.cos(math.radians(az))*math.cos(math.radians(h)), math.sin(math.radians(h)))); sun.rotation_euler = d.to_track_quat('Z', 'Y').to_euler(); sun.data.energy = q.get('power', 2.6); sun.data.angle = math.radians(q.get('soft', 4)); sky.sun_elevation = math.radians(h)
    for m in bpy.data.materials:
        if m.name.startswith('Body_Paint'):
            x = next(n for n in m.node_tree.nodes if n.type == 'MIX_RGB'); x.inputs[1].default_value = [(v/255)**2.2 for v in q['paint']]+[1]; node(m).inputs['Metallic'].default_value = q.get('metal', .5); node(m).inputs['Roughness'].default_value = .32 if q.get('metal', .5) else .2
    if k == 'open':                                 # the doors swung out, from the doors file: is there anything to see through?
        Z = json.load(open(OUT+'hinges.json')); D = np.load(OUT+'car_parts.npz')
        for o in list(sc.objects):
            if o.name+'/p' not in D.files: continue
            P, N_, A_, dn = (D[o.name+'/'+c] for c in 'pnad')
            if not (dn > 0).any(): continue
            for t_, an in ((0, 0), (1, -60), (2, 0), (3, -45), (4, 0)):
                m_ = dn == t_
                if not m_.any(): continue
                p_, n_ = P[m_].reshape(-1, 3).astype(float), N_[m_].reshape(-1, 3).astype(float); an = math.radians(an); R_ = np.array([[math.cos(an), -math.sin(an), 0], [math.sin(an), math.cos(an), 0], [0, 0, 1]]); h = np.array(Z[{0: 'L', 1: 'L', 2: 'R', 3: 'L2', 4: 'R2'}[t_]]['hinge']); p_ = (p_-h)@R_.T+h; n_ = n_@R_.T
                me = bpy.data.meshes.new('o'); me.from_pydata(p_.tolist(), [], [(3*q, 3*q+1, 3*q+2) for q in range(len(p_)//3)]); me.polygons.foreach_set('use_smooth', [True]*(len(p_)//3)); me.use_auto_smooth = True; me.normals_split_custom_set(n_.tolist())
                c_ = me.color_attributes.new('Shade', 'BYTE_COLOR', 'CORNER'); q_ = np.repeat(A_[m_].reshape(-1, 1), 4, 1); q_[:, 3] = 1; c_.data.foreach_set('color', q_.reshape(-1)); me.materials.append(o.data.materials[0]); sc.collection.objects.link(bpy.data.objects.new('o', me))
            bpy.data.objects.remove(o)
    sc.render.filepath = a[0]+k+'.png'; bpy.ops.render.render(write_still=True)
