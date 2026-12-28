"""The AMG bumper: three net intakes, two chrome guards, the lower guard plate and the plain number plate holder."""
from front import *
PLAN = catmull([(-.02, -2.196), (.20, -2.194), (.40, -2.186)], 6)
PLAN = np.vstack([PLAN[1:], [(.50, -2.178)], rounded([(.55, -2.172, 0), (.788, -2.118, .078), (.852, -2.030, .16), (.878, -1.880, 0)], n=8)[:]])
PLAN = np.vstack([[(0, -2.1962), (.03, -2.1961)], PLAN[PLAN[:, 0] > .05]]); _s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(PLAN, axis=0), axis=1))]
def U(x): return float(np.interp(x, PLAN[:, 0], _s))
RB = .016
def bump(u, v):
    u, v = np.broadcast_arrays(np.asarray(u, float), np.asarray(v, float)); s = np.sign(u)+(u == 0); a = np.abs(u); pt = lambda q: np.stack([np.interp(q, _s, PLAN[:, 0]), np.interp(q, _s, PLAN[:, 1])], -1)
    p, d = pt(a), pt(np.minimum(a+.006, _s[-1]))-pt(np.maximum(a-.006, 0)); d /= np.linalg.norm(d, axis=-1, keepdims=True); n = np.stack([-d[..., 1], d[..., 0]], -1)*-1
    n = np.where(n[..., 1:] > 0, -n, n) if False else np.stack([d[..., 1], -d[..., 0]], -1)
    zt = I(a, [0, .8, _s[-1]], [.6560, .6560, .6620]); t = np.clip((v-.65)/.03, 0, 1)*math.radians(66); sh = np.clip(v-.68, 0, None)*I(a, [.60, .77, _s[-1]], [1, .28, .30])
    low = np.clip(.46-v, 0, None)*.22+np.clip(v-.56, 0, .09)*.10
    off = np.where(v <= .65, low, .009+RB-RB*np.cos(t)+sh*math.cos(math.radians(24))); z = np.where(v <= .65, v/.65*(zt-RB) if False else np.minimum(v, .65)-(.65-(zt-RB))*np.clip((v-.60)/.05, 0, 1), zt-RB+RB*np.sin(t)+sh*math.sin(math.radians(24)))
    return s*(p[..., 0]-n[..., 0]*off), p[..., 1]-n[..., 1]*off, z
BUMP = surf(bump)
def build(B, _):
    e = _s[-1]; m = [U(x) for x in (.385, .465, .505, .775)]; X = lambda q: [(-x, z, *r) for x, z, *r in q[::-1]]
    half = [(U(.415), .4330, .02), (U(.500), .3700, .03), (U(.70), .3640, .03), (U(.800), .3700, .03), (e-.035, .3900, .02), (e+.0, .4560, .006), (e-.052, .4680, .006), (e-.062, .5000, .015), (e-.062, .7850, .012)]
    outer = rounded(half+X(half), n=5)
    side = rounded([(m[2]+.030, .4420, .010), (U(.735), .4420, .010), (U(.768), .4840, .012), (U(.770), .6300, .012), (m[2]+.002, .6330, .012), (m[2], .4900, .012)], n=4); mid = rounded([(-.352, .4880, .010), (.352, .4880, .010), (.366, .6330, .012), (-.366, .6330, .012)], n=4)
    left = np.array([(-u, v) for u, v in side])[::-1]
    panel(B, 'Body_Paint_BumperF', BUMP, outer, [mid, side, left], r=.010, depth=.030, hr=.0065, hdepth=.034, gu=sorted(set(np.round(np.r_[np.linspace(-e, e, 57)], 4))), gv=[.40, .46, .50, .56, .60]+[.65+.03*i/5 for i in range(6)], steps=4, seg=.03)
    for h, mir in ((mid, 0), (side, 1)): g = grow(h, .003); net(B, 'Body_Grille', inn(BUMP, .022), g, .0210, .62, w=.0025, mirror=bool(mir)); back(B, 'Body_JambCover', BUMP, g, .048, mirror=bool(mir)); 
    # chrome guards: up the front and over the top edge
    c = (m[0]+m[1])/2-.002; w = .0300; vs = [.478, .52, .56, .60, .63, .65]+[.65+.03*i/5 for i in range(1, 6)]+[.70, .72, .74]; row = [on(BUMP, c, v, .001) for v in vs]
    sweep(B, 'Body_Chrome', [r[0] for r in row], rounded([(-w, -.003), (w, -.003), (w, .0045), (w-.0035, .0085), (-w+.0035, .0085), (-w, .0045)], .0025, 3), np.array([r[1] for r in row]), True, sharp=40)
    # plate holder, sensors, black guard underneath
    y = float(bump(0, .60)[1]); block(B, 'Body_TrimGloss', (0, y-.002, .6220), (.372, .034, .1720), .008)
    for x, z in ((.700, .652), (.835, .585)):
        P, n = on(BUMP, U(x), z if z < .64 else .600, 0); 
        if z < .64: lathe(B, 'Body_Paint_BumperF', P, n, [(.0135, -.001), (.0135, .0030), (.0122, .0040), (0, .0044)], 24, True)
    gp = [(-2.165, .4300), (-2.120, .3650), (-2.040, .3180), (-1.900, .3000)]; prof = np.array([(z, y) for y, z in gp])
    S = surf(lambda x, t: (x, I(t, [0, .08, .17, .31], [g[0] for g in gp]), I(t, [0, .08, .17, .31], [g[1] for g in gp]))); panel(B, 'Body_Trim', flip(S), [(-.43, 0), (.43, 0), (.40, .31), (-.40, .31)], [rect(-.30+.21*i, .10, -.12+.21*i, .150, .010, 3) for i in range(3)], r=.004, depth=.012, gv=[.0789, .0811, .1689, .1711])
    B.add('Body_Under', *plate((0, -1.985, .56), 1.55, .44)); q, m = plate((0, -1.980, .56), 1.55, .44); B.add('Body_Under', q, -m); block(B, 'Body_Under', (0, -2.030, .700), (1.50, .08, .012), .003)
def plate(c, w, h): x, y, z = c; a = np.array([(-w/2, -h/2), (w/2, -h/2), (w/2, h/2), (-w/2, h/2)]); P = np.stack([x+a[:, 0], np.full(4, y), z+a[:, 1]], 1); return P[[0, 1, 2, 0, 2, 3]].reshape(2, 3, 3), np.broadcast_to([0, -1., 0], (2, 3, 3))
