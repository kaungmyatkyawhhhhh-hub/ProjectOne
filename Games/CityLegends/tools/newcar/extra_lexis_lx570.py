"""LX 570: body2.blend from the sorted triangles, with our own new pieces.
    python tools/newcar/lx570_read.py && python tools/newcar/lx570_sort.py
    sh tools/swarm/slot.sh "<Blender 3.6>" -b --factory-startup -P <full>/tools/newcar/extra_lexis_lx570.py
It starts from the .glb and not from body.blend: the model's own piece names (which door, which lamp) are lost in there.
Out: build/new4/lexis_lx570/body2.blend, cabin.blend (door cards and console for the inside helper), body2.json."""
import json, math, os, sys
import bpy
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
ROOT = os.path.abspath(os.path.join(HERE, "..", "..")); OUT = ROOT + "/build/new4/lexis_lx570/"; MAX = 17500
import lx570_new as new

LOOK = {  # name start: colour (screen), roughness, metal, clearcoat   (longest match wins)
    "Body_Paint": ((9, 9, 10), .06, 0, 1), "Body_Trim2": ((10, 10, 11), .14, 0, 0), "Body_Trim": ((23, 23, 24), .62, 0, 0), "Body_Under": ((14, 14, 14), .9, 0, 0),
    "Body_Chrome": ((205, 207, 210), .09, 1, 0), "Body_Rail": ((176, 178, 182), .28, 1, 0), "Body_Grille": ((62, 64, 68), .3, .75, 0), "Body_Exhaust": ((120, 118, 114), .4, 1, 0),
    "Body_Lamp_Led": ((235, 240, 246), .08, 0, 0), "Body_Lamp_Reflector": ((190, 194, 200), .14, 1, 0), "Body_Lamp_Drl": ((226, 230, 236), .25, 0, 0),
    "Body_Lamp_Guide": ((200, 204, 210), .18, 0, 0), "Body_Lamp_Housing": ((28, 29, 32), .3, 0, 0), "Body_Lamp_Amber": ((214, 216, 220), .2, .6, 0),
    "Body_Lamp_Rear": ((206, 208, 212), .15, .8, 0), "Body_Lamp_Red": ((178, 12, 16), .18, .3, 0), "Body_Lamp_RedGuide": ((236, 52, 56), .3, 0, 0), "Body_Lamp_Rev": ((226, 229, 232), .16, .5, 0), "Body_Grille_Back": ((9, 9, 9), .9, 0, 0), "SeeThrough_Lens": ((236, 240, 244), .02, 0, 0),
    "SeeThrough_Lens_Red": ((168, 6, 10), .03, 0, 0), "SeeThrough_Window": ((12, 14, 15), .02, 0, 0), "Body_Cabin": ((60, 52, 44), .7, 0, 0), "LampFx_": ((255, 255, 255), .3, 0, 0)}


def material(name):
    k = max((x for x in LOOK if name.startswith(x)), key=len); mt = bpy.data.materials.get(k)
    if mt: return mt
    mt = bpy.data.materials.new(k); c, r, me, cc = LOOK[k]; col = [(v / 255) ** 2.2 for v in c] + [1]; mt.use_nodes = True
    b = next(q for q in mt.node_tree.nodes if q.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = col; b.inputs["Roughness"].default_value = r; b.inputs["Metallic"].default_value = me; b.inputs["Clearcoat"].default_value = cc
    mt.diffuse_color = col[:3] + [.4 if k.startswith("SeeThrough") else 1]; mt.roughness = r; mt.metallic = me; return mt


def islands(P):
    _, ix = np.unique(np.round(P.reshape(-1, 3) / 2e-4).astype(np.int64), axis=0, return_inverse=True); ix = ix.reshape(-1, 3); lab = np.arange(ix.max() + 1)
    while True:
        k = lab[ix].min(1); q = lab.copy()
        for c in range(3): np.minimum.at(q, ix[:, c], k)
        q = q[q]
        if (q == lab).all(): return lab[ix[:, 0]]
        lab = q


def build(name, P, N, U):
    v, ix = np.unique(np.round(P.reshape(-1, 3), 5), axis=0, return_inverse=True); f = ix.reshape(-1, 3)
    good = (f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2]); f, N, U = f[good], N[good], U[good]
    me = bpy.data.meshes.new(name); me.from_pydata(v.tolist(), [], f.tolist()); me.polygons.foreach_set("use_smooth", [True] * len(f))
    me.uv_layers.new(name="UVMap").data.foreach_set("uv", U.reshape(-1)); me.use_auto_smooth = True; me.normals_split_custom_set(N.reshape(-1, 3).tolist())
    me.materials.append(material(name)); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    rep[name] = [len(f), np.round(v.min(0), 3).tolist(), np.round(v.max(0), 3).tolist()]


def add(name, P, N, U):
    if len(P) <= MAX: return build(name, P, N, U)
    w = islands(P); _, inv = np.unique(w, return_inverse=True); cy = np.bincount(inv, P[:, :, 1].mean(1)) / np.bincount(inv)
    od = np.lexsort((inv, cy[inv])); n = math.ceil(len(P) / MAX)
    for i, ch in enumerate(np.array_split(od, n)): build(f"{name}_p{i + 1}", P[ch], N[ch], U[ch])


Z = np.load(OUT + "w/sorted.npz"); B = {}
for u in np.unique(Z["part"]):
    k = Z["part"] == u
    if not u.startswith("-"): B[str(u)] = [Z["P"][k], Z["N"][k], Z["U"][k]]
B = new.change(B, Z)
for file, want in (("cabin", lambda n: n.startswith("Body_Cabin")), ("body2", lambda n: not n.startswith("Body_Cabin"))):
    rep = {}; bpy.ops.wm.read_factory_settings(use_empty=True)
    for name in sorted(B):
        if want(name) and len(B[name][0]): add(name, *B[name])
    bpy.ops.wm.save_as_mainfile(filepath=OUT + file + ".blend"); json.dump(rep, open(OUT + file + ".json", "w"), indent=1); print("REPORT", file, sum(r[0] for r in rep.values()), "triangles", len(rep), "parts, biggest", max(r[0] for r in rep.values()))
