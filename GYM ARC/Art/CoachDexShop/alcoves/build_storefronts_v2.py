# v2 OPEN (owner 16 Dec: "it look kinda messy and not spacious now, people want a breathable space"): no side walls,
# no soffit box, no floor inlays, fewer props; two low back panels on the window line with a 2-stud gap between them,
# fixtures pulled back toward the glass, one slim sign plate on each panel.
# GYM ARC - Coach Dex Supply bar + Trainer Agency coach wall, as two shallow alcoves on the front window line (16 Dec 2026).
# Owner (via Replan): the floor island "looks bad ... no creativity ... take up so much area and ruins player experience".
# So: off the floor, two recessed storefronts 9 studs deep (z 7.6 -> 16.6) at x -46.6 .. -13.2, a soffit at y 10.2-11.4,
# glass above it stays clear. Shop = supplement bar (floating oak shelves + warm strips, backlit glass fridge, dark stone
# bar with a blender, chalkboard menu, one sign). Agency = slim gold-edged gallery (9 frames), oak + carbon consult desk
# with a lamp and a clipboard, a chair, one sign. Realistic: bevel-free boxes are fine at this size, lathes for round props.
# Built in ROBLOX space relative to O = (-30, 0.12, 12): bx = rx, by = -rz, bz = ry. RefO/RefX/RefZ markers.
import bpy, bmesh, os, math

HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
OX, OY, OZ = -30.0, 0.12, 12.0
boxes, lathes = {}, {}


def box(mat, x0, x1, y0, y1, z0, z1):  # ABS Roblox coords
    boxes.setdefault(mat, []).append((min(x0, x1) - OX, max(x0, x1) - OX, min(y0, y1) - OY + 0.12, max(y0, y1) - OY + 0.12,
                                      min(z0, z1) - OZ, max(z0, z1) - OZ))


def lathe(mat, cx, cz, y0, prof, seg=24):  # prof = [(radius, height), ...] bottom -> top, ABS centre
    lathes.setdefault(mat, []).append((cx - OX, cz - OZ, y0 - OY + 0.12, prof, seg))


Y0 = 0.12  # floor top
PT = 9.8   # back panel top (glass stays clear above)

def sign_plate(xa, xb):
    box("Carbon", xa, xb, 8.6, 9.7, 16.0, 16.2)
    box("Gold", xa, xb, 8.6, 8.66, 15.98, 16.2)
    box("Gold", xa, xb, 9.64, 9.7, 15.98, 16.2)

# ---------------- COACH DEX SUPPLY (x -29.5 .. -16.5) ----------------
box("Oak", -29.5, -16.5, Y0, PT, 16.2, 16.6)
sign_plate(-28.9, -17.1)
for y in (4.9, 6.9):                                     # two floating shelves, warm strip under each
    box("Oak", -29.0, -24.4, y, y + 0.2, 15.0, 16.2)
    box("LedWarm", -28.9, -24.5, y - 0.05, y, 15.05, 15.15)
# backlit glass fridge
box("Carbon", -22.3, -17.0, Y0, 0.7, 13.6, 16.2)
box("Carbon", -22.3, -22.0, 0.7, 8.2, 13.6, 16.2)
box("Carbon", -17.3, -17.0, 0.7, 8.2, 13.6, 16.2)
box("Carbon", -22.3, -17.0, 7.6, 8.2, 13.6, 16.2)
box("LedCool", -22.0, -17.3, 0.7, 7.6, 16.0, 16.15)
for y in (2.9, 5.2):
    box("Steel", -22.0, -17.3, y, y + 0.06, 13.8, 15.9)
box("Glass", -22.0, -17.3, 0.7, 7.6, 13.62, 13.68)
box("Steel", -17.85, -17.7, 2.8, 5.6, 13.45, 13.6)
# bar counter (pulled back: customer face at z 11.8)
box("Carbon", -28.2, -17.5, Y0, 0.5, 12.0, 13.4)
box("OakDark", -28.2, -17.5, 0.5, 3.4, 11.8, 13.4)
for k in range(21):
    x = -28.1 + k * 0.5
    box("Oak", x, x + 0.32, 0.55, 3.35, 11.7, 11.8)
box("StoneDark", -28.4, -17.3, 3.4, 3.66, 11.5, 13.6)
box("Gold", -28.4, -17.3, 3.34, 3.4, 11.48, 11.56)
box("Carbon", -19.6, -18.8, 3.66, 4.35, 12.4, 13.2)          # blender
lathe("Glass", -19.2, 12.8, 4.35, [(0.0, 0.0), (0.28, 0.0), (0.36, 0.9), (0.38, 1.15), (0.0, 1.15)], 20)
lathe("Carbon", -19.2, 12.8, 5.5, [(0.0, 0.0), (0.39, 0.0), (0.39, 0.14), (0.0, 0.14)], 20)

# ---------------- TRAINER AGENCY (x -45 .. -31.5) ----------------
box("Carbon", -45.0, -31.5, Y0, PT, 16.2, 16.6)
box("Oak", -45.0, -31.5, Y0, 2.9, 16.0, 16.2)
box("Gold", -45.0, -31.5, 2.9, 2.96, 15.98, 16.2)
sign_plate(-44.4, -32.1)
ROW = [-43.65, -40.95, -38.25, -35.55, -32.85]           # one calm row, y 4.6 .. 7.8
for xc in ROW:
    w, ya, yb = 2.4, 4.6, 7.8
    box("Gold", xc - w / 2, xc + w / 2, ya, ya + 0.08, 16.02, 16.2)
    box("Gold", xc - w / 2, xc + w / 2, yb - 0.08, yb, 16.02, 16.2)
    box("Gold", xc - w / 2, xc - w / 2 + 0.08, ya, yb, 16.02, 16.2)
    box("Gold", xc + w / 2 - 0.08, xc + w / 2, ya, yb, 16.02, 16.2)
box("LedWarm", -44.6, -31.9, 8.1, 8.15, 15.8, 15.9)       # picture light strip under the sign
# consult desk (pulled back: customer face at z 11.8)
box("Carbon", -42.0, -34.5, Y0, 3.2, 11.8, 13.4)
box("Oak", -42.2, -34.3, 3.2, 3.45, 11.6, 13.6)
box("Gold", -42.0, -34.5, 0.35, 0.42, 11.76, 11.8)
box("CarbonDark", -40.9, -35.6, 1.0, 2.8, 11.76, 11.8)
lathe("Gold", -35.2, 13.1, 3.45, [(0.0, 0.0), (0.3, 0.0), (0.3, 0.06), (0.05, 0.1), (0.05, 1.3), (0.0, 1.3)], 16)
box("Gold", -35.25, -35.15, 4.65, 4.72, 12.5, 13.1)
lathe("Shade", -35.2, 12.5, 4.25, [(0.0, 0.45), (0.38, 0.0), (0.42, 0.0), (0.12, 0.5), (0.0, 0.5)], 16)
box("Oak", -40.4, -39.4, 3.45, 3.5, 12.1, 13.4)
box("Paper", -40.32, -39.48, 3.5, 3.52, 12.2, 13.25)
box("Steel", -40.15, -39.65, 3.5, 3.56, 13.2, 13.35)
box("Carbon", -38.85, -37.65, Y0, 1.7, 14.3, 15.4)        # chair
box("Leather", -38.95, -37.55, 1.7, 2.0, 14.2, 15.5)
box("Leather", -38.95, -37.55, 2.0, 4.0, 15.3, 15.55)

# markers (Roblox rel 0,0,0 / 10,0,0 / 0,0,10)
for nm, (x, y, z) in {"RefO": (0, 0, 0), "RefX": (10, 0, 0), "RefZ": (0, 0, 10)}.items():
    boxes.setdefault("__" + nm, []).append((x - 0.1, x + 0.1, y - 0.1, y + 0.1, z - 0.1, z + 0.1))


def r2b(x, y, z):
    return (x, -z, y)


meshes = {}
for mat, lst in boxes.items():
    bm = meshes.setdefault(mat, bmesh.new())
    for (x0, x1, y0, y1, z0, z1) in lst:
        vs = {}
        for xi, x in enumerate((x0, x1)):
            for yi, y in enumerate((y0, y1)):
                for zi, z in enumerate((z0, z1)):
                    vs[(xi, yi, zi)] = bm.verts.new(r2b(x, y, z))
        for f in [((0,0,0),(0,0,1),(0,1,1),(0,1,0)), ((1,0,0),(1,1,0),(1,1,1),(1,0,1)), ((0,0,0),(1,0,0),(1,0,1),(0,0,1)),
                  ((0,1,0),(0,1,1),(1,1,1),(1,1,0)), ((0,0,0),(0,1,0),(1,1,0),(1,0,0)), ((0,0,1),(1,0,1),(1,1,1),(0,1,1))]:
            bm.faces.new([vs[k] for k in f])
for mat, lst in lathes.items():
    bm = meshes.setdefault(mat, bmesh.new())
    for (cx, cz, y0, prof, seg) in lst:
        rings = []
        for (r, h) in prof:
            if r < 1e-6:
                rings.append([bm.verts.new(r2b(cx, y0 + h, cz))])
            else:
                rings.append([bm.verts.new(r2b(cx + r * math.cos(2 * math.pi * i / seg), y0 + h, cz + r * math.sin(2 * math.pi * i / seg)))
                              for i in range(seg)])
        for a, b in zip(rings[:-1], rings[1:]):
            if len(a) == 1 and len(b) > 1:
                for i in range(seg): bm.faces.new((a[0], b[i], b[(i + 1) % seg]))
            elif len(b) == 1 and len(a) > 1:
                for i in range(seg): bm.faces.new((a[i], a[(i + 1) % seg], b[0]))
            elif len(a) > 1:
                for i in range(seg): bm.faces.new((a[i], a[(i + 1) % seg], b[(i + 1) % seg], b[i]))
tris = 0
for mat, bm in meshes.items():
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(mat)
    bm.to_mesh(me); bm.free()
    nm = mat[2:] if mat.startswith("__") else "Alc__" + mat
    ob = bpy.data.objects.new(nm, me)
    if not mat.startswith("__") and mat in ("Glass", "Lamp", "Shade"):
        for p in me.polygons: p.use_smooth = True
    me.materials.append(bpy.data.materials.new(nm))
    bpy.context.scene.collection.objects.link(ob)
    tris += sum(len(p.vertices) - 2 for p in me.polygons)
out = os.path.join(HERE, "Storefronts16Dec_v2.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_apply=True)
print("EXPORTED", out, "tris", tris)
