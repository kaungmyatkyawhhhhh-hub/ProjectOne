"""bentz_cls63s: the four door trims. Drawn as right ones (X > 0); c.m = -1 puts them on the left."""
from bentz_cls63s_seats import *
FR = dict(z=(-.905, .096), belt=([-.905, -.62, -.30, .09], [.232, .262, .276, .288]), cap=([-.90, -.62, .09], [.188, .200, .212]), pad=([-.700, -.660, -.60, -.52, -.42, -.30, -.16, .07], [-.006, .008, .032, .054, .070, .079, .081, .074]), arm=([-.745, -.70, -.60, .07], [-.020, -.0145, -.010, -.010]), low=([-.745, -.70, -.60, .07], [-.027, -.045, -.062, -.066]), pk=([-.640, -.615, -.560, -.300, -.185], [-.072, -.120, -.212, -.196, -.074]), bot=-.340, padz=(-.700, .082), armz=(-.745, .082), seams=(-.555, -.415, -.275, -.135))
RR = dict(z=(.190, 1.050), belt=([.19, .60, 1.05], [.290, .304, .314]), cap=([.19, .60, 1.05], [.244, .248, .252]), pad=([.215, .240, .30, .40, .52, .70, .95], [.022, .046, .084, .108, .117, .114, .098]), arm=([.200, .240, .95], [.010, .0140, .0140]), low=([.200, .240, .30, .95], [.003, -.020, -.040, -.044]), pk=([.365, .395, .440, .640, .745], [-.050, -.080, -.166, -.156, -.052]), bot=-.334, padz=(.215, 1.044), armz=(.200, 1.044), seams=(.330, .455, .585, .715))
def zend(y): return np.interp(y, [-.34, -.30, -.22, -.10, .02, .17, .33], [.480, .530, .650, .775, .860, .950, 1.050])
def meshed(c, part, pic, o, f, lift, depth, bevel, size=.054):
    """A plate whose front carries a repeating picture: its face is cut along a net, each cell holds one piece of the picture."""
    from shapely.geometry import Polygon, box
    o = np.asarray(o, float); i = inset(o, bevel); c.add(part, loft([ring3(o, -depth), ring3(o, -bevel), ring3(i, 0)]), fr=f.at(0, 0, lift), sw='dark', crease=60); g = Polygon(i).buffer(0); x0, y0, x1, y1 = g.bounds; T = []
    nx, ny = int(np.ceil((x1-x0)/size)), int(np.ceil((y1-y0)/size))
    for a in range(nx):
        for b in range(ny):
            q = g.intersection(box(x0+(x1-x0)*a/nx, y0+(y1-y0)*b/ny, x0+(x1-x0)*(a+1)/nx, y0+(y1-y0)*(b+1)/ny))
            for k in getattr(q, 'geoms', [q]):
                if k.geom_type == 'Polygon' and k.area > 1e-7: V, F = disc(np.array(k.exterior.coords)[:-1], 0)[:2]; T.append(V[F])
    T = np.concatenate(T); T = T*([-1, 1, 1] if c.side*c.m < 0 else [1, 1, 1]); T = facing((T.reshape(-1, 3), np.arange(len(T)*3).reshape(-1, 3)), (0, 0, 1)); t = T[0][T[1]]; c.add(part, (t.reshape(-1, 3), np.arange(len(t)*3).reshape(-1, 3), tiled(c, pic, t[..., :2]).reshape(-1, 2)), fr=f.at(0, 0, lift), keep=True)
def trim(c, D, K, rear):
    """The whole panel as one skin; rows follow the drawn lines, so every joint runs true."""
    z0, z1 = K['z']; I = lambda k, z: np.interp(z, *K[k]); base = .7660
    must = sorted(set(np.round(sum(([s-.0014, s+.0014] for s in K['seams']), [])+[K['padz'][0], K['armz'][0], *K['pk'][0]]+([K['padz'][1], K['padz'][1]+.003] if not rear else []), 4))); Z = np.unique(np.round(np.r_[z0, z0+.006, [m for m in must if z0+.008 < m < z1-.008], z1-.006, z1], 4)); add_ = [np.linspace(a, b, int(np.ceil((b-a)/.075))+1)[1:-1] for a, b in zip(Z, Z[1:])]; Z = np.unique(np.r_[Z, np.concatenate(add_)])
    net = []
    for z in Z:
        e = smooth(z0, z0+.006, z)*(1 if rear else smooth(z1, z1-.006, z)); on_ = smooth(K['armz'][0]-.001, K['armz'][0]+.045, z)*(1 if rear else z <= K['armz'][1]+.001); pd = smooth(K['padz'][0]-.001, K['padz'][0]+.05, z)*(1 if rear else z <= K['padz'][1]+.001); pinch_ = .0055*any(abs(z-s) < .0016 for s in K['seams'])
        b, cp, a, l = float(I('belt', z)), float(I('cap', z)), float(I('arm', z)), float(I('low', z)); p = max(float(I('pad', z)), a+.006) if pd > 0 or z > K['padz'][0] else a+.006; yk = float(np.interp(z, K['pk'][0], K['pk'][1])) if K['pk'][0][0] < z < K['pk'][0][-1] else l-.007; pk = 1. if yk < l-.02 else 0.; yk = min(yk, l-.007)
        front = 0. if rear else smooth(-.700, -.765, z)*.012
        R = [(b-.012, .792), (b-.002, .790), (b, .785), (b-.006, .772), ((b+cp)/2, .7560), (cp+.0025, .7520), (cp+.0008, .7580), (cp-.0010, .7580), (cp-.0030, .7530), ((cp*.6+p*.4), .7590), (p+.004, base), (p+.0016, base+.002), (p-.0012, base-.001-.010*pd), ((p*.72+a*.28), .7500+(base-.7500)*(1-pd)+pinch_*pd), ((p*.36+a*.64), .7430+(base-.7430)*(1-pd)+pinch_*pd)]
        R += [(a+.0010, base+(.7340-base)*on_), (a+.0004, base+(.7050-base)*on_), (a-.006, base+(.6930-base)*on_), ((a+l)/2, base+(.6890-base)*on_), (l+.007, base+(.6960-base)*on_), (l, base+(.7120-base)*on_), (l-.002, base+(.745-base)*on_), (l-.004, base+.034*pk), (yk+.0015, base+.034*pk), (yk, base-.026*pk), (yk-.005, base-.032*pk), (yk-.030, base-.028*pk-.0*pk), (min(yk-.08, -.255), base-.012*pk), (K['bot']+.030, base), (K['bot']+.008, base+.006), (K['bot'], base+.026)]
        R = np.array(R); x = R[:, 1]+front; x = x+(np.maximum(x, .782)-x)*(1-e); y = np.minimum.accumulate(R[:, 0]) if False else R[:, 0]; zz = np.full(len(y), z) if not rear else z0+(zend(y)-z0)*(z-z0)/(z1-z0)*1.; net.append(np.stack([x, y, zz], 1))
    P = np.array(net)[:, ::-1]; n, m = P.shape[0]-1, P.shape[1]-1; M = np.full((n, m), 'B'); far = 1.044 if rear else K['padz'][1]+.002
    for i in range(n):
        z = (Z[i]+Z[i+1])/2; sm = any(abs(z-s) < .0010 for s in K['seams']); pad, arm = K['padz'][0] < z < far, K['armz'][0] < z < far; pk = K['pk'][0][0] < z < K['pk'][0][-1]
        for j in range(m): r = m-1-j; M[i, j] = 'n' if r in (6, 11) and (r == 6 or pad) else ('k' if sm else 'R') if 12 <= r <= 14 and pad else 'R' if 15 <= r <= 20 and arm else 'C' if 21 <= r <= 23 and pk else 'S' if r > 24 else 'B'
    L = {k: (D+'.'+a, b) for k, (a, b) in LOOKS.items()}; L['C'] = (D+'.Leather', (15, 15, 16)); L['k'] = L['R'] = (D+'.Detail', 'redl');
    if rear: L.update({k: (D+'.Detail', b) for k, b in dict(R='redl', k='redl', B='blkl', S='blkl', C=('sw', 'black'), n=('sw', 'black')).items()})
    n0 = len(c.L); E.quilt(c, P, M, L, None, 48, np.stack([P[..., 2], P[..., 1]], -1)); 
    for l in c.L[n0:]:                                                                       # on the mirrored side the corners of a face turn round: the net of the picture follows
        if 'st' in l and c.m < 0:
            z_ = lambda q: abs(l['p'][..., [2, 1]]-q).max(); l['st'] = min((l['st'], l['st'][:, ::-1], l['st'][:, [0, 2, 1]], l['st'][:, [1, 0, 2]]), key=z_)
    return Lay(c, n0), I
def thread(c, D, T, pts, pic, lift=.0037):
    q, n = T(pts, (1, 0, 0), 0)
    if len(q) > 1: ribbon(c, D+'.Detail', q, n, pic, .0080, lift, .034)
def pull(c, D, f, sg):
    """The release: a slanted well, dark inside, a satin rim, and the bright wing that sweeps along its lower edge."""
    d = D+'.Detail'; O = lambda q, r: (lambda o: poly(o if sg > 0 else o[::-1], r if sg > 0 else r[::-1], 5))(np.array(q, float)*[sg*.00112, .00112])
    o = O([(-46, -11), (-20, 19), (-11, 21), (38, 19), (44, 13), (48, -17), (42, -21), (-37, -15)], [.004, .010, .008, .008, .006, .006, .006, .008]); c.add(d, plate(o, .006, .0014), fr=f.at(0, 0, .0038), sw='satin'); i = inset(o, .0020); c.add(d, plate(i, .003, .0004), fr=f.at(0, 0, .0076), sw='black'); c.add(d, plate(inset(O([(-20, 17), (36, 17), (41, 2), (-4, 2)], [.004]*4), .001), .003, .0010), fr=f.at(0, 0, .0116), sw='dark')
    X = np.r_[-43.5, -42, -37.5, -30, -23.5, -18.5, -15, -11.5, -7.5, -2.5, 5, 18, 33, 41, 43.2]; lo = curve([-44, -40, -30, -18, -5, 14, 30, 44], [-7.6, -9.6, -11.6, -13.2, -14.6, -15.8, -16.4, -16.0]); hi = curve([-44, -40, -36, -30, -24, -19, -16, -13, -9.5, -6, -1, 6, 16, 30, 40, 44], [-6.6, -3.2, .6, 6.2, 11.6, 15.0, 15.6, 14.4, 9.4, 4.6, .6, -1.8, -3.6, -5.6, -7.2, -9.4]); t = np.linspace(-.10, 1.10, 7)*pi; G = []
    for x in X:                                                                              # the wing: one smooth skin, its section an ellipse all the way; the lower edge rolls away from you
        e = min(1, .35+.65*smooth(-43.5, -39, x))*min(1, .45+.55*smooth(43.2, 38, x)); y0, y1 = float(lo(x)), float(hi(x)); m, r = (y0+y1)/2, (y1-y0)/2*e; z = 20.5-5.6*smooth(-2, 46, x)-3.0*smooth(-20, -44, x); G.append([(sg*x, m+r*np.cos(a_), z+(3.0+.16*r)*e*np.sin(a_)-1.6*(np.cos(a_) < 0)*np.cos(a_)**2) for a_ in t])
    g = grid(np.array(G)*.00112); c.add(d, facing(g, (0, 0, 1)), fr=f, sw='chrome', crease=80, tag='fine')
def frontdoor(c, car, s):
    c.m = s; drv = s < 0; D = 'Door_L' if drv else 'Door_R'; T, I = trim(c, D, FR, False); add = c.add; d = D+'.Detail'
    F = lambda z, y, x=.7560: Fr.look((x, y, z), (-1, 0, 0), (0, 1, 0))                       # x of this frame runs towards the windscreen (-z)... or away, see f.x
    f = F(-.440, .150, .7540); sg = 1 if f.x[2] < 0 else -1; O = lambda q, r, n=4: (lambda o: poly(o if sg > 0 else o[::-1], r if sg > 0 else r[::-1], n))(np.array(q, float)*[sg, 1])
    spear = O([(-.290, .044), (-.200, .012), (-.080, -.022), (.060, -.036), (.196, -.032), (.256, .012), (.254, .024), (.100, .034), (-.100, .044)], [.004, .15, .2, .1, .05, .008, .008, .3, .3]); meshed(c, d, 'weave', spear, f, .0060, .012, .0044); add(d, plate(inset(spear, -.0016), .008, .0010), fr=f.at(0, 0, .0010), sw='satin')
    w = f.at(sg*.0, 0, .0062); pull(c, D, w.at(sg*.020, .002, 0), sg)
    q = w.at(sg*.1370, -.0040, .0010); u = c.sheet.uv['dkeys' if drv else 'dkeysR']; o = rect(.078, .044, .003, 2); add(d, plate(o, .003, .0006, uvbox=(-.039, -.022, .039, .022, *u)), fr=q, keep=True)   # a kept picture reads from left to right on both doors
    for x, y, a, b in tuple((4 if drv else 60, y, 14, 15.6) for y in (5, 22))+tuple(((30.2 if drv else 6.4)+i*10.6, 6, 9.6, 8) for i in range(4)): z_ = (u[0]+x/78*(u[2]-u[0]), u[3]-(y+b)/44*(u[3]-u[1]), u[0]+(x+a)/78*(u[2]-u[0]), u[3]-y/44*(u[3]-u[1])); add(d, shift(key(a/1000, b/1000, .0040, .0009, z_), (x+a/2-39)/1000, (22-y-b/2)/1000, .0009), fr=q, keep=True)
    for o_ in ([(-.0164, .0114), (-.0112, .0114), (-.0112, .0074), (-.0164, .0074)], [(-.0158, .0050), (-.0106, .0056), (-.0086, -.0034), (-.0142, -.0036)], [(-.0140, -.0060), (.0050, -.0066), (.0190, -.0080), (.0120, -.0146), (-.0110, -.0120)]): add(d, plate(O(o_[::-1], [.001]*len(o_), 2), .0070, .0014, seg=1), fr=q.at(0, 0, .0064), sw='dark')
    # window keys on the arm rest
    f = Fr.look((.7180, float(I('arm', -.60))+.0008, -.590), (0, 1, 0), (0, 0, -1)); W_, H_ = (.044, .092) if drv else (.026, .034); n = 'win4' if drv else 'win1'; lay(c, d, rect(W_, H_, .004, 3), f, .0040, .005, .0012, pic=n); u = c.sheet.uv[n]
    for x, y in ([(k*.0165, v) for k in (-.49, .49) for v in (.0160, -.0063)] if drv else [(0, 0)]): a, b = (.0150, .0190) if drv else (.0160, .0220); uv = (u[0]+((x-a/2)/W_+.5)*(u[2]-u[0]), u[1]+((y-b/2)/H_+.5)*(u[3]-u[1]), u[0]+((x+a/2)/W_+.5)*(u[2]-u[0]), u[1]+((y+b/2)/H_+.5)*(u[3]-u[1])); add(d, shift(key(a, b, .0040, .0012, uv), x, y, .0042), fr=f, keep=True)
    zs = np.linspace(-.655, .055, 12); thread(c, D, T, [(0, float(I('arm', z))-.017, z) for z in np.linspace(-.66, .055, 12)], 'seamr'); thread(c, D, T, [(0, float(I('cap', z))+.017, z) for z in np.linspace(-.80, .075, 13)], 'seamb')
    # loudspeakers: the slanted panel low in front, the tall one towards the dash, the small three-cornered one at the mirror
    f = F(-.755, -.180, .7660); meshed(c, d, 'mesh', O([(-.120, .120), (-.040, .128), (.030, .100), (.112, .030), (.118, -.030), (.070, -.120), (-.030, -.128), (-.046, -.110)], [.012, .02, .06, .03, .03, .02, .02, .02]), f, .0062, .008, .0020)
    f = F(-.822, .080, .7780); meshed(c, d, 'mesh', O([(-.040, .100), (.050, .080), (.058, -.090), (.030, -.080), (-.020, -.010)], [.02, .02, .02, .04, .10]), f, .0044, .006, .0020)
    f = Fr.look((.7560, .292, -.738), (-1, 0, -.10), (0, 1, 0)); o = O([(-.092, -.034), (.066, -.030), (-.070, .068)], [.006, .006, .010]); add(D+'.Leather', plate(inset(o, -.007), .014, .0050, seg=2), SOFT, f); add(d, plate(inset(o, .0010), .006, .0012), fr=f.at(0, 0, .0040), sw='satin'); meshed(c, d, 'mesh', inset(o, .0050), f, .0080, .004, .0008)
    lamp(c, d, F(-.095, -.292, .7680)); c.m = 1
def lamp(c, d, f): c.add(d, plate(rect(.082, .032, .004, 3), .008, .0024), fr=f.at(0, 0, .0044), sw='dark'); c.add(d, plate(rect(.072, .023, .003, 2), .004, .0010), fr=f.at(0, 0, .0084), sw='red')
def reardoor(c, car, s):
    c.m = s; D = 'Door_L2' if s < 0 else 'Door_R2'; T, I = trim(c, D, RR, True); add = c.add; d = D+'.Detail'; F = lambda z, y, x=.7590: Fr.look((x, y, z), (-1, 0, 0), (0, 1, 0)); f = F(.500, .190, .7550); sg = 1 if f.x[2] < 0 else -1; O = lambda q, r, n=4: (lambda o: poly(o if sg > 0 else o[::-1], r if sg > 0 else r[::-1], n))(np.array(q, float)*[sg, 1])
    spear = O([(-.290, .044), (-.180, .010), (-.060, -.020), (.080, -.034), (.196, -.030), (.248, .010), (.246, .022), (.100, .034), (-.100, .044)], [.004, .15, .2, .1, .05, .008, .008, .3, .3]); meshed(c, d, 'weave', spear, f, .0060, .012, .0044); add(d, plate(inset(spear, -.0016), .008, .0010), fr=f.at(0, 0, .0010), sw='satin'); pull(c, D, f.at(sg*.105, .001, .0062), sg)
    f = Fr.look((.7180, .0148, .315), (0, 1, 0), (0, 0, -1)); lay(c, d, rect(.026, .034, .004, 3), f, .0040, .005, .0012, pic='win1'); u = c.sheet.uv['win1']; a, b = .0160/.026/2, .0220/.034/2; add(d, shift(key(.0160, .0220, .0040, .0012, (u[0]+(.5-a)*(u[2]-u[0]), u[1]+(.5-b)*(u[3]-u[1]), u[0]+(.5+a)*(u[2]-u[0]), u[1]+(.5+b)*(u[3]-u[1]))), 0, 0, .0042), fr=f, keep=True)
    thread(c, D, T, [(0, float(I('arm', z))-.017, z) for z in np.linspace(.250, .800, 10)], 'seamr'); thread(c, D, T, [(0, float(I('cap', z))+.014, z) for z in np.linspace(.210, .960, 12)], 'seamb')
    f = F(.290, -.185, .7660); meshed(c, d, 'mesh', O([(-.070, .125), (.080, .122), (.084, -.110), (.070, -.126), (-.028, -.126), (-.036, -.110)], [.012, .012, .02, .02, .02, .02]), f, .0044, .008, .0020); lamp(c, d, F(.420, -.284, .7680)); c.m = 1
