# One light plate for phones (26 Dec 2026, rebuilt 28 Dec). NOT in the game, not uploaded: needs the owner's yes.
# Same outline, thickness, rings and planar UVs as free_mesh.py's bumpers, so every size keeps its own print and colour.
# The rings stay moulded (24 sides at the hub, 48 at the rim, like the skill's plate rule); only the letters are in the print, not in the shape.
# 28 Dec: turned to the way Blender exports today's plates (the print sat a quarter turn off), rim 24 -> 48 sides (corners showed), soft shade in the grooves.
#   python make_light.py   -> GymArcPlateLight.glb   (diameter 1, axis X, +X = the face)
import math, struct, json, os
RATIO = 0.175 * 1.5 / 2.7
# (x as share of the thickness, radius, sides, shade): bore, insert, face, step, band, rim chamfer
PROF = [(0.50, 0.056, 24, .80), (0.50, 0.182, 24, 1.0), (0.365, 0.204, 24, 1.0), (0.36, 0.398, 48, 1.0), (0.49, 0.426, 48, 1.0), (0.50, 0.476, 48, 1.0), (0.42, 0.5, 48, 1.0)]
# (28 Dec: today's plates are drawn at full brightness everywhere; .74-.80 on the face made this one 20-40% darker.
#  Soft shade only at the foot of the two narrow steps. plate_bright.py must PASS.)
FOOT = {0.204: .82, 0.398: .82}
pos, nor, uv, col, idx = [], [], [], [], []
def ring(x, r, n, sh, m, front, rim):
    out = []
    for i in range(n + 1):
        a = 2 * math.pi * i / n
        y, z = r * math.cos(a), r * math.sin(a)
        ny, nz = m[1] * math.cos(a), m[1] * math.sin(a)
        pos.append((x * RATIO, z, -y)); nor.append((m[0], nz, -ny)); col.append((sh, sh, sh, 1.0))
        u, v = (0.994, 0.5) if rim else ((0.5 + y) if front else (0.5 - y), 0.5 + z)
        uv.append((u, 1 - v)); out.append(len(pos) - 1)
    return out
def band(p, q, front, rim=False):
    if not rim and abs(p[0] - q[0]) > .05:   # a step wall: darker where it meets the face
        foot = lambda e, o: (e[0], e[1], e[2], FOOT[e[1]]) if e[1] in FOOT and abs(e[0]) < abs(o[0]) else e
        p, q = foot(p, q), foot(q, p)
    dx, dr = (q[0] - p[0]) * RATIO, q[1] - p[1]
    m = (dr, -dx); L = math.hypot(*m); m = (m[0] / L, m[1] / L)
    if (m[1] < 0) if rim else (m[0] < 0) if front else (m[0] > 0): m = (-m[0], -m[1])
    A, B = ring(*p, m, front, rim), ring(*q, m, front, rim)
    n, k = len(A) - 1, len(B) - 1; i = j = 0; T = []
    while i < n or j < k:
        if j >= k or (i < n and (i + 1) / n <= (j + 1) / k): T.append((A[i], B[j], A[i + 1])); i += 1
        else: T.append((A[i], B[j], B[j + 1])); j += 1
    for t in T:
        a, b, c = (pos[h] for h in t)
        u = [b[h] - a[h] for h in range(3)]; w = [c[h] - a[h] for h in range(3)]
        f = (u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0])
        idx.extend(t if sum(f[h] * nor[t[0]][h] for h in range(3)) > 0 else (t[0], t[2], t[1]))
for side in (1, -1):
    pr = [(x * side, r, n, s) for x, r, n, s in PROF]
    for p, q in zip(pr, pr[1:]): band(p, q, side > 0)
x, r, n, s = PROF[-1]
band((x, r, n, s), (-x, r, n, s), True, rim=True)
def pad(b, c=b"\0"): return b + c * (-len(b) % 4)
P = b"".join(struct.pack("<3f", *p) for p in pos); N = b"".join(struct.pack("<3f", *p) for p in nor)
U = b"".join(struct.pack("<2f", *p) for p in uv); C = b"".join(struct.pack("<4f", *p) for p in col); I = pad(struct.pack("<%dH" % len(idx), *idx))
parts = [P, N, U, C, I]; buf = b"".join(parts); off = [sum(map(len, parts[:i])) for i in range(5)]
mn = [min(p[k] for p in pos) for k in range(3)]; mx = [max(p[k] for p in pos) for k in range(3)]
acc = lambda v, t, c, ty, **k: dict(bufferView=v, componentType=t, count=c, type=ty, **k)
g = {"asset": {"version": "2.0", "generator": "make_light.py"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0, "name": "GymArcPlateLight"}],
     "materials": [{"name": "Plate", "pbrMetallicRoughness": {"baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0}}],
     "meshes": [{"name": "GymArcPlateLight", "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2, "COLOR_0": 3}, "indices": 4, "material": 0}]}],
     "buffers": [{"byteLength": len(buf)}],
     "bufferViews": [{"buffer": 0, "byteOffset": o, "byteLength": len(b), "target": 34963 if i == 4 else 34962} for i, (o, b) in enumerate(zip(off, parts))],
     "accessors": [acc(0, 5126, len(pos), "VEC3", min=mn, max=mx), acc(1, 5126, len(pos), "VEC3"), acc(2, 5126, len(pos), "VEC2"), acc(3, 5126, len(pos), "VEC4"), acc(4, 5123, len(idx), "SCALAR")]}
J = pad(json.dumps(g).encode(), b" ")
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "GymArcPlateLight.glb")
open(out, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(J) + len(buf)) + struct.pack("<I4s", len(J), b"JSON") + J + struct.pack("<I4s", len(buf), b"BIN\0") + buf)
print("tris", len(idx) // 3, "verts", len(pos), "min", mn, "max", mx)
