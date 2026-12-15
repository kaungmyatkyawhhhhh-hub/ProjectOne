# GYM ARC - Coach Dex Supply + Trainer Agency hub (16 Dec 2026).
# Owner: "it should be spacious, big area for coach dex shop and also trainer agency too. rn its so small and it looks
# too much like a side decoration rather than a useful trainer agency."
# Zone at the front-left of the Starter Gym: Roblox x -46..-14, z -33..17 (shop z -4..17, agency z -33..-8).
# Built in ROBLOX space relative to O = (-30, 0.12, -8): bx = rx, by = -rz, bz = ry. Markers RefO / RefX / RefZ
# (Roblox (0,0,0), (10,0,0), (0,0,10)) let the importer recover the frame whatever the glTF turn is.
# Objects are joined per material: Hub__<Material>. LOADLINE style: matte carbon, steel, ember neon, gold lips.
import bpy, bmesh, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)

parts = {}  # material -> list of (min, max) boxes in Roblox rel space


def box(mat, x0, x1, y0, y1, z0, z1):
    parts.setdefault(mat, []).append((min(x0, x1), max(x0, x1), min(y0, y1), max(y0, y1), min(z0, z1), max(z0, z1)))


# ---------- floors ----------
box("Floor", -16, 16, 0, 0.1, 4, 25)          # shop floor (abs z -4..17)
box("FloorAgency", -16, 16, 0, 0.1, -25, 0)   # agency floor (abs z -33..-8)
# edge inlays
box("Ember", -15.6, 15.6, 0.1, 0.13, 4.25, 4.55)      # shop front edge
box("Ember", 15.45, 15.75, 0.1, 0.13, 4.25, 24.6)     # shop walkway edge
box("Gold", -15.6, 15.6, 0.1, 0.13, -0.55, -0.25)     # agency edges
box("Gold", 15.45, 15.75, 0.1, 0.13, -24.6, -0.25)
box("Gold", -15.6, 15.6, 0.1, 0.13, -24.6, -24.3)

# ---------- shop: shelving wall on the west side (abs x -46) ----------
box("Carbon", -16.7, -16, 0, 12, 4, 25)               # wall
box("Carbon", -16.7, -14.7, 10.2, 12, 4, 25)          # header band (sign sits on its +x face)
box("Ember", -14.72, -14.66, 10.2, 10.3, 4.2, 24.8)   # header underline
for zc in (5.5, 11.0, 16.5, 22.0, 24.6):
    box("Steel", -16, -14.7, 0, 10.2, zc - 0.12, zc + 0.12)   # uprights
for y in (1.2, 3.4, 5.6, 7.8):
    box("Steel", -16, -14.6, y, y + 0.14, 5.5, 24.6)          # shelf boards
    box("Ember", -14.66, -14.6, y - 0.08, y, 5.6, 24.5)       # LED lip under each board
box("Carbon", -16, -14.6, 0, 0.9, 5.5, 24.6)                  # plinth

# ---------- shop: entrance portal (faces -z, toward the gym floor) ----------
for xc in (-15.4, 15.4):
    box("Steel", xc - 0.5, xc + 0.5, 0, 12.6, 3.1, 4.1)
    box("Ember", xc - 0.52, xc + 0.52, 0.6, 12.0, 3.06, 3.1)   # front glow line on each column
box("Carbon", -15.9, 15.9, 12.6, 14.8, 3.0, 4.2)              # beam / sign board
box("Ember", -15.9, 15.9, 12.56, 12.62, 2.98, 4.22)
box("Gold", -15.9, 15.9, 14.8, 14.9, 3.0, 4.2)

# ---------- agency: portrait feature wall (abs x -46) ----------
box("Carbon", -16.7, -16, 0, 14, -25, -0.5)
box("Carbon", -16.7, -15.2, 12.6, 14, -25, -0.5)      # header band
box("Gold", -15.22, -15.16, 12.5, 12.6, -24.8, -0.7)
ZC = (-20.5, -15.5, -10.5, -5.5)
for row_y in (4.0, 8.2):
    for zc in ZC:
        w, h, t = 3.4, 3.7, 0.14
        box("Gold", -16, -15.8, row_y, row_y + t, zc - w / 2, zc + w / 2)
        box("Gold", -16, -15.8, row_y + h - t, row_y + h, zc - w / 2, zc + w / 2)
        box("Gold", -16, -15.8, row_y, row_y + h, zc - w / 2, zc - w / 2 + t)
        box("Gold", -16, -15.8, row_y, row_y + h, zc + w / 2 - t, zc + w / 2)
box("Carbon", -16, -15.4, 0, 3.2, -24.6, -1.0)        # cabinet under the portraits
box("Gold", -15.42, -15.36, 3.1, 3.2, -24.6, -1.0)

# ---------- agency: reception desk (faces +x, toward the entrance walkway) ----------
box("Carbon", -3.6, -0.6, 0, 3.3, -18.5, -7.5)        # body
box("Stone", -3.8, -0.3, 3.3, 3.55, -18.7, -7.3)      # top
box("Gold", -0.33, -0.27, 3.3, 3.42, -18.7, -7.3)     # top front lip
box("Ember", -0.62, -0.56, 0.35, 0.45, -18.3, -7.7)   # kick glow
box("CarbonDark", -0.62, -0.58, 0.9, 2.9, -17.0, -9.0)  # front sign panel (sign gui on it)
box("Carbon", -6.2, -5.4, 0, 2.2, -16.5, -9.5)      # back counter (coach side)
box("Stone", -6.3, -5.3, 2.2, 2.35, -16.6, -9.4)

# ---------- agency: lounge (two benches + low table, near the walkway) ----------
for zc in (-21.5, -14.5):
    box("Carbon", 8.5, 13.5, 0, 1.1, zc - 1.0, zc + 1.0)
    box("Cushion", 8.6, 13.4, 1.1, 1.55, zc - 0.95, zc + 0.95)
box("Carbon", 9.5, 12.5, 0, 0.9, -19.4, -16.6)
box("Stone", 9.4, 12.6, 0.9, 1.05, -19.5, -16.5)

# ---------- agency: portal (faces +x, toward the walkway) ----------
for zc in (-24.6, -0.9):
    box("Steel", 15.0, 16.0, 0, 12.6, zc - 0.5, zc + 0.5)
    box("Gold", 16.0, 16.04, 0.6, 12.0, zc - 0.52, zc + 0.52)
box("Carbon", 14.9, 16.1, 12.6, 14.8, -25.1, -0.4)
box("Gold", 16.1, 16.16, 12.56, 12.62, -25.1, -0.4)
box("Gold", 14.9, 16.1, 14.8, 14.9, -25.1, -0.4)

# markers
for name, (x, y, z) in {"RefO": (0, 0, 0), "RefX": (10, 0, 0), "RefZ": (0, 0, 10)}.items():
    parts.setdefault("__" + name, []).append((x - 0.1, x + 0.1, y - 0.1, y + 0.1, z - 0.1, z + 0.1))


def r2b(x, y, z):
    return (x, -z, y)


tris = 0
for mat, boxes in parts.items():
    bm = bmesh.new()
    for (x0, x1, y0, y1, z0, z1) in boxes:
        vs = [bm.verts.new(r2b(x, y, z)) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]
        # index = xi*4 + yi*2 + zi
        def v(xi, yi, zi): return vs[xi * 4 + yi * 2 + zi]
        faces = [(v(0,0,0), v(0,0,1), v(0,1,1), v(0,1,0)), (v(1,0,0), v(1,1,0), v(1,1,1), v(1,0,1)),
                 (v(0,0,0), v(1,0,0), v(1,0,1), v(0,0,1)), (v(0,1,0), v(0,1,1), v(1,1,1), v(1,1,0)),
                 (v(0,0,0), v(0,1,0), v(1,1,0), v(1,0,0)), (v(0,0,1), v(1,0,1), v(1,1,1), v(0,1,1))]
        for f in faces:
            bm.faces.new(f)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(mat)
    bm.to_mesh(me); bm.free()
    nm = mat[2:] if mat.startswith("__") else "Hub__" + mat
    ob = bpy.data.objects.new(nm, me)
    m = bpy.data.materials.get(nm) or bpy.data.materials.new(nm)
    me.materials.append(m)
    bpy.context.scene.collection.objects.link(ob)
    tris += len(me.polygons) * 2

out = os.path.join(HERE, "Hub16Dec.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_apply=True)
print("EXPORTED", out, "tris", tris)
