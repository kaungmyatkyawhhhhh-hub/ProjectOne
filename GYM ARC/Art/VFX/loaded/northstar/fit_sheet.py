# measure the Gemini sheet (star, arc, chip), write build_spec.json; `gate` = IoU of render_top against it
import numpy as np, json, sys, math, subprocess
from PIL import Image
im = np.asarray(Image.open("sheet/northstar_sheet_gemini.png").convert("RGB")).astype(int)
def key(a): return ~((a[...,0] > 170) & (a[...,1] < 70) & (a[...,2] > 170))
def crop(x0,y0,x1,y1):
    m = key(im[y0:y1,x0:x1]); ys,xs = np.where(m); return m[ys.min():ys.max()+1, xs.min():xs.max()+1]
# star and arc overlap in x: split by connected area
from scipy import ndimage as nd
m = key(im); m[:285] = 0; m[640:] = 0; m[:, :8] = 0; m[:, 884:] = 0
lab, n = nd.label(m); sl = nd.find_objects(lab)
parts = sorted([(s[1].start, s, i+1) for i, s in enumerate(sl) if (lab[s] == i+1).sum() > 1500])
sil = [lab[s] == i for _, s, i in parts]
print([(x, a.shape) for (x,_,_), a in zip(parts, sil)])
star = sil[0]; arc = max(sil[1:3], key=lambda a: a.shape[0]); chip = min(sil, key=lambda a: a.sum())
h, w = star.shape; cy, cx = h/2, w/2; R = (h + w) / 4
def ray(deg):
    a = math.radians(deg); r = 0; last = 0
    while r < R*1.05:
        y, x = int(cy - r*math.sin(a)), int(cx + r*math.cos(a))
        if 0 <= y < h and 0 <= x < w and star[y, x]: last = r
        r += 0.5
    return last / R
prof = {d: round(np.mean([ray(d + k*90) for k in range(4)]), 3) for d in (0, 22, 23, 45)}
print("star profile", prof)
# arc: circle fit on the outer edge
ys = np.arange(arc.shape[0]); outer = np.array([np.where(r)[0].max() for r in arc]); sel = slice(30, -30)
A = np.c_[2*outer[sel], 2*ys[sel], np.ones(len(ys[sel]))]; b = outer[sel]**2 + ys[sel]**2
ax, ay, c = np.linalg.lstsq(A, b, rcond=None)[0]; r1 = math.sqrt(c + ax**2 + ay**2)
Y, X = np.where(arc); rr = np.hypot(X-ax, Y-ay); th = np.degrees(np.arctan2(ay-Y, X-ax))
mid = abs(th) < 40; r0 = np.percentile(rr[mid], 0.5)
print("arc r1", r1, "r0/r1", r0/r1, "angles", np.percentile(th, .2), np.percentile(th, 99.8), "inner end", th[rr < r0*1.03].max())
np.savez("gate/sheet_sil.npz", star=star, arc=arc, chip=chip)
if len(sys.argv) > 1:
    g = key(np.asarray(Image.open("gate/render_top.png").convert("RGB")).astype(int)); l, n = nd.label(g); o = nd.find_objects(l)
    ps = sorted([(l[s] == i+1, s[1].start) for i, s in enumerate(o) if (l[s] == i+1).sum() > 300], key=lambda t: t[1])
    r = {"arc": max(ps[1:], key=lambda t: t[1] if t[0].shape[0] > 200 else 0)[0], "star": [p for p, x in ps if abs(p.shape[0]-p.shape[1]) < 12][0], "chip": min(ps, key=lambda t: t[0].sum())[0]}
    for k, ref in (("star", star), ("arc", arc), ("chip", chip)):
        a = np.asarray(Image.fromarray(r[k]).resize(ref.shape[::-1])); print("IoU", k, round((a & ref).sum() / (a | ref).sum(), 3))
