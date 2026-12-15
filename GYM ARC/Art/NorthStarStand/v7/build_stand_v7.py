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
# ---- plinth (x 22.9 .. 29.5, z 9.2 .. 15.2), top at 0.9 where the mannequin's feet stand
box("Carbon", 23.1, 29.3, Y0, 0.32, 9.4, 15.0)                       # recessed kick
box("StoneDark", 22.9, 29.5, 0.32, 0.84, 9.2, 15.2)                  # stone body
box("Gold", 22.85, 29.55, 0.84, 0.9, 9.15, 15.25)                    # thin gold lip
box("StoneDark", 23.0, 29.4, 0.9, 0.92, 9.3, 15.1)                   # top slab
for (xa, xb, za, zb) in ((23.5, 28.8, 9.8, 9.86), (23.5, 28.8, 14.54, 14.6), (23.5, 23.56, 9.9, 14.5), (28.74, 28.8, 9.9, 14.5)):
    box("Ribbon", xa, xb, 0.92, 0.96, za, zb)                       # thin red ribbon line on the top
box("LedWarm", 23.1, 29.3, 0.3, 0.33, 9.38, 9.42)                    # warm glow under the stone

# ---- slim sign panel (x 30.4 .. 33.6), face at z 13.6 looking -z, clipped top-right corner
P = [(30.4, 0.3), (33.6, 0.3), (33.6, 6.7), (32.9, 7.4), (30.4, 7.4)]
poly("Carbon", P, 13.6, 13.9)
poly("Gold", [(32.9, 7.4), (33.6, 6.7), (33.6, 6.62), (32.86, 7.36)], 13.56, 13.62)   # gold on the clip
box("Gold", 30.4, 30.46, 0.3, 7.4, 13.56, 13.62)                     # gold left edge
box("Gold", 30.4, 32.9, 7.34, 7.4, 13.56, 13.62)                     # gold top edge
box("Ember", 30.6, 31.6, 6.9, 6.96, 13.56, 13.6)                      # ember tick (LOADLINE)
box("Carbon", 30.2, 33.8, Y0, 0.3, 13.2, 14.3)                       # foot
box("Gold", 30.2, 33.8, 0.27, 0.3, 13.18, 13.22)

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
out = os.path.join(HERE, "NorthStarStand_v7.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_apply=True)
print("EXPORTED", out, "tris", tris)
