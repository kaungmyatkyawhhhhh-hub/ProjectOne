"""blender -b --factory-startup --python tools/guns/ladder/run.py -- [StunGun Handcuffs Shotgun Smg Rifle] [noview] [icons] [moved] [out=<folder for the pictures>]
Builds each tool, checks it (triangles, faces close together with the moving parts at rest and moved, open places seen from 26 sides), writes <Name>.glb,
its pictures, and with all five: LadderKit.glb (to upload), LadderKit.info.json and LadderPoints.luau (Grip, OffHand, Muzzle, Shell, pivots)."""
import sys, os, json
D = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [D, os.path.join(D, '..', 'kit'), os.path.join(D, '..', '..', 'crime_kit')]
import bpy
from kitlib import *
import build_ladder as L, build_guns as K, preview
B = preview.B; a = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []; OUT = next((x[4:] for x in a if x.startswith('out=')), D); which = [x for x in a if x in L.ALL] or list(L.ALL)


def moved(parts, mv):
    """The same tool with its moving parts at the other end of their way."""
    out = []
    for p in parts:
        q = Mesh(p.name); v = mv.get(p.name, {}); X = Matrix.Identity(4)
        if 'travel' in v: X = Matrix.Translation(V((0, 0, v['travel'])))
        if 'shut_deg' in v:      # about the jaw's own X, which lies across the tool
            o = Matrix.Translation(V(v['pivot'])); X = o @ Matrix.Rotation(math.radians(v['shut_deg']), 4, 'X') @ o.inverted()
        q.T = [([X @ V(c) for c in t[0]], [X.to_3x3() @ V(n) for n in t[1]], t[2], t[3]) for t in p.T]; out.append(q)
    return out


def holes(parts, n=200):
    """Rays from 26 sides (1 million): which parts are hit on the inside of a face, so something is open there."""
    P, F, T, out = [], [], [], {}
    for m in parts:
        for t in m.T: F.append((len(P), len(P) + 1, len(P) + 2)); P += t[0]; T.append((m.name, t[3]))
    tree = BVHTree.FromPolygons(P, F); c = V([(min(p[k] for p in P) + max(p[k] for p in P)) / 2 for k in range(3)]); r = max((p - c).length for p in P); G = [(P[f[1]] - P[f[0]]).cross(P[f[2]] - P[f[0]]).normalized() for f in F]
    for x, y, z in ((x, y, z) for x in (-1, 0, 1) for y in (-1, 0, 1) for z in (-1, 0, 1) if x or y or z):
        d = V((x + .013, y + .021, z + .017)).normalized(); u = d.orthogonal().normalized(); w = d.cross(u)
        for i in range(n):
            for j in range(n):
                h = tree.ray_cast(c + d * r * 3 + u * r * (2 * i / n - 1) + w * r * (2 * j / n - 1), -d)
                if h[0] is not None and G[h[2]].dot(d) < -.02: out[T[h[2]]] = out.get(T[h[2]], 0) + 1
    return out


def icon(name, parts):
    """The shop picture: 512, see-through, one camera and one light for every tool; only the zoom follows its length."""
    sc = preview.load(parts, L); sc.render.engine = 'BLENDER_EEVEE'; sc.eevee.taa_render_samples = 64; sc.view_settings.view_transform = 'Standard'; sc.render.film_transparent = True
    wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; bg = next(n for n in wd.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.7, .73, .8, 1); bg.inputs[1].default_value = .8
    cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; co.rotation_euler = B(V((3.6, 1.0, -1.6))).to_track_quat('Z', 'Y').to_euler(); co.rotation_euler.rotate_axis('Z', math.radians(-10)); X = co.rotation_euler.to_matrix(); I = X.inverted()
    P = [I @ B(p) for m in parts for t in m.T for p in t[0]]; lo = [min(p[k] for p in P) for k in range(3)]; hi = [max(p[k] for p in P) for k in range(3)]; c = X @ V([(p + q) / 2 for p, q in zip(lo, hi)]); w = max(hi[0] - lo[0], hi[1] - lo[1]); co.location = c + X @ V((0, 0, 12)); cam.type = 'ORTHO'; cam.ortho_scale = w / .92
    s = w / 2.4; at = V((c.x, c.z, -c.y)); q = lambda x, y, z: tuple(at + V((x, y, z)) * s)
    for loc, size, e, col in (((3, 5, -3), 2.5, 330, (1, 1, 1)), ((4, .5, 4), 2, 170, (1, .82, .6)), ((3, -3, -1), 3, 100, (.6, .8, 1)), ((-3, 4, 1), 2, 260, (.85, .92, 1))): preview.area(q(*loc), at, size * s, e * s * s, col)
    sc.render.resolution_x = sc.render.resolution_y = 512; sc.render.image_settings.color_mode = 'RGBA'; sc.render.filepath = os.path.join(OUT, 'icon_%s.png' % name); bpy.ops.render.render(write_still=True); sc.render.image_settings.color_mode = 'RGB'; sc.render.film_transparent = False


allp, INFO = [], {}
for w in which:
    P, points, mv = L.build(w); info = write_glb(os.path.join(D, w + '.glb'), P, markers=False, glow=L.GLOW); tris = sum(i['tris'] for i in info.values())
    print('TOOL %-10s %5d tris of %d %s  %s' % (w, tris, L.LIMIT[w], 'ok' if tris <= L.LIMIT[w] else 'TOO MANY', {k: (i['tris'], i['size']) for k, i in info.items()}))
    for lab, Q in (('rest', P), ('moved', moved(P, mv))):
        bad = flicker(Q, .049); near = {k: v for k, v in bad.items() if k[4] < .0101}; print('  flicker %s: under 0.01 = %d, under 0.049 = %d' % (lab, len(near), len(bad)))
        for k, v in sorted(near.items(), key=lambda q: q[0][4])[:8]: print('     ', k, v)
    print('  open edges', {p.name: open_edges(p) for p in P}); print('  seen from inside', holes(P), '| moved', holes(moved(P, mv)))
    for n, i in info.items(): INFO[n] = dict(i, tool=w, **({'points': points} if n == w else mv[n]))
    if 'noview' not in a: L.VIEWS = L.views(P); preview.shots(w, P, L, OUT, [])
    if 'moved' in a: preview.shots(w + '_moved', moved(P, mv), L, OUT, ['only=side,threequarter2'])
    if 'icons' in a: icon(w, P)
    allp += P
if 'icons' in a:
    for w in ('kite', 'monsoon'): icon(K.NAMES[w], K.build(w))
if len(which) == len(L.ALL):
    info = write_glb(os.path.join(D, 'LadderKit.glb'), allp, glow=L.GLOW); json.dump(INFO, open(os.path.join(D, 'LadderKit.info.json'), 'w'), indent=1); print('TOTAL', sum(i['tris'] for i in INFO.values()))
    vec = lambda p: 'Vector3.new(%s)' % ', '.join('%g' % round(x, 3) for x in p); o = ['-- LadderPoints: written by tools/guns/ladder/run.py, never by hand. Studs, counted from where the hand holds the tool', '-- (the kit\'s 0,0,0; muzzle to -Z, right side +X), as the Muzzle numbers in ../kit/GunKitPlace.luau.', 'return {']
    for w in which:
        o.append('\t%s = {' % w); o += ['\t\t%s = %s,' % (k, vec(p)) for k, p in INFO[w]['points'].items()]; o.append('\t\tParts = {')
        for n, i in INFO.items():
            if i['tool'] == w and n != w: o.append('\t\t\t%s = { Pivot = %s%s%s }, -- %s' % (n, vec(i['pivot']), ', Travel = %g' % i['travel'] if 'travel' in i else '', ', ShutDeg = %g' % i['shut_deg'] if 'shut_deg' in i else '', i['move']))
        o += ['\t\t},', '\t},']
    open(os.path.join(D, 'LadderPoints.luau'), 'w', newline='\n').write('\n'.join(o + ['}', '']))
