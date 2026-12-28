"""CLA 45 AMG: body.blend -> body2.blend. The shapes are made by tools/newcar/cla45/geo.py in the PC's own Python (numba, shapely).
    sh tools/swarm/slot.sh "<Blender 3.6>" -b --factory-startup -P <full>/tools/newcar/extra_bentz_cla45.py -- dump    -> w/bodyn.npz
    python tools/newcar/cla45/geo.py build/new4/bentz_cla45/w/bodyn.npz build/new4/bentz_cla45/w/parts.npz
    the first line again with  -- build    -> body2.blend + body2.json"""
import json, math, os, sys
import bpy
import numpy as np
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")); OUT = ROOT + "/build/new4/bentz_cla45/"; MAX = 17500; MODE = sys.argv[-1]
LOOK = {  # name start: colour (screen), roughness, metal, clearcoat (longest match wins)
    "Body_Paint": ((196, 198, 201), .22, .35, 1), "Body_Trim_Gloss": ((8, 8, 9), .06, 0, 1), "Body_Trim_Door": ((8, 8, 9), .06, 0, 1), "Body_Trim_Frit": ((7, 7, 8), .05, 0, 0), "Body_Trim_Rear": ((22, 22, 23), .5, 0, 0), "Body_Trim": ((20, 20, 21), .55, 0, 0),
    "Body_Under": ((7, 7, 7), .9, 0, 0), "Body_JambCover": ((5, 5, 6), .9, 0, 0), "Body_Grille": ((38, 38, 40), .35, 0, 0), "Body_Chrome_Satin": ((172, 174, 178), .28, 1, 0), "Body_Chrome_Pipe": ((190, 191, 194), .14, 1, 0), "Body_Mirror": ((215, 218, 222), .03, 1, 0),
    "Body_LampGuide": ((168, 172, 178), .16, .3, 0), "Body_LampBlack": ((34, 36, 39), .3, 0, 0), "Body_LampStrip": ((226, 230, 235), .2, 0, 0), "Body_LampChrome": ((214, 217, 222), .2, .9, 0), "Body_LampEye": ((74, 88, 106), .03, .4, 1), "Body_LampWhite": ((236, 226, 228), .2, .1, 0),
    "Body_LampRed": ((190, 14, 80), .3, .1, 0), "Body_LampRed2": ((214, 24, 84), .22, .1, 0), "Body_LampBow": ((204, 30, 70), .2, .1, 0), "Body_LampStop": ((255, 64, 40), .22, .1, 0),
    "SeeThrough_Lens_Head": ((236, 240, 244), .02, 0, 0), "SeeThrough_Lens_Red": ((190, 8, 60), .03, 0, 0), "SeeThrough_Window": ((14, 16, 18), .02, 0, 0), "LampFx_Tail": ((255, 30, 24), .3, 0, 0), "LampFx_Stop": ((255, 40, 30), .3, 0, 0), "LampFx_Turn": ((255, 140, 20), .3, 0, 0), "LampFx_Mirror": ((255, 140, 20), .3, 0, 0), "LampFx_": ((255, 255, 255), .3, 0, 0)}

def dump():
    bpy.ops.wm.open_mainfile(filepath=OUT + "body.blend"); o = {}
    for q in bpy.data.objects:
        if q.type != "MESH": continue
        me = q.data; me.calc_loop_triangles(); me.calc_normals_split(); n = len(me.loop_triangles); co = np.array([p.co[:] for p in me.vertices]); vi = np.array([t.vertices[:] for t in me.loop_triangles]); li = np.array([t.loops[:] for t in me.loop_triangles])
        ln = np.empty(len(me.loops) * 3); me.loops.foreach_get("normal", ln); o[q.name + "/p"] = co[vi]; o[q.name + "/n"] = ln.reshape(-1, 3)[li]
    np.savez(OUT + "w/bodyn.npz", **o); print("dumped", {k: len(v) for k, v in o.items()})

def material(name):
    k = max((x for x in LOOK if name.startswith(x)), key=len); mt = bpy.data.materials.get(k)
    if mt: return mt
    mt = bpy.data.materials.new(k); c, r, me, cc = LOOK[k]; col = [(v / 255) ** 2.2 for v in c] + [1]; mt.use_nodes = True
    b = next(q for q in mt.node_tree.nodes if q.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = col; b.inputs["Roughness"].default_value = r; b.inputs["Metallic"].default_value = me; b.inputs["Clearcoat"].default_value = cc
    mt.diffuse_color = col[:3] + [.4 if k.startswith("SeeThrough") else 1]; mt.roughness = r; mt.metallic = me; return mt

def sharp(me, f, N):
    """every edge whose two sides want another light is a hard one, so that Blender keeps our normals as they are"""
    me.use_auto_smooth = True; me.auto_smooth_angle = math.pi; n = len(me.vertices); a = np.concatenate([f, f[:, [1, 2, 0]].copy()]).reshape(2, -1); c = np.arange(len(f) * 3).reshape(-1, 3); ca, cb = c.reshape(-1), c[:, [1, 2, 0]].reshape(-1); va, vb = f.reshape(-1)[ca], f.reshape(-1)[cb]; M = N.reshape(-1, 3)
    sw = va > vb; lo, hi = np.where(sw, vb, va), np.where(sw, va, vb); cl, ch = np.where(sw, cb, ca), np.where(sw, ca, cb); key = lo.astype(np.int64) * n + hi; o = np.argsort(key, kind="stable"); u, st, ct = np.unique(key[o], return_index=True, return_counts=True); bad = ct != 2
    i = o[st[~bad]]; j = o[st[~bad] + 1]; bad[~bad] = ((M[cl[i]] * M[cl[j]]).sum(1) < .9995) | ((M[ch[i]] * M[ch[j]]).sum(1) < .9995)
    e = np.zeros(len(me.edges) * 2, int); me.edges.foreach_get("vertices", e); e = np.sort(e.reshape(-1, 2), 1); q = np.searchsorted(u, e[:, 0].astype(np.int64) * n + e[:, 1]); me.edges.foreach_set("use_edge_sharp", bad[np.clip(q, 0, len(u) - 1)].tolist())

def proof(name, me, N):
    me.calc_normals_split(); g = np.zeros(len(me.loops) * 3); me.loops.foreach_get("normal", g); d = (g.reshape(-1, 3) * N.reshape(-1, 3)).sum(1) / np.maximum(np.linalg.norm(N.reshape(-1, 3), axis=1), 1e-9); print("normals", name, "off by more than 8 degrees:", int((d < .99).sum()), "of", len(d))

def one(name, P, N, AO, rep):
    v, ix = np.unique(np.round(P.reshape(-1, 3), 5), axis=0, return_inverse=True); f = ix.reshape(-1, 3); good = (f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2]); f, N, P, AO = f[good], N[good], P[good], AO[good]
    # the same three points twice: one of them goes
    _, u = np.unique(np.sort(f, 1), axis=0, return_index=True); u.sort(); f, N, P, AO = f[u], N[u], P[u], AO[u]
    a = np.abs(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])); d = a.argmax(1); U = np.where((d == 0)[:, None, None], P[:, :, [1, 2]], np.where((d == 1)[:, None, None], P[:, :, [0, 2]], P[:, :, [0, 1]]))
    me = bpy.data.meshes.new(name); me.from_pydata(v.tolist(), [], f.tolist()); me.polygons.foreach_set("use_smooth", [True] * len(f)); me.uv_layers.new(name="UVMap").data.foreach_set("uv", U.reshape(-1)); sharp(me, f, N); me.normals_split_custom_set(N.reshape(-1, 3).tolist()); proof(name, me, N)
    c = me.vertex_colors.new(name="Col"); g = AO.reshape(-1); c.data.foreach_set("color", np.stack([g, g, g, np.ones_like(g)], 1).reshape(-1))
    me.materials.append(material(name)); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); rep[name] = [len(f), v.min(0).round(3).tolist(), v.max(0).round(3).tolist()]

def build():
    bpy.ops.wm.read_factory_settings(use_empty=True); z = np.load(OUT + "w/parts.npz"); rep = {}
    for k in sorted(q[:-2] for q in z if q.endswith("/p")):
        P, N, G = z[k + "/p"], z[k + "/n"], z[k + "/a"]; n = math.ceil(len(P) / MAX)
        if n == 1: one(k, P, N, G, rep); continue
        for i, ch in enumerate(np.array_split(np.argsort(P[:, :, 1].mean(1), kind="stable"), n)): one(f"{k}_p{i + 1}", P[ch], N[ch], G[ch], rep)
    lo = np.array([r[1] for r in rep.values()]).min(0); hi = np.array([r[2] for r in rep.values()]).max(0); bpy.ops.wm.save_as_mainfile(filepath=OUT + "body2.blend")
    json.dump({"id": "bentz_cla45", "size": (hi - lo).round(3).tolist(), "lo": lo.tolist(), "hi": hi.tolist(), "tris": sum(r[0] for r in rep.values()), "parts": rep}, open(OUT + "body2.json", "w"), indent=1); print("DONE", (hi - lo).round(3), sum(r[0] for r in rep.values()))
{"dump": dump, "build": build}[MODE]()
