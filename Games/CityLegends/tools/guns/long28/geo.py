"""long28/geo.py: the shapes for the three long guns (28 Dec 2026). Runs in Blender 3.6.
A point is (z, y) in units: 150 units = 1 stud, counted from the hand, z grows to the back, y grows DOWN (as in ../ladder/build_ladder.py);
x grows to the gun's right. In Blender: X = x, Y = -z, Z = -y, so the glTF export gives Roblox's own directions (muzzle -Z, up +Y)."""
import bpy, bmesh, math
from mathutils import Vector as V, Matrix
from mathutils.geometry import tessellate_polygon
FAR = False      # the light version leaves the small things out and uses fewer sides


def B(z, y, x=0.): return V((x, -z, -y))
def rect(z0, z1, y0, y1): return [(z0, y0), (z1, y0), (z1, y1), (z0, y1)]


def rounded(px, r, n=3):
    """An outline with round corners. r = one number or one per corner."""
    out = []; m = len(px)
    for i, p in enumerate(px):
        R = r[i] if isinstance(r, (list, tuple)) else r; p = V((*p, 0)); a = V((*px[i - 1], 0)) - p; b = V((*px[(i + 1) % m], 0)) - p
        ang = a.angle(b)
        if R <= 0 or ang > 3.05: out.append((p.x, p.y)); continue
        d = min(R / math.tan(ang / 2), a.length * .48, b.length * .48); R2 = d * math.tan(ang / 2); c = p + (a.normalized() + b.normalized()).normalized() * (R2 / math.sin(ang / 2))
        s, e = p + a.normalized() * d - c, p + b.normalized() * d - c; t = s.angle(e); k = max(1, n if t > .5 else n - 1); ax = s.cross(e).normalized()
        for j in range(k + 1): q = c + Matrix.Rotation(t * j / k, 3, ax) @ s; out.append((q.x, q.y))
    return out


def arc(cz, cy, r, a0, a1, n): return [(cz + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]
def oval(cz, cy, rz, ry, n=16): return [(cz + rz * math.cos(2 * math.pi * i / n), cy + ry * math.sin(2 * math.pi * i / n)) for i in range(n)]
def stadium(z0, z1, y0, y1, n=4): return rounded(rect(z0, z1, y0, y1), min(z1 - z0, y1 - y0) / 2 - .01, n)


def new(name, bm):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o


def apply(o):
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.clear(); o.data = me; return o


def slab(px, half, x=0., name='slab'):
    """An outline pushed out to both sides of x."""
    bm = bmesh.new(); a = [bm.verts.new(B(z, y, x - half)) for z, y in px]; b = [bm.verts.new(B(z, y, x + half)) for z, y in px]; n = len(px)
    bm.faces.new(a); bm.faces.new(b)
    for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    return new(name, bm)


def rings(R, name='loft', caps=True, closed=False):
    """Sections (lists of Blender points, all as long) joined one after the other."""
    bm = bmesh.new(); L = [[bm.verts.new(p) for p in r] for r in R]; n = len(R[0]); m = len(R)
    for i in range(m if closed else m - 1):
        for j in range(n): bm.faces.new((L[i][j], L[i][(j + 1) % n], L[(i + 1) % m][(j + 1) % n], L[(i + 1) % m][j]))
    if caps and not closed: bm.faces.new(L[0]); bm.faces.new(L[-1])
    return new(name, bm)


def turn(prof, n=20, at=(0, 0), axis='z', x=0., name='turn', closed=False):
    """A lathe: prof = (radius, along). axis 'z': along the barrel (along = z); 'x': across, along = x; 'y': upright, along = y."""
    n = max(6, n // 2) if FAR else n; R = []
    for r, h in prof:
        q = []
        for i in range(n):
            a = 2 * math.pi * (i + .5) / n; c, s = r * math.cos(a), r * math.sin(a)
            q.append(B(h, at[1] + s, x + c) if axis == 'z' else B(at[0] + c, at[1] + s, h) if axis == 'x' else B(at[0] + c, h, x + s))
        R.append(q)
    o = rings(R, name, True, closed); return clean(o)


def clean(o, d=.02):
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=d); bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=d / 2); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free(); return o


def se(hw, top, bot, e=2.6, n=20, shape=None):
    """A section of a stock: superellipse, half width hw, from top to bot. shape(t) = width factor, t -1 top .. 1 bottom. Returns (x, y)."""
    n = max(8, n // 2) if FAR else n; out = []; c, h = (top + bot) / 2, (bot - top) / 2
    for i in range(n):
        a = 2 * math.pi * (i + .5) / n; ca, sa = math.cos(a), math.sin(a); X = math.copysign(abs(ca) ** (2 / e), ca); Y = math.copysign(abs(sa) ** (2 / e), sa)
        out.append((X * hw * (shape(Y) if shape else 1), c + Y * h))
    return out


def loft(secs, name='loft'):
    """secs: (z, [(x, y)..]) or (z, sec, tilt) with tilt = z added per y unit counted from the section's middle."""
    R = []
    for s in secs:
        z, q = s[0], s[1]; t = s[2] if len(s) > 2 else 0; m = sum(p[1] for p in q) / len(q); R.append([B(z + t * (y - m), y, x) for x, y in q])
    return rings(R, name)


def cut(o, *tools, op='DIFFERENCE'):
    for t in tools:
        m = o.modifiers.new('b', 'BOOLEAN'); m.object = t; m.operation = op; m.solver = 'EXACT'; apply(o); bpy.data.objects.remove(t)
    return clean(o, .03)


def bevel(o, w=1., seg=2, angle=28):
    if FAR: return o
    m = o.modifiers.new('v', 'BEVEL'); m.width = w; m.segments = seg; m.limit_method = 'ANGLE'; m.angle_limit = math.radians(angle); m.use_clamp_overlap = True; m.miter_outer = 'MITER_ARC'; return clean(apply(o), .015)


def strip(px, half, t, x=0., name='strip'):
    """A flat band bent along points; t = its thickness."""
    n = len(px); L, R = [], []
    for i in range(n):
        a, b = V((*px[max(0, i - 1)], 0)), V((*px[min(n - 1, i + 1)], 0)); d = (b - a).normalized(); w = V((-d.y, d.x, 0)) * t / 2; p = V((*px[i], 0)); L.append((p + w)[:2]); R.append((p - w)[:2])
    return slab(L + R[::-1], half, x, name)


def wire(P, r, k=10, name='wire', closed=False):
    """A round rod through points (x, y, z)."""
    P = [B(z, y, x) for x, y, z in P]; n = len(P); u = None; R = []; k = max(5, k // 2) if FAR else k
    for i in range(n):
        a, b = (P[i - 1], P[(i + 1) % n]) if closed or 0 < i < n - 1 else (P[max(0, i - 1)], P[min(n - 1, i + 1)]); d = (b - a).normalized()
        u = d.orthogonal() if u is None else u; u = (u - d * u.dot(d)).normalized(); w = d.cross(u); R.append([P[i] + (u * math.cos(2 * math.pi * j / k) + w * math.sin(2 * math.pi * j / k)) * r for j in range(k)])
    return rings(R, name, closed=closed)


class Gun:
    """Collects parts. piece = the moving part it belongs to, mat = its material, mirror = both sides are the same (they share the picture)."""
    def __init__(self, name, body): self.name, self.body, self.parts = name, body, []

    def add(self, o, mat, piece=None, mirror=True, small=False):
        if FAR and small: bpy.data.objects.remove(o); return
        bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.triangulate(bm, faces=bm.faces, ngon_method='EAR_CLIP')
        if mirror:
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, 0), plane_no=(1, 0, 0), dist=.004, clear_inner=True); bmesh.ops.triangulate(bm, faces=bm.faces)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=.01); bmesh.ops.triangulate(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free()
        self.parts.append((o, mat, piece or self.body, mirror))


def pillow(px, hw, R, k=4, width=None, name='pillow'):
    """A side outline as a rounded body: the edge runs over R units into the flat side (stocks). width(z, y) = factor on x."""
    A = sum(px[i][0] * px[(i + 1) % len(px)][1] - px[(i + 1) % len(px)][0] * px[i][1] for i in range(len(px))); P = px if A > 0 else px[::-1]; n = len(P); N = []
    for i in range(n):
        a, b = V((*P[i - 1], 0)), V((*P[(i + 1) % n], 0)); d = (b - a).normalized(); N.append((-d.y, d.x))
    k = 2 if FAR else k; H = [(R * (1 - math.cos(math.pi / 2 * j / k)), hw - R + R * math.sin(math.pi / 2 * j / k)) for j in range(k + 1)]; out = []
    for i0, x in [(a, -b) for a, b in H[::-1]] + H:
        out.append([(lambda z, y: B(z, y, x * (width(z, y) if width else 1)))(p[0] + q[0] * i0, p[1] + q[1] * i0) for p, q in zip(P, N)])
    o = rings(out, name, caps=False); bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table(); m = len(out)
    for r in (0, m - 1): bm.faces.new([bm.verts[r * n + i] for i in range(n)])      # one flat face, its edge is exactly the ring: no cracks
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free(); return o


def waisted(o, width, dz=14, ys=()):
    """x times width(z, y); first cut into slices so the flat sides bend evenly."""
    bm = bmesh.new(); bm.from_mesh(o.data); Z = [-v.co.y for v in bm.verts]; z = min(Z) + dz
    while z < max(Z) and not FAR: bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, -z, 0), plane_no=(0, 1, 0), dist=.4); z += dz
    for y in ys: bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, -y), plane_no=(0, 0, 1), dist=.4)
    bmesh.ops.triangulate(bm, faces=bm.faces, ngon_method='EAR_CLIP'); print('waisted: open edges', sum(e.is_boundary for e in bm.edges))
    for v in bm.verts: v.co.x *= width(-v.co.y, -v.co.z)
    bm.to_mesh(o.data); bm.free(); return o


def sawn(o, z, front=False):
    """Everything behind z away (the open end stands inside a butt plate)."""
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, -z, 0), plane_no=(0, 1 if front else -1, 0), clear_outer=True)
    if True:      # both ends get a lid
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.01)      # the cut is convex: its corners in order round the middle
        P = [v for v in bm.verts if abs(v.co.y + z) < .02]; m = sum((v.co for v in P), V((0, 0, 0))) / len(P)
        for f in [f for f in bm.faces if all(v in P for v in f.verts)]: bm.faces.remove(f)
        bm.faces.new(sorted(P, key=lambda v: math.atan2(v.co.z - m.z, v.co.x - m.x)))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.triangulate(bm, faces=bm.faces, ngon_method='EAR_CLIP'); print('sawn: open edges', sum(e.is_boundary for e in bm.edges), 'bad', sum(not e.is_manifold for e in bm.edges))
    bm.to_mesh(o.data); bm.free(); return o
