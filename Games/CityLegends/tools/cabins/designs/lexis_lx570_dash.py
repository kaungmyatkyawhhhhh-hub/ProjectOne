"""The dash of the lexis_lx570: sewn soft top, the dark wood band over its whole width with the silver bow below, vents and clock between them, centre panel, screen, sewn legs."""
from lexis_lx570_base import *
HX = (-.590, -.190)                                                                          # where the hood of the dials stands: no top there
def endz(x): return -.034*smooth(.630, .686, np.abs(x))**1.6
def bow(x): return .014*smooth(.36, .0, np.abs(x))+endz(x)                                   # the middle comes a little towards the seats
TOPS = [(-1.115, .262), (-1.02, .279), (-.90, .292), (-.78, .300), (-.68, .3025), (-.62, .3000), (-.582, .2920), (-.558, .278), (-.545, .258), (-.539, .2350), (-.5365, .2130), (-.5380, .1900)]
ctop, cbot = curve([0, .20, .40, .60, .715], [.1900, .1890, .1850, .1770, .1720]), curve([0, .15, .22, .30, .45, .60, .715], [.1565, .1575, .1595, .1615, .1625, .1570, .1535])
stop_, sbot = curve([0, .10, .16, .205, .25, .32, .45, .60, .715], [.1020, .1060, .1140, .1270, .1430, .1560, .1580, .1525, .1490]), curve([0, .10, .16, .205, .25, .32, .45, .60, .715], [.0880, .0920, .1000, .1130, .1290, .1420, .1445, .1395, .1365])
RX = .172                                                                                     # half the opening in which the screen stands
VX, VW, VH, VY = .638, .078, .050, .2085                                                     # the two outer vents
def cols(*x): return np.unique(np.round(np.r_[x], 4))
def dash(c):
    add = c.add; n0 = len(c.L); xs = cols(-.690, -.686, -.678, -.664, [s*VX+d for s in (-1, 1) for d in (-VW/2, VW/2)], HX, -RX, -.05, .05, RX, .24, .33, .43, .53, .600, .664, .678, .686, .690)
    R = np.array(TOPS); R = np.r_[R[:9], [(-.5395, VY+VH/2)], R[10:11], [(-.5372, VY-VH/2)], R[11:]]; wide = lambda z: 1+.13*smooth(-.85, -.95, z); pad = lambda x, y: .010*smooth(.18, .30, x)*smooth(.66, .52, x)*smooth(.19, .22, y)*smooth(.29, .25, y)
    def row(x): k = smooth(.678, .690, abs(x)); z = R[:, 0]+endz(x)*smooth(-.80, -.62, R[:, 0])+pad(x, R[:, 1])*(R[:, 0] > -.6); q = sect(np.c_[z, R[:, 1]-.010*k*(R[:, 1] > .25)], x); q[:, 0] *= wide(R[:, 0]); return q
    P = np.swapaxes(np.array([row(x) for x in xs]), 0, 1); holes = [inside(x=HX, z=(-.80, -.4)), inside(x=(-RX, RX), z=(-.6205, -.4))]+[inside(x=(s*VX-VW/2, s*VX+VW/2), y=(VY-VH/2, VY+VH/2), z=(-.60, -.50)) for s in (-1, 1)]; g = facing(skin(P, holes), (0, .5, 1)); add('Leather', g, tone(g[0], TOP, .08, .14), crease=50); s = Lay(c, n0, len(c.L))
    for sd in (-1, 1):                                                                       # outer vents with their upright thumb strip
        f = Fr.look((sd*VX, VY, -.5385+endz(VX)*.8), (0, 0, 1)); vent(c, f, VW, VH, 3, .030, r=.004, vanes=4); add('Hard', loft([ring3(rect(VW, VH, .004, 2), .0002), ring3(rect(VW+.002, VH+.002, .005, 2), .0040), ring3(rect(VW+.007, VH+.007, .007, 2), .0040), ring3(rect(VW+.010, VH+.010, .008, 2), -.003)]), LOW, f, 50); thumb(c, f.at(sd*(VW/2-.007), 0, .0030), VH-.006)
        for i in range(4): add('Hard', plate(rect(.052, .0050, .002, 1), .003, .0006), (16, 15, 14), Fr.look((sd*.630, .3055, -.70-i*.013), (0, 1, -.05), (0, 0, -1)))
    # thread: along the front edge of the soft top, down beside the screen
    for a, b in ((.186, .690), (-.186, -.182)):
        if a > 0: seam(c, s, [(a, .5, -.605), (.40, .5, -.607), (b-.03, .5, -.622)], (0, -1, 0), 'seamb')
    for sd in (-1, 1): seam(c, s, [(sd*.183, .5, -.72), (sd*.183, .5, -.60), (sd*.183, .5, -.575)], (0, -1, -.05), 'seamb')
    recess_(c); band(c); middle(c); lower(c)
def recess_(c):
    """The screen stands 7 cm behind the wood: a flat wooden shelf in front of it, the ends of the soft pads left and right."""
    X = cols(-RX, -.115, -.058, 0, .058, .115, RX); e = lambda x: (float(ctop(abs(x)))+.02*(float(ctop(abs(x)))-float(cbot(abs(x)))), -.541+float(bow(x))); G = np.array([[[x, y, z] for y, z in ((.1865, -.6200), (.1900, -.5750), e(x))] for x in X]); net(c, G, 'W', (0, 1, 0), G[..., [0, 2]], 65)
    c.add('Hard', facing(grid(np.array([[[x, y, -.6200] for x in (-RX, 0, RX)] for y in (.1865, .3000)])), (0, 0, 1)), LOW)
    T = [(z, y) for z, y in TOPS if z > -.6205 and y > .20]+[(-.5380, .1920)]; fl = lambda z: float(np.interp(z, (-.62, -.575, -.53), (.1865, .1900, .1905)))
    for sd in (-1, 1): c.add('Leather', facing(grid(np.array([[[sd*RX, y, z], [sd*RX, fl(z), z]] for z, y in T])), (-sd, 0, 0)), TOP, crease=50)
def thumb(c, f, h, w=.0105):
    """The upright ribbed strip that opens a vent, a few light marks on it."""
    c.add('Hard', plate(rect(w+.003, h, .002, 1), .004, .0008), (21, 20, 19), f); c.add('Hard', plate(rect(w*.62, h-.006, .001, 1), .004, .0012), (41, 40, 39), f.at(0, 0, .0038)); [c.add('Detail', bar(w*.34, .0026, .0004, faces='F'), fr=f.at(0, y*h, .0078), sw='white') for y in (-.24, -.06, .12)]
def strip(c, X, top, bot, z, let, prof, st0=0):
    """A long rounded moulding between two curves; prof = (part of the height from above, metres forward)."""
    P = np.array([[[x, float(top(abs(x)))-(float(top(abs(x)))-float(bot(abs(x))))*v, z+bow(x)+d] for v, d in prof] for x in X]); st = np.stack([P[..., 0]+st0, P[..., 1]], -1); net(c, P, let, (0, .2, 1), st, 65)
def band(c):
    WP = [(-.02, -.016), (0, -.006), (.12, .0035), (.34, .0085), (.62, .0100), (.88, .0070), (1., .0010), (1.02, -.012)]; SP = [(-.03, -.012), (0, -.002), (.22, .0038), (.60, .0052), (.90, .0026), (1., -.0020), (1.03, -.012)]
    XR = cols(-.190, -.150, -.10, -.05, 0, .05, .10, .150, .20, .25, .31, .38, .46, .54, .62, .650, .670, .684, .690); XL = cols(-.690, -.684, -.670, -.650, -.62, -.594)
    for X in (XR, XL): strip(c, X, ctop, cbot, -.5250, 'W', WP); 
    XS = cols(-.205, -.185, -.160, -.13, -.09, -.045, 0, .045, .09, .13, .160, .185, .205, .23, .26, .30, .36, .46, .56, .62, .660, .682, .690)
    for X in (XS, XL): strip(c, X, stop_, sbot, -.5225, 's', SP)
    # a black gap between wood and silver, further out nearly closed; in the middle the box with the vents
    G = np.array([[[x, float(cbot(abs(x)))+.004, -.5300+bow(x)], [x, float(stop_(abs(x)))-.004, -.5300+bow(x)]] for x in cols(-.690, -.66, -.62, -.594)]); net(c, G, 'o', (0, 0, 1)); G = np.array([[[x, float(cbot(abs(x)))+.004, -.5300+bow(x)], [x, float(stop_(abs(x)))-.004, -.5300+bow(x)]] for x in cols(.205, .25, .32, .46, .60, .66, .690)]); net(c, G, 'o', (0, 0, 1))
    zf = -.5215; F = Fr.look((0, 0, zf), (0, 0, 1)); X = np.linspace(-.200, .200, 17); up = [(x, float(cbot(abs(x)))+.002) for x in X]; lo = [(x, float(stop_(abs(x)))-.002) for x in X]; o = np.array(lo+up[::-1]); ho = []
    for s in (-1, 1): q = [(s*x, y) for x, y in ((.0560, .1115), (.120, .1165), (.1560, .1230), (.1820, .1330), (.1860, .1480), (.1800, .1520), (.0560, .1520))]; q = poly(q, [.003, .02, .02, .012, .008, .004, .003], 2); ho.append(q)
    bend = lambda x, y: bow(x); c.add('Hard', plate(o, .004, 0, [(q, 0, .0010) for q in ho], xs=(-.12, -.06, 0, .06, .12), bend=bend), (20, 19, 18), F, 50)
    for s, q in zip((-1, 1), ho):
        i = inset(q, -.0002); c.add('Hard', shift(recess(i, .030, 0), 0, 0, float(bow(.12))), (13, 12, 11), F); f = F.at(0, 0, float(bow(.12)))
        for x in np.linspace(.070, .172, 9): c.add('Hard', bar(.0016, .036, .010, faces='FLR'), (25, 24, 23), f.at(s*x, .1330, -.0140))
        for y, a, b in ((.1420, .057, .1845), (.1265, .057, .1660)): c.add('Hard', bar(b-a, .0030, .013, faces='FUD'), (33, 32, 31), f.at(s*(a+b)/2, y, -.0010).turn('x', -10))
        c.add('Detail', key(.050, .0048, .008, .0014), fr=f.at(s*.112, .1420, .0024), sw='satin'); thumb(c, F.at(s*.0435, .1310, float(bow(.04))+.0035), .042, .0130)
    # the clock: a brushed square with a round dark face, standing a little forward
    f = Fr.look((0, .1300, zf+bow(0)+.0080), (0, .03, 1)); o = rect(.0560, .0520, .004, 2); c.add('Detail', loft([ring3(inset(o, -.0030), -.010), ring3(inset(o, -.0020), -.002), ring3(o, .0004), ring3(inset(o, .0014), .0004)]), fr=f, sw='satin'); c.add('Detail', plate(inset(o, .0010), .003, .0006, uvbox=(-.0270, -.0260, .0270, .0260, *c.sheet.uv['clock'])), fr=f, keep=True)
    c.add('Detail', lathe([(.0212, .0034), (.0222, .0052), (.0238, .0046), (.0246, .0003)], 32), fr=f, sw='chrome', crease=60)
SC = Fr.look((0, .2570, -.5900), (0, .12, 1)); PN = Fr.look((0, .0215, -.5085), (0, .10, 1))
def middle(c):
    add = c.add; f = SC; o = rect(.3260, .1290, .006, 3); add('Detail', loft([ring3(inset(o, .012), -.030), ring3(inset(o, .002), -.022), ring3(o, -.014), ring3(o, -.0016), ring3(inset(o, .0016), 0), ring3(inset(o, .0030), 0)], cap0=True), fr=f, sw='satin', crease=50); add('Detail', plate(inset(o, .0030), .004, .0010), fr=f.at(0, 0, .0004), sw='gloss')
    c.look('lx57Nav', font='Arimo', bg=(20, 24, 30), fg=(238, 238, 240), dim=(166, 170, 178), acc=(96, 150, 214), item=(232, 232, 236), sel=(58, 78, 112), home='wide', park='plan', top='topS', strip='bottom', listAl='l', radio='FM'); c.screen('screen', 'lx57Nav', f.at(0, .0010, .0040), .2920, .1095)
    # behind the screen the dash closes up to it
    add('Hard', rbox(.300, .070, .040, .010), LOW, f.at(0, -.020, -.040))
    # the panel: a dark gloss shield, bowed, silver line below
    X = np.linspace(-.134, .134, 13); lo = [(x*.80, -.0690+.008*(x/.134)**2) for x in X]; up = [(.1335, float(sbot(.134))-.0235), (0, .0660), (-.1335, float(sbot(.134))-.0235)]
    up = [(x, float(sbot(abs(x)))-.0215-.0010) for x in X[::-1]]; o = np.array(lo+up); bend = lambda x, y: .010*(1-(x/.134)**2); add('Detail', plate(o, .010, .0012, uvbox=(-.134, -.069, .134, .069, *c.sheet.uv['panel']), xs=np.linspace(-.12, .12, 9), bend=bend), fr=PN, keep=True, crease=60)
    P = np.array([(x*.80, -.0712+.008*(x/.134)**2, bend(x*.8, 0)+.0010) for x in X]); add('Detail', sweep(PN(P), rect(.0052, .0064, .0016, 1), (0, 1, .1)), sw='satin')
    u = c.sheet.uv['panel']; q = lambda x0, y0, x1, y1: (u[0]+x0/268*(u[2]-u[0]), u[3]-y1/138*(u[3]-u[1]), u[0]+x1/268*(u[2]-u[0]), u[3]-y0/138*(u[3]-u[1])); add('Detail', shift(key(.036, .016, .004, .0010, q(116, 29, 152, 45)), 0, .0320, .0140), fr=PN, keep=True)
    for s in (-1, 1): f = PN.at(s*.1060, .0520, bend(.106, 0)); add('Hard', lathe([(.0125, .0100), (.0150, .0060), (.0160, .0)], 24), (15, 14, 13), f); add('Detail', lathe([(0, .0205), (.0092, .0205), (.0108, .0192), (.0114, .0060)], 24), fr=f, sw='satin'); add('Detail', lathe([(.0114, .0100), (.0138, .0094), (.0142, .0070)], 24), fr=f, sw='dark')
    # below it the sloping lid with its small silver pull, and dark cheeks
    G = np.array([[[x*w, y, z] for x in (-1, 0, 1)] for y, z, w in ((-.0560, -.5080, .110), (-.0800, -.4750, .1080), (-.1060, -.4350, .1060), (-.1140, -.4180, .1055))]); net(c, G, 'g', (0, 1, .6)); d = unit(A(0, .040, .033)); f = Fr.look((0, -.0850, -.4672), (0, .84, .54)); add('Hard', plate(rect(.200, .0016, 0, 1), .002, 0), HOLE, f.at(0, -.0100, .0037)); lay(c, 'Detail', rect(.036, .0050, .002, 1), f, .0066, .005, .0014, sw='satin')
LOWS = [(-.5250, .1400), (-.5140, .1360), (-.5030, .1240), (-.4960, .1000), (-.4930, .0700), (-.4960, .0430), (-.5060, .0265), (-.5070, .0230), (-.4990, .0140), (-.5010, -.0250), (-.5100, -.0660), (-.5280, -.0880), (-.600, -.0980), (-.780, -.1060)]
def lower(c):
    """Below the bow: the padded passenger's side with the glove box, the driver's knee panel, the two sewn legs that run down into the console."""
    add = c.add; L = np.array(LOWS); n0 = len(c.L); XP = cols(.150, .17, .21, .27, .38, .50, .60, .650, .674, .686, .690)
    def low(x, k=1.): q = L.copy(); q[:, 0] += endz(x)*.8; q[:3, 1] += float(sbot(abs(x)))-.1445; return q
    P = np.swapaxes(np.array([sect(low(x), x) for x in XP]), 0, 1); g = facing(grid(P), (0, 0, 1)); y = g[0][:, 1]; add('Leather', g, np.where((y < -.075)[:, None], A(21, 20, 19), tone(g[0], BLK, .08, .12, 4)), crease=50); s = Lay(c, n0, len(c.L))
    seam(c, s, [(.225, .1190, 0), (.45, .1200, 0), (.670, .1120, 0)], (0, 0, -1), 'seamb'); seam(c, s, [(.235, .0360, 0), (.45, .0360, 0), (.670, .0360, 0)], (0, 0, -1), 'seamb')
    J = [(.236, .0060), (.236, -.0600), (.250, -.0760), (.620, -.0760), (.632, -.0600), (.632, .0060)]; Q, N = s([(x, y, 0) for x, y in J], (0, 0, -1), .04); add('Hard', tube(Q+N*.0002, .0014, 4, (0, 0, 1), caps=False), (9, 8, 7)); f = Fr.look((.300, -.0080, -.4990), (0, 0, 1)); lay(c, 'Detail', rect(.056, .0150, .004, 2), f, .0050, .006, .0016, sw='dark')
    # the driver's side: a lower edge that leaves room for the knees, the joint of the knee pad, a row of keys, a small lid
    XD = cols(-.690, -.684, -.670, -.64, -.60, -.52, -.45, -.385, -.32, -.26, -.21, -.150); n1 = len(c.L)
    def low2(x): q = low(x); q[3:10, 0] -= .014*smooth(-.62, -.56, x); q[5:9, 0] = np.interp(q[5:9, 1], [.014, .07], [q[9, 0], q[4, 0]]); return q
    P = np.swapaxes(np.array([sect(low2(x), x) for x in XD]), 0, 1); g = facing(grid(P), (0, 0, 1)); add('Leather', g, tone(g[0], SOFT, .07, .12, 5), crease=50); s2 = Lay(c, n1, len(c.L)); f = Fr.look((-.6400, .1000, -.4960), (0, .05, 1)); lay(c, 'Detail', rect(.0720, .0180, .003, 2), f, .0045, .006, .0012, pic='lowsw')
    J = [(-.572, .0800), (-.572, -.050), (-.555, -.0720), (-.250, -.0720), (-.240, -.050), (-.240, .0800)]; Q, N = s2([(x, y, 0) for x, y in J], (0, 0, -1), .04); add('Hard', tube(Q+N*.0002, .0014, 4, (0, 0, 1), caps=False), (9, 8, 7)); f = Fr.look((-.6400, .0250, -.4990), (0, 0, 1)); lay(c, 'Hard', rect(.078, .090, .006, 2), f, .0042, .006, .0016, (32, 31, 30)); lay(c, 'Hard', rect(.030, .010, .003, 1, 0, .028), f, .0082, .004, .0010, LOW)
    for x, n in ((-.243, .0350), (-.243, .0100)): f = Fr.look((x, n, -.5000), (.15, 0, 1)); lay(c, 'Detail', rect(.020, .017, .002, 1), f, .0044, .006, .0012, sw='key')
    for xs_, y1 in (((-.186, .10, .36, .62), .183), ((-.31, -.186), .112)): add('Hard', facing(grid(np.array([[[x, y, -.560] for x in xs_] for y in (-.07, y1)])), (0, 0, 1)), HOLE)      # nothing shows through between legs, vents and panel
    # the legs: broad above under the bow, slim where they run into the console's sides
    for sd in (-1, 1):
        K = spline(np.array([(.2010, .1160, -.5170), (.1930, .0750, -.5060), (.1800, .0150, -.4960), (.1650, -.0420, -.4780), (.1510, -.0850, -.4400), (.1420, -.1050, -.3850), (.1380, -.1130, -.330)])*[sd, 1, 1], 17); t = np.linspace(0, 1, 17); w = np.interp(t, [0, .25, .6, 1], [.0300, .0420, .0360, .0170]); d = np.interp(t, [0, .10, .3, .65, 1], [.010, .0280, .0350, .0330, .0160]); e = np.linspace(0, 2*pi, 18, endpoint=False); n2 = len(c.L)
        T = unit(np.gradient(K, axis=0)); U = A(sd, 0, 0)-T*(T@A(sd, 0, 0))[:, None]; U = unit(U); V = np.cross(T, U); V = np.where((V[:, 2]+V[:, 1]*.6 < 0)[:, None], -V, V); G = K[:, None]+U[:, None]*(sq(np.cos(e), .75)[None, :, None]*w[:, None, None])+V[:, None]*(sq(np.sin(e), .8)[None, :, None]*d[:, None, None]); g = grid(G, cv=True); n = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]); m = g[0][g[1]].mean(1); ax = K[np.abs(m[:, None]-K[None]).sum(-1).argmin(1)]
        g = g if (n*(m-ax)).sum() > 0 else flip(g); add('Leather', g, tone(g[0], BLK, .07, .10, 6), crease=60); s3 = Lay(c, n2, len(c.L)); k = np.arange(1, 16); seam(c, s3, K[k]-U[k]*w[k, None]*.62, (0, -.45, -1), 'seamb', gap=.0036)
        if sd < 0: Q, N = s3([K[4]+U[4]*.004], (0, -.1, -1), None); f = Fr.look(Q[0], N[0]); add('Detail', on(c, 'start', disc(circle(.0180, 26), .0052), (-.019, -.019, .019, .019)), fr=f, keep=True); add('Detail', lathe([(.0160, .0050), (.0166, .0072), (.0186, .0072), (.0202, .0040), (.0206, -.006)], 28), fr=f, sw='chrome')
    # board over the feet, the dash's ends that show when a door is open
    add('Hard', facing(grid(np.array([[[x, y, z] for x in (-.688, -.35, 0, .35, .688)] for y, z in ((-.1115, -.772), (-.126, -.900))])), (0, -1, 0)), LOW)
    for sd in (-1, 1):
        g = facing(grid(np.array([[[sd*.690, y, z] for z in np.linspace(z0, z1, 3)] for y, z0, z1 in ((.268, -.84, -.585), (.235, -.86, -.5740), (.150, -.87, -.5540), (.07, -.87, -.528), (-.03, -.87, -.533), (-.085, -.86, -.560), (-.102, -.84, -.60))])), (sd, 0, 0)); add('Hard', g, SOFT)
