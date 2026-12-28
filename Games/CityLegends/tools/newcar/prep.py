"""A downloaded car body (.glb) without wheels or inside -> our layout. (28 Dec 2026: LX 570, CLA 45, CLS 63, G 63)

    sh tools/swarm/slot.sh "<Blender 3.6>" -b --factory-startup -P <full path>/tools/newcar/prep.py -- <full path>/tools/newcar/jobs/<id>.json

Out: build/new4/<id>/body.blend (+ .json report) and six pictures look_0..5.png. Metres, front -Y, up +Z, left +X, ground 0,
middle between the axles at y = 0 (as auto_car.py lays a car). Our wheels and our inside come later, so the model's own go.

job: { "src", "turn": degrees about up, "scale": number  or "wheelbase": metres (measured from the wheel parts),
  "wheel": {"mat": [..], "node": [..]}   words: these parts are the wheels (they set the axles and the ground, then go),
  "axles": [front y, rear y, ground z]   for a model without wheels: in the model's own turned and scaled metres,
  "drop": {"mat": [..], "node": [..]}    whole parts out,
  "drop_box": [[mat word or "*", x0, y0, z0, x1, y1, z1], ..]   loose pieces lying wholly in the box go (badges!), final metres,
  "move_box": [[mat word or "*", box.., "NewPart"], ..]         loose pieces to another part,
  "parts": {mat word: [part name, [r, g, b], roughness, metal]} first match wins; no match = Body_Trim9 }
"""
import bpy, sys, json, os, math
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
J = json.load(open(sys.argv[sys.argv.index("--") + 1], encoding="utf-8")); ID = J["id"]
OUT = os.path.join(HERE, "build", "new4", ID); os.makedirs(OUT, exist_ok=True)
MAX = 17500

def has(name, words): return any(w.lower() in name.lower() for w in words)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, J["src"]))
bpy.context.view_layer.update()
a = math.radians(J.get("turn", 0)); R = np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])
bag, wheel = {}, []                      # mat -> [tri points (n,3,3), normals, uvs]
for o in [o for o in bpy.context.scene.objects if o.type == "MESH"]:
    me = o.data; me.calc_loop_triangles(); me.calc_normals_split()
    n = len(me.loop_triangles)
    if not n: continue
    co = np.empty(len(me.vertices) * 3); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3)
    M = np.array(o.matrix_world); co = (co @ M[:3, :3].T + M[:3, 3]) @ R.T
    vi = np.empty(n * 3, int); me.loop_triangles.foreach_get("vertices", vi); li = np.empty(n * 3, int); me.loop_triangles.foreach_get("loops", li)
    ln = np.empty(len(me.loops) * 3); me.loops.foreach_get("normal", ln); ln = ln.reshape(-1, 3) @ np.linalg.inv(M[:3, :3]) @ R.T
    ln /= np.maximum(np.linalg.norm(ln, axis=1, keepdims=True), 1e-9)
    uv = np.zeros((len(me.loops), 2))
    if me.uv_layers: t = np.empty(len(me.loops) * 2); me.uv_layers[0].data.foreach_get("uv", t); uv = t.reshape(-1, 2)
    mi = np.empty(n, int); me.loop_triangles.foreach_get("material_index", mi)
    P, N, U = co[vi].reshape(n, 3, 3), ln[li].reshape(n, 3, 3), uv[li].reshape(n, 3, 2)
    if np.linalg.det(M[:3, :3]) < 0: P, N, U = P[:, ::-1], N[:, ::-1], U[:, ::-1]
    path = o.name; q = o.parent
    while q: path += "/" + q.name; q = q.parent
    for m in np.unique(mi):
        k = mi == m; name = me.materials[m].name if len(me.materials) else "-"
        w = J.get("wheel", {}); d = J.get("drop", {})
        if has(name, w.get("mat", [])) or has(path, w.get("node", [])): wheel.append(P[k]); continue
        if has(name, d.get("mat", [])) or has(path, d.get("node", [])): continue
        bag.setdefault(name, []).append((P[k], N[k], U[k]))
rep = {"id": ID}
s = J.get("scale", 1.0)
if wheel:
    W = np.concatenate(wheel).reshape(-1, 3); mid = (W[:, 1].min() + W[:, 1].max()) / 2
    ax = [(lambda q: (q[:, 1].min() + q[:, 1].max()) / 2)(W[f]) for f in (W[:, 1] < mid, W[:, 1] >= mid)]
    if "wheelbase" in J: s = J["wheelbase"] / (ax[1] - ax[0])
    y0, z0, x0 = sum(ax) / 2 * s, W[:, 2].min() * s, 0.0
    q = W[W[:, 1] < mid]; rep["wheel_radius"] = round(float(q[:, 2].max() - q[:, 2].min()) / 2 * s, 4)
    rep["wheel_x"] = [round(float(v) * s, 3) for v in (W[:, 0].min(), W[:, 0].max())]
else:
    y0, z0 = sum(J["axles"][:2]) / 2, J["axles"][2]
bag = {k: [np.concatenate([b[i] for b in v]) for i in range(3)] for k, v in bag.items()}
allp = np.concatenate([v[0].reshape(-1, 3) for k, v in bag.items() if "ody" in k or "aint" in k] or [v[0].reshape(-1, 3) for v in bag.values()])
x0 = (np.percentile(allp[:, 0], .5) + np.percentile(allp[:, 0], 99.5)) / 2 * s
for v in bag.values(): v[0] = v[0] * s - np.array([x0, y0, z0])

def islands(P):                          # loose pieces: corners at the same place belong together
    _, ix = np.unique(np.round(P.reshape(-1, 3) / 2e-4).astype(np.int64), axis=0, return_inverse=True); ix = ix.reshape(-1, 3); lab = np.arange(ix.max() + 1)
    while True:
        m = lab[ix].min(1); new = lab.copy()
        for c in range(3): np.minimum.at(new, ix[:, c], m)
        new = new[new]
        if (new == lab).all(): return lab[ix[:, 0]]
        lab = new

isl = {}
def in_box(name, box):
    P = bag[name][0]
    if name not in isl: isl[name] = islands(P)
    _, g = np.unique(isl[name], return_inverse=True); lo = np.full((g.max() + 1, 3), 9e9); hi = -lo
    for c in range(3): np.minimum.at(lo, g, P[:, c]); np.maximum.at(hi, g, P[:, c])
    ok = (lo >= np.array(box[:3])).all(1) & (hi <= np.array(box[3:])).all(1); return ok[g]
def cut(name, k):
    isl.pop(name, None); got = [x[k] for x in bag[name]]; bag[name] = [x[~k] for x in bag[name]]; return got
rep["dropped"] = []
for row in J.get("drop_box", []):
    for name in list(bag):
        if row[0] != "*" and row[0].lower() not in name.lower(): continue
        k = in_box(name, row[1:7]); 
        if k.any(): rep["dropped"].append([name, int(k.sum())]); cut(name, k)
parts = {}
def role(name):
    for w, r in J["parts"].items():
        if w.lower() in name.lower(): return r
    return ["Body_Trim9", [40, 40, 42], .5, 0]
for row in J.get("move_box", []):
    for name in list(bag):
        if row[0] != "*" and row[0].lower() not in name.lower(): continue
        k = in_box(name, row[1:7])
        if k.any(): r = next((v for v in J["parts"].values() if v[0] == row[7]), [row[7], [40, 40, 42], .5, 0]); parts.setdefault(row[7], [r, []])[1].append(cut(name, k))
for name, v in bag.items():
    if len(v[0]): r = role(name); parts.setdefault(r[0], [r, []])[1].append(v)

for c in list(bpy.data.objects): bpy.data.objects.remove(c)
sc = bpy.context.scene; rep["parts"] = {}
def build(name, r, P, N, U):
    v, ix = np.unique(np.round(P.reshape(-1, 3), 5), axis=0, return_inverse=True); f = ix.reshape(-1, 3)
    good = (f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2]); f, N, U = f[good], N[good], U[good]
    me = bpy.data.meshes.new(name); me.from_pydata(v.tolist(), [], f.tolist()); me.polygons.foreach_set("use_smooth", [True] * len(f))
    me.uv_layers.new(name="UVMap").data.foreach_set("uv", U.reshape(-1)); me.use_auto_smooth = True; me.normals_split_custom_set(N.reshape(-1, 3).tolist())
    mt = bpy.data.materials.get(r[0]) or bpy.data.materials.new(r[0]); col = [(c / 255) ** 2.2 for c in r[1]] + [1]; mt.use_nodes = True
    b = next(q for q in mt.node_tree.nodes if q.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = col; b.inputs["Roughness"].default_value = r[2]; b.inputs["Metallic"].default_value = r[3]
    mt.diffuse_color = col[:3] + [.45 if name.startswith("SeeThrough") else 1]; mt.roughness = r[2]; mt.metallic = r[3]
    me.materials.append(mt); o = bpy.data.objects.new(name, me); sc.collection.objects.link(o)
    lo, hi = v.min(0), v.max(0); rep["parts"][name] = [len(f), np.round(lo, 2).tolist(), np.round(hi, 2).tolist()]
for name, (r, L) in sorted(parts.items()):
    P, N, U = (np.concatenate([b[i] for b in L]) for i in range(3))
    if len(P) <= MAX: build(name, r, P, N, U); continue
    g = islands(P); u, inv = np.unique(g, return_inverse=True); cy = np.zeros(len(u)); np.add.at(cy, inv, P[:, :, 1].mean(1)); cy /= np.bincount(inv)
    od = np.argsort(cy[inv], kind="stable"); n = math.ceil(len(P) / MAX)          # front to back, loose pieces stay whole
    for i, ch in enumerate(np.array_split(od, n)): build(f"{name}_p{i+1}", r, P[ch], N[ch], U[ch])
A = np.array([p[1:] for p in rep["parts"].values()]); rep["size"] = np.round(A[:, 1].max(0) - A[:, 0].min(0), 3).tolist(); rep["scale"] = s; rep["tris"] = sum(p[0] for p in rep["parts"].values())
json.dump(rep, open(os.path.join(OUT, "body.json"), "w"), indent=1); print("REPORT", json.dumps(rep))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "body.blend"))

# six quick pictures
sc.render.engine = "BLENDER_WORKBENCH"; d = sc.display.shading; d.light = "STUDIO"; d.color_type = "MATERIAL"; d.show_cavity = True; d.show_backface_culling = True
sc.render.resolution_x, sc.render.resolution_y = 1100, 640; w = bpy.data.worlds.new("w"); sc.world = w; w.color = (.35, .37, .4)
cd = bpy.data.cameras.new("c"); cam = bpy.data.objects.new("c", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 60; c = Vector((0, 0, .8))
for i, (az, el, r) in enumerate(((-35, 12, 8.3), (145, 12, 8.3), (-90, 3, 9.2), (0, 4, 6.2), (180, 4, 6.2), (-60, 55, 9))):
    q, e = math.radians(az), math.radians(el); v = Vector((math.sin(q) * math.cos(e), -math.cos(q) * math.cos(e), math.sin(e))); cam.location = c + v * r
    cam.rotation_euler = (c - cam.location).to_track_quat("-Z", "Y").to_euler(); sc.render.filepath = os.path.join(OUT, f"look_{i}.png"); bpy.ops.render.render(write_still=True)
