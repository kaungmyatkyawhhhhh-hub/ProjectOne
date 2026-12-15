# GYM ARC - North Star pack stand v7 (16 Dec): owner "this looks very outdated now" (red swirl floor, neon rings,
# tilted posters). Premium limited-drop showcase: a low dark-stone plinth with a thin gold lip and a red ribbon line,
# and ONE slim carbon sign panel with a clipped corner (header, perks and buy screen go on it as SurfaceGuis).
# Built in ROBLOX space relative to O = (26, 0.12, 12): bx = rx, by = -rz, bz = ry. RefO/RefX/RefZ markers.
import bpy, bmesh, os, math

HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
OX, OY, OZ = 26.0, 0.12, 12.0
boxes, lathes = {}, {}


def box(mat, x0, x1, y0, y1, z0, z1):  # ABS Roblox coords
    boxes.setdefault(mat, []).append((min(x0, x1) - OX, max(x0, x1) - OX, min(y0, y1) - OY + 0.12, max(y0, y1) - OY + 0.12,
                                      min(z0, z1) - OZ, max(z0, z1) - OZ))


def lathe(mat, cx, cz, y0, prof, seg=24):  # prof = [(radius, height), ...] bottom -> top, ABS centre
    lathes.setdefault(mat, []).append((cx - OX, cz - OZ, y0 - OY + 0.12, prof, seg))


obx = []  # (mat, centre, size, yaw, tilt) ABS coords, yaw about Y, tilt about local X


def obox(mat, c, size, yaw=0.0, tilt=0.0):
    obx.append((mat, (c[0] - OX, c[1], c[2] - OZ), size, yaw, tilt))



polys = []  # (mat, [(x, y) ABS], z0, z1) convex polygon in the X/Y plane, extruded along Z


def poly(mat, pts, z0, z1):
    polys.append((mat, [(x - OX, y) for x, y in pts], z0 - OZ, z1 - OZ))


Y0 = 0.12
# v8 (owner 16 Dec: "it look so small now, i think it should be like gym league's"): a big two-step showcase plinth
# (2x footprint, top at 1.8) against the glass, a soft aura-glow disc, a big header panel hung above the figure,
# and the slim info/BUY sign moved to the plinth's side.
# ---- lower step (x 20.4 .. 32.0, z 6.8 .. 16.3)
box("Carbon", 20.6, 31.8, Y0, 0.3, 7.0, 16.2)                         # recessed kick
box("LedWarm", 20.6, 31.8, 0.27, 0.3, 6.96, 7.0)
box("StoneDark", 20.4, 32.0, 0.3, 0.9, 6.8, 16.3)
box("Gold", 20.35, 32.05, 0.9, 0.96, 6.75, 16.3)                      # gold lip
# ---- upper step (x 21.6 .. 30.8, z 8.2 .. 16.3), top at 1.8
box("Carbon", 21.8, 30.6, 0.96, 1.16, 8.4, 16.2)                     # recess
box("LedWarm", 21.8, 30.6, 1.13, 1.16, 8.36, 8.4)
box("StoneDark", 21.6, 30.8, 1.16, 1.74, 8.2, 16.3)
box("Gold", 21.55, 30.85, 1.74, 1.8, 8.15, 16.3)
box("StoneDark", 21.7, 30.7, 1.8, 1.82, 8.3, 16.2)                   # top slab
for (xa, xb, za, zb) in ((22.3, 30.1, 8.9, 8.96), (22.3, 30.1, 15.54, 15.6), (22.3, 22.36, 9.0, 15.5), (30.04, 30.1, 9.0, 15.5)):
    box("Ribbon", xa, xb, 1.82, 1.86, za, zb)                       # thin red ribbon line
lathe("AuraGlow", 26.2, 12.2, 1.83, [(0.0, 0.0), (2.6, 0.0), (2.6, 0.03), (0.0, 0.03)], 48)   # soft glow disc under the figure
# ---- header panel hung above the figure (face at z 15.6, looking -z), clipped top-right corner
H = [(20.6, 13.6), (31.8, 13.6), (31.8, 17.8), (30.8, 18.8), (20.6, 18.8)]
poly("Carbon", H, 15.6, 15.95)
poly("Gold", [(30.8, 18.8), (31.8, 17.8), (31.8, 17.7), (30.75, 18.75)], 15.56, 15.62)
box("Gold", 20.6, 30.8, 18.74, 18.8, 15.56, 15.62)
box("Gold", 20.6, 31.8, 13.6, 13.66, 15.56, 15.62)
box("Ember", 20.9, 22.6, 18.35, 18.42, 15.56, 15.6)
for x in (22.4, 30.0):                                               # hanger rods to the ceiling
    box("Steel", x - 0.04, x + 0.04, 18.8, 27.0, 15.74, 15.82)
# ---- info + BUY sign at the plinth's east side (x 32.6 .. 35.8), face at z 11.6 looking -z
P = [(32.6, 0.3), (35.8, 0.3), (35.8, 6.7), (35.1, 7.4), (32.6, 7.4)]
poly("Carbon", P, 11.6, 11.9)
poly("Gold", [(35.1, 7.4), (35.8, 6.7), (35.8, 6.62), (35.06, 7.36)], 11.56, 11.62)
box("Gold", 32.6, 32.66, 0.3, 7.4, 11.56, 11.62)
box("Gold", 32.6, 35.1, 7.34, 7.4, 11.56, 11.62)
box("Ember", 32.8, 33.8, 6.9, 6.96, 11.56, 11.6)
box("Carbon", 32.4, 36.0, Y0, 0.3, 11.2, 12.3)
box("Gold", 32.4, 36.0, 0.27, 0.3, 11.18, 11.22)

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
from mathutils import Matrix, Vector
for (mat, c, size, yaw, tilt) in obx:
    bm = meshes.setdefault(mat, bmesh.new())
    hx, hy, hz = size[0] / 2, size[1] / 2, size[2] / 2
    R = Matrix.Rotation(yaw, 3, 'Y') @ Matrix.Rotation(tilt, 3, 'X')
    vs = {}
    for xi, sx in enumerate((-hx, hx)):
        for yi, sy in enumerate((-hy, hy)):
            for zi, sz in enumerate((-hz, hz)):
                p = R @ Vector((sx, sy, sz))
                vs[(xi, yi, zi)] = bm.verts.new(r2b(c[0] + p.x, c[1] + p.y, c[2] + p.z))
    for f in [((0,0,0),(0,0,1),(0,1,1),(0,1,0)), ((1,0,0),(1,1,0),(1,1,1),(1,0,1)), ((0,0,0),(1,0,0),(1,0,1),(0,0,1)),
              ((0,1,0),(0,1,1),(1,1,1),(1,1,0)), ((0,0,0),(0,1,0),(1,1,0),(1,0,0)), ((0,0,1),(1,0,1),(1,1,1),(0,1,1))]:
        bm.faces.new([vs[k] for k in f])
for (mat, pts, z0, z1) in polys:
    bm = meshes.setdefault(mat, bmesh.new())
    f_ = [bm.verts.new(r2b(x, y, z0)) for (x, y) in pts]
    b_ = [bm.verts.new(r2b(x, y, z1)) for (x, y) in pts]
    n = len(pts)
    bm.faces.new(f_)
    bm.faces.new(list(reversed(b_)))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([f_[i], b_[i], b_[j], f_[j]])
tris = 0
for mat, bm in meshes.items():
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(mat)
    bm.to_mesh(me); bm.free()
    nm = mat[2:] if mat.startswith("__") else "Alc__" + mat
    ob = bpy.data.objects.new(nm, me)
    if not mat.startswith("__") and mat in ("Glass", "Lamp", "Shade", "Gold", "Pot"):
        for p in me.polygons: p.use_smooth = True
    me.materials.append(bpy.data.materials.new(nm))
    bpy.context.scene.collection.objects.link(ob)
    tris += sum(len(p.vertices) - 2 for p in me.polygons)
out = os.path.join(HERE, "NorthStarStand_v8.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_apply=True)
print("EXPORTED", out, "tris", tris)
