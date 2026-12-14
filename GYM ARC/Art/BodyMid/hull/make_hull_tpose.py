# Giant from the T-pose sheet (front | side | back, same scale + ground line):
# body = per-row rounded sections (front width x side depth), arms = round sections (front height x same depth),
# relief = band-passed sheet shading on front, back AND both sides. Writes hull/tpose.obj + tpose_rel.npy (Blender units = studs).
import numpy as np
from PIL import Image
from scipy import ndimage
from skimage import measure

A = np.asarray(Image.open('sheets/gymarc_giant_tpose_v1.png').convert('RGB')).astype(float)
A = A[::2, ::2]                                   # half res: ~265 rows tall figure
M = np.sqrt(((A - [255, 0, 255]) ** 2).sum(-1)) > 110
M = ndimage.binary_opening(M, iterations=1)
cols = M.any(0); runs = []; c = 0
while c < len(cols):
    if cols[c]:
        s = c
        while c < len(cols) and cols[c]: c += 1
        runs.append((s, c)); c += 1
    else: c += 1
runs = [r for r in runs if r[1] - r[0] > 40]
assert len(runs) == 3, runs
(f0, f1), (s0, s1), (b0, b1) = runs
F, S, B = M[:, f0:f1], M[:, s0:s1], M[:, b0:b1]
FA, SA, BA = A[:, f0:f1], A[:, s0:s1], A[:, b0:b1]
rows = np.where(M.any(1))[0]; top, bot = rows.min(), rows.max()
nz = bot - top + 1; nx = F.shape[1]; ny = S.shape[1]
F, S, B, FA, SA, BA = [x[top:bot + 1] for x in (F, S, B, FA, SA, BA)]
print('front', nx, 'side', ny, 'rows', nz)

# arm columns = columns whose upper-body mask height is short (arm thickness), body columns are tall
colh = F[: int(nz * 0.55)].sum(0)
cx = nx / 2
body_half = max(abs(x - cx) for x in range(nx) if colh[x] > 0.42 * nz * 0.55 * 0.9) + 1
body = np.abs(np.arange(nx) - cx) <= body_half
print('body half-width px', body_half)

vol = np.zeros((nx, ny, nz), bool)
yy = np.arange(ny)[None, :]
for z in range(nz):
    sr = np.where(S[z])[0]
    if not len(sr): continue
    y0, y1 = sr[0], sr[-1]
    xs = np.where(F[z] & body)[0]
    if not len(xs): continue
    br = np.where(np.diff(xs) > 1)[0]; st = np.r_[xs[0], xs[br + 1]]; en = np.r_[xs[br], xs[-1]]
    for a, b in zip(st, en):
        w = b - a + 1; d = y1 - y0 + 1
        if len(st) > 1: d = min(d, 1.25 * w)       # legs: one leg's depth
        xr = (np.arange(a, b + 1)[:, None] - (a + b) / 2) / (w / 2 + .5)
        yr = (yy - (y0 + y1) / 2) / (d / 2 + .5)
        vol[a:b + 1, :, z] |= (np.abs(xr) ** 2.2 + np.abs(yr) ** 2.2) <= 1
# arms: per column outside the body, a round (y,z) section centred on the shoulder's depth centre
zr = np.arange(nz)[None, :]
for x in np.where(~body)[0]:
    zs = np.where(F[:, x])[0]
    if not len(zs): continue
    za, zb = zs[0], zs[-1]; h = zb - za + 1; zc = (za + zb) / 2
    sr = np.where(S[int(zc)])[0]; yc = (sr[0] + sr[-1]) / 2 if len(sr) else ny / 2
    yr = (np.arange(ny)[:, None] - yc) / (h / 2 * 1.02 + .5)
    zrr = (zr - zc) / (h / 2 + .5)
    vol[x] |= (np.abs(yr) ** 2.2 + np.abs(zrr) ** 2.2) <= 1
vol = ndimage.gaussian_filter(np.pad(vol, 4).astype(np.float32), 1.4)
verts, faces, normals, _ = measure.marching_cubes(vol, 0.5)
verts -= 4


def bandpass(I, m):
    L = I.mean(-1) / 255.0
    L = np.where(m, L, L[m].mean())
    return np.clip(ndimage.gaussian_filter(L, 1.7) - ndimage.gaussian_filter(L, 9), -0.2, 0.2)


FL, SL, BL = bandpass(FA, F), bandpass(SA, S), bandpass(BA, B)


def samp(I, u, v):
    h, w = I.shape
    return I[np.clip(np.round(v).astype(int), 0, h - 1), np.clip(np.round(u).astype(int), 0, w - 1)]


X, Y, Z = verts[:, 0], verts[:, 1], verts[:, 2]
n = normals                                   # orientation as in make_hull.py: +y index = front
wf = np.clip(n[:, 1], 0, 1) ** 2; wb = np.clip(-n[:, 1], 0, 1) ** 2; ws = n[:, 0] ** 2
wsum = wf + wb + ws + 1e-6
rel = (wf * samp(FL, X, Z) + wb * samp(BL, nx - 1 - X, Z) + ws * samp(SL, Y, Z)) / wsum
armv = ~body[np.clip(np.round(X).astype(int), 0, nx - 1)]
rel[armv & (ws > wf + wb)] *= 0.0             # side sheet has no arm profile: no side relief on arms

H = 10.6; k = H / nz
OX = (X - cx) * k; OY = -(Y - (ny - 1) / 2) * k; OZ = (nz - 1 - Z) * k
np.save('hull/tpose_rel.npy', (rel * k * 9).astype(np.float32))   # relief in studs
with open('hull/tpose.obj', 'w') as f:
    f.write(''.join(f'v {a:.4f} {b:.4f} {c:.4f}\n' for a, b, c in zip(OX, OY, OZ)))
    f.write(''.join(f'f {a} {c} {b}\n' for a, b, c in faces + 1))
print('verts', len(verts), 'faces', len(faces), 'rel studs', float(rel.min() * k * 9), float(rel.max() * k * 9))
