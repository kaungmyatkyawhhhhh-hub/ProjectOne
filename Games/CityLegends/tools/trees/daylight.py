"""Daylight through the limbs from far away:  python tools/trees/daylight.py [file.glb ...]
Draws the trunk and limbs of every near tree at 60, 120 and 200 studs, 8 sides, on a 400 and an 810 px high picture (70 degree
view), with the blurred levels of tree_atlas.png a graphics card would use there (trilinear, one level per triangle). Counts
the pixels inside a limb that let more than 5 % of the background through. PASS = at most 1 in 1,000 with 4x angle filtering;
the count without any filtering is printed too: faces seen almost edge-on stay a little open there, the leaf picture's own blur."""
import json, math, os, struct, sys
import numpy as np
from PIL import Image
IMP = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "imports", "trees")
a = np.asarray(Image.open(os.path.join(IMP, "tree_atlas.png")).convert("RGBA"))[:, :, 3] / 255.0
MIPS = [a]
while MIPS[-1].shape[0] > 1:
    a = MIPS[-1]; MIPS.append((a[0::2, 0::2] + a[1::2, 0::2] + a[0::2, 1::2] + a[1::2, 1::2]) / 4)
TOP = json.load(open(os.path.join(IMP, "tree_atlas.json")))["bark"][1]


def meshes(path):
    b = open(path, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); d = b[28 + n:]

    def acc(i):
        q = j["accessors"][i]; v = j["bufferViews"][q["bufferView"]]; k = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[q["type"]]
        t = {5126: "<f4", 5123: "<u2", 5125: "<u4"}[q["componentType"]]
        return np.frombuffer(d, t, q["count"] * k, v.get("byteOffset", 0) + q.get("byteOffset", 0)).reshape(-1, k)
    for m in j["meshes"]:
        if not m["name"].endswith("_Far"):
            p = m["primitives"][0]; uv = acc(p["attributes"]["TEXCOORD_0"]); f = acc(p["indices"]).reshape(-1, 3)
            yield m["name"], acc(p["attributes"]["POSITION"]) * 3.0, uv, f[(uv[f][:, :, 1] >= TOP - 1e-4).all(1)]


def bil(level, u, v):
    m = MIPS[min(level, len(MIPS) - 1)]; h = m.shape[0]; x, y = u * h - 0.5, v * h - 0.5
    x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int); fx, fy = x - x0, y - y0
    g = lambda p, q: m[q % h, p % h]
    return (g(x0, y0) * (1 - fx) + g(x0 + 1, y0) * fx) * (1 - fy) + (g(x0, y0 + 1) * (1 - fx) + g(x0 + 1, y0 + 1) * fx) * fy


def view(pos, uv, tri, dist, az, hpx, aniso=1):
    k = hpx / 2 / math.tan(math.radians(35)); c, s = math.cos(az), math.sin(az)
    x, z, y = pos[:, 0] * c + pos[:, 2] * s, dist - (-pos[:, 0] * s + pos[:, 2] * c), pos[:, 1] - 6.0
    S = np.stack([x / z * k, -y / z * k], 1); w = int(40 / dist * k) + 4; S = S + w
    depth = np.full((2 * w, 2 * w), 1e9); alpha = np.ones((2 * w, 2 * w))
    for t in tri:
        p, q = S[t], uv[t]; e1, e2 = p[1] - p[0], p[2] - p[0]; det = e1[0] * e2[1] - e1[1] * e2[0]
        if det >= -1e-9:                                          # seen from behind: not drawn (y runs down in the picture)
            continue
        J = np.linalg.inv(np.stack([e1, e2], 1)); G = np.stack([q[1] - q[0], q[2] - q[0]], 1) @ J * 1024
        sv = np.linalg.svd(G, compute_uv=False)                     # longest and shortest side of one pixel on the picture
        lod = max(0.0, math.log2(max(sv[0] / aniso, sv[1], 1e-6)))
        lo, hi = np.maximum(np.floor(p.min(0)).astype(int), 0), np.minimum(np.ceil(p.max(0)).astype(int) + 1, 2 * w)
        if (hi <= lo).any():
            continue
        X, Y = np.meshgrid(np.arange(lo[0], hi[0]) + 0.5, np.arange(lo[1], hi[1]) + 0.5)
        r = np.stack([X - p[0][0], Y - p[0][1]]); b1 = J[0, 0] * r[0] + J[0, 1] * r[1]; b2 = J[1, 0] * r[0] + J[1, 1] * r[1]
        zz = z[t[0]] + b1 * (z[t[1]] - z[t[0]]) + b2 * (z[t[2]] - z[t[0]])
        sl = (slice(lo[1], hi[1]), slice(lo[0], hi[0])); inn = (b1 >= 0) & (b2 >= 0) & (b1 + b2 <= 1) & (zz < depth[sl])
        if inn.any():
            u = q[0][0] + b1 * (q[1][0] - q[0][0]) + b2 * (q[2][0] - q[0][0]); v = q[0][1] + b1 * (q[1][1] - q[0][1]) + b2 * (q[2][1] - q[0][1])
            l0 = int(lod); al = bil(l0, u, v) * (1 - lod + l0) + bil(l0 + 1, u, v) * (lod - l0)
            depth[sl] = np.where(inn, zz, depth[sl]); alpha[sl] = np.where(inn, al, alpha[sl])
    hit = depth < 1e8
    ins = hit.copy()                                              # inside a limb: bark on all four sides too (the outline is blurred anyway)
    ins[1:-1, 1:-1] &= hit[:-2, 1:-1] & hit[2:, 1:-1] & hit[1:-1, :-2] & hit[1:-1, 2:]
    return int(ins.sum()), int((ins & (alpha < 0.95)).sum()), float(alpha[ins].min()) if ins.any() else 1.0, int((hit & (alpha < 0.95)).sum())


if __name__ == "__main__":
    for path in sys.argv[1:] or [os.path.join(IMP, "broadleaf.glb")]:
        ok = True; M = list(meshes(path)); print(path)
        for d in (60, 120, 200):
            for hpx in (400, 810):
                t = []
                for an in (4, 1):                                     # 4x angle filtering, and none at all (the worst case)
                    R = [view(p, uv, f, d, i * math.pi / 4, hpx, an) for _, p, uv, f in M for i in range(8)]
                    t += [sum(r[0] for r in R), sum(r[1] for r in R)]
                ok &= t[1] <= t[0] / 1000
                print("  %3d studs, %d px: %6d pixels inside a limb; open: %4d (4x filter), %4d (no filter)" % (d, hpx, t[0], t[1], t[3]))
        print("  PASS" if ok else "  FAIL")
