"""The sides: painted side with C-pillar and rails, four doors with frames, glass, shut faces, rubbers, handles, fuel flap. Left built, right mirrored."""
import json; from shape import *; from kit import *; from keep import SILL, SEAM
from shapely.ops import unary_union
from shapely.geometry import LineString
F = cached('side', side_field); FS = sides(F); K = dict(mirror=True)
Q = {k: np.array(v) for k, v in json.load(open(HERE+'/cuts.json')).items()}; FR = C['frame'][:, 1:]; RAIL = C['rail'][:, 1:]; LAMP = C['lamp_outer'][:, 1:]
def spline(p, n=40):                             # a round line through measured points (their pixel noise smoothed)
    from scipy.interpolate import splprep, splev
    p = np.array(p, float); t, _ = splprep(p.T, s=len(p)*.0011**2, k=3); return np.array(splev(np.linspace(0, 1, n), t)).T
FRONT = spline(Q['front']-[.013, 0]); MID = spline(Q['mid']); REAR = spline(Q['rear']); END = spline(Q['doorend'], 60)
ys = np.linspace(-.9, 1.5, 60); BL = np.stack([ys, BELT(ys)], 1); GAP = .0021; HINGE = {}; BIG = 3.
def left_of(line, up, down): a = np.vstack([line, [line[-1]+down], [(-BIG, line[-1][1]+down[1])], [(-BIG, line[0][1]+up[1])], [line[0]+up]]); return Polygon(a).buffer(0)   # everything in front of a line that runs top -> bottom
sill = Polygon(np.vstack([np.stack([ys, SILL(ys)+.003], 1), [(1.5, 3), (-.9, 3)]])); below = Polygon(np.vstack([BL, [(1.5, -1), (-.9, -1)]]))
front = left_of(FRONT, np.array([.05, .06]), np.array([.004, -.1])); mid = left_of(MID, np.array([.014, .06]), np.array([.002, -.1])); rear = left_of(REAR, np.array([.09, .13]), np.array([-.05, -.09]))
W = Polygon(np.vstack([FR, BL[(BL[:, 0] > FR[0][0])&(BL[:, 0] < FR[-1][0])][::-1]])).buffer(0)
inner = unary_union([W, Polygon(np.vstack([np.stack([ys, BELT(ys)+.004], 1)[(ys > -.72)&(ys < 1.44)], [(1.44, .2), (-.72, .2)]])).buffer(0)]).buffer(-.010).difference(below)
cap = Polygon(np.vstack([END, [(.4419, .5), (1.3, .5), (1.36, .9)]])).buffer(0); inner = unary_union([inner.intersection(box(-3, 0, .47, 3)), inner.intersection(cap)]).buffer(.002).buffer(-.002).difference(below)
SKIN = [mid.difference(front), rear.difference(mid)]; SKIN = [s.intersection(sill).intersection(below) for s in SKIN]; FRAME = [inner.intersection(mid), inner.difference(mid)]
big = lambda g: max(getattr(g, 'geoms', [g]), key=lambda q: q.area)
DOOR = [big(unary_union([s, f, s.buffer(.004).intersection(f.buffer(.004))])) for s, f in zip(SKIN, FRAME)]
ring_ = lambda g: np.array(g.exterior.simplify(.0002).coords)[:-1]
def cutgap(g, d=GAP): return ring_(big(g.buffer(-d-.004, quad_segs=6).buffer(.004, quad_segs=6)))
GY, GZ = np.arange(-1, 2.4, .045), np.r_[np.arange(.24, .30, .02), np.arange(.30, .42, .014), np.arange(.42, .74, .035), np.arange(.74, .92, .012), np.arange(.92, 1.46, .025)]
def innx(d): return lambda q: (FS(q)[0]-FS(q)[1]*d, FS(q)[1])
def smooth_glass(p, r=.018): return ring_(Polygon(p).buffer(-r, quad_segs=8).buffer(r, quad_segs=8))
G1, G2, G3 = (smooth_glass(ccw(Q[k]), r) for k, r in (('glass1', .012), ('glass2', .010), ('glass3', .014)))
def wall(slant):                                 # the rolled edge goes straight in and leans away from the gap, so a door swings out past its neighbours; on the roof rail it follows the skin
    def d(q, n, out): w = np.clip((q[:, 1]-.995)/.04, 0, 1)[:, None]; a = np.c_[-np.ones(len(q)), -slant*out]*(1-w)+(-n-slant*.6*np.c_[0*q[:, 0], out])*w; a[:, 2] = np.minimum(a[:, 2], np.where(w[:, 0] > .5, -.45, 9)); return a/np.linalg.norm(a, axis=1, keepdims=True)
    return d
def paint_side():
    i0 = np.argmin(np.abs(FR[:, 0]+.600)); fr = FR[i0:]; r = RAIL[RAIL[:, 0] > -.6405]
    boot = np.array([(1.86, 1.079), (1.93, 1.066), (2.02, 1.052), (2.10, 1.040), (2.185, 1.026), (2.222, 1.001)]); lamp = LAMP[LAMP[:, 0] > 0]; e = np.nonzero(lamp[:, 1] < .806)[0][0]; lamp = lamp[2:e]
    seam = np.stack([np.linspace(2.088, 1.60, 24), SEAM(np.linspace(2.088, 1.60, 24))+.002], 1); a0 = np.degrees(np.arctan2(.302, .217)); t = np.radians(np.linspace(a0+.5, 180-1.5, 60)); arch = np.stack([1.4095+.3745*np.cos(t), .335+.3745*np.sin(t)], 1); seam = seam[seam[:, 0] > arch[0][0]+.004]
    low = [(1.035, SILL(1.035)+.002), (.90, SILL(.90)+.002)]; rear_ = REAR[::-1]; rear_ = rear_[rear_[:, 1] > SILL(rear_[:, 0]).max()+.004]
    return Polygon(np.vstack([r, boot, lamp, seam, arch, low, rear_, fr[::-1]])).buffer(0).difference(unary_union([DOOR[1].buffer(GAP), W])).difference(unary_union(DOOR).buffer(GAP))
def sill_field():
    from shape import m4pts
    q, n = m4pts(['Body_Paint_B', 'Body_Paint_Door_L'], .008, lambda p, n: (p[:, 0] > .6)&(n[:, 0] > .2)&(p[:, 1] > -.95)&(p[:, 1] < 1.1)&(p[:, 2] < .40)); y, z = q[:, 1], q[:, 2]; k = q[:, 0] > .80; q = q[k]
    G = Field(-.96, 1.08, .10, .15, .40, .012); return G.fit(np.c_[q[:, 1], q[:, 2], q[:, 0], np.ones(len(q))], stiff=3e-5, along=(12, 4, 1), tol=.004)
FSILL = sides(cached('sill', sill_field))
DISH = [(.158, .8155), (1.112, .8745)]
def dished(q):                                    # the door skin with the finger hollow behind each handle
    y, z = q[..., 0], q[..., 1]; P, n = FS(q); h = lambda y, z: sum(.016*np.clip(1-((y-a)/.066)**2-((z-b-.002)/.040)**2, 0, 1)**1.5 for a, b in DISH); d = h(y, z); e = 1e-3; g = np.stack([0*y, (h(y+e, z)-h(y-e, z))/2/e, (h(y, z+e)-h(y, z-e))/2/e], -1); m = n+g; return P-n*d[..., None], m/np.linalg.norm(m, axis=-1, keepdims=True)
def build(B, right_only=None):
    gy = np.r_[GY, *[np.linspace(a-.066, a+.066, 13) for a, b in DISH]]; gz = np.r_[GZ, np.linspace(.775, .915, 15)]
    for o, h in pieces(big(paint_side()), .001):                 # the one painted side sheet; the fuel flap only on the right
        for right in (0, 1):
            T = Bag(); fl = FLAP if right else None; panel(T, 'Body_Paint_Side', FS, o, h+([fl] if right else []), r=.0035, depth=.030, dirn=wall(.12), hdepth=.010, gu=GY, gv=GZ, seg=.018)
            if right: panel(T, 'Body_Paint_Side', FS, grow(fl, -.0022), r=.002, depth=.010, gu=GY, gv=GZ); panel(T, 'Body_JambCover', innx(.010), grow(fl, .003), r=.0004, depth=.0006, gu=GY, gv=GZ)
            put(B, T, right)
    yy = np.linspace(-.758, 1.034, 50); bot = lambda y: np.interp(y, [-.77, -.5, 1.04], [.1695, .1775, .200]); sl = np.vstack([np.stack([yy, bot(yy)], 1), np.stack([yy, SILL(yy)-.0008], 1)[::-1]])
    panel(B, 'Body_Paint_Sill', FSILL, sl, r=.004, depth=.030, gu=np.arange(-.8, 1.1, .1), gv=np.arange(.16, .36, .011), seg=.05, **K)
    trim = big(W.difference(inner.buffer(.0015)).difference(below.buffer(.0055))); o = pieces(trim.buffer(-.0008), 1e-5)[0]; panel(B, 'Body_TrimGloss', innx(.0025), o[0], o[1], r=.002, depth=.024, gu=GY[::2], gv=GZ[::2], seg=.035, steps=1, **K)
    panel(B, 'Body_TrimGloss', innx(.0065), ring_(big(Polygon([(-.722, .884), (-.69, .889), (-.655, .905), (-.632, .940), (-.640, .945), (-.700, .908)]).difference(unary_union(DOOR).buffer(.003)))), r=.001, depth=.012, seg=.03, steps=1, **K)      # black corner where wing, door and window frame meet
    for tag, s, f, d, gl in (('L|', SKIN[0], FRAME[0], DOOR[0], [G1]), ('L2|', SKIN[1], FRAME[1], DOOR[1], [G2, G3])):
        panel(B, tag+'Body_Paint_Door', dished, cutgap(s), r=.0035, depth=.040, dirn=wall(.30), gu=gy, gv=gz, seg=.018, **K)
        panel(B, tag+'Body_TrimGloss', innx(.0032), cutgap(f, .0018), gl, r=.0025, depth=.026, dirn=wall(.30), hr=.002, hdepth=.010, gu=GY, gv=GZ, seg=.03, steps=2, **K)
        panel(B, tag+'Body_JambCover', flip(innx(.0385)), cutgap(s.buffer(.0), .021), r=.0004, depth=-.0, gu=np.arange(-1, 2.4, .13), gv=np.arange(.25, 1.46, .075), seg=.05, **K); panel(B, tag+'Body_JambCover', flip(innx(.0285)), cutgap(f, .009), [grow(g, .004) for g in gl], r=.0004, depth=0, hdepth=-.012, gu=np.arange(-1, 2.4, .13), gv=np.arange(.25, 1.46, .075), seg=.05, **K)
        for g in gl:
            panel(B, tag+'Body_Rubber', innx(.0085), grow(g, .002), [grow(g, -.0055)], r=.0015, depth=.004, hr=.0015, hdepth=.005, gu=GY, gv=GZ, seg=.04, steps=1, **K); panel(B, tag+'SeeThrough_Window', innx(.0125), grow(g, .001), r=.0004, depth=.0008, gu=GY, gv=GZ, seg=.06, steps=1, **K)
    hole = [big(d.buffer(-.026)) for d in DOOR]; r = big(unary_union([d.buffer(.013) for d in DOOR]).difference(unary_union(hole)))
    strips = [Polygon(np.vstack([l-[.016, 0], (l+[.095, 0])[::-1]])).buffer(0).intersection(d.buffer(.013)) for l, d in ((FRONT, DOOR[0]), (MID, DOOR[1]))]; dz = unary_union(strips).intersection(below.buffer(-.02))   # ahead of each door's front edge the shut face lies deeper: the edge swings in there
    R_ = r.difference(dz).simplify(.0012)            # above the belt the shut face is black, so the line between the door frames reads black
    for name, zone in (('Body_Paint_Jamb', R_.intersection(below)), ('Body_TrimGloss', R_.difference(below))):
        for o, h in pieces(zone, .0005): panel(B, name, innx(.0465), o, h, r=.0006, depth=.060, hr=.004, hdepth=.050, gu=np.arange(-1, 2.4, .13), gv=np.arange(.25, 1.46, .075), seg=.07, steps=1, **K)
    for o, h in pieces(dz.simplify(.001), .0005): panel(B, 'Body_Paint_Jamb', innx(.1020), grow(o, .006), h, r=.0006, depth=.010, gu=np.arange(-1, 2.4, .13), gv=np.arange(.25, 1.46, .075), seg=.07, steps=1, **K)
    for d in DOOR: P, n = innx(.0465)(densify(ring_(big(d.buffer(-.018))), .08)); P, n = P, n; tube(B, 'Body_Seal', P-n*np.where(shapely.contains_xy(dz.buffer(.004), P[:, 1], P[:, 2]), .0555, 0)[:, None], .0032, 6, closed=True, up=(1, 0, 0), **K)
    for tag, y0, y1, z0, z1 in (('L|', .034, .279, .8109, .8206), ('L2|', .990, .1+1.139, .8693, .8797)): handle(B, tag, y0, y1, z0, z1)
def put(B, T, right):
    for k, v in T.d.items():
        for P, N in v: m = np.array([-1, 1, 1.]); B.d.setdefault(k, []).append((P[:, ::-1]*m, N[:, ::-1]*m) if right else (P, N))
def handle(B, tag, y0, y1, z0, z1):
    L = y1-y0; zc = lambda y: z0+(z1-z0)*(y-y0)/L; t = np.linspace(0, np.pi, 9)
    up = lambda y: np.interp((y-y0)/L, [0, .12, .5, .8, 1], [.0085, .0125, .0165, .0175, .0165]); y = np.linspace(y0+.012, y1-.016, 18)
    o = np.vstack([np.stack([y, zc(y)-up(y)*.92], 1), np.stack([y1-.016+.0160*np.sin(t[1:-1]), zc(y1)-.0163*np.cos(t[1:-1])], 1), np.stack([y, zc(y)+up(y)], 1)[::-1], np.stack([y0+.012-.0110*np.sin(t[1:-1]), zc(y0)+.0088*np.cos(t[1:-1])], 1)])
    def S(q):
        P, n = FS(q); f = lambda y, z: .0095+.0150*np.clip(1-((y-(y0+L*.50))/(L*.54))**2, 0, 1)**.8+.0060*np.clip(1-((z-zc(y))/.019)**2, 0, 1); h = f(q[..., 0], q[..., 1]); e = 1e-3
        g = np.stack([0*h, (f(q[..., 0]+e, q[..., 1])-f(q[..., 0]-e, q[..., 1]))/2/e, (f(q[..., 0], q[..., 1]+e)-f(q[..., 0], q[..., 1]-e))/2/e], -1); m = n-g; return P+n*h[..., None], m/np.linalg.norm(m, axis=-1, keepdims=True)
    cut = y0+L*.79; P = Polygon(o); gy, gz = np.linspace(y0, y1, 22), np.linspace(zc(y0)-.02, zc(y1)+.02, 12)
    a, b = big(P.intersection(box(-3, 0, cut-.0008, 3))), big(P.intersection(box(cut+.0008, 0, 3, 3)))
    panel(B, tag+'Body_Paint_Door', S, ring_(a), r=.0045, depth=.0135, gu=gy, gv=gz, seg=.012, back=True, **K); panel(B, tag+'Body_Paint_Door', S, ring_(b), r=.0045, depth=.022, gu=gy, gv=gz, seg=.012, **K)
    panel(B, tag+'Body_Paint_Door', S, ring_(big(P.intersection(box(-3, 0, y0+.030, 3)))) if 0 else ring_(big(Polygon(grow(ring_(P), -.003)).intersection(box(y0+.002, 0, y0+.030, 3)))), r=.0005, depth=.028, face=False, **K)
    c = cut+.021; 
    if tag == 'L|': p, n = S(np.array([c, zc(c)])); lathe(B, tag+'Body_Chrome', p-n*.001, n, [(.0072, 0), (.0072, .0022), (.0060, .0028), (0, .0028)], 20, True)
FLAP = None
for t_, l_ in (('L', FRONT), ('L2', MID)):          # the door axis lies in the skin at the frontmost point of the front edge: nothing in the door then moves forward
    q_ = l_[(l_[:, 1] < .86)&(l_[:, 1] > .27)]; HINGE[t_] = (float(F(q_[:, 0], q_[:, 1]).max())+.0005, float(q_[:, 0].min())+GAP)
def clear_doors(P):                                # what is left of the M4 behind the door openings goes back behind the shut faces
    from shapely import contains_xy; g = unary_union([d.buffer(.014) for d in DOOR]).intersection(below.buffer(.01)); p = P.reshape(-1, 3).copy()
    for _ in range(1): X = F(p[:, 1], p[:, 2]); k = contains_xy(g, p[:, 1], p[:, 2])&(X-abs(p[:, 0]) < .105)&(X-abs(p[:, 0]) > -.02); p[k, 0] = np.sign(p[k, 0])*(X[k]-.105)
    t = p.reshape(-1, 3, 3); w = np.array([[1, 0, 0], [0, 1, 0], [0, 0, 1], [.5, .5, 0], [0, .5, .5], [.5, 0, .5], [1/3, 1/3, 1/3], [.7, .15, .15], [.15, .7, .15], [.15, .15, .7]]); q = np.einsum('kb,tbc->tkc', w, t); d = F(q[..., 1], q[..., 2])-abs(q[..., 0]); bad = (contains_xy(g, q[..., 1], q[..., 2])&(d < .085)&(d > -.05)).any(1)
    print('cleared', int(k.sum()), 'gone', int(bad.sum())); t[bad] = t[bad][:, :1]; return t        # a triangle that still crosses a door opening shrinks to nothing (pack.py drops it)
def flap():
    global FLAP; from over import View; v = View('a02'); q = []
    for x, y in ((654, 311), (748, 309), (752, 369), (668, 371)):
        X = .85
        for _ in range(60): p = v.on(x, y, 0, X); X += .6*(float(F(p[1], p[2]*.9855))-X)
        q.append((p[1], p[2]*.9855))
    FLAP = rounded(ccw(q), .022, 5); return q
print('flap', np.round(flap(), 3).tolist())
