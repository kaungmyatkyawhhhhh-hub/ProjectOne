"""umbrella.py (26 Dec 2026): the umbrella Yangon's street people carry in sun and rain. One mesh, white cloth (the part's
Color tints it), dark stick by vertex colour. Studs, y up, y = 0 at the handle's end."""
import math, numpy as np, trimesh
R, TOP, DROP, H, N = 1.95, 3.55, 0.62, 3.55, 8
V, F, C = [], [], []
def v(x, y, z, c): V.append((x, y, z)); C.append((c, c, c, 255)); return len(V) - 1
def ring(r, y, k): # each cloth panel has its own corners, so the ribs stay crisp
    return [(r * math.sin(2 * math.pi * i / N), y, r * math.cos(2 * math.pi * i / N)) for i in range(N + 1)]
rows = [(0.0, TOP), (R * .52, TOP - DROP * .22), (R * .86, TOP - DROP * .62), (R, TOP - DROP)]
def cloth(off, shade, flip):
    for i in range(N):
        tone = shade * (1.0 if i % 2 else .93)
        for (r0, y0), (r1, y1) in zip(rows, rows[1:]):
            a, b = ring(r0, y0 - off, 0), ring(r1, y1 - off, 0)
            q = [a[i], b[i], b[i + 1], a[i + 1]]
            ids = [v(*p, int(255 * tone)) for p in (q if r0 else q[:3])]
            tri = [(0, 1, 2)] + ([(0, 2, 3)] if r0 else [])
            for t in tri: F.append([ids[j] for j in (t[::-1] if flip else t)])
cloth(0, 1.0, False); cloth(.05, .55, True)
def stick(r, y0, y1, c):
    p = [(r, 0), (0, r), (-r, 0), (0, -r)]
    for i in range(4):
        (x0, z0), (x1, z1) = p[i], p[(i + 1) % 4]
        a, b, d, e = v(x0, y0, z0, c), v(x1, y0, z1, c), v(x1, y1, z1, c), v(x0, y1, z0, c)
        F.extend(([a, d, b], [a, e, d]))
    a = [v(x, y0, z, c) for x, z in p]; F.extend(([a[0], a[1], a[2]], [a[0], a[2], a[3]]))
stick(.045, .3, TOP - .08, 70); stick(.085, 0, .5, 38); stick(.05, TOP - .02, TOP + .2, 60)
V = np.array(V); F = np.array(F)
m = trimesh.Trimesh(V, F, vertex_colors=np.array(C, np.uint8), process=False)
m.export("imports/sync/umbrella/umbrella.glb")
n = m.face_normals; c = m.triangles_center
print(len(F), "triangles", m.bounds.tolist(), "outer up", (n[:N * 5][:, 1] > 0).all())
