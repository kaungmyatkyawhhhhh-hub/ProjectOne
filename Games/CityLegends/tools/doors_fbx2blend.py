"""doors_fbx2blend.py (2026-12-08): a car's import FBX (imports/new_cars) back into a .blend that tools/doors.py can read,
for cars whose conversion .blend is no longer on this PC. The FBX holds the same meshes and part names Studio imported,
so DoorsApply finds the parts again. Keeps one car of a pack (by its group's name), drops the rest, puts it in the doors
tool's frame (front -Y, up +Z, left +X, metres, ground 0) and strips Blender's ".001" endings from empties.

    blender -b --factory-startup --python tools/doors_fbx2blend.py -- in.fbx out.blend [car id] [check]

check: prints the boxes of the paint, wheels and steering wheel, to compare with a known .blend.
"""
import re
import sys

import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1 :]
src, out = args[0], args[1]
car = args[2] if len(args) > 2 and args[2] != "check" else None
check = "check" in args

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=src)

objs = list(bpy.data.objects)
if car:
    root = None
    for o in objs:
        if re.sub(r"\.\d+$", "", o.name) == car and o.parent is None:
            root = o
    if root is None:
        print("FBX2BLEND no group named", car, "roots:", sorted({o.name for o in objs if o.parent is None})[:40])
        sys.exit(1)
    keep = {root}
    stack = [root]
    while stack:
        p = stack.pop()
        for c in p.children:
            keep.add(c)
            stack.append(c)
    for o in objs:
        if o not in keep:
            bpy.data.objects.remove(o, do_unlink=True)

# apply every transform into the meshes, keep the hierarchy for the wheel groups (FL/FR/RL/RR under Wheels)
bpy.ops.object.select_all(action="DESELECT")
for o in bpy.data.objects:
    o.select_set(True)
bpy.context.view_layer.objects.active = next(iter(bpy.data.objects))
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

for o in bpy.data.objects:
    if o.type == "EMPTY":
        n = re.sub(r"\.\d+$", "", o.name)
        if n in ("FL", "FR", "RL", "RR", "Wheels"):
            o.name = n

meshes = [o for o in bpy.data.objects if o.type == "MESH"]


def box(objs):
    cs = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    lo = Vector((min(c.x for c in cs), min(c.y for c in cs), min(c.z for c in cs)))
    hi = Vector((max(c.x for c in cs), max(c.y for c in cs), max(c.z for c in cs)))
    return lo, hi


lo, hi = box(meshes)
# the doors frame: ground at 0 (the lowest point of the tyres), the car's middle at x 0
shift = Vector((-(lo.x + hi.x) / 2, 0, -lo.z))
for o in bpy.data.objects:
    if o.parent is None:
        o.location += shift
bpy.context.view_layer.update()

if check:
    def named(prefix):
        return [o for o in meshes if o.name.startswith(prefix)]
    for label, group in (("paint", named("Body_Paint")), ("FL", [o for o in meshes if o.parent and o.parent.name == "FL"] or named("FL_")), ("RL", [o for o in meshes if o.parent and o.parent.name == "RL"] or named("RL_")), ("steer", named("SteeringWheel"))):
        if group:
            a, b = box(group)
            print("FBX2BLEND %-6s x %.3f..%.3f y %.3f..%.3f z %.3f..%.3f" % (label, a.x, b.x, a.y, b.y, a.z, b.z))
print("FBX2BLEND", len(meshes), "meshes;", sorted(o.name for o in meshes)[:12])
bpy.ops.wm.save_as_mainfile(filepath=out)
print("FBX2BLEND wrote", out)
