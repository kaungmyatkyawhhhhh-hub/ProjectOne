"""bentz_cls63s: dash, dials, middle, column, wheel. Metres, the car as it is: driver at X < 0."""
from bentz_cls63s_pics import *
from bentz_cls63s_mats import dress, flat_st
import ct9a as E
from ct9a import facing, rays, lay
from nisun_gtr import ribbon, res, Lay
BLK, TOP, SOFT, LOW, HOLE = (43, 44, 47), (45, 46, 49), (36, 37, 39), (26, 26, 28), (8, 8, 9)
CARB = (76, 77, 81); CX = -.380
def on(c, name, g, box):
    """Lays a picture on a shape by its local x, y; box = (x0, y0, x1, y1)."""
    u = c.sheet.uv[name]; V = g[0]; return V, g[1], np.stack([u[0]+(V[:, 0]-box[0])/(box[2]-box[0])*(u[2]-u[0]), u[1]+(V[:, 1]-box[1])/(box[3]-box[1])*(u[3]-u[1])], 1)
def pic_keys(c, name, f, w, h, keys, lift, part='Detail', mm=None):
    """Keys cut out of a picture (mm from its upper left) and set forward."""
    u0, v0, u1, v1 = c.sheet.uv[name]; mw, mh = mm or (w*1000, h*1000); kx, ky = w/mw, h/mh
    for x, y, a, b in keys: q = (u0+x/mw*(u1-u0), v1-(y+b)/mh*(v1-v0), u0+(x+a)/mw*(u1-u0), v1-y/mh*(v1-v0)); c.add(part, shift(key(a*kx, b*ky, .0040, .0009, q), (x+a/2)*kx-w/2, h/2-(y+b/2)*ky, lift), fr=f, keep=True)
def ridged(pr, n, r0, r1, much=.04):
    g = lathe(pr, n); a = np.arctan2(g[0][:, 1], g[0][:, 0]); r = np.hypot(g[0][:, 0], g[0][:, 1]); k = (r > r0) & (r < r1); g[0][k, :2] *= (1-much*(np.round(a[k]/(2*pi/n)) % 2))[:, None]; return g
def at_(L, x, y, out=(0, 0, -1), z=0.):
    """A frame standing on the pieces already there, at x, y of the car (seen from behind)."""
    P, N = L([(x-.012, y, z), (x+.012, y, z), (x, y-.012, z), (x, y+.012, z)], out, 0); return Fr.look(P.mean(0), N.mean(0))
# ---------------------------------------------------------------- 1. leather: one skin from the windscreen over the hood down behind the band
def bump(x): d = np.abs(x-CX); return np.where(x < CX, 1-smooth(.02, .215, d)**1.25, 1-smooth(.02, .235, d)**1.15)
def deep(x): return 1-smooth(.172, .196, abs(x-CX))
def sect(x):
    b = float(bump(np.array(x))); d = float(deep(x)); m = np.exp(-(x/.155)**4)*(1-d); L = .238+.046*b-.006*smooth(.35, .72, abs(x)); zl = -.602+.020*m+.016*b*d; e = -.016*smooth(.55, .725, abs(x))**1.5
    P = [(-1.035, .192), (-1.020, .2050), (-.960, .2240), (-.880, .2360+.004*b), (-.800, .2400+.016*b), (-.720, .2400+.034*b), (zl-.055, L+.002), (zl-.024, L+.0010), (zl-.008, L-.0045), (zl, L-.0150), (zl-.004, L-.0240)]
    P += [(zl-.010-.052*d, L-.0300-.004*d), (-.614-.074*d, .185+.050*d), (-.612-.070*d, .150-.030*d), (-.610+.010*d, .140-.066*d)]; return np.array([(x, y+(.25 if z < -.7 else 1)*0, z+e*(z > -.7)) for z, y in P])
XS = np.unique(np.round(np.r_[-.728, -.720, -.700, np.linspace(-.66, -.60, 3), np.linspace(-.575, -.535, 6), np.linspace(-.52, -.22, 11), np.linspace(-.210, -.160, 6), np.linspace(-.14, .18, 9), np.linspace(.24, .66, 6), .700, .720, .728], 4))
def leather(c):
    n0 = len(c.L); P = np.swapaxes(np.array([sect(x) for x in XS]), 0, 1); P[..., 1] -= .010*smooth(.700, .728, np.abs(P[..., 0]))*(P[..., 1] > .19); g = facing(grid(P), (0, .5, 1)); c.add('Leather', g, tone(g[0], TOP, .08, .16), crease=48)
    L = Lay(c, n0); up = (0, -1, 0)
    for off in (-.030,):                                                                    # the two rows of thread along the edge, over the hood too
        xs = np.linspace(-.715, .715, 72); P = np.array([(x, .2, sect(x)[9][2]+off) for x in xs]); q, n = L(P, up, 0); ribbon(c, 'Detail', q, n, 'seamb', .0085, .0038, .028)
    # airbag lid: a fine joint; loudspeaker slots at the outer ends; the slim warning eye in the middle at the front
    q, n = L([(.205, 0, -.668), (.200, 0, -.800), (.230, 0, -.835), (.560, 0, -.835), (.590, 0, -.800), (.585, 0, -.668)], up, .05); c.add('Hard', tube(q+n*.0002, .0013, 4, (0, 1, 0), caps=False), (14, 14, 15))
    for x in (-.625, .640):
        q, n = L([(x, 0, -.760)], up, 0); f = Fr.look(q[0], n[0], (0, 0, -1)); c.add('Hard', lathe([(.030, .0036), (.0345, .0052), (.0385, .0038), (.0405, -.002)], 22), SOFT, f); c.add('Hard', disc(circle(.0305, 20), .0036), HOLE, f); [c.add('Hard', bar(2*np.sqrt(.0295**2-y*y), .0030, .003, faces='FUD'), (24, 24, 26), f.at(0, y, .0072)) for y in np.linspace(-.022, .022, 6)]
    q, n = L([(CX+.02, 0, -.900)], up, 0); f = Fr.look(q[0], n[0], (0, 0, -1)); c.add('Hard', rbox(.120, .022, .020, .008), (18, 18, 20), f)
# ---------------------------------------------------------------- 2. the carbon band with its four vents, the screen in its hood
def zb(x, y): x, y = np.asarray(x, float), np.asarray(y, float); return -.553-.034*smooth(.22, .74, np.abs(x))-.20*(y-.085)-.30*((y-.085)/.06)**2*.010
BR = poly([(-.196, .052), (-.150, .032), (-.070, .0240), (.050, .0235), (.160, .031), (.320, .058), (.500, .0820), (.716, .0940), (.722, .100), (.722, .172), (.716, .178), (.500, .1750), (.330, .1680), (.176, .1610), (.152, .164), (.104, .2110), (-.112, .2110), (-.150, .207), (-.176, .176), (-.196, .110)], [.012, .08, .1, .1, .1, .2, .2, .003, .003, .003, .003, .2, .2, .06, .02, .010, .012, .02, .06, .04], 4)
SH = poly([(-.128, .126), (.143, .126), (.094, .2010), (-.106, .2010)], [.008, .010, .012, .010], 3)
BL = poly([(-.722, .096), (-.716, .090), (-.560, .076), (-.490, .062), (-.478, .070), (-.520, .108), (-.546, .152), (-.553, .176), (-.716, .180), (-.722, .174)], [.003, .003, .2, .02, .006, .08, .04, .004, .003, .003], 4)
UO = poly([(-.147, -.033), (0, -.0405), (.147, -.033), (.149, .033), (0, .0335), (-.149, .033)], [.012, .6, .012, .012, .6, .012], 5)
def louvre(c, f, w, h, n=4):
    """A vent of this car: thin satin bars in front, dark blades behind, a bright grip in the middle."""
    c.add('Hard', recess(rect(w, h, .004, 2), .025, .001), (10, 10, 11), f.at(0, 0, -.0102))
    for x in np.linspace(-w/2, w/2, 7)[1:-1]: c.add('Hard', bar(.0018, h, .008, faces='FLR'), (17, 17, 19), f.at(x, 0, -.016))
    for i in range(n): y = -h/2+h*(i+.5)/n; c.add('Hard', bar(w-.001, .0050, .012, faces='FUD'), (22, 22, 24), f.at(0, y, -.0030).turn('x', -14)); c.add('Detail', bar(w-.0012, .0030, .0040, .0009), fr=f.at(0, y, .0008), sw='chrome')
    c.add('Detail', rbox(.030, .0066, .0090, .0026), fr=f.at(0, -h/2+h*(1.5 if n < 5 else 2.5)/n, .0044), sw='chrome')
def thumb(c, f):
    """The little ribbed wheel in its slot."""
    c.add('Hard', disc(rect(.0110, .046, .0054, 4), .0004), HOLE, f.at(0, 0, .0036)); g = lathe_x(.0190, .0072, 22); c.add('Detail', g, fr=f.at(0, 0, -.0100), sw='satin'); [c.add('Hard', bar(.0076, .0011, .001, faces='F'), (40, 40, 43), f.at(0, y, .0094-(y/.019)**2*.0090+.0010)) for y in (-.009, -.0045, 0, .0045, .009)]
def band(c):
    xs = np.r_[np.linspace(-.70, -.50, 6), np.linspace(-.16, .16, 5), np.linspace(.22, .70, 9)]; ys = (.06, .085, .11, .14, .17)
    f = Fr((0, 0, 0)); n0 = len(c.L); c.add('Detail', plate(BR, .016, .0050, [(SH, .016, .0022)], seg=1, xs=xs, ys=ys, bend=zb), CARB, f, 60); c.add('Detail', plate(BL, .016, .0050, seg=1, xs=xs, ys=ys, bend=zb), CARB, f, 60)
    for l in c.L[n0:]: dress(c, l, 'weave', flat_st(l['p']), (.072, .072), (.012, .012))     # carbon, true size
    # vents in one silver frame, the square clock between them
    V = Fr.look((0, .0860, zb(0, .086)+.0108), (0, .20, 1)); hs = [(rect(.100, .0500, .005, 3, s*.0765, 0), .008, .0016) for s in (-1, 1)]; c.add('Detail', plate(UO, .012, .0034, hs, seg=2), fr=V, sw='satin', crease=50)
    for s in (-1, 1): louvre(c, V.at(s*.0765, 0, 0), .100, .0500, 4); thumb(c, V.at(s*.1365, 0, 0))
    K = V.at(0, -.0005, .0060); c.add('Detail', plate(rect(.0440, .0520, .004, 3), .008, .0016), fr=K, sw='gloss'); picture(c, 'clock', K.at(0, 0, .0042), .0400, .0400, .004, .004, .0008); c.look('cls63Clock', fg=(228, 230, 232), cap=(180, 182, 186), painted=True); c.screen('needle', 'cls63Clock', K.at(0, 0, .0042), .0360, .0360, glass=False)
    for s in (-1, 1):
        x = s*.6300; f = Fr.look((x, .1360, float(zb(x, .136))+.0100), (s*.055, .22, 1)); o = rect(.150, .0700, .012, 4); c.add('Detail', plate(o, .012, .0034, [(rect(.106, .0500, .005, 3, s*.0120, 0), .008, .0016)], seg=2), fr=f, sw='satin', crease=50); louvre(c, f.at(s*.0120, 0, 0), .106, .0500, 4); thumb(c, f.at(-s*.0580, 0, 0))
    # the screen: a hood of dark mesh, wider on the passenger's side
    S = Fr.look((0, .1640, -.6000), (0, .16, 1)); q = S.inv(np.c_[SH, zb(SH[:, 0], SH[:, 1])-.0172]); c.add('Detail', facing(grid(np.array([S(q), S(np.c_[inset(q[:, :2], .004), 0*q[:, 0]+.001])]), cv=True), (0, 0, 1)), sw='dark'); i = inset(q[:, :2], .004); m = plate(i, .003, .0004, uvbox=(-.14, -.05, -.14+.06*5, -.05+.06*5, 0, 0, 1, 1)); st = m[0][:, :2]*1.; T = st[m[1]]; u = c.sheet.uv['mesh']; k = T-np.floor(T.min(1)/.06)[:, None]*.06
    tri = m[0][m[1]]; tri, w = split(tri, .05); T = tri[..., :2]; k = np.clip((T-np.floor(T.min(1)/.06)[:, None]*.06)/.0601, .01, .99) if False else np.clip((T-T.min(1)[:, None])/.0601, .01, .99); c.add('Detail', (tri.reshape(-1, 3), np.arange(len(tri)*3).reshape(-1, 3), (A(u[0], u[1])+k*A(u[2]-u[0], u[3]-u[1])).reshape(-1, 2)), fr=S)
    f = S.at(-.0010, -.0010, .0060); o = rect(.1610, .0760, .004, 3); c.add('Detail', plate(o, .006, .0016), fr=f, sw='gloss'); c.look('cls63Nav', font='SourceSansPro', bg=(16, 16, 18), fg=(240, 240, 242), dim=(160, 160, 164), acc=(204, 34, 40), item=(230, 230, 232), sel=(120, 20, 24), home='command', card=(58, 58, 62), park='plan', strip='bottom', round=2, radio='FM'); c.screen('screen', 'cls63Nav', f.at(0, 0, .0002), .1520, .0690, glass=False)
def split(t, size):
    """Triangles cut until no side is longer than size."""
    t = np.asarray(t, float)
    for _ in range(12):
        l = np.linalg.norm(t-np.roll(t, -1, 1), axis=2); i = np.where(l.max(1) > size)[0]
        if not len(i): break
        k = l[i].argmax(1); a, b, d = (t[i, (k+x) % 3] for x in (0, 1, 2)); h = (a+b)/2; t = np.concatenate([np.delete(t, i, 0), np.stack([a, h, d], 1), np.stack([h, b, d], 1)])
    return t, None
# ---------------------------------------------------------------- 3. below the band: the stack comes forward, glove box, light switch, start button
U = Fr.look((0, -.0325, -.5450), (0, .22, 1))
def base(y): return np.interp(y, [-.160, -.150, -.135, -.100, -.050, 0, .050, .095, .128], [-.90, -.72, -.640, -.600, -.584, -.580, -.582, -.592, -.606])
def stackz(y): return np.interp(y, [-.120, -.115, -.107, -.097, -.0915, -.0910, .05, .095, .128], [-.560, -.532, -.5215, -.5250, -.5325, -.5355, -.5670, -.577, -.606])
def lowz(x, y): hw = np.interp(y, [-.11, .03], [.116, .127]); k = 1-smooth(hw, hw+.082, np.abs(x)); kn = smooth(-.18, -.27, x)*smooth(-.62, -.56, x); return base(y)*(1-k)+np.maximum(stackz(y), base(y)*1.)*k-.030*kn*smooth(.03, -.06, y)-.016*smooth(.60, .728, np.abs(x))**1.5
def lower(c):
    xs = np.unique(np.round(np.r_[-.724, -.700, -.64, -.58, -.52, -.45, -.37, -.29, -.25, np.linspace(-.21, -.100, 7), 0, np.linspace(.100, .21, 7), .26, .34, .44, .54, .63, .700, .724], 4)); ys = A(.128, .095, .060, .030, 0, -.030, -.060, -.0910, -.0915, -.097, -.107, -.115, -.120, -.128, -.138, -.150, -.160)
    yt = lambda x, y: min(y, .128-.044*float(deep(x))); P = np.array([[[x, yt(x, y)-.0004*i, float(lowz(x, yt(x, y)))] for x in xs] for i, y in enumerate(ys)]); n0 = len(c.L); g = facing(grid(P), (0, 0, 1)); c.add('Leather', g, tone(g[0], BLK, .07, .14, 4), crease=50); L = Lay(c, n0)
    # head unit: its picture as a plate, all keys standing forward
    c.add('Detail', plate(rect(.240, .115, .003, 2), .006, .0010, uvbox=(-.120, -.0575, .120, .0575, *c.sheet.uv['unit'])), fr=U, keep=True); pic_keys(c, 'unit', U, .240, .115, LK+RK+[(50, 4, 23, 11), (146, 4, 23, 11)], .0036, mm=(222, 110)); pic_keys(c, 'unit', U, .240, .115, SK, .0056, mm=(222, 110))
    K = U.at(.0015, .0125, 0); o = poly([(-.0390, -.0100), (.0390, -.0100), (.0405, 0), (.0390, .0100), (-.0390, .0100), (-.0405, 0)], .003, 2); c.add('Detail', plate(o, .005, .0014), fr=K.at(0, 0, .0044), sw='chrome')
    for s in (-1, 1): c.add('Hard', plate(rect(.0220, .0150, .002, 1, s*.0258, 0), .004, .0010), (33, 34, 37), K.at(0, 0, .0084)); [c.add('Detail', disc(A((0, .0030), (0, -.0030), (s*.0036, 0))[::(-1 if s > 0 else 1)]), fr=K.at(s*(.0255+i*.0036), 0, .0122), sw='white') for i in range(2)]
    c.add('Detail', ridged([(.0105, .0160), (.0128, .0160), (.0140, .0142), (.0148, .0050), (.0152, .0040)], 32, .0132, .0151), fr=K, sw='chrome', crease=30); c.add('Hard', lathe([(0, .0152), (.0096, .0152), (.0106, .0160)], 20), (33, 34, 37), K)
    # glove box: its joint and the handle in its pocket, the panel under it
    for J in ([(.182, .046, 0), (.196, -.020, 0), (.236, -.062, 0), (.690, -.062, 0)], [(.262, -.062, 0), (.300, -.126, 0)]): q, n = L(J, (0, 0, -1), .03); c.add('Hard', tube(q+n*.0002, .0013, 4, (0, 0, 1), caps=False), (13, 13, 14))
    f = at_(L, .335, .012); o = poly([(-.040, -.0105), (.034, -.0105), (.040, 0), (.034, .0105), (-.040, .0105)], [.006, .010, .010, .010, .006], 3); bezel(c, 'Hard', f, o, .0036, .0044, .010, SOFT, HOLE, .001); c.add('Hard', rbox(.032, .0150, .010, .003), (32, 33, 36), f.at(.013, 0, -.001)); c.add('Detail', lathe([(0, .0030), (.0048, .0030), (.0054, -.004)], 14), fr=f.at(-.022, 0, -.004), sw='satin')
    # start button, round, in a pressed ring
    f = at_(L, -.1860, -.0040); f = Fr.look(f.o, (-.16, .16, 1)); c.add('Leather', lathe([(.0262, .0060), (.0300, .0070), (.0360, .0040), (.0420, -.012)], 28), BLK, f, 60); c.add('Detail', lathe([(.0200, .0030), (.0212, .0088), (.0238, .0100), (.0258, .0082), (.0264, .0040)], 30), fr=f, sw='chrome'); c.add('Hard', disc(circle(.0204, 20), .0034), HOLE, f); c.add('Detail', on(c, 'start', loft([ring3(circle(.0170, 26), .0030), ring3(circle(.0170, 26), .0078), ring3(circle(.0160, 26), .0088), ring3(circle(.0085, 26), .0084)], cap1=True), (-.0171, -.0171, .0171, .0171)), fr=f, keep=True)
    # light switch, its flat panel, the brake release under it
    f = at_(L, -.5900, .0060); f = Fr.look(f.o, (.05, .05, 1)); lay(c, 'Hard', rect(.108, .034, .004, 2), f, .0048, .010, .0014, SOFT); c.add('Detail', lathe([(.0258, .0064), (.0264, .0100), (.0284, .0108), (.0302, .0088), (.0306, -.002)], 32), fr=f, sw='chrome'); c.add('Detail', on(c, 'light', disc(circle(.0262, 28), .0066), (-.0262, -.0262, .0262, .0262)), fr=f, keep=True)
    c.add('Detail', lathe([(0, .0150), (.0120, .0150), (.0146, .0136), (.0154, .0060)], 24), fr=f, sw='satin'); c.add('Hard', rbox(.0070, .0290, .0110, .0020), (13, 13, 15), f.at(0, 0, .0172)); c.add('Detail', bar(.0012, .0050, .0004, faces='F'), fr=f.at(0, .0085, .0264), sw='white')
    f = at_(L, -.5900, -.0560); lay(c, 'Hard', rect(.084, .022, .004, 2), f, .0060, .010, .0024, (31, 32, 34)); c.add('Detail', disc(circle(.0042, 14), .0066), fr=f, sw='grey')
    # the dash's ends, seen when a door is open
    for s in (-1, 1): R = [(.236, -.90, -.625), (.200, -.98, -.625), (.150, -.99, -.628), (.060, -.99, -.604), (-.06, -.95, -.606), (-.150, -.90, -.740)]; c.add('Hard', facing(grid(np.array([[[s*(.7240 if y < .2 else .716), y, z] for z in np.linspace(a, b, 3)] for y, a, b in R])), (s, 0, 0)), SOFT)
