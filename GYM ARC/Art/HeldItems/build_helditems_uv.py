# GYM ARC held items WITH UVs (29 Nov, texture pass). Runs build_helditems.py (same meshes), then gives every object a box
# projection in studs (1 UV unit = 1 stud, dominant-axis per face, so tileable SurfaceAppearance maps keep the same scale
# on every item) and exports one glb per item into per_item_uv/. Studio then swaps the meshes in (ApplyMesh, keep Size)
# and adds a SurfaceAppearance per role (metal / plastic / label / gold / glass), tinted with SurfaceAppearance.Color.
import bpy, bmesh, os
HERE = r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\HeldItems"
exec(compile(open(os.path.join(HERE, "build_helditems.py"), encoding="utf-8").read(), "build_helditems.py", "exec"), {"__name__": "__main__"})

OUT = os.path.join(HERE, "per_item_uv")
os.makedirs(OUT, exist_ok=True)
items = {}
for ob in bpy.data.objects:
    if ob.type != "MESH":
        continue
    me = ob.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    bm = bmesh.new()
    bm.from_mesh(me)
    uv = bm.loops.layers.uv.active
    for f in bm.faces:
        n = f.normal
        ax = max(range(3), key=lambda k: abs(n[k]))
        a, b = [(1, 2), (0, 2), (0, 1)][ax]
        for lp in f.loops:
            co = ob.matrix_world @ lp.vert.co
            lp[uv].uv = (co[a], co[b])
    bm.to_mesh(me)
    bm.free()
    items.setdefault(ob.name.split("_")[0], []).append(ob)

for it, obs in items.items():
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, it + ".glb"), export_format="GLB", export_yup=True,
                              export_apply=True, use_selection=True, export_texcoords=True)
print("uv glbs", sorted(os.listdir(OUT)))
