# Compare build_body_stages_v2 renders with the sheets: cmp_front_v2.png / cmp_back_v2.png (sheet on top, render on
# magenta below, same crop, ground lines aligned) + per-stage silhouette widths (studs) per height band.
# Front render is already 1:1 with the sheet (40.8 px/stud, same centres). The back sheet uses a different, inconsistent
# scale per figure, so each back figure is fitted to the sheet figure's height before pasting.
import os, sys, numpy as np
from scipy import ndimage
from PIL import Image
D = os.path.dirname(os.path.abspath(__file__)); PX = 40.8
FRONT_CX = [90, 264, 454, 688, 970, 1321]; FB = [0, 176, 350, 557, 815, 1119, 1536]
BACK_CX = [108, 291, 484, 704, 976, 1321]; BACK_TOP = [471, 437, 410, 374, 324, 253]

def fgmask(im):
    a = np.asarray(im.convert('RGB')).astype(int); return np.sqrt(((a - [255, 0, 255]) ** 2).sum(-1)) > 90

def on_magenta(im):
    m = Image.new('RGBA', im.size, (255, 0, 255, 255)); m.alpha_composite(im.convert('RGBA')); return m

def stack(sheet, comp, ground, out):
    y0 = ground - 500; c = Image.new('RGB', (1536, 1024))
    c.paste(sheet.convert('RGB').crop((0, y0, 1536, y0 + 512)), (0, 0)); c.paste(comp.convert('RGB').crop((0, y0, 1536, y0 + 512)), (0, 512))
    c.save(os.path.join(D, out))

def runs(row, x0, s):
    d = np.diff(np.r_[0, row.astype(int), 0]); st = np.where(d == 1)[0]; en = np.where(d == -1)[0]
    return [float(round((b - a) / s, 2)) for a, b in zip(st, en) if b - a > 3]

# front
sheet = Image.open(os.path.join(D, 'sheets/gymarc_body_front_v1.png')); comp = on_magenta(Image.open(os.path.join(D, 'stages_v2_front.png')))
stack(sheet, comp, 735, 'cmp_front_v2.png')
ms, mm = fgmask(sheet), fgmask(comp); tot = []
for k in range(1, 6):
    a, b = FB[k], FB[k + 1]; ys = np.where(ms[:, a:b].any(1))[0]; Hs = (735 - ys[0]) / PX
    ym = np.where(mm[:, a:b].any(1))[0]; Hm = (735 - ym[0]) / PX
    print(f'stage {k}: height sheet {Hs:.2f} model {Hm:.2f}')
    for h in np.arange(0.4, Hs, 0.5):
        y = int(735 - h * PX); rs, rm = runs(ms[y, a:b], a, PX), runs(mm[y, a:b], a, PX)
        ws = (np.ptp(np.where(ms[y, a:b])[0]) / PX) if ms[y, a:b].any() else 0
        wm = (np.ptp(np.where(mm[y, a:b])[0]) / PX) if mm[y, a:b].any() else 0
        tot.append(abs(ws - wm) / max(ws, .1))
        print(f'  h{h:5.1f} W sheet {ws:5.2f} model {wm:5.2f} d{wm - ws:+.2f} | runs S {rs} M {rm}')
print(f'mean abs width error {100 * np.mean(tot):.1f}%')
# back: per-figure fit to the sheet figure height, bottom on the ground line 730, centred on the sheet centre
bs = Image.open(os.path.join(D, 'sheets/gymarc_body_back_v1.png')); rb = Image.open(os.path.join(D, 'stages_v2_back.png')).convert('RGBA')
out = Image.new('RGBA', bs.size, (255, 0, 255, 255)); al = np.asarray(rb)[..., 3] > 10
rc = [1536 - c for c in FRONT_CX]
order = sorted(range(6), key=lambda i: rc[i]); bnd = {}
for j, i in enumerate(order):
    lo = 0 if j == 0 else (rc[order[j - 1]] + rc[i]) // 2; hi = 1536 if j == 5 else (rc[i] + rc[order[j + 1]]) // 2; bnd[i] = (lo, hi)
for k in range(6):
    lo, hi = bnd[k]; lab, n = ndimage.label(al[:, lo:hi]); m = lab == 1 + np.argmax(ndimage.sum(al[:, lo:hi], lab, range(1, n + 1))); ys = np.where(m.any(1))[0]; xs = np.where(m.any(0))[0]
    fig = rb.crop((lo + xs[0], ys[0], lo + xs[-1] + 1, ys[-1] + 1)); f = (730 - BACK_TOP[k]) / fig.height
    fig = fig.resize((max(1, round(fig.width * f)), round(fig.height * f)), Image.LANCZOS)
    out.alpha_composite(fig, (int(BACK_CX[k] - fig.width / 2), 730 - fig.height))
stack(bs, out, 730, 'cmp_back_v2.png')
