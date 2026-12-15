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
# ---------------- shell ----------------
box("Carbon", -46.6, -46.0, Y0, 10.2, 7.6, 16.6)       # west return
box("Carbon", -30.4, -29.6, Y0, 10.2, 7.6, 16.6)       # divider
box("Carbon", -14.4, -13.8, Y0, 10.2, 9.0, 16.6)       # east return (clear of the goal pedestal)
box("Carbon", -46.6, -13.2, 10.2, 11.4, 7.6, 16.6)     # soffit
box("Gold", -46.6, -13.2, 10.14, 10.2, 7.56, 7.7)      # soffit front lip
for xa, xb in ((-46.0, -30.4), (-29.6, -14.4)):
    box("FloorInlay", xa, xb, Y0, Y0 + 0.04, 7.7, 16.2)  # stone floor of each alcove
    for k in range(3):                                   # downlight discs
        lathe("Lamp", xa + (xb - xa) * (k + 0.5) / 3, 11.0, 10.12, [(0.0, 0.0), (0.42, 0.0), (0.42, 0.08), (0.0, 0.08)], 20)

# ---------------- COACH DEX SUPPLY (x -29.6 .. -14.4) ----------------
box("Oak", -29.6, -14.4, Y0, 10.2, 16.2, 16.6)          # oak back wall
for y in (4.4, 6.3, 8.2):                                # floating shelves + warm strip under the front edge
    box("Oak", -29.1, -23.7, y, y + 0.2, 15.0, 16.2)
    box("LedWarm", -29.0, -23.8, y - 0.05, y, 15.05, 15.15)
box("Oak", -23.3, -20.8, 4.0, 8.6, 16.05, 16.2)          # chalkboard frame
box("Chalk", -23.15, -20.95, 4.15, 8.45, 16.0, 16.05)    # chalkboard (menu gui on its -z face)
# backlit glass fridge
box("Carbon", -20.5, -14.7, Y0, 0.7, 13.4, 16.2)         # plinth
box("Carbon", -20.5, -20.2, 0.7, 8.4, 13.4, 16.2)        # side L
box("Carbon", -15.0, -14.7, 0.7, 8.4, 13.4, 16.2)        # side R
box("Carbon", -20.5, -14.7, 7.8, 8.4, 13.4, 16.2)        # header
box("LedCool", -20.2, -15.0, 0.7, 7.8, 16.0, 16.15)      # back light panel
for y in (2.4, 4.1, 5.8):
    box("Steel", -20.2, -15.0, y, y + 0.06, 13.6, 15.9)  # wire shelves
box("Glass", -20.2, -15.0, 0.7, 7.8, 13.42, 13.48)       # door glass
box("Steel", -15.55, -15.4, 2.8, 5.6, 13.25, 13.4)       # handle
# bar counter: oak slat front, dark stone top, gold lip, carbon kick
box("Carbon", -28.4, -16.2, Y0, 0.5, 10.8, 12.4)         # kick (recessed)
box("OakDark", -28.4, -16.2, 0.5, 3.4, 10.6, 12.4)       # body
for k in range(24):                                      # vertical slats on the customer face
    x = -28.3 + k * 0.5
    box("Oak", x, x + 0.32, 0.55, 3.35, 10.5, 10.6)
box("StoneDark", -28.6, -16.0, 3.4, 3.66, 10.3, 12.6)    # top
box("Gold", -28.6, -16.0, 3.34, 3.4, 10.28, 10.36)       # lip under the top edge
# blender on the bar
box("Carbon", -18.3, -17.5, 3.66, 4.35, 11.2, 12.0)
lathe("Glass", -17.9, 11.6, 4.35, [(0.0, 0.0), (0.28, 0.0), (0.36, 0.9), (0.38, 1.15), (0.0, 1.15)], 20)
lathe("Carbon", -17.9, 11.6, 5.5, [(0.0, 0.0), (0.39, 0.0), (0.39, 0.14), (0.0, 0.14)], 20)
# shaker cups stacked on the bar
for i, x in enumerate((-26.8, -26.2)):
    lathe("Carbon", x, 11.9, 3.66, [(0.0, 0.0), (0.22, 0.0), (0.26, 0.75), (0.0, 0.75)], 16)

# ---------------- TRAINER AGENCY (x -46 .. -30.4) ----------------
box("Carbon", -46.0, -30.4, Y0, 10.2, 16.2, 16.6)        # carbon back wall
box("Oak", -46.0, -30.4, Y0, 2.9, 16.0, 16.2)            # oak wainscot
box("Gold", -46.0, -30.4, 2.9, 2.96, 15.98, 16.2)
ROW_A = [-43.9, -41.2, -38.5, -35.8, -33.1]               # y 6.8 .. 9.6
ROW_B = [-42.55, -39.85, -37.15, -34.45]                   # y 3.6 .. 6.4
for row, (ya, yb) in ((ROW_A, (6.75, 9.65)), (ROW_B, (3.55, 6.45))):
    for xc in row:
        w = 2.5
        box("Gold", xc - w / 2, xc + w / 2, ya, ya + 0.08, 16.02, 16.2)
        box("Gold", xc - w / 2, xc + w / 2, yb - 0.08, yb, 16.02, 16.2)
        box("Gold", xc - w / 2, xc - w / 2 + 0.08, ya, yb, 16.02, 16.2)
        box("Gold", xc + w / 2 - 0.08, xc + w / 2, ya, yb, 16.02, 16.2)
    box("Gold", row[0] - 1.2, row[-1] + 1.2, yb + 0.22, yb + 0.3, 15.7, 16.2)   # brass picture-light bar over the row
    box("LedWarm", row[0] - 1.1, row[-1] + 1.1, yb + 0.17, yb + 0.22, 15.75, 15.85)
# consult desk: carbon body, oak top, gold kick line
box("Carbon", -42.2, -34.2, Y0, 3.2, 10.6, 12.4)
box("Oak", -42.4, -34.0, 3.2, 3.45, 10.4, 12.6)
box("Gold", -42.2, -34.2, 0.35, 0.42, 10.56, 10.6)
box("CarbonDark", -41.0, -35.4, 1.0, 2.8, 10.56, 10.6)   # front sign panel
# lamp (brass) + clipboard
lathe("Gold", -35.0, 12.0, 3.45, [(0.0, 0.0), (0.3, 0.0), (0.3, 0.06), (0.05, 0.1), (0.05, 1.3), (0.0, 1.3)], 16)
box("Gold", -35.05, -34.95, 4.65, 4.72, 11.4, 12.0)
lathe("Shade", -35.0, 11.4, 4.25, [(0.0, 0.45), (0.38, 0.0), (0.42, 0.0), (0.12, 0.5), (0.0, 0.5)], 16)
box("Oak", -40.4, -39.4, 3.45, 3.5, 11.0, 12.3)          # clipboard
box("Paper", -40.32, -39.48, 3.5, 3.52, 11.1, 12.15)
box("Steel", -40.15, -39.65, 3.5, 3.56, 12.1, 12.25)
# chair (coach side)
box("Carbon", -38.8, -37.6, Y0, 1.7, 13.6, 14.8)
box("Leather", -38.9, -37.5, 1.7, 2.0, 13.5, 14.9)
box("Leather", -38.9, -37.5, 2.0, 4.0, 14.7, 14.95)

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
out = os.path.join(HERE, "Alcoves16Dec.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_apply=True)
print("EXPORTED", out, "tris", tris)
