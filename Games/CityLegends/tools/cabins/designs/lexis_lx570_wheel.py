"""The hood with its dials, the column with two stalks, and the wheel: dark wood above and below, sewn leather at 9 and 3, a plain airbag with a raised round middle."""
from lexis_lx570_base import *
from lexis_lx570_pics import DR, RY0, SMALL, ANG
DW, DH = .3600, .12375; KD = DW/.384                                                          # the dial picture as placed
D = Fr.look((CX, .2090, -.6150), (0, np.sin(rad(13)), np.cos(rad(13))))
def facing_in(g):
    """A closed tube whose outer end must look outwards: decided at its topmost outer faces."""
    V, F = g[0], g[1]; n = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]); m = V[F].mean(1); k = (m[:, 1] > np.percentile(m[:, 1], 85)) & (m[:, 2] < -.58); return g if n[k][:, 1].sum() > 0 else flip(g)
def hood(c):
    from lexis_lx570_dash import TOPS, HX
    add = c.add; m = A(0, -.005); N = 44; YM = .2050
    F0 = rays(poly([(-.186, -.078), (.186, -.078), (.194, .035), (.180, .080), (.135, .1050), (.075, .1130), (-.075, .1130), (-.135, .1050), (-.180, .080), (-.194, .035)], [.025, .025, .06, .06, .08, .15, .15, .08, .06, .06], 5), N, m)
    B0 = rays(poly([(-.177, -.0590), (.177, -.0590), (.177, .040), (.150, .0600), (-.150, .0600), (-.177, .040)], [.02, .02, .03, .04, .04, .03], 4), N, m); zf = lambda o: -.5450+.020*smooth(.02, -.07, o[:, 1]); ring = lambda o, z: np.c_[CX+o[:, 0], YM+o[:, 1], np.broadcast_to(z, len(o))]
    bk = D(np.c_[B0, np.full(N, .0010)]); fr = ring(inset(F0, .0060), zf(F0)); mid = fr*.5+bk*.5; mid[:, 1] += .003*(F0[:, 1] > 0); up = smooth(.0, .06, F0[:, 1]); wide = lambda k: np.c_[F0[:, 0]*(1+.10*k), F0[:, 1]]
    out = [ring(F0, zf(F0)-.009), ring(F0+np.c_[0*up, .001*up], zf(F0)-.050), ring(wide(.35)+np.c_[0*up, -.003*up], -.680), ring(wide(.8)+np.c_[0*up, -.022*up], -.785), ring(wide(1.)+np.c_[0*up, -.060*up], -.850)]; lip = [fr, ring(inset(F0, .0030), zf(F0)+.0035), ring(inset(F0, .0008), zf(F0)+.0015)]
    g = facing_in(loft(np.array([bk, mid]+lip+out))); nh = len(c.L); V = g[0]; deep = (V[:, 2] < -.552) & (np.abs(V[:, 0]-CX) < .1905) & (V[:, 1] < .304) & (V[:, 1] > .128); add('Leather', g, tone(V, TOP, .07, .10, 8), crease=60)
    for s in (-1, 1):                                                                         # the dash turns in towards the hood on both sides
        X0 = HX[0] if s < 0 else HX[1]; w = lambda y: np.interp(y-YM, [-.078, .035, .080], [.186, .194, .180])-.0060; Z = [(z, y) for z, y in TOPS if z > -.80]+[(-.540, .1600), (-.545, .1300)]; G = [[[X0+s*.0004, y, z], [X0, y-dy, z-dz], [CX+s*w(y), y-dy, z-dz]] for z, y in Z for dy, dz in [((.008, .004) if z < -.565 else (.004, .022))]]
        for a, b in ((0, 1), (1, 2)): g = facing(grid(np.array([[q[a], q[b]] for q in G])), (-s, 0, 0) if a == 0 else (0, .5, 1)); add('Leather', g, SOFT, crease=50)
    Z = [(z, y) for z, y in TOPS if z <= -.60]; add('Leather', facing(grid(np.array([[[x, y-.0060, z] for x in np.linspace(HX[0]-.004, HX[1]+.004, 5)] for z, y in Z])), (0, 1, 0)), SOFT, crease=50)      # the dash goes on under the hood
    lay_ = Lay(c, nh, nh+1); P = [(CX+x, .5, -.566+.012*(x/.13)**2*0) for x in np.linspace(-.135, .135, 7)]; Q, n = lay_(P, (0, -1, 0), .03); ribbon(c, 'Detail', Q, n, 'seamb', .0080, .0036, .03)
    add('Dials', plate(rect(DW, DH, .010, 2), .003, 0, uvbox=(-DW/2, -DH/2, DW/2, DH/2, *c.sheet.uv['dials'])), fr=D, keep=True); mm = lambda x, y: (x*KD/1000, (66-y)*KD/1000)
    for dx, R in zip(DR, (45., 53.)): T = D.at(*mm(dx, RY0), 0); r = R*KD/1000; add('Detail', lathe([(r-.0004, .0037), (r+.0004, .0082), (r+.0022, .0094), (r+.0040, .0080), (r+.0046, .0004)], 40), fr=T, sw='satin', crease=60)
    needles = {}
    for k, dx, y, L, z, w in (('speed', DR[1], RY0, .0375, .0092, .0010), ('rpm', DR[0], RY0, .0300, .0092, .0010), ('fuel', SMALL[3][0], SMALL[3][1], .0130, .0050, .0007)):
        x, y = mm(dx, y); rest = dict(speed=-133, rpm=-133, fuel=142)[k]; needles[k] = (x, y, L, rest, 0); a = rad(-rest); R = np.array([[np.cos(a), np.sin(a), 0], [-np.sin(a), np.cos(a), 0], [0, 0, 1]])
        V = A((-w*1.5, -L*.10, z), (w*1.5, -L*.10, z), (w*.6, L, z), (-w*.6, L, z), (0, -L*.10, z+w), (0, L, z+w*.6)); g = (V, np.array([(0, 1, 4), (1, 2, 5), (1, 5, 4), (2, 3, 5), (3, 0, 4), (3, 4, 5)])); add('Needle_'+k, (g[0]@R+[x, y, 0], g[1]), fr=D, sw='white', keep=True); q = .0078 if L > .02 else .0036
        add('Hard', shift(lathe([(0, z+.0040), (q*.84, z+.0038), (q, z+.0028), (q, 0)], 18), x, y, 0), (20, 20, 22), D, keep=True)
    c.info.update(dial=D, needles=needles, scales=dict(speed=('kmh', '0:-133,260:133'), rpm=('redline', '0:-133,7000:133'), fuel=('share', '0:142,1:38')))
    c.lamps(D, DW, DH, **{k: (x*KD, y*KD, z*KD) for k, (x, y, z) in dict(left=(176, 16, 8), right=(202, 16, 8), engine=(108, 84, 7), battery=(94, 50, 6.5), oil=(108, 48, 6.5), temp=(122, 50, 6.5), brake=(270, 48, 7), abs=(256, 52, 6.5), airbag=(284, 52, 6.5), belt=(252, 84, 6.5), tc=(286, 84, 6.5), tcoff=(269, 105, 6), high=(269, 84, 7), low=(122, 84, 6.5), hand=(108, 60, 6.5), fuel=(338, 104, 5)).items()})
TILT = 24; WH = Fr.look((CX, .1500, -.3950), (0, np.sin(rad(TILT)), np.cos(rad(TILT)))); RW, GW = .1930, .0165
def column(c, W=None):
    W = WH; add = c.add; o = lambda k, dy, z: ring3(rect(.118*k, .104*k, .030*k, 3)+[0, dy], z); add('Hard', loft([o(.96, -.014, -.200), o(1, -.014, -.0960), o(.955, -.014, -.0957), o(.955, -.014, -.0933), o(1, -.014, -.0930), o(1, -.014, -.066), o(.93, -.014, -.060)], cap1=True), SOFT, W, 45); e = np.linspace(0, 2*pi, 14, endpoint=False)
    for s, n in ((-1, 'StalkTurn'), (1, 'StalkWipe')):
        a, b = A(s*.052, .004, -.080), A(s*.158, .020, -.066); d = unit(b-a); L = np.linalg.norm(b-a); f = Fr.look(W(a), W.x*d[0]+W.y*d[1]+W.z*d[2], W.y); sec = lambda x, kx, ky: f(np.c_[sq(np.cos(e), .8)*kx, sq(np.sin(e), .7)*ky, np.full(14, x)])
        add(n, loft([sec(*q) for q in ((0, .0070, .0070), (.040, .0072, .0074), (.046, .0098, .0100), (L-.030, .0102, .0104), (L-.0295, .0088, .0090), (L-.0260, .0088, .0090), (L-.0255, .0104, .0108), (L-.003, .0100, .0104), (L, .0076, .0080))], cap1=True), (25, 25, 27), None, 45); add('Hard', lathe([(.0095, .0050), (.0130, .0042), (.0140, -.003)], 14), LOW, f); c.info.setdefault('moves', {})[n] = dict(part=n, at=W(a).round(4).tolist(), axis=W.z.round(4).tolist())
    a, b = A(.048, -.048, -.060), A(.118, -.092, -.048); d = unit(b-a); L = np.linalg.norm(b-a); f = Fr.look(W(a), W.x*d[0]+W.y*d[1]+W.z*d[2], W.y); r3 = lambda x, w, h: f(ring3(rect(w, h, min(w, h)*.4, 2), x)); add('Hard', loft([r3(*q) for q in ((0, .011, .011), (L-.040, .0115, .0125), (L-.036, .0170, .0200), (L-.004, .0185, .0215), (L, .0150, .0180))], cap1=True), (22, 22, 24), None, 45)      # the little cruise stalk
ARC = (33, 147, 209, 250, 290, 331)                                                           # where wood and leather meet (degrees, 0 = right, against the clock)
def wood_colour(c, l, seed=5):
    """Fine dark stripes that run along the rim, by corner: the glossy part has no picture of its own."""
    q = WH.inv(l['p'].reshape(-1, 3)); a = np.degrees(np.arctan2(q[:, 1], q[:, 0])); r = np.hypot(q[:, 0], q[:, 1])-(RW-GW); u = np.round(np.degrees(np.arctan2(q[:, 2], r))/20).astype(int); g = np.random.default_rng(seed); k = g.uniform(0, 1, 40); w = np.clip(k[u % 40]*.8+.25*np.sin(rad(a*3.1)+u*1.7), 0, 1)[:, None]; l['c'] = (A(44, 25, 19)*(1-w)+A(118, 66, 45)*w).reshape(l['p'].shape); l['tag'] = 'wood'
def wheel(c):
    add = lambda g, col, fr=WH, cr=46, part='Wheel', **k: c.add(part, g, col, fr, cr, **k); R = RW-GW; a = np.unique(np.round(np.r_[np.linspace(0, 360, 49), [e+d for e in ARC for d in (-.55, .55)]], 2)); q = rad(a); t = np.linspace(-pi, pi, 15)
    Q, U = np.meshgrid(q, t, indexing='ij'); side = np.exp(-((((a+90) % 180)-90)/30)**2); k = (GW*(.95+.09*side))[:, None]; rr = R+k*np.cos(U)*.95; P = np.stack([rr*np.cos(Q), rr*np.sin(Q), k*np.sin(U)*1.06], -1); P[-1] = P[0]; P[:, -1] = P[:, 0]; mid = (a[1:]+a[:-1])/2
    wood = ((mid > ARC[0]) & (mid < ARC[1])) | ((mid > ARC[2]) & (mid < ARC[3])) | ((mid > ARC[4]) & (mid < ARC[5])); row = np.where(np.any([np.abs(mid-e) < .6 for e in ARC], 0), 's', np.where(wood, 'w', 'l')); n0 = len(c.L); E.quilt(c, P, np.repeat(row[:, None], len(t)-1, 1), dict(w=('Pad', (60, 34, 26)), l=('Wheel', (40, 40, 42)), s=('Wheel', (9, 9, 10))), WH, 62)
    for l in c.L[n0:]:
        if l['part'] == 'Pad': wood_colour(c, l)
    for i in range(120):                                                                     # the sewing inside the leather parts
        d = 3*i+1.5; w = any(x < d < y for x, y in ((ARC[0]-2, ARC[1]+2), (ARC[2]-2, ARC[3]+2), (ARC[4]-2, ARC[5]+2)))
        if w: continue
        b = rad(d); g_ = GW*(.95+.09*np.exp(-((((d+90) % 180)-90)/30)**2)); o = WH([(R-g_*.95)*np.cos(b), (R-g_*.95)*np.sin(b), .0]); z = -(np.cos(b)*WH.x+np.sin(b)*WH.y); add(bar(.0072, .0013, .0008, faces='F'), (96, 96, 98), Fr(o, WH.z, np.cross(z, WH.z)).at(0, 0, .0012).turn('z', 58 if i % 2 else 122))
    # the airbag's cover: broad and rounded, a round raised middle, nothing on it
    o = poly([(-.0560, .0640), (.0560, .0640), (.0860, .0400), (.0915, .0060), (.0800, -.0330), (.0520, -.0700), (.0280, -.0820), (-.0280, -.0820), (-.0520, -.0700), (-.0800, -.0330), (-.0915, .0060), (-.0860, .0400)], [.03, .03, .03, .03, .05, .04, .03, .03, .04, .05, .03, .03], 3); r_ = lambda x, y: np.hypot(x, (y-.0020)*1.04)
    dome = lambda x, y: -.0060-.0165*(x/.092)**2-.0120*((y+.005)/.080)**2+.0052*smooth(.0665, .0590, r_(x, y)); T = np.linspace(0, 2*pi, 28, endpoint=False); rings = [o]; O = rays(o, 40, A(0, 0)); G = []
    for f in (1., .965, .93): i = inset(O, (1-f)*.09); G.append(np.c_[i, dome(i[:, 0], i[:, 1])-(.0300, .0040, 0)[(1., .965, .93).index(f)]])
    d_ = unit(O)
    for rr_ in (.0675, .0655, .0630, .0605, .0580, .030): p_ = d_*np.minimum(rr_, np.linalg.norm(inset(O, .0080), axis=1))[:, None]; G.append(np.c_[p_, dome(p_[:, 0], p_[:, 1])])
    add(loft(np.array(G), cap1=True), (47, 47, 49), cr=50)
    # arms at 9 and 3: silver frame, a dark field with the keys, two keys below it
    b2 = lambda x, y: -.0190+.0140*smooth(.090, .165, np.abs(x)); sil = (186, 184, 180)
    for s in (-1, 1):
        m = lambda P: (lambda o: o if s > 0 else o[::-1])(np.asarray(P, float)*[s, 1]); arm = m([(.070, -.030), (.140, -.0290), (.1640, -.0180), (.1690, .0060), (.1660, .0300), (.1480, .0390), (.070, .0420)]); arm = poly(arm, [.004, .012, .012, .02, .016, .014, .004] if s > 0 else [.004, .014, .016, .02, .012, .012, .004], 3); add(plate(arm, .018, .0040, seg=2, xs=(-.14, -.11, .11, .14), bend=lambda x, y: b2(x, y)-.0080), (30, 30, 32), cr=50)
        fr_ = m([(.0830, -.0120), (.1520, -.0105), (.1610, .0020), (.1590, .0250), (.1440, .0350), (.0830, .0375)]); r5 = [.003, .010, .014, .014, .014, .003]; fr_ = poly(fr_, r5 if s > 0 else r5[::-1], 3); hole = inset(fr_, .0040); add(plate(fr_, .010, .0014, [(hole, .004, .0008)], xs=(-.14, -.11, .11, .14), bend=b2), sil, cr=50, part='Pad'); wheel_keys(c, s, b2)
    # the leg at 6, spreading into the leather below
    y = A(-.050, -.075, -.100, -.125, -.148, -.166); w = A(.043, .040, .039, .043, .054, .064); z = A(-.030, -.0250, -.0190, -.0120, -.0040, .0020); X = np.linspace(-1, 1, 9); P = np.array([[[x*b, a, d-.0110*abs(x)**3] for x in X] for a, b, d in zip(y, w, z)]); g = facing(grid(P), (0, 0, 1)); add(g, (34, 34, 36), cr=60); add(facing(grid(np.array([[[s*b, a, d-.0110], [s*(b-.004), a, d-.028]] for a, b, d in zip(y, w, z)])), (s, 0, 0)), (28, 28, 30)) if False else [add(facing(grid(np.array([[[s*b, a, d-.0110], [s*(b-.006), a, d-.030]] for a, b, d in zip(y, w, z)])), (s, 0, 0)), (28, 28, 30)) for s in (-1, 1)]
    add(lathe([(.034, -.0690), (.044, -.0720), (.046, -.078)], 18), (22, 22, 24)); add(plate(poly([(-.080, -.055), (.080, -.055), (.090, .030), (-.090, .030)], .02, 2), .030, .004), (22, 22, 24), WH.at(0, 0, -.0400))
    for s in (-1, 1): o = poly(A((-.150, .030), (-.098, .030), (-.100, .062), (-.122, .070), (-.143, .056))*[-s, 1], [.004, .004, .010, .012, .012], 3); n = 'PaddleL' if s < 0 else 'PaddleR'; c.add(n, plate(o, .004, .0014, back=True, bend=lambda x, y: -.0360+.06*(np.abs(x)-.10)), (132, 131, 128), WH); c.info.setdefault('moves', {})[n] = dict(part=n, at=WH([s*.095, .046, -.038]).round(4).tolist(), axis=WH.y.round(4).tolist())
    c.info.update(wheel=WH.o.tolist(), tilt=TILT)
def wheel_keys(c, s, b2):
    """Real little caps with signs of thin bars: they belong to the wheel and turn with it."""
    K, W2 = (40, 41, 44), (214, 215, 214); X = lambda x: s*x; cap = lambda x0, x1, y0, y1, r=.0016: c.add('Wheel', plate(rect(abs(x1-x0), y1-y0, r, 2, X((x0+x1)/2), (y0+y1)/2), .0050, .0009, bend=lambda x, y: b2(x, y)+.0020), K, WH, 40)
    def flat(o): g = disc(np.asarray(o, float), 0); g[0][:, 2] = b2(g[0][:, 0], g[0][:, 1])+.0060; c.add('Wheel', g, W2, WH)
    bar_ = lambda x, y, w, h: flat(rect(w, h, 0, 1, x, y))
    def chev(x, y, a, k=.0030): R = A((np.cos(a), np.sin(a)), (-np.sin(a), np.cos(a))); flat((A((-k, -.0014), (0, .0010), (k, -.0014), (k, -.0002), (0, .0024), (-k, -.0002))@R+[x, y])[::1])
    c.add('Hard' if False else 'Wheel', plate(rect(.0740, .0410, .008, 2, X(.1215), .0125), .004, 0, bend=lambda x, y: b2(x, y)-.0030), (12, 12, 13), WH)
    if s < 0:                                                                                 # from the rim inwards: volume, seek, mode and voice; below: the two phones
        cap(.1365, .1545, .0135, .0295, .004); cap(.1365, .1545, -.0065, .0115, .004); bar_(X(.1455), .0125, .0150, .0010); bar_(X(.1455), .0215, .0056, .0010); bar_(X(.1455), .0215, .0010, .0056); bar_(X(.1425), .0025, .0040, .0010); bar_(X(.1480), .0025, .0020, .0034); cap(.1195, .1345, -.0065, .0310); chev(X(.1270), .0220, 0); chev(X(.1270), .0020, pi)
        cap(.0890, .1175, .0140, .0315); cap(.0890, .1175, -.0065, .0120); [bar_(X(.1033), .0228+d, .0100, .0010) for d in (-.0032, 0, .0032)]; flat(circle(.0018, 12)+[X(.1060), .0046]); flat(np.r_[circle(.0030, 24)[12:24], circle(.0016, 24)[12:24][::-1]]*[1, .9]+[X(.1060), -.0004]); [flat(np.r_[circle(r, 30)[27:30], circle(r, 30)[:4], circle(r-.0009, 30)[:4][::-1], circle(r-.0009, 30)[27:30][::-1]]+[X(.1040), .0040]) for r in (.0062, .0084)]
        for x0, a in ((.1060, .6), (.0890, 0)): cap(x0, x0+.0152, -.0265, -.0150); flat(np.r_[circle(.0040, 30)[2:14], circle(.0022, 30)[2:14][::-1]]@A((np.cos(a), np.sin(a)), (-np.sin(a), np.cos(a)))+[X(x0+.0076), -.0225])
    else:                                                                                     # four-way pad with its middle key, back and display; below: lane and distance
        cap(.0890, .1290, -.0065, .0310, .003); c.add('Wheel', plate(rect(.0150, .0110, .002, 2, X(.1090), .0122), .0030, .0008, bend=lambda x, y: b2(x, y)+.0058), (30, 31, 33), WH); [chev(X(.1090)+dx, .0112+dy, a) for dx, dy, a in ((0, .0125, 0), (0, -.0125, pi), (-.0145, 0, pi/2), (.0145, 0, -pi/2))]; cap(.1310, .1540, .0135, .0290, .004); cap(.1310, .1540, -.0065, .0115, .004); bar_(X(.1425), .0125, .0170, .0010)
        bar_(.1425, .0224, .0052, .0010); bar_(.1425, .0196, .0052, .0010); bar_(.1452, .0210, .0010, .0036); flat(A((.1376, .0224), (.1400, .0204), (.1400, .0244))); [bar_(.1425+d, .0025, .0009, .0064) for d in (-.0042, .0042)]; [bar_(.1425, .0025+d, .0093, .0009) for d in (-.0032, .0032)]
        for x0 in (.0890, .1060): cap(x0, x0+.0152, -.0265, -.0150); bar_(x0+.0076, -.0208, .0034, .0050); bar_(x0+.0040, -.0208, .0008, .0060); bar_(x0+.0112, -.0208, .0008, .0060)
