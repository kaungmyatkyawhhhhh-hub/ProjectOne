"""glyphs.py: the pressed letters of a Myanmar plate, drawn as strokes (27 Dec 2026, owner: "it look like its just a flat
paper with license plate numbers instead of a license plate"). Sizes read off the real photos in sheet/ (private_black.jpg,
hire_red.jpg; Jan CZ, CC BY-SA 4.0): 2.59 pixels per mm, big letters 80.5 x 41 mm with a 9.8 mm stroke. Our own drawing, no
font file. u, v = 0..1 over the middle line of the strokes (v up); a stroke's ends reach the letter's edge.

    poly(ch, w, h, t) -> shapely polygon in mm, middle of the letter at 0,0        python glyphs.py -> the gate against the photos"""
import math
from shapely.geometry import LineString, Polygon, box
from shapely.ops import unary_union
from shapely import affinity

SEG = 5      # straight pieces in a quarter turn


def arc(cx, cy, rx, ry, a0, a1):
    n = max(2, round(abs(a1 - a0) / 90 * SEG))
    return [(cx + rx * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + ry * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


S = .205     # height of a round end as a share of the letter's height (a half circle as wide as the letter)
X = 'x'      # this end runs on to the letter's edge
G = {
    '0': [('o', arc(.5, 1 - S, .5, S, 0, 180) + arc(.5, S, .5, S, 180, 360))],
    '1': [((X, X), [(.62, 0), (.62, 1)]), (('', ''), [(.10, .775), (.42, .90), (.62, 1.0)])],
    '2': [(('', X), arc(.5, 1 - S, .5, S, 200, -8) + [(.96, .69), (.84, .59), (.62, .46), (.36, .325), (.15, .20), (.04, .10), (.0, .0), (1.0, .0)])],
    '3': [(('', ''), arc(.47, .775, .47, .225, 180, -90)), (('', ''), [(.22, .55), (.47, .55)]), (('', ''), arc(.5, .275, .5, .275, 90, -178))],
    '4': [((X, X), [(.80, 1), (.80, 0)]), (('', ''), [(.80, 1.045), (.0, .205), (.5, .205)]), (('', X), [(.0, .205), (1.0, .205)])],
    '5': [(('', ''), [(.93, 1), (.12, 1), (.06, .50)]), (('', ''), arc(.49, .30, .51, .30, 146, -164))],
    '6': [(('', ''), arc(.5, 1 - S, .5, S, -4, 180) + [(.0, S)]), ('o', arc(.5, .60 - S, .5, S, 0, 180) + arc(.5, S, .5, S, 180, 360))],
    '7': [((X, X), [(0, 1), (.98, 1), (.34, 0)])],
    '8': [('o', arc(.5, 1 - .20, .44, .20, 0, 180) + arc(.5, .555 + .17, .44, .17, 180, 360)), ('o', arc(.5, .555 - .19, .5, .19, 0, 180) + arc(.5, S, .5, S, 180, 360))],
    'A': [((X, X), [(0, 0), (.5, 1.06), (1, 0)]), (('', ''), [(.12, .27), (.88, .27)])],
    'B': [('o', [(.02, 0), (.02, 1), (.5, 1)] + arc(.5, .775, .43, .225, 90, -90) + [(.02, .55)] ), ('o', [(.02, .55), (.5, .55)] + arc(.5, .275, .5, .275, 90, -90) + [(.02, 0)])],
    'C': [(('', ''), arc(.5, 1 - S, .5, S, 0, 180) + arc(.5, S, .5, S, 180, 360))],
    'D': [('o', [(.02, 0), (.02, 1), (.4, 1)] + arc(.45, .74, .55, .26, 90, 0) + arc(.45, .26, .55, .26, 0, -90) + [(.4, 0)])],
    'E': [((X, X), [(.98, 1), (.03, 1), (.03, 0), (.98, 0)]), (('', ''), [(.03, .53), (.88, .53)])],
    'F': [((X, X), [(1, 1), (.03, 1), (.03, 0)]), (('', ''), [(.03, .51), (.86, .51)])],
    'G': [(('', ''), arc(.5, 1 - S, .5, S, 4, 180) + arc(.5, S, .5, S, 180, 360) + [(1, .46), (.52, .46)])],
    'H': [((X, X), [(.03, 0), (.03, 1)]), ((X, X), [(.97, 0), (.97, 1)]), (('', ''), [(.03, .52), (.97, .52)])],
    'J': [((X, ''), [(.93, 1), (.93, S)] + arc(.45, S, .48, S, 0, -172))],
    'K': [((X, X), [(.03, 0), (.03, 1)]), ((X, X), [(.97, 1), (.10, .40)]), ((X, X), [(.34, .565), (1.0, 0)])],
    'L': [((X, X), [(.05, 1), (.05, 0), (1, 0)])],
    'M': [((X, X), [(0, 0), (0, 1)]), ((X, X), [(1, 0), (1, 1)]), ((X, X), [(.03, 1), (.5, .20), (.97, 1)])],
    'N': [((X, X), [(.02, 0), (.02, 1)]), ((X, X), [(.98, 0), (.98, 1)]), ((X, X), [(.05, 1), (.95, 0)])],
    'P': [((X, ''), [(.03, 0), (.03, 1), (.5, 1)] + arc(.5, .74, .5, .26, 90, -90) + [(.03, .48)])],
    'Q': [('o', arc(.5, 1 - S, .5, S, 0, 180) + arc(.5, S, .5, S, 180, 360)), (('', X), [(.56, .27), (1.0, -.02)])],
    'R': [((X, ''), [(.03, 0), (.03, 1), (.5, 1)] + arc(.5, .755, .47, .245, 90, -90) + [(.03, .51)]), ((X, X), [(.48, .53), (1.0, 0)])],
    'S': [(('', ''), arc(.5, .765, .47, .235, 12, 270)), (('', ''), arc(.5, .265, .5, .265, 90, -168))],
    'T': [((X, X), [(0, 1), (1, 1)]), ((X, X), [(.5, 1), (.5, 0)])],
    'U': [((X, X), [(0, 1)] + arc(.5, S, .5, S, 180, 360) + [(1, 1)])],
    'V': [((X, X), [(0, 1), (.5, -.05), (1, 1)])],
    'W': [((X, X), [(-.03, 1), (.22, -.03), (.5, .72), (.78, -.03), (1.03, 1)])],
    'X': [((X, X), [(0, 0), (1, 1)]), ((X, X), [(0, 1), (1, 0)])],
    'Y': [((X, X), [(0, 1), (.5, .47), (1, 1)]), (('', X), [(.5, .50), (.5, 0)])],
    'Z': [((X, X), [(0, 1), (.97, 1), (.03, 0), (1, 0)])],
}
G['9'] = [(k, [(1 - u, 1 - v) for u, v in p]) for k, p in G['6']]
G['-'] = 'dash'


def poly(ch, w, h, t):
    if ch == '-':
        return box(-w * .27, -t * .52, w * .27, t * .52).buffer(-1).buffer(1, quad_segs=2)
    a, b = w - t, h - t
    out = []
    for ends, pts in G[ch]:
        P = [((u - .5) * a, (v - .5) * b) for u, v in pts]
        P = [p for i, p in enumerate(P) if i == 0 or math.dist(p, P[i - 1]) > .05]
        if ends == 'o':
            out.append(LineString(P + P[:1] + P[1:2]).buffer(t / 2, cap_style='flat', join_style='mitre', mitre_limit=2.2))
            continue
        for k, i, j in ((0, 0, 1), (1, -1, -2)):
            if ends[k] == X:
                d = math.dist(P[i], P[j])
                P[i] = tuple(p + (p - q) / d * t for p, q in zip(P[i], P[j]))
        out.append(LineString(P).buffer(t / 2, cap_style='flat', join_style='mitre', mitre_limit=2.2))
    g = unary_union(out).intersection(box(-w / 2, -h / 2, w / 2, h / 2))
    # (corners stay corners: the pressed edge itself is the soft part, build.py)
    g = g.simplify(t * .03)
    if g.geom_type != 'Polygon':
        g = max(g.geoms, key=lambda q: q.area)
    return Polygon(g.exterior, [i for i in g.interiors if Polygon(i).area > t * t * .15])


BIG, SMALL = (41., 80.5, 9.8), (23.5, 36., 6.4)     # width, height, stroke in mm


def gate():
    """Each letter of the two photos against ours: overlap of the shapes, moved at most 3 mm, never scaled."""
    import numpy as np
    from PIL import Image, ImageDraw
    from scipy import ndimage as nd
    K, res, sheet = 2.59, {}, Image.new('RGB', (0, 0))
    tiles = []
    for f, ly, chars in (('private_black', 288, {'9': 151, 'F': 278, '2': 468, '4': 590, '8': 707, '6': 833}), ('hire_red', 292, {'8': 148, 'L': 273, '1': 463, '4': 578, '9': 698, '3': 814})):
        im = np.asarray(Image.open(f'{HERE}/sheet/{f}.jpg').convert('RGB')).astype(float)
        light = im.min(axis=2) > (105 if f == 'private_black' else 120)
        light = nd.binary_closing(nd.binary_opening(light, iterations=1), iterations=3)
        for c, x in chars.items():
            cut = light[ly - 125:ly + 125, x - 62:x + 62]
            lab, n = nd.label(cut)
            sz = nd.sum(cut, lab, range(1, n + 1))
            real = nd.binary_fill_holes(lab == 1 + int(np.argmax(sz))) if c in 'FL1234' and c != '4' else lab == 1 + int(np.argmax(sz))
            m = Image.new('L', (124, 250)); d = ImageDraw.Draw(m); g = poly(c, *BIG)
            T = lambda R: [(62 + p[0] * K, 125 - p[1] * K) for p in R.coords]
            d.polygon(T(g.exterior), fill=255)
            for h in g.interiors: d.polygon(T(h), fill=0)
            ours = np.asarray(m) > 128
            best = max(((lambda o: (np.logical_and(o, real).sum() / np.logical_or(o, real).sum(), dx, dy, o))(nd.shift(ours, (dy, dx), order=0)) for dx in range(-8, 9, 2) for dy in range(-8, 9, 2)), key=lambda q: q[0])
            res[f'{f[:3]} {c}'] = round(float(best[0]), 3)
            t = np.zeros((250, 124, 3), np.uint8); t[..., 0] = real * 255; t[..., 1] = best[3] * 255; t[..., 2] = (real & best[3]) * 255
            tiles.append(Image.fromarray(t))
    s = Image.new('RGB', (124 * 6, 500))
    for i, t in enumerate(tiles): s.paste(t, (i % 6 * 124, i // 6 * 250))
    s.save(f'{HERE}/gate_letters.png')
    print(res, 'mean', round(sum(res.values()) / len(res), 3), '| red = only the photo, green = only ours')
    A = Image.new('RGB', (70 * 18, 2 * 150), (12, 12, 13)); d = ImageDraw.Draw(A)
    for i, c in enumerate('0123456789ABCDEFGHJKLMNPQRSTUVWXYZ-'):
        g = poly(c, *BIG); ox, oy = 35 + i % 18 * 70, 75 + i // 18 * 150
        d.polygon([(ox + p[0] * 1.5, oy - p[1] * 1.5) for p in g.exterior.coords], fill=(230, 230, 228))
        for h in g.interiors: d.polygon([(ox + p[0] * 1.5, oy - p[1] * 1.5) for p in h.coords], fill=(12, 12, 13))
    A.save(f'{HERE}/letters.png')


import os
HERE = os.path.dirname(os.path.abspath(__file__)).replace('\\', '/')
if __name__ == '__main__':
    gate()
