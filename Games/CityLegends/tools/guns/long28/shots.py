"""long28/shots.py: pictures. clay = grey shapes; views = front, back, side, three-quarter of the finished .glb."""
import bpy, math, os
from mathutils import Vector as V

def gpu(sc, n):
    sc.render.engine = 'CYCLES'; sc.cycles.samples = n; sc.cycles.use_denoising = True; p = bpy.context.preferences.addons['cycles'].preferences
    try: p.compute_device_type = 'OPTIX'; p.get_devices(); [setattr(d, 'use', d.type == 'OPTIX') for d in p.devices]; sc.cycles.device = 'GPU'
    except Exception as e: print(e)
def area(at, to, size, e, col=(1, 1, 1)):
    l = bpy.data.lights.new('l', 'AREA'); l.size = size; l.energy = e; l.color = col; o = bpy.data.objects.new('l', l); o.location = at; o.rotation_euler = (V(to) - V(at)).to_track_quat('-Z', 'Y').to_euler(); bpy.context.scene.collection.objects.link(o); return o
def world(col, k):
    w = bpy.data.worlds.new('w'); bpy.context.scene.world = w; w.use_nodes = True; b = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); b.inputs[0].default_value = (*col, 1); b.inputs[1].default_value = k
def camera(at, to, lens=None, ortho=None, up='Y'):
    c = bpy.data.cameras.new('c'); o = bpy.data.objects.new('c', c); bpy.context.scene.collection.objects.link(o); o.location = at; o.rotation_euler = (V(to) - V(at)).to_track_quat('-Z', up).to_euler(); bpy.context.scene.camera = o; c.clip_end = 1e5
    if ortho: c.type = 'ORTHO'; c.ortho_scale = ortho
    if lens: c.lens = lens
    return o
def shoot(path, w, h):
    r = bpy.context.scene.render; r.resolution_x, r.resolution_y, r.filepath = w, h, path; bpy.ops.render.render(write_still=True)

def box(objs):
    P = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]; return V([min(p[k] for p in P) for k in range(3)]), V([max(p[k] for p in P) for k in range(3)])
def sides(objs, out, stem, which=('side', 'left', 'front', 'back', 'threequarter', 'threequarter2', 'top'), w=1500):
    lo, hi = box(objs); c = (lo + hi) / 2; L = hi.y - lo.y; d = L * 3; world((.75, .78, .82), .55); area(c + V((L, L * .3, L * 1.3)), c, L, 38 * L * L); area(c + V((-L, -L * .3, L * 1.0)), c, L * .8, 28 * L * L); area(c + V((L * .3, L * 1.5, L * .2)), c, L * .5, 14 * L * L); sc = bpy.context.scene; sc.view_settings.view_transform = 'Filmic'; sc.view_settings.look = 'Medium High Contrast'
    for k, (v, o) in dict(side=((1, 0, 0), L * 1.06), left=((-1, 0, 0), L * 1.06), front=((0, 1, 0), max(L * .55, (hi.z - lo.z) * 1.55)), back=((0, -1, 0), max(L * .55, (hi.z - lo.z) * 1.55)), threequarter=((.72, .62, .32), L * .92), threequarter2=((-.72, -.55, .4), L * .92), top=((.0001, 0, 1), L * 1.06)).items():
        if k in which: q = camera(c + V(v) * d, c, ortho=o); q.rotation_euler = q.rotation_euler if k != 'top' else (0, 0, math.pi / 2); shoot(os.path.join(out, '%s_%s.png' % (stem, k)), w, int(w * (.55 if k in ('side', 'left', 'top') else .7)))
def clay(W, out):
    m = bpy.data.materials.new('clay'); m.use_nodes = True; b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (.35, .35, .36, 1); b.inputs['Roughness'].default_value = .38; me = W['o'].data; me.materials.clear(); me.materials.append(m); me.polygons.foreach_set('material_index', [0] * len(me.polygons))
    gpu(bpy.context.scene, 40); W['o'].scale = [1 / 150] * 3; bpy.context.view_layer.update(); sides([W['o']], out, 'clay', ('side', 'left', 'threequarter', 'threequarter2'))
def finished(out, name, which=('side', 'left', 'front', 'back', 'threequarter', 'threequarter2', 'top')):
    """The .glb as it is on disk, with its own pictures."""
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    bpy.ops.import_scene.gltf(filepath=os.path.join(out, name + '.glb')); gpu(bpy.context.scene, 64); sides([o for o in bpy.data.objects if o.type == 'MESH'], out, name, which)
def apart(out, name):
    """The moving pieces pulled off the body: the middle of <gun>_sheet.png (sheet.py)."""
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    bpy.ops.import_scene.gltf(filepath=os.path.join(out, name + '.glb')); G = [o for o in bpy.data.objects if o.type == 'MESH']; body = max(G, key=lambda o: len(o.data.polygons)); lo, hi = box([body])
    for o in G:
        if o is body: continue
        a, b = box([o]); big = b.z - a.z > .5; o.location += V((0, .3 if big else 0, -.62 if big else 0))
        if big: continue
        up = (a.z + b.z) / 2 > (lo.z * .35 + hi.z * .65); o.location += V((0, 0, (hi.z - a.z + .12) if up else (lo.z - b.z - .1) if b.z - a.z > .3 else (lo.z - b.z + .15)))
    gpu(bpy.context.scene, 48); sides(G, out, name + '_apart', ('side',))
