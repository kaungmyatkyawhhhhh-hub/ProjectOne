# build_event_props.py (16 Dec 2026, GYM ARC opt-in events: Tire Flip + Atlas Stones)
# Sheet: sheet_gemini.png (Gemini, turnaround + section + exploded). Spec: build_spec.json (Gemini numbers, sheet wins
# where they differ: tire width 0.467 x diameter and hole 0.458 x diameter from the TOP VIEW / SECTION panels; platform
# height 0.43 x width from its FRONT panel). Units: 1 Blender unit = 1 stud, Z up. Smooth-shaded (realistic GYM ARC look,
# 15 Dec rule); PBR comes from Roblox's built-in materials (Rubber / Granite / Concrete) set on import.
# Run in Blender: exec(open(r"...build_event_props.py").read())
import bpy, bmesh, math, json, os, random
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\EventProps"
SPEC = json.load(open(os.path.join(HERE, "build_spec.json")))
random.seed(7)

scene = bpy.context.scene  # (run headless: blender -b -P build_event_props.py; the default scene is cleared)
for o in list(scene.collection.all_objects):
    bpy.data.objects.remove(o, do_unlink=True)


def link(bm, name):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    for p in me.polygons:
        p.use_smooth = True
    return ob


def uv_box(ob, size):
    # cube projection, 1 UV = `size` studs (the Roblox material tiles by UV)
    me = ob.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    uv = me.uv_layers.active.data
    for poly in me.polygons:
        n = poly.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            a, b = [(co.y, co.z), (co.x, co.z), (co.x, co.y)][ax]
            uv[li].uv = (a / size, b / size)


# ---------------------------------------------------------------- TIRE (axis = Z, lying flat like the TOP VIEW)
T = SPEC["tire"]
R = T["outer_diameter"] / 2
RI = T["hole_diameter"] / 2
HW = T["width"] / 2
LUG = T["lug_depth"]
RC = R - LUG  # the carcass (crown) radius under the lugs
SEG = 40
# the section profile (r, z), outside of the C from the bead round the crown and back; from the SECTION panel: flat-ish
# crown, rounded shoulders, sidewalls bulging out a little, a bead lip at the hole
prof = []
# top sidewall from the bead (inner) out to the shoulder
for i in range(9):
    t = i / 8
    r = RI + (RC - 0.35 - RI) * t
    z = HW * (0.78 + 0.22 * math.sin(t * math.pi * 0.5))
    if 0.55 < t < 0.68:  # the raised sidewall rim ring
        z += T["rim_ring_relief"]
    prof.append((r, z))
# shoulder round
for i in range(1, 6):
    a = i / 6 * math.pi / 2
    prof.append((RC - 0.35 + 0.35 * math.sin(a), HW - 0.35 + 0.35 * math.cos(a)))
# crown (very slightly crowned)
for i in range(1, 6):
    z = HW - 0.35 - (2 * HW - 0.7) * i / 6
    prof.append((RC + 0.04 * math.cos(z / HW * math.pi / 2), z + 0.0))
prof = prof[:-1]
crown_and_down = [(r, -z) for (r, z) in reversed(prof)]
prof = prof + crown_and_down
# the bead lip: close the C across the hole with a rounded lip (the hole surface)
lip = []  # from the bottom bead (RI, -0.78 HW) back up to the top bead, bulging into the hole by bead_lip
for i in range(1, 8):
    a = i / 8 * math.pi
    lip.append((RI - T["bead_lip"] * math.sin(a), -HW * 0.78 * math.cos(a)))
prof = prof + lip

bm = bmesh.new()
rings = []
for s in range(SEG):
    ang = 2 * math.pi * s / SEG
    c, sn = math.cos(ang), math.sin(ang)
    rings.append([bm.verts.new((r * c, r * sn, z)) for (r, z) in prof])
n = len(prof)
for s in range(SEG):
    a, b = rings[s], rings[(s + 1) % SEG]
    for k in range(n):
        bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
tire = link(bm, "Tire")

# lugs: 24 chevrons = 12 a side, staggered half a pitch, slanted 38 deg, from the shoulder to just past the centre line
bm = bmesh.new()
COUNT = T["lug_count"] // 2
for side in (1, -1):
    for i in range(COUNT):
        base = 2 * math.pi * (i + (0.5 if side < 0 else 0)) / COUNT
        # (review 1: thin lugs read as sticks hanging off the crown) a lug is a chunky bent block that wraps over the
        # shoulder (its root follows the carcass radius there), 0.7 studs wide at the shoulder
        segs = 5
        ring = []
        for j in range(segs + 1):
            t = j / segs
            z = side * (HW - 0.02 - t * (HW + 0.15))  # over the shoulder -> 0.15 past the centre
            az = abs(z)
            sh = HW - 0.35
            carcass = RC if az <= sh else RC - 0.35 + math.sqrt(max(0.0, 0.35 ** 2 - (az - sh) ** 2))
            ang = base + side * t * 0.34  # the slant (chevron)
            w = 0.36 * (1 - 0.3 * t)  # tapers toward the tip
            c, sn = math.cos(ang), math.sin(ang)
            tng = Vector((-sn, c, 0))
            rad = Vector((c, sn, 0))
            mid = rad * (carcass - 0.06)
            quad = []
            for (dw, dr) in ((-w, 0), (w, 0), (w * 0.8, LUG + 0.05), (-w * 0.8, LUG + 0.05)):
                quad.append(bm.verts.new(mid + tng * dw + rad * dr + Vector((0, 0, z))))
            ring.append(quad)
        for j in range(segs):
            a, b = ring[j], ring[j + 1]
            for k in range(4):
                bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
        bm.faces.new(list(reversed(ring[0])))
        bm.faces.new(ring[-1])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
lugs = link(bm, "TireLugs")
for p in lugs.data.polygons:
    p.use_smooth = False
uv_box(tire, 4)
uv_box(lugs, 4)
# join lugs into the tire (one MeshPart)
bpy.ops.object.select_all(action="DESELECT")
tire.select_set(True)
lugs.select_set(True)
bpy.context.view_layer.objects.active = tire
bpy.ops.object.join()

# ---------------------------------------------------------------- ATLAS STONE (+ chalk cap)
S = SPEC["stone"]
RS = S["diameter"] / 2
bm = bmesh.new()
bmesh.ops.create_uvsphere(bm, u_segments=36, v_segments=18, radius=RS)
chips = [Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-0.6, 0.9))).normalized() for _ in range(5)]
for v in bm.verts:
    d = v.co.normalized()
    r = RS * (1 + 0.006 * math.sin(d.x * 17 + d.y * 11) * math.cos(d.z * 13))
    for cdir in chips:  # small flat chips
        if d.dot(cdir) > 0.985:
            r = min(r, RS * 0.985 / max(d.dot(cdir), 0.0001) * 1.0)
    v.co = d * r
stone = link(bm, "AtlasStone")
uv_box(stone, 3)
bm = bmesh.new()
bmesh.ops.create_uvsphere(bm, u_segments=36, v_segments=18, radius=RS * 1.006)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < RS * 0.5], context="VERTS")
bmesh.ops.holes_fill(bm, edges=bm.edges[:], sides=0)  # (backface gate: a closed shell, not an open cap)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
chalk = link(bm, "AtlasChalk")
uv_box(chalk, 3)

# ---------------------------------------------------------------- PLATFORM (concrete + rubber mat)
P = SPEC["platform"]
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1)
bmesh.ops.scale(bm, vec=(P["width"], P["depth"], P["slab_height"]), verts=bm.verts)
bmesh.ops.translate(bm, vec=(0, 0, P["slab_height"] / 2), verts=bm.verts)
bmesh.ops.bevel(bm, geom=bm.edges[:], offset=P["chamfer"], segments=1, affect="EDGES")
slab = link(bm, "PlatformBase")
for p in slab.data.polygons:
    p.use_smooth = False
uv_box(slab, 4)
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1)
mw = P["width"] - 2 * P["mat_inset"]
bmesh.ops.scale(bm, vec=(mw, mw, P["mat_height"]), verts=bm.verts)
bmesh.ops.translate(bm, vec=(0, 0, P["slab_height"] + P["mat_height"] / 2 - 0.02), verts=bm.verts)
bmesh.ops.bevel(bm, geom=[e for e in bm.edges], offset=0.05, segments=2, affect="EDGES")
mat = link(bm, "PlatformMat")
uv_box(mat, 4)

for ob in scene.collection.all_objects:
    print(ob.name, len(ob.data.polygons), "faces", sum(len(p.vertices) - 2 for p in ob.data.polygons), "tris", tuple(round(x, 2) for x in ob.dimensions))


# ---------------------------------------------------------------- export: one glb per prop, at the origin
OUT = os.path.join(HERE, "out")
os.makedirs(OUT, exist_ok=True)
def export(names, file):
    bpy.ops.object.select_all(action="DESELECT")
    for nm in names:
        scene.objects[nm].select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, file), use_selection=True, export_format="GLB", export_apply=True)
export(["Tire"], "Tire.glb")
export(["AtlasStone", "AtlasChalk"], "AtlasStone.glb")
export(["PlatformBase", "PlatformMat"], "AtlasPlatform.glb")
