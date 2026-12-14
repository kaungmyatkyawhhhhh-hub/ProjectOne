# Visual hull of one sheet figure: front silhouette x side silhouette -> marching cubes -> OBJ (studs, z up, -y = front),
# plus per-vertex relief from the front/back sheet shading (high-pass luminance) saved as .npy.
# Usage (from the BodyMid folder): python hull/make_hull.py <fig 1-6>
import sys, numpy as np
from PIL import Image
from scipy import ndimage
from skimage import measure

S = 'sheets/'
FIG = int(sys.argv[1]) if len(sys.argv) > 1 else 6
H_STUDS = {1: 5.24, 2: 6.2, 3: 7.2, 4: 8.2, 5: 9.4, 6: 10.6}[FIG]
NZ = 260


def load(fn):
    a = np.asarray(Image.open(S + fn).convert('RGB')).astype(float)
    m = np.sqrt(((a - [255, 0, 255]) ** 2).sum(-1)) > 110
    return a, ndimage.binary_opening(m, iterations=1)


def comps(m):
    lab, n = ndimage.label(m)
    objs = [s for s in ndimage.find_objects(lab) if (s[0].stop - s[0].start) > 150]
    return sorted(objs, key=lambda s: s[1].start)


def crop(m, a, box):
    mm = np.zeros_like(m); mm[box] = m[box]
    lab, n = ndimage.label(mm)
    sz = ndimage.sum(mm, lab, range(1, n + 1)); main = lab == (1 + np.argmax(sz))
    near = ndimage.binary_dilation(main, iterations=8)
    keep = np.unique(lab[near & mm]); out = np.isin(lab, keep[keep > 0])
    ys, xs = np.where(out)
    return out[ys.min():ys.max() + 1, xs.min():xs.max() + 1], a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


fa, fm = load('gymarc_body_front_v1.png'); sa, sm = load('gymarc_body_side_v1.png'); ba, bm = load('gymarc_body_back_v1.png')
split = {5: slice(818, 1118), 6: slice(1118, 1536)}  # figs 5 and 6 touch on the front/back sheets
fbox = (slice(0, 1024), split[FIG]) if FIG in split else comps(fm)[FIG - 1]
bbox = (slice(0, 1024), split[FIG]) if FIG in split else comps(bm)[FIG - 1]
F, FA = crop(fm, fa, fbox)
SD, _ = crop(sm, sa, comps(sm)[FIG - 1])
B, BA = crop(bm, ba, bbox)


def rs(m, nz):
    h, w = m.shape
    return np.asarray(Image.fromarray(m.astype(np.uint8) * 255).resize((max(2, round(w * nz / h)), nz), Image.BILINEAR)) > 127


Fz, Sz = rs(F, NZ), rs(SD, NZ)
nx, ny = Fz.shape[1], Sz.shape[1]
# rounded cross-sections: per image row, every front-mask run (torso / arm / leg) becomes a superellipse in x-y whose
# depth comes from the side silhouette (the run's own depth for limbs: never deeper than ~1.15x its width)
vol = np.zeros((nx, ny, NZ), bool)
yy = np.arange(ny)[None, :]
for zr in range(NZ):
    srow = np.where(Sz[zr])[0]
    if not len(srow): continue
    y0, y1 = srow[0], srow[-1]
    xs = np.where(Fz[zr])[0]
    if not len(xs): continue
    br = np.where(np.diff(xs) > 1)[0]; starts = np.r_[xs[0], xs[br + 1]]; ends = np.r_[xs[br], xs[-1]]
    widest = max(e - s for s, e in zip(starts, ends))
    for s0, e0 in zip(starts, ends):
        w = e0 - s0 + 1; cx = (s0 + e0) / 2
        main = (w == widest + 1) or len(starts) == 1
        d = (y1 - y0 + 1) if main else min(y1 - y0 + 1, 1.15 * w)
        cy = (y0 + y1) / 2 if main else (y0 + y1) / 2 + 0.0
        xr = (np.arange(s0, e0 + 1)[:, None] - cx) / (w / 2 + 0.5)
        yr = (yy - cy) / (d / 2 + 0.5)
        vol[s0:e0 + 1, :, zr] |= (np.abs(xr) ** 2.4 + np.abs(yr) ** 2.4) <= 1
vol = ndimage.gaussian_filter(np.pad(vol, 4).astype(np.float32), (1.8, 1.8, 3.2))
verts, faces, normals, _ = measure.marching_cubes(vol, 0.5)
verts -= 4


def highpass(A, m):
    L = A.mean(-1) / 255.0
    Lf = np.where(m, L, L[m].mean())
    return np.clip(ndimage.gaussian_filter(Lf, 2.2) - ndimage.gaussian_filter(Lf, 12), -0.25, 0.25)


FL, BL = highpass(FA, F), highpass(BA, B)


def sample(img, u, v):
    h, w = img.shape
    return img[np.clip((v * (h - 1)).astype(int), 0, h - 1), np.clip((u * (w - 1)).astype(int), 0, w - 1)]


u = verts[:, 0] / (nx - 1); v = verts[:, 2] / (NZ - 1)
# marching_cubes normals point toward lower values (outward of the 0.5 surface flipped); orient: +y index = front
n_front = np.clip(-normals[:, 1], 0, 1) if normals[:, 1].mean() == 0 else None
# side sheet faces right, so image x grows toward the FRONT; outward normal along +y index = front-facing
ny_out = normals[:, 1]  # skimage gradient points inward for a filled volume
front_w = np.clip(ny_out, 0, 1); back_w = np.clip(-ny_out, 0, 1)
rel = front_w * sample(FL, u, v) + back_w * sample(BL, 1 - u, v)

k = H_STUDS / NZ
X = (verts[:, 0] - (nx - 1) / 2) * k
Y = -(verts[:, 1] - (ny - 1) / 2) * k  # Blender -y = front
Z = (NZ - 1 - verts[:, 2]) * k
np.save(f'hull/fig{FIG}_rel.npy', rel.astype(np.float32))
with open(f'hull/fig{FIG}.obj', 'w') as f:
    f.write(''.join(f'v {x:.4f} {y:.4f} {z:.4f}\n' for x, y, z in zip(X, Y, Z)))
    f.write(''.join(f'f {a} {c} {b}\n' for a, b, c in faces + 1))
print('fig', FIG, 'grid', nx, ny, NZ, 'verts', len(verts), 'faces', len(faces), 'rel range', rel.min(), rel.max())
