"""CLS 250 -> the 2011-2014 63 AMG face and rear (28 Dec 2026). The base body.blend comes from prep.py and is not changed.
    sh tools/swarm/slot.sh "<Blender 3.6>" -b --factory-startup -P <full path>/tools/newcar/extra_bentz_cls63s.py -- [out.blend] [views.json picture_folder]
Out: build/new4/bentz_cls63s/body2.blend (+ .json), inside_leftover.blend (belts, mirror, dash pieces for the inside helper).
Pieces: cls63/lib.py (geometry), wrap.py (bumper skins), front.py, rear.py, face.py (grille, nets), lamps.py."""
import bpy, sys, os, json, importlib
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); ROOT = os.path.dirname(os.path.dirname(HERE)); OUT = os.path.join(ROOT, "build", "new4", "bentz_cls63s")
from cls63.lib import *
A = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
bpy.ops.wm.open_mainfile(filepath=os.path.join(OUT, "body.blend")); X0 = .0033       # the model sat 3.3 mm off the middle
G, MAT = {}, {}
for o in [o for o in bpy.data.objects if o.type == "MESH"]:
    me = o.data; me.calc_loop_triangles(); me.calc_normals_split(); n = len(me.loop_triangles); co = np.array([v.co[:] for v in me.vertices]) - [X0, 0, 0]
    f = np.array([t.vertices[:] for t in me.loop_triangles]); l = np.array([t.loops[:] for t in me.loop_triangles]); no = np.array([q.normal[:] for q in me.loops]); uv = np.empty(len(me.loops) * 2); me.uv_layers[0].data.foreach_get("uv", uv)
    name = o.name.split("_p")[0]; G.setdefault(name, []).append([co[f], no[l], uv.reshape(-1, 2)[l]])
G = {k: join(*v) for k, v in G.items()}

def split(name, test):
    """loose pieces of a part for which test(lo, hi, faces) is true go out -> what went"""
    q = G[name]; g = islands(q[0]); u, inv = np.unique(g, return_inverse=True); lo = np.full((len(u), 3), 9.); hi = -lo; n = np.bincount(inv)
    for c in range(3): np.minimum.at(lo, inv, q[0][:, c]); np.maximum.at(hi, inv, q[0][:, c])
    k = np.array([bool(test(a, b, m)) for a, b, m in zip(lo, hi, n)])[inv]; G[name] = [a[~k] for a in q]; return [a[k] for a in q]
def add(name, *q): G[name] = join(*([G[name]] if name in G else []), *q)
def within(lo, hi, b): return (lo >= np.array(b[:3])).all() and (hi <= np.array(b[3:])).all()
def big(lo, hi): return np.maximum(abs(lo), abs(hi))

# --- 1 the inside goes to its own file; badges, wheel bolts, the ordinary car's trim go for good -------------------------------
INSIDE = {}
def inner(lo, hi, n): m = big(lo, hi); return (m[0] < .80 and lo[1] > -.86 and hi[1] < 1.96 and lo[2] > .28 and not (hi[2] < 1.09 and lo[1] > 1.92)) and not (m[0] > .7 and lo[2] > .95 and hi[2] - lo[2] > .1)
for name in [k for k in G if k.startswith(("Body_Trim", "Body_Chrome", "Body_Grille", "Body_Lamp")) and k != "Body_Lamp_Amber"]:
    q = split(name, inner)
    if len(q[0]): INSIDE[name] = q
G["Body_Trim"], _ = G["Body_Trim"], None
bolts = lambda lo, hi, n: min(abs(lo[1] + 1.437), abs(hi[1] + 1.437), abs(lo[1] - 1.437), abs(hi[1] - 1.437)) < .07 and hi[2] < .41 and lo[2] > .26 and big(lo, hi)[0] > .87 and hi[0] - lo[0] < .04
for name in ("Body_Trim", "Body_Chrome"): split(name, bolts)
split("Body_Chrome", lambda lo, hi, n: within(lo, hi, [-.12, -2.36, .50, .12, -2.19, .79]) or within(lo, hi, [-.06, 2.4, .89, .06, 2.52, 1.0]))      # stars: grille, bonnet, boot
split("Body_Trim2", lambda lo, hi, n: within(lo, hi, [-.12, -2.36, .50, .12, -2.19, .79])); split("Body_Trim", lambda lo, hi, n: within(lo, hi, [-.12, -2.36, .60, .12, -2.19, .80]) or within(lo, hi, [-.06, 2.4, .89, .06, 2.52, 1.0]))
split("Body_Chrome", lambda lo, hi, n: hi[1] < -1.9 and hi[2] < .70 and big(lo, hi)[0] < .52 and n < 100)                                      # the three slats
for name in ("Body_Chrome", "Body_Chrome2", "Body_Grille", "Body_Trim", "Body_Lamp", "SeeThrough_Lens"):                                      # everything in the old bumper
    split(name, lambda lo, hi, n: hi[1] < -1.75 and hi[2] < .50 and lo[2] > .19)
split("Body_Grille", lambda lo, hi, n: hi[1] < -1.9); split("Body_Trim", lambda lo, hi, n: hi[1] < -2.1 and big(lo, hi)[0] < .53 and lo[2] > .28)
split("Body_Chrome", lambda lo, hi, n: big(lo, hi)[0] > .89 and lo[2] > .37 and hi[2] < .48 and n < 60)                                        # chrome lines on wings and doors
split("Body_Chrome", lambda lo, hi, n: lo[1] > 1.8 and hi[2] < .60)                                                                            # chrome line on the rear bumper, the old pipes
for name in ("Body_Lamp_Red", "SeeThrough_Lens_Red", "Body_Trim"): split(name, lambda lo, hi, n: lo[1] > 1.8 and hi[2] < .45 and lo[2] > .2)
w = split("Body_Trim", lambda lo, hi, n: lo[1] > -1.1 and hi[1] < -.80 and lo[2] > .90 and hi[2] < 1.0)                                         # wipers: parked for a left-hand drive car
add("Body_Trim", mir(w))

# --- 2 new pieces -------------------------------------------------------------------------------------------------------------
from cls63 import front
kept, new, SK, INFO = front.build([G["Body_Paint"]]); G["Body_Paint"] = join(*kept, new["skin"]); STEP = {"SK": SK, "INFO": INFO}; add("Body_Dark", new["dark"])
for m in ("rear", "face", "lamps"):
    if os.path.exists(os.path.join(HERE, "cls63", m + ".py")): importlib.import_module("cls63." + m).build(G, split, add, STEP)

# black under the bonnet's and the boot lid's shut lines: a strip along each lid's edge, so no light shows through them
def under(box, inn=.012, out=.016, dep=.014):
    q = G["Body_Paint"]; g = islands(q[0]); L = []
    for i in np.unique(g):
        P = q[0][g == i]; lo, hi = P.min((0, 1)), P.max((0, 1))
        if not within(lo, hi, box) or len(P) < 200: continue
        _, ix = np.unique(np.round(P.reshape(-1, 3), 5), axis=0, return_inverse=True); ix = ix.reshape(-1, 3); fn = facen(P); seen = {}
        for t in range(len(P)):
            for j in range(3): a, b = ix[t, j], ix[t, (j + 1) % 3]; seen.setdefault((min(a, b), max(a, b)), []).append((t, j))
        top = P[:, :, 2].mean(1)
        for e in seen.values():
            if len(e) == 1: L.append((P, fn, *e[0]))
    Q = []
    for P, fn, t, j in L:
        a, b, c = P[t, j], P[t, (j + 1) % 3], P[t, (j + 2) % 3]; n = fn[t]
        if n[2] < .25: continue
        w = np.cross(b - a, n); w /= max(np.linalg.norm(w), 1e-9); w = w if (a - c) @ w > 0 else -w; k = -n * dep; Q += [[a - w * inn + k, b - w * inn + k, b + w * out + k], [a - w * inn + k, b + w * out + k, a + w * out + k]]
    if not Q: return
    Q = np.array(Q); f = facen(Q)[:, 2] < 0; Q[f] = Q[f][:, ::-1]; add("Body_JambCover", smooth(Q, 60)); print("shut line strip", len(Q))
under([-.87, -2.26, .66, .87, -.80, 1.02])

# black behind the slit between the front wing's foot and the skirt (light came through there)
q = grid(np.array([[[.845, y, z] for y in np.linspace(-1.03, -.808, 3)] for z in (.245, .345)])); q = q if facen(q)[:, 0].sum() > 0 else q[:, ::-1]; add("Body_JambCover", both(piece(q)))
from cls63.clean import clean
clean(G)

# --- 3 write ------------------------------------------------------------------------------------------------------------------
COL = {"Body_Trim2": (14, 14, 15, .15, 0), "Body_Net": (9, 9, 10, .45, 0), "Body_Dark": (5, 5, 6, .9, 0), "LampFx_Head": (240, 243, 248, .1, 0), "LampFx_Drl": (240, 243, 248, .1, 0), "LampFx_Turn_L": (176, 88, 36, .2, 0), "LampFx_Turn_R": (176, 88, 36, .2, 0),
       "LampFx_Tail": (205, 18, 14, .2, 0), "LampFx_Stop": (200, 16, 12, .2, 0), "SeeThrough_Lens_Red": (196, 22, 18, .08, 0), "Body_JambCover": (5, 5, 6, .9, 0), "LampFx_Reverse": (232, 234, 238, .2, 0), "Body_Pipe": (190, 192, 196, .12, 1)}
def write(path, bag):
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    rep = {}
    for name, (P, N, U) in sorted(bag.items()):
        if not len(P): continue
        parts = [np.arange(len(P))]
        if len(P) > 17500: k = int(np.ceil(len(P) / 17500)); parts = np.array_split(np.argsort(P[:, :, 1].mean(1), kind="stable"), k)
        for i, ch in enumerate(parts):
            nm = name if len(parts) == 1 else "%s_p%d" % (name, i + 1); v, ix = np.unique(np.round(P[ch].reshape(-1, 3), 5), axis=0, return_inverse=True); f = ix.reshape(-1, 3); ok = (f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2]); f = f[ok]
            me = bpy.data.meshes.new(nm); me.from_pydata(v.tolist(), [], f.tolist()); me.polygons.foreach_set("use_smooth", [True] * len(f)); me.uv_layers.new(name="UVMap").data.foreach_set("uv", U[ch][ok].reshape(-1)); me.use_auto_smooth = True; me.normals_split_custom_set(N[ch][ok].reshape(-1, 3).tolist())
            mt = bpy.data.materials.get(name)
            if mt is None or name in COL:
                c = COL.get(name, (40, 40, 42, .5, 0)); mt = mt or bpy.data.materials.new(name); mt.use_nodes = True; b = next(q for q in mt.node_tree.nodes if q.type == "BSDF_PRINCIPLED"); col = [(x / 255) ** 2.2 for x in c[:3]] + [1]; b.inputs["Base Color"].default_value = col; b.inputs["Roughness"].default_value = c[3]; b.inputs["Metallic"].default_value = c[4]; mt.diffuse_color = col; mt.roughness = c[3]; mt.metallic = c[4]
            me.materials.append(mt); o = bpy.data.objects.new(nm, me); bpy.context.scene.collection.objects.link(o); rep[nm] = [len(f), v.min(0).round(3).tolist(), v.max(0).round(3).tolist()]
    bpy.ops.wm.save_as_mainfile(filepath=path); return rep
out = A[0] if A else os.path.join(OUT, "body2.blend")
if len(A) < 2: write(os.path.join(OUT, "inside_leftover.blend"), INSIDE)
rep = write(out, G); lo = np.array([r[1] for r in rep.values()]).min(0); hi = np.array([r[2] for r in rep.values()]).max(0)
json.dump({"id": "bentz_cls63s", "size": (hi - lo).round(3).tolist(), "lo": lo.tolist(), "hi": hi.tolist(), "tris": sum(r[0] for r in rep.values()), "parts": rep}, open(out + ".json", "w"), indent=1); print("DONE", (hi - lo).round(3), sum(r[0] for r in rep.values()), "inside", {k: len(v[0]) for k, v in INSIDE.items()})
if len(A) > 2:
    sys.argv = ["v", "--", out, A[1], A[2]]; exec(open(os.path.join(A[2], "v.py")).read())
