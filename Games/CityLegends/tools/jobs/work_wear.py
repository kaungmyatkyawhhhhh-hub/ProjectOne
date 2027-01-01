"""python tools/jobs/work_wear.py: the work clothes of the six hands-on jobs, drawn by us: Roblox's classic shirt and trousers pictures
(585 x 559) -> imports/work_wear/<job>_shirt.png, _pants.png and sheet.png (front and back as worn). No logos; words are plain."""
import os, random, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')); OUT = ROOT + '/imports/work_wear'; K = 4
# panel: x, y, w, h on the picture (the classic template)
T = dict(front=(231, 74, 128, 128), right=(165, 74, 64, 128), left=(361, 74, 64, 128), back=(427, 74, 128, 128), up=(231, 8, 128, 64), down=(231, 204, 128, 64))
LIMB = {'R': dict(left=(19, 355, 64, 128), back=(85, 355, 64, 128), right=(151, 355, 64, 128), front=(217, 355, 64, 128), up=(217, 289, 64, 64), down=(217, 485, 64, 64)),
        'L': dict(front=(308, 355, 64, 128), left=(374, 355, 64, 128), back=(440, 355, 64, 128), right=(506, 355, 64, 128), up=(308, 289, 64, 64), down=(308, 485, 64, 64))}
def font(s): return ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', int(s * K))
def mul(c, k): return tuple(max(0, min(255, int(v * k))) for v in c[:3]) + tuple(c[3:])
class Sheet:
    def __init__(s): s.im = Image.new('RGBA', (585 * K, 559 * K), (0, 0, 0, 0)); s.d = ImageDraw.Draw(s.im)
    def box(s, p, a, c):                       # a = x0, y0, x1, y1 inside panel p
        x, y, w, h = p; s.d.rectangle([(x + a[0]) * K, (y + a[1]) * K, (x + min(a[2], w)) * K - 1, (y + min(a[3], h)) * K - 1], fill=c)
    def poly(s, p, pts, c): s.d.polygon([((p[0] + x) * K, (p[1] + y) * K) for x, y in pts], fill=c)
    def line(s, p, pts, c, w=1): s.d.line([((p[0] + x) * K, (p[1] + y) * K) for x, y in pts], fill=c, width=int(w * K), joint='curve')
    def dot(s, p, x, y, r, c):
        for q, k in ((r, .6), (r * .82, 1)): s.d.ellipse([(p[0] + x - q) * K, (p[1] + y - q) * K, (p[0] + x + q) * K, (p[1] + y + q) * K], fill=mul(c, k))
    def text(s, p, x, y, t, size, c): s.d.text(((p[0] + x) * K, (p[1] + y) * K), t, font=font(size), fill=c, anchor='mm')
    def done(s, path, seed):                   # cloth: fine weave, soft folds, darker at the seams
        r = random.Random(seed); W, H = s.im.size; a = s.im.split()[3]
        fine = Image.effect_noise((W // 2, H // 2), 26).resize((W, H)); big = Image.effect_noise((W // 90, H // 60), 90).resize((W, H), Image.BICUBIC)
        sh = Image.new('L', (W, H), 128)
        for p in list(T.values()) + [q for l in LIMB.values() for q in l.values()]:
            x, y, w, h = [v * K for v in p]; m = Image.new('L', (w, h), 92); e = 5 * K; ImageDraw.Draw(m).rectangle([e, 0, w - e, h], fill=132); sh.paste(m.filter(ImageFilter.GaussianBlur(4 * K)), (x, y))
        k = Image.blend(Image.blend(fine, big, .6), sh, .62); rgb = s.im.convert('RGB'); o = []
        for ch in rgb.split(): o.append(ImageChops.add(ImageChops.multiply(ch, k.point(lambda v: min(255, int(v * 1.15 + 92)))), Image.new('L', (W, H), 0)))
        im = Image.merge('RGBA', o + [a]).resize((585, 559), Image.LANCZOS); im.save(path); return im
def allover(s, c, sleeves=128, limbs=True, arm=None):
    for p in T.values(): s.box(p, (0, 0, 128, 128), c)
    if limbs:
        for l in LIMB.values():
            for n, p in l.items():
                if n == 'down' and sleeves < 128: continue
                s.box(p, (0, 0, 64, 64 if n in ('up', 'down') else sleeves), arm or c)
                if n not in ('up', 'down'): s.box(p, (0, sleeves - 7, 64, sleeves), mul(arm or c, .82))
AROUND = ('front', 'right', 'left', 'back')
def collar(s, c, skin=True):
    f = T['front']; s.poly(f, [(44, 0), (64, 24), (52, 30), (36, 0)], mul(c, 1.08)); s.poly(f, [(84, 0), (64, 24), (76, 30), (92, 0)], mul(c, 1.08)); s.line(f, [(44, 0), (64, 24), (84, 0)], mul(c, .6), 1.2); s.box(T['back'], (34, 0, 94, 8), mul(c, 1.06))
def bands(s, c, y0, y1, edge=None):
    for n in AROUND:
        if edge: s.box(T[n], (0, y0 - 3, 128, y1 + 3), edge)
        s.box(T[n], (0, y0, 128, y1), c)
def legband(s, c, y0, y1, edge=None):
    for l in LIMB.values():
        for n in AROUND:
            if edge: s.box(l[n], (0, y0 - 2.5, 64, y1 + 2.5), edge)
            s.box(l[n], (0, y0, 64, y1), c)
def pants(c, belt=(30, 28, 28), shoe=(28, 26, 26)):
    s = Sheet(); allover(s, c)
    for n in AROUND: s.box(T[n], (0, 112, 128, 122), belt)
    s.box(T['front'], (57, 110, 71, 124), (190, 176, 130)); s.box(T['front'], (61, 113, 67, 121), belt)
    for l in LIMB.values():
        for n in AROUND: s.box(l[n], (0, 112, 64, 128), shoe); s.box(l[n], (0, 124, 64, 128), mul(shoe, .5))
        s.box(l['down'], (0, 0, 64, 64), mul(shoe, .5))
        s.line(l['front'], [(32, 0), (32, 110)], mul(c, .8), 1); s.line(l['back'], [(32, 0), (32, 110)], mul(c, .8), 1)
    return s
SILVER, LIME = (214, 218, 220), (214, 236, 60)
def cafe():
    w, g = (238, 234, 224), (34, 92, 66); s = Sheet(); allover(s, w, 62); collar(s, w); f = T['front']
    s.poly(f, [(34, 44), (94, 44), (108, 128), (20, 128)], g); s.line(f, [(34, 44), (46, 0)], g, 5); s.line(f, [(94, 44), (82, 0)], g, 5); s.box(f, (18, 86, 110, 128), g); s.line(f, [(34, 45), (94, 45)], mul(g, 1.5), 2)
    for n in ('left', 'right', 'back'): s.box(T[n], (0, 88, 128, 94), g)
    s.line(T['back'], [(54, 91), (40, 112)], g, 5); s.line(T['back'], [(74, 91), (86, 114)], g, 5); s.dot(T['back'], 64, 91, 6, g)
    s.box(f, (44, 92, 84, 116), mul(g, .8)); s.line(f, [(44, 93), (84, 93)], mul(g, 1.5), 1.5); s.box(f, (78, 54, 90, 62), (224, 190, 110)); s.line(f, [(56, 100), (56, 88)], (60, 90, 190), 2.5)
    p = pants((44, 44, 50))
    for side in 'RL':
        for n in ('front',): p.box(LIMB[side][n], (0, 0, 64, 46), g); p.box(LIMB[side][n], (0, 43, 64, 46), mul(g, .7))
    return s, p
def epc():
    b, o = (78, 98, 128), (238, 104, 34); s = Sheet(); allover(s, b); collar(s, b)
    for n in AROUND: s.box(T[n], (0, 14 if n in ('front', 'back') else 30, 128, 118), o)
    f, k = T['front'], T['back']; s.poly(f, [(46, 0), (82, 0), (70, 44), (64, 50), (58, 44)], b); collar(s, b); s.poly(f, [(14, 14), (22, 0), (38, 0), (34, 14)], o); s.poly(f, [(94, 14), (90, 0), (106, 0), (114, 14)], o); s.poly(k, [(16, 14), (24, 0), (104, 0), (112, 14)], o)
    bands(s, SILVER, 92, 103, LIME)
    for x in (22, 96): s.box(f, (x - 2, 0, x + 12, 90), LIME); s.box(f, (x, 0, x + 10, 90), SILVER); s.box(k, (x - 2, 0, x + 12, 90), LIME); s.box(k, (x, 0, x + 10, 90), SILVER)
    s.line(f, [(64, 48), (64, 118)], (60, 60, 60), 2); s.text(k, 65, 50, 'EPC', 24, (36, 40, 52)); s.box(f, (74, 58, 92, 70), mul(o, .8))
    p = pants((52, 62, 82)); legband(p, SILVER, 72, 80, LIME); return s, p
def fire():
    c = (62, 58, 52); s = Sheet(); allover(s, c); bands(s, SILVER, 82, 92, LIME); legband(s, SILVER, 84, 92, LIME); f, k = T['front'], T['back']
    s.box(f, (30, 0, 98, 9), mul(c, .6)); s.box(k, (30, 0, 98, 9), mul(c, .6)); s.box(f, (59, 9, 69, 128), mul(c, .7))
    for y in (22, 46, 70, 108): s.box(f, (52, y, 76, y + 5), (186, 186, 182)); s.box(f, (60, y - 1, 68, y + 6), (120, 120, 118))
    for x in (12, 82): s.box(f, (x, 100, x + 34, 122), mul(c, .78)); s.box(f, (x, 100, x + 34, 106), mul(c, 1.25))
    bands(s, SILVER, 34, 41, LIME); s.box(f, (52, 30, 76, 45), mul(c, .7)); s.box(k, (0, 31, 128, 44), c); s.box(k, (24, 46, 104, 72), c); s.text(k, 64, 58, 'FIRE', 32, LIME); s.box(k, (0, 31, 128, 34), LIME); s.box(k, (0, 34, 128, 40), SILVER)
    p = pants((58, 54, 48), shoe=(24, 24, 26)); legband(p, SILVER, 78, 88, LIME)
    for l in LIMB.values(): p.box(l['front'], (8, 44, 56, 66), mul(c, .7)); p.box(l['front'], (0, 106, 64, 112), (200, 170, 50))
    return s, p
def janitor():
    c, t = (92, 168, 172), (30, 72, 84); s = Sheet(); allover(s, c, 64); f, k = T['front'], T['back']
    s.poly(f, [(40, 0), (88, 0), (64, 30)], t); s.poly(f, [(47, 0), (81, 0), (64, 22)], (210, 226, 226)); s.box(k, (32, 0, 96, 7), t); s.line(f, [(64, 30), (64, 128)], t, 2)
    for y in (44, 66, 88, 110): s.dot(f, 69, y, 2.6, (236, 240, 240))
    for x in (14, 78): s.box(f, (x, 84, x + 36, 116), mul(c, .9)); s.box(f, (x, 84, x + 36, 89), t)
    s.box(f, (82, 40, 104, 50), (240, 240, 234)); s.box(f, (85, 44, 101, 46), (110, 120, 124)); s.text(k, 64, 46, 'CLEANING', 18, (240, 246, 246)); s.line(k, [(20, 60), (108, 60)], (240, 246, 246), 2)
    for l in LIMB.values():
        for n in AROUND: s.box(l[n], (0, 56, 64, 64), t)
    return s, pants((40, 78, 90))
def dealer():
    c, w = (34, 42, 66), (238, 238, 236); s = Sheet(); allover(s, c); f = T['front']
    s.poly(f, [(40, 0), (88, 0), (70, 74), (58, 74)], w); s.poly(f, [(58, 4), (70, 4), (68, 14), (74, 62), (64, 73), (54, 62), (60, 14)], (150, 32, 40)); s.line(f, [(56, 30), (72, 24)], (226, 180, 170), 2); s.line(f, [(56, 46), (73, 39)], (226, 180, 170), 2)
    s.poly(f, [(40, 0), (28, 0), (20, 30), (34, 34), (32, 42), (60, 78), (64, 74), (50, 40)], mul(c, 1.35)); s.poly(f, [(88, 0), (100, 0), (108, 30), (94, 34), (96, 42), (68, 78), (64, 74), (78, 40)], mul(c, 1.35))
    s.line(f, [(64, 76), (62, 128)], mul(c, .55), 1.6)
    for y in (86, 104): s.dot(f, 66, y, 3, (70, 70, 80))
    s.poly(f, [(84, 46), (100, 44), (100, 48), (84, 50)], mul(c, .6)); s.poly(f, [(87, 46), (91, 37), (95, 45)], w); s.line(T['back'], [(64, 0), (64, 128)], mul(c, .7), 1.4); s.box(T['back'], (36, 0, 92, 6), mul(c, 1.35))
    for x in (12, 84): s.box(f, (x, 96, x + 32, 103), mul(c, .78))
    for l in LIMB.values():
        for n in AROUND: s.box(l[n], (0, 108, 64, 114), w); s.box(l[n], (0, 114, 64, 128), (0, 0, 0, 0))
        s.box(l['down'], (0, 0, 64, 64), (0, 0, 0, 0))
    return s, pants((34, 42, 66))
def valet():
    c, g = (126, 24, 34), (226, 180, 84); s = Sheet(); allover(s, c); f = T['front']
    for n in ('front', 'back'): s.box(T[n], (34, 0, 94, 10), mul(c, .7)); s.box(T[n], (34, 9, 94, 12), g)
    s.line(f, [(24, 12), (54, 126)], g, 2); s.line(f, [(104, 12), (74, 126)], g, 2)
    for i in range(5): y = 26 + i * 22; s.dot(f, 31 + i * 5, y, 4, g); s.dot(f, 97 - i * 5, y, 4, g); s.line(f, [(36 + i * 5, y), (92 - i * 5, y)], g, 1.2)
    bands(s, mul(c, .7), 118, 128); s.line(T['back'], [(64, 12), (64, 118)], mul(c, .7), 1.5); s.text(T['back'], 64, 50, 'VALET', 22, g)
    for l in LIMB.values():
        for n in AROUND: s.box(l[n], (0, 92, 64, 112), mul(c, .7)); s.box(l[n], (0, 91, 64, 94), g); s.box(l[n], (0, 112, 64, 128), (240, 240, 236))
        s.box(l['down'], (0, 0, 64, 64), (240, 240, 236)); s.box(l['up'], (0, 0, 64, 64), c)
    p = pants((34, 32, 38))
    p.box(LIMB['R']['left'], (29, 0, 34, 112), g); p.box(LIMB['L']['right'], (29, 0, 34, 112), g)   # the outer side of each leg
    return s, p
def police():                                  # (for the JOBS picture) our own plain uniform: no badge, no flag
    c=(38, 50, 78); s=Sheet(); allover(s, c, sleeves=52); collar(s, c); f=T['front']
    for y in (40, 58, 76, 94): s.dot(f, 64, y, 2.2, SILVER)
    for x in (20, 80):
        s.box(f, (x, 42, x+28, 66), mul(c, .88)); s.box(f, (x, 42, x+28, 49), mul(c, 1.25))
    s.box(f, (80, 34, 110, 40), (20, 24, 34)); s.text(f, 95, 37, 'POLICE', 5, SILVER)
    s.box(T['back'], (22, 30, 106, 54), (20, 24, 34)); s.text(T['back'], 64, 42, 'POLICE', 17, SILVER)
    bands(s, (24, 26, 32), 112, 124)
    return s, pants((26, 30, 42))
def courier():                                 # the delivery driver: work polo with two bands
    c=(226, 226, 222); s=Sheet(); allover(s, c, sleeves=50, arm=(196, 62, 30)); collar(s, (196, 62, 30)); bands(s, (196, 62, 30), 84, 92)
    s.box(T['front'], (82, 40, 108, 62), mul(c, .9)); s.text(T['back'], 64, 46, 'DELIVERY', 17, (196, 62, 30))
    return s, pants((58, 66, 84))
def worn(shirt, trousers, side):
    """front or back as it sits on a body"""
    im = Image.new('RGB', (270, 300), (112, 118, 126)); skin = (204, 142, 105); d = ImageDraw.Draw(im); d.rectangle([103, 6, 165, 42], fill=skin)
    def put(src, p, at, base=None):
        c = src.crop((p[0], p[1], p[0] + p[2], p[1] + p[3]))
        if base: im.paste(base, (at[0], at[1], at[0] + p[2], at[1] + p[3]))
        im.paste(c, at, c)
    a, b = ('R', 'L') if side == 'front' else ('L', 'R')
    put(trousers, T[side], (71, 44)); put(shirt, T[side], (71, 44))
    for l, x in ((a, 5), (b, 201)): put(shirt, LIMB[l][side], (x, 44), skin)
    for l, x in ((a, 71), (b, 135)): put(trousers, LIMB[l][side], (x, 172))
    return im
if __name__ == '__main__':
    J = (cafe, epc, fire, janitor, dealer, valet, police, courier); sh = Image.new('RGB', (270 * 8, 600))
    for i, f in enumerate(J):
        s, p = f(); n = f.__name__; a = s.done(OUT + '/%s_shirt.png' % n, i); b = p.done(OUT + '/%s_pants.png' % n, i + 50); sh.paste(worn(a, b, 'front'), (i * 270, 0)); sh.paste(worn(a, b, 'back'), (i * 270, 300))
    sh.save(OUT + '/sheet.png')
