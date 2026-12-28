"""Bonnet, screen, roof with its ribs and rain gutter, wipers, mirrors, the turn signals on the wings, aerial."""
from nose import *
from scipy.interpolate import PchipInterpolator
ZR = PchipInterpolator([-.45, -.34, -.20, -.04, .24, 1.0, 1.90, 2.05], [1.8860, 1.9060, 1.9230, 1.9370, 1.9490, 1.9515, 1.9465, 1.9300])
RIBS = [.165, .365, .565]
def zroof(x, y):
    x = np.abs(x); z = ZR(np.clip(y, -.45, 2.05))
    r = sum(np.clip(1-((x-c)/.014)**2, 0, 1)**2 for c in RIBS)*np.clip((y+.10)/.05, 0, 1)*np.clip((1.93-y)/.05, 0, 1); return z-.0105*(x/.55)**2-.024*np.clip((x-.55)/.2, 0, None)**2+.0040*r
ROOF = surf(lambda x, y: (x, y, zroof(x, y)))
def frustum(B, part, c, a0, a1, h, r0, r1, off=(0, 0), mirror=True, n=5, cap=True, e=.004):
    """Rounded-rectangle foot a0 (x, y sizes) to top a1 at height h, top moved by off, soft top edge e."""
    q = lambda a, r: rounded([(-a[0]/2, -a[1]/2), (a[0]/2, -a[1]/2), (a[0]/2, a[1]/2), (-a[0]/2, a[1]/2)], r, n); L0, L1 = q(a0, r0), q(a1, r1); c = np.array(c, float); n0 = normals2(L0); n0 /= np.linalg.norm(n0, axis=1, keepdims=True); rows = []
    t = (a0[0]-a1[0])/2/h; N = np.concatenate([n0, np.full((len(n0), 1), t)], 1); lay = lambda L, z, o, NN: rows.append((c+np.concatenate([L+np.array(off)*o, np.full((len(L), 1), z)], 1), NN))
    lay(L0, 0, 0, N); lay(L1, h-e, 1, N)
    for k in (.4, .8, 1.): lay(L1-n0*e*(1-math.cos(k*np.pi/2)), h-e+e*math.sin(k*np.pi/2), 1, N*math.cos(k*np.pi/2)+np.array([0, 0, 1.])*math.sin(k*np.pi/2))
    strip(B, part, rows, mirror)
    if cap: P = rows[-1][0]; m = P.mean(0); B.add(part, np.stack([P, np.roll(P, -1, 0), np.tile(m, (len(P), 1))], 1), np.broadcast_to([0, 0, 1.], (len(P), 3, 3)), mirror)

def bonnet(B):
    e = .011/2; gu = sorted(sum(([s*(q-.0025), s*(q+.0025)] for q in (.30, .36) for s in (1, -1)), [])+[-.7, -.6, -.5, -.42, -.2, -.1, 0, .1, .2, .42, .5, .6, .7])
    out = rounded([(-.8, -2.070, .02), (.8, -2.070, .02), (.8, -.812, .012), (-.8, -.812, .012)], n=4); slot = rect(-.21, -.925, .21, -.888, .008, 3)
    panel(B, 'Body_Paint_Hood', HOOD, out, [slot], r=lambda u, v: .005 if v > -2.0 else .013, depth=.046, gu=gu, gv=[-2.0412, -2.0388, -1.95, -1.8625, -1.8575, -1.7, -1.55, -1.4, -1.2, -1.0], seg=.08, steps=4)
    net(B, 'Body_Grille', inn(HOOD, .006), grow(slot, .001), .016, 2.2); back(B, 'Body_JambCover', HOOD, slot, .016)
    for s in (1, -1): P, n = on(HOOD, .72*s, -.838, .004); block(B, 'Body_Trim', P, (.040, .030, .012), .003)
    # dark tray under the bonnet: nothing shines through its gaps
    sh = surf(lambda x, y: (x*XH(y)/.8, y, ZW(y)-.050)); T = fill(box(-.80, -2.06, .80, -.785), np.linspace(-.8, .8, 5), np.linspace(-2.0, -.8, 7)); P, n = sh(T); B.add('Body_Under', P, n)

def screen(B):
    fr = np.array([(-XW(1.196), 1.196), (XW(1.196), 1.196), (XW(1.868), 1.868), (-XW(1.868), 1.868)]); g = rounded([(-.728, 1.302, .055), (.728, 1.302, .055), (.674, 1.806, .055), (-.674, 1.806, .055)], n=7)
    panel(B, 'Body_Paint_Frame', SCREEN, fr, [g], r=.003, depth=.010, hr=.005, hdepth=.024, gu=[-.4, 0, .4], steps=2, seg=.3); glass(B, '', SCREEN, g, .024)
    for i, (px, bx, w) in enumerate(((.395, .125, .275), (-.170, -.440, .275))):          # wipers
        n = SCREEN(np.array([0., 1.3]))[1]; q = lambda x, z, o: SCREEN(np.array([x, z]))[0]+n*o; K = {}
        lathe(B, 'Body_Trim', q(px, 1.262, 0), n, [(.022, -.004), (.021, .012), (.017, .020), (.010, .024), (0, .025)], 20)
        arm = [q(px, 1.262, .018), q(px-.05, 1.282, .028), q((px+bx)/2, 1.322, .032), q(bx+.02, 1.3520, .030), q(bx, 1.356, .026)]; sweep(B, 'Body_Trim', catmull(arm, 4), rounded([(-.0085, -.004), (.0085, -.004), (.0065, .004), (-.0065, .004)], .002, 2), n, sharp=40, scale=np.linspace(1.15, .62, 17))
        bl = [q(bx+t*w, 1.352+.004*(1-t*t), .0135+.004*(1-t*t)) for t in np.linspace(-1, 1, 11)]; sweep(B, 'Body_Rubber', bl, [(-.0058, .0), (-.0022, -.0045), (.0022, -.0045), (.0058, .0), (.0040, .0062), (-.0040, .0062)], n, sharp=30)
        block(B, 'Body_Trim', q(bx, 1.356, .021), (.055, .010, .013), .003, axes=(np.array([1, 0, 0]), n, np.cross([1, 0, 0], n)))

def roof(B):
    gu = sorted(sum(([s*(c+d) for d in (-.0141, -.010, -.005, 0, .005, .010, .0141)] for c in RIBS for s in (1, -1)), [])+[0, .08, -.08, .27, -.27, .47, -.47, .62, -.62, .67, -.67, .71, -.71])
    out = rounded([(-.752, -.424, .035), (.752, -.424, .035), (.748, 2.040, .045), (-.748, 2.040, .045)], n=6)
    panel(B, 'Body_Paint_Roof', ROOF, out, r=.024, depth=.036, gu=gu, gv=[-.40, -.36, -.30, -.24, -.17, -.1001, -.075, -.05, .02, .10, .18, .26, .6, 1.0, 1.5, 1.8, 1.88, 1.905, 1.9301, 1.98], steps=6, seg=.10)
    g = rounded([(-.009, -.006), (.009, -.006), (.011, .0075), (.006, .0115), (-.006, .0115), (-.011, .0075)], .003, 3)     # rain gutter: sides, over the screen, over the tailgate
    ys = np.linspace(-.392, 2.0, 7); sweep(B, 'Body_Rubber', [(float(XS(y, 1.857))+.001, y, 1.8590) for y in ys], g, (1, 0, .12), True, sharp=50)
    zz = np.linspace(1.215, 1.856, 6); P = [(float(XS(-.5, z))-.0005, float(YW(z))-.0005, z) for z in zz]; sweep(B, 'Body_Rubber', P, rounded([(-.010, -.006), (.010, -.006), (.009, .0080), (-.009, .0080)], .003, 3), (.80, -.60, 0), True, sharp=50)
    n = SCREEN(np.array([0., 1.8]))[1]; sweep(B, 'Body_Rubber', [(x, float(YW(1.868))-.001, 1.868) for x in np.linspace(-.752, .752, 5)], rounded([(-.0095, -.008), (.0095, -.008), (.008, .0138), (-.008, .0138)], .003, 3), n, sharp=50)
    sweep(B, 'Body_Rubber', [(x, float(YB(1.866))+.000, 1.866) for x in np.linspace(-.742, .742, 5)], rounded([(-.010, -.008), (.010, -.008), (.009, .010), (-.009, .010)], .003, 3), (0, 1, .2), sharp=50)
    c = np.array([0, -.30, float(zroof(0, -.30))]); ax = np.array([0, .30, 1.]); ax /= np.linalg.norm(ax); lathe(B, 'Body_Trim', c-ax*.003, (0, 0, 1), [(.021, 0), (.020, .006), (.013, .011), (0, .0115)], 24); lathe(B, 'Body_Trim', c, ax, [(.0080, .006), (.0055, .022), (.0042, .064), (.0028, .068), (0, .069)], 14)

def signals(B):
    y = -1.868; x = .655; w = lambda q, r: float(wing(np.array(r), np.array(1.13+.2*(I(q, [XH(r), XS(r, 1.0)-RT], [1, 0]))))[2]); z = w(x, y)
    tilt = (w(x, y+.05)-w(x, y-.05))/.1; T = Bag(); frustum(T, 'Body_Trim', (0, 0, -.012), (.092, .118), (.086, .112), .021, .016, .014, mirror=False, e=.003)
    frustum(T, 'SeeThrough_LensClear', (0, 0, .0085), (.080, .106), (.040, .040), .050, .014, .010, (.0, .018), mirror=False, e=.006)
    frustum(T, 'Body_LampBowl', (0, 0, .0085), (.064, .090), (.058, .082), .0060, .010, .009, (0, 0), mirror=False, e=.002)      # bright floor, a dish and a small orange bulb
    b = (0, .012, .0140); lathe(T, 'Body_LampBowl', b, (0, 0, 1), [(.0230, .0120), (.0150, .0040), (.0090, .0010)], 24); lathe(T, 'Body_LampBowl', b, (0, 0, 1), [(.0245, .0), (.0245, .0120), (.0230, .0120)], 24)
    lathe(T, 'LampFx_Turn_L', b, (0, 0, 1), [(.0085, .0005), (.0085, .0130), (.0074, .0185), (.0045, .0222), (0, .0235)], 20, sharp=60)
    R = np.array([[1, 0, 0], [0, 1, tilt], [0, 0, 1]])
    for k, v in T.d.items():
        for P, N in v: B.add(k, P@R+np.array([x, y, z]), N, True)

def mirrors(B):
    s = np.r_[0, .02, .05, np.linspace(.12, .80, 8), .84, .88, .915, .945, .97, .988, 1.]; x = .846+.186*s; k = np.where(s > .8, np.clip(1-(np.clip(s-.8, 0, 1)/.2)**2.6, 0, 1)**(1/2.6), np.where(s < .05, .90+.10*np.sqrt(np.clip(1-(1-s/.05)**2, 0, 1)), 1)); k = np.maximum(k, .16)
    zt = I(s, [0, .2, .4, .6, .8, 1], [1.402, 1.4110, 1.4100, 1.406, 1.396, 1.374]); zb = I(s, [0, 1], [1.2640, 1.2760]); yf = catmull([(0, -.672), (.25, -.668), (.5, -.649), (.75, -.615), (1, -.560)], 12); yf = np.interp(s, yf[:, 0], yf[:, 1]); yr = I(s, [0, 1], [-.500, -.482])
    zc = (zt+zb)/2; h = (zt-zb)/2*k; d = (yf-yr)*(.35+.65*k); ph = np.linspace(-np.pi/2, np.pi/2, 23); p = 2/3.1; G = np.stack([np.tile(x[:, None], (1, 23)), yr[:, None]+d[:, None]*np.abs(np.cos(ph))**p, zc[:, None]+h[:, None]*np.sign(np.sin(ph))*np.abs(np.sin(ph))**p], -1)
    du, dv = np.gradient(G, axis=0), np.gradient(G, axis=1); N = np.cross(du, dv); N /= np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9); c = G.mean((0, 1)); N[((G-c)*N).sum(-1) < 0] *= -1
    for a, b, part in ((0, 7, 'Body_Trim'), (7, 22, 'Body_Paint_Mirror')):
        strip(B, 'L|'+part, [(G[i, a:b+1], N[i, a:b+1]) for i in range(len(s))], True, closed=False)
    for i, e in ((0, -1.), (-1, 1.)): L = G[i]; m = L.mean(0); B.add('L|Body_Trim' if i == 0 else 'L|Body_Paint_Mirror', np.stack([L[:-1], L[1:], np.tile(m, (22, 1))], 1), np.broadcast_to([e, 0, 0.], (22, 3, 3)), True)
    o = np.vstack([G[:, 0][:, [0, 2]], G[::-1, -1][:, [0, 2]]]); o = clean(o, 3e-4); yb = lambda u: I(u, [x[0], x[-1]], [yr[0], yr[-1]]); S = surf(lambda u, v: (-u, yb(-u), v)); o = np.stack([-o[:, 0], o[:, 1]], 1)
    panel(B, 'L|Body_Trim', S, grow(o, -.0002), [grow(o, -.0095)], r=.0008, depth=.0012, hr=.003, hdepth=.010, mirror=True); panel(B, 'L|Body_Mirror', inn(S, .0075), grow(o, -.0085), r=.001, depth=.002, mirror=True, steps=1)
    for j, z in ((13, 1), (11, 1)):                                                   # two thin repeater lines round the outer end
        q = [(G[i, j]+N[i, j]*.0024, N[i, j]) for i in range(6, len(s)-3)]; sweep(B, 'L|LampFx_TurnSide_L', [a for a, _ in q], rounded([(-.0034, -.002), (.0034, -.002), (.0026, .0016), (-.0026, .0016)], .0008, 2), np.array([b for _, b in q]), True, sharp=50)
    # foot on the door and the plate under the housing
    sweep(B, 'L|Body_Trim', catmull([(.829, -.603, 1.158), (.834, -.603, 1.195), (.842, -.602, 1.232), (.862, -.598, 1.258)], 4), rounded([(-.036, -.013), (.036, -.013), (.034, .010), (-.034, .010)], .007, 3), (1, 0, -.2), True, sharp=50)
    block(B, 'L|Body_Trim', (.912, -.588, 1.2590), (.175, .105, .026), .008, mirror=True)
def build(B, _): bonnet(B); screen(B); roof(B); signals(B); mirrors(B)
