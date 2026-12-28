"""LX 570: the .glb as plain triangles WITH the name of the piece each one belongs to (doors, tailgate, lamps have names there; prep.py joins by
material and loses them). Same place and size as prep.py: metres, front -Y, left +X, ground 0.   python tools/newcar/lx570_read.py
-> build/new4/lexis_lx570/w/raw.npz: P, N (n,3,3), U (n,3,2), m (material no), g (piece no), mats, groups"""
import json, os, struct
import numpy as np
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
J0 = json.load(open(ROOT + "/tools/newcar/jobs/lexis_lx570.json"))
f = open(os.path.join(ROOT, J0["src"]), "rb"); f.read(12)
n = struct.unpack("<I4s", f.read(8))[0]; J = json.loads(f.read(n)); n = struct.unpack("<I4s", f.read(8))[0]; B = f.read(n)
DT = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}; NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def acc(i):
    a = J["accessors"][i]; v = J["bufferViews"][a["bufferView"]]; d = np.dtype(DT[a["componentType"]]); c = NC[a["type"]]; o = v.get("byteOffset", 0) + a.get("byteOffset", 0); s = v.get("byteStride", d.itemsize * c)
    raw = np.frombuffer(B, np.uint8, s * (a["count"] - 1) + d.itemsize * c, o); ix = np.arange(a["count"])[:, None] * s + np.arange(d.itemsize * c)
    return raw[ix].copy().view(d).reshape(a["count"], c)


def mat(x):
    if "matrix" in x: return np.array(x["matrix"], float).reshape(4, 4).T
    M = np.eye(4); q = x.get("rotation", [0, 0, 0, 1]); X, Y, Z, W = q
    M[:3, :3] = np.array([[1 - 2 * (Y * Y + Z * Z), 2 * (X * Y - Z * W), 2 * (X * Z + Y * W)], [2 * (X * Y + Z * W), 1 - 2 * (X * X + Z * Z), 2 * (Y * Z - X * W)], [2 * (X * Z - Y * W), 2 * (Y * Z + X * W), 1 - 2 * (X * X + Y * Y)]]) * np.array(x.get("scale", [1, 1, 1]))
    M[:3, 3] = x.get("translation", [0, 0, 0]); return M


mats = [m["name"] for m in J["materials"]]; groups, out = [], {k: [] for k in "PNUmg"}
UP = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float)


def walk(i, M, path):
    x = J["nodes"][i]; M = M @ mat(x); name = x.get("name", "?")
    if "mesh" in x:
        for p in J["meshes"][x["mesh"]]["primitives"]:
            a = p["attributes"]; t = acc(p["indices"]).reshape(-1).astype(int).reshape(-1, 3); v = acc(a["POSITION"]).astype(float) @ M[:3, :3].T + M[:3, 3]
            if "NORMAL" in a: no = acc(a["NORMAL"]).astype(float) @ np.linalg.inv(M[:3, :3])
            else: v = v[t].reshape(-1, 3); t = np.arange(len(v)).reshape(-1, 3); no = np.repeat(np.cross(v[1::3] - v[::3], v[2::3] - v[::3]), 3, 0); a.pop("TEXCOORD_0", 0)  # no normals: flat
            no /= np.maximum(np.linalg.norm(no, axis=1, keepdims=True), 1e-12)
            u = acc(a["TEXCOORD_0"]).astype(float) if "TEXCOORD_0" in a else np.zeros((len(v), 2)); u = u * [1, -1] + [0, 1]
            if np.linalg.det(M[:3, :3]) < 0: t = t[:, ::-1]
            out["P"].append(v[t] @ UP.T); out["N"].append(no[t] @ UP.T); out["U"].append(u[t]); out["m"].append(np.full(len(t), p["material"])); out["g"].append(np.full(len(t), len(groups)))
        groups.append((path + [name])[-2])
    for c in x.get("children", []): walk(c, M, path + [name])


for r in J["scenes"][J.get("scene", 0)]["nodes"]: walk(r, np.eye(4), [])
P, N, U, m, g = (np.concatenate(out[k]) for k in "PNUmg"); mn, gn = np.array(mats), np.array(groups)
W = np.char.startswith(gn[g], "gum_00"); q = P[W].reshape(-1, 3); mid = (q[:, 1].min() + q[:, 1].max()) / 2
ax = [(k[:, 1].min() + k[:, 1].max()) / 2 for k in (q[q[:, 1] < mid], q[q[:, 1] >= mid])]; s = 2.85 / (ax[1] - ax[0])
b = P[mn[m] == "body_color"].reshape(-1, 3); x0 = (np.percentile(b[:, 0], .5) + np.percentile(b[:, 0], 99.5)) / 2
P = (P - [x0, sum(ax) / 2, q[:, 2].min()]) * s
np.savez(ROOT + "/build/new4/lexis_lx570/w/raw.npz", P=P, N=N, U=U, m=m, g=g, mats=mn, groups=gn)
print(len(P), "triangles, scale", s, "size", np.ptp(P.reshape(-1, 3), axis=0))
