# GYM ARC wrist wrap, faceted low-poly (29 Nov 2026). Sheet: wrap_sheet.png (Gemini): octagon cuff, gold top/bottom
# trims, 2 diagonal gold layer-step lines, black end tab across the outside with a gold hook-and-loop patch, thin
# thumb loop. Axis = Blender Z (= Roblox Y, along the forearm); band flat-to-flat 2.0 (Gear fits it to the wrist).
# Shared.Gear turns wraps 180 deg about X (FLIP): so in the FILE the thumb loop points UP (+Z) and the patch faces
# Blender +Y; after the flip the loop hangs toward the hand and the patch faces the front.
# Pieces / Gear ROLE: Wrap_Band, Wrap_Tab, Wrap_ThumbLoop = color; Wrap_Stripe, Wrap_Patch = trim.
import bpy, bmesh, math
from mathutils import Vector

N = 8
R = 1.0                     # flat-to-flat half width of the band
H = 0.60                    # half height (cuff height 1.2 = 0.6 x width, as asked on the sheet)
T = 0.12                    # padding thickness
BULGE = 0.04                # padded: the middle row sits a bit proud
COL = {"Wrap_Band": "#16161A", "Wrap_Tab": "#16161A", "Wrap_ThumbLoop": "#16161A", "Wrap_Stripe": "#F6C75A", "Wrap_Patch": "#F6C75A"}

def hexcol(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c) + (1,)
VR = R / math.cos(math.pi / N)                     # vertex radius of the octagon
ANG = [2 * math.pi * (k + 0.5) / N for k in range(N)]   # flats face +-X and +-Y
def oct_pt(k, r=VR): return Vector((math.cos(ANG[k % N]) * r, math.sin(ANG[k % N]) * r, 0))
def facet_frame(k):
    # centre direction of facet k (between vertex k and k+1) and its tangent
    a = (ANG[k % N] + ANG[(k + 1) % N]) / 2 if k % N != N - 1 else ANG[N - 1] + math.pi / N
    n = Vector((math.cos(a), math.sin(a), 0)); t = Vector((-n.y, n.x, 0)); return n, t

def new_obj(name, bm):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me)
    mat = bpy.data.materials.get("M_" + name) or bpy.data.materials.new("M_" + name); mat.use_nodes = True
    b = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = hexcol(COL[name]); b.inputs["Roughness"].default_value = 0.75
    me.materials.append(mat); COLL.objects.link(ob); ob.data.name = name; return ob

def quad_strip(bm, rows):
    vs = [[bm.verts.new(p) for p in r] for r in rows]
    for a, b in zip(vs, vs[1:]):
        for j in range(len(a)):
            k = (j + 1) % len(a); bm.faces.new((a[j], b[j], b[k], a[k]))
    return vs

scn = bpy.data.scenes.get("GYM ARC") or bpy.data.scenes.new("GYM ARC"); bpy.context.window.scene = scn
COLL = bpy.data.collections.get("WristWrap")
if COLL:
    for o in list(COLL.objects): bpy.data.objects.remove(o, do_unlink=True)
else:
    COLL = bpy.data.collections.new("WristWrap"); scn.collection.children.link(COLL)

# ---------------- Wrap_Band: padded octagon ring (outer rows bottom / mid / top, inner rows), closed
bm = bmesh.new()
outer = [[oct_pt(k) + Vector((0, 0, z)) for k in range(N)] for z in (-H, 0)] + [[oct_pt(k) + Vector((0, 0, H)) for k in range(N)]]
outer[1] = [oct_pt(k, VR + BULGE) for k in range(N)]
inner = [[oct_pt(k, VR - T) + Vector((0, 0, z)) for k in range(N)] for z in (H, -H)]
vs = quad_strip(bm, outer + inner + [outer[0]])
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Wrap_Band", bm)

def on_band(k, f, z, out=0.0):
    # point on the outer surface: facet k, fraction f along it, height z (follows the bulge), pushed out by `out`
    a, b = oct_pt(k), oct_pt(k + 1); p = a.lerp(b, f)
    n, _ = facet_frame(k)
    bul = BULGE * math.cos(math.pi / N) * (1 - abs(z) / H)
    return p + n * (bul + out) + Vector((0, 0, z))

# ---------------- Wrap_Stripe: gold trims at the top and bottom edges + 2 diagonal layer-step lines
bm = bmesh.new()
TR_H, TR_O, TR_IN = 0.09, 0.025, 0.05
for zc in (H - TR_IN - TR_H / 2, -H + TR_IN + TR_H / 2):
    rows = []
    for dz in (-TR_H / 2, TR_H / 2):
        rows.append([on_band(k, 0, zc + dz, TR_O) for k in range(N)])
    rows_in = [[on_band(k, 0, zc + dz, -0.005) for k in range(N)] for dz in (TR_H / 2, -TR_H / 2)]
    quad_strip(bm, rows + rows_in + [rows[0]])
# diagonal step lines: each climbs from the bottom trim to the top trim over 1.5 facets (the sheet's slanted edges)
LW = 0.05
for k0 in (3, 6):          # (facets 0-2 are under the tab)
    pts = []
    steps = 6
    for i in range(steps + 1):
        u = 1.5 * i / steps; k = k0 + int(u); f = u - int(u)
        if f == 0 and i == steps: k -= 1; f = 1.0
        z = -H + TR_IN + TR_H + (2 * (H - TR_IN - TR_H)) * i / steps
        pts.append((k, f, z))
    row_a = [on_band(k, f, z - LW, TR_O) for k, f, z in pts]
    row_b = [on_band(k, f, z + LW, TR_O) for k, f, z in pts]
    row_c = [on_band(k, f, z + LW, -0.005) for k, f, z in pts]
    row_d = [on_band(k, f, z - LW, -0.005) for k, f, z in pts]
    va = [[bm.verts.new(p) for p in r] for r in (row_a, row_b, row_c, row_d)]
    for i in range(steps):
        for r in range(4):
            r2 = (r + 1) % 4; bm.faces.new((va[r][i], va[r][i + 1], va[r2][i + 1], va[r2][i]))
    for i in (0, steps):
        f = [va[r][i] for r in range(4)]; bm.faces.new(f if i == steps else list(reversed(f)))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Wrap_Stripe", bm)

# ---------------- Wrap_Tab: the loose end strap across the outside (+Y in the file), rounded tip past one edge
# facets around +Y: facet 1 faces +Y (between ANG 67.5 and 112.5)
bm = bmesh.new()
TB_H, TB_O = 0.42, 0.05
segs = [(0, 0.55), (0, 1.0), (1, 0.5), (1, 1.0), (2, 0.45)]
rows = []
for z in (-TB_H, TB_H):
    rows.append([on_band(k, f, z, TB_O) for k, f in segs])
rows_in = [[on_band(k, f, z, 0.0) for k, f in segs] for z in (TB_H, -TB_H)]
allrows = rows + rows_in
vs = [[bm.verts.new(p) for p in r] for r in allrows]
n_ = len(segs)
for r in range(4):
    r2 = (r + 1) % 4
    for i in range(n_ - 1): bm.faces.new((vs[r][i], vs[r][i + 1], vs[r2][i + 1], vs[r2][i]))
bm.faces.new([vs[r][0] for r in reversed(range(4))])
# rounded tip at the far end: a half octagon fan
endc = on_band(2, 0.45, 0, TB_O); endi = on_band(2, 0.45, 0, 0.0)
n2, t2 = facet_frame(2)
tipo, tipi = [], []
for j in range(5):
    a = -math.pi / 2 + math.pi * j / 4
    off = t2 * math.cos(a) * 0.30 + Vector((0, 0, math.sin(a) * TB_H))
    tipo.append(bm.verts.new(endc + off)); tipi.append(bm.verts.new(endi + off))
co = bm.verts.new(endc); ci = bm.verts.new(endi)
for j in range(4):
    bm.faces.new((co, tipo[j], tipo[j + 1])); bm.faces.new((ci, tipi[j + 1], tipi[j]))
    bm.faces.new((tipo[j], tipi[j], tipi[j + 1], tipo[j + 1]))
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Wrap_Tab", bm)

# ---------------- Wrap_Patch: gold hook-and-loop patch on the tab, centred on the +Y facet, bevelled
bm = bmesh.new()
n1, t1 = facet_frame(1); c = on_band(1, 0.5, 0, TB_O)
PW, PH, PD, BV = 0.40, 0.24, 0.035, 0.03   # wide round the wrist, short along the arm (sheet)
def rect(w, h, d):
    return [bm.verts.new(c + n1 * d + t1 * x + Vector((0, 0, z))) for x, z in ((-w, -h), (w, -h), (w, h), (-w, h))]
base = rect(PW, PH, 0.0); top = rect(PW - BV, PH - BV, PD)
for i in range(4):
    j = (i + 1) % 4; bm.faces.new((base[i], base[j], top[j], top[i]))
bm.faces.new(top); bm.faces.new(list(reversed(base)))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Wrap_Patch", bm)

# ---------------- Wrap_ThumbLoop: thin octagon loop at -X, rising from the top edge (hangs to the hand after FLIP)
bm = bmesh.new()
LR, LT = 0.33, 0.05
cx = -(R - T * 0.5); cz = H + LR - 0.08
rings = []
for i in range(8):
    a = 2 * math.pi * i / 8
    cen = Vector((cx, math.cos(a) * LR * 0.55, cz + math.sin(a) * LR))
    rings.append([cen + Vector((dx, 0, 0)) + Vector((0, math.cos(a), math.sin(a) * 1.0)).normalized() * dr
                  for dx, dr in ((-LT, -LT), (LT, -LT), (LT, LT), (-LT, LT))])
vs = [[bm.verts.new(p) for p in r] for r in rings]
for i in range(8):
    a, b = vs[i], vs[(i + 1) % 8]
    for j in range(4):
        k = (j + 1) % 4; bm.faces.new((a[j], b[j], b[k], a[k]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Wrap_ThumbLoop", bm)

tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in COLL.objects)
print("WristWrap", [o.name for o in COLL.objects], "tris", tris)
