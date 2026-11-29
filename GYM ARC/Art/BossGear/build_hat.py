# GYM ARC: Flint's hard hat, faceted low-poly (29 Nov 2026). Sheet: hat_sheet.png (Gemini), measured in px with the
# head width 224 px = 1 unit, origin = the head's centre (head = 1x1x1 cube, top at z 0.5). Front = Blender -Y.
# Pieces (Roblox MeshParts in the FlintHeadgear accessory): HatShell (orange: dome, side ridges, brim) = Handle,
# HatBlack (centre ridge, strap, lamp housing), HatLens (neon), HatSticker (white).
import bpy, bmesh, math
from mathutils import Vector

SEG = 12
SE = 3.2                                  # superellipse: square-ish so the shell covers the head's corners
# shell rings (z, half X, half Y), from the sheet's front and side rows
SHELL = [(0.14, 0.58, 0.64), (0.30, 0.585, 0.645), (0.44, 0.57, 0.62), (0.57, 0.52, 0.58),
         (0.70, 0.45, 0.50), (0.79, 0.35, 0.39), (0.86, 0.20, 0.24)]
TOP_Z = 0.87
COL = {"HatShell": "#FF6A00", "HatBlack": "#16161A", "HatLens": "#FFE08A", "HatSticker": "#F4F4F4"}

def hexcol(h):
    # sRGB hex -> linear (Blender colour inputs are linear)
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c) + (1,)
def se(phi, ax, ay, e=SE):
    c, s = math.cos(phi), math.sin(phi)
    return Vector((ax * math.copysign(abs(c) ** (2 / e), c), ay * math.copysign(abs(s) ** (2 / e), s), 0))
PHIS = [-math.pi / 2 + 2 * math.pi * (i + 0.5) / SEG for i in range(SEG)]   # a facet (not an edge) faces front

def shell_half(z):
    # interpolated (halfX, halfY) of the shell at height z
    for (z0, x0, y0), (z1, x1, y1) in zip(SHELL, SHELL[1:]):
        if z0 <= z <= z1:
            f = (z - z0) / (z1 - z0); return x0 + (x1 - x0) * f, y0 + (y1 - y0) * f
    return SHELL[-1][1], SHELL[-1][2]

def new_obj(name, bm, emit=0.0):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me)
    mat = bpy.data.materials.get("M_" + name) or bpy.data.materials.new("M_" + name); mat.use_nodes = True
    b = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = hexcol(COL[name]); b.inputs["Roughness"].default_value = 0.6
    if emit:
        b.inputs["Emission Color"].default_value = hexcol(COL[name]); b.inputs["Emission Strength"].default_value = emit
    me.materials.append(mat); COLL.objects.link(ob); return ob

def box(bm, c, xa, ya, za, sx, sy, sz):
    vs = [bm.verts.new(c + xa * sx * dx + ya * sy * dy + za * sz * dz) for dx, dy, dz in
          [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]]
    for f in [(0,1,2,3),(4,7,6,5),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)]: bm.faces.new([vs[i] for i in f])

def prism(bm, c, axis, r, length, n=8, r2=None):
    # an n-sided prism from c along axis (unit Vector), radius r (end radius r2)
    axis = axis.normalized(); a = axis.cross(Vector((0, 0, 1)))
    if a.length < 1e-6: a = axis.cross(Vector((1, 0, 0)))
    a.normalize(); b = axis.cross(a)
    r2 = r if r2 is None else r2
    ring0 = [bm.verts.new(c + (a * math.cos(2 * math.pi * k / n + math.pi / n) + b * math.sin(2 * math.pi * k / n + math.pi / n)) * r) for k in range(n)]
    ring1 = [bm.verts.new(c + axis * length + (a * math.cos(2 * math.pi * k / n + math.pi / n) + b * math.sin(2 * math.pi * k / n + math.pi / n)) * r2) for k in range(n)]
    for k in range(n):
        k2 = (k + 1) % n; bm.faces.new((ring0[k], ring0[k2], ring1[k2], ring1[k]))
    bm.faces.new(list(reversed(ring0))); bm.faces.new(ring1)

scn = bpy.data.scenes.get("GYM ARC") or bpy.data.scenes.new("GYM ARC"); bpy.context.window.scene = scn
COLL = bpy.data.collections.get("FlintHat")
if COLL:
    for o in list(COLL.objects): bpy.data.objects.remove(o, do_unlink=True)
else:
    COLL = bpy.data.collections.new("FlintHat"); scn.collection.children.link(COLL)

# ---------------- HatShell: dome (loft of superellipse rings, capped) + an inner skin + the brim + side ridges
bm = bmesh.new()
rings = [[bm.verts.new(se(p, hx, hy) + Vector((0, 0, z))) for p in PHIS] for z, hx, hy in SHELL]
for r0, r1 in zip(rings, rings[1:]):
    for k in range(SEG):
        k2 = (k + 1) % SEG; bm.faces.new((r0[k], r0[k2], r1[k2], r1[k]))
top = bm.verts.new(Vector((0, 0, TOP_Z)))
for k in range(SEG): bm.faces.new((rings[-1][k], rings[-1][(k + 1) % SEG], top))
# brim: flat ring from just inside the shell base out to the peaked outline, drooping toward the front tip
BR_IN = 0.97; BR_T = 0.045
bi_t, bo_t, bi_b, bo_b = [], [], [], []
z0, hx0, hy0 = SHELL[0]
for p in PHIS:
    s = math.sin(p)
    droop = 0.05 * max(0.0, -s) ** 2
    out = se(p, 0.665, 0.92 if s < 0 else 0.70, 2.4)
    inn = se(p, hx0 * BR_IN, hy0 * BR_IN)
    zt = z0 + 0.015 - droop
    bi_t.append(bm.verts.new(inn + Vector((0, 0, zt + 0.02)))); bo_t.append(bm.verts.new(out + Vector((0, 0, zt))))
    bi_b.append(bm.verts.new(inn + Vector((0, 0, zt - BR_T)))); bo_b.append(bm.verts.new(out + Vector((0, 0, zt - BR_T))))
for k in range(SEG):
    k2 = (k + 1) % SEG
    bm.faces.new((bi_t[k], bo_t[k], bo_t[k2], bi_t[k2]))       # top
    bm.faces.new((bi_b[k2], bo_b[k2], bo_b[k], bi_b[k]))       # underside
    bm.faces.new((bo_t[k], bo_b[k], bo_b[k2], bo_t[k2]))       # outer lip
    bm.faces.new((bi_t[k2], bi_b[k2], bi_b[k], bi_t[k]))       # inner wall (hidden by the head)
# inside of the dome: a dark-less closing skin so the shell has no open bottom edge
inner = [bm.verts.new(se(p, hx0 * 0.96, hy0 * 0.96) + Vector((0, 0, z0))) for p in PHIS]
for k in range(SEG):
    k2 = (k + 1) % SEG; bm.faces.new((rings[0][k2], rings[0][k], inner[k], inner[k2]))
bm.faces.new(list(reversed(inner)) if False else inner)
# side ridges: raised orange strips on the upper shell, along Y
for sx in (-1, 1):
    for i in range(4):
        y0 = -0.32 + i * 0.18; y1 = y0 + 0.18
        def onshell(y):
            # the shell surface point at x = sx*0.30, y: walk down from the top until outside the ring
            z = 0.86
            while z > 0.3:
                hx, hy = shell_half(z)
                if (abs(0.30 / hx) ** SE + abs(y / hy) ** SE) <= 1: break
                z -= 0.005
            return Vector((sx * 0.30, y, z))
        a, b = onshell(y0), onshell(y1)
        c = (a + b) / 2; t = (b - a).normalized(); n = Vector((sx * 0.45, 0, 1)).normalized()
        box(bm, c + n * 0.025, Vector((1, 0, 0)), t, n, 0.035, (b - a).length / 2 + 0.005, 0.03)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("HatShell", bm)

# ---------------- HatBlack: centre ridge over the top, the lamp strap, the lamp housing
bm = bmesh.new()
# centre ridge: strip following the YZ outline from the front (z 0.60) over the top to the back (z 0.30)
prof = [Vector((0, -shell_half(0.635)[1], 0.635))]          # the sheet's ridge stops above the sticker
for z, hx, hy in SHELL[4:]:
    prof.append(Vector((0, -hy, z)))
prof.append(Vector((0, 0, TOP_Z)))
for z, hx, hy in reversed(SHELL[1:]):
    prof.append(Vector((0, hy, z)))
prof = [p for p in prof if not (p.y > 0 and p.z < 0.30)]
RW, RH = 0.10, 0.055
cross = []
for i, p in enumerate(prof):
    q0 = prof[max(i - 1, 0)]; q1 = prof[min(i + 1, len(prof) - 1)]
    t = (q1 - q0).normalized(); n = Vector((0, t.z, -t.y))
    if n.dot(p - Vector((0, 0, 0.3))) < 0: n = -n
    cross.append([p + Vector((-RW, 0, 0)) - n * 0.01, p + Vector((RW, 0, 0)) - n * 0.01,
                  p + Vector((RW * 0.8, 0, 0)) + n * RH, p + Vector((-RW * 0.8, 0, 0)) + n * RH])
vs = [[bm.verts.new(v) for v in c] for c in cross]
for a, b in zip(vs, vs[1:]):
    for k in range(4):
        k2 = (k + 1) % 4; bm.faces.new((a[k], b[k], b[k2], a[k2]))
bm.faces.new(list(reversed(vs[0]))); bm.faces.new(vs[-1])
# strap: band round the shell at z 0.26..0.385
SZ0, SZ1, SO = 0.26, 0.385, 0.035
st = []
for z in (SZ0, SZ1):
    hx, hy = shell_half(z)
    st.append(([bm.verts.new(se(p, hx, hy) + Vector((0, 0, z))) for p in PHIS],
               [bm.verts.new(se(p, hx + SO, hy + SO) + Vector((0, 0, z))) for p in PHIS]))
(i0, o0), (i1, o1) = st
for k in range(SEG):
    k2 = (k + 1) % SEG
    bm.faces.new((o0[k], o0[k2], o1[k2], o1[k]))       # outside
    bm.faces.new((i0[k2], i0[k], i1[k], i1[k2]))       # inside (in the shell)
    bm.faces.new((i0[k], i0[k2], o0[k2], o0[k]))       # bottom
    bm.faces.new((i1[k2], i1[k], o1[k], o1[k2]))       # top
# lamp housing: chunky octagon pointing forward, sitting on the strap
LZ = 0.33; hx, hy = shell_half(LZ)
lamp0 = Vector((0, -(hy + SO) + 0.02, LZ))
prism(bm, lamp0, Vector((0, -1, 0)), 0.18, 0.20, 8, 0.21)                 # body flaring to the bezel
prism(bm, lamp0 + Vector((0, -0.20, 0)), Vector((0, -1, 0)), 0.21, 0.05, 8, 0.21)  # bezel
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("HatBlack", bm)

# ---------------- HatLens: glowing octagon set into the bezel
bm = bmesh.new()
prism(bm, lamp0 + Vector((0, -0.235, 0)), Vector((0, -1, 0)), 0.155, 0.03, 8, 0.135)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("HatLens", bm, emit=3.0)

# ---------------- HatSticker: white plate on the front slope above the lamp
bm = bmesh.new()
z = 0.55; hx, hy = shell_half(z); hx2, hy2 = shell_half(z + 0.05)
p = Vector((0, -hy, z)); slope = (Vector((0, -hy2, z + 0.05)) - p).normalized(); n = Vector((0, -slope.z, slope.y))
if n.y > 0: n = -n
box(bm, p + n * 0.012, Vector((1, 0, 0)), slope, n, 0.17, 0.055, 0.012)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("HatSticker", bm)

tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in COLL.objects)
print("FlintHat", [o.name for o in COLL.objects], "tris", tris)
