# GYM ARC boss lifting belt, faceted low-poly (29 Nov 2026). Sheet: belt_sheet.png (Gemini), measured in px:
# front view width 534 px = 2.0 units; front height 0.62, back 1.0 (side view 165 / 269 px), back reaches 0.24 up
# and 0.15 down past the front; flat over the front third, then a straight ramp to the back.
# Axes: Blender X = Roblox X, Blender Z = Roblox Y, the FRONT (buckle) is Blender -Y (the .glb import makes it Roblox -Z).
# Pieces = Roblox MeshPart names, coloured by Shared.Gear ROLE: Belt_Leather/Belt_Tail/Belt_Keeper = color,
# Belt_Stitch = trim, Belt_Buckle/Belt_Prong/Belt_Rivet = metal.
import bpy, bmesh, math
from mathutils import Vector

W, D = 2.0, 1.30          # outer width / depth (the fit rescales both to the body)
N = 24                    # ring facets
SE = 2.6                  # superellipse exponent (rounded-rectangle waist)
T = 0.10                  # leather thickness (radial)
RIM_H, RIM_OUT = 0.07, 0.035
FRONT_TOP, FRONT_BOT = 0.31, -0.31
BACK_TOP, BACK_BOT = 0.50, -0.44   # split between the sheet side view (1.0) and front view (0.89), step 1b
COL = {"Belt_Leather": "#1A1A1D", "Belt_Tail": "#1A1A1D", "Belt_Keeper": "#121215",
       "Belt_Stitch": "#E5C158", "Belt_Buckle": "#D4AF37", "Belt_Prong": "#D4AF37", "Belt_Rivet": "#D4AF37"}

def hexcol(h):
    # sRGB hex -> linear (Blender colour inputs are linear)
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c) + (1,)

def ring_pt(phi, grow=0.0):
    c, s = math.cos(phi), math.sin(phi)
    x = (W / 2 + grow) * math.copysign(abs(c) ** (2 / SE), c)
    y = (D / 2 + grow) * math.copysign(abs(s) ** (2 / SE), s)
    return x, y

# phi = -90 deg is the front centre (y = -D/2); vertices start there so the buckle sits on a vertex
PHIS = [-math.pi / 2 + 2 * math.pi * i / N for i in range(N)]
RING = [ring_pt(p) for p in PHIS]

def heights(y):
    f = (y + D / 2) / D                      # 0 front .. 1 back
    s = min(max((f - 0.33) / 0.67, 0), 1)
    return FRONT_BOT + (BACK_BOT - FRONT_BOT) * s, FRONT_TOP + (BACK_TOP - FRONT_TOP) * s

def outward(i):
    # vertex normal of the outer ring polygon (average of the two facet normals), in XY
    x0, y0 = RING[i - 1]; x1, y1 = RING[i]; x2, y2 = RING[(i + 1) % N]
    n1 = Vector((y1 - y0, -(x1 - x0))).normalized(); n2 = Vector((y2 - y1, -(x2 - x1))).normalized()
    n = (n1 + n2).normalized()
    # make sure it points away from the centre
    if n.dot(Vector((x1, y1))) < 0: n = -n
    return n

def new_obj(name, bm):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me)
    mat = bpy.data.materials.get("M_" + name) or bpy.data.materials.new("M_" + name)
    mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = hexcol(COL[name.split(".")[0]])
    bsdf.inputs["Roughness"].default_value = 0.35 if "Buckle" in name or "Prong" in name or "Rivet" in name else 0.8
    if "Buckle" in name or "Prong" in name or "Rivet" in name: bsdf.inputs["Metallic"].default_value = 0.8
    me.materials.append(mat)
    COLL.objects.link(ob)
    return ob

def loft(bm, loops, closed=True):
    # loops: list of rings of Vector (same count); quads between consecutive rings, ring index wraps if closed
    vs = [[bm.verts.new(p) for p in ring] for ring in loops]
    n = len(loops); m = len(loops[0])
    for i in range(n if closed else n - 1):
        a, b = vs[i], vs[(i + 1) % n]
        for j in range(m):
            k = (j + 1) % m
            bm.faces.new((a[j], b[j], b[k], a[k]))
    return vs

def box(bm, center, xa, ya, za, sx, sy, sz):
    # an oriented box: axes xa/ya/za (unit Vectors), half sizes sx/sy/sz
    c = Vector(center); vs = []
    for dx, dy, dz in [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]:
        vs.append(bm.verts.new(c + xa * sx * dx + ya * sy * dy + za * sz * dz))
    for f in [(0,1,2,3),(4,7,6,5),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)]:
        bm.faces.new([vs[i] for i in f])

# scene + collection
scn = bpy.data.scenes.get("GYM ARC") or bpy.data.scenes.new("GYM ARC")
bpy.context.window.scene = scn
COLL = bpy.data.collections.get("BossBelt")
if COLL:
    for o in list(COLL.objects): bpy.data.objects.remove(o, do_unlink=True)
else:
    COLL = bpy.data.collections.new("BossBelt"); scn.collection.children.link(COLL)

# ---------------- Belt_Leather: band with rolled rims (one closed loft of a cross-section per facet vertex)
loops = []
for i in range(N):
    x, y = RING[i]; nrm = outward(i); bot, top = heights(y)
    o = Vector((x, y, 0)); nv = Vector((nrm.x, nrm.y, 0))
    prof = [(-T, bot), (0.0, bot), (RIM_OUT, bot + RIM_H * 0.5), (0.0, bot + RIM_H),
            (0.0, top - RIM_H), (RIM_OUT, top - RIM_H * 0.5), (0.0, top), (-T, top)]
    loops.append([o + nv * r + Vector((0, 0, z)) for r, z in prof])
bm = bmesh.new(); loft(bm, loops, closed=True)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Belt_Leather", bm)

# helper: a point on the outer surface at ring parameter u (0..N, float) and its frame
def surf(u):
    i = int(math.floor(u)) % N; j = (i + 1) % N; f = u - math.floor(u)
    p = Vector(RING[i]).lerp(Vector(RING[j]), f)
    tan = (Vector(RING[j]) - Vector(RING[i])).normalized()
    nrm = Vector((tan.y, -tan.x))
    if nrm.dot(p) < 0: nrm = -nrm
    return Vector((p.x, p.y, 0)), Vector((tan.x, tan.y, 0)), Vector((nrm.x, nrm.y, 0))

def u_at_x(x):
    # the front facet param whose x = x (front half spans u in (-N/4, N/4) around u=0)
    lo, hi = -N / 4, N / 4
    for _ in range(40):
        mid = (lo + hi) / 2
        if surf(mid % N)[0].x < x: lo = mid
        else: hi = mid
    return (lo + hi) / 2 % N

# ---------------- Belt_Stitch: raised dashes inset from the top and bottom rims
DASH, GAP, INSET, SH, SOUT = 0.075, 0.045, 0.11, 0.016, 0.012
BUCKLE_HW = 0.27
bm = bmesh.new()
per = sum((Vector(RING[(i + 1) % N]) - Vector(RING[i])).length for i in range(N))
steps = int(per / (DASH + GAP))
for k in range(steps):
    # walk along the perimeter
    target = (k + 0.5) * per / steps; acc = 0.0
    for i in range(N):
        seg = (Vector(RING[(i + 1) % N]) - Vector(RING[i])).length
        if acc + seg >= target: u = i + (target - acc) / seg; break
        acc += seg
    p, tan, nrm = surf(u)
    if abs(p.x) < BUCKLE_HW and p.y < 0: continue        # hidden behind the buckle frame
    bot, top = heights(p.y)
    for z in (top - INSET, bot + INSET):
        box(bm, p + nrm * SOUT * 0.5 + Vector((0, 0, z)), tan, nrm, Vector((0, 0, 1)), DASH / 2, SOUT, SH / 2)
new_obj("Belt_Stitch", bm)

# ---------------- Belt_Tail: strap from the buckle to a pointed tip, lying on the facets
TAIL_H, TAIL_T, TAIL_X0, TAIL_X1 = 0.30, 0.05, 0.02, 0.86
bm = bmesh.new()
xs = [TAIL_X0 + (TAIL_X1 - TAIL_X0) * i / 8 for i in range(9)]
loops = []
for x in xs:
    p, tan, nrm = surf(u_at_x(x)); base = p + nrm * 0.004
    loops.append([base + Vector((0, 0, -TAIL_H / 2)), base + nrm * TAIL_T + Vector((0, 0, -TAIL_H / 2)),
                  base + nrm * TAIL_T + Vector((0, 0, TAIL_H / 2)), base + Vector((0, 0, TAIL_H / 2))])
vs = loft(bm, loops, closed=False)
# pointed tip
p, tan, nrm = surf(u_at_x(TAIL_X1 + 0.09)); tip = p + nrm * (0.004 + TAIL_T / 2)
tv = bm.verts.new(tip); last = vs[-1]
for j in range(4): bm.faces.new((last[j], last[(j + 1) % 4], tv))
first = vs[0]; bm.faces.new((first[3], first[2], first[1], first[0]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Belt_Tail", bm)

# ---------------- Belt_Rivet: gold eyelets on the 3 tail holes + 2 rivets on the keeper (octagon studs)
def stud(bm, p, nrm, r, h):
    up = Vector((0, 0, 1)); side = nrm.cross(up).normalized()
    ring0, ring1 = [], []
    for k in range(8):
        a = 2 * math.pi * k / 8 + math.pi / 8
        off = side * math.cos(a) * r + up * math.sin(a) * r
        ring0.append(bm.verts.new(p + off)); ring1.append(bm.verts.new(p + off * 0.7 + nrm * h))
    for k in range(8):
        k2 = (k + 1) % 8; bm.faces.new((ring0[k], ring0[k2], ring1[k2], ring1[k]))
    bm.faces.new(list(reversed(ring0))); bm.faces.new(ring1)
bm = bmesh.new()
for x in (0.30, 0.42, 0.54):
    p, tan, nrm = surf(u_at_x(x)); stud(bm, p + nrm * (0.004 + TAIL_T), nrm, 0.032, 0.014)
KEEP_X, KEEP_W, KEEP_H, KEEP_T = 0.70, 0.16, 0.52, 0.07
for dz in (KEEP_H / 2 - 0.07, -KEEP_H / 2 + 0.07):
    p, tan, nrm = surf(u_at_x(KEEP_X)); stud(bm, p + nrm * (0.004 + TAIL_T + KEEP_T) + Vector((0, 0, dz)), nrm, 0.026, 0.012)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Belt_Rivet", bm)

# ---------------- Belt_Keeper: a thick loop over band + tail (front plate, top/bottom wraps back to the band)
bm = bmesh.new()
p, tan, nrm = surf(u_at_x(KEEP_X)); up = Vector((0, 0, 1))
o = p + nrm * (0.004 + TAIL_T + KEEP_T / 2)
box(bm, o, tan, nrm, up, KEEP_W / 2, KEEP_T / 2, KEEP_H / 2)
# chamfered top and bottom lips that tuck toward the band
for sgn in (1, -1):
    box(bm, p + nrm * (0.004 + TAIL_T / 2 + 0.01) + up * sgn * (KEEP_H / 2 - 0.02), tan, nrm, up, KEEP_W / 2, (TAIL_T + KEEP_T) / 2, 0.022)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Belt_Keeper", bm)

# ---------------- Belt_Buckle: chunky chamfered frame (octagon outline) standing proud of the band
FW, FH, FB, FD = 0.50, 0.62, 0.10, 0.10
bm = bmesh.new()
p, tan, nrm = surf(0.0)                     # front centre
base = p + nrm * (0.004 + TAIL_T * 0.6)
def frame_outline(w, h, ch):
    hw, hh = w / 2, h / 2
    return [(-hw + ch, -hh), (hw - ch, -hh), (hw, -hh + ch), (hw, hh - ch), (hw - ch, hh), (-hw + ch, hh), (-hw, hh - ch), (-hw, -hh + ch)]
outer = frame_outline(FW, FH, 0.09); inner = frame_outline(FW - 2 * FB, FH - 2 * FB, 0.05)
def P(xy, d): return base + tan * xy[0] + up * xy[1] + nrm * d
of = [bm.verts.new(P(q, FD)) for q in outer]; ob_ = [bm.verts.new(P(q, 0)) for q in outer]
inf = [bm.verts.new(P(q, FD)) for q in inner]; ib = [bm.verts.new(P(q, 0)) for q in inner]
for k in range(8):
    k2 = (k + 1) % 8
    bm.faces.new((of[k], of[k2], inf[k2], inf[k]))      # front
    bm.faces.new((ob_[k2], ob_[k], ib[k], ib[k2]))     # back
    bm.faces.new((ob_[k], ob_[k2], of[k2], of[k]))     # outer wall
    bm.faces.new((inf[k], inf[k2], ib[k2], ib[k]))     # inner wall
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Belt_Buckle", bm)

# ---------------- Belt_Prong: fat prong from the hinge bar across to the first tail hole
bm = bmesh.new()
px0 = -(FW / 2 - FB) - 0.02; px1 = 0.06   # (in-game r1: across the whole frame it read as a "θ"; the sheet's prong stops just past the centre)
box(bm, P(((px0 + px1) / 2, 0), FD * 0.75), tan, nrm, up, (px1 - px0) / 2, 0.028, 0.03)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
new_obj("Belt_Prong", bm)

tris = 0
for ob in COLL.objects:
    me = ob.data; tris += sum(len(p.vertices) - 2 for p in me.polygons)
print("BossBelt objects", [o.name for o in COLL.objects], "tris", tris)
