# GYM ARC town buildings (16 Dec 2026): every Town.Buildings building as Blender meshes instead of ~50 Parts.
# Design: sheet_turnaround.png + sheet_exploded.png (Gemini, 16 Dec), numbers: build_spec.json (sheet-measured values win).
# Input: buildings_measured.json (each old building's Body: size, ground (plinth bottom), floors, shop, kind).
# Output: TownBuildings.glb (one object per unique building x material group) + town_buildings_centres.json.
# Coordinates: built in the old Body's local Roblox frame (front = -Z), written to Blender as (-X, Z, Y) so the glb import
# lands it back in Roblox local axes (same mapping as Dumbbells/build_rack_merge.py). Every piece is a closed box or hull.
# Run: blender -b --factory-startup --python build_town_buildings.py
import bpy, bmesh, json, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, "build_spec.json")))
DATA = json.load(open(os.path.join(HERE, "buildings_measured.json")))
GATE = os.environ.get("GA_GATE") == "1"   # gate mode: one building at the sheet's own proportions (W 20, 3 storeys, H 24.7)
if GATE: DATA = [{"i": 90, "kind": "Building", "s": [20, 24.7, 20], "bot": -12.35, "floors": 3, "shop": True}]
GROUPS = ("Plaster", "Stone", "Metal", "Glass", "Awning", "Roof")

for o in list(bpy.data.objects): bpy.data.objects.remove(o)

class Acc:
    def __init__(self): self.bm = {g: bmesh.new() for g in GROUPS}
    def box(self, g, c, s):
        bm = self.bm[g]
        r = bmesh.ops.create_cube(bm, size=1.0)
        for v in r["verts"]:
            v.co = Vector((c[0] + v.co.x * s[0], c[1] + v.co.y * s[1], c[2] + v.co.z * s[2]))
    def hull(self, g, pts):
        bm = self.bm[g]
        vs = [bm.verts.new(p) for p in pts]
        r = bmesh.ops.convex_hull(bm, input=vs)
        for v in r.get("geom_unused", []) + r.get("geom_interior", []):
            if isinstance(v, bmesh.types.BMVert) and v.is_valid and not v.link_faces: bm.verts.remove(v)
    def cyl(self, g, c, r, h, seg=12):
        bm = self.bm[g]
        res = bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r, depth=h)
        # cone axis is Z: turn to Y (Roblox up)
        for v in res["verts"]:
            x, y, z = v.co
            v.co = Vector((c[0] + x, c[1] + z, c[2] + y))

# face frames: (outward normal axis, sign, u axis) in Roblox local; point(u, y, out) on a face
def facept(face, W, D, u, y, out):
    if face == "front": return (u, y, -D / 2 - out)
    if face == "back": return (-u, y, D / 2 + out)
    if face == "right": return (W / 2 + out, y, u)
    if face == "left": return (-W / 2 - out, y, -u)

def fbox(A, g, face, W, D, u, y, out, su, sy, sout):
    c = facept(face, W, D, u, y, out)
    if face in ("front", "back"): s = (su, sy, sout)
    else: s = (sout, sy, su)
    A.box(g, c, s)

def window(A, face, W, D, u, ybot, ww, wh, variant):
    # glass + charcoal frame + mullion/transom + stone sill + lintel (sheet: WINDOW FRAME, SILL, LINTEL)
    fbox(A, "Glass", face, W, D, u, ybot + wh / 2, 0.02, ww, wh, 0.08)
    t = 0.14
    fbox(A, "Metal", face, W, D, u - ww / 2 + t / 2, ybot + wh / 2, 0.06, t, wh, 0.16)
    fbox(A, "Metal", face, W, D, u + ww / 2 - t / 2, ybot + wh / 2, 0.06, t, wh, 0.16)
    fbox(A, "Metal", face, W, D, u, ybot + wh - t / 2, 0.06, ww, t, 0.16)
    fbox(A, "Metal", face, W, D, u, ybot + t / 2, 0.06, ww, t, 0.16)
    for k in (1, 2):                                                                # glazing bars (sheet: light 6-pane sash)
        fbox(A, "Stone", face, W, D, u - ww / 2 + t + (ww - 2 * t) * k / 3, ybot + wh / 2, 0.05, 0.07, wh - 0.2, 0.1)
    fbox(A, "Stone", face, W, D, u, ybot + wh * 0.5, 0.05, ww - 0.2, 0.07, 0.1)
    fbox(A, "Metal", face, W, D, u, ybot + wh * 0.5, 0.07, ww - 0.2, 0.05, 0.12)    # meeting rail shadow line
    fbox(A, "Stone", face, W, D, u, ybot - 0.12, 0.12, ww + 0.7, 0.24, 0.26)      # sill
    fbox(A, "Stone", face, W, D, u, ybot + wh + 0.24, 0.1, ww + 0.7, 0.48, 0.22)   # lintel
    fbox(A, "Stone", face, W, D, u, ybot + wh + 0.55, 0.12, ww + 0.9, 0.14, 0.27)  # lintel cap
    for sgn in (-1, 1):                                                             # stone surround (jambs)
        fbox(A, "Stone", face, W, D, u + sgn * (ww / 2 + 0.16), ybot + wh / 2, 0.05, 0.32, wh + 0.1, 0.12)
    if variant == 1:
        fbox(A, "Stone", face, W, D, u, ybot + wh + 0.26, 0.18, 0.36, 0.56, 0.3)   # keystone

def row_u(n, span):
    if n == 1: return [0.0]
    step = span / n
    return [-span / 2 + step * (k + 0.5) for k in range(n)]

def build(b):
    A = Acc()
    W, H, D = b["s"]
    top = H / 2; g0 = b["bot"]
    n = max(2, int(b["floors"])); shop = b["shop"]; far = b["kind"] == "Distant"; var = b["i"] % 2
    total = top - g0
    TZ = 3.0                               # cornice zone (sheet: top zone 15% of H incl. parapet)
    GF = min(10.0, max(8.5, 0.335 * total)) if shop else min(9.0, max(7.6, 0.3 * total))   # sheet: ground floor 33.5% of H
    up = (total - GF - TZ) / (n - 1)
    # 1 plinth + wall body + roof slab
    A.box("Stone", (0, g0 + 0.45, 0), (W + 0.64, 0.9, D + 0.64))
    A.box("Plaster", (0, (g0 + top) / 2, 0), (W, total, D))
    A.box("Roof", (0, top + 0.03, 0), (W - 0.9, 0.06, D - 0.9))
    # 2 corner pilasters (with base + capital) and string courses
    pw = max(0.9, 0.055 * W)
    for sx in (-1, 1):
        for sz in (-1, 1):
            cx, cz = sx * (W / 2 - pw / 2 + 0.25), sz * (D / 2 - pw / 2 + 0.25)
            A.box("Stone", (cx, (g0 + 0.9 + top - TZ) / 2, cz), (pw, top - TZ - g0 - 0.9, pw))
            A.box("Stone", (cx, g0 + 1.15, cz), (pw + 0.2, 0.5, pw + 0.2))
            A.box("Stone", (cx, top - TZ - 0.2, cz), (pw + 0.22, 0.4, pw + 0.22))
            if not far: A.box("Stone", (cx, g0 + GF - 0.15, cz), (pw + 0.16, 0.3, pw + 0.16))
    for k in range(n - 1):
        y = g0 + GF + k * up
        A.box("Stone", (0, y, 0), (W + 0.36, 0.34, D + 0.36))
    # 3/4 ground floor: shopfront or plain windows + door
    if shop and not far:
        sw = 0.82 * W; ytop = g0 + GF - 0.4
        sb_h = 1.3; sb_y = ytop - sb_h / 2
        fbox(A, "Metal", "front", W, D, 0, sb_y, 0.08, 0.84 * W, sb_h, 0.3)                 # sign band
        fbox(A, "Stone", "front", W, D, 0, sb_y + sb_h / 2 + 0.08, 0.15, 0.84 * W + 0.3, 0.16, 0.4)
        aw_top = sb_y - sb_h / 2 - 0.1; aw_out = 2.4; drop = 1.3; hw = 0.84 * W / 2
        z0 = -D / 2; z1 = z0 - aw_out
        A.hull("Awning", [(-hw, aw_top, z0 + 0.05), (hw, aw_top, z0 + 0.05), (-hw, aw_top - 0.18, z0 + 0.05), (hw, aw_top - 0.18, z0 + 0.05),
                           (-hw, aw_top - drop, z1), (hw, aw_top - drop, z1), (-hw, aw_top - drop - 0.14, z1 + 0.05), (hw, aw_top - drop - 0.14, z1 + 0.05)])
        A.box("Awning", (0, aw_top - drop - 0.3, z1 + 0.03), (2 * hw, 0.6, 0.06))       # valance
        for sgn in (-1, 1):
            A.hull("Awning", [(sgn * hw, aw_top, z0), (sgn * (hw - 0.06), aw_top, z0), (sgn * hw, aw_top - drop - 0.14, z1 + 0.05),
                               (sgn * (hw - 0.06), aw_top - drop - 0.14, z1 + 0.05), (sgn * hw, aw_top - 0.2, z0), (sgn * (hw - 0.06), aw_top - 0.2, z0)])
        for sgn in (-0.42, 0.42):                                                       # awning arms (metal)
            A.hull("Metal", [(sgn * 2 * hw, aw_top - 0.5, z0), (sgn * 2 * hw + 0.08, aw_top - 0.5, z0), (sgn * 2 * hw, aw_top - drop - 0.05, z1 + 0.2),
                              (sgn * 2 * hw + 0.08, aw_top - drop - 0.05, z1 + 0.2), (sgn * 2 * hw, aw_top - 0.62, z0), (sgn * 2 * hw + 0.08, aw_top - 0.62, z0)])
        fy0 = g0 + 0.9; fy1 = aw_top - 0.05; fh = fy1 - fy0
        dw = max(2.2, 0.11 * W * 1.2)
        fbox(A, "Metal", "front", W, D, 0, (fy0 + fy1) / 2, 0.02, sw, fh, 0.12)             # frame back plate
        for side in (-1, 1):
            bay0, bay1 = dw / 2 + 0.25, sw / 2
            bc = side * (bay0 + bay1) / 2; bwid = bay1 - bay0
            fbox(A, "Metal", "front", W, D, bc, fy0 + 0.45, 0.14, bwid, 0.9, 0.12)            # stall riser
            fbox(A, "Glass", "front", W, D, bc, fy0 + 0.9 + (fh - 0.9) / 2, 0.14, bwid - 0.2, fh - 1.0, 0.06)
            for m in (bay0, (bay0 + bay1) / 2, bay1):                                      # mullions
                fbox(A, "Metal", "front", W, D, side * m, fy0 + fh / 2, 0.2, 0.18, fh, 0.14)
            fbox(A, "Metal", "front", W, D, bc, fy1 - 1.0, 0.2, bwid, 0.12, 0.14)          # transom
        fbox(A, "Metal", "front", W, D, 0, fy0 + fh / 2, 0.2, sw + 0.1, 0.16, 0.14) if False else None
        fbox(A, "Metal", "front", W, D, 0, fy1 - 0.08, 0.2, sw, 0.16, 0.16)                 # head rail
        fbox(A, "Metal", "front", W, D, 0, g0 + 0.9 + (fh - 0.4) / 2 - 0.45, 0.24, dw, fh - 0.4 - 0.9 + 0.9, 0.1)   # door leaf
        fbox(A, "Glass", "front", W, D, 0, g0 + 1.0 + (fh - 0.5) * 0.55, 0.3, dw - 0.6, (fh - 0.5) * 0.6, 0.04)
        fbox(A, "Stone", "front", W, D, 0, g0 + 0.95, 0.4, dw + 0.4, 0.1, 0.6)                # step
        fbox(A, "Metal", "front", W, D, dw * 0.3, g0 + 0.9 + fh * 0.45, 0.32, 0.08, 1.2, 0.08)  # handle
    else:
        nwin = 3 if W >= 17 else 2
        for u in row_u(nwin, W - 2 * pw):
            if abs(u) < 0.5 and not far:
                fbox(A, "Metal", "front", W, D, 0, g0 + 0.9 + 3.3, 0.06, 2.4, 6.6, 0.12)        # door
                fbox(A, "Glass", "front", W, D, 0, g0 + 0.9 + 4.6, 0.13, 1.6, 2.6, 0.04)
                fbox(A, "Stone", "front", W, D, 0, g0 + 0.9 + 6.9, 0.1, 3.2, 0.45, 0.22)
            else:
                window(A, "front", W, D, u, g0 + 2.2, 0.13 * 20 * min(1, W / 20), min(GF - 4.0, 4.6), var)
    # 5 upper windows: front + sides (+ plain back)
    ww = 0.13 * 20 * min(1.0, W / 20.0)    # sheet: window frame 0.13 W
    for k in range(n - 1):
        y0 = g0 + GF + k * up
        wh = min(0.56 * up, 5.0); yb = y0 + (up - wh) / 2 + 0.1
        for u in row_u(3 if W >= 17 else 2, W - 2 * pw):
            window(A, "front", W, D, u, yb, ww, wh, var)
        if not far or True:
            for face in ("left", "right"):
                for u in row_u(2, D - 2 * pw):
                    window(A, face, W, D, u, yb, ww, wh, var if not far else 0)
        if not far:
            for u in row_u(2, W - 2 * pw):
                fbox(A, "Glass", "back", W, D, u, yb + wh / 2, 0.02, ww, wh, 0.08)
                fbox(A, "Stone", "back", W, D, u, yb - 0.12, 0.12, ww + 0.45, 0.24, 0.26)
    # 6 cornice (frieze, dentils, layered crown, consoles) + parapet
    tz = top - TZ
    A.box("Stone", (0, tz + 0.45, 0), (W + 0.12, 0.9, D + 0.12))                        # frieze
    A.box("Stone", (0, tz + 1.05, 0), (W + 0.5, 0.3, D + 0.5))
    A.box("Stone", (0, tz + 1.32, 0), (W + 0.85, 0.24, D + 0.85))
    A.box("Stone", (0, tz + 1.6, 0), (W + 1.1, 0.32, D + 1.1))
    A.box("Stone", (0, tz + 1.95, 0), (W + 0.7, 0.38, D + 0.7))
    if not far:
        cnt = int((W - 1.0) / 0.6)
        for k in range(cnt):
            x = -W / 2 + 0.5 + k * 0.6 + 0.3
            A.box("Stone", (x, tz + 0.85, -D / 2 - 0.12), (0.26, 0.34, 0.3))
        for u in [-W / 2 + pw + 0.3, -W / 6, W / 6, W / 2 - pw - 0.3]:
            A.hull("Stone", [(u - 0.18, tz + 1.45, -D / 2), (u + 0.18, tz + 1.45, -D / 2), (u - 0.18, tz + 1.45, -D / 2 - 0.55), (u + 0.18, tz + 1.45, -D / 2 - 0.55),
                             (u - 0.18, tz + 0.5, -D / 2), (u + 0.18, tz + 0.5, -D / 2), (u - 0.18, tz + 1.0, -D / 2 - 0.3), (u + 0.18, tz + 1.0, -D / 2 - 0.3)])
    pt = 0.5; ph = 1.25; py = top + ph / 2
    for sx in (-1, 1):
        A.box("Stone", (sx * (W / 2 - pt / 2), py, 0), (pt, ph, D))
    for sz in (-1, 1):
        A.box("Stone", (0, py, sz * (D / 2 - pt / 2)), (W - 2 * pt, ph, pt))
    A.box("Stone", (0, top + ph + 0.08, -D / 2 + pt / 2), (W + 0.1, 0.16, pt + 0.2))
    A.box("Stone", (0, top + ph + 0.08, D / 2 - pt / 2), (W + 0.1, 0.16, pt + 0.2))
    for sx in (-1, 1):
        A.box("Stone", (sx * (W / 2 - pt / 2), top + ph + 0.08, 0), (pt + 0.2, 0.16, D - 2 * pt))
        for sz in (-1, 1):
            A.box("Stone", (sx * (W / 2 - 0.45), top + 0.85, sz * (D / 2 - 0.45)), (0.95, 1.7, 0.95))
    # 7 AC unit + roof hatch
    if not far:
        ax, az = -W * 0.22, -D * 0.1
        A.box("Metal", (ax, top + 0.75, az), (2.4, 1.3, 1.5))
        A.cyl("Roof", (ax - 0.3, top + 0.75, az - 0.76), 0.48, 0.06, 12)
        A.box("Metal", (ax, top + 0.08, az), (2.6, 0.16, 1.7))
        hx, hz = W * 0.18, D * 0.15
        A.box("Metal", (hx, top + 0.3, hz), (2.0, 0.5, 2.6))
        A.box("Metal", (hx, top + 0.6, hz), (2.2, 0.12, 2.8))
    return A

objs = {}
centres = {}
keymap = {}
for b in DATA:
    W, H, D = b["s"]
    key = "%s_%.1f_%.1f_%.1f_%.2f_%d_%d_%d" % (b["kind"][0], W, H, D, b["bot"], b["floors"], int(b["shop"]), b["i"] % 2)
    keymap[b["i"]] = key
    if key in centres: continue
    A = build(b)
    tag = "B%02d" % b["i"]
    centres[key] = {"tag": tag, "parts": {}}
    for g in GROUPS:
        bm = A.bm[g]
        if not bm.verts: continue
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        lo = Vector((min(v.co.x for v in bm.verts), min(v.co.y for v in bm.verts), min(v.co.z for v in bm.verts)))
        hi = Vector((max(v.co.x for v in bm.verts), max(v.co.y for v in bm.verts), max(v.co.z for v in bm.verts)))
        c = (lo + hi) / 2
        # box-projected UVs, 1 UV per 4 studs
        uvl = bm.loops.layers.uv.new("UVMap")
        for f in bm.faces:
            n = f.normal; ax = max(range(3), key=lambda i: abs(n[i]))
            a, bb = [(1, 2), (0, 2), (0, 1)][ax]
            for l in f.loops: l[uvl].uv = (l.vert.co[a] / 4.0, l.vert.co[bb] / 4.0)
        for v in bm.verts:
            X, Y, Z = v.co
            v.co = Vector((-X, Z, Y))
        name = "%s_%s" % (tag, g)
        me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
        ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
        centres[key]["parts"][g] = {"name": name, "centre": [round(c.x, 4), round(c.y, 4), round(c.z, 4)], "size": [round(hi.x - lo.x, 4), round(hi.y - lo.y, 4), round(hi.z - lo.z, 4)], "tris": len(me.polygons)}

out = os.path.join(HERE, "gate", "GateBuilding.glb") if GATE else os.path.join(HERE, "TownBuildings.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True, export_normals=True, export_materials="NONE")
if not GATE: json.dump({"centres": centres, "building_key": keymap}, open(os.path.join(HERE, "town_buildings_centres.json"), "w"), indent=1)
tot = sum(p["tris"] for c in centres.values() for p in c["parts"].values())
print("REPORT unique", len(centres), "objects", sum(len(c["parts"]) for c in centres.values()), "tris", tot)
for k, c in centres.items(): print("REPORT", c["tag"], k, sum(p["tris"] for p in c["parts"].values()))
