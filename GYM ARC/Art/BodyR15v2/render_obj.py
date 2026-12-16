# blender -b --python render_obj.py -- out.png a.obj[,b.obj...] ; renders front / back / 3-4 side by side (Roblox axes: Y up, -Z front)
import bpy, sys, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; OUT = a[0]; files = a[1].split(',')
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
mat = bpy.data.materials.new('skin'); mat.use_nodes = True
b = next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
b.inputs['Base Color'].default_value = (.80, .55, .40, 1); b.inputs['Roughness'].default_value = .55
dark = bpy.data.materials.new('shorts'); dark.use_nodes = True
db = next(n for n in dark.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); db.inputs['Base Color'].default_value = (.03, .03, .035, 1)
lo = Vector((1e9,) * 3); hi = -lo
for f in files:
    V = []; F = []
    for line in open(f):
        if line.startswith('v '): x, y, z = map(float, line.split()[1:4]); V.append((x, z, y))     # roblox (x,y,z) -> blender (x, z, y): front (-Z) -> -Y
        elif line.startswith('f '): F.append([int(t.split('/')[0]) - 1 for t in line.split()[1:]])
    me = bpy.data.meshes.new('m'); me.from_pydata(V, [], [f_[::-1] for f_ in F]); me.update()
    for p in me.polygons: p.use_smooth = True
    me.materials.append(dark if 'shorts' in f.lower() else mat)
    ob = bpy.data.objects.new('o', me); sc.collection.objects.link(ob)
    import os as _os
    if 'head' not in f.lower() and _os.environ.get('DEC'):
        import bmesh
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=1e-4); bm.to_mesh(me); bm.free()
        bpy.context.view_layer.objects.active = ob; ob.select_set(True)
        m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = int(_os.environ['DEC']) / max(len(me.polygons), 1)
        bpy.ops.object.modifier_apply(modifier='d'); ob.select_set(False)
        for p in me.polygons: p.use_smooth = True
        print('TRIS', len(me.polygons))
        if _os.environ.get('SAVE'):
            bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True)
            bpy.ops.wm.obj_export(filepath=_os.environ['SAVE'], export_selected_objects=True, export_materials=False, export_uv=False, forward_axis='Y', up_axis='Z')
    for v in V: lo = Vector(map(min, lo, v)); hi = Vector(map(max, hi, v))
ctr = (lo + hi) / 2; H = hi.z - lo.z
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.12, .12, .13, 1)
for rot, e in (((50, 0, -35), 3.0), ((60, 0, 150), 1.6), ((75, 0, 60), 1.0)):
    l = bpy.data.objects.new('L', bpy.data.lights.new('L', 'SUN')); l.data.energy = e; l.rotation_euler = [math.radians(r) for r in rot]; sc.collection.objects.link(l)
cam = bpy.data.objects.new('C', bpy.data.cameras.new('C')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = H * 1.08
try: sc.render.engine = 'BLENDER_EEVEE_NEXT'
except TypeError: sc.render.engine = 'BLENDER_EEVEE'
sc.render.resolution_x = 900; sc.render.resolution_y = 1000
import os
shots = []
for nm, d in (('front', (0, -1, .05)), ('back', (0, 1, .05)), ('q34', (-.8, -1, .15))):
    cam.location = ctr + Vector(d).normalized() * 30
    cam.rotation_euler = (ctr - cam.location).to_track_quat('-Z', 'Y').to_euler()
    p = OUT.replace('.png', f'_{nm}.png'); sc.render.filepath = p; bpy.ops.render.render(write_still=True); shots.append(p)
