"""container.py (24 Dec 2026): the 20 ft shipping container of the crate opening, built by code in Blender, in studs (3.4 studs = 1 m).
Shapes and counts from real door ends (sheet/container_sheet.png): 5 wide horizontal bends per door, 4 lock rods with 2 handles, 8 hinges,
rubber seals, corner castings, hazard paint on the header, bends in the side walls. No company name: the number on it is made up.
  "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --factory-startup --python container.py
-> container.glb: Frame, Walls, DoorL, DoorR (greys: MeshPart.Color paints them) | SteelL, SteelR (go with a door), Trim, Inside, Ground
   (own colours). Soft shadows are baked into the corner colours. container.json: sizes and hinges.
Axes: Blender x right, y into the container, z up -> Roblox x, y up, z towards the viewer. The door end stands at z = 0, the ground at y = 0"""
import bpy, json, math, os, random
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__))
W, H, L = 8.3, 8.8, 20.6
DW, DZ0, DZ1 = W / 2 - .62, .62, H - .66        # a door: width, bottom, top
random.seed(4)
OBJ = {}
def add(o, pts, col): OBJ.setdefault(o, []).append(([Vector(p) for p in pts], col))
def box(o, x0, x1, y0, y1, z0, z1, col, skip=''):
    """skip: faces nobody can see: l r (x) f b (y) d u (z)"""
    F = dict(l=[(x0,y1,z0),(x0,y0,z0),(x0,y0,z1),(x0,y1,z1)], r=[(x1,y0,z0),(x1,y1,z0),(x1,y1,z1),(x1,y0,z1)],
             f=[(x0,y0,z0),(x1,y0,z0),(x1,y0,z1),(x0,y0,z1)], b=[(x1,y1,z0),(x0,y1,z0),(x0,y1,z1),(x1,y1,z1)],
             d=[(x0,y1,z0),(x1,y1,z0),(x1,y0,z0),(x0,y0,z0)], u=[(x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1)])
    for k, p in F.items():
        if k not in skip: add(o, p, col)
G = lambda v: (v, v, v)
# --- the frame
for s in (-1, 1):
    a, b = sorted((s * W / 2, s * (W / 2 - .58)))
    for zz in ((.42, 2.2), (2.2, 5.2), (5.2, H - .42)): box('Frame', a, b, 0, .5, *zz, G(.95), 'ud')
    box('Frame', a, b, L - .5, L, .42, H - .42, G(.95), 'udf')
    c, d = sorted((s * W / 2, s * (W / 2 - .3)))
    box('Frame', c, d, .5, L - .5, H - .36, H - .04, G(.95), 'fb')     # top rail
    box('Frame', c, d, .5, L - .5, .16, .62, G(.95), 'fb')             # bottom rail
    for y0, y1 in ((-.04, .6), (L - .6, L + .04)):                     # corner castings and their holes
        for z0 in (0, H - .44):
            e, f = sorted((s * (W / 2 + .04), s * (W / 2 - .62)))
            box('Frame', e, f, y0, y1, z0, z0 + .44, G(.72))
            if y0 < 0:
                m = (e + f) / 2; q = [(m + .17 * math.cos(t) * 1.1, y0 - .06, z0 + .22 + .12 * math.sin(t)) for t in [i * math.pi / 3 for i in range(6)]]
                add('Trim', q, G(.03))
box('Frame', -W / 2 + .58, W / 2 - .58, 0, .5, H - .62, H - .06, G(.95), 'lr')     # header
box('Frame', -W / 2 + .58, W / 2 - .58, 0, .5, .14, .58, G(.95), 'lr')             # sill
box('Frame', -W / 2 + .58, W / 2 - .58, L - .4, L, H - .5, H - .06, G(.95), 'lrf')
for s in (-1, 1):                                                                  # hazard paint, both ends of the header
    for i in range(4):
        x = s * (W / 2 - .78 - i * .42)
        add('Trim', [(x - .1 - .12, -.05, H - .54), (x + .1 - .12, -.05, H - .54), (x + .1 + .12, -.05, H - .16), (x - .1 + .12, -.05, H - .16)], (.86, .62, .06))
# --- the bent walls (outside) and roof
def bends(y0, y1, n, depth):
    """trapezoid bends: (place, depth) points"""
    p = (y1 - y0) / n; out = []
    for i in range(n):
        a = y0 + i * p
        out += [(a, 0), (a + .3 * p, 0), (a + .5 * p, depth), (a + .8 * p, depth)]
    return out + [(y1, 0)]
for s in (-1, 1):
    B = bends(.5, L - .5, 20, .16)
    for (a, da), (b, db) in zip(B, B[1:]):
        xa, xb = s * (W / 2 - .06 - da), s * (W / 2 - .06 - db)
        for z0, z1 in ((.62, 2.4), (2.4, H - .36)):
            p = [(xa, a, z0), (xb, b, z0), (xb, b, z1), (xa, a, z1)]
            add('Walls', p if s > 0 else p[::-1], G(.92))
B = bends(.5, L - .4, 10, .1)
for (a, da), (b, db) in zip(B, B[1:]): add('Walls', [(-W / 2 + .3, a, H - .1 - da), (W / 2 - .3, a, H - .1 - da), (W / 2 - .3, b, H - .1 - db), (-W / 2 + .3, b, H - .1 - db)], G(.92))
add('Walls', [(W / 2 - .58, L - .1, .5), (-W / 2 + .58, L - .1, .5), (-W / 2 + .58, L - .1, H - .5), (W / 2 - .58, L - .1, H - .5)], G(.92))
# --- inside: floor, bent walls, roof, back
IX, IZ0, IZ1 = W / 2 - .34, .62, H - .4
YS = [.12, 2, 5, 9, 14, L - .4]
for a, b in zip(YS, YS[1:]):
    for x0, x1 in ((-IX, -IX / 2), (-IX / 2, 0), (0, IX / 2), (IX / 2, IX)):
        t = .92 + .16 * random.random()
        add('Inside', [(x0, a, IZ0), (x1, a, IZ0), (x1, b, IZ0), (x0, b, IZ0)], (.50 * t, .38 * t, .25 * t))
    for x0, x1 in ((-IX, 0), (0, IX)): add('Inside', [(x1, a, IZ1), (x0, a, IZ1), (x0, b, IZ1), (x1, b, IZ1)], G(.62))
for s in (-1, 1):
    B = bends(.5, L - .4, 13, .14)
    for (a, da), (b, db) in zip(B, B[1:]):
        xa, xb = s * (IX - da), s * (IX - db)
        p = [(xb, b, IZ0), (xa, a, IZ0), (xa, a, IZ1), (xb, b, IZ1)]
        add('Inside', p if s > 0 else p[::-1], G(.66))
for i in range(6):
    x0, x1 = -IX + i * IX / 3, -IX + (i + 1) * IX / 3
    add('Inside', [(x0, L - .4, IZ0), (x1, L - .4, IZ0), (x1, L - .4, IZ1), (x0, L - .4, IZ1)], G(.66 if i % 2 else .58))
# --- the doors. Built closed; each turns round its outer edge
def door(side):
    n, st = ('DoorL', 'SteelL') if side < 0 else ('DoorR', 'SteelR')
    X = lambda u: side * (.04 + u * (DW - .04))                        # u 0 = the middle of the container, 1 = the hinge side
    U = [0, .07, .115, .5, .885, .93, 1]
    n5, zs, dep = 5, [DZ0], [0]
    top = DZ1 - 1.45; step = (top - DZ0 - .25) / n5                 # (flat at the top: the number stands there)
    for i in range(n5):                                                # 5 sunk bends
        z = DZ0 + .25 + i * step
        zs += [z, z + step * .17, z + step * .66, z + step * .83]; dep += [0, 1, 1, 0]
    zs.append(DZ1); dep.append(0)
    Y = lambda iu, iz: .1 + (.15 if dep[iz] and 1 < iu < len(U) - 2 else 0)
    for iz in range(len(zs) - 1):
        for iu in range(len(U) - 1):
            q = [(X(U[iu]), Y(iu, iz), zs[iz]), (X(U[iu + 1]), Y(iu + 1, iz), zs[iz]), (X(U[iu + 1]), Y(iu + 1, iz + 1), zs[iz + 1]), (X(U[iu]), Y(iu, iz + 1), zs[iz + 1])]
            add(n, q if side > 0 else q[::-1], G(.92))
    a, b = sorted((X(0), X(1)))
    box(n, a, b, .1, .3, DZ0, DZ1, G(.86), 'fb')
    # the inner face (seen while the doors stand open): the same five bends, and the black rubber seal round it
    UB, e = [.04, .115, .885, .96], .13
    zb, db = [DZ0 + e] + zs[1:-1] + [DZ1 - e], dep
    YB = lambda iu, iz: .3 + (.08 if db[iz] and 0 < iu < 3 else 0)
    for iz in range(len(zb) - 1):
        for iu in range(3):
            q = [(X(UB[iu]), YB(iu, iz), zb[iz]), (X(UB[iu + 1]), YB(iu + 1, iz), zb[iz]), (X(UB[iu + 1]), YB(iu + 1, iz + 1), zb[iz + 1]), (X(UB[iu]), YB(iu, iz + 1), zb[iz + 1])]
            add(n, q[::-1] if side > 0 else q, G(.8))
    c, d = sorted((X(UB[0]), X(UB[3])))
    for x0, x1, z0, z1 in ((a, b, DZ0, zb[0]), (a, b, zb[-1], DZ1), (a, c, zb[0], zb[-1]), (d, b, zb[0], zb[-1])):
        add(n, [(x1, .3, z0), (x0, .3, z0), (x0, .3, z1), (x1, .3, z1)], G(.07))
    # rubber seal round the door, just in front of it
    k, y = (.03, .035, .04), .04
    for x0, x1, z0, z1 in ((a, b, DZ0 - .02, DZ0 + .07), (a, b, DZ1 - .07, DZ1 + .02), (a, a + .07, DZ0 + .07, DZ1 - .07), (b - .07, b, DZ0 + .07, DZ1 - .07)):
        add(st, [(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)], k)
    # two lock rods: round, with a cam at both ends, three guides, a hub and a handle lying over to the next rod
    zinc = (.70, .72, .74)
    for j, u in enumerate((.25, .74)):
        x, r, yy = X(u), .075, -.1
        ring = [(r * math.cos(t), r * math.sin(t)) for t in [i * math.pi / 3 for i in range(6)]]
        for i in range(6):
            (p, q), (p2, q2) = ring[i], ring[(i + 1) % 6]
            add(st, [(x + p, yy + q, .5), (x + p2, yy + q2, .5), (x + p2, yy + q2, H - .5), (x + p, yy + q, H - .5)], zinc)
        for z in (.36, H - .62): box(st, x - .13, x + .13, -.2, -.02, z, z + .3, (.60, .62, .64), 'b')
        for z in (1.75, 4.5, 6.9): box(st, x - .17, x + .17, -.19, -.02, z, z + .16, (.55, .57, .6), 'b')
        zh = 2.55 + j * .55
        box(st, x - .14, x + .14, -.24, -.0, zh - .1, zh + .2, zinc, 'b')
        d = side * (1 if j == 0 else -1) * 1.02
        x0, x1 = sorted((x, x + d))
        box(st, x0, x1, -.3, -.22, zh, zh + .11, zinc)
        hx = x + d * .82
        box(st, hx - .11, hx + .11, -.22, -.02, zh - .12, zh + .2, (.55, .57, .6), 'b')
    for z in (1.1, 3.2, 5.4, 7.5):                                     # hinges, out over the post
        x0, x1 = sorted((X(.95), side * (W / 2 - .12)))
        box(st, x0, x1, -.1, -.02, z, z + .3, (.5, .52, .55), 'b')
    if side > 0:
        # the number and the plate on the right door
        def words(t, size, x, z, col):
            c = bpy.data.curves.new('t', 'FONT'); c.body = t; c.size = size; c.resolution_u = 1; c.align_x = 'LEFT'; c.space_character = 1.1
            o = bpy.data.objects.new('t', c); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.update()
            me = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); me.calc_loop_triangles()
            for tr in me.loop_triangles:
                p = [me.vertices[i].co for i in tr.vertices]
                p = [(x + v.x, .04, z + v.y) for v in p]
                if (Vector(p[1]) - Vector(p[0])).cross(Vector(p[2]) - Vector(p[0])).y > 0: p.reverse()
                add(st, p, col)
        words('MCRG', .4, X(.29) + .08, 7.64, (.86, .87, .88)); words('2412', .4, X(.29) + .08, 7.2, (.86, .87, .88))
    else:
        add(st, [(X(.70), .03, 1.35), (X(.52), .03, 1.35), (X(.52), .03, 2.1), (X(.70), .03, 2.1)], (.42, .41, .38))
door(-1); door(1)
# --- the ground: concrete that runs out into the dark
R = [0, 3, 6, 9, 12, 16, 21, 28]; N = 20; CY = 1
for a, b in zip(R, R[1:]):
    for i in range(N):
        t0, t1 = i * 2 * math.pi / N, (i + 1) * 2 * math.pi / N
        P = lambda r, t: (r * math.cos(t), CY + r * math.sin(t), 0)
        add('Ground', [P(a, t0), P(b, t0), P(b, t1), P(a, t1)] if a else [P(a, t0), P(b, t0), P(b, t1)], (.36, .37, .39))
# --- soft shadows into the corner colours
V, F, OWN = [], [], []
for o, L0 in OBJ.items():
    if o == 'Ground': continue
    for p, _ in L0: i = len(V); V += p; F.append(list(range(i, i + len(p)))); OWN.append(o)
V += [Vector(p) for p in ((-60, -60, -.01), (60, -60, -.01), (60, 60, -.01), (-60, 60, -.01))]; F.append([len(V) - 4, len(V) - 3, len(V) - 2, len(V) - 1]); OWN.append('floor')
T = BVHTree.FromPolygons(V, F)
DIRS = []
for i in range(72):
    z = math.sqrt(1 - (i + .5) / 72); t = i * 2.399963; r = math.sqrt(1 - z * z); DIRS.append(Vector((r * math.cos(t), r * math.sin(t), z)))
MOVES = {'DoorL': 'L', 'SteelL': 'L', 'DoorR': 'R', 'SteelR': 'R'}
def shade(o, p, n, reach):
    q = n.to_track_quat('Z', 'Y'); s = p + n * .02; f = 0
    for d in DIRS:
        d = q @ d; hit, _, idx, dist = T.ray_cast(s, d, reach)
        if hit is None: continue
        w = OWN[idx]
        if w in MOVES and MOVES.get(o) != MOVES[w]: k = .4 if o != 'Inside' else 0.
        elif w in MOVES or o not in MOVES: k = 1.
        else: k = .4
        f += k * (1 - dist / reach)
    return f / len(DIRS)
REACH = dict(Inside=11., Ground=7.); CAP = dict(Inside=.86, Ground=.92); tris = {}
sc = bpy.context.scene
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
for o, L0 in OBJ.items():
    vs, fs, cs = [], [], []
    for p, col in L0:
        n = (p[1] - p[0]).cross(p[2] - p[0]).normalized(); c = sum(p, Vector()) / len(p)
        i = len(vs); vs += p; fs.append(list(range(i, i + len(p))))
        for v in p:
            e = v + (c - v) * .04                                       # (a step in from the corner: it may lie in another piece)
            a = min(CAP.get(o, .46), shade(o, e, n, REACH.get(o, 1.3)) * (1.25 if o != 'Ground' else 1.5))
            k = 1 - a
            if o == 'Ground': k *= max(0., 1 - (Vector((v.x, v.y - CY, 0)).length / 28) ** .8) ** 1.5
            elif o != 'Inside': k *= (1 + .07 * noise.noise(v * .8)) * (1 - .16 * max(0., 1 - v.z / 2.6)) # patchy paint, dirt low down
            cs.append(tuple(max(0., min(1., x * k)) for x in col) + (1.,))
    me = bpy.data.meshes.new(o); me.from_pydata(vs, [], fs)
    ca = me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    for i, l in enumerate(me.loops): ca.data[i].color_srgb = cs[l.vertex_index]
    m = bpy.data.materials.new(o); m.use_nodes = True
    bs = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); vc = m.node_tree.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Col'
    m.node_tree.links.new(vc.outputs[0], bs.inputs['Base Color']); bs.inputs['Roughness'].default_value = .6
    me.materials.append(m); ob = bpy.data.objects.new(o, me); sc.collection.objects.link(ob)
    me.calc_loop_triangles(); tris[o] = len(me.loop_triangles)
bpy.ops.export_scene.gltf(filepath=HERE + '/container.glb', export_format='GLB', export_colors=True, export_apply=True, export_yup=True)
bpy.ops.wm.save_as_mainfile(filepath=HERE + '/container.blend')
ext = {o: [[round(min(v[i] for p, _ in L0 for v in p), 3) for i in range(3)], [round(max(v[i] for p, _ in L0 for v in p), 3) for i in range(3)]] for o, L0 in OBJ.items()}
json.dump(dict(size=[W, H, L], hinge=[round(DW, 3), .2], tris=tris, total=sum(tris.values()), box=ext), open(HERE + '/container.json', 'w'), indent=1)
print('TRIS', tris, sum(tris.values()))
