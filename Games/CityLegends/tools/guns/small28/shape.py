"""Shapes for the small tools (28 Dec 2026): real centimetres, muzzle to -z, right side +x, up +y, 0,0,0 = the hand on the grip. 1 cm = 0.1 stud.
Outlines are (z, y) in the side picture; a third value 1 = a sharp corner, else the line bends softly through the point."""
import bpy, bmesh, math
from mathutils import Matrix, Vector as V
MATS = []          # every piece carries the same list of materials in the same order, so a cut keeps them
AX = {'x': Matrix(((0, 0, 1, 0), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))),      # outline (-z, y) pushed out along x
      'z': Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1))),     # outline (x, y) pushed along z
      'y': Matrix(((1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1)))}      # outline (x, -z) pushed along y


def b(x, y, z): return V((x, -z, y))


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); MATS.clear()


def soft(pts, n=6):
    """The outline as a fine line: straight between two corners, bent through the others."""
    N = len(pts); out = []; c = lambda i: len(pts[i % N]) > 2 and pts[i % N][2]
    for i in range(N):
        p0, p1, p2, p3 = (V(pts[(i + k) % N][:2]) for k in (-1, 0, 1, 2))
        if c(i) and c(i + 1): out.append(tuple(p1)); continue
        if c(i): p0 = p1 * 2 - p2 if False else p1 + (p1 - p2) * .3
        if c(i + 1): p3 = p2 + (p2 - p1) * .3
        a = max(1e-6, (p1 - p0).length ** .5); d = max(1e-6, (p2 - p1).length ** .5); e = max(1e-6, (p3 - p2).length ** .5)
        m1 = d * ((p1 - p0) / a - (p2 - p0) / (a + d) + (p2 - p1) / d); m2 = d * ((p2 - p1) / d - (p3 - p1) / (d + e) + (p3 - p2) / e)
        for k in range(n):
            t = k / n; out.append(tuple((2 * t**3 - 3 * t**2 + 1) * p1 + (t**3 - 2 * t**2 + t) * m1 + (-2 * t**3 + 3 * t**2) * p2 + (t**3 - t**2) * m2))
    return out


def finish(me, name, mat, keep=False):
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); me.materials.clear()
    for m in MATS: me.materials.append(m)
    k = [m.name for m in MATS].index(mat)
    if not keep:
        for p in me.polygons: p.material_index = k
    return o


def slab(outline, lo, hi, bev=.05, mat='steel', holes=(), axis='x', res=1, n=6, name='p'):
    """An outline pushed out from lo to hi with rounded edges. Holes are outlines too."""
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '2D'; cu.fill_mode = 'BOTH'
    for L in (outline, *holes):
        q = soft(L, n); sp = cu.splines.new('POLY'); sp.points.add(len(q) - 1); sp.use_cyclic_u = True
        for p, (u, v) in zip(sp.points, q): p.co = ((-u if axis in 'x' else u), (-v if axis == 'y' else v), 0, 1)
    cu.extrude = (hi - lo) / 2 - bev; cu.bevel_depth = bev; cu.bevel_resolution = res; cu.offset = -bev
    o = bpy.data.objects.new(name, cu); bpy.context.scene.collection.objects.link(o); dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); bpy.data.objects.remove(o)
    mid = (lo + hi) / 2; me.transform(AX[axis] @ Matrix.Translation((0, 0, -mid if axis == 'z' and False else mid)))
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0008); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    return finish(me, name, mat)


def box(x0, x1, y0, y1, z0, z1, mat='steel', bev=0, turn=0):
    """turn = degrees about x, round its own middle."""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); c = b((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
    for v in bm.verts: v.co = V((v.co.x * (x1 - x0), v.co.y * (z1 - z0), v.co.z * (y1 - y0)))
    if bev: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bev, segments=2, profile=.5, affect='EDGES')
    bm.transform(Matrix.Translation(c) @ Matrix.Rotation(math.radians(turn), 4, 'X')); me = bpy.data.meshes.new('box'); bm.to_mesh(me); bm.free()
    return finish(me, 'box', mat)


def lathe(at, to, prof, mat='steel', n=24):
    """prof = (radius, how far along). `to` = the direction it grows in (x, y, z)."""
    d = b(*to).normalized(); u = d.orthogonal().normalized(); w = d.cross(u); c = b(*at); bm = bmesh.new(); R = []
    for r, h in prof: R.append([bm.verts.new(c + d * h)] if r < 1e-6 else [bm.verts.new(c + d * h + (u * math.cos(6.283185 * i / n) + w * math.sin(6.283185 * i / n)) * r) for i in range(n)])
    for A, B in zip(R, R[1:]):
        for i in range(n):
            j = (i + 1) % n; q = [A[0]] if len(A) == 1 else [A[i], A[j]]; q += [B[0]] if len(B) == 1 else [B[j], B[i]]
            if len(q) > 2: bm.faces.new(q)
    for k, e in ((0, R[0]), (-1, R[-1])):
        if len(e) > 1 and prof[0] != prof[-1]: bm.faces.new(e)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); me = bpy.data.meshes.new('lathe'); bm.to_mesh(me); bm.free(); return finish(me, 'lathe', mat)


def join(L, name=None):
    L = [o for o in L if o]; bpy.ops.object.select_all(action='DESELECT')
    for o in L: o.select_set(True)
    bpy.context.view_layer.objects.active = L[0]
    if len(L) > 1: bpy.ops.object.join()
    if name: L[0].name = L[0].data.name = name
    return L[0]


def cut(a, tools, op='DIFFERENCE'):
    """Take tools out of a (or weld them on with op='UNION'), one after another; the tools are gone afterwards."""
    for t in (tools if isinstance(tools, (list, tuple)) else [tools]):
        me = None
        for k, (kind, d) in enumerate((('EXACT', 0), ('EXACT', .0023), ('EXACT', -.0031), ('FAST', .0017))):      # a cut that leaves nothing is tried again a hair to the side
            t.data.transform(Matrix.Translation((d, d * .7, d * .4))); m = a.modifiers.new('b', 'BOOLEAN'); m.object = t; m.operation = op; m.solver = kind
            if kind == 'EXACT': m.use_hole_tolerant = k != 1
            me = bpy.data.meshes.new_from_object(a.evaluated_get(bpy.context.evaluated_depsgraph_get())); a.modifiers.clear()
            box_ = lambda *M: [f(v.co[i] for q in M for v in q.vertices) for f in (min, max) for i in range(3)]
            if len(me.polygons) and (op != 'UNION' or max(abs(p - q) for p, q in zip(box_(me), box_(a.data, t.data))) < .02): break      # a weld must still reach as far as both pieces did
            print('  cut again:', a.name, 'by', t.name, kind)
        else: raise SystemExit('cut left nothing: %s by %s' % (a.name, t.name))
        a.data = me; bpy.data.objects.remove(t)
    return a


def weld(a, *t): return cut(a, list(t), 'UNION')


def dome(o, p, q, w, k, sides=True):
    """Bend a flat piece round the line p-q (z, y): at w from the line it lies k lower."""
    d = V((q[0] - p[0], q[1] - p[1])).normalized(); nrm = V((d.y, -d.x)); bm = bmesh.new(); bm.from_mesh(o.data)
    for i in range(-3, 4):
        t = w * i / 3; c = b(0, p[1] + nrm.y * t, p[0] + nrm.x * t); g = bm.verts[:] + bm.edges[:] + bm.faces[:]; bmesh.ops.bisect_plane(bm, geom=g, plane_co=c, plane_no=b(0, nrm.y, nrm.x), dist=1e-4)
    for v in bm.verts:
        z, y = -v.co.y, v.co.z; t = (V((z, y)) - V(p)).dot(nrm) / w; v.co.x -= math.copysign(k * min(t * t, 1.6), v.co.x)
    bm.to_mesh(o.data); bm.free(); return o
