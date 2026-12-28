"""blender -b -P shots.py -- <out prefix> <samples> <width> name[,name]: the finished car on its wheels, lit and seen like the photos (Cycles)."""
import bpy, sys, os, math, json, numpy as np
from mathutils import Vector
a = sys.argv[sys.argv.index('--')+1:]; HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE+'/../../..'); OUT = ROOT+'/build/new4/bnw_m3_f80/'
bpy.ops.wm.open_mainfile(filepath=OUT+'body2.blend'); sc = bpy.context.scene
#        eye, target, lens, paint, sun azimuth/height
S = json.load(open(HERE+'/shots.json')); 
def node(m): return next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
for m in bpy.data.materials:
    b = node(m)
    if m.name.startswith('Body_Paint'): b.inputs['Clearcoat'].default_value = 1; b.inputs['Clearcoat Roughness'].default_value = .02
    if m.name.startswith('SeeThrough'):
        dark = 'Window' in m.name; b.inputs['Transmission'].default_value = 0; b.inputs['Specular'].default_value = .8; b.inputs['Alpha'].default_value = .84 if dark else (.40 if 'Red' in m.name else .12 if 'Clear' in m.name else .07); m.blend_method = 'BLEND'
    t = m.node_tree; 
    if not m.name.startswith(('SeeThrough', 'LampFx')):
        v = t.nodes.new('ShaderNodeVertexColor'); v.layer_name = 'Shade'; x = t.nodes.new('ShaderNodeMixRGB'); x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 1; x.inputs[1].default_value = b.inputs['Base Color'].default_value; t.links.new(v.outputs[0], x.inputs[2]); t.links.new(x.outputs[0], b.inputs['Base Color'])
TYRE = [([(-.10, .262), (-.128, .275), (-.139, .320), (-.134, .362), (-.118, .388), (-.100, .3965), (-.0705, .3985), (-.070, .391), (-.060, .391), (-.0595, .3995), (-.0255, .400), (-.025, .392), (-.013, .392), (-.0125, .400), (.0125, .400), (.013, .392), (.025, .392), (.0255, .400), (.0595, .3995), (.060, .391), (.070, .391), (.0705, .3985), (.100, .3965), (.118, .388), (.134, .362), (.139, .320), (.128, .275), (.10, .262)], (.012, .012, .013), .75), ([(-.125, .266), (-.12, .245), (.05, .235), (.112, .252), (.116, .264)], (.16, .16, .17), .35), ([(-.03, .0), (-.03, .185), (.0, .185), (.0, .0)], (.25, .25, .25), .3), ([(-.09, .0), (-.09, .24)], (.01, .01, .01), .9)]
def ring(p, c, r, n=96):
    me = bpy.data.meshes.new('t'); v = [(x, q*math.cos(2*math.pi*i/n), q*math.sin(2*math.pi*i/n)) for i in range(n) for x, q in p]; k = len(p); me.from_pydata(v, [], [(i*k+j, i*k+j+1, ((i+1) % n)*k+j+1, ((i+1) % n)*k+j) for i in range(n) for j in range(k-1)]); me.polygons.foreach_set('use_smooth', [True]*len(me.polygons)); me.use_auto_smooth = True; me.auto_smooth_angle = .6
    m = bpy.data.materials.new('t'); m.use_nodes = True; b = node(m); b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Roughness'].default_value = r; b.inputs['Metallic'].default_value = 0 if r > .5 else .9; me.materials.append(m); return me
w = ROOT+'/build/wheels4/bnw_m3_f80/BnwM3F80_wheel.glb'; old = set(bpy.data.objects)
if os.path.exists(w):
    from mathutils import Matrix
    bpy.ops.import_scene.gltf(filepath=w); new = [o for o in bpy.data.objects if o not in old]; bpy.context.view_layer.update(); ms = [o for o in new if o.type == 'MESH']
    for o in ms: C = np.array([tuple(o.matrix_world@Vector(c)) for c in o.bound_box]); print('WHEEL', o.name, C.min(0).round(3), C.max(0).round(3))
    G_ = {}
    for o in ms: G_.setdefault('R' if 'rear' in (o.name+(o.parent.name if o.parent else '')).lower() or '_R' in o.name else 'F', []).append(o)
    CEN = json.loads(os.environ.get('WHEELS', '{}'))
    for kk, L_ in G_.items():
        C = np.array([tuple(o.matrix_world@Vector(c)) for o in L_ for c in o.bound_box]); lo, hi = C.min(0), C.max(0); mid = Vector((lo+hi)/2); ax = int(np.argmin(hi-lo)); rad = (hi[2]-lo[2])/2; wd_ = (hi-lo)[ax]; print('WHEEL', kk, 'axis', ax, 'radius', rad, 'width', wd_)
        for x in (1, -1):
            y = -1.406 if kk == 'F' else 1.406; face = json.loads(os.environ.get('FACE', '1')); A = Matrix.Identity(4) if ax == 0 else Matrix.Rotation(math.radians(-90), 4, 'Z'); F = Matrix.Scale(-1 if x*face < 0 else 1, 4, Vector((1, 0, 0))); out = .897 if kk == 'F' else .912; T = Matrix.Translation((x*(out-wd_/2), y, rad))
            for o in L_: n = bpy.data.objects.new('w', o.data); sc.collection.objects.link(n); n.matrix_world = T@F@(Matrix.Scale(-1, 4, Vector((0, 1, 0))) if kk == 'R' and 'Cal' in o.name else Matrix.Identity(4))@A@Matrix.Translation(-mid)@o.matrix_world
    for o in ms:
        if 'Barrel' in o.name or 'shield' in o.name:
            m = bpy.data.materials.new('barrel'); m.use_nodes = True; b = node(m); b.inputs['Base Color'].default_value = (.012, .012, .013, 1) if 'Barrel' in o.name else (.004, .004, .004, 1); b.inputs['Roughness'].default_value = .35; b.inputs['Metallic'].default_value = .3; o.data.materials.clear(); o.data.materials.append(m)
    for o in new: bpy.data.objects.remove(o)
bpy.ops.mesh.primitive_plane_add(size=400); g = bpy.context.object; gm = bpy.data.materials.new('g'); gm.use_nodes = True; t = gm.node_tree; b = node(gm); n = t.nodes.new('ShaderNodeTexNoise'); co = t.nodes.new('ShaderNodeTexCoord'); t.links.new(co.outputs['Object'], n.inputs['Vector']); n.inputs['Scale'].default_value = 60; n.inputs['Detail'].default_value = 8; r = t.nodes.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].color = (.11, .108, .10, 1); r.color_ramp.elements[1].color = (.30, .29, .27, 1); t.links.new(n.outputs[0], r.inputs[0]); t.links.new(r.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .85; g.data.materials.append(gm)
# a street to mirror itself in: a hedge line, a pale building, trees as rough green walls
def wall(x, y, l, h, rot, c, sc_=3):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, h/2), rotation=(0, 0, math.radians(rot))); o = bpy.context.object; o.scale = (l, .4, h); m = bpy.data.materials.new('w'); m.use_nodes = True; t = m.node_tree; b = node(m); n = t.nodes.new('ShaderNodeTexNoise'); co = t.nodes.new('ShaderNodeTexCoord'); mp = t.nodes.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (l, 1, h); t.links.new(co.outputs['Object'], mp.inputs[0]); t.links.new(mp.outputs[0], n.inputs['Vector']); n.inputs['Scale'].default_value = sc_; n.inputs['Detail'].default_value = 12; r = t.nodes.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position = .35; r.color_ramp.elements[1].position = .68; r.color_ramp.elements[0].color = tuple(q*.25 for q in c)+(1,); r.color_ramp.elements[1].color = tuple(c)+(1,); t.links.new(n.outputs[0], r.inputs[0]); t.links.new(r.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = 1; o.data.materials.append(m); o.name = 'street'
for q in ((0, 13, 34, 1.5, 0, (.10, .16, .04), 9), (13, 0, 30, 5, 90, (.10, .15, .05), 5), (-13, 4, 30, 1.6, 90, (.09, .15, .04), 9), (-22, 0, 40, 9, 90, (.42, .40, .37), 1), (0, -26, 40, 7, 0, (.35, .34, .32), 1), (2, 24, 50, 8, 0, (.11, .16, .06), 4)): wall(*q)
wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; t = wd.node_tree; bg = next(n for n in t.nodes if n.type == 'BACKGROUND'); sky = t.nodes.new('ShaderNodeTexSky'); sky.sun_disc = False; t.links.new(sky.outputs[0], bg.inputs[0]); bg.inputs[1].default_value = .24
sun = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sc.collection.objects.link(sun)
sc.render.engine = 'CYCLES'; c = sc.cycles; c.samples = int(a[1]); c.use_denoising = True; c.device = 'CPU'; sc.render.threads_mode = 'FIXED'; sc.render.threads = 4; sc.view_settings.view_transform = 'Filmic'; sc.view_settings.look = 'Medium High Contrast'; c.max_bounces = 8; c.transparent_max_bounces = 16
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam
for k in a[3].split(','):
    q = S[k]; e, l = Vector(q.get('eye', (5, -5, 1.5))), Vector(q.get('look', (0, 0, .7))); cam.location = e; cam.rotation_euler = (l-e).to_track_quat('-Z', 'Y').to_euler(); cam.data.lens = q.get('lens', 50); W = int(a[2]); sc.render.resolution_x, sc.render.resolution_y = W, int(W*q.get('ratio', .68)); cam.data.shift_x = cam.data.shift_y = 0
    if 'photo' in q:                                # the photo's own camera, cut to the same window
        J = json.load(open(HERE+'/cams_solved.json'))[q['photo']]; c0 = J['q']; e, l = Vector(c0[:3])-Vector((0, 0, J['up'])), Vector(c0[3:6])-Vector((0, 0, J['up'])); cam.location = e; M = (l-e).to_track_quat('-Z', 'Y').to_matrix().to_4x4()@__import__('mathutils').Matrix.Rotation(-c0[6], 4, 'Z'); cam.rotation_euler = M.to_euler(); PW, PH = q['size']; x0, y0, x1, y1 = q['crop']; cw, ch = x1-x0, y1-y0
        cam.data.sensor_fit = 'HORIZONTAL'; cam.data.sensor_width = 36; cam.data.lens = c0[7]*36/cw; sc.render.resolution_y = int(W*ch/cw); cam.data.shift_x = ((x0+x1)/2-PW/2-J['shift'][0])/cw; cam.data.shift_y = -((y0+y1)/2-PH/2-J['shift'][1])/cw
    for o in sc.objects:                            # nothing of the street between camera and car
        if o.name.startswith('street'): c_ = o.location.xy; v_ = cam.location.xy; o.hide_render = c_.dot(v_)/v_.length > .4*c_.length and c_.length < v_.length*1.25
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
