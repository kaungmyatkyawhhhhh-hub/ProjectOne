# GYM ARC 3D plate meshes (6 Dec 2026), built to the study: GYM ARC/Research/2026-12-06 Real plates and barbells study.
# A competition bumper plate: flat faces, square edge with a small chamfer, a slightly raised lip at the rim, a proud steel
# insert round a 50 mm-style bore. Unit box: thickness 1 along X (+X = outer face), diameter 1 (Roblox scales it by Size).
# UVs: each face is projected flat onto the texture square (front reads normally, back mirrored back so print reads right);
# every wall (edge, lip sides, bore, slot walls) maps to a see-through corner, so with SurfaceAppearance AlphaMode Overlay
# the part's own Color shows there.
#   blender --background --python plate_mesh.py -- <out_dir>
import bpy, bmesh, sys, os, math

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = argv[0] if argv else os.path.join(os.path.dirname(__file__), "mesh")
os.makedirs(OUT, exist_ok=True)
SEG = 48

# profile, front half (x, r) from the bore out to the rim; mirrored for the back
# (6 Dec v2, owner: "they dont need rounded edges") no lip, no chamfer: the flat face runs straight to a square 90 degree edge
FACE = 0.44
FRONT = [
    (0.50, 0.056),  # bore lip
    (0.50, 0.125),  # steel insert face (proud)
    (FACE, 0.128),  # insert step down
    (FACE, 0.135),  # face starts
    (FACE, 0.470),  # (grip plates: the cut face ends here)
    (FACE, 0.500),  # square edge
]

def lathe(prof):
    bm = bmesh.new()
    rings = []
    for i in range(SEG):
        a = 2 * math.pi * i / SEG
        rings.append([bm.verts.new((x, r * math.cos(a), r * math.sin(a))) for x, r in prof])
    for i in range(SEG):
        r0, r1 = rings[i], rings[(i + 1) % SEG]
        for j in range(len(prof) - 1):
            bm.faces.new((r0[j], r0[j + 1], r1[j + 1], r1[j]))
    return bm

def full_profile():
    back = [(-x, r) for x, r in reversed(FRONT)]
    bore = [(-0.50, 0.056)]
    return FRONT + back + bore + [FRONT[0]]

def make(name, grip):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bm = lathe(full_profile())
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    if grip:
        # tri-grip: take the flat face rings out of the lathe and put in a filled face with 3 stadium handle holes
        bm = bmesh.new()
        bm.from_mesh(ob.data)
        kill = []
        for f in bm.faces:
            xs = [abs(v.co.x) for v in f.verts]
            rs = [math.hypot(v.co.y, v.co.z) for v in f.verts]
            if all(abs(x - FACE) < 1e-4 for x in xs) and min(rs) > 0.134 and max(rs) < 0.4705:
                kill.append(f)
        bmesh.ops.delete(bm, geom=kill, context="FACES")
        bm.to_mesh(ob.data)
        bm.free()
        cu = bpy.data.curves.new("GripFace", "CURVE")
        cu.dimensions = "2D"
        cu.fill_mode = "BOTH"
        cu.extrude = FACE
        cu.resolution_u = 12
        def poly(pts):
            sp = cu.splines.new("POLY")
            sp.points.add(len(pts) - 1)
            for p_, (y, z) in zip(sp.points, pts):
                p_.co = (y, z, 0, 1)
            sp.use_cyclic_u = True
        poly([(0.4705 * math.cos(2 * math.pi * i / SEG), 0.4705 * math.sin(2 * math.pi * i / SEG)) for i in range(SEG)])
        poly([(0.1345 * math.cos(-2 * math.pi * i / SEG), 0.1345 * math.sin(-2 * math.pi * i / SEG)) for i in range(SEG)])
        for k in range(3):
            a = math.radians(90 + k * 120)
            ty, tz, ry, rz = -math.sin(a), math.cos(a), math.cos(a), math.sin(a)
            pts = []
            L, W = 0.065, 0.045  # half length along the tangent, radius of the round ends
            for side, sgn in ((1, 1), (-1, -1)):
                for j in range(13):
                    t = math.pi * j / 12 - math.pi / 2
                    lx = sgn * (L + W * math.cos(t))
                    ly = W * math.sin(t) * sgn
                    pts.append((0.30 * ry + lx * ty + ly * ry, 0.30 * rz + lx * tz + ly * rz))
            poly(pts)
        fo = bpy.data.objects.new("GripFace", cu)
        bpy.context.scene.collection.objects.link(fo)
        # curve lies in its local XY; turn it so its plane is the plate's YZ and the extrude runs along X
        fo.rotation_euler = (0, math.radians(90), 0)
        bpy.context.view_layer.objects.active = fo
        fo.select_set(True)
        bpy.ops.object.convert(target="MESH")
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        # after the turn the curve's Y stays Y and its X becomes -Z: mirror Z back so slot angles match
        for v in fo.data.vertices:
            v.co.z = -v.co.z
        fo.data.flip_normals() if hasattr(fo.data, "flip_normals") else None
        ob.select_set(True)
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.join()
        bm = bmesh.new()
        bm.from_mesh(ob.data)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(ob.data)
        bm.free()
    # UVs by face normal
    me = ob.data
    if not me.uv_layers:
        me.uv_layers.new(name="UV")
    uv = me.uv_layers.active.data
    for poly in me.polygons:
        n = poly.normal
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            if n.x > 0.6:
                uv[li].uv = (0.5 + co.y, 0.5 + co.z)
            elif n.x < -0.6:
                uv[li].uv = (0.5 - co.y, 0.5 + co.z)
            else:
                uv[li].uv = (0.985, 0.985)
    for p in me.polygons:
        p.use_smooth = True
    me.use_auto_smooth = True
    me.auto_smooth_angle = math.radians(35)
    path = os.path.join(OUT, name + ".fbx")
    bpy.ops.export_scene.fbx(filepath=path, use_selection=False, apply_unit_scale=True, mesh_smooth_type="FACE",
                             axis_forward="-Z", axis_up="Y", bake_space_transform=True)
    print("TRIS", name, sum(len(p.vertices) - 2 for p in me.polygons))

make("GymArcPlate", False)
make("GymArcPlateGrip", True)
print("DONE", OUT)
