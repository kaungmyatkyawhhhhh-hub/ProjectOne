"""bentz_cls63s: climate panel, cup holders, black lacquer plate with lever and knobs, two-winged arm rest; the console between the rear seats."""
from bentz_cls63s_wheel import *
CP = Fr.look((0, -.1410, -.4960), (0, .60, .80)); W0 = .1170                                  # climate panel; half the console's width in front
PL = Fr.look((0, -.1510, -.2900), (0, 1, -.086), (0, -.086, -1))                                  # the lacquer plate: y forward, z up
RZ = A(-.560, -.520, -.480, -.440, -.400, -.340, -.260, -.180, -.120, 0, .120, .235); RY = A(-.092, -.110, -.130, -.146, -.155, -.151, -.144, -.138, -.136, -.136, -.139, -.144)
def rail(z): return np.interp(z, RZ, RY)
def console(c):
    # the leather sides: a soft rail on top, sewn twice, running up beside the climate panel
    for s in (-1, 1):
        G = []
        for z, y in zip(RZ, RY): w = W0+.012*smooth(-.45, -.56, z)+.004*smooth(-.2, .1, z); G.append([(s*(w-.0170), y-.022, z), (s*(w-.0170), y-.004, z), (s*(w-.0140), y, z), (s*(w-.0040), y, z), (s*(w+.0010), y-.005, z), (s*(w+.0030), y-.018, z), (s*(w+.0070), y-.10, z), (s*(w+.016), min(-.33, y-.16), z), (s*(w+.040), -.525, z)])
        n0 = len(c.L); g = facing(grid(np.array(G)), (s, .4, 0)); c.add('Leather', g, tone(g[0], BLK, .07, .12, 7), crease=60); L = Lay(c, n0); q, n = L([(s*(W0+.0002), 0, z) for z in np.linspace(-.52, -.13, 14)], (0, -1, 0), 0); q = q+A(-s*.008, 0, 0); ribbon(c, 'Detail', q, n, 'seamb', .0085, .0038, .03)
    # climate panel
    c.add('Detail', plate(rect(.198, .070, .008, 4), .020, .0020), fr=CP, sw='gloss'); f = CP.at(0, 0, .0042); c.add('Detail', plate(rect(.196, .062, .006, 3), .003, .0008, uvbox=(-.098, -.031, .098, .031, *c.sheet.uv['clima'])), fr=f, keep=True); pic_keys(c, 'clima', f, .196, .062, CK_, .0038)
    for s in (-1, 1): q = f.at(s*.070, 0, 0); c.add('Detail', ridged([(.0246, .0050), (.0252, .0082), (.0264, .0088), (.0280, .0076), (.0286, .0010)], 44, .0262, .0287, .03), fr=q, sw='chrome', crease=34); c.add('Detail', on(c, 'clima', shift(lathe([(0, .0092), (.0118, .0092), (.0130, .0082), (.0134, .0004)], 26), s*.070, 0, 0), (-.098, -.031, .098, .031)), fr=f, keep=True)
    # lacquer around the two cup holders and the plate behind them: one flat piece with holes
    o = poly([(-.0995, -.128), (.0995, -.128), (.0995, .172), (-.0995, .172)], .004, 2); cups = [circle(.0390, 30, s*.0425, .1230) for s in (-1, 1)]; c.add('Detail', plate(o, .016, .0020, [(q, .004, .0016) for q in cups]), fr=PL, sw='gloss')
    for s in (-1, 1):
        q = PL.at(s*.0425, .1230, 0); c.add('Hard', flip(loft([ring3(circle(.0390, 30), -.002), ring3(circle(.0360, 30), -.030), ring3(circle(.0350, 30), -.055)])), (46, 46, 49), q, 60); c.add('Hard', disc(circle(.0350, 24), -.055), (17, 17, 18), q); [c.add('Detail', rbox(.0110, .0190, .0070, .0018), fr=q.turn('z', a).at(0, .0345, -.0120), sw='satin') for a in (40, 150, 270)]
    c.add('Detail', tube(PL(np.stack([np.linspace(-.096, .096, 13), .1690+.003*np.cos(np.linspace(-1.4, 1.4, 13)), 0*np.linspace(0, 1, 13)+.0016], 1)), .0016, 5, PL.z, caps=False), sw='chrome')
    f = PL.at(.0060, -.0290, .0042); c.add('Detail', plate(rect(.112, .150, .003, 2), .003, .0008, uvbox=(-.056, -.075, .056, .075, *c.sheet.uv['shift'])), fr=f, keep=True)
    for y0, h in ((.012, .066), (-.062, .062)): c.add('Detail', plate(rect(.0270, h, .003, 2, .0810, y0), .004, .0010), fr=PL.at(0, 0, .0042), sw='gloss')
    c.add('Detail', bar(.0012, .040, .002), fr=PL.at(.0665, .020, .0062), sw='satin')
    # the lever: black foot, open silver frame leaning back, a leather cap
    p = 'GearLever'; B = f.at(.0020, .0220, .0020); G = B.at(0, -.004, .048).turn('x', -16); e = lambda w, l, z, dy=0, r=.012: ring3(rect(w, l, r, 4)+[0, dy], z); c.add(p, loft([ring3(rect(.036, .050, .010, 3), .0004), ring3(rect(.030, .040, .010, 3), .012), ring3(rect(.018, .024, .008, 3), .024), ring3(rect(.018, .022, .008, 3), .044)]), (13, 13, 15), B, 50)
    c.add(p, loft([e(.030, .034, -.012), e(.046, .062, -.002), e(.0520, .0760, .0080), e(.0535, .0800, .0140), e(.0520, .0780, .0185)], cap0=True), (196, 197, 200), G, 50); c.add(p, loft([e(.0500, .0750, .0183), e(.0505, .0755, .0270, .001), e(.0470, .0710, .0350, .002), e(.0370, .0600, .0390, .002, .010), e(.0200, .0400, .0405, .002, .008)], cap1=True), (44, 45, 48), G, 60)
    q = G.at(0, -.0405, .0040); c.add(p, plate(rect(.0300, .0130, .005, 3), .004, .0010), (16, 16, 18), Fr(q.o, q.x, q.z)) if False else None
    # knobs: a drive knob and three round keys by the driver's leg, the big silver knob between two keys
    q = PL.at(-.0790, .0420, .0006)
    c.add('Detail', ridged([(.0148, .0170), (.0168, .0164), (.0186, .0136), (.0194, .0040), (.0202, .0020), (.0204, 0)], 36, .0170, .0195, .05), fr=q, sw='chrome', crease=30); c.add('Detail', on(c, 'mode', disc(circle(.0150, 26), .0168), (-.0152, -.0152, .0152, .0152)), fr=q, keep=True)
    for n, y in (('esp', -.0040), ('damp', -.0460), ('user', -.0880)): q = PL.at(-.0790, y, .0006); c.add('Detail', lathe([(.0122, .0046), (.0128, .0072), (.0158, .0074), (.0174, .0046), (.0176, 0)], 28), fr=q, sw='satin', crease=50); c.add('Detail', on(c, n, disc(circle(.0126, 24), .0056), (-.0126, -.0126, .0126, .0126)), fr=q, keep=True)
    q = PL.at(.0130, -.0720, .0062); c.add('Hard', plate(rect(.082, .020, .003, 2), .005, .0012), (30, 31, 34), q); [c.add('Detail', bar(.0012, .018, .002), fr=q.at(s*.0415, 0, .0016), sw='chrome') for s in (-1, 1)]; c.add('Detail', ridged([(0, .0252), (.0160, .0250), (.0176, .0238), (.0186, .0226), (.0214, .0190), (.0222, .0080), (.0200, .0050), (.0200, 0)], 40, .0188, .0223, .05), fr=q, sw='chrome', crease=30)
    armrest(c); rear(c)
def armrest(c):
    """Two red wings that open to the sides, the red catch in front, thread along the outer edges."""
    A0 = Fr.look((0, -.1130, .0250), (0, 1, 0), (0, 0, -1)); W, L, H = .1260, .345, .062
    for s in (-1, 1):
        n = 12; ys = A(-L/2, -L/2+.010, -L/2+.03, -.08, -.02, .04, .09, L/2-.05, L/2-.024, L/2-.008, L/2); G = []
        for y in ys:
            e = min(1, (L/2-abs(y))/.024); r = np.sqrt(max(0, 1-(1-e)**2)); w = W-.012*(1-r); top = H*(.55+.45*r)+.004*np.cos(y/L*2); G.append([(s*.0012, y, top-.010), (s*.0012, y, top-.003), (s*.0044, y, top), (s*.040, y, top+.0040), (s*(w-.040), y, top+.0030), (s*(w-.016), y, top-.002), (s*(w-.005), y, top-.010), (s*w, y, top-.022), (s*(w-.001), y, .012), (s*(w-.008), y, 0)])
        G = np.array(G); n0 = len(c.L); w_ = np.r_[0, np.cumsum(np.linalg.norm(np.diff(G[4], axis=0), axis=1))]; ST = np.stack([np.broadcast_to(w_, G.shape[:2]), G[..., 1]], -1); G, ST = (G[::-1], ST[::-1]); E.quilt(c, G, np.full((len(ys)-1, 9), 'R'), dict(R=('Detail', 'redl')), A0, 60, ST)
        if np.concatenate([np.cross(l['p'][:, 1]-l['p'][:, 0], l['p'][:, 2]-l['p'][:, 0]) for l in c.L[n0:]]).sum(0)[1] < 0: c.L[n0:] = []; E.quilt(c, G[::-1], np.full((len(ys)-1, 9), 'R'), dict(R=('Detail', 'redl')), A0, 60, ST[::-1])
        K = Lay(c, n0)
        for y, sg in ((ys[-1], 1), (ys[0], -1)): q = A0(G[0 if sg > 0 else -1]); m = q.mean(0); t = np.array([[q[i], q[(i+1) % len(q)], m] for i in range(len(q))]); nn = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]).sum(0); t = t if nn@A(0, 0, -sg) > 0 else t[:, ::-1]; c.add('Leather', (t.reshape(-1, 3), np.arange(len(t)*3).reshape(-1, 3)), RED)
        q, m = K([(s*.2, -.0760, z) for z in np.linspace(.185, -.128, 10)], (-s, 0, 0), 0); ribbon(c, 'Detail', q, m, 'seamr', .0085, .0038, .03)
    f = A0.at(0, L/2+.010, .036); G = np.array([ring3(rect(w, l, r, 4)+[0, dy], z) for w, l, z, r, dy in ((.074, .070, -.020, .014, 0), (.078, .078, -.004, .016, 0), (.078, .080, .012, .018, 0), (.072, .074, .024, .018, -.001), (.056, .058, .0305, .016, -.002), (.030, .034, .0330, .012, -.002))]); c.add('Leather', loft(G, cap1=True), tone(G.reshape(-1, 3), RED, .03, .1).max(0), f, 60); c.add('Detail', rbox(.040, .010, .012, .004), fr=f.at(0, .0390, .004), sw='chrome')
    c.add('Leather', facing(grid(np.array([[[x, y, z] for x in (-.120, 0, .120)] for y, z in ((-.1545, -.140), (-.1575, .240))])), (0, 1, 0)), LOW); c.add('Leather', bar(.236, .060, .004, faces='F'), LOW, Fr.look((0, -.126, -.1380), (0, 0, -1)))
def rear(c):
    # its back: two vents side by side, a flap, then the long low console between the rear seats
    f = Fr.look((0, -.215, .2405), (0, .10, 1)); o = poly([(-.123, -.150), (.123, -.150), (.117, .0850), (-.117, .0850)], .012, 3); c.add('Leather', plate(o, .014, .0040, [(rect(.084, .076, .006, 3, k*.0535, .030), .008, .0014) for k in (-1, 1)]), SOFT, f)
    for k in (-1, 1):
        q = f.at(k*.0535, .030, 0); c.add('Hard', recess(rect(.084, .076, .006, 3), .030, .001), (10, 10, 11), q); [c.add('Hard', bar(.0830, .0048, .012, faces='FUD'), (30, 30, 32), q.at(0, y, -.002).turn('x', -12)) for y in np.linspace(-.030, .030, 5)]; [c.add('Hard', bar(.0022, .076, .008, faces='FLR'), (20, 20, 22), q.at(x, 0, -.016)) for x in np.linspace(-.032, .032, 5)]; c.add('Detail', rbox(.034, .0052, .008, .002), fr=q.at(0, 0, .003), sw='satin')
    c.add('Hard', disc(rect(.0100, .060, .0045, 3), .0036), HOLE, f.at(0, .030, 0)); g = lathe_x(.022, .0070, 20); c.add('Hard', g, (48, 49, 52), f.at(0, .030, -.0145)); lay(c, 'Leather', rect(.200, .098, .012, 3), f.at(0, -.070, 0), .0044, .008, .0026, BLK)
    z = A(.232, .262, .300, .44, .62, .80, .880, .915); y = A(-.340, -.318, -.300, -.282, -.268, -.258, -.252, -.250); W = np.interp(z, [.232, .32, .50, .9], [.128, .120, .112, .112]); G = np.array([[[-w-.018, -.515, a], [-w-.004, b-.10, a], [-w, b-.016, a], [-w+.004, b-.004, a], [-w+.014, b, a], [0, b, a], [w-.014, b, a], [w-.004, b-.004, a], [w, b-.016, a], [w+.004, b-.10, a], [w+.018, -.515, a]] for a, b, w in zip(z, y, W)]); n0 = len(c.L); g = facing(grid(G), (0, 1, 0)); c.add('Leather', g, tone(g[0], BLK, .07, .12, 3), crease=50); L = Lay(c, n0)
    for s in (-1, 1): q, n = L([(s*.103, 0, a) for a in np.linspace(.32, .86, 10)], (0, -1, 0), 0); ribbon(c, 'Detail', q, n, 'seamb', .0085, .0038, .03)
    def tray(z0, z1, w, dep): m = (z0+z1)/2; q, n = L([(0, 0, m)], (0, -1, 0), 0); h = Fr.look(q[0], n[0], (0, 0, -1)); o = rect(w, z1-z0, .012, 4); c.add('Hard', loft([ring3(inset(o, -.0060), -.001), ring3(inset(o, -.0045), .0050), ring3(inset(o, -.0010), .0056), ring3(o, .0044)]), SOFT, h, 50); return h, o
    h, o = tray(.345, .470, .150, 0); c.add('Detail', disc(o, .0040), fr=h, sw='gloss'); c.add('Detail', lathe([(.0270, .0062), (.0310, .0074), (.0330, .0044)], 26), fr=h.at(.034, -.022, 0), sw='dark'); c.add('Hard', disc(circle(.0275, 24), .0076), HOLE, h.at(.034, -.022, 0)); lay(c, 'Hard', rect(.050, .038, .003, 2), h.at(-.036, -.020, 0), .0080, .003, .0010, (30, 31, 33)); c.add('Detail', rbox(.060, .012, .010, .004), fr=h.at(0, .0520, .0090), sw='chrome')
    h, o = tray(.545, .800, .140, 0); c.add('Detail', disc(o, .0040), fr=h, sw='gloss'); c.add('Detail', rbox(.090, .014, .008, .003), fr=h.at(0, -.1120, .0080), sw='chrome')
