"""bentz_cls63s: the five dials in three tubes, column with its one stalk, the wheel, pedals."""
from bentz_cls63s_dash import *
import bentz_wheel29 as W29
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
W29.hook('SteeringWheel_t%d_Pad')
def wheel(c):
    """(29 Dec, second version, from the real wheel's photos.) Suede sides, smooth leather above and below, black sewing, satin limbs that hug the cushion and wrap over the flat foot, five keys and two small ones each side, our round badge."""
    n0 = len(c.L); both = lambda P: np.r_[P, (P*[-1, 1])[::-1]]; e_ = lambda a, w, b, n: np.exp(-(np.abs((a-w+180) % 360-180)/b)**n)
    side = lambda a: .96+.07*(e_(a, -2, 38, 4)+e_(a, 182, 38, 4))+.08*(e_(a, 24, 13, 2)+e_(a, 156, 13, 2)); r_of = lambda s_: np.where(s_ < 0, 1/((1/(R0-GW))**12+(np.maximum(-s_, 1e-6)/-YB)**12)**(1/12), R0-GW)
    W29.rim(c, WH, r_of, GW, side, (35, 145, 222, 318), lambda a: -42 < a < 35 or a > 145 or a < -138, [(-10, 14, .0110), (166, 190, .0110)], 'suede', 5., (42, 42, 45), step=10.)
    lb = lambda x, y: -.0165+.0125*smooth(.095, .150, np.hypot(x, y))+.0265*smooth(-.080, -.160, y)       # low down the silver comes forward and wraps over the rim
    o = poly(both(A((.0300, -.1755), (.0365, -.1690), (.0470, -.1040), (.0560, -.0800), (.0960, -.0200), (.1500, -.0190), (.1405, .0310), (.1080, .0428), (.0770, .0560), (.0460, .0640))), [.006, .010, .05, .03, .025, .004, .007, .05, .05, .01]+[.01, .05, .05, .007, .004, .025, .03, .05, .010, .006], 2)
    cu = poly(both(A((.0345, -.0765), (.0500, -.0680), (.0845, -.0190), (.0870, .0040), (.0745, .0485), (.0400, .0565))), [.012, .02, .03, .03, .018, .08]+[.08, .018, .03, .03, .02, .012], 3); win = poly([(-.0235, -.1560), (.0235, -.1560), (.0300, -.0800), (.0300, -.0500), (-.0300, -.0500), (-.0300, -.0800)], [.006, .006, .02, 0, 0, .02], 2)
    S = Polygon(o).difference(Polygon(cu).buffer(.0012)).difference(Polygon(win)); K = A((-.1290, .0190), (-.0885, .0228), (-.0945, -.0100), (-.1378, -.0115)); B1, B2 = A((-.1030, .0365), (-.0840, .0405), (-.0856, .0290), (-.1044, .0269)), A((-.1265, .0305), (-.1056, .0357), (-.1070, .0263), (-.1286, .0237)); turn_ = lambda q: (q*[-1, 1])[[1, 0, 3, 2]]
    W29.silver_(c, WH, S, lb, [W29.oc(q) for k in (K, B1, B2) for q in (k, turn_(k))], seg=2, bev=.0028, xs=(-.14, -.125, -.11, .11, .125, .14), ys=(-.155, -.142, -.129, -.116, -.103, -.09))
    for s in (-1, 1):
        f = (lambda q: q) if s < 0 else turn_; W29.keys_(c, WH, f(K), lb, 'padL' if s < 0 else 'padR', ribs=False); W29.button_(c, WH, f(B1), lb, 'back' if s < 0 else 'talk'); W29.button_(c, WH, f(B2), lb, 'silver')
    c.add('Wheel', plate(poly([(-.0215, -.1590), (.0215, -.1590), (.0235, -.1340), (-.0235, -.1340)], .004, 2), .014, .0030, seg=1, ys=(-.146,), bend=lambda x, y: lb(x, y)+.0055), (24, 24, 26), WH, 50, tag='wheel29')
    dome = lambda x, y: -.0010-.0150*(np.abs(x)/.088)**2.2-.0130*(np.abs(y+.008)/.070)**2.2; R = .0250; z = W29.cushion_(c, WH, cu, dome, R, .0880, -.0770, .0580, (-.045, .045), (-.045, 0, .035), seg=2, n=24); W29.badge_(c, WH, R, z+.0004, n=24)
    c.add('Wheel', lathe([(.036, -.0240), (.050, -.0395), (.054, -.0517)], 16), (22, 22, 24), WH, tag='wheel29'); c.add('Wheel', plate(inset(poly(px((540, 370), (858, 370), (870, 480), (780, 600), (620, 600), (528, 480)), .02, 1), .0040), .0150, 0, seg=1), (22, 22, 24), WH.at(0, 0, -.0340), tag='wheel29')
    for s in (-1, 1): W29.paddle_(c, WH, s, poly([(-.1400, .008), (-.1010, .008), (-.1020, .042), (-.1130, .0620), (-.1300, .0580), (-.1385, .035)], [.003, .003, .02, .012, .014, .03], 2), lambda x, y: -.0360+.16*(np.abs(x)-.10), (160, 161, 164), None)
    W29.finish(c, WH, n0); c.info.update(wheel=WH.o.tolist(), tilt=TILT)
def feet(c):
    """Steel pads with round rubber studs, the small round-edged brake release, foot rest."""
    def pad(part, x, y, z, up, w, h, nx, ny, arm, r):
        f = Fr.look((x, y, z), (0, np.sin(rad(up)), np.cos(rad(up)))); bend = lambda u, v: -(v/h)**2*.010; c.add(part, plate(poly([(-w/2, -h/2), (w/2, -h/2), (w*.48, h/2), (-w*.48, h/2)], r, 3), .008, .0020, ys=(-h/4, 0, h/4), bend=bend), (186, 187, 190), f, 50)
        for j in range(ny):
            for i in range(nx+j % 2): u, v = (i-(nx-1+j % 2)/2)/(nx+.45)*w, ((j+.5)/ny-.5)*h*.92; c.add(part, loft([ring3(circle(.0050, 6), -.001), ring3(circle(.0040, 6), .0064)], cap1=True), (20, 20, 22), f.at(u, v, bend(0, v)))
        b = f([0, 0, -.010]); q = A(*arm); c.add(part, tube([b, (b+q)/2+A(0, 0, -.020), q], np.array([[.006, .012]]*3), 6, (0, 0, 1)), (32, 32, 34))
    pad('Pedal_Brake', CX+.010, -.315, -.780, 26, .112, .066, 5, 4, (CX+.010, -.12, -.900), .012); pad('Pedal_Gas', CX+.150, -.335, -.800, 30, .046, .160, 2, 11, (CX+.150, -.16, -.910), .010); pad('Detail_', CX-.150, -.300, -.800, 26, .052, .046, 2, 3, (CX-.150, -.12, -.900), .010) if False else None
    f = Fr.look((CX-.190, -.415, -.840), (0, .62, .78)); lay(c, 'Hard', rect(.085, .180, .010, 3), f, .0060, .012, .0030, (24, 24, 26)); [c.add('Hard', bar(.066, .008, .004, faces='FUD'), (15, 15, 16), f.at(0, y, .0100)) for y in np.linspace(-.07, .07, 6)]
