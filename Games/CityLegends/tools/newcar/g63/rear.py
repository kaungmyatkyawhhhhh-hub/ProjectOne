"""The back: side-hinged tailgate, stainless spare-wheel cover without a sign, flat lamps, bumper, wiper, third brake lamp, underbody."""
from top import *
def bk(x, z, off=0): P, n = BACK(np.array([-x, z], float)); return P+n*off, n
def tailgate(B):
    out = rounded([(-.5455, .6200, .02), (.5455, .6200, .02), (.5455, 1.8480, .02), (-.5455, 1.8480, .02)], n=5); g = rounded([(-.470, 1.290, .055), (.470, 1.290, .055), (.452, 1.752, .055), (-.452, 1.752, .055)], n=7); stop = rect(-.120, 1.7790, .120, 1.7990, .006, 3)
    panel(B, 'Body_Paint_Tailgate', BACK, out, [g, stop], r=.005, depth=.040, hr=.004, hdepth=.020, gu=[-.3, 0, .3], gv=around(1.150, 1.157)+[.9, 1.5], steps=4); glass(B, '', BACK, g, .022)
    for i in range(8): panel(B, 'LampFx_Stop_High', inn(BACK, .006), rect(-.1175+.0294*i, 1.7810, -.0890+.0294*i, 1.7970, .002, 2), r=.0025, depth=.005, steps=2)
    panel(B, 'SeeThrough_LensRed', inn(BACK, .0015), grow(stop, -.0005), r=.001, depth=.004, steps=2)
    back(B, 'Body_JambCover', BACK, box_loop(-.560, .600, .560, 1.856, g), .046)
    # two bolted hinges on the left, the handle on the right
    for z in (1.212, .846):
        P, n = bk(.5485, z); 
        for x, w in ((.5735, .036), (.5160, .052)): block(B, 'Body_Paint_Hinge', bk(x, z, .0060)[0], (w, .011, .078), .003); block(B, 'Body_Trim', bk(x, z, .0000)[0], (w+.007, .0076, .086), .002)
        lathe(B, 'Body_Paint_Hinge', bk(.5490, z-.040, .013)[0], (0, 0, 1), [(0, 0), (.0085, .001), (.0095, .003), (.0095, .077), (.0085, .079), (0, .080)], 16); 
        for x in (.584, .564, .503, .526):
            for dz in (-.024, .024): P, n = bk(x, z+dz, .0119); lathe(B, 'Body_Paint_Hinge', P, n, [(.0052, 0), (.0052, .0022), (.004, .0034), (0, .0036)], 8)
    z = 1.073; X0, X1 = -.300, -.515
    for x, w in ((X0-.022, .040), (X1+.034, .066)): block(B, 'Body_Trim', bk(x, z, .004)[0], (w, .024, .046), .006)
    p = [bk(x, z, o)[0] for x, o in ((X0, .010), (X0-.022, .029), (X0-.05, .038), (-.41, .040), (X1+.07, .038), (X1+.04, .032), (X1+.010, .018))]; sweep(B, 'Body_TrimGloss', catmull(p, 5), rounded([(-.018, -.006), (.018, -.006), (.018, .0055), (-.018, .0055)], .005, 3), (0, 1, 0), sharp=50)
    P, n = bk(X1+.034, z, .034); lathe(B, 'Body_TrimGloss', P, n, [(.0155, -.012), (.0155, .0045), (.0140, .0060), (.0115, .0060), (.0115, .0030)], 24); lathe(B, 'Body_Chrome', P, n, [(.0107, 0), (.0107, .0075), (.0092, .0092), (0, .0100)], 24)
    # wiper: pod in body colour, arm, blade
    P, n = bk(-.005, 1.8235, 0); T = Bag(); frustum(T, 'Body_Paint_Tailgate', (0, 0, -.004), (.074, .044), (.046, .026), .040, .014, .010, (0, .004), mirror=False, e=.006); M = np.array([[-1, 0, 0], [0, 0, 1], n]); M[1] = np.cross(n, M[0])
    for k, v in T.d.items():
        for q, m in v: B.add(k, q@M+P, m@M)
    lathe(B, 'Body_Trim', bk(-.090, 1.8000)[0], n, [(.019, -.003), (.018, .014), (.014, .020), (0, .022)], 18)
    sweep(B, 'Body_Trim', catmull([bk(-.090, 1.800, .016)[0], bk(-.03, 1.785, .026)[0], bk(.06, 1.756, .028)[0], bk(.125, 1.735, .022)[0]], 5), rounded([(-.008, -.004), (.008, -.004), (.006, .004), (-.006, .004)], .002, 2), n, sharp=40, scale=np.linspace(1.1, .65, 16))
    sweep(B, 'Body_Rubber', [bk(.125+.19*t, 1.733, .0110+.003*(1-t*t))[0] for t in np.linspace(-1, 1, 9)], [(-.0055, 0), (-.002, -.004), (.002, -.004), (.0055, 0), (.004, .006), (-.004, .006)], n, sharp=30)
def box_loop(x0, z0, x1, z1, hole): p = Polygon(rect(x0, z0, x1, z1, .01, 2), [hole]); return p

def spare(B):
    o = (.112, 0, 1.050); ax = (0, 1, 0); n = 80; R = .3830
    lathe(B, 'Body_Under', o, ax, [(0, 2.172), (.200, 2.172), (.330, 2.196), (R-.020, 2.200)], n)
    lathe(B, 'Body_Steel', o, ax, [(R-.022, 2.196), (R-.006, 2.196), (R, 2.202), (R, 2.392), (R+.0045, 2.3955), (R+.0065, 2.4015), (R+.0045, 2.4075), (R, 2.4100), (R-.0060, 2.4110)], n, sharp=50)
    lathe(B, 'Body_Rubber', o, ax, [(R-.0055, 2.4060), (R-.0100, 2.4060)], n)
    lathe(B, 'Body_Paint_Spare', o, ax, [(R-.0095, 2.4040), (R-.0095, 2.4120), (R-.0105, 2.4150), (R-.0130, 2.4170), (R-.0480, 2.4350), (R-.0530, 2.4366), (.160, 2.4425), (0, 2.4440)], n, sharp=30)
    f = lambda q: I(q, [0, .16, .33], [2.4440, 2.4425, 2.4366]); S = surf(lambda u, v: (-u, f(np.hypot(u+.112, v-1.050)), v))      # the plain black plate, no sign
    a = np.linspace(-.175, .175, 12); r = .3270; pl = np.vstack([np.stack([-.112+r*np.cos(a), 1.050+r*np.sin(a)], 1), [(-.045, 1.050+r*math.sin(.175)), (-.135, 1.050+r*math.sin(.175))], [(-.180, 1.050+.036), (-.180, 1.050-.036)], [(-.135, 1.050-r*math.sin(.175))]]); 
    panel(B, 'Body_TrimGloss', inn(S, -.0040), rounded([(*q, .001) if i < 12 else (*q, .03) for i, q in enumerate(pl)], n=4), r=.002, depth=.006, gu=[-.1, 0, .1], seg=.05, steps=3)
    # clamp of the steel band, low on the left
    t = math.radians(212); c = np.array([o[0]-math.cos(t)*(R+.004), 2.30, o[2]+math.sin(t)*(R+.004)]); rad = np.array([-math.cos(t), 0, math.sin(t)]); tg = np.cross(rad, (0, 1, 0)); block(B, 'Body_Steel', c, (.070, .024, .009), .003, axes=(tg, np.array([0, 1., 0]), rad))
    for s in (-1, 1): block(B, 'Body_Steel', c+tg*.043*s, (.012, .036, .013), .003, axes=(tg, np.array([0, 1., 0]), rad))

def taillamps(B):
    K = dict(mirror=True); x0, x1, z0, z1 = .5660, .8260, .6620, .7720; Y = 2.1560
    S = surf(lambda u, v: (-u, 0*u+Y+.030, v)); R_ = lambda a, b, c, d, r: rect(-b, c, -a, d, r, 4)
    cap = rounded([(-.8120, .6790, .036), (-.5800, .6790, .014), (-.5800, .7550, .014), (-.8120, .7550, .036)], n=8)
    panel(B, 'Body_LampRed', flip(inn(S, .0315)), R_(x0, x1, z0, z1, .008), r=.0005, depth=0, steps=1, **K); panel(B, 'Body_LampRed', S, R_(x0, x1, z0, z1, .008), [cap], r=.004, depth=.032, hr=.003, hdepth=.020, steps=3, **K); back(B, 'Body_LampDark', S, grow(cap, .002), .021, True)
    bar = rounded([(-.7840, .7080, .008), (-.5950, .7080, .008), (-.5950, .7260, .008), (-.7840, .7260, .008)], n=4); C = Polygon(cap).buffer(-.003); hole = Polygon(bar).buffer(.0025)
    def cells(part, a, b, c, d, nx, nz):
        for i in range(nx):
            for j in range(nz):
                q = box(-b+(b-a)*i/nx+.0006, c+(d-c)*j/nz+.0006, -b+(b-a)*(i+1)/nx-.0006, c+(d-c)*(j+1)/nz-.0006).intersection(C).difference(hole)
                for o, h in pieces(q, 1.5e-5): panel(B, part, inn(S, .0085), o, r=.0022, depth=.009, steps=1, **K)
    cells('LampFx_Reverse', .7420, .8120, .6790, .7550, 4, 4); cells('LampFx_Tail', .5800, .7400, .7175, .7550, 9, 2); cells('LampFx_Turn_L', .5800, .7400, .6790, .7165, 9, 2)
    panel(B, 'LampFx_Stop', inn(S, .0050), bar, r=.004, depth=.012, steps=3, **K)
    red = Polygon(grow(cap, -.0012)); 
    for part, q in (('SeeThrough_LensRed', red.intersection(box(-.7410, 0, 0, 2))), ('SeeThrough_Lens', red.intersection(box(-1, 0, -.7418, 2)))): panel(B, part, inn(S, .0012), pieces(q)[0][0], r=.0010, depth=.0025, steps=2, **K)

def bumper(B):
    PL = np.vstack([[(0, 2.1780), (.2950, 2.1780)], rounded([(.2950, 2.1780, 0), (.3060, 2.1790, .012), (.3270, 2.2140, .014), (.7600, 2.2060, .06), (.8480, 2.1300, .08), (.8740, 1.8950, 0)], n=8)[1:]]); s_ = np.r_[0, np.cumsum(np.linalg.norm(np.diff(PL, axis=0), axis=1))]; e = s_[-1]
    u_ = lambda x: float(np.interp(x, PL[:, 0], s_)); r = .018; zt = .6040
    def f(u, v):
        u, v = np.broadcast_arrays(np.asarray(u, float), np.asarray(v, float)); s = np.where(u < 0, -1, 1); a = np.abs(u); pt = lambda q: np.stack([np.interp(q, s_, PL[:, 0]), np.interp(q, s_, PL[:, 1])], -1)
        p, d = pt(a), pt(np.minimum(a+.004, e))-pt(np.maximum(a-.004, 0)); d /= np.linalg.norm(d, axis=-1, keepdims=True); n = np.stack([-d[..., 1], d[..., 0]], -1); t = np.clip((v-.58)/.03, 0, 1)*math.radians(82); sh = np.clip(v-.61, 0, None)
        off = np.clip(.47-v, 0, None)*.20+r-r*np.cos(t)+sh; z = np.where(v <= .58, v-(.58-zt+r)*np.clip((v-.54)/.04, 0, 1), zt-r+r*np.sin(t)+sh*.10)
        return -s*(p[..., 0]-n[..., 0]*off), p[..., 1]-n[..., 1]*off, z
    S = surf(f); half = [(u_(.30), .4300, .012), (u_(.345), .4080, .015), (u_(.70), .4020, .03), (u_(.848), .4200, .03), (e-.004, .4800, .015), (e-.004, .6400, .012)]
    pocket = rounded([(u_(.560), .4850, .010), (u_(.705), .4850, .010), (u_(.690), .5380, .010), (u_(.575), .5380, .010)], n=4); mir = np.array([(-a, b) for a, b in pocket])[::-1]
    panel(B, 'Body_Paint_Bumper', S, rounded(half+[(-q[0], *q[1:]) for q in half[::-1]], n=5), [pocket, mir], r=.007, depth=.050, hr=.004, hdepth=.024, gu=sorted(set(np.r_[np.linspace(-e, e, 71), s_[1:16], -s_[1:16]].round(5))), gv=[.44, .47, .50, .54]+[.58+.03*i/5 for i in range(6)], seg=.03, steps=3)
    for q, fx, lens in ((pocket, 'LampFx_Reverse', 'SeeThrough_Lens'), (mir, 'LampFx_Fog', 'SeeThrough_LensRed')):       # u < 0 is the left side
        P = Polygon(q).buffer(-.003); a, b, c, d = P.bounds; back(B, 'Body_LampDark', S, grow(q, .002), .0235)
        for i in range(7):
            for o, h in pieces(box(a+(c-a)*i/7+.0006, b, a+(c-a)*(i+1)/7-.0006, d).intersection(P), 1e-5): panel(B, fx, inn(S, .011), o, r=.0025, depth=.009, steps=2)
        panel(B, lens, inn(S, .0025), grow(q, -.0012), r=.001, depth=.003, steps=2, seg=.05)
    for s in (1, -1):                                    # ribbed step pads on top, tow eye, sensors
        block(B, 'Body_Steel', (s*.415, 2.180, .6100), (.150, .050, .012), .003)
        for i in range(5): block(B, 'Body_Steel', (s*.415, 2.163+.0085*i, .6170), (.142, .0040, .006), .0015)
        for x in (.500, .760): P, n = on(S, -s*u_(x), .556); lathe(B, 'Body_Paint_Bumper', P, n, [(.0130, -.001), (.0130, .0030), (.0118, .0040), (0, .0044)], 20)
    lathe(B, 'Body_Trim', (0, 2.185, .5900), (0, 1, 0), [(.0, -.01), (.0001, .0)], 4) if 0 else None
    block(B, 'Body_Trim', (0, 2.1800, .5880), (.200, .016, .018), .004)             # the little number plate lamp hood

def under(B):
    U = 'Body_Under'
    for z0, a, b, w in ((.420, -.94, .90, .800), (.470, -1.98, -.94, .41), (.470, .90, 2.10, .41)): block(B, U, (0, (a+b)/2, z0), (2*w, b-a, .030), .004)
    block(B, U, (0, 2.115, .600), (1.60, .012, .42), .002)
    for x in (.40,): sweep(B, U, [(x-.02, -2.02, .440), (x-.02, -.95, .400), (x-.02, .92, .390), (x-.02, 1.30, .455), (x-.02, 2.12, .455)], rect(-.035, -.055, .035, .055, .008, 2), sharp=30, mirror=True)
    for y in (-1.425, 1.425):
        lathe(B, U, (-.62, y, .400), (1, 0, 0), [(.0, 0), (.046, 0), (.046, 1.24), (0, 1.24)], 16); c = .13 if y < 0 else 0
        lathe(B, U, (c-.12, y, .400), (1, 0, 0), [(.05, 0), (.10, .03), (.135, .08), (.135, .16), (.10, .21), (.05, .24)], 20, sharp=60); s = 1 if y < 0 else -1
        tube(B, U, [(.44, y, .33), (.42, y+s*.72, .40)], .026, 8, mirror=True)
        for x in (.47,): lathe(B, U, (x, y+s*.10, .43), (0, 0, 1), [(.058, 0), (.058, .30)], 14, True); lathe(B, 'Body_Steel', (x-.09, y-s*.09, .40), (0, 0, 1), [(.024, 0), (.024, .34)], 10, True)
    block(B, U, (0, 1.90, .385), (.72, .30, .14), .02); block(B, U, (-.20, .10, .355), (.34, 1.10, .10), .02)
    for y in (.560, .700): tube(B, U, [(.62, y+.16, .325), (.42, y+.02, .330), (.30, y-.30, .335)], .034, 10, mirror=True)
def seal(B):                                       # a dark skirt just inside the roof edge: no light between roof, gutter and frame
    q = [(float(XS(y, 1.86))-.036, y) for y in np.r_[-.36, -.25, -.12, .1, np.linspace(.4, 1.95, 4)]]; q = q+[(.70, float(YB(1.86))-.050)]; q = np.array(q+[(-x, y) for x, y in q[::-1]]+[(-.70, -.385), (.70, -.385)]); n = normals2(ccw(q)); q = ccw(q)
    for s in (1, -1): r = [(np.c_[q-n*.002*(s < 0), np.full(len(q), z) if z < 1.85 else np.minimum(1.915, zroof(q[:, 0], q[:, 1])-.014)], np.c_[n*s, 0*n[:, :1]]) for z in (1.815, 1.915)]; strip(B, 'Body_JambCover', r if s > 0 else r[::-1])
def build(B, _): seal(B); tailgate(B); spare(B); taillamps(B); bumper(B); under(B)
