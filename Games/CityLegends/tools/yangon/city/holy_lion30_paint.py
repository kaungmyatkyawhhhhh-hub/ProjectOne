"""holy_lion30_paint.py: the lion's picture, painted by place on the body (crisp stripes, leaf edges, lips), soft shadow in the folds"""
import os
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as gauss
from holy_lion30 import FILE, V, cone, solid
Z = 1024


def places():
    """for every pixel: the point on the body, its normal"""
    d = np.load(FILE); P = np.zeros((Z, Z, 3)); Nn = np.zeros((Z, Z, 3)); on = np.zeros((Z, Z), bool)
    for t, u, n, k in zip(d["T"], d["U"], d["N"], d["K"]):
        if k: continue
        q = u * Z - .5; x0, y0 = np.floor(q.min(0)).astype(int); x1, y1 = np.ceil(q.max(0)).astype(int); X, Y = np.meshgrid(np.arange(max(0, x0), min(Z, x1 + 1)), np.arange(max(0, y0), min(Z, y1 + 1)))
        a, b, c = q; D = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if abs(D) < 1e-6: continue
        w1 = ((X - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (Y - a[1])) / D; w2 = ((b[0] - a[0]) * (Y - a[1]) - (X - a[0]) * (b[1] - a[1])) / D; w0 = 1 - w1 - w2; m = (w0 > -.02) & (w1 > -.02) & (w2 > -.02); W = np.stack([w0, w1, w2], -1)[m]
        P[Y[m], X[m]] = W @ t; Nn[Y[m], X[m]] = W @ n; on[Y[m], X[m]] = True
    return P, Nn, on


def paint(out, L):
    os.makedirs(out, exist_ok=True); P, Nn, on = places(); p = P[on]; n = Nn[on]; n = n / (np.linalg.norm(n, axis=1)[:, None] + 1e-9); x, y, z = p.T; R = np.random.RandomState(4)
    C = np.tile(np.array(L["body"], float), (len(p), 1)); gold = np.zeros(len(p)); H = np.full(len(p), .5); g = np.array(L["gold"], float); a = np.arctan2(x, z - .4)
    def lay(m, col, isgold=0, h=.7): m = np.clip(m, 0, 1); C[:] = C * (1 - m[:, None]) + np.array(col, float) * m[:, None]; gold[:] = gold * (1 - m) + isgold * m; H[:] = H * (1 - m) + h * m
    E = lambda s, w=.03: np.clip(s / w + .5, 0, 1)
    yy = y + (z - .5) * .16                                   # the collar sits higher at the back
    scal = np.abs(np.sin(a * 2.0 + .0)) ; low = 4.72 - .45 * np.cos(a * 4) * (np.abs(a) < 1.6) + .06 * np.abs(np.sin(a * 30)) + np.clip(np.abs(a) - 1.6, 0, 9) * .9      # leaf-edged cape: a point in the middle, one over each shoulder
    head = y > 7.55
    lay(E(yy - low) * E(5.98 - yy) * ~head, g * .72 + np.array(L["body"], float) * .28, .8); lay(E(yy - low + .02) * E(low + .30 - yy) * ~head, g * .62, 1, .3); lay(E(yy - low - .06) * E(low + .22 - yy) * ~head * (np.sin(a * 60) > -.4), g * 1.08, 1, .9)
    lay(E(yy - 5.92) * E(7.75 - yy) * ~head, L["stripe"])
    for i, c in enumerate((6.02, 6.42, 6.82, 7.20)): lay(E(yy - c + .02) * E(c + .16 - yy) * ~head, g, 1, .9); lay(E(.022 - np.abs(yy - c + .10)) * ~head, g * .8, 1, .4); lay(E(np.abs(np.sin(a * 26)) - .93, .1) * E(yy - c + .01) * E(c + .15 - yy) * ~head, g * .72, 1, .3)
    # legs, haunches: a leaf along the back edge of the front leg and of the thigh, gold rings over the paws, nails
    q = np.abs(z - (-.05 + .10 * np.sin(y * 9)) - .05 * y) ; lay(E(.20 - q) * E(y - 1.0, .3) * E(4.5 - y, .3) * (x > 1.25), g * .86, 1, .8)
    e = np.sqrt(((y - 1.85) / 1.85) ** 2 + ((z + 1.75) / 1.45) ** 2); lay(E(e - .90 + .03 * np.sin(np.arctan2(y - 1.85, z + 1.75) * 24)) * E(1.10 - e) * (x > 1.5) * (y > 1.2), g * .9, 1, .8)
    for c in (.84,): lay(E(y - c + .07) * E(c + .07 - y) * (z > .2), g, 1, .9); lay(E(y - c + .07) * E(c + .07 - y) * (z < -.6) * (x > 1.2), g, 1, .9)
    toe = ((z > 3.22) & (y < .42)) | ((z > .86) & (z < 1.12) & (y < .36) & (x > 1.15)); lay(toe * 1., L["stripe"], 0, .8); lay(((z > 3.12) & (z <= 3.22) | (z > .78) & (z <= .86) & (x > 1.15)) * (y < .45), g * .9, 1, .6)
    # head: gold lips, lines over the brow, crown skin; dark red inside
    F = (y > 7.6); inside = F * (solid(p + V(0, .0, .0) + n * .55) < .02) * (y > 8.10) * (y < 9.12) * (z > .7) * (z < 2.9)
    lay(E(y - 9.62) * F * E(1.62 - z), g, 1); lay(E(.09 - np.abs(y - 9.22 + .06 * (z - 1.6))) * (z > .55), g, 1, .9); lay(E(7.90 - y) * E(z - .35) * F, g * .95, 1, .8)
    for i, r in enumerate((.42, .60, .80, 1.02)): d = np.hypot(y - 8.62, z - .48); lay(E(.055 - np.abs(d - r)) * (x > .9) * (z < .95) * F, g if i % 2 == 0 else g * .8, 1, .8)
    d = np.hypot(y - 9.50, z - 1.22); lay(E(.07 - np.abs(d - .40)) * (x > .8), g, 1, .9)
    lay(E(.10 - np.hypot(x - .24, y - 9.88)) * (z > 2.45), (60, 40, 36), 0, .1)
    inside = (np.abs(x) < .90) * (y > 8.07) * (y < 9.10) * (z > .75) * (z < 2.28) + (np.abs(x) < .90) * (y > 8.6) * (y < 9.10) * (z > .75) * (z < 2.5); lay((inside > 0) * 1., L["mouth"], 0, .3)
    lay(E(.05 - cone(p, V(0, 8.62, 1.35), V(0, 8.24, 2.25), .62, .36, V(.62, 1.15, 1))) * (y > 8.09) * (y < 9.1), L["tongue"], 0, .5)
    bd = (y < 8.02 - .5 * np.clip(1.25 - z, 0, 1)) * (y > 5.6) * (x < .72 * np.clip((y - 5.4) / 2.2, .05, 1) + .06) * (z > np.where(y > 7.0, 1.15, 1.72)) * (n[:, 1] < .75) * (y < 7.70); s = .5 + .5 * np.sin(x * 62 + np.sin(y * 7) * .8); lay(bd * 1., np.array(L["beard"], float)[None] * (.55 + .95 * s[:, None]) if 0 else L["beard"], 0, .2); C[bd] *= (.6 + .9 * s[bd])[:, None]
    # soft shadow: how much solid is near in front of the skin
    ao = np.ones(len(p))
    for r, w in ((.12, .5), (.3, .4), (.7, .35), (1.4, .25)): ao -= w * np.clip(r - solid(p + n * r), 0, r) / r
    ao = np.where((y > 8.1) & (y < 9.05) & (np.abs(x) < .9) & (z > .8) & (z < 2.3), ao * .4 + .6, ao); ao = np.clip(.38 + .68 * ao, .38, 1) * (.90 + .10 * np.clip(y / 2.0, 0, 1)); C *= ao[:, None]
    A = np.zeros((Z, Z, 3)); hh = np.full((Z, Z), .5); G = np.zeros((Z, Z)); A[on], hh[on], G[on] = C, H, gold
    i = edt(~on, return_distances=False, return_indices=True); A, hh, G = A[tuple(i)], hh[tuple(i)], G[tuple(i)]
    b = np.zeros((Z, Z)); 
    for c in (8, 40, 160): b += np.asarray(Image.fromarray((R.rand(c, c) * 255).astype("uint8")).resize((Z, Z), 3), float) / 255 - .5
    A *= (1 + b * .07)[..., None]; hh = hh + b * .02 + G * .25 * np.asarray(Image.fromarray((R.rand(200, 200) * 255).astype("uint8")).resize((Z, Z), 3), float) / 255
    v = int(.972 * Z); A[v:, :int(.066 * Z)] = (232, 230, 222); G[v:, :int(.066 * Z)] = 0; A[v:, int(.066 * Z):int(.15 * Z)] = g; G[v:, int(.066 * Z):int(.15 * Z)] = 1
    Y, X = np.mgrid[0:Z, 0:Z]; r = np.hypot(X / Z - .955, Y / Z - .955) / .040; e = r < 1.12; A[e] = np.where(r[e][:, None] > .92, g, np.where(r[e][:, None] > .62, (238, 236, 230), np.where(np.hypot(X / Z - .943, Y / Z - .943)[e][:, None] < .006, (240, 240, 240), (18, 16, 16)))); G[e] = r[e] > .92
    sv = lambda a, k: Image.fromarray(np.asarray(a).clip(0, 255).astype("uint8")).save(os.path.join(out, k + ".png")); sv(A, "lion"); h = gauss(hh, .8); dx, dy = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 2.4, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 2.4
    m = edt(on) < 2; dx[m] = dy[m] = 0; q = np.dstack([-dx, dy, np.ones_like(dx)]); sv((q / np.linalg.norm(q, axis=2)[..., None] + 1) * 127.5, "lion_n"); sv(np.dstack([150 - 50 * G] * 3), "lion_r"); sv(np.dstack([115 * G] * 3), "lion_m"); sv(np.dstack([(A.mean(2) / 255) ** 1.5 * 120] * 3), "lion_e")
