"""Does daylight show through the bark at the seam of a limb?  python tools/trees/seam.py [file.glb]
Reads the bark UVs of the near trees out of the glb and looks up the alpha of tree_atlas.png there at every mip level (box
filter, bilinear, wrap: what the graphics card does from far away). Below 0.95 at mip 0-5 = FAIL (24 Dec: dots of daylight). Level 5 = a 400 px high phone picture at 200 studs."""
import json, struct, sys, os
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); IMP = os.path.join(HERE, "..", "..", "imports", "trees")
glb = sys.argv[1] if len(sys.argv) > 1 else os.path.join(IMP, "broadleaf.glb")
b = open(glb, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); d = b[28 + n:]
def acc(i):
    a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; k = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
    t = {5126: "<f4", 5123: "<u2", 5125: "<u4", 5121: "u1"}[a["componentType"]]
    return np.frombuffer(d, t, a["count"] * k, v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, k)
top = json.load(open(os.path.join(IMP, "tree_atlas.json")))["bark"][1]
a = np.asarray(Image.open(os.path.join(IMP, "tree_atlas.png")).convert("RGBA"))[:, :, 3] / 255.0
uv = np.vstack([acc(p["attributes"]["TEXCOORD_0"]) for m in j["meshes"] if not m["name"].endswith("_Far") for p in m["primitives"]])
v = uv[uv[:, 1] >= top - 1e-4, 1]; edges = (v.min(), v.max()); ok = True
print("bark rows used %.1f to %.1f of 1024" % (edges[0] * 1024, edges[1] * 1024))
for mip in range(7):
    h = a.shape[0]; res = []
    for e in edges:
        y = e * h - 0.5; y0 = int(np.floor(y)); f = y - y0
        res.append(float((a[y0 % h] * (1 - f) + a[(y0 + 1) % h] * f).min()))
    bad = mip <= 5 and min(res) < 0.95; ok &= not bad
    print("mip %d: least alpha at the seam %.2f / %.2f %s" % (mip, *res, "FAIL" if bad else ""))
    a = (a[0::2, 0::2] + a[1::2, 0::2] + a[0::2, 1::2] + a[1::2, 1::2]) / 4
print("PASS" if ok else "FAIL")
