"""Grille with the double blade, the wire nets, the lip and the light strips of the side intakes (photos: front, front34_red)."""
import numpy as np
from .lib import *
from .wrap import *

def yg(x, z): return -2.318 + .150 * (np.abs(x) / .5) ** 1.4 + .15 * (np.asarray(z) - .62)
FRAME = [[0, .741], [.25, .732], [.50, .708], [.520, .690], [.462, .555], [.42, .528], [.25, .508], [0, .490]]

def net(f, poly, w=.052, h=.0235, thick=.0032, phase=0.):
    """a wire net like the real one: two families of wavy wires, cells w x h, clipped to poly; f(x, z, lift) -> points on the net's surface"""
    lo, hi = poly.min(0), poly.max(0); out = []
    for s in (1, -1):
        n0, n1 = int(np.floor((lo[0] - (hi[1] - lo[1]) * w / h) / w)) - 1, int(np.ceil((hi[0] + (hi[1] - lo[1]) * w / h) / w)) + 1
        for i in range(n0, n1):
            m = int(np.ceil((hi[1] - lo[1]) / h * 2 * 4)); k = np.arange(m + 1) / 8; z = lo[1] + k * h + .0021 * np.sin(4 * np.pi * k); x = (i + .5 + phase) * w + s * k * w; p = np.stack([x, z], 1); fine = np.stack([np.interp(np.arange(m * 4 + 1) / 4, np.arange(m + 1), p[:, c]) for c in (0, 1)], 1); k = inside(fine, poly)
            if k.sum() < 3: continue
            e = np.flatnonzero(np.diff(np.r_[False, k, False].astype(int))); 
            for a, b in zip(e[::2], e[1::2]):
                j = np.unique(np.r_[a, np.arange(int(np.ceil(a / 4)) * 4, b, 4), b - 1]); q = fine[j]
                if len(q) < 2: continue
                t = unit(np.gradient(q, axis=0)); d = np.stack([-t[:, 1], t[:, 0]], 1) * thick / 2; V = np.array([f(*(q + d).T, 0.), f(*q.T, thick * .55 + (.0006 if s > 0 else 0)), f(*(q - d).T, 0.)]); out.append(loft(V, 70, ref=V[1].mean(0) - (V[1] - V[0]).mean(0) * 40))
    return join(*out)
def sheet(f, poly, step=(.03, .03), lift=0.):
    v, t = fill(poly, [], step); P = f(v[:, 0], v[:, 1], lift)[t]; return P

def build(G, split, add, STEP):
    sk, I = STEP["SK"], STEP["INFO"]; D = lambda q: q
    fg = lambda x, z, l: np.stack([x, yg(x, z) + .030 - l, np.asarray(z) + 0 * x], -1); half = round_poly(np.array(FRAME), [0, 0, .01, .01, .03, .03, 0, 0]); full = np.concatenate([half, (half * [-1, 1])[::-1][1:-1]]); full = dense(full, .02)
    front_side = lambda P: P if facen(P)[:, 1].sum() < 0 else P[:, ::-1]
    add("Body_Net", net(fg, full)); add("Body_Dark", smooth(front_side(sheet(fg, full, lift=-.045)), 80))
    g0, g1 = full + unit(full - [0, .615]) * .012, full + unit(full - [0, .615]) * .008; add("Body_Dark", loft(np.array([fg(g0[:, 0], g0[:, 1], .030), fg(g1[:, 0], g1[:, 1], -.050)]), 60, closed_v=True, flip=False))
    # the double blade: two thin wings, one over the other
    x = np.linspace(.090, .487, 22)
    for z in (.6225, .6040):
        pr = np.array([(-.013, .0010), (-.012, .0045), (-.006, .0072), (.004, .0080), (.016, .0060), (.022, .0020), (.022, -.0020), (.016, -.0060), (.004, -.0080), (-.006, -.0072), (-.012, -.0045), (-.013, -.0010)]); path = np.stack([x, yg(x, z), 0 * x + z], 1); add("Body_Chrome", both(sweep(path, pr, deg=50)))
    # a plain round piece where the maker's sign was
    c = np.array([0, yg(0, .612) + .002, .612]); n = unit(np.array([0, -1, .15])); e1, e2 = np.array([1., 0, 0]), unit(np.cross([1., 0, 0], n)); a = np.linspace(0, 2 * np.pi, 72, endpoint=False); circ = lambda r, d: c + n * d + r * (np.cos(a)[:, None] * e1 + np.sin(a)[:, None] * e2); b = np.linspace(0, 2 * np.pi, 12, endpoint=False)
    tor = lambda R, r, d: loft(np.array([circ(R + r * np.cos(q), d + r * np.sin(q)) for q in b]), 60, closed_u=True, closed_v=True)
    def out(q, ctr): 
        k = (q[1] * (q[0] - ctr)).sum(); return q if k > 0 else [q[0][:, ::-1], -q[1][:, ::-1], q[2][:, ::-1]]
    T = [loft(np.array([circ(R + r * np.cos(q), d + r * np.sin(q)) for q in np.append(b, 2 * np.pi)]), 60, closed_v=True) for R, r, d in ((.0960, .0085, .004), (.046, .0022, .0075))]
    for q, (R, d) in zip(T, ((.096, .004), (.046, .0075))):
        m = q[0].mean(1) - c - n * d; m = m - (m @ n)[:, None] * n; ctr = c + n * d + unit(m) * R
        if (facen(q[0]) * (q[0].mean(1) - ctr)).sum() < 0: q[:] = [q[0][:, ::-1], -q[1][:, ::-1], q[2][:, ::-1]]
        add("Body_Chrome", q)
    V = np.array([circ(r, .008 - .010 * (r / .092) ** 2) for r in (.001, .02, .04, .06, .078, .092)]); add("Body_Trim2", loft(V, 80, closed_v=True, ref=c - n)); V = np.array([circ(.1, -.004), circ(.085, -.034)]); add("Body_Trim2", loft(V, 60, closed_v=True, ref=c - n * .02))
    # lower opening: net, dark behind it, black lip
    fs = lambda dep: (lambda u, z, l: sk.at(u, z) - sk.nor(u, z) * (dep - l)); cen = I["cen"]; cen = cen[cen[:, 1] > .246]; low = np.concatenate([cen + [0, .006], [[0, .246]]]); low[:-2, 0] += .004; poly = np.concatenate([low[:-1], (low * [-1, 1])[::-1][1:-1]]); poly = np.concatenate([cen + [.004, .004], ((cen + [.004, .004]) * [-1, 1])[::-1][1:]])
    add("Body_Net", net(fs(.038), poly, phase=.0)); add("Body_Dark", smooth(front_side(sheet(fs(.085), dense(poly, .03))), 80))
    u1 = float(sk.u_of_x(.584, .235)); u = np.linspace(-u1, u1, 90); V = []
    for o, z in ((-.075, .2580), (-.024, .2565), (-.014, .2535), (-.0085, .2470), (-.006, .2380), (-.0060, .2270), (-.009, .2170), (-.016, .2095), (-.034, .2050), (-.17, .2030)): V.append(sk.at(u, 0 * u + max(z, .20)) * [1, 1, 0] + [0, 0, z] + (sk.nor(u, 0 * u + .24) * [1, 1, 0]) * o)
    add("Body_Trim2", loft(np.array(V), 45, ref=[0, -1.9, .24]))
    # side intakes: net, dark, strip of lights
    h = I["hole"]; add("Body_Net", both(net(fs(.046), h + unit(h - h.mean(0)) * .004))); add("Body_Dark", both(smooth(front_side(sheet(fs(.058), dense(h + unit(h - h.mean(0)) * .012, .03))), 80)))
    d = I["drl"]; top = lambda s: d[0] + (d[1] - d[0]) * s; bot = lambda s: d[3] + (d[2] - d[3]) * s; pt = lambda s, k: sk.xz(np.atleast_2d(top(s) * (1 - k) + bot(s) * k))[0]
    s = np.linspace(0.01, .99, 30); row = lambda k, o: (lambda q: sk.at(q[:, 0], q[:, 1]) + sk.nor(q[:, 0], q[:, 1]) * o)(np.array([pt(a, k) for a in s])); inn = np.array([.7, -1.7, .38])
    add("Body_Trim2", both(loft(np.array([row(-.05, -.05), row(-.05, -.0035), row(.02, -.0025), row(.09, -.0035), row(.10, -.016), row(.90, -.016), row(.91, -.0035), row(1.0, -.0025), row(1.07, -.0035), row(1.10, -.012), row(1.02, -.050)]), 40, ref=inn)))
    add("SeeThrough_Lens", both(loft(np.array([row(k, -.0045 + .0012 * np.sin(np.pi * k)) for k in (.09, .3, .5, .7, .91)]), 60, ref=inn)))
    for i in range(7):
        a, b = .035 + i * .134, .035 + i * .134 + .118; s = np.linspace(a, b, 4); add("LampFx_Drl", both(loft(np.array([row(.20, -.0155), row(.24, -.0085), row(.76, -.0085), row(.80, -.0155)]), 40, ref=inn)))
    # what the number plate sits on, in the opening's upper half (the game hangs the plate there)
    y0 = float(sk.at(np.float64(0), np.float64(.425))[1]); pr = rrect(.335, .104, .008, 4); add("Body_Trim", loft(np.array([np.stack([pr[:, 0] * k, 0 * pr[:, 0] + y, pr[:, 1] * k + .388], 1) for y, k in ((y0 + .050, 1), (y0 - .003, 1), (y0 - .005, .985))]), 40, closed_v=True, ref=[0, y0 + .02, .388]))
    c = np.stack([pr[:, 0] * .985, 0 * pr[:, 0] + y0 - .005, pr[:, 1] * .985 + .388], 1); P = np.stack([np.repeat(c.mean(0)[None], len(c), 0), c, np.roll(c, -1, 0)], 1); add("Body_Trim", piece(front_side(P))); STEP["plate_front"] = (y0 - .006, .388)
