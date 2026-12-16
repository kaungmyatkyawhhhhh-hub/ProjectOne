import sys, numpy as np; sys.path.insert(0, '.')
from bake_lib import depthmap
from scipy import ndimage
from PIL import Image
RES = 100; OUT = sys.argv[1]
Z0, Z1 = 60.0, 102.0; ZARM = 94.0
def rowwarp(img, mask, W, res):
    Hn = img.shape[0]; mid = img.shape[1] // 2; A = np.zeros(Hn); B = np.zeros(Hn)
    for r in range(Hn):
        c = np.where(mask[r])[0]
        if len(c) < 5: A[r], B[r] = (A[r - 1], B[r - 1]) if r else (0, img.shape[1] - 1); continue
        runs = np.split(c, np.where(np.diff(c) > 2)[0] + 1)
        run = min(runs, key=lambda q: 0 if q[0] <= mid <= q[-1] else min(abs(q[0] - mid), abs(q[-1] - mid)))
        A[r], B[r] = run[0], run[-1]
    arm = int((Z1 - ZARM) / res)                       # rows above the armpit: the arms join the run -> keep the armpit width
    A[:arm] = A[arm]; B[:arm] = B[arm]
    A = ndimage.median_filter(A, 25, mode='nearest'); B = ndimage.median_filter(B, 25, mode='nearest')
    A = ndimage.gaussian_filter1d(A, 6, mode='nearest'); B = ndimage.gaussian_filter1d(B, 6, mode='nearest')
    out = np.zeros((Hn, W))
    for r in range(Hn):
        row = img[r]; fill = np.nanmin(row) if np.isfinite(row).any() else 0
        out[r] = np.interp(np.linspace(A[r], B[r], W), np.arange(img.shape[1]), np.nan_to_num(row, nan=fill))
    return out
def bake(axes, u0, u1, W, sym, sig):
    res = .08
    img = depthmap(axes, res, (u0, u1, Z0, Z1))
    mask = ndimage.binary_opening(~np.isnan(img), iterations=1)
    warped = rowwarp(img, mask, W * 2, res)
    warped = np.array(Image.fromarray(warped.astype(np.float32)).resize((W, 2 * RES), Image.BILINEAR))
    if sym: warped = .5 * (warped + warped[:, ::-1])
    base = ndimage.gaussian_filter(warped, sig / (Z1 - Z0) * 2 * RES, mode='nearest')
    return (warped - base) * (2.0 / (Z1 - Z0))
front = bake((0, 2, 1, -1), 30, 90, 200, True, 6.0)
back = bake((0, 2, 1, 1), 30, 90, 200, True, 6.0)[:, ::-1]
side = bake((1, 2, 0, 1), -10, 50, 100, False, 5.0)
np.save(OUT + '/TF.npy', front); np.save(OUT + '/TB.npy', back); np.save(OUT + '/TS.npy', side)
for n, a in (('TF', front), ('TB', back), ('TS', side)):
    gy, gx = np.gradient(a * 60); sh = np.clip(.55 - gx * .8 + gy * .8, 0, 1)
    Image.fromarray((sh * 255).astype(np.uint8)).save(OUT + f'/{n}_shade.png')
    print(n, a.shape, round(float(a.min()), 3), round(float(a.max()), 3))
