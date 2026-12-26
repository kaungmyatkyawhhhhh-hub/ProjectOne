"""Lake fan palms at the start road (26 Dec 2026, less lag, same look): one trunk mesh instead of 18 see-through bark pieces,
one flower mesh instead of 6 blobs.   python tools/trees/fan_trunk.py   (from Games/CityLegends)

Reference: City Legends/Ref - Kabar Aye Pagoda Rd lakeside strip, fan palms (...).jpg: a thick trunk, wider at the foot, covered all
round by the stumps of old leaves that point up and outward, broken at the end, red-brown to grey.
Writes imports/sync/palm26/fan_trunk.glb, shrub_flowers.glb, fan_trunk_c.png, fan_trunk_n.png and fan_trunk.json (middle of each mesh
over its foot, studs). Put in with tools/yangon/FanPalms26.luau. Sizes are the game's own (palm of scale 0.409, 13.6 studs of trunk).
"""
import json, math, os
import numpy as np, trimesh
from PIL import Image
from scipy.ndimage import gaussian_filter

OUT = 'imports/sync/palm26'
rng = np.random.default_rng(26)
H = 13.9
def rad(y): return 1.02 - 0.34 * (y / H) ** 0.8 + 0.22 * math.exp(-y / 0.7)

# ---- picture: left half = one stump (v up), right half = the bark between them
N = 512
def fibres(w, h, sx, sy, k): 
    a = gaussian_filter(rng.standard_normal((h, w)), (sy, sx), mode='wrap'); return a / a.std() * k
yy, xx = np.mgrid[0:N, 0:N // 2]; v = 1 - yy / (N - 1); u = xx / (N // 2 - 1)
f = fibres(N // 2, N, 1.1, 26, .10) + fibres(N // 2, N, 3.5, 60, .10) + fibres(N // 2, N, 22, 40, .10) + fibres(N // 2, N, .8, .8, .03)
edge = np.clip(np.minimum(u, 1 - u) / .16, 0, 1)
light = (0.42 + 0.62 * np.clip(v / .55, 0, 1) ** 1.1) * (0.74 + .26 * edge) * (1 + f)       # dark where the stump below covers it
base = np.array([112, 86, 66.]) * (1 - v[..., None] ** 2) + np.array([146, 122, 98.]) * v[..., None] ** 2
tip = np.clip((v - .90) / .05, 0, 1)[..., None]                                             # the broken pale end
boot = base * light[..., None] * (1 - tip) + np.array([168, 146, 116.]) * (1 + 1.4 * f[..., None]) * tip * .92
f2 = fibres(N // 2, N, 1.4, 14, .13) + fibres(N // 2, N, 10, 10, .12)
bark = np.array([70, 55, 44.]) * (1 + f2[..., None])
col = np.concatenate([boot, bark], 1).clip(0, 255).astype(np.uint8)
hgt = np.concatenate([f + .25 * edge, f2 * .8], 1); hgt = gaussian_filter(hgt, .7)
gy, gx = np.gradient(hgt); n = np.dstack([-gx * 5, gy * 5, np.ones_like(gx)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
Image.fromarray(col).save(OUT + '/fan_trunk_c.png'); Image.fromarray(((n * .5 + .5) * 255).astype(np.uint8)).save(OUT + '/fan_trunk_n.png')

# ---- trunk
V, UV, F = [], [], []
def quad(ps, uvs):
    i = len(V); V.extend(ps); UV.extend(uvs)
    F.extend([(i, i + 1, i + 2), (i, i + 2, i + 3)] if len(ps) == 4 else [(i, i + 1, i + 2)])
def ring(a, y, r): return (r * math.cos(a), y, r * math.sin(a))
S, ys = 9, [0, .5, 3.4, 7, 10.5, H]
for j in range(len(ys) - 1):
    for s in range(S):
        a, b = 2 * math.pi * s / S, 2 * math.pi * (s + 1) / S
        y0, y1 = ys[j], ys[j + 1]; u0, u1 = .52 + .46 * s / S, .52 + .46 * (s + 1) / S
        quad([ring(b, y0, rad(y0)), ring(a, y0, rad(y0)), ring(a, y1, rad(y1)), ring(b, y1, rad(y1))], [(u1, y0 / 4), (u0, y0 / 4), (u0, y1 / 4), (u1, y1 / 4)])
rows, per = 13, 5                                    # five round the trunk, every row turned half a stump
for j in range(rows):
    y = .55 + (H - 1.7) * j / (rows - 1)
    for s in range(per):
        a = 2 * math.pi * (s + .5 * (j % 2)) / per + j * .09 + rng.normal(0, .07); yb = y + rng.normal(0, .09)
        L = 1.30 * rng.uniform(.88, 1.18) * (1 - .12 * j / rows); out = rng.uniform(.30, .52) * (1 - .15 * j / rows); w = .64 * rng.uniform(.9, 1.1)
        r0, r1 = rad(yb), rad(yb + L)
        tw = w * rng.uniform(.62, .80); cut = rng.uniform(-.16, .16); sk = rng.normal(0, .06)
        bl, br, bm = ring(a - w, yb, r0 * .99), ring(a + w, yb, r0 * .99), ring(a, yb - .10, r0 + .05)
        tl, tr, tm = ring(a - tw + sk, yb + L - cut, r1 + out * .62), ring(a + tw + sk, yb + L + cut, r1 + out * .62), ring(a + sk, yb + L + .10, r1 + out)
        il, ir = ring(a - tw * .9 + sk, yb + L * .86, r1 * .97), ring(a + tw * .9 + sk, yb + L * .86, r1 * .97)
        k = lambda p, q: (.01 + .47 * p, q)
        quad([bm, bl, tl, tm], [k(.5, .02), k(0, .02), k(0, .97), k(.5, .97)]); quad([br, bm, tm, tr], [k(1, .02), k(.5, .02), k(.5, .97), k(1, .97)])
        quad([tm, tl, il, ir], [k(.5, .97), k(.05, .97), k(.1, .80), k(.9, .80)]); quad([tr, tm, ir], [k(.95, .97), k(.5, .97), k(.9, .80)])
        quad([bl, il, tl], [k(0, .05), k(.03, .7), k(.0, .95)]); quad([br, tr, ir], [k(1, .05), k(1, .95), k(.97, .7)])
def save(name, V, F, uv=None, colr=None):
    V, F = np.array(V, float), np.array(F)
    lo, hi = V.min(0), V.max(0); mid = (lo + hi) / 2
    if uv is not None:
        im = Image.open(OUT + '/fan_trunk_c.png')
        vis = trimesh.visual.TextureVisuals(uv=np.array(uv), material=trimesh.visual.material.PBRMaterial(name=name, baseColorTexture=im, metallicFactor=0, roughnessFactor=1))
    else: vis = trimesh.visual.ColorVisuals(vertex_colors=np.array(colr, np.uint8))
    m = trimesh.Trimesh(V - mid, F, process=False, visual=vis); m.vertex_normals
    sc = trimesh.Scene(); sc.add_geometry(m, node_name=name, geom_name=name); sc.export(OUT + '/' + name + '.glb')
    print(name, 'triangles', len(F), 'size', (hi - lo).round(2), 'middle', mid.round(3)); return dict(mid=mid.round(4).tolist(), size=(hi - lo).round(4).tolist(), tris=len(F))
R = {'fan_trunk': save('fan_trunk', V, F, uv=UV)}

# ---- the six flower heads of a shrub (places measured from the shrubs that stand there, scale 0.939 taken out)
V, F, C = [], [], []
spots = np.array([(-1.31, 1.69, -1.45), (2.35, 1.68, .43), (1.05, 1.59, -1.76), (-.67, 1.96, 2.23), (-2.03, 1.84, .86), (-.04, 2.15, .18)]) / .9389
spots[5][1] += .35
for c in spots:
    for q in range(13):
        d = rng.normal(0, 1, 3); d[1] = abs(d[1]) * .8; d /= np.linalg.norm(d); p = c + d * np.array([.62, .42, .62]) * rng.uniform(.55, 1)
        t = np.cross(d, rng.normal(0, 1, 3)); t /= np.linalg.norm(t); b = np.cross(d, t); s = rng.uniform(.17, .27)
        i = len(V); shade = rng.uniform(.72, 1.08) * (.72 + .28 * (d[1]))
        pet = np.array([214, 58, 128.]) * shade + np.array([20, 26, 18]) * rng.random()
        for k in range(3):
            th = 2 * math.pi * k / 3 + .3; V.append(p + (t * math.cos(th) + b * math.sin(th)) * s + d * .10); C.append([*pet.clip(0, 255), 255])
        V.append(p - d * .04); C.append([*(pet * .55).clip(0, 255), 255])
        F += [(i, i + 1, i + 2), (i + 1, i, i + 3), (i + 2, i + 1, i + 3), (i, i + 2, i + 3)]
R['shrub_flowers'] = save('shrub_flowers', V, F, colr=C)
json.dump(R, open(OUT + '/fan_trunk.json', 'w'), indent=1)
