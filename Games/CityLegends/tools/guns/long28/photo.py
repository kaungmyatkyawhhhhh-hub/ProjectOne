"""long28/photo.py: the finished .glb (its own four 1024 pictures) as a phone photo on a bench, then next to a real photo.
blender -b --factory-startup --python photo.py -- <gun> [bench] [close] [hold]      then: python compare.py <gun>"""
import sys, os, math
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); R = os.path.abspath(os.path.join(D, '..', '..', '..'))
import bpy, shots
from mathutils import Vector as V, Matrix, Euler
a = sys.argv[sys.argv.index('--') + 1:]; name = a[0]; OUT = os.path.join(R, 'build', 'guns28', name); sc = bpy.context.scene
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
SHOT = dict(padauk=dict(face='left', turn=-17, lens=30, mid=(.0, .1), high=3.75, close=((.15, .0), 2.1)), monsoon=dict(face='right', turn=7, lens=32, mid=(0, .0), high=3.0, close=((.1, .1), 1.9)), cicada=dict(face='left', turn=4, lens=32, mid=(0, 0), high=3.1, close=((.1, .0), 1.8)))[name]


def bench():
    m = bpy.data.materials.new('bench'); m.use_nodes = True; t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'); M = os.path.join(R, 'build', 'materials', 'wood_raw', 'roblox', 'wood_raw_')
    tc = t.nodes.new('ShaderNodeTexCoord'); mp = t.nodes.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (.17, .17, .17); mp.inputs['Rotation'].default_value = (0, 0, math.radians(90)); mp.inputs['Location'].default_value = (.13, .37, 0); t.links.new(tc.outputs['Object'], mp.inputs[0])
    def tex(f, srgb=False): n = t.nodes.new('ShaderNodeTexImage'); n.image = bpy.data.images.load(M + f); n.image.colorspace_settings.name = 'sRGB' if srgb else 'Non-Color'; n.interpolation = 'Cubic'; t.links.new(mp.outputs[0], n.inputs[0]); return n
    c = tex('color.jpg', True); h = t.nodes.new('ShaderNodeHueSaturation'); h.inputs['Saturation'].default_value = .55; h.inputs['Value'].default_value = .62; t.links.new(c.outputs[0], h.inputs['Color'])
    ns = t.nodes.new('ShaderNodeTexNoise'); ns.inputs['Scale'].default_value = 2.; ns.inputs['Detail'].default_value = 12; ns.inputs['Roughness'].default_value = .72; t.links.new(tc.outputs['Object'], ns.inputs['Vector']); mr = t.nodes.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = .3; mr.inputs['From Max'].default_value = .7; mr.inputs['To Min'].default_value = .55; mr.inputs['To Max'].default_value = 1.2; t.links.new(ns.outputs[0], mr.inputs[0])
    mx = t.nodes.new('ShaderNodeMixRGB'); mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1; t.links.new(h.outputs[0], mx.inputs[1]); t.links.new(mr.outputs[0], mx.inputs[2]); t.links.new(mx.outputs[0], b.inputs['Base Color']); t.links.new(tex('roughness.png').outputs[0], b.inputs['Roughness'])
    nm = t.nodes.new('ShaderNodeNormalMap'); t.links.new(tex('normal.png').outputs[0], nm.inputs['Color']); bp = t.nodes.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = .25; bp.inputs['Distance'].default_value = .02; t.links.new(ns.outputs[0], bp.inputs['Height']); t.links.new(nm.outputs[0], bp.inputs['Normal']); t.links.new(bp.outputs[0], b.inputs['Normal'])
    bpy.ops.mesh.primitive_plane_add(size=40); p = bpy.context.object; p.data.materials.append(m); return p


bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, name + '.glb')); G = [o for o in bpy.data.objects if o.type == 'MESH']; roots = [o for o in bpy.data.objects if o.parent is None]
lo, hi = shots.box(G); mid = (lo + hi) / 2; s = 1 if SHOT['face'] == 'left' else -1
T = Matrix.Rotation(math.radians(90 * s), 4, 'Y') @ Matrix.Translation(-mid)
for o in roots: o.matrix_world = T @ o.matrix_world
bpy.context.view_layer.update(); lo, hi = shots.box(G); L = hi.y - lo.y
for o in roots: o.matrix_world = Matrix.Translation((0, 0, -lo.z + .002)) @ Matrix.Rotation(math.radians(1.2), 4, 'X') @ o.matrix_world
bpy.context.view_layer.update(); lo, hi = shots.box(G)
for o in roots: o.matrix_world = Matrix.Translation((0, 0, -lo.z)) @ o.matrix_world
shots.gpu(sc, 220); bench(); up = V((s, 0, 0)); sc.view_settings.view_transform = 'Filmic'; sc.view_settings.look = 'Medium High Contrast'
# a window on one side, a warm room lamp, a dim room: what a phone photo has
shots.world((.56, .58, .62), .32); X = up.x
for i in (-1, 1): shots.area((X * 6.5, i * 1.6 + 1.5, 5.5), (0, 0, 0), 2.6, 520, (.92, .96, 1.))
shots.area((-X * 5, -3.5, 6), (0, 0, 0), .9, 160, (1, .78, .55)); shots.area((X * .5, 6, 5), (0, 0, 0), 1.2, 90, (1, .95, .88))
def cam(at, to, lens, f):
    c = shots.camera(at, to, lens); d = (V(to) - V(at)).normalized(); r = d.cross(up).normalized(); u = r.cross(d); c.matrix_world = Matrix.Translation(V(at)) @ Matrix((r, u, -d)).transposed().to_4x4() @ Matrix.Rotation(math.radians(SHOT['turn'] if f > 5 else -6), 4, 'Z'); c.data.dof.use_dof = True; c.data.dof.focus_distance = (V(to) - V(at)).length; c.data.dof.aperture_fstop = f * .1 if f < 5 else 4; return c
if 'bench' in a: cam((-X * 1.5, .1, SHOT['high']), (SHOT['mid'][0], SHOT['mid'][1], .1), SHOT['lens'], 16); shots.shoot(os.path.join(OUT, '_bench.png'), 1520, 800)
if 'close' in a: (cx, cy), h = SHOT['close']; cam((-X * .7, cy - .2, h), (cx * X, cy, .12), 34, 4.); shots.shoot(os.path.join(OUT, '_close.png'), 1520, 1012)
