# headless lineup of r15v14 stages: -- "0,5,10" OUTPREFIX
TINT = __import__('numpy').array([.745, .392, .19]) / .86  # player skin #E0A878 on the neutral v23 bake
import bpy, sys, json, math, glob, os, numpy as np
from mathutils import Vector, Matrix
a = sys.argv[sys.argv.index('--') + 1:]; ST = [int(x) for x in a[0].split(',')]; OUT = a[1]
D = sys.argv[sys.argv.index('--') + 3] if len(sys.argv) > sys.argv.index('--') + 3 else 'sdf/r18'
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
def mat(nm, rgb, rough, vc=False):
    m = bpy.data.materials.new(nm); m.use_nodes = True; nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Roughness'].default_value = rough
    try: b.inputs['Specular IOR Level'].default_value = .24
    except KeyError: pass
    if vc:
        at = nt.nodes.new('ShaderNodeVertexColor'); at.layer_name = 'Col'; nt.links.new(at.outputs['Color'], b.inputs['Base Color'])
        mr = nt.nodes.new('ShaderNodeMapRange'); sep = nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(at.outputs['Color'], sep.inputs[0])
        nt.links.new(sep.outputs[0], mr.inputs['Value']); mr.inputs['From Min'].default_value = .06; mr.inputs['From Max'].default_value = .2
        mr.inputs['To Min'].default_value = .8; mr.inputs['To Max'].default_value = rough; nt.links.new(mr.outputs['Result'], b.inputs['Roughness'])  # shorts get a satin sheen so lobes read
    else: b.inputs['Base Color'].default_value = (*rgb, 1)
    return m
SKIN = mat('skin', None, .56, True); SH = mat('sh', (.018, .019, .021), .85); BX = mat('bx', (.745, .392, .19), .7)
def load(p, dx, m, colp=None):
    V, F = [], []
    for ln in open(p):
        if ln[0] == 'v': V.append(tuple(map(float, ln.split()[1:])))
        elif ln[0] == 'f': F.append(tuple(int(t) - 1 for t in ln.split()[1:]))
    me = bpy.data.meshes.new('m'); me.from_pydata(V, [], F); me.update()
    for pl in me.polygons: pl.use_smooth = True
    if colp:
        c = np.load(colp); c = (c * TINT).astype(np.float32); ca = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
        ca.data.foreach_set('color', np.hstack([c, np.ones((len(c), 1), np.float32)]).ravel())
    me.materials.append(m); ob = bpy.data.objects.new('o', me); sc.collection.objects.link(ob); ob.location.x = dx
def box(c, s, dx, R=None):
    bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object; o.data.materials.append(BX)
    M = Matrix(R).to_4x4() if R is not None else Matrix.Identity(4)
    o.matrix_world = Matrix.Translation(Vector(c) + Vector((dx, 0, 0))) @ M @ Matrix.Diagonal((*s, 1))
    bpy.ops.object.modifier_add(type='BEVEL'); o.modifiers[-1].width = .04; o.modifiers[-1].segments = 2
Js = [json.load(open(f'{D}/gs{gs:02d}.json')) for gs in ST]
x = 0; X0 = None
for gs, J in zip(ST, Js):
    tag = f'gs{gs:02d}'
    if X0 is None: X0 = -J['width'] / 2
    for p in glob.glob(f'{D}/{tag}_*.obj'): load(p, x, SKIN, p[:-4] + '.npy')
    (hc, hs) = J['head']; box(hc, hs, x)
    XL = x + J['width'] / 2
    k = ST.index(gs)
    if k + 1 < len(ST): x += J['width'] / 2 + .9 + Js[k + 1]['width'] / 2
w = bpy.data.worlds.new('W'); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.03, .03, .033, 1)
for nm, rot, e in (('Key', (20, 0, -8), 4.2), ('Over2', (25, 0, 160), 1.05), ('Front', (80, 0, 0), .65), ('Rim', (80, 0, 180), .35)):
    o = bpy.data.objects.new(nm, bpy.data.lights.new(nm, 'SUN')); sc.collection.objects.link(o)
    o.rotation_euler = [math.radians(r) for r in rot]; o.data.energy = e
cam = bpy.data.objects.new('C', bpy.data.cameras.new('C')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; W = XL - X0; cam.data.ortho_scale = W + 1
try: sc.render.engine = 'BLENDER_EEVEE_NEXT'
except TypeError: sc.render.engine = 'BLENDER_EEVEE'
sc.view_settings.view_transform = 'AgX'
try: sc.view_settings.look = 'AgX - Medium High Contrast'
except TypeError: pass
sc.render.resolution_x = 2400; sc.render.resolution_y = int(2400 * 9.6 / (W + 1))
ctr = Vector(((XL + X0) / 2, 0, 3.3))
for nm, d in (('front', (0, -1, .04)), ('back', (0, 1, .04)), ('q34', (-.8, -1, .18))):
    cam.location = ctr + Vector(d).normalized() * 40
    cam.rotation_euler = (ctr - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = f'{OUT}_{nm}.png'; bpy.ops.render.render(write_still=True)
print('RENDER DONE', flush=True)
