"""LightBar: the patrol car's roof bar (lightbar_sheet.jpg). 3.6 x 0.42 x 0.85 studs, pivot bottom middle, front -Z, red on -X.
Red / Blue corner colours are neutral tints: the game's Part.Color gives the colour, so code can change Color or Material alone."""
from kitlib import *

DARK, DARKER, FOOT = (74, 75, 77), (46, 47, 49), (56, 57, 59)
COLOR = dict(Base=(255, 255, 255), Red=(226, 44, 40), Blue=(44, 104, 232))


def build():
    B = Mesh('Base')
    # two feet: a wide sole that sticks out at the front and back, and a neck up to the tray (sheet C)
    for i, x in enumerate((-1.16, 1.16)):
        B.tag = 'foot%d' % i
        B.prism([(0, -.425), (0, .425), (.03, .425), (.045, .36), (.045, -.36), (.03, -.425)], 0, x - .15, x + .15, FOOT)
        B.prism([(.045, -.3), (.045, .3), (.12, .24), (.12, -.24)], 0, x - .11, x + .11, DARKER, drop=(0, 2))
    # tray: thin, with a turned-in lip along its top edges
    B.tag = 'tray'
    B.prism([(.085, -.31), (.085, .31), (.115, .38), (.185, .38), (.215, .35), (.215, -.35), (.185, -.38), (.115, -.38)], 0, -1.66, 1.66, DARK, caps='',
            cols=[DARKER, DARKER, DARK, mul(DARK, 1.35), mul(DARK, .8), mul(DARK, 1.35), DARK, DARKER], cuts=[-.6, .6])
    # end caps: slim, taken off all round (sheet A, C)
    for i, s in enumerate((-1, 1)):
        B.tag = 'cap%d' % i
        a = [(.07, -.33), (.07, .33), (.12, .415), (.2, .415), (.25, .36), (.25, -.36), (.2, -.415), (.12, -.415)]
        b = [(.1, -.3), (.1, .3), (.135, .37), (.185, .37), (.22, .33), (.22, -.33), (.185, -.37), (.135, -.37)]
        P = lambda q, x: [(x, *p) for p in q]
        x0, x1, x2 = s * 1.66, s * 1.765, s * 1.8
        F = [[P(a, x0)[k], P(a, x0)[(k + 1) % 8], P(a, x1)[(k + 1) % 8], P(a, x1)[k]] for k in range(8)] + [[P(a, x1)[k], P(a, x1)[(k + 1) % 8], P(b, x2)[(k + 1) % 8], P(b, x2)[k]] for k in range(8)] + [P(b, x2), P(a, x0)]
        B.solid(F, (s * 1.73, .16, 0), [DARKER] * 8 + [mul(DARKER, 1.5)] * 8 + [mul(DARKER, 1.15), DARKER])
    # centre block: a hoop over the lens, .05 proud of it
    B.tag = 'block'
    hoop = [(.19, -.375), (.19, .375), (.25, .375), (.42, .215), (.42, -.215), (.25, -.375)]
    B.prism(hoop, 0, -.085, .085, DARK, cols=[DARK, mul(DARK, .95), mul(DARK, 1.2), mul(DARK, 1.35), mul(DARK, 1.2), mul(DARK, .95)], drop=(0,))
    out = [B]
    # the two lens halves: sloped front, back and end, a flat top, five shallow lamp cups on each slope and one on the end
    body, cup, core, top = (.62, .5, .5), (.86, .74, .74), (1, .94, .92), (.7, .58, .58)
    y0, y1, z0, z1 = .2, .37, .325, .175
    for name, s in (('Red', -1), ('Blue', 1)):
        L = Mesh(name); L.tag = 'lens'
        swap = (lambda c: tuple(255 * k for k in c)) if name == 'Red' else (lambda c: (255 * c[2], 255 * c[1], 255 * c[0]))
        body_, cup_, core_, top_ = map(swap, (body, cup, core, top))
        xi, xo, xt = s * .05, s * 1.65, s * 1.46
        def slope(a, b, c, d, n, lo=0., hi=1.):
            """Quad a b (bottom) c d (top), counter-clockwise from outside, with n upright cups pressed .022 in, spread over lo..hi of the
            bottom edge. The top edge is lighter: the bright line a moulded lens has there."""
            a, b, c, d = map(V, (a, b, c, d)); nn = (b - a).cross(d - a).normalized(); ln = (b - a).length; e = (b - a) / ln; up = (d - a) - e * (d - a).dot(e)
            la, lb = (d - a).dot(e) / ln, 1 - (b - c).dot(e) / ln      # where the slanted ends sit at the top
            at = lambda u, v: a + e * (ln * u) + up * v
            left, right = (lambda v: la * v), (lambda v: 1 + (lb - 1) * v)
            step = (hi - lo) / n; w = .37 * step; us = [lo + (i + .5) * step for i in range(n)]; v0, v1 = .2, .82
            xs = [None] + [q for u in us for q in (u - w, u + w)] + [None]
            row = lambda v: [at(left(v), v)] + [at(x, v) for x in xs[1:-1]] + [at(right(v), v)]
            r0, r1 = row(v0), row(v1); edge = mul(body_, 1.45)
            L.face([at(0, 0), at(1, 0)] + r0[::-1], body_)
            L.face([at(right(1), 1), at(left(1), 1)] + r1, body_, cols=[edge, edge] + [body_] * len(r1))
            for i in range(0, len(r0) - 1, 2): L.face([r0[i], r0[i + 1], r1[i + 1], r1[i]], body_)
            for u in us:
                o = [at(*q) for q in ((u - w, v0), (u + w, v0), (u + w, v1), (u - w, v1))]
                k = [at(*q) - nn * .022 for q in ((u - w * .45, .38), (u + w * .45, .38), (u + w * .45, .64), (u - w * .45, .64))]
                for j in range(4): L.face([o[j], o[(j + 1) % 4], k[(j + 1) % 4], k[j]], mul(cup_, (.8, .92, 1.08, .92)[j]))
                L.face(k, core_)
        q = dict(fb=[(xi, y0, -z0), (xo, y0, -z0), (xt, y1, -z1), (xi, y1, -z1)], bb=[(xi, y0, z0), (xo, y0, z0), (xt, y1, z1), (xi, y1, z1)])
        f = q['fb'] if s < 0 else [q['fb'][1], q['fb'][0], q['fb'][3], q['fb'][2]]
        b = q['bb'] if s > 0 else [q['bb'][1], q['bb'][0], q['bb'][3], q['bb'][2]]
        # cups between the centre block (.085) and the start of the slanted end
        r = (.065 / 1.6, 1.4 / 1.6)
        slope(*f, 5, *(r if f[0][0] == xi else (1 - r[1], 1 - r[0]))); slope(*b, 5, *(r if b[0][0] == xi else (1 - r[1], 1 - r[0])))
        e = [(xo, y0, z0), (xo, y0, -z0), (xt, y1, -z1), (xt, y1, z1)]
        slope(*(e if s > 0 else [e[1], e[0], e[3], e[2]]), 1, .3, .7)
        t = [(xi, y1, -z1), (xt, y1, -z1), (xt, y1, z1), (xi, y1, z1)]
        L.face(t[::-1] if s > 0 else t, top_)
        c = [(xi, y0, -z0), (xi, y0, z0), (xi, y1, z1), (xi, y1, -z1)]
        L.face(c if s > 0 else c[::-1], body_)
        out.append(L)
    bake(out, out, .5, k=.8, cap=.42)
    return out


LOOK = dict(Base=(.45, .5), Red=(.22, 0), Blue=(.22, 0))
WORLD = ((.55, .57, .6), .7)
VIEWS = [('front', (0, .21, -9), (0, .21, 0), 0, 4.1, (), (1400, 360)), ('back', (0, .21, 9), (0, .21, 0), 0, 4.1, (), (1400, 360)), ('side', (9, .21, 0), (0, .21, 0), 0, 1.3, (), (900, 420)),
         ('threequarter', (-2.6, 1.7, -3.4), (-.1, .1, 0), 50, 0, (), (1400, 780)), ('top', (0, 9, .001), (0, 0, 0), 0, 4.1, (), (1400, 420)), ('close', (-1.5, .8, -1.4), (-.7, .25, 0), 45, 0, (), (1100, 700)), ('under', (2.2, -1.1, -2.6), (0, .2, 0), 45, 0, (), (1100, 600))]


def lights(area, point):
    area((-3, 5, -4), (0, 0, 0), 3, 330); area((4, 3, 3), (0, 0, 0), 4, 160, (.85, .92, 1))
