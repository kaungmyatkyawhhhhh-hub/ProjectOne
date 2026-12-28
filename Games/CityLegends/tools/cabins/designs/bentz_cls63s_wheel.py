"""bentz_cls63s: the five dials in three tubes, column with its one stalk, the wheel, pedals."""
from bentz_cls63s_dash import *
DW, DH = .336, .136; D = Fr.look((CX, .1650, -.6600), (0, np.sin(rad(14)), np.cos(rad(14))))
dp = lambda x, y: (x/1000-DW/2, DH/2-y/1000)
def needle(c, part, x, y, a, r0, r1, z, w):
    """A silver blade with a red heart, from r0 to r1 of its hub, a degrees clockwise from the top."""
    t = rad(-a); R = np.array([[np.cos(t), -np.sin(t), 0], [np.sin(t), np.cos(t), 0], [0, 0, 1]])
    for k, sw, dz in ((1., 'white', 0), (.42, 'needlered', .0010)): b = shift(bar(1, 1, .0010, faces='FLRUD'), 0, 0, 0); V = b[0]*[2*w*k, r1-r0-(0 if k == 1 else .004), 1]; V[:, 1] += (r0+r1)/2; V[:, 0] *= 1-.35*(V[:, 1]-r0)/(r1-r0); c.add(part, (V@R.T+[x, y, z+dz], b[1]), fr=D, sw=sw, keep=True)
def cluster(c):
    c.add('Dials', plate(rect(DW, DH, .030, 5), .004, 0, uvbox=(-DW/2, -DH/2, DW/2, DH/2, *c.sheet.uv['dials'])), fr=D, keep=True)
    for (x, y), R, H in (((168, 66), .0615, .0270), ((54, 81), .0496, .0210), ((282, 81), .0496, .0210)):
        T = D.at(*dp(x, y)); n = 40 if R > .06 else 32; c.add('Detail', lathe([(R-.0036, H-.0016), (R-.0026, H), (R-.0008, H), (R, H-.0022), (R, H-.008)], n), fr=T, sw='chrome', crease=60); c.add('Hard', lathe([(R-.0074, .0038), (R-.0050, H*.6), (R-.0036, H-.0016)], n), (15, 15, 17), T, 60); c.add('Hard', lathe([(R, H-.008), (R+.0010, .001)], 32), (20, 20, 22), T, 60)
    N = {}
    for k, (px, py), r0, L, rest, z, w in (('speed', DP['speed'], .0340, .0505, -123.5, .0060, .0012), ('rpm', DP['rpm'], -.0080, .0318, -133, .0100, .0011), ('fuel', DP['fuel'], -.0060, .0245, -128, .0100, .0010)): x, y = dp(px, py); N[k] = (x, y, L, rest, 0); needle(c, 'Needle_'+k, x, y, rest, r0, L, z, w)
    x, y = dp(*DP['temp']); needle(c, 'Detail', x, y, 92, -.0060, .0245, .0082, .0010)
    for k, q in (('rpm', .0050), ('fuel', .0040), ('temp', .0040)): x, y = dp(*DP[k]); c.add('Hard', shift(lathe([(0, .0144), (q*.8, .0142), (q, .0130), (q, 0)], 16), x, y, 0), (34, 35, 38), D, keep=True)
    c.info.update(dial=D, needles=N, scales=dict(speed=('kmh', '0:-123.5,200:52.9,320:123.5'), rpm=('redline', '0:-133,8000:134.2'), fuel=('share', '0:-128,1:-52')))
    c.look('cls63Dash', bg=(24, 25, 27), fg=(236, 236, 230), dim=(90, 90, 92), acc=(236, 236, 230)); c.screen('seg', 'cls63Dash', *on_pic(D, DW, DH, 155, 51, 181, 61), glass=False)
    c.lamps(D, DW, DH, left=(144, 43, 5), right=(192, 43, 5), high=(48, 61, 5), low=(60, 58, 5), hand=(168, 109, 5.5), brake=(156, 107.5, 5), abs=(255, 95, 5), tc=(262, 99, 5), tcoff=(270, 100.5, 5), engine=(278, 98, 5), airbag=(255, 72, 4.5), belt=(262, 66, 4.5), battery=(74, 62, 5), oil=(180, 107.5, 5), fuel=(62, 99, 4))
TILT = 24; WH = Fr.look((CX, .1340, -.4350), (0, np.sin(rad(TILT)), np.cos(rad(TILT)))); GW = .0170; R0, YB = .1890, -.1600
px = lambda *P: np.array([((x-699)*.0005, (452-y)*.0005) for x, y in P])
def rimr(q):
    s_ = np.sin(q); return np.where(s_ < 0, 1/((1/(R0-GW))**12+(np.maximum(-s_, 1e-6)/-YB)**12)**(1/12), R0-GW)
def column(c):
    o = lambda k, dy, z: ring3(rect(.118*k, .100*k, .034*k, 3)+[0, dy], z); c.add('Hard', loft([o(.98, -.012, -.190), o(1, -.012, -.092), o(.955, -.012, -.0915), o(.955, -.012, -.089), o(1, -.012, -.0885), o(1, -.012, -.066), o(.93, -.012, -.060)], cap1=True), SOFT, WH, 45)
    a, b = A(-.052, .016, -.078), A(-.168, .030, -.062); d = unit(b-a); L = np.linalg.norm(b-a); f = Fr.look(WH(a), WH.x*d[0]+WH.y*d[1]+WH.z*d[2], WH.y); e = np.linspace(0, 2*pi, 16, endpoint=False); sq = lambda v, k: np.sign(v)*np.abs(v)**k; sec = lambda x, kx, ky: f(np.c_[sq(np.cos(e), .75)*kx, sq(np.sin(e), .7)*ky, np.full(16, x)])
    c.add('StalkTurn', loft([sec(*q) for q in ((0, .0070, .0076), (.020, .0076, .0090), (.040, .0084, .0124), (L-.034, .0092, .0134), (L-.0335, .0084, .0124), (L-.0310, .0084, .0124), (L-.0305, .0096, .0138), (L-.0190, .0096, .0138), (L-.0180, .0104, .0146), (L-.0030, .0104, .0146), (L, .0086, .0128))], cap1=True), (27, 27, 29), None, 45)
    a, b = A(-.050, -.032, -.080), A(-.128, -.046, -.068); c.add('Hard', tube([WH(a), WH(a*.4+b*.6), WH(b)], np.array([(.0060, .0070), (.0068, .0084), (.0066, .0080)]), 10, WH.y), (24, 24, 26))
def wheel(c):
    add = lambda g, col, cr=46, part='Wheel', fr=WH: c.add(part, g, col, fr, cr); SIL = (186, 187, 190); edges = (35, 145, 222, 318)
    a = np.unique(np.round(np.r_[np.linspace(0, 360, 61), [e+d for e in edges for d in (-.6, .6)]], 2)); q = rad(a); r = rimr(q); t = np.linspace(-pi, pi, 13); Q, U_ = np.meshgrid(q, t, indexing='ij'); thumbs = sum(np.exp(-(((a-w+180) % 360-180)/13)**2) for w in (24, 156)); grip = sum(np.exp(-(((a-w+180) % 360-180)/38)**4) for w in (-2, 182)); k = (GW*(.95+.07*grip+.10*thumbs))[:, None]
    rr = r[:, None]+k*np.cos(U_)*(.95+.06*thumbs[:, None]*(np.cos(U_) < 0)); P = np.stack([rr*np.cos(Q), rr*np.sin(Q), k*np.sin(U_)*1.03], -1); P[-1] = P[0]; P[:, -1] = P[:, 0]; mid = (a[1:]+a[:-1])/2
    row = np.where(np.any([np.abs(mid-e) < .7 for e in edges], 0), 's', np.where((mid < 35) | (mid > 318) | ((mid > 145) & (mid < 222)), 'p', 'l')); E.quilt(c, P, np.repeat(row[:, None], 12, 1), dict(p=('Wheel', (74, 75, 78)), l=('Wheel', (40, 41, 43)), s=('Wheel', (13, 13, 14))), WH, 62)
    for i in range(96):                                                                      # crossed black sewing on the inside of the rim
        b = rad(3.75*i+1.9); rb = float(rimr(np.array([b]))[0]); o = WH([(rb-GW*.955)*np.cos(b), (rb-GW*.955)*np.sin(b), .0005]); z = -(np.cos(b)*WH.x+np.sin(b)*WH.y); add(bar(.0068, .0013, .0008, faces='F'), (12, 12, 13), part='Wheel', fr=Fr(o, WH.z, np.cross(z, WH.z)).at(0, 0, .0016).turn('z', 58 if i % 2 else 122))
    # the airbag lid: a shield with a wide shoulder, plain round field in the middle
    o = px((548, 352), (600, 341), (699, 337), (798, 341), (850, 352), (876, 440), (868, 492), (792, 596), (766, 606), (632, 606), (606, 596), (530, 492), (522, 440)); o = poly(o, [.014, .03, .2, .03, .014, .03, .03, .03, .010, .010, .03, .03, .03], 3); dome = lambda x, y: -.0010-.0150*(np.abs(x)/.088)**2.2-.0130*(np.abs(y+.008)/.070)**2.2
    add(plate(o, .024, .0080, seg=3, xs=(-.066, -.044, -.022, 0, .022, .044, .066), ys=(-.055, -.030, -.01, .01, .030, .045), bend=dome), (44, 45, 48), 60); f = WH.at(0, 0, -.0004); add(lathe([(0, .0026), (.0150, .0024), (.0238, .0014), (.0246, .0002)], 34), (38, 39, 42), 60, fr=f); add(lathe([(.0246, .0008), (.0254, .0030), (.0268, .0030), (.0276, -.001)], 38), (196, 197, 200), 60, 'Pad', f)
    # silver: key panels and the V of the lower spoke in one piece
    half = A((553, 366), (497, 380), (443, 391), (424, 430), (400, 488), (512, 491), (566, 560), (606, 660), (628, 778), (636, 806), (699, 807), (699, 768), (652, 764), (645, 700), (636, 612), (606, 594), (530, 490), (524, 440)); half = px(*half); m_ = half*[-1, 1]; leg = np.r_[half[:10], m_[:10][::-1], m_[12:][::-1], half[12:]]
    lb = lambda x, y: -.0165+.0125*smooth(.095, .150, np.hypot(x, y))+.0255*smooth(-.112, -.146, y);        # low down the silver comes forward and wraps over the rim
    add(plate(poly(leg, .005, 2), .011, .0034, seg=2, xs=(-.13, -.11, -.09, .09, .11, .13), ys=(-.165, -.155, -.145, -.135, -.125, -.115, -.10, -.07), bend=lb), SIL, 50, 'Pad')
    add(plate(poly(px((655, 712), (743, 712), (747, 766), (651, 766)), .004, 3), .012, .0040, seg=2, ys=(-.150, -.143, -.136), bend=lambda x, y: lb(x, y)+.0045), (20, 20, 22)); [add(bar(.030-.004*i, .0012, .0010, faces='F'), (34, 34, 36), fr=WH.at(0, -.139-.006*i, float(lb(0, -.139-.006*i))+.0062)) for i in range(2)]
    for s in (-1, 1):
        h = px((436, 402), (520, 402), (500, 474), (418, 474))*[-s, 1]; h = poly(h if s < 0 else h[::-1], .003, 2); add(plate(h, .004, .0010, bend=lambda x, y: lb(x, y)+.0040), (13, 13, 14)); o = px((456, 386), (492, 379), (488, 396), (450, 400))*[-s, 1]; o2 = px((497, 378), (532, 371), (530, 393), (493, 396))*[-s, 1]; [add(plate(poly(z_ if s < 0 else z_[::-1], .001, 1), .004, .0008, bend=lambda x, y: lb(x, y)+.0044), (206, 207, 210), part='Pad') for z_ in (o, o2)]; keys(c, s, lb)
    add(lathe([(.036, -.020), (.050, -.036), (.054, -.056)], 20), (22, 22, 24)); add(plate(poly(px((540, 370), (858, 370), (870, 480), (780, 600), (620, 600), (528, 480)), .02, 2), .024, .004), (22, 22, 24), fr=WH.at(0, 0, -.0340))
    for s in (-1, 1):
        o = A((-.140, .006), (-.103, .006), (-.103, .042), (-.112, .0525), (-.126, .0500), (-.136, .036))*[-s, 1]; o = poly(o if s < 0 else o[::-1], [.003, .003, .012, .010, .010, .016], 3); n = 'PaddleL' if s < 0 else 'PaddleR'; c.add(n, plate(o, .004, .0014, back=True, bend=lambda x, y: -.0360+.16*(np.abs(x)-.10)), (150, 151, 154), WH); r_ = A((-.103, .006), (-.103, .020), (-.066, .016), (-.066, .008))*[-s, 1]; c.add(n, plate(r_[::-1] if s < 0 else r_, .004, .0008, back=True, bend=lambda x, y: 0*x-.0372), (60, 61, 64), WH)
    c.info.update(wheel=WH.o.tolist(), tilt=TILT)
def keys(c, s, lb):
    """The wheel's keys with signs of thin bars: they belong to the wheel and turn with it."""
    ctr = A(s*.1155, .0070); add = lambda o, z, col: c.add('Wheel', plate(o, .0040, .0008, bend=lambda x, y: lb(x, y)+z), col, WH, 40); K = (38, 39, 42); sk = lambda q: q+np.c_[q[:, 1]*.24*-s, 0*q[:, 0]]; L = lambda *q: (lambda z: z)(sk(np.array(q)*[.0202, .0168])+ctr)
    for q in ([(-.92, 1), (-.45, .36), (.45, .36), (.92, 1)], [(-.92, -1), (.92, -1), (.45, -.36), (-.45, -.36)], [(-1, .90), (-1, -.90), (-.52, -.30), (-.52, .30)], [(1, -.90), (1, .90), (.52, .30), (.52, -.30)], [(-.42, -.26), (.42, -.26), (.42, .26), (-.42, .26)]): add(L(*q), .0078, K)
    W2 = (206, 207, 206); sh = lambda x, y: sk(np.array([[x, y]]))[0]+ctr
    def flat(o): g = disc(np.asarray(o, float), 0); g[0][:, 2] = lb(g[0][:, 0], g[0][:, 1])+.0115; c.add('Wheel', g, W2, WH)
    tri = lambda x, y, a: A((0, .0022), (-.0020, -.0013), (.0020, -.0013))@A((np.cos(a), np.sin(a)), (-np.sin(a), np.cos(a)))+sh(x, y); bar_ = lambda x, y, w, h: flat(rect(w, h, 0, 1, *sh(x, y)))
    if s < 0: [flat(tri(x, y, a)) for x, y, a in ((0, .0116, 0), (0, -.0116, pi), (-.0152, 0, pi/2), (.0152, 0, -pi/2))]; bar_(-.0022, 0, .0009, .0044); bar_(-.0005, 0, .0009, .0044); bar_(-.00135, .0018, .0018, .0008); bar_(-.00135, -.0018, .0018, .0008); bar_(.0016, 0, .0009, .0044); bar_(.0029, .0012, .0022, .0009); bar_(.0029, -.0012, .0022, .0009)
    else: bar_(0, .0116, .0044, .0010); bar_(0, .0116, .0010, .0044); bar_(0, -.0116, .0044, .0010); bar_(-.0012, 0, .0018, .0022); flat(A((-.0006, -.0010), (.0018, -.0028), (.0018, .0028), (-.0006, .0010))+ctr); [flat(np.r_[circle(.0032, 30)[0:13], circle(.0018, 30)[0:13][::-1]]@A((np.cos(a), np.sin(a)), (-np.sin(a), np.cos(a)))+sh(x, -.0010)) for x, a in ((-.0152, .20), (.0152, .75))]
def feet(c):
    """Steel pads with round rubber studs, the small round-edged brake release, foot rest."""
    def pad(part, x, y, z, up, w, h, nx, ny, arm, r):
        f = Fr.look((x, y, z), (0, np.sin(rad(up)), np.cos(rad(up)))); bend = lambda u, v: -(v/h)**2*.010; c.add(part, plate(poly([(-w/2, -h/2), (w/2, -h/2), (w*.48, h/2), (-w*.48, h/2)], r, 3), .008, .0020, ys=(-h/4, 0, h/4), bend=bend), (186, 187, 190), f, 50)
        for j in range(ny):
            for i in range(nx+j % 2): u, v = (i-(nx-1+j % 2)/2)/(nx+.45)*w, ((j+.5)/ny-.5)*h*.92; c.add(part, loft([ring3(circle(.0050, 6), -.001), ring3(circle(.0040, 6), .0064)], cap1=True), (20, 20, 22), f.at(u, v, bend(0, v)))
        b = f([0, 0, -.010]); q = A(*arm); c.add(part, tube([b, (b+q)/2+A(0, 0, -.020), q], np.array([[.006, .012]]*3), 6, (0, 0, 1)), (32, 32, 34))
    pad('Pedal_Brake', CX+.010, -.315, -.780, 26, .112, .066, 5, 4, (CX+.010, -.12, -.900), .012); pad('Pedal_Gas', CX+.150, -.335, -.800, 30, .046, .160, 2, 11, (CX+.150, -.16, -.910), .010); pad('Detail_', CX-.150, -.300, -.800, 26, .052, .046, 2, 3, (CX-.150, -.12, -.900), .010) if False else None
    f = Fr.look((CX-.190, -.415, -.840), (0, .62, .78)); lay(c, 'Hard', rect(.085, .180, .010, 3), f, .0060, .012, .0030, (24, 24, 26)); [c.add('Hard', bar(.066, .008, .004, faces='FUD'), (15, 15, 16), f.at(0, y, .0100)) for y in np.linspace(-.07, .07, 6)]
