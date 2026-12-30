"""blender -b -P holy_lion30_unwrap.py -- raw.npz lion.npz : fewer triangles, picture places (the upper right corner and the last strip stay free)"""
import bpy, sys, numpy as np, math
a, b = sys.argv[sys.argv.index("--") + 1:][:2]; d = np.load(a); bpy.ops.wm.read_factory_settings(use_empty=True)
me = bpy.data.meshes.new("l"); me.from_pydata([tuple(map(float, v)) for v in d["v"]], [], [tuple(map(int, f)) for f in d["f"]]); o = bpy.data.objects.new("l", me); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True)
import bmesh
bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, 0), plane_no=(1, 0, 0), clear_inner=True); bmesh.ops.delete(bm, geom=[f for f in bm.faces if all(v.co.x < -.1 for v in f.verts) or all(v.co.y < .004 for v in f.verts)], context="FACES"); bm.to_mesh(me); bm.free()
# the face keeps more triangles than the body
g = o.vertex_groups.new(name="g")
for v in me.vertices: y = v.co.y; g.add([v.index], .15 if y > 7.6 else (.45 if y < .8 or 5.6 < y else .9), "REPLACE")
m = o.modifiers.new("d", "DECIMATE"); m.ratio = 1900 / len(me.polygons); m.use_collapse_triangulate = True; m.vertex_group = "g"; m.vertex_group_factor = .6; bpy.ops.object.modifier_apply(modifier="d")
bm = bmesh.new(); bm.from_mesh(me)
for v in bm.verts:                                  # the cut edge goes back onto the middle, or the two halves leave a slit
    if v.is_boundary and v.co.y > .03 and v.co.x < .25: v.co.x = 0
bm.to_mesh(me); bm.free()
for v in me.vertices:
    if v.co.x < .012: v.co.x = 0
bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.dissolve_degenerate(bm, dist=.002, edges=bm.edges); bmesh.ops.triangulate(bm, faces=bm.faces); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); c = sum((f.calc_area() * f.normal.dot(f.calc_center_median() - __import__("mathutils").Vector((0, 4, -.5))) for f in bm.faces)); [f.normal_flip() for f in bm.faces if c < 0]; bm.to_mesh(me); bm.free()
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=.006, area_weight=.3); bpy.ops.object.mode_set(mode="OBJECT")
uv = me.uv_layers[0].data; me.use_auto_smooth = False; T, U, N = [], [], []
for p in me.polygons:
    p.use_smooth = True
me.calc_normals()
for p in me.polygons:
    T.append([tuple(me.vertices[i].co) for i in p.vertices]); U.append([(uv[l].uv[0] * .905, uv[l].uv[1] * .965) for l in p.loop_indices]); q = []
    for i in p.vertices: n = me.vertices[i].normal.copy(); n.x = 0 if me.vertices[i].co.x < 1e-4 else n.x; q.append(tuple(n.normalized()))
    N.append(q)
np.savez(b, T=np.array(T), U=np.array(U), N=np.array(N)); print("tris", len(T))
