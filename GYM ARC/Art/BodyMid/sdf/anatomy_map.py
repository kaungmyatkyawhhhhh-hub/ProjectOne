# Anatomy map on every R6 box face (studs), from the Gray's / Häggström charts (see "2026-12-16 Anatomy study (full) for R6.md").
# Each muscle = closed outline in face coords (u across, v = height z). Grey hatch = flat (bone, tendon, sheath, groove).
# Output: renders/r6_anatomy_map_2026-12-16.png.  The 3D build must follow these outlines.
import numpy as np
from PIL import Image, ImageDraw, ImageFont
S = 210; PADX = 60; PADY = 70
try: FONT = ImageFont.truetype('arialbd.ttf', 15); BIG = ImageFont.truetype('arialbd.ttf', 22)
except OSError: FONT = BIG = ImageFont.load_default()
COL = {'pec': (205, 92, 80), 'abs': (222, 130, 100), 'obl': (190, 110, 90), 'ser': (235, 150, 120), 'lat': (170, 85, 80),
       'trap': (200, 120, 95), 'cuff': (225, 140, 110), 'ere': (185, 100, 90), 'delt': (210, 100, 85), 'bi': (230, 125, 95),
       'tri': (195, 95, 85), 'brach': (240, 160, 125), 'fore': (215, 120, 100), 'quad': (205, 100, 85), 'sart': (235, 160, 120),
       'add': (220, 135, 110), 'ham': (190, 95, 85), 'glute': (180, 90, 80), 'calf': (205, 105, 88), 'tib': (225, 130, 100),
       'fib': (235, 155, 120)}
FLAT = (215, 215, 205)

def spline(pts, n=14):
    P = np.array(pts, float); out = []
    for i in range(len(P)):
        p0, p1, p2, p3 = P[i - 1], P[i], P[(i + 1) % len(P)], P[(i + 2) % len(P)]
        for t in np.linspace(0, 1, n, endpoint=False):
            t2, t3 = t * t, t * t * t
            out.append(.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3))
    return out

class Face:
    def __init__(s, title, u0, u1, v0, v1, ox, oy, flipu=False):
        s.t, s.u0, s.u1, s.v0, s.v1, s.ox, s.oy, s.fl = title, u0, u1, v0, v1, ox, oy, flipu
    def px(s, u, v):
        x = (s.u1 - u) if s.fl else (u - s.u0)
        return (x * S, (s.v1 - v) * S)
    def W(s): return (s.u1 - s.u0) * S
    def H(s): return (s.v1 - s.v0) * S

def muscle(d, f, pts, key, label=None, smooth=True, lab_at=None):
    poly = [f.px(u, v) for u, v in (spline(pts) if smooth else pts)]
    if key == 'flat':
        m = Image.new('L', d.im.size, 0); ImageDraw.Draw(m).polygon(poly, fill=255)
        h = Image.new('RGB', d.im.size, FLAT); hd = ImageDraw.Draw(h)
        for k in range(-d.im.size[1], d.im.size[0], 10): hd.line([(k, d.im.size[1]), (k + d.im.size[1], 0)], fill=(180, 180, 170), width=1)
        f.canvas.paste(h, (0, 0), m); d.line(poly + [poly[0]], fill=(120, 120, 110), width=1)
    else:
        d.polygon(poly, fill=COL[key]); d.line(poly + [poly[0]], fill=(60, 25, 20), width=2)
    if label:
        c = f.px(*lab_at) if lab_at else (sum(p[0] for p in poly) / len(poly), sum(p[1] for p in poly) / len(poly))
        c = (min(max(c[0], 45), f.W() - 45), min(max(c[1], 14), f.H() - 14))
        d.text(c, label, fill=(20, 10, 10), font=FONT, anchor='mm', align='center', stroke_width=2, stroke_fill=(255, 245, 235))

def mir(pts): return [(-u, v) for u, v in pts]

def draw_face(D, f, items, shorts=None):
    f.canvas = Image.new('RGB', (int(f.W()), int(f.H())), (238, 224, 205)); d = ImageDraw.Draw(f.canvas)
    for it in items: muscle(d, f, *(it if len(it) > 2 else (it[0], it[1], None)))
    if shorts:
        y0, y1 = f.px(f.u0, shorts[1])[1], f.px(f.u0, shorts[0])[1]
        ov = Image.new('RGBA', (int(f.W()), int(y1 - y0)), (25, 25, 30, 120)); f.canvas.paste(ov, (0, int(y0)), ov)
        d.text((f.W() / 2, y0 + 12), 'shorts', fill=(255, 255, 255), font=FONT, anchor='mm')
    IMG.paste(f.canvas, (int(f.ox), int(f.oy)))
    D.rectangle([f.ox, f.oy, f.ox + f.W(), f.oy + f.H()], outline=(0, 0, 0), width=3)
    D.text((f.ox + f.W() / 2, f.oy - 22), f.t, fill=(0, 0, 0), font=BIG, anchor='mm')

# ---------------- TORSO FRONT (u = x, viewer sees figure's right side on the LEFT -> flip) ----------------
pecC = [(.04, 3.99), (.5, 3.99), (.99, 3.98), (.99, 3.84), (.55, 3.79), (.04, 3.81)]
pecS = [(.04, 3.80), (.55, 3.78), (.99, 3.83), (.99, 3.6), (.86, 3.44), (.62, 3.31), (.36, 3.27), (.14, 3.28), (.04, 3.33)]
def absrow(z0, z1, w=.46, taper=0): return [(.05, z1), (w, z1 + .01), (w - taper, z0), (.05, z0)]
oblq = [(.6, 3.18), (.8, 3.28), (.99, 3.38), (.99, 2.32), (.86, 2.32), (.66, 2.5), (.6, 2.8)]
semil = [(.48, 3.26), (.58, 3.2), (.6, 2.8), (.6, 2.5), (.52, 2.2), (.44, 2.02), (.38, 2.0), (.46, 2.3), (.5, 2.6)]
ser = [[(.7 + .1 * i, 3.30 + .06 * i), (.99, 3.42 + .04 * i), (.99, 3.35 + .04 * i), (.73 + .1 * i, 3.24 + .06 * i)] for i in range(3)]
TF = []
for side in (1, -1):
    m = (lambda p: p) if side == 1 else mir
    TF += [(m(pecC), 'pec', 'upper pec' if side == 1 else None), (m(pecS), 'pec', 'pec (fan to armpit)' if side == 1 else None)]
    TF += [(m(semil), 'flat', None, False)]
    TF += [(m(absrow(3.03, 3.26)), 'abs', 'ab 1' if side == 1 else None, False), (m(absrow(2.80, 3.01)), 'abs', 'ab 2' if side == 1 else None, False),
           (m(absrow(2.57, 2.78)), 'abs', 'ab 3' if side == 1 else None, False), (m([(.05, 2.55), (.46, 2.55), (.42, 2.25), (.33, 2.02), (.05, 2.0)]), 'abs', 'lower ab' if side == 1 else None, False)]
    TF += [(m(oblq), 'obl', 'ext. oblique' if side == 1 else None)] + [(m(s), 'ser', None, False) for s in ser]
TF += [([(-.04, 3.98), (.04, 3.98), (.04, 2.0), (-.04, 2.0)], 'flat', None, False)]                   # sternum + linea alba

# ---------------- TORSO SIDE (u = y, front on the left) ----------------
TS = [([(-.5, 3.98), (-.2, 3.98), (-.25, 3.7), (-.5, 3.55)], 'pec', 'pec fold', False),
      ([(-.5, 3.5), (-.1, 3.62), (0, 3.4), (-.1, 3.05), (-.5, 3.0)], 'ser', 'serratus'),
      ([(-.5, 3.0), (-.1, 3.05), (.05, 2.9), (.05, 2.35), (-.5, 2.3)], 'obl', 'ext. oblique'),
      ([(.08, 3.7), (.5, 3.75), (.5, 2.4), (.15, 2.4), (.05, 2.9), (.02, 3.4)], 'lat', 'lat'),
      ([(-.15, 3.98), (.5, 3.98), (.5, 3.78), (.05, 3.72), (-.2, 3.72)], 'cuff', 'armpit / teres', False)]

# ---------------- TORSO BACK (u = x) ----------------
trap = [(0, 3.99), (.3, 3.99), (.99, 3.96), (.99, 3.84), (.62, 3.63), (.34, 3.47), (.16, 3.1), (.02, 2.76)]
infra = [(.4, 3.6), (.7, 3.72), (.96, 3.78), (.98, 3.56), (.78, 3.4), (.52, 3.34), (.4, 3.42)]
teres = [(.62, 3.36), (.97, 3.53), (.99, 3.38), (.76, 3.27)]
lat = [(.16, 3.08), (.35, 3.32), (.62, 3.3), (.8, 3.24), (.99, 3.36), (.99, 2.48), (.84, 2.34), (.52, 2.36), (.32, 2.55), (.17, 2.84)]
fascia = [(0, 2.95), (.26, 2.62), (.3, 2.22), (0, 2.06)]
ere = [(.05, 2.92), (.2, 2.9), (.24, 2.3), (.05, 2.28)]
TB = []
for side in (1, -1):
    m = (lambda p: p) if side == 1 else mir
    TB += [(m(trap), 'trap', 'trapezius (diamond)' if side == 1 else None), (m(infra), 'cuff', 'infraspinatus' if side == 1 else None),
           (m(teres), 'cuff', None, False), (m(lat), 'lat', 'lat (wing)' if side == 1 else None), (m(fascia), 'flat', None, False),
           (m(ere), 'ere', 'erector' if side == 1 else None)]
TB += [([(-.03, 3.9), (.03, 3.9), (.03, 2.0), (-.03, 2.0)], 'flat', None, False), ([(0, 4.0), (.16, 3.92), (0, 3.78), (-.16, 3.92)], 'flat', 'C7 tendon', False)]

# ---------------- ARM (R) ----------------  (junctions from the tendon dossier: upper arm z 4.0 -> elbow 3.15, forearm 3.15 -> wrist 2.3)
AF = [([(1, 4), (2, 4), (2, 3.7), (1.8, 3.62), (1.6, 3.6), (1.3, 3.68), (1, 3.76)], 'delt', 'front delt'),
      ([(1, 3.76), (1.22, 3.7), (1.16, 3.62), (1, 3.6)], 'flat', 'pec tendon', False),
      ([(1.22, 3.66), (1.5, 3.6), (1.8, 3.58), (1.82, 3.36), (1.6, 3.27), (1.4, 3.27), (1.22, 3.38)], 'bi', 'biceps'),
      ([(1.45, 3.28), (1.58, 3.28), (1.56, 3.15), (1.47, 3.15)], 'flat', None, False),
      ([(1.82, 3.5), (2, 3.52), (2, 3.22), (1.84, 3.24)], 'brach', None, False), ([(1, 3.52), (1.2, 3.46), (1.2, 3.22), (1, 3.22)], 'brach', None, False),
      ([(1.6, 3.12), (1.35, 3.12), (1.3, 3.02), (1.55, 3.06)], 'flat', 'lacertus', False),
      ([(1.64, 3.4), (2, 3.44), (2, 2.7), (1.82, 2.68), (1.66, 2.92)], 'fore', 'brachio-\nradialis'),
      ([(1.04, 3.12), (1.3, 3.1), (1.62, 2.98), (1.6, 2.6), (1.4, 2.52), (1.15, 2.55), (1.04, 2.75)], 'fore', 'flexors'),
      ([(1.32, 2.62), (1.4, 2.62), (1.38, 2.3), (1.3, 2.3)], 'flat', None, False), ([(1.5, 2.62), (1.56, 2.62), (1.55, 2.3), (1.49, 2.3)], 'flat', None, False),
      ([(1, 2.5), (2, 2.66), (2, 2.3), (1, 2.3)], 'flat', 'wrist tendons', False), ([(1, 2.3), (2, 2.3), (2, 2.0), (1, 2.0)], 'flat', 'hand (bare)', False)]
AO = [([(-.5, 4), (.5, 4), (.45, 3.8), (.2, 3.68), (0, 3.6), (-.2, 3.68), (-.45, 3.8)], 'delt', 'side delt\n(V ends mid-arm)'),
      ([(-.5, 3.76), (-.3, 3.66), (-.3, 3.3), (-.5, 3.27)], 'bi', None, False),
      ([(-.28, 3.64), (-.02, 3.58), (0, 3.22), (-.28, 3.22)], 'brach', 'brach.', False),
      ([(.03, 3.6), (.2, 3.68), (.5, 3.78), (.5, 3.47), (.25, 3.46), (.05, 3.5)], 'tri', 'tri lateral'),
      ([(.05, 3.46), (.5, 3.46), (.5, 3.15), (.1, 3.18)], 'flat', 'tri tendon', False),
      ([(-.5, 3.4), (-.02, 3.28), (.05, 3.0), (-.2, 2.7), (-.5, 2.68)], 'fore', 'brachiorad.'),
      ([(.07, 3.14), (.5, 3.14), (.5, 2.66), (.12, 2.7)], 'fore', 'extensors'),
      ([(-.3, 2.66), (.3, 2.62), (.25, 2.55), (-.35, 2.58)], 'fib', 'thumb mm.', False),
      ([(-.5, 2.55), (.5, 2.6), (.5, 2.3), (-.5, 2.3)], 'flat', 'tendons', False), ([(-.5, 2.3), (.5, 2.3), (.5, 2.0), (-.5, 2.0)], 'flat', 'hand', False)]
AB = [([(1, 4), (2, 4), (2, 3.72), (1.6, 3.66), (1.2, 3.7), (1, 3.74)], 'delt', 'rear delt'),
      ([(1.55, 3.66), (2, 3.7), (2, 3.47), (1.7, 3.5), (1.58, 3.56)], 'tri', 'tri lateral'),
      ([(1, 3.72), (1.52, 3.66), (1.55, 3.5), (1.3, 3.44), (1, 3.45)], 'tri', 'tri long'),
      ([(1, 3.45), (2, 3.47), (2, 3.15), (1, 3.15)], 'flat', 'tendon plate (lower 40%)', False),
      ([(1.4, 3.16), (1.6, 3.16), (1.55, 3.08), (1.45, 3.08)], 'flat', None, False),
      ([(1.08, 3.08), (1.92, 3.08), (1.85, 2.7), (1.5, 2.64), (1.15, 2.7)], 'fore', 'extensors'),
      ([(1, 2.62), (2, 2.62), (2, 2.3), (1, 2.3)], 'flat', 'tendons', False), ([(1, 2.3), (2, 2.3), (2, 2.0), (1, 2.0)], 'flat', 'hand', False)]
AI = [([(-.5, 4), (.5, 4), (.5, 3.78), (-.5, 3.78)], 'flat', 'armpit', False),
      ([(-.5, 3.74), (-.12, 3.7), (-.12, 3.3), (-.5, 3.28)], 'bi', 'biceps\nshort'),
      ([(.02, 3.76), (.5, 3.76), (.5, 3.45), (.05, 3.42)], 'tri', 'tri long'),
      ([(.05, 3.42), (.5, 3.45), (.5, 3.15), (.05, 3.2)], 'flat', 'tri tendon', False),
      ([(-.1, 3.7), (0, 3.7), (0, 3.2), (-.1, 3.2)], 'flat', None, False),
      ([(-.5, 3.12), (.35, 3.12), (.3, 2.55), (-.5, 2.6)], 'fore', 'flexors (FCU\nlongest)'),
      ([(-.5, 2.55), (.5, 2.55), (.5, 2.3), (-.5, 2.3)], 'flat', None, False), ([(-.5, 2.3), (.5, 2.3), (.5, 2.0), (-.5, 2.0)], 'flat', 'hand', False)]
AT = [([(1, .5), (2, .5), (2, -.5), (1, -.5)], 'delt', None, False), ([(1, .5), (1.25, .5), (1.25, -.5), (1, -.5)], 'flat', 'acromion\nshelf', False)]

# ---------------- LEG (R) ----------------  (thigh z 2.0 -> knee 1.22; leg 1.22 -> ankle 0.15)
LF = [([(.8, 2), (1, 2), (1, 1.8), (.86, 1.82)], 'sart', 'TFL', False),
      ([(0, 2), (.32, 2), (.22, 1.6), (0, 1.5)], 'add', 'adductors'),
      ([(.36, 1.98), (.64, 1.98), (.6, 1.45), (.5, 1.39), (.4, 1.45)], 'quad', 'rectus fem.'),
      ([(.4, 1.39), (.6, 1.39), (.62, 1.25), (.38, 1.25)], 'flat', 'quad tendon', False),
      ([(.66, 1.95), (1, 1.9), (1, 1.34), (.75, 1.3), (.64, 1.42)], 'quad', 'vastus lat.'),
      ([(.05, 1.5), (.25, 1.58), (.37, 1.42), (.35, 1.24), (.1, 1.25)], 'quad', 'VM tear-\ndrop'),
      ([(.93, 1.99), (.99, 1.96), (.12, 1.3), (.04, 1.34)], 'sart', None, False),
      ([(.3, 1.24), (.72, 1.24), (.7, 1.0), (.32, 1.0)], 'flat', 'patella', False),
      ([(.44, 1.0), (.58, 1.0), (.56, .88), (.46, .88)], 'flat', None, False),
      ([(.3, .88), (.5, .88), (.48, .15), (.32, .15)], 'flat', 'shin bone', False),
      ([(.52, .98), (.8, .98), (.76, .55), (.6, .49), (.52, .62)], 'tib', 'tibialis'),
      ([(.82, .96), (1, .96), (1, .55), (.86, .58)], 'fib', None),
      ([(0, .98), (.28, .98), (.26, .62), (0, .58)], 'calf', 'calf'),
      ([(0, .15), (1, .15), (1, 0), (0, 0)], 'flat', 'foot', False)]
LO = [([(-.5, 1.95), (.08, 1.95), (.08, 1.32), (-.5, 1.32)], 'quad', 'vastus lat.'),
      ([(.08, 1.95), (.22, 1.95), (.22, 1.22), (.08, 1.22)], 'flat', 'IT band', False),
      ([(.24, 1.95), (.5, 1.95), (.5, 1.38), (.24, 1.38)], 'ham', 'bic.fem', False),
      ([(-.5, 1.24), (.5, 1.24), (.5, 1.0), (-.5, 1.0)], 'flat', 'knee', False),
      ([(-.5, .98), (-.22, .98), (-.25, .49), (-.5, .5)], 'tib', 'tib.'),
      ([(-.2, .98), (.08, .98), (.05, .36), (-.12, .36)], 'fib', 'fibularis'),
      ([(.1, .98), (.5, .98), (.5, .72), (.15, .74)], 'calf', 'gastroc lat'),
      ([(.1, .7), (.5, .7), (.5, .39), (.12, .4)], 'calf', 'soleus'),
      ([(-.5, .15), (.5, .15), (.5, 0), (-.5, 0)], 'flat', None, False)]
LB = [([(0, 2), (1, 2), (1, 1.76), (0, 1.74)], 'glute', 'glute', False),
      ([(0, 1.74), (.48, 1.74), (.44, 1.36), (.3, 1.3), (0, 1.36)], 'ham', 'semi-m/t'),
      ([(.52, 1.74), (1, 1.76), (1, 1.38), (.72, 1.3), (.56, 1.36)], 'ham', 'biceps fem.'),
      ([(.25, 1.32), (.5, 1.36), (.75, 1.32), (.5, 1.04)], 'flat', 'knee pit', False),
      ([(.02, 1.06), (.5, 1.06), (.48, .72), (.3, .6), (.05, .64)], 'calf', 'gastroc\nmedial (lower)'),
      ([(.52, 1.06), (.98, 1.06), (.95, .8), (.72, .72), (.52, .8)], 'calf', 'gastroc\nlateral'),
      ([(0, .62), (.3, .58), (.4, .45), (.38, .39), (0, .42)], 'calf', None), ([(1, .74), (.7, .7), (.6, .45), (.62, .39), (1, .42)], 'calf', 'soleus'),
      ([(.38, .72), (.62, .72), (.58, .15), (.42, .15)], 'flat', 'Achilles', False),
      ([(0, .15), (1, .15), (1, 0), (0, 0)], 'flat', None, False)]
LI = [([(-.4, 1.98), (.4, 1.98), (.35, 1.4), (-.3, 1.36)], 'add', 'adductors / gracilis'),
      ([(-.5, 1.6), (-.35, 1.55), (-.38, 1.24), (-.5, 1.24)], 'quad', 'VM', False),
      ([(-.5, 1.24), (.5, 1.24), (.5, 1.0), (-.5, 1.0)], 'flat', 'knee', False),
      ([(-.3, .98), (.05, .98), (.05, .9), (-.3, .9)], 'flat', 'pes anser.', False),
      ([(-.5, .98), (-.12, .98), (-.12, .15), (-.5, .15)], 'flat', 'shin bone', False),
      ([(-.08, 1.05), (.5, 1.05), (.5, .62), (.1, .6)], 'calf', 'gastroc med.'),
      ([(-.08, .6), (.5, .62), (.5, .4), (-.05, .4)], 'calf', 'soleus'),
      ([(-.5, .15), (.5, .15), (.5, 0), (-.5, 0)], 'flat', None, False)]

W_, H_ = 3000, 1640
IMG = Image.new('RGB', (W_, H_), (250, 248, 244)); d = ImageDraw.Draw(IMG)
d.text((PADX, 18), "GYM ARC R6 anatomy map (from Gray's / Häggström charts). Colour = muscle, grey hatch = flat (bone, tendon, sheath, groove). Right side shown; left mirrors.", fill=(0, 0, 0), font=BIG)
y1 = 110
fl = [Face('TORSO front', -1, 1, 2, 4, PADX, y1, flipu=True), Face('TORSO side', -.5, .5, 2, 4, PADX + 2 * S + 50, y1), Face('TORSO back', -1, 1, 2, 4, PADX + 3 * S + 100, y1)]
for f, it, sh in zip(fl, (TF, TS, TB), ((2, 2.25),) * 3): draw_face(d, f, it, sh)
ax = PADX + 5 * S + 190
af = [Face('ARM front', 1, 2, 2, 4, ax, y1, flipu=True), Face('ARM outer', -.5, .5, 2, 4, ax + S + 40, y1), Face('ARM back', 1, 2, 2, 4, ax + 2 * S + 80, y1),
      Face('ARM inner', -.5, .5, 2, 4, ax + 3 * S + 120, y1, flipu=True)]
for f, it in zip(af, (AF, AO, AB, AI)): draw_face(d, f, it)
ft = Face('ARM top', 1, 2, -.5, .5, ax + 4 * S + 160, y1); draw_face(d, ft, AT)
y2 = y1 + 2 * S + 90
lf = [Face('LEG front', 0, 1, 0, 2, ax, y2, flipu=True), Face('LEG outer', -.5, .5, 0, 2, ax + S + 40, y2), Face('LEG back', 0, 1, 0, 2, ax + 2 * S + 80, y2),
      Face('LEG inner', -.5, .5, 0, 2, ax + 3 * S + 120, y2, flipu=True)]
for f, it in zip(lf, (LF, LO, LB, LI)): draw_face(d, f, it, (1.25, 2))
for k, ref in enumerate(['Muscles_anterior_labeled.png', 'Muscle_posterior_labeled.png']):
    r = Image.open('anatomy_refs/' + ref).convert('RGB'); r.thumbnail((560, 900)); IMG.paste(r, (PADX + k * 590, y2 + 20))
IMG.save('renders/r6_anatomy_map_2026-12-16.png'); print('ok')
