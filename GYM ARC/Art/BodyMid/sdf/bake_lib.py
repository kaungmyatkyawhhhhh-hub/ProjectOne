import numpy as np, os
from scipy import ndimage
T = np.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'poseidon_tris.npy')).astype(np.float64)
def depthmap(axes, res, box):
    """true z-buffer raster. axes=(u,v,d,sign): value = sign*coord[d] (bigger = nearer the camera). NaN = no surface."""
    u, v, d, s = axes; u0, u1, v0, v1 = box
    W = int((u1 - u0) / res) + 1; H = int((v1 - v0) / res) + 1
    X = (T[:, :, u] - u0) / res; Y = (v1 - T[:, :, v]) / res; Zv = s * T[:, :, d]
    keep = (X.max(1) >= 0) & (X.min(1) < W) & (Y.max(1) >= 0) & (Y.min(1) < H)
    X, Y, Zv = X[keep], Y[keep], Zv[keep]
    img = np.full(H * W, -np.inf)
    span = np.maximum(X.max(1) - X.min(1), Y.max(1) - Y.min(1))
    for lo, hi in ((0, 3), (3, 8), (8, 20), (20, 80)):
        sel = (span >= lo) & (span < hi)
        if not sel.any(): continue
        x, y, z = X[sel], Y[sel], Zv[sel]; n = hi + 2
        gx = np.floor(x.min(1))[:, None, None] + np.arange(n)[None, None, :]
        gy = np.floor(y.min(1))[:, None, None] + np.arange(n)[None, :, None]
        px = np.broadcast_to(gx + .5, (len(x), n, n)); py = np.broadcast_to(gy + .5, (len(x), n, n))
        x0, x1, x2 = [x[:, i, None, None] for i in range(3)]; y0, y1, y2 = [y[:, i, None, None] for i in range(3)]
        den = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2); den = np.where(np.abs(den) < 1e-12, 1e-12, den)
        a = ((y1 - y2) * (px - x2) + (x2 - x1) * (py - y2)) / den
        b = ((y2 - y0) * (px - x2) + (x0 - x2) * (py - y2)) / den
        c = 1 - a - b
        ins = (a >= -1e-6) & (b >= -1e-6) & (c >= -1e-6)
        zz = a * z[:, 0, None, None] + b * z[:, 1, None, None] + c * z[:, 2, None, None]
        ix = px.astype(int); iy = py.astype(int)
        ok = ins & (ix >= 0) & (ix < W) & (iy >= 0) & (iy < H)
        np.maximum.at(img, (iy[ok] * W + ix[ok]), zz[ok])
    img = img.reshape(H, W)
    return np.where(np.isfinite(img), img, np.nan)
