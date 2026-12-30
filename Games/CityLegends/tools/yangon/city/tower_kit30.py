"""tower_kit30.py (31 Dec 2026): shared parts for Yangon's condo towers (Diamond Inya, Inno City, Golden City, Crystal).

    K = Kit(seed)                       collects meshes; K.write(prefix, glb, place.json, extra) saves them
    e = Edge(K, p, q, inside)           a wall line in WORLD studs; u = along p -> q, d = outwards, y = up
    K.balcony(e, u0, u1, y, F, white)   one floor of one column: windows set back, slab, glass rail, the white piece
    K.strip(e, u0, u1, floors, y_of, F, pattern)     a whole column: pattern = where the white piece sits on every floor
    K.rooms / K.opening / K.slot / K.house / K.tiny / K.shrub     the other pieces
    K.plan_lights()                     lit rooms in short uneven rows, warm and cool (call last)
Meshes: FAC windows + rails (atlas, see tower_tex30.py), LTW / LTC the same rooms when lit (warm / cool), WHT plain paint tinted
by corner colour, GRY stained grey wall (picture times corner colour), POD foot and sign pictures, GRN leaves.
Real depth only for slots, balconies and ledges, the rest is a picture: about 23 triangles a floor and column."""
import json, math, os, random
import numpy as np
from glb import Mesh, write_glb

WHITE, SLAB, SHADE, ROOF = (232, 232, 228), (222, 223, 220), (104, 108, 118), (188, 178, 158)
G1, G2, DARK = (255, 255, 255), (196, 200, 208), (52, 56, 64)       # tints on the grey wall picture
COLS, ROWS, RH = 4, 6, .125                                         # rooms in the atlas; every row is 1/8 high
RAIL, RAIL2, OPEN, PLAIN = [(6 + i / 2) / 8 for i in range(4)]      # full-width rows under them, 1/16 high, repeat in u
WALL = 62.0                                                        # studs across one repeat of the wall picture


class Edge:
    def __init__(s, K, p, q, inside):
        s.K, s.p, s.L = K, np.array(p, float), math.dist(p, q)
        s.u = (np.array(q, float) - s.p) / s.L
        n = np.array([-s.u[1], s.u[0]])
        s.n = n if np.dot(np.array(inside) - s.p, n) < 0 else -n
        s.U, s.N = np.array([s.u[0], 0, s.u[1]]), np.array([s.n[0], 0, s.n[1]])

    def P(s, u, d, y):
        v = s.p + s.u * u + s.n * d
        return (v[0], y, v[1])

    def face(s, k, u0, u1, d, y0, y1, uv=None, rgb=(255, 255, 255)):
        if uv is None and k == "GRY": uv = [(a / WALL, -b / WALL) for a, b in ((u0, y0), (u1, y0), (u1, y1), (u0, y1))]
        s.K.quad(k, s.P(u0, d, y0), s.P(u1, d, y0), s.P(u1, d, y1), s.P(u0, d, y1), s.N, uv, rgb)

    def side(s, k, u, d0, d1, y0, y1, sign, rgb=(255, 255, 255)):
        uv = [(d0 / WALL, -y0 / WALL), (d1 / WALL, -y0 / WALL), (d1 / WALL, -y1 / WALL), (d0 / WALL, -y1 / WALL)]
        s.K.quad(k, s.P(u, d0, y0), s.P(u, d1, y0), s.P(u, d1, y1), s.P(u, d0, y1), s.U * sign, uv, rgb)

    def flat(s, k, u0, u1, d0, d1, y, up=1, rgb=(255, 255, 255)):
        uv = [(a / WALL, b / WALL) for a, b in ((u0, d0), (u1, d0), (u1, d1), (u0, d1))]
        s.K.quad(k, s.P(u0, d0, y), s.P(u1, d0, y), s.P(u1, d1, y), s.P(u0, d1, y), (0, up, 0), uv, rgb)

    def box(s, k, u0, u1, d0, d1, y0, y1, faces="fkse tb", rgb=(255, 255, 255)):
        """f front, k back, s start, e end, t top, b bottom"""
        if "f" in faces: s.face(k, u0, u1, d1, y0, y1, None, rgb)
        if "k" in faces:
            s.K.quad(k, s.P(u0, d0, y0), s.P(u1, d0, y0), s.P(u1, d0, y1), s.P(u0, d0, y1), -s.N, None, rgb)
        if "s" in faces: s.side(k, u0, d0, d1, y0, y1, -1, rgb)
        if "e" in faces: s.side(k, u1, d0, d1, y0, y1, 1, rgb)
        if "t" in faces: s.flat(k, u0, u1, d0, d1, y1, 1, rgb)
        if "b" in faces: s.flat(k, u0, u1, d0, d1, y0, -1, rgb)


class Kit:
    def __init__(s, seed=30):
        s.M, s.rng, s.room = {}, random.Random(seed), {}
        s.lit_share, s.cool_share = .15, .3

    def quad(s, k, a, b, c, d, n, uv=None, rgb=(255, 255, 255)):
        """a b c d round the face, n = the side that shows"""
        a, b, c, d = [np.array(p, float) for p in (a, b, c, d)]
        uv = uv or [(0, 1), (1, 1), (1, 0), (0, 0)]
        if np.dot(np.cross(b - a, c - a) + np.cross(c - a, d - a), n) < 0: a, b, c, d = d, c, b, a; uv = uv[::-1]
        s.M.setdefault(k, Mesh()).quad(tuple(a), tuple(b), tuple(c), tuple(d), *uv, rgb)

    # ---------------------------------------------------------------- windows
    def rooms(s, e, u0, u1, d, y0, y1, key=None, n=None, kinds=range(COLS * ROWS)):
        """a row of rooms; drawn by plan_lights(), which decides who is at home"""
        n = n or max(1, round((u1 - u0) / 13.5)); w = (u1 - u0) / n
        row = s.room.setdefault((id(e), round(y0, 1)), [])
        for i in range(n): row.append((e, u0 + i * w, u0 + i * w + w, d, y0, y1, s.rng.choice(list(kinds))))

    def plan_lights(s):
        for key in sorted(s.room, key=lambda k: (k[1], s.room[k][0][1], s.room[k][0][0].L)):
            row = sorted(s.room[key], key=lambda r: r[1]); on, left = None, 0
            for e, u0, u1, d, y0, y1, c in row:
                if left <= 0:
                    left = s.rng.choice((1, 1, 1, 2, 2, 3))
                    on = None
                    if s.rng.random() < s.lit_share: on = "LTC" if s.rng.random() < s.cool_share else "LTW"
                left -= 1
                x, r = c % COLS, c // COLS; q = .002
                e.face(on or "FAC", u0, u1, d, y0, y1, [(x / COLS + q, (r + 1) * RH - q), ((x + 1) / COLS - q, (r + 1) * RH - q),
                                                       ((x + 1) / COLS - q, r * RH + q), (x / COLS + q, r * RH + q)])

    def band(s, e, u0, u1, d, y0, y1, row, per=40.0):
        """a repeating strip of the atlas: RAIL, RAIL2, OPEN, PLAIN"""
        q = .003
        e.face("FAC", u0, u1, d, y0, y1, [(u0 / per, row + .0625 - q), (u1 / per, row + .0625 - q), (u1 / per, row + q), (u0 / per, row + q)])

    # ---------------------------------------------------------------- one floor of one column
    def balcony(s, e, u0, u1, y, F, white=None, depth=4.5, step=None, windows=True, out=1.3, slab=SLAB, row=RAIL, th=1.0):
        """white = (from, to) as shares of the column. step = share after which the slab stands .8 further back"""
        w = u1 - u0
        if windows: s.rooms(e, u0, u1, -depth, y, y + F)
        cut = [(u0, u1, 0)] if step is None else [(u0, u0 + w * step, 0), (u0 + w * step, u1, -.8)]
        for a, b, d in cut:
            e.box("WHT", a, b, -depth, d, y - th, y, "ftb", slab)
        wa, wb = (max(u0 + white[0] * w, u0 + .1), min(u0 + white[1] * w, u1 - .1)) if white else (u1, u1)
        for a, b in ((u0, wa), (wb, u1)):
            for c0, c1, d in cut:
                a1, b1 = max(a, c0), min(b, c1)
                if b1 - a1 > .6: s.band(e, a1, b1, d - .3, y, y + 3.4, row)
        if white:
            e.box("WHT", wa, wb, .35, out, y - th - .25, y + 2.5, "fktb", WHITE)              # the low solid front
            for a, b in ((wa, wa + 1.0), (wb - 1.0, wb)):                                      # its two taller ends
                e.box("WHT", a, b, -2.6, out + .06, y - th - .31, y + 5.4, "fset", WHITE)

    def strip(s, e, u0, u1, floors, y_of, F, pattern, **kw):
        """floors: numbers; pattern: {floor: (from, to)} or a list that repeats; mix 3 to 4 lists on one building"""
        for f in floors:
            p = pattern.get(f) if isinstance(pattern, dict) else pattern[f % len(pattern)]
            s.balcony(e, u0, u1, y_of(f), F, p, **kw)

    def opening(s, e, u0, u1, y, F, holes, depth=4.5, front=-.9, tint=G2):
        """an open or service floor: grey wall with dark holes [(from, to), ...] in shares"""
        u0, u1 = u0 + .08, u1 - .08; w, x = u1 - u0, u0
        e.box("GRY", u0, u1, -depth, front, y - .6, y + F * .2, "ftb", tint); e.face("GRY", u0, u1, front, y + F * .86, y + F - 1, None, tint)
        for a, b in list(holes) + [(1, 1)]:
            a, b = u0 + a * w, u0 + b * w
            if a - x > .1: e.box("GRY", x, a, -depth, front, y + F * .2, y + F * .86, "fse", tint)
            x = b
        s.band(e, u0, u1, -depth, y, y + F, OPEN)

    def slot(s, e, u0, u1, y0, y1, F, depth=16.0, beam=-1.4, h=2.0, tint=DARK):
        """a deep dark joint from foot to roof with a thin beam on every floor"""
        e.face("GRY", u0, u1, -depth, y0, y1, None, tint)
        e.flat("GRY", u0, u1, -depth, -.2, y1 - .1, -1, tint)
        e.side("GRY", u0, -depth, -.6, y0, y1, 1, tint); e.side("GRY", u1, -depth, -.6, y0, y1, -1, tint)
        for k in range(int((y1 - y0) / F)): e.box("GRY", u0, u1, beam - 1.6, beam, y1 - k * F - h, y1 - k * F, "ftb", G2)

    def tiny(s, e, u, d, y, w=1.7, h=1.5):
        """a very small bathroom window with a sill"""
        e.face("GRY", u - w / 2, u + w / 2, d + .06, y, y + h, None, DARK); e.box("WHT", u - w / 2 - .3, u + w / 2 + .3, d, d + .5, y - .5, y - .1, "ftb", SLAB)

    # ---------------------------------------------------------------- roofs
    def house(s, e, u0, u1, d0, d1, y, h, glass="f", over=1.4, wall=WHITE, roof=ROOF):
        """a small roof house: white frame, dark window on the named sides, a flat overhanging lid"""
        e.box("WHT", u0, u1, d0, d1, y, y + h, "fkse", wall)
        if "f" in glass: s.rooms(e, u0 + 1.2, u1 - 1.2, d1 + .06, y + .8, y + h - 1.2)
        e.box("WHT", u0 - over, u1 + over, d0 - over, d1 + over, y + h + .02, y + h + 1.0, "fkseb", wall); e.flat("WHT", u0 - over, u1 + over, d0 - over, d1 + over, y + h + 1.0, 1, roof)

    def shrub(s, e, u, d, y, r, h):
        """a small roof tree: an uneven low ball of leaves"""
        n = 6; c = np.array(e.P(u, d, y)); rings = []
        for t, k in ((0, .35), (.4, 1), (.8, .7)):
            rings.append([c + np.array([math.cos(a) * r * k * q, h * t, math.sin(a) * r * k * q]) for a, q in ((2 * math.pi * i / n + t, s.rng.uniform(.75, 1.2)) for i in range(n))])
        top = c + np.array([0, h, 0])
        for i in range(n):
            j = (i + 1) % n; g = s.rng.randint(170, 255)
            for A, B in zip(rings, rings[1:]):
                m = (A[i] + B[j]) / 2 - c; m[1] = 0; s.quad("GRN", A[i], A[j], B[j], B[i], m, None, (g, g, g))
            m = rings[2][i] - c; s.M["GRN"].tri(*[tuple(p) for p in ((rings[2][j], rings[2][i], top) if np.cross(rings[2][i] - rings[2][j], top - rings[2][j])[1] > 0 else (rings[2][i], rings[2][j], top))], (0, 1), (1, 1), (.5, 0), (g, g, g))

    # ---------------------------------------------------------------- write
    def write(s, prefix, glb, place, extra):
        out, named = dict(extra, new=[]), []
        for k, m in sorted(s.M.items()):
            lo, hi = m.box(); n = prefix + "_" + k; named.append((n, m))
            out["new"].append(dict(n=n, k=k, c=[round((a + b) / 2, 3) for a, b in zip(lo, hi)], s=[round(b - a, 3) for a, b in zip(lo, hi)], t=m.tris))
        os.makedirs(os.path.dirname(glb), exist_ok=True); write_glb(glb, named, prefix)
        json.dump(out, open(place, "w"), indent=1)
        print({p["k"]: p["t"] for p in out["new"]}, "triangles", sum(p["t"] for p in out["new"]), "meshes", len(named))
        return out
