"""Nisun 350Z (the 2006 two-seat coupe of the facelift year, 6-speed manual, black cloth), driver on the right as sold in Japan.
Studied 27 Dec 2026 from photos (links: vault note "City Legends/Cars against the real ones/inside nisun_350z.md"). Metres, X right, Y up, Z back.
The big shapes (dash, floor, roof, boot) are measured from the car's own old inside; everything on them is drawn here.
Pieces the kit has no call for are in this file: dials on three planes, the round vents in the doors, seat with a waist, drilled pedals, stalks and hand brake as parts of their own."""
import sys
from kit import *
from car import comps, WORK
from scipy.interpolate import CubicSpline, LinearNDInterpolator, NearestNDInterpolator
from scipy.ndimage import gaussian_filter1d, median_filter
ID = 'nisun_350z'
DASH, LOW, FACE, CLOTH, LINER, PILLAR, CARPET, BLACK, SILVER, SEAT = (45, 46, 49), (36, 37, 39), (42, 43, 46), (31, 31, 33), (112, 109, 106), (47, 47, 50), (34, 34, 36), (17, 17, 18), (186, 188, 190), (36, 36, 38)
WARM = (255, 122, 40)
sn, cs = lambda d: np.sin(rad(d)), lambda d: np.cos(rad(d))

# ---------------------------------------------------------------- what the builder must know about this car's own parts
def teach():
    for m in ('__main__', 'build'):
        B = sys.modules.get(m)
        if B is None or not hasattr(B, 'KINDS'): continue
        for k in ('Handbrake', 'StalkTurn', 'StalkWipe'): B.KINDS[k] = ('CL_CabinLeather', 'leather', .3) if k == 'Handbrake' else ('CL_CabinHard', 'hard', .2)
        B.KINDS['Handle'] = ('CL_CabinHard', 'hard', .2); B.cover = backs
class Planes:
    """The needles stand on three planes (the big dials and two of the small ones): x + 10 k means plane k."""
    def __init__(s, *f): s.f = f; s.z = f[0].z
    def __call__(s, p): k = int(round(p[0]/10)); s.z = s.f[k].z; return s.f[k]([p[0]-10*k, p[1], p[2]])
    def inv(s, p):
        """Back again, for the points of one needle: on the plane whose middle is nearest."""
        m = np.asarray(p, float).reshape(-1, 3).mean(0); k = int(np.argmin([np.linalg.norm(m-f.o) for f in s.f])); return s.f[k].inv(p)+[10*k, 0, 0]
def backs(c, car):
    """The black backs of the body also copy the old inside. What copied it goes, what closes the body stays."""
    from scipy.spatial import cKDTree as KD
    a = KD(np.concatenate([car.P[k].reshape(-1, 3) for k in ('Body_Cabin', 'Body_Leather', 'Body_Leather2', 'Body_Mirror')])); b = KD(np.concatenate([car.P[k].reshape(-1, 3) for k in car.P if k in ('Body_Paint', 'Body_Trim', 'Body_Base')]))
    for k in c.info['cover']:
        p = car.P[k]; da, db = (t.query(p.reshape(-1, 3))[0].reshape(-1, 3).max(1) for t in (a, b)); m = (da < .006) & (db > da*.8); lo, hi = p.min(1), p.max(1); m |= (lo > A(-.64, -.385, -.735)).all(1) & (hi < A(.64, .50, .50)).all(1) & (db > .012); print('  backs in', k, len(p), 'cut', m.sum()); c.raw('Cover', p[~m], (5, 5, 5), tag='old', n=car.N[k][~m])
def out_of(g, p):
    """The shape turned so that it looks away from the point p."""
    V, F = np.asarray(g[0]), np.asarray(g[1]); t = V[F]; n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); return g if (n*(t.mean(1)-A(*p))).sum() > 0 else flip(g)
def to(g, d):
    V, F = np.asarray(g[0]), np.asarray(g[1]); t = V[F]; n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); return g if (n@A(*d)).sum() > 0 else flip(g)
def on(c, name, g, u=.5, v=.5):
    """One point of a drawn piece as the colour of a whole shape."""
    q = c.sheet.uv[name]; return g[0], g[1], np.tile([q[0]+(q[2]-q[0])*u, q[1]+(q[3]-q[1])*v], (len(g[0]), 1))
def round_pic(c, name, R, n=28, z=0, uvR=None):
    """A round picture."""
    o = circle(R, n); u = c.sheet.uv[name]; r = uvR or R; V, F = disc(o, z); return V, F, np.stack([u[0]+(V[:, 0]/r*.5+.5)*(u[2]-u[0]), u[1]+(V[:, 1]/r*.5+.5)*(u[3]-u[1])], 1)

# ---------------------------------------------------------------- pictures
def weave(p):
    """Black cloth with rows of light thread, as a woven net."""
    g = np.random.default_rng(5); p.box(0, 0, p.w, p.h, (27, 26, 27), .95); d = 4.2
    for i, y in enumerate(np.arange(0, p.h+d, d*.62)):
        for x in np.arange((i % 2)*d/2, p.w+d, d): f = g.uniform(.86, 1.08); p.box(x-1.35, y-.62, x+1.35, y+.62, np.clip(A(80, 74, 68)*f, 0, 255), .9, rad=.5)
def ticks(p, x, y, r0, r1, angs, w, col):
    for a in angs: d = np.array([sn(a), -cs(a)]); o = np.array([x, y]); p.line([o+d*r0, o+d*r1], w, col)
def fan(p, x, y, r, col):
    """A plain fan: three broad round blades and a hub."""
    for k in range(3):
        q = [(.20, -.5), (.55, -.62), (.86, -.42), (1., 0), (.93, .36), (.66, .42), (.30, .30)]; a0 = 2*pi*k/3-pi/2; p.poly([(x+r*d*np.cos(a0+a), y+r*d*np.sin(a0+a)) for d, a in q], col)
    p.dot(x, y, r*.17, col)
def pictures(s):
    s.put('weave', 330, 560, weave, 1.12, r=.95)
    s.put('silver', 12, 12, lambda p: p.box(0, 0, 12, 12, (184, 186, 189), .40, .30), 1.); s.put('alu', 12, 12, lambda p: p.box(0, 0, 12, 12, (198, 199, 201), .32, .55), 1.)
    ring = lambda p, R: p.ring(p.w/2, p.h/2, R, .55, (196, 196, 198))
    def rev(p):
        X = p.w/2; p.box(0, 0, p.w, p.h, (8, 8, 9), .6); ring(p, 52); an = lambda v: -125+250*v/9; ticks(p, X, X, 42.5, 49.5, [an(v) for v in range(10)], .95, WARM); ticks(p, X, X, 45.8, 49.5, [an(v/5) for v in range(45) if v % 5], .55, WARM); p.arc(X, X, 43.4, an(7.5), an(9), 1.5, (214, 30, 24))       # (the 2006 car: 0 to 9, thin red arc from 7500 inside the marks)
        for v in range(10): a = rad(an(v)); p.text(X+np.sin(a)*35.5, X-np.cos(a)*35.5, str(v), 7.4, WARM, 'din')
        p.text(X, X-19, 'x1000r/min', 4.0, WARM, 'din'); p.text(X, X+22, 'REV', 4.2, WARM, 'din')
    s.put('rev', 108, 108, rev, 1.9)
    def spd(p):
        X = p.w/2; p.box(0, 0, p.w, p.h, (8, 8, 9), .6); ring(p, 44.5); an = lambda v: -126+1.3*v; ticks(p, X, X, 36.5, 42.4, [an(v) for v in range(0, 181, 20)], .9, WARM); ticks(p, X, X, 39.4, 42.4, [an(v) for v in range(0, 181, 5) if v % 20], .5, WARM)
        for v in range(0, 181, 20): a = rad(an(v)); r = 31.4 if v < 120 else 29.9; p.text(X+np.sin(a)*r, X-np.cos(a)*r, str(v), 4.9, WARM, 'din')
        p.text(X, X+13, 'km/h', 3.6, WARM, 'din'); p.box(X-13, X+21, X+13, X+34, (206, 96, 34), .3, rad=.8); p.text(X-10.5, X+24.6, 'A', 3.6, (40, 14, 6), 'din', 'lm'); seg7(p, X-3, X+22.6, '42.6', 3.9, (40, 14, 6), .15); seg7(p, X-11, X+28.4, '048215', 4.1, (40, 14, 6), .15)
    s.put('spd', 92, 92, spd, 1.9)
    def fuel(p):
        X = p.w/2; p.box(0, 0, p.w, p.h, (8, 8, 9), .6); ring(p, 44.5)
        for px, a0, a1, lo, hi, ic, sg in ((X-22, 132, 46, 'E', 'F', 'pump', 1), (X+23, -137, -51, 'C', 'H', 'temp', -1)):
            for i in range(9): a = a0+(a1-a0)*i/8; ticks(p, px, X, 18 if i % 4 else 16.2, 21.8, [a], .95 if i % 4 == 0 else .55, (236, 50, 36) if (sg > 0 and i == 0) or (sg < 0 and i == 8) else WARM)
            for t, a in ((lo, a0+(12 if sg > 0 else -12)), (hi, a1-(12 if sg > 0 else -12))): p.text(px+sn(a)*22.5, X-cs(a)*22.5, t, 5.4, WARM, 'din')
            icon(p, ic, px+sg*4, X-24, 7, WARM, .75)
    s.put('fuel', 92, 92, fuel, 1.9)
    def small(lo, hi, names, unit_, ic):
        def d(p):
            X = p.w/2; Y = X+9; p.box(0, 0, p.w, p.h, (8, 8, 9), .6); n = len(names); an = lambda i: -60+120*i/(n-1); ticks(p, X, Y, 17.2, 21, [an(i) for i in range(n)], .8, WARM); ticks(p, X, Y, 19, 21, [an(i/2) for i in range(1, 2*n-2, 2)], .5, WARM); p.arc(X, Y, 21.2, -60, 60, .5, WARM)
            for i, t in enumerate(names):
                if t: a = rad(an(i)); p.text(X+np.sin(a)*12.8, Y-np.cos(a)*12.8, t, 4.4, WARM, 'din')
            p.text(X, X+16.5, unit_, 3.4, WARM, 'din')
        return d
    s.put('volt', 47, 47, small(8, 16, ['8', '', '12', '', '16'], 'VOLT', None), 2.5); s.put('oil', 47, 47, small(0, 8, ['0', '', '4', '', '8'], 'OIL  x100kPa', None), 2.5)
    def radio(p):                                                                       # 2-DIN, our own drawing: disc slot, small display (sleeping glass), tape flap, keys
        p.box(0, 0, p.w, p.h, (26, 27, 29), .5); p.frame(.5, .5, p.w-.5, p.h-.5, .5, (52, 53, 56), .4); p.box(22, 7, 156, 11.6, (4, 4, 5), .3, rad=1.8); p.box(22, 10.9, 156, 11.6, (60, 61, 64))
        for x, t in ((4, 'EJECT'), (160, 'LOAD')): p.box(x, 5, x+14, 13, (34, 35, 38), .5, rad=1); p.text(x+7, 9, t, 2.5, DIMW, 'narrow')
        p.box(46, 20, 132, 40, (8, 8, 9), .2, rad=1.4); p.box(50, 22, 128, 38, (10, 9, 8), .1)
        for x, a, b in ((24, 'SCAN', 'RPT'), (138, 'SEEK', 'TRK')):
            for j, t in enumerate((a, b)): p.box(x, 18+j*12, x+17, 27.5+j*12, (34, 35, 38), .5, rad=1); p.text(x+8.5, 22.8+j*12, t, 2.8, DIMW, 'narrow')
        p.box(34, 50, 144, 66, (18, 19, 20), .45, rad=1.5); p.box(36, 60.5, 142, 61.6, (44, 45, 48)); p.text(89, 55.6, 'TAPE', 2.8, DIMW, 'narrow')
        for i in range(6): x = 31+i*19.6; p.box(x, 74, x+17.6, 83, (34, 35, 38), .5, rad=1.1); p.text(x+8.8, 78.6, str(i+1), 3.6, DIMW, 'din')
        for i, t in enumerate(('FM', 'AM', 'CD', 'TAPE', 'DISP')): x = 34+i*22.6; p.box(x, 87, x+19, 95, (34, 35, 38), .5, rad=1.1); p.text(x+9.5, 91, t, 2.9, DIMW, 'narrow')
        for x, t in ((15, 'VOL'), (163, 'TUNE')): p.dot(x, 58, 10.5, (17, 17, 19), .5); p.text(x, 72.4, t, 2.7, DIMW, 'narrow')
    s.put('radio', 178, 100, radio, 2.)
    def turn(kind):
        def d(p):
            X = p.w/2; p.box(0, 0, p.w, p.h, (15, 15, 16), .45)
            if kind == 'mode': [icon(p, k, X+sn(a)*14, X-cs(a)*14, 6.4, LIT, .7) for k, a in (('face', -84), ('face', -42), ('face', 0), ('front', 42), ('front', 84))]; p.text(X, X+13, 'A/C', 4.2, LIT, 'narrow'); p.dot(X, X+4, 1.2, WARM)
            if kind == 'temp': p.arc(X, X, 14.5, -128, 0, 1.3, (70, 130, 220)); p.arc(X, X, 14.5, 0, 128, 1.3, (226, 60, 36)); [ticks(p, X, X, 16.4, 18.6, [a], .7, LIT) for a in range(-125, 126, 25)]; p.dot(X-4.5, X+1, 1.3, (80, 140, 230)); p.dot(X+4.5, X+1, 1.3, WARM); p.text(X, X+13, 'TEMP', 3.2, DIMW, 'narrow')
            if kind == 'fan': [ticks(p, X, X, 16.4, 18.6, [a], .7, LIT) for a in range(-125, 126, 25)]; [p.arc(X, X, 14.5, -120+i*50, -86+i*50, .8+i*.45, LIT) for i in range(5)]; fan(p, X, X-1.5, 6.6, LIT); p.text(X, X+13, 'OFF', 3.4, DIMW, 'narrow')
        return d
    for k in ('mode', 'temp', 'fan'): s.put('k_'+k, 40, 40, turn(k), 2.3)
    s.put('hazard', 52, 15, lambda p: (p.box(0, 0, p.w, p.h, (24, 25, 27), .5, rad=6), icon(p, 'hazard', 26, 7.8, 9.5, (228, 44, 34), .9)), 2.)
    s.put('stalk_wiper', 34, 12, lambda p: (p.box(0, 0, p.w, p.h, (150, 152, 155), .42, .3), icon(p, 'wiper', 6.5, 6, 7.5, (28, 28, 30), .7), p.text(21, 4, 'INT  LO  HI', 2.8, (28, 28, 30), 'narrow'), p.line([(13, 7), (30, 7)], .4, (28, 28, 30)), p.text(21, 9.4, 'MIST', 2.4, (28, 28, 30), 'narrow')), 2.); s.put('stalk_light', 34, 12, lambda p: (p.box(0, 0, p.w, p.h, (150, 152, 155), .42, .3), icon(p, 'beam', 27, 6, 7.5, (28, 28, 30), .7), p.text(12, 4, 'OFF   AUTO', 2.8, (28, 28, 30), 'narrow'), p.line([(3, 7), (21, 7)], .4, (28, 28, 30))), 2.)
    s.put('small', 48, 22, lambda p: (p.box(0, 0, p.w, p.h, (22, 23, 25), .5), [(p.box(1.5+i*16, 2, 14.5+i*16, 20, (33, 34, 37), .5, rad=1.2), icon(p, k, 8+i*16, 10, 8, DIMW, .7)) for i, k in enumerate(('car', 'beam', 'lock'))]), 1.8)
    s.put('key', 50, 50, lambda p: (p.box(0, 0, 50, 50, (24, 24, 26), .5), [p.text(25+16*sn(a), 25-19*cs(a), t, 4.2, DIMW, 'narrow') for a, t in ((-100, 'LOCK'), (-48, 'ACC'), (0, 'ON'), (48, 'START'))]), 1.2)
    return s.pack()

# ---------------------------------------------------------------- the dash: measured round a line inside it, then drawn smooth
TH = np.arange(-124, 151, 2.)
def dash_shape(car):
    """r(angle, |x|): how far the old dash stands from the line y = .11, z = -.60 (angle 0 = to the seats, 90 = up)."""
    p = car.P['Body_Leather2']; l = comps(p); T = Tree(p[l == np.bincount(l).argmax()]); xs = np.arange(.215, .706, .01); R = np.full((len(TH), len(xs)), np.nan)
    for j, x in enumerate(xs): O = np.tile([x, .11, zc(x)], (len(TH), 1)); t, h = T.hit(O, np.stack([0*TH, sn(TH), cs(TH)], 1), .6); R[:, j] = np.where(h >= 0, t, np.nan)
    R[np.ix_((TH > 35) & (TH < 58), xs > .604)] = np.nan                                 # (the old side vents are holes)
    for j in range(len(xs)):
        q = R[:, j]; ok = np.isfinite(q); R[:, j] = np.interp(TH, TH[ok], q[ok]) if ok.sum() > 20 else R[:, j-1]
    R = median_filter(R, (9, 5), mode='nearest'); R = gaussian_filter1d(gaussian_filter1d(R, 1.8, axis=0, mode='nearest'), 1.6, axis=1, mode='nearest'); from scipy.interpolate import RegularGridInterpolator
    I = RegularGridInterpolator((TH, xs), R, bounds_error=False, fill_value=None); 
    def at(th, x): a, b = np.broadcast_arrays(np.clip(th, TH[0], TH[-1]), np.clip(np.abs(x), xs[0], xs[-1])); return I(np.stack([a, b], -1)).reshape(a.shape)
    return at
zc = lambda x: -.60+.04*smooth(.5, .7, np.abs(x))
LEAF = curve([-125, -30, -5, 15, 35, 55, 75, 95, 115, 150], [.71, .700, .680, .655, .615, .560, .490, .405, .325, .235])   # the edge of the big swell towards the side windows
def dash_at(r, th, x, lift=0.):
    """A point on the finished dash (with the step at the edge of the swell)."""
    d = np.abs(x)-LEAF(th); q = r(th, x)-.0105*smooth(0, .009, d)*(1-.45*smooth(.02, .13, d))*smooth(-34, -14, th)+lift; return np.stack(np.broadcast_arrays(x, .11+q*sn(th), zc(x)+q*cs(th)), -1)
XE = curve([-125, -40, -10, 10, 30, 55, 80, 150], [.700, .690, .676, .664, .668, .690, .700, .700])

def build(car, side=1):
    c = Cabin(ID, side, pictures(Sheet())); add = c.add; teach(); r = dash_shape(car); det = lambda name, g, fr=None, **k: add('Detail', on(c, name, g), fr=fr, **k)
    # ---- 1. the dash: a big smooth swell on both sides, a hollow edge towards the doors with an oval vent in it
    tq = np.linspace(0, 88, 60); ta, tb = np.interp([.146, .243], dash_at(r, tq, .174)[:, 1], tq); hy = [float(dash_at(r, a, .174)[1]) for a in (ta+2, tb-2)]
    th = np.r_[150, 138, 126, 114, 105, 97, 89, 81, 73, 65, 57, 49, 41, 33, 25, 17, 9, 1, -7, -15, -24, -35, -48, -66, -90, -118]; th = np.sort(np.r_[th[np.abs(th-ta-2) > 4], ta+2]); th = np.sort(np.r_[th[np.abs(th-tb+2) > 4], tb-2])[::-1]
    for s in (-1, 1):
        G = []
        for a in th: xc = float(LEAF(a)); xe = float(XE(a)); q = np.r_[.118, .1475, np.linspace(.2005, min(xc, xe-.03), 8)]; q = np.r_[q, q[-1]+np.array([.003, .0065, .010]), np.linspace(q[-1]+.016, xe, 5)]; w = dash_at(r, a, q); e = w[-1].copy(); e2 = np.stack([e+[.006, -.004*sn(a), -.006*cs(a)], e+[.010, -.014*sn(a), -.022*cs(a)], e+[.010+.040*smooth(40, 80, a), -.05*sn(a), -.075*cs(a)-.045*smooth(40, 80, a)]]); e2[:, 2] = np.maximum(e2[:, 2], -.640); e2[:, 0] = np.minimum(e2[:, 0], np.maximum(.722, e[0])); G.append(np.concatenate([w, e2])*[s, 1, 1])
        g = out_of(skin(np.array(G), [inside(x=sorted((s*.1475, s*.2005)), y=(hy[0]-.004, hy[1]+.004), z=(-.58, -.30))]), (s*.4, .11, -.6)); add('Hard', g, tone(g[0], DASH, .10, .22, 4), crease=38)
    P = np.array([[*dash_at(r, a, .118)[1:]] for a in th[th > 76]]); g = to(grid(np.array([[[x, y+.002*np.cos(x/.12*1.5), z] for x in np.linspace(-.118, .118, 5)] for y, z in P])), (0, 1, .2)); add('Hard', g, tone(g[0], DASH, .10, .22, 4), crease=50)   # its middle, behind the small gauges
    for s in (-1, 1):                                                                        # slots under the windscreen
        x = np.linspace(.13, .52, 9); a = 121-8*smooth(.1, .55, x); band = lambda da, up: dash_at(r, a+da, x, up)*[s, 1, 1]; g = to(grid(np.array([band(-2.4, .0014), band(2.4, .0014)])), (0, 1, 0)); add('Hard', g, BLACK)
        for da in (-3., 3.): add('Hard', tube(band(da, .0012), .0021, 4, caps=False), LOW)
        for i in range(1, 21): xi = .13+.39*i/21; ai = 121-8*smooth(.1, .55, xi); q = dash_at(r, np.array([ai-2.6, ai+2.6]), np.array([xi, xi]), .0022)*[s, 1, 1]; add('Hard', tube(q, .0012, 3, (1, 0, 0), caps=False), LOW)
        q = [dash_at(r, a, x) for a, x in ((44, .650), (39, .650), (49, .650), (44, .636), (44, .664))]; n = unit(np.cross(q[4]-q[3], q[2]-q[1])); n = n*np.sign(n[2]); f = Fr.look(q[0]*[s, 1, 1], n*[s, 1, 1], (0, .7, -.7)).at(0, 0, .0045); o = circle(.031, 18, ry=.0165)                 # the oval vent for the side window
        bezel(c, 'Hard', f.at(0, 0, .002), o, .007, .0034, .0060, DASH, (9, 9, 10), .001); add('Hard', disc(circle(.0300, 14, ry=.0155), 0), (7, 7, 8), f.at(0, 0, .0002)); [add('Hard', bar(.0022, .031, .0055, faces='FLR'), LOW, f.at(x, 0, .0030).turn('y', -s*24)) for x in np.linspace(-.018, .018, 5)]
    for y0, a in ((.0, -46), (.0, -58)): x = np.linspace(.128, .235, 4); groove(c, 'Hard', dash_at(r, np.full(4, a), x, .0004)*[-1, 1, 1], .0018, col=BLACK)
    # ---- 2. the tower in the middle
    PT = soft(A((-.548, .2475), (-.487, .2465), (-.466, .2385), (-.410, .1695), (-.361, .1030), (-.3455, .066), (-.3215, .018), (-.302, -.030), (-.283, -.085), (-.263, -.1225), (-.2400, -.1425), (-.2180, -.1580)), [0, .008, .012, .03, .02, .02, .02, .02, .03, .02, .012, 0], 1); T = unit(np.gradient(PT, axis=0)); N = np.stack([-T[:, 1], T[:, 0]], 1)
    W = lambda y: np.interp(y, [-.15, -.12, -.08, 0, .10, .17, .24], [.1105, .1130, .1165, .1215, .1265, .1300, .1345]); G = []
    for (z, y), (nz, ny) in zip(PT, N):
        w = float(W(y)); zb = -.50 if y > .10 else -.60; d0, d1 = (.016, .0045) if y > .10 else (.028, .010); row = [(-w-d0, None), (-w-d1, -.030), (-w-.0015, -.009), (-w+.0022, -.0028), (-w+.009, 0), (-w*.5, .0016), (0, .0022), (w*.5, .0016), (w-.009, 0), (w-.0022, -.0028), (w+.0015, -.009), (w+d1, -.030), (w+d0, None)]; G.append([[x, y+ny*d, z+nz*d] if d is not None else [x, y-.004, min(zb, z-.06)] for x, d in row])
    g = to(grid(np.array(G)), (0, .5, .8)); add('Hard', g, tone(g[0], FACE, .08, .2, 9), crease=38)
    for s in (-1, 1): add('Hard', out_of(grid(np.array([[[s*.1050, y_, z_] for z_ in (-.42, -.60, -.86)] for y_ in (.10, -.10, -.33)])), (0, 0, -.6)), LOW)
    add('Hard', to(grid(np.array([[[x_, y_, -.800] for x_ in (-.62, -.20, .20, .62)] for y_ in (.10, -.17)])), (0, 0, 1)), LOW)                                          # and the firewall itself
    # the body's own painted strip at each foot of the windscreen shows through the glass: a dark sheet of the same shape 4 mm in front of it
    bp = car.P['Body_Paint']; bn = np.cross(bp[:, 1]-bp[:, 0], bp[:, 2]-bp[:, 0]); bn = bn/np.maximum(np.linalg.norm(bn, axis=1), 1e-12)[:, None]; bm = bp.mean(1)
    for s in (1, -1):
        w = bp[(bn[:, 0]*s > .9) & (bm[:, 0]*s > .60) & (bm[:, 0]*s < .67) & (bm[:, 1] > .10) & (bm[:, 1] < .29) & (bm[:, 2] > -.78) & (bm[:, 2] < -.58)]; v = w.reshape(-1, 3); m = v.mean(0); v = m+(v-m)*[1.05, 1.16, 1.16]+unit(A(s*.96, .21, .14))*.0036; add('Hard', (v, np.arange(len(v)).reshape(-1, 3)), LOW, crease=60); assert 8 <= len(w) <= 40, len(w)
    def face(y, x=0, dz=0):
        """A place on the tower's front at height y."""
        i = int(np.clip(np.searchsorted(-PT[:, 1], -y), 1, len(PT)-1)); a, b = PT[i-1], PT[i]; k = (y-a[1])/(b[1]-a[1]); z = a[0]+(b[0]-a[0])*k; n = unit(np.r_[N[i-1]*(1-k)+N[i]*k]); return Fr.look((x, y+n[1]*(dz+.002), z+n[0]*(dz+.002)), (0, n[1], n[0]))
    # the crest with the three small gauges, each in its own tube and turned to the driver
    PX = (-.0815, -.004, .0735); PZ = [-.4825, -.503, -.5215]; Yp = .2790; xx = np.unique(np.round(np.r_[np.linspace(-.150, .150, 17), [p+d for p in PX for d in (-.0374, -.032, -.023, -.0115, 0, .0115, .023, .032, .0374)]], 4)); zf = np.interp(xx, PX, PZ)-.0060; base = np.interp(np.abs(xx), [.10, .150], [.2560, .2500])
    top = np.max([np.where(np.abs(xx-p) < .0374, Yp+np.sqrt(np.clip(.0374**2-(xx-p)**2, 0, 1)), 0) for p in PX]+[base+.008*smooth(.15, .11, np.abs(xx))], 0); G = []; back = np.array([dash_at(r, 100, .118)[1]]*len(xx))+.0046
    for k in (0, .06, .22, .5, 1): z = zf*(1-k)+(-.665)*k; G.append(np.stack([xx, top*(1-smooth(0, 1, k))+back*smooth(0, 1, k)-(.0035*(1-k/.06) if k < .06 else 0), z], 1))
    g = to(grid(np.array(G)), (0, 1, 0)); add('Hard', g, tone(g[0], FACE, .08, .2, 9), crease=60); [add('Hard', out_of(grid(np.stack([np.array(G)[:, e_], np.array(G)[:, e_]*[1, 0, 1]+[0, .2300, 0]])), (0, .24, -.55)), FACE) for e_ in (0, -1)]; yk = [top*(1-smooth(0, 1, k))+back*smooth(0, 1, k) for k in (.06, .22)]; w0 = np.stack([xx, yk[0]+(yk[1]-yk[0])*np.clip((.018/(.665+zf)-.06)/.16, 0, 1)-.0002, zf-.0180], 1); w1 = np.stack([xx, 0*xx+.2462, zf-.0180], 1); add('Hard', to(grid(np.array([w0, w1])), (0, 0, 1)), LOW, crease=60)
    pods = [Fr.look((x, Yp, z), (.25, .05, .966)) for x, z in zip(PX, PZ)]
    for i, f in enumerate(pods):
        add('Hard', lathe([(.0320, -.0004), (.0339, .0002), (.0360, -.0022), (.0365, -.0070), (.0352, -.0095), (.0343, -.05)], 22), FACE, f); det('alu', lathe([(.0278, -.0006), (.0286, .0024), (.0311, .0027), (.0326, -.0012)], 26), f); add('Hard', flip(lathe([(.0278, -.0165), (.0279, -.0006)], 20)), BLACK, f)
    c.add('Dials', round_pic(c, 'volt', .0279, 26, uvR=.0235), fr=pods[0].at(0, 0, -.0150), keep=True); c.add('Dials', round_pic(c, 'oil', .0279, 26, uvR=.0235), fr=pods[1].at(0, 0, -.0150), keep=True); c.add('Detail', disc(circle(.0279, 26), 0), fr=pods[2].at(0, 0, -.0150), sw='glass'); c.screen('dial', 'z33Dial', pods[2].at(0, 0, -.0135), .0550, .0550, id='g', glass=False, dial='zTrip')
    # the upright vents left and right of the tower, following the bend of the dash
    for s in (-1, 1):
        q = dash_at(r, np.linspace(ta, tb, 24), .174); pm = (q[0]+q[-1])/2; uy = unit(q[-1]-q[0]); nz_ = A(0, -uy[2], uy[1]); f = Fr.look(A(s*.174, pm[1], pm[2])+nz_*.0012, nz_, uy+A(s*.05, 0, 0)); ly, lz = (q-pm)@uy, (q-pm)@nz_; Lv = ly[-1]-ly[0]; k_ = Lv/.116; bend = lambda x, y: np.interp(y, ly, lz)
        o = rect(.0700, Lv, .006, 2); h = rect(.0560, .0720*k_, .003, 1, 0, .0155*k_); h2 = rect(.0150, .0130*k_, .001, 1, s*.0150, -.0325*k_); h3 = rect(.034, .0060, .002, 1, 0, -.0475*k_); ys = np.linspace(-.048, .048, 5)*k_; add('Hard', plate(o, .022, .0024, [(h, .004, .001), (h2, .003, .0006), (h3, .003, .0006)], xs=(), ys=ys, bend=bend), FACE, f, 30)
        zb = lambda y: float(bend(0, y*k_)); add('Hard', recess(cuts(h, ys=ys), .030), (7, 7, 8), f.at(0, 0, float(lz.max())-.004))
        add('Hard', bar(.0180, .0160*k_, .001, faces='F'), (8, 8, 9), f.at(s*.0150, -.0325*k_, zb(-.0325)-.0060)); add('Hard', lathe_x(.0085, .0060, 12), (46, 47, 50), f.at(s*.0150, -.0325*k_, zb(-.0325)-.0062)); add('Hard', bar(.037, .009, .001, faces='F'), (8, 8, 9), f.at(0, -.0475*k_, zb(-.0475)-.0044)); add('Hard', bar(.0100, .0046, .005, .001), (54, 55, 58), f.at(-s*.008, -.0475*k_, zb(-.0475)+.0006)); yy = np.linspace(-.0155, .0465, 7)
        for y in yy: add('Hard', bar(.0555, .0036, .017, .0007, 'FUDLR'), (38, 39, 41), f.at(0, y*k_, zb(y)-.0014).turn('x', -20-(zb(y+.01)-zb(y-.01))/.02/k_*57))
        for x in (-.0140, .0140): add('Hard', bar(.0016, .070*k_, .004, faces='FLR'), (15, 15, 16), f.at(x, .0155*k_, float(lz.max())-.022))
        add('Hard', bar(.014, .0068, .010, .001), (54, 55, 58), f.at(0, yy[3]*k_, zb(yy[3])+.0014))
    # the lid with its latch, the radio, the three knobs, the hazard key
    f = Fr.look((0, .1660, -.4085), (0, .100, .1355), (0, 1, -.7)); f = Fr(f.o, f.x, unit(A(0, .1335, -.0985))); f = f.at(0, 0, .0022); o = lambda d: poly([(-.1085+d, -.070+d), (.1085-d, -.070+d), (.1125-d, .058-d), (.075, .0695-d), (0, .0725-d), (-.075, .0695-d), (-.1125+d, .058-d)], [.008, .008, .012, .10, .3, .10, .012], 3)
    add('Hard', plate(o(-.0012), .004, .0006, [(o(.0010), .004, 0)]), (10, 10, 11), f.at(0, 0, .0026)); add('Hard', plate(o(.0004), .008, .0022, seg=2, bend=lambda x, y: .0018*(1-(x/.112)**2)), DASH, f.at(0, 0, .0052)); add('Hard', plate(rect(.034, .0235, .003, 2), .006, .0008), (12, 12, 13), f.at(0, -.0510, .0110)); add('Hard', plate(rect(.0315, .0205, .0025, 2), .005, .0014), (40, 41, 44), f.at(0, -.0518, .0150).turn('x', 4))
    f = face(.036).at(0, 0, .0004); add('Hard', plate(rect(.2110, .1190, .007, 3), .006, .0022, [(rect(.1800, .1020, .003, 2), .004, .0008)], seg=2), LOW, f.at(0, 0, .0046)); din(c, f.at(0, 0, -.0018), 'radio', keys=[(31+i*19.6, 74, 17.6, 9) for i in range(6)]+[(34+i*22.6, 87, 19, 8) for i in range(5)]+[(24, 18, 17, 9.5), (24, 30, 17, 9.5), (138, 18, 17, 9.5), (138, 30, 17, 9.5)], lip=.0040)
    for x in (15, 163): knob(c, f.at(-.089+x/1000, .050-.058, .0024), .0088, .0125, n=16)
    c.screen('line', 'z33Line', *on_pic(f.at(0, 0, .0024), .178, .100, 50, 22, 128, 38), glass=False, push=.0016)
    add('Hard', tube(np.stack([np.linspace(-.1185, .1185, 5), np.full(5, face(-.0285).o[1]+.0003), np.full(5, face(-.0285).o[2]-.0005)], 1), .0011, 4), BLACK)                          # the seam between radio and climate panel
    for x, k in ((-.0675, 'mode'), (0, 'temp'), (.0675, 'fan')):
        q = face(-.0735, x).at(0, 0, -.0006); add('Hard', lathe([(.0262, .0028), (.0285, .0026), (.0296, .0002), (.0296, -.004)], 26), (14, 14, 15), q); g = lathe([(.0196, .0182), (.0207, .0196), (.0238, .0180), (.0250, .0090), (.0262, .0020)], 28); V = g[0]; a = np.arctan2(V[:, 1], V[:, 0]); m = (V[:, 2] < .017) & (V[:, 2] > .004); V[m, :2] *= (1-.035*(np.round(a[m]/(2*pi/28)) % 2))[:, None]; det('alu', (V, g[1]), q, crease=30); c.add('Detail', round_pic(c, 'k_'+k, .0197, 28), fr=q.at(0, 0, .0180), keep=True)
    q = face(-.1215, .004).at(0, 0, -.0004); picture(c, 'hazard', q.at(0, 0, .0058), .052, .0145, .0068, .005, .0018); add('Hard', plate(rect(.058, .0205, .0098, 4), .003, .001), (14, 14, 15), q.at(0, 0, .0020))
    for s in (-1, 1): g = shift(rbox(.030, .150, .110, .012, 1), s*.1385, -.075, -.355); add('Suede', g, (30, 30, 32), None, 60)                                                        # the padded knee rests beside the tower
    # ---- 3. the dials: one silver plate with three wells under a thin black hood; it moves with the steering column
    wh = Fr.look((.400, .183, -.220), (0, sn(11), cs(11))); CL = Fr.look((.3965, .2415, -.3830), (0, sn(11), cs(11))); half = [(0, .0745), (.030, .0705), (.056, .0585), (.080, .0440), (.112, .0400), (.146, .0290), (.168, .0060), (.1745, -.024), (.163, -.052), (.140, -.0690), (.112, -.0745), (.082, -.0720), (.058, -.0660), (.030, -.0640)]; O = np.array(half+[(0, -.0640)]+[(-x, y) for x, y in half[:0:-1]])[::-1]; O = spline(O, 50, True)[:, :2] if len(O) else O
    if Polygon(O).exterior.is_ccw is False: O = O[::-1]
    RV, SD = .0545, .0465; wells = [(0, 0, RV), (.1135, -.0185, SD), (-.1135, -.0185, SD)]; lamps = [(-.0735, .0350, .0062), (.0735, .0350, .0062)]
    det('silver', plate(O, .006, .0010, [(circle(R, 28, x, y), .002, .0014) for x, y, R in wells]+[(circle(R, 9, x, y), .002, .0006) for x, y, R in lamps]), CL, keep=True); hood = lambda q: .006+.036*smooth(-.03, .055, q[:, 1]); rg = []
    for d, k, zz in ((-.0002, 0, -.002), (-.0008, .85, 0), (-.0020, 1., .0010), (-.0055, 1., -.0006), (-.0078, .8, -.006), (-.0060, 0, -.075)): q = inset(O, d); rg.append(ring3(q, hood(O)*k+zz))
    g = loft(np.array(rg[::-1])); add('Hard', g, LOW, CL, 45)
    for x, y, R in wells: add('Hard', recess(circle(R-.0014, 30, x, y), .0185, .0016, back=False), (9, 9, 10), CL.at(0, 0, -.0014)); det('alu', lathe([(R-.0022, .0004), (R-.0008, .0018), (R+.0014, .0001)], 36), CL.at(x, y, 0))
    for x, y, R in lamps: det('alu', lathe([(R*.70, .0004), (R*1.02, .0014), (R*1.3, .0001)], 11), CL.at(x, y, 0)); add('Hard', disc(circle(R, 9, x, y), -.0016), (8, 8, 9), CL)
    add('Hard', lathe([(0, .0085), (.0030, .0080), (.0036, .006), (.0036, 0)], 10), (16, 16, 17), CL.at(.0600, -.0440, 0)); D0 = CL.at(0, 0, -.0190)
    for n, (x, y, R) in zip(('rev', 'spd', 'fuel'), wells): g = round_pic(c, n, R-.0026, 40, uvR=(.054 if n == 'rev' else .046)); c.add('Dials', shift(g, x, y, 0), fr=D0, keep=True)
    lx, ly, dx = lambda v: (v+.18)*1000, lambda v: (.06-v)*1000, -.1135; c.lamps(D0, .36, .12, left=(lx(-.0150), ly(-.0105), 7), right=(lx(.0150), ly(-.0105), 7), high=(lx(0), ly(.0275), 5.5), battery=(lx(dx-.0070), ly(.0165), 6), oil=(lx(dx+.0070), ly(.0165), 6), engine=(lx(dx), ly(.0060), 6), abs=(lx(dx-.0125), ly(-.0490), 6), hand=(lx(dx), ly(-.0495), 6), tc=(lx(dx+.0125), ly(-.0490), 6), fuel=(lx(dx-.0290), ly(.0030), 5))   # the ten of the old drawn dials, in the free black
    D = Planes(D0, pods[0].at(0, 0, -.0150), pods[1].at(0, 0, -.0150)); needles = dict(rpm=(0, 0, .0440, -125, 0), speed=(.1135, -.0185, .0370, -126, 0), fuel=(-.1355, -.0185, .0200, 132, 0), waterCH=(-.0905, -.0185, .0200, -137, 0), volt=(10., -.0104, .0226, -60, 0), oilBar=(20., -.0104, .0226, -60, 0))
    for n, (x, y, L, a, _) in needles.items():
        k = int(round(x/10)); x -= 10*k; w = .0015 if L > .03 else .0010; g = np.array([[-w, -L*.2, 0], [w, -L*.2, 0], [w*.45, L, 0], [-w*.45, L, 0]]); bl = (np.r_[g+[0, 0, .0036], g+[0, 0, .0024]], np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])); q = rad(-a); M = np.array([[np.cos(q), np.sin(q), 0], [-np.sin(q), np.cos(q), 0], [0, 0, 1]]); c.add('Needle_'+n, (bl[0]@M+[x, y, 0], bl[1]), fr=D.f[k], sw='needlered', keep=True)
        h = .0078 if L > .03 else .0056 if k == 0 else .0037; det('silver' if k == 0 else 'k_mode', shift(lathe([(0, .0060), (h*.82, .0056), (h, 0)], 12), x, y, 0), D.f[k], keep=True)
    for s in (-1, 1): q = CL.at(s*.1870, -.010, -.004); det('silver', bar(.016, .034, .018, .0035), q); add('Hard', bar(.0162, .0010, .0004, faces='F'), BLACK, q.at(0, 0, .0092))    # the two flip keys at its ends
    # the black saddle under it and the column
    U = []
    for k, (y, z, w, bow) in enumerate(((-.060, .004, .140, 0), (-.074, .012, .138, .004), (-.082, .030, .112, .010), (-.080, .055, .080, .016), (-.078, .080, .062, .018), (-.080, .094, .056, .017))): x = np.linspace(-1, 1, 13); U.append(np.stack([x*w, y+bow*(1-np.abs(x)**2.2)-(.030*np.abs(x)**5 if k > 0 else 0), z-.010*np.abs(x)**3], 1))
    add('Hard', to(grid(np.array(U)), (0, .7, .7)), LOW, CL, 60); reach = -.058; o = lambda k, dy, z: ring3(rect(.116*k, .098*k, .026*k, 4)+[0, dy], z); add('Hard', loft([o(.90, -.030, -.235), o(1, -.028, -.12), o(1, -.026, reach-.004), o(.92, -.026, reach)], cap1=True), LOW, wh, 45); add('Hard', loft([o(1.012, -.0262, -.125), o(1.012, -.0262, -.1232)]), (10, 10, 11), wh)
    for sx, part, pic in ((-1, 'StalkWipe', 'stalk_wiper'), (1, 'StalkTurn', 'stalk_light')):
        a, b = A(sx*.050, .004, reach-.020), A(sx*.180, .020, reach-.006); d = unit(b-a); q = [a+(b-a)*t for t in (0, .50, .54, .60, .95, 1.)]; k = [.0058, .0058, .0088, .0112, .0116, .0088]; col = np.repeat(np.array([BLACK]*2+[SILVER]*4), 12, 0); g = sweep(np.array([wh(p) for p in q]), circle(1, 12), wh.y, scale=np.array([(u, u*.86) for u in k])); V = g[0]; t = ((V-wh(a))@(wh(b)-wh(a)))/np.sum((b-a)**2); add(part, g, np.where(t[:, None] > .53, A(*SILVER), A(*BLACK)), None, 40)
    ignition(c, wh.at(.0750, -.036, -.118).turn('y', 26), R=.0170, pic='key')
    f = Fr.look((.622, *dash_at(r, -10, .622, .0012)[1:]), (-.20, sn(-10), cs(-10))); picture(c, 'small', f.at(0, -.004, .002), .048, .022, .002, .005, .001)
    # ---- 4. the steering wheel: black leather rim, two silver arms, a big round middle with a broad foot
    R = .1815; a = np.r_[np.arange(-42, 223, 22)]; pad = [(.405*cs(q), .035+.405*sn(q)) for q in a]; pad = [(.226, -.66), (.206, -.52), (.228, -.37)]+pad+[(-.228, -.37), (-.206, -.52), (-.226, -.66)]; steering(c, wh, R=R, grip=.0158, spokes=(), pad=pad, dish=.034, stitch=0, col=(29, 29, 31), padcol=(36, 36, 38), wear=.7, n=52, m=9); W_ = 'Wheel'; z0 = -.034
    for s in (-1, 1):
        arm = poly([(s*.054, -.030), (s*.1285, -.0200), (s*.1285, .0500), (s*.054, .066)], [.002, .004, .004, .002], 2); g = plate(arm, .012, .0022, seg=2, xs=(s*.08, s*.10), bend=lambda x, y: .0085-.10*np.clip(np.abs(x)-.058, 0, 1)-.8*(y-.016)**2); add(W_, g, SILVER, wh.at(0, 0, z0+.0135), 40)
        rg = []
        for x, y, hh, z, t in ((.105, .015, .050, z0+.0115, .006), (.1282, .015, .062, z0+.0105, .0072), (.1290, .015, .0735, z0+.0140, .0088), (.140, .013, .079, z0+.0195, .0110), (.152, .010, .090, z0+.0270, .0125), (.163, .008, .106, z0+.0325, .0125)): e = np.linspace(0, 2*pi, 14, endpoint=False); ce, se = np.cos(e), np.sin(e); rg.append(np.stack([np.full(14, s*x), y+np.sign(se)*np.abs(se)**.6*hh/2, z-.006+np.sign(ce)*np.abs(ce)**.75*t], 1))
        add(W_, out_of(grid(np.array(rg), cv=True), (s*.13, 0, z0+.015)), (29, 29, 31), wh, 60)
        if s < 0:
            for y in (.0330, .0150, -.0030): add(W_, key(.0205, .0128, .004, .0012), (22, 22, 24), wh.at(-.1020, y, z0+.0202)); add(W_, bar(.007, .0010, .0003, faces='F'), (170, 171, 173), wh.at(-.1020, y, z0+.0207))
    rg = []
    for y, w, z, t in ((-.108, .0375, z0+.012, .010), (-.122, .0385, z0+.0135, .0115), (-.136, .044, z0+.0200, .0125), (-.150, .060, z0+.0280, .0130), (-.164, .088, z0+.0330, .0130)): e = np.linspace(0, 2*pi, 18, endpoint=False); ce, se = np.cos(e), np.sin(e); rg.append(np.stack([np.sign(ce)*np.abs(ce)**.6*w, y+0*e, z-.006+np.sign(se)*np.abs(se)**.75*t], 1))
    add(W_, out_of(grid(np.array(rg), cv=True), (0, -.135, z0+.018)), (29, 29, 31), wh, 60); zp = lambda r_: -.034+.030*np.sqrt(np.clip(1-(r_/(R*.86))**2, .02, 1))+.0028
    t = np.linspace(0, 2*pi, 27); add(W_, tube(np.stack([.0375*np.cos(t[:-1]), .0035+.0375*np.sin(t[:-1]), 0*t[:-1]+zp(.0375)+.0002], 1), .0011, 3, (0, 0, 1), closed=True), (15, 15, 16), wh); add(W_, lathe([(0, zp(0)+.0044), (.0310, zp(.0310)+.0040), (.0350, zp(.0350)-.0004)], 28), (30, 30, 32), wh.at(0, .0035, 0))   # the plain round middle (no sign on it)
    add(W_, bar(.066, .0009, .0004, faces='F'), (17, 17, 18), wh.at(0, -.094, z0+.0218))
    for q in (-37, 217, 40, 140): u = A(cs(q), sn(q), 0); ct = u*(R-.0158); add(W_, tube([wh(ct+.0166*(u*np.cos(b)+A(0, 0, 1)*np.sin(b)*1.05)) for b in np.linspace(0, 2*pi, 10, endpoint=False)], .0009, 3, wh(ct+A(-sn(q), cs(q), 0))-wh(ct), closed=True), (12, 12, 13))   # the seams between the leather pieces
    # ---- 5. the console: silver plate round the boot, lid, cup holder with a blind, hand brake on the passenger's side
    CY = curve([-.24, -.19, -.10, .0, .10, .24, .40, .545], [-.1475, -.1500, -.1520, -.1575, -.1600, -.1580, -.1520, -.1480]); CWd = curve([-.24, -.10, .05, .25, .545], [.1105, .1085, .1060, .1090, .1130]); zz = np.r_[-.24, -.20, -.15, -.10, -.05, 0, .06, .12, .20, .28, .36, .45, .52, .546]; G = []
    for z in zz: y, w = float(CY(z)), float(CWd(z)); G.append([[x*w+np.sign(x)*dx, y+dy, z] for x, dx, dy in ((-1, .036, -.246), (-1, .015, -.080), (-1, .0045, -.020), (-1, .001, -.007), (-1, -.008, -.0004), (-.5, 0, 0), (0, 0, 0), (.5, 0, 0), (1, -.008, -.0004), (1, .001, -.007), (1, .0045, -.020), (1, .015, -.080), (1, .036, -.246))])
    g = skin(np.array(G)); g = to(g, (0, 1, 0)); add('Hard', g, tone(g[0], FACE, .09, .15, 6), crease=45)
    up = lambda z, x=0, dz=0: Fr.look((x, float(CY(z))+dz, z), (0, 1, float(CY(z-.02)-CY(z+.02))/.04), (0, 0, -1)); B = up(-.142, 0, .0036); egg = spline(A((0, .0885), (.060, .0870), (.0950, .0750), (.0975, .040), (.0955, .0), (.082, -.045), (.050, -.083), (0, -.0975), (-.050, -.083), (-.082, -.045), (-.0955, .0), (-.0975, .040), (-.0950, .0750), (-.060, .0870)), 38, True)[::-1]
    hole = circle(.0680, 30, 0, -.0125, ry=.0705); egg = egg if Polygon(egg).exterior.is_ccw else egg[::-1]; bul = lambda x, y: .0050*np.exp(-((np.hypot(x/.0815, (y+.010)/.0840)-1)/.17)**2); det('silver', plate(egg, .010, .0030, [(hole, .010, .0022)], seg=2, bend=bul, xs=np.linspace(-.075, .075, 4), ys=np.linspace(-.07, .06, 4)), B, crease=35)
    add('Leather', boot(circle(.0668, 24, 0, -.0125, ry=.069), (0, -.004, .0165), .052, folds=4, rings=7, n=24, wave=.0062, seed=4), (26, 26, 28), B.at(0, 0, -.004), 70)
    lev = Fr(B([0, -.004, .046]), B.x, B.y); prof_ = [(0, .0905), (.0120, .0895), (.0195, .0850), (.0240, .0765), (.0252, .0660), (.0238, .0540), (.0200, .0400), (.0165, .0270), (.0150, .0160)]; g = lathe(prof_, 20); g[0][:, 1] *= 1.08; add('GearLever', g, (27, 27, 29), lev, 60); add('GearLever', lathe([(.0150, .0165), (.0172, .0150), (.0178, .0060), (.0196, .0030), (.0205, -.0030)], 20), SILVER, lev, 35)
    pl = lev.at(0, -.0065, .0902).turn('x', 14); add('GearLever', plate(rect(.0205, .0190, .003, 2), .004, .0008), SILVER, pl.at(0, 0, .0010))                                              # the little silver plate with the gate, cut from small bars so that it moves with the lever
    for x, y, w, h in [(x, 0, .0007, .0074) for x in (-.0068, -.0023, .0023)]+[(.0068, -.0018, .0007, .0040), (0, 0, .0143, .0007)]: add('GearLever', bar(w, h, .0004, faces='F'), (20, 20, 22), pl.at(x, y, .0019 if w < .002 else .00275))
    f = up(-.005, .040, .0030); add('Hard', plate(rect(.074, .058, .004, 2), .003, .0008), (12, 12, 13), f); add('Hard', plate(rect(.0715, .0555, .0035, 2), .004, .0014), (40, 41, 44), f.at(0, 0, .0040))     # small lidded tray
    f = up(.118, .012, .0076); o = rect(.150, .150, .012, 3); add('Hard', plate(o, .010, .0018, [(rect(.134, .134, .008, 3), .003, .001)]), LOW, f); add('Hard', recess(rect(.134, .134, .008, 3), .0038), (13, 13, 14), f); add('Hard', plate(rect(.132, .078, .003, 2), .003, .0006), (30, 30, 32), f.at(0, -.026, .0002))
    for y in np.linspace(-.060, .008, 12): add('Hard', bar(.128, .0032, .0038, faces='FUD'), (46, 47, 49), f.at(0, y, .0040))
    det('alu', bar(.130, .0050, .0070, .0010), f.at(0, .0155, .0066)); [add('Hard', lathe([(.0268, -.0008), (.0285, .0018), (.0302, -.0008)], 20), (30, 30, 32), f.at(x, .041, -.0034)) for x in (-.034, .034)]
    f = up(.330, 0, .001); add('Suede', shift(rbox(.196, .190, .040, .014, 1), 0, 0, .016), (32, 32, 34), f, 60); add('Hard', bar(.030, .010, .006, .002), (44, 45, 48), f.at(0, .0975, .016).turn('x', -70))          # the padded lid between the seats
    hb0, hb1 = A(-.0900, -.166, .215), A(-.0900, -.0860, -.020); d = unit(hb1-hb0); q = lambda t: hb0+(hb1-hb0)*t; e = np.linspace(0, 2*pi, 16, endpoint=False); fr = Fr.look(hb0, d); Lh = np.linalg.norm(hb1-hb0); rg = [fr(np.c_[np.cos(e)*.0125*k, np.sin(e)*.0150*k, np.full(16, t*Lh)]) for t, k in ((.02, .62), (.10, .74), (.22, .84), (.30, .97), (.45, 1.05), (.70, 1.06), (.88, 1.02), (.925, .86))]; add('Handbrake', out_of(grid(np.array(rg), cv=True), q(.5)), (28, 28, 30), None, 55); add('Handbrake', sweep([q(.915), q(.985), q(.995), q(1.)], circle(1, 14), scale=np.array([[.0088]*2, [.0085]*2, [.0072]*2, [.004]*2])), SILVER, None, 40)
    add('Handbrake', tube(np.array([q(t)+fr.y*.0159*k for t, k in ((.26, .92), (.45, 1.045), (.70, 1.055), (.88, 1.01))]), .0011, 4), (70, 70, 73)); add('Leather', out_of(loft([fr(np.c_[np.cos(e)*a_, np.sin(e)*b_+dy, np.full(16, z_)]) for a_, b_, dy, z_ in ((.0215, .036, -.018, .000), (.0200, .031, -.010, .030), (.0160, .021, -.002, .062), (.0138, .0165, 0, .072))]), q(.15)), (22, 22, 24), None, 70)
    # ---- 6. pedals of drilled metal with rubber dots, foot rest
    for n, x, w, h, y, z, tip, dots in (('Pedal_Clutch', .318, .058, .062, -.232, -.628, 32, (3, 4)), ('Pedal_Brake', .408, .064, .062, -.228, -.622, 32, (3, 4)), ('Pedal_Gas', .505, .050, .128, -.262, -.640, 36, (2, 7)), ('Hard', .232, .066, .190, -.300, -.632, 40, (3, 9))):
        f = Fr.look((x, y, z), (0, sn(tip), cs(tip))); o = poly([(-w/2, -h/2), (w/2, -h/2), (w/2*(.94 if n != 'Pedal_Gas' else .8), h/2), (-w/2*(.94 if n != 'Pedal_Gas' else 1), h/2)], .009, 3); add(n, plate(o, .008, .0022, seg=2), (176, 178, 181), f, 40); add(n, plate(inset(o, -.0022), .012, .002), (18, 18, 19), f.at(0, 0, -.0065))
        for i in range(dots[0]):
            for j in range(dots[1]): X, Y = (i-(dots[0]-1)/2)*w/dots[0]*.86+(.004 if j % 2 else -.004)*(dots[0] == 3), (j-(dots[1]-1)/2)*h/dots[1]*.90; add(n, lathe([(0, .0043), (.0044, .0039), (.0060, -.0008)], 7), (17, 17, 18), f.at(X, Y, 0))
        if n != 'Hard': a = f([0, 0, -.012]); b = A(x, -.105, -.700); m = (a+b)/2+A(0, -.004, -.020); add(n, tube([a, m, b], np.array([[.005, .010]]*3), 6, (0, 0, 1)), (24, 24, 26))
    # ---- 7. seats, belts
    for s in (-1, 1): seat350(c, s*.390, s > 0)
    for s in (-1, 1):
        belt(c, [(s*.674, .398, .570), (s*.671, .30, .555), (s*.668, .10, .515), (s*.660, -.10, .475), (s*.650, -.26, .450)], w=.046, col=(23, 23, 25), nrm=(0, 0, 1)); add('Hard', bar(.016, .062, .030, .005), (26, 26, 28), Fr((s*.676, .408, .572)).turn('z', s*8)); add('Hard', bar(.012, .040, .052, .003), (24, 24, 26), Fr((s*.664, -.02, .488)))
        q = A(s*.1330, -.196, .150); add('Hard', bar(.024, .110, .020, .004), (17, 17, 18), Fr(q+A(0, -.035, 0)).turn('z', -s*5)); add('Detail', key(.018, .015, .005, .0014), fr=Fr.look(q+A(-s*.0016, .0242, 0), (0, 1, 0), (0, 0, -1)), sw='red')
    # ---- 8. floor, roof, pillars, boot: the car's own shapes in new cloth
    old(c, car)
    for s in (-1, 1): add('Suede', plate(rect(.39, .56, .05, 3), .010, .004), (29, 29, 31), Fr.look((s*.395, -.3958, -.215), (0, 1, .045), (0, 0, -1)))                                      # mats
    for s in (-1, 1):
        f = Fr.look((s*.334, .5475, -.028), (0, -1, .165), (0, 0, -1)); add('Suede', shift(rbox(.372, .158, .017, .008, 1), 0, 0, 0), (104, 101, 98), f, 60); add('Hard', plate(rect(.150, .078, .008, 2), .003, .001), (86, 84, 82), f.at(0, .012, .0128)); add('Hard', rbox(.026, .018, .014, .004), (84, 82, 80), f.at(-s*.176*1, .078, 0))
    f = Fr.look((0, .5555, .035), (0, -1, .10), (0, 0, -1)); add('Hard', plate(rect(.150, .110, .016, 3), .022, .005), (92, 90, 87), f); add('Detail', key(.044, .030, .005, .001), fr=[f.at(-.045, .024, .0044), f.at(.045, .024, .0044)], sw='lamp'); add('Hard', key(.018, .010, .005, .001), (60, 59, 58), [f.at(-.045, -.004, .0046), f.at(.045, -.004, .0046)]); add('Hard', plate(rect(.112, .040, .006, 2), .003, .001), (70, 69, 67), f.at(0, -.032, .0044))
    c.mirror(Fr.look((.013, .5010, -.205), (.30, -.045, 1)), w=.236, h=.064, stem=(0, .578, -.150), part='Detail')
    # ---- 9. doors
    Tb = car.tree(lambda k: k in ('Body_Paint', 'Body_Trim', 'Body_JambCover', 'Body_JambCover2', 'Body_Leather2'))
    for s in (-1, 1):
        zs = np.linspace(-.545, .400, 10); O_ = lambda x: np.stack([0*zs+s*x, 0*zs-.285, zs], 1); y = np.max([(lambda t, h: np.where((h >= 0) & (t < .07), -.285-t, -.34))(*Tb.hit(O_(x), np.tile([0, -1., 0], (len(zs), 1)), .2)) for x in (.742, .752, .765, .778)], 0)+.0042; add('Hard', to(grid(np.array([np.stack([0*zs+s*x, y+d_, zs], 1) for x, d_ in ((.7395, -.0035), (.7470, -.0004), (.7880, 0))])), (0, 1, 0)), (24, 24, 26), None, 50)
        add('Hard', to(grid(np.array([[[s*(a_-.004 if y_ > .05 else .668), y_, za-.010 if y_ > .05 else -.690], [s*a_, y_, za], [s*(a_+b_)/2, y_, (za+zb)/2+.001], [s*b_, y_, zb]] for y_, a_, za, b_, zb in ((.170, .701, -.438, .772, -.506), (.125, .697, -.466, .768, -.544), (.080, .694, -.494, .766, -.574), (.030, .712, -.548, .774, -.592), (-.020, .729, -.597, .796, -.614), (-.150, .746, -.589, .800, -.608), (-.270, .7565, -.558, .808, -.598), (-.318, .7580, -.548, .810, -.590))])), (0, 0, 1)), (20, 20, 22), None, 60)
    x = np.linspace(-.57, .57, 13); yl = np.interp(np.abs(x), [0, .3, .5, .58], [.5715, .5595, .5395, .517]); yb = np.interp(np.abs(x), [0, .3, .5, .58], [.5420, .5235, .5090, .497]); G = [np.stack([x, y_, 0*x+z_], 1) for y_, z_ in ((yl, .645), (yb+.004, .692), (yb, .702), (yb, .735+.11*smooth(.26, .10, np.abs(x))))]; add('Suede', to(grid(np.array(G)), (0, -1, -.2)), (86, 84, 82), None, 60)
    door(c, car, 1, True); door(c, car, -1, False)
    eye = [.400, .462, .287]; up_ = 'Paint', 'Trim', 'old'
    c.info = dict(cover=['Body_JambCover', 'Body_JambCover2'], merge=dict(Leather='Hard'), tilt=11, eye=eye, ref=['Body_Base', 'Body_Base2', 'Body_Lamp', 'Body_Paint', 'Body_Paint_Cover', 'Body_Trim', 'SeeThrough_Lens_Red', 'SeeThrough_Window', 'SeeThrough_Window2', 'SeeThrough_Window3', 'SeeThrough_Window4'], old=['Body_Cabin', 'Body_Cabin2', 'Body_Leather', 'Body_Leather2', 'Body_Grille', 'SteeringWheel_t11', 'SteeringWheel_t11.001'],
        needles=needles, dial=D, scales=dict(rpm=('redline', '0:-125,9000:125'), speed=('kmh', '0:-126,180:108'), fuel=('share', '0:132,1:46'), waterCH=('share', '0:-137,1:-51'), volt=('volt', '8:-60,16:60'), oilBar=('bar', '0:-60,8:60')), wheel=wh.o.tolist(),
        views=dict(eye=dict(eye=eye, down=12, fov=60), pov=dict(eye=[.40, .47, .33], down=16, yaw=-4, fov=72), main=dict(eye=[.055, .520, .560], at=[.045, .095, -.45], fov=49), realeye=dict(eye=[.365, .515, .245], at=[.300, .085, -.42], fov=74), left=dict(eye=[-.60, .47, .38], at=[.215, .05, -.42], fov=58, hide=['DL', 'Door_L']), console=dict(eye=[.02, .36, .36], at=[0, -.05, -.32], fov=52), lever=dict(eye=[.04, .30, .26], at=[-.01, -.12, -.11], fov=48), radio=dict(eye=[.02, .16, .12], at=[0, -.01, -.32], fov=40),
            dials=dict(eye=[.400, .395, .10], at=[.3965, .185, -.38], fov=44), gauges=dict(eye=[.12, .40, -.02], at=[.0, .235, -.46], fov=44), doorR=dict(eye=[-.05, .30, .12], at=[.70, .02, -.02], fov=62), doorL=dict(eye=[.05, .30, .12], at=[-.70, .02, -.02], fov=62), doorvent=dict(eye=[.36, .30, .05], at=[.68, .14, -.23], fov=42), seats=dict(eye=[.02, .42, -.42], at=[-.05, -.02, .42], fov=74), seat1=dict(eye=[-.12, .52, -.95], at=[.39, -.02, .25], fov=40, hide=['Hard', 'Paint', 'Trim', 'Detail_x', 'Wheel', 'Needle']), rear=dict(eye=[0, .44, .10], at=[0, .12, 1.4], fov=66), pass_=dict(eye=[-.36, .45, .24], at=[-.36, .08, -.5], fov=62), feet=dict(eye=[.38, .10, .02], at=[.38, -.24, -.64], fov=56), roof=dict(eye=[0, .05, .45], at=[0, .56, -.10], fov=80),
            top=dict(eye=[0, 2.6, .1], at=[0, 0, .1], fov=44, hide=['Paint', 'Trim', 'JambCover', 'Suede']), outR=dict(eye=[2.4, .75, -.3], at=[0, .12, .05], fov=36), outF=dict(eye=[.9, 1.0, -2.6], at=[0, .15, -.1], fov=34), outB=dict(eye=[.5, 1.0, 3.0], at=[0, .15, .8], fov=36)))
    return c

# ---------------------------------------------------------------- seats: wide shoulders, a waist, a dotted middle with one arched fold
SU = A(-2, -1.96, -1.80, -1.52, -1.22, -1.04, -1)
def padded(c, fr, H, half_, ins, z, us=9, vs=None, seams=(), thick=.06, col=SEAT, uv0=(0, 0), shell=True):
    """An upholstered piece in its frame (x across, y along 0..H, z out). half_(v), ins(v): half widths of the piece and of its dotted middle; z(u, v): height, u = -2..-1 left side, -1..1 middle, 1..2 right side."""
    U = np.r_[SU, np.linspace(-1, 1, us)[1:-1], -SU[::-1]]; K = len(SU)-1; V_ = vs; P = np.zeros((len(V_), len(U), 3))
    for i, v in enumerate(V_):
        a, b = ins(v), half_(v); x = np.where(np.abs(U) <= 1, U*a, np.sign(U)*(a+(np.abs(U)-1)*(b-a))); P[i] = np.stack([x, np.full(len(U), v*H), z(U, v)], 1)
    V, F = grid(np.swapaxes(P, 0, 1)); n = len(V_); mid = V[F].mean(1); ui = F//n; inn = (ui.min(1) >= K) & (ui.max(1) <= len(U)-1-K); pic = c.sheet.uv['weave']; S = c.sheet.size_m['weave']; g = to((V, F), (0, 0, 1)); F = g[1]; add = c.add; add('Suede', (V, F[~inn]), tone(V, col, .06, .12, 8), fr, 62); uu = (V[:, 0]+S[0]/2)/S[0]; k_ = P[:, len(U)//2]; vv = np.r_[0, np.cumsum(np.linalg.norm(np.diff(k_, axis=0), axis=1))][np.arange(len(V)) % n]/S[1]; f = max(1., vv[F[inn].ravel()].max(), uu[F[inn].ravel()].max()); add('Detail', (V, F[inn], np.stack([pic[0]+np.clip(uu, 0, 1)*(pic[2]-pic[0]), pic[1]+vv/f*(pic[3]-pic[1])], 1)), (255, 255, 255), fr, 62)
    if shell:
        o = np.concatenate([P[0], P[1:, -1], P[-1, ::-1][1:], P[1:-1, 0][::-1]]); m = o.mean(0); q = o.copy(); q[:, :2] = m[:2]+(o[:, :2]-m[:2])*.94; q[:, 2] = -thick; g = loft(np.array([q, o]), cap0=True); add('Suede', out_of(g, (m[0], m[1], -thick*.3)), col, fr, 60)
    return P
def seat350(c, x, driver):
    b = A(x, -.2520, .2150); add = c.add; end = lambda v, k=.10: np.sqrt(np.clip(1-(1-np.clip(np.minimum(v, 1-v)/k, 0, 1))**2, 0, 1))
    # cushion: lies 7 degrees nose up
    f = Fr(b+A(0, -.062, .035), (1, 0, 0), (0, sn(7), -cs(7))); H = .515; hw = lambda v: .252-.020*smooth(.80, 1., v)-.030*smooth(.18, 0, v); iw = lambda v: .118+.040*smooth(.1, 1, v)
    def zc_(u, v):
        a = np.abs(u); side_ = .030*np.sin(pi*np.clip(v*.92+.07, 0, 1))**.6; t = np.clip(a-1, 0, 1); m = .070+.004*np.cos(np.clip(u, -1, 1)*pi/2)-.0060*np.exp(-((v-.50-.05*np.clip(u, -1, 1)**2)/.020)**2)*(a <= 1.02); s = .070+side_*np.sin(np.clip(t/.62, 0, 1)*pi/2)**1.3; s = s*(1-smooth(.62, 1., t)**1.6)+(.018)*smooth(.62, 1., t)**1.6; return (np.where(a <= 1, m, s)-.0035*(np.abs(a-1) < .012))*(.30+.70*end(v, .09))-.030*np.clip((v-.80)/.2, 0, 1)**2
    vs = np.r_[0, .012, .05, .12, .24, .36, .45, .48, .50, .52, .555, .65, .78, .88, .945, .985, 1]; P = padded(c, f, H, hw, iw, zc_, 7, vs, thick=.075)
    if driver:                                                                               # the plain tongue in the middle of the driver's cushion
        I = LinearNDInterpolator(P[..., :2].reshape(-1, 2), P[..., 2].ravel()); o = np.array([(.066*k, y) for y, k in ((.492, 1.), (.44, .98), (.38, .90), (.335, .74), (.305, .46), (.296, .0))]); o = np.r_[o, (o*[-1, 1])[::-1][1:]]; o = o if Polygon(o).exterior.is_ccw else o[::-1]; o = poly(o, .02, 2); g = plate(o, .008, .0030, xs=np.linspace(-.05, .05, 5), ys=np.linspace(.32, .48, 6), bend=lambda X, Y: np.nan_to_num(I(np.stack([X, Y], -1)), nan=.05)+.0066); add('Suede', g, tone(g[0], (39, 39, 41), .05, .1), f, 55)
    # back: leans 21 degrees; shoulders .225, waist .205, hips .235
    k = Fr(b+A(0, -.045, .010), (-1, 0, 0), (0, cs(21), sn(21))).at(0, 0, -.085); H = .635; hw = lambda v: float(np.interp(v, [0, .1, .3, .48, .62, .78, .90, .97, 1], [.222, .236, .232, .212, .208, .222, .214, .180, .140])); iw = lambda v: float(np.interp(v, [0, .4, .8, 1], [.112, .108, .114, .112]))
    def zb(u, v):
        a = np.abs(u); s_ = float(np.interp(v, [0, .12, .3, .5, .68, .84, .95, 1], [.026, .050, .056, .046, .042, .048, .030, .006])); t = np.clip(a-1, 0, 1); arch = .585+.030*(1-np.clip(u, -1, 1)**2); m = .088+.018*np.exp(-((v-.30)/.2)**2)+.004*np.cos(np.clip(u, -1, 1)*pi/2)-.0075*np.exp(-((v-arch)/.016)**2)*(a <= 1.02)+.004*np.exp(-((v-arch-.05)/.03)**2); s = m[len(SU)-1]+s_*np.sin(np.clip(t/.60, 0, 1)*pi/2)**1.25; s = s*(1-smooth(.60, 1., t)**1.5)+.012*smooth(.60, 1., t)**1.5; return (np.where(a <= 1, m, s)-.0035*(np.abs(a-1) < .012))*(.34+.66*end(v, .075))
    vs = np.r_[0, .012, .05, .12, .24, .36, .48, .555, .582, .600, .616, .635, .70, .79, .87, .93, .975, 1]; padded(c, k, H, hw, iw, zb, 7, vs, thick=.045)
    for y, w in ((.10, .215), (.46, .200)): add('Suede', tube(np.stack([np.linspace(-w, w, 5), np.full(5, y), np.full(5, -.0458)], 1), .0012, 3, (0, 0, 1)), (18, 18, 19), k)
    # head rest: a wide soft trapezium on two posts
    h = k.at(0, H+.098, .040).turn('x', 5); g = []
    for v, w, d in ((-.090, .74, .50), (-.082, .88, .80), (-.055, .98, .98), (-.010, 1., 1.), (.035, .955, .97), (.070, .88, .84), (.088, .80, .60), (.096, .62, .28)): o = rect(.268*w, .108*d, .042*d, 3); g.append(np.stack([o[:, 0], np.full(len(o), v), -o[:, 1]+.010*np.cos(o[:, 0]/.13*1.2)], 1))
    g = loft(np.array(g), True, True); add('Suede', g, tone(g[0], SEAT, .06, .12, 8), h, 60)
    for s in (-.066, .066): add('Detail', tube([k([s, H-.045, .034]), h([s, -.080, -.004])], .0052, 6, k.z, caps=False), sw='satin'); add('Hard', lathe([(.0052, .010), (.0115, .009), (.0130, .004), (.0130, -.006)], 9), (18, 18, 19), Fr.look(k([s, H-.012, .036]), k.y, k.z))
    for s in (-1, 1): add('Hard', bar(.034, .46, .055, faces='FUDLR'), (20, 20, 22), Fr(A(x+s*.185, -.352, 0), (1, 0, 0), (0, 0, -1)))
    add('Hard', bar(.42, .40, .030, .006), (20, 20, 22), Fr(A(x, -.328, .005), (1, 0, 0), (0, sn(5), -cs(5))))

# ---------------------------------------------------------------- the old car's own shapes that stay
def old(c, car):
    c.taken = {}
    def take(part, m, to_, col, crease=45): m = m & ~c.taken.get(part, np.zeros(len(car.P[part]), bool)); c.taken[part] = c.taken.get(part, np.zeros(len(m), bool)) | m; c.raw(to_, car.P[part][m], col, crease, 'old')
    p = car.P['Body_Leather2']; m = p.mean(1); ax = np.abs(m[:, 0]); lo, hi = p.min(1), p.max(1); l = comps(p); big = l == np.bincount(l).argmax(); y, z = m[:, 1], m[:, 2]
    roof = big & (y > .50) & (z > -.17); pil = big & ~roof & ((y > .295) | ((ax > .705) & (y > .215) & (z < -.36))); dash = big & ~roof & ~pil & (z < -.30) & (y > -.120) & (ax < .72) & ((y > -.02) | (np.abs(np.abs(p[..., 0]).max(1)-np.abs(p[..., 0]).min(1)) > .03)); rest = big & ~roof & ~pil & ~dash
    take('Body_Leather2', roof, 'Suede', LINER, 60); take('Body_Leather2', pil, 'Hard', PILLAR, 60); take('Body_Leather2', rest, 'Suede', CARPET, 50); v = c.L[-1]['p']; w = smooth(.180, .150, np.abs(v[..., 0]))*smooth(-.66, -.58, v[..., 2])*smooth(.60, .55, v[..., 2]); v = v.copy(); v[..., 0] *= 1-.07*w; v[..., 1] -= .021*w; v[..., 2] -= .010*w*smooth(-.20, -.26, v[..., 2]); c.L[-1]['p'] = v
    p = car.P['Body_Leather']; l = comps(p); n = np.bincount(l); take('Body_Leather', np.isin(l, np.where(n == 62)[0]), 'Hard', LOW, 60); take('Body_Leather', np.isin(l, np.where((n == 16) | (n == 17))[0]), 'Hard', PILLAR, 60)
    p = car.P['Body_Cabin']; l = comps(p); n = np.bincount(l); take('Body_Cabin', (l == np.where((n == 26))[0][0]), 'Hard', (13, 13, 14), 40)
    boot_(c)
def boot_(c):
    """The boot behind the seats (a part that is not in the doors file): measured from the source model, with a plain silver plate on the brace."""
    Z = np.load(WORK+ID+'/car.npz'); k = [q for q in Z.files if 'INTERIOR_mm_cab' in q and q.endswith('/p')][0]; f = lambda p: np.stack([-p[..., 0], p[..., 2], p[..., 1]], -1); p = f(Z[k].astype(float)); q = p.reshape(-1, 3); S = float(np.median(A(1.493, .603, 1.477)/np.ptp(q, axis=0))); p = p*S+A(0, .27, 1.28)-S*(q.min(0)+q.max(0))/2; l = comps(p); br = l == np.bincount(l).argmin()
    c.raw('Suede', p[~br], (31, 31, 33), 45, 'old'); c.raw('Suede', p[br], (28, 28, 30), 60, 'old'); T = Tree(p[br]); x = np.linspace(-.205, .205, 9); zs = np.linspace(1.262, 1.40, 7); G = []
    for z in zs: t, h = T.hit(np.stack([x, 0*x+.8, 0*x+z], 1), np.tile([0, -1., 0], (len(x), 1)), 2.); G.append(np.stack([x, np.where(h >= 0, .8-t, np.nan), 0*x+z], 1))
    G = np.array(G); ok = np.isfinite(G[..., 1]).all(1); G = G[ok]
    if len(G) > 2:
        c.add('Detail', on(c, 'silver', to(grid(G+[0, .0086, 0]), (0, 1, 0)))); e = np.concatenate([G[0], G[1:, -1], G[-1, ::-1][1:], G[1:-1, 0][::-1]]); c.add('Detail', on(c, 'silver', out_of(loft(np.array([e+[0, .0008, 0], e+[0, .0086, 0]])), G.reshape(-1, 3).mean(0))))
        for x_ in (-.17, -.11, .11, .17): i = len(G)//2; y_ = np.interp(x_, x, G[i][:, 1]); c.add('Hard', lathe([(0, .0010), (.0048, .0010), (.0062, 0)], 10), (24, 24, 26), Fr.look((x_, y_+.0096, G[i][0, 2]), (0, 1, 0), (0, 0, -1)))

# ---------------------------------------------------------------- doors
ZT = A(-.585, -.45, -.35, -.25, -.10, .10, .30, .50, .69)
CARD = np.array([                                                                          # section of the card at each ZT: (x, y) from the window down
    [(.760, .262), (.757, .264), (.757, .268), (.758, .272), (.757, .275), (.760, .283), (.757, .285), (.750, .285), (.742, .285)],
    [(.735, .235), (.712, .240), (.698, .248), (.700, .246), (.700, .247), (.708, .256), (.700, .262), (.697, .268), (.697, .270)],
    [(.720, .180), (.694, .175), (.660, .200), (.668, .202), (.674, .194), (.678, .204), (.694, .214), (.700, .210), (.701, .208)],
    [(.712, .115), (.676, .110), (.640, .146), (.654, .148), (.656, .126), (.663, .120), (.678, .150), (.698, .142), (.702, .140)],
    [(.722, .045), (.694, .050), (.648, .095), (.656, .098), (.652, .080), (.669, .080), (.690, .088), (.697, .080), (.701, .080)],
    [(.742, -.015), (.737, -.010), (.690, .025), (.692, .025), (.690, .008), (.711, .022), (.709, .030), (.711, .030), (.711, .030)],
    [(.770, -.085), (.767, -.065), (.746, -.066), (.745, -.076), (.744, -.098), (.743, -.063), (.731, -.043), (.727, -.022), (.724, -.012)],
    [(.785, -.125), (.788, -.112), (.770, -.108), (.763, -.118), (.713, -.111), (.701, -.082), (.690, -.058), (.712, -.034), (.722, -.022)],
    [(.795, -.170), (.795, -.160), (.795, -.155), (.767, -.150), (.7045, -.128), (.686, -.112), (.677, -.088), (.710, -.060), (.724, -.045)],
    [(.796, -.235), (.798, -.235), (.798, -.232), (.750, -.212), (.7080, -.195), (.686, -.180), (.686, -.165), (.715, -.145), (.730, -.115)],
    [(.795, -.295), (.797, -.298), (.795, -.298), (.753, -.278), (.7250, -.262), (.704, -.252), (.703, -.240), (.735, -.210), (.745, -.178)],
    [(.800, -.328), (.800, -.326), (.800, -.322), (.785, -.318), (.7720, -.314), (.760, -.312), (.770, -.300), (.768, -.268), (.766, -.228)]])
Z1 = A(.686, .684, .662, .645, .622, .600, .575, .560, .545, .520, .490, .455); Z0 = A(-.44, -.45, -.50, -.545, -.572, -.582, -.584, -.584, -.584, -.582, -.576, -.56)
def door(c, car, s, driver):
    """A door drawn as the right one; s = -1: the left one. driver: arm rest with the window keys; the other one has the long silver bar."""
    c.m = s; D = 'Door_R' if s*c.side > 0 else 'Door_L'; add = c.add; hard = D+'.Hard'; fx = [curve(ZT, CARD[i, :, 0]) for i in range(12)]; fy = [curve(ZT, CARD[i, :, 1]) for i in range(12)]; S = np.unique(np.r_[0, .012, np.linspace(.05, .95, 16), .988, 1]); cols = []
    for q in S:
        z = Z0+(Z1-Z0)*q; P = np.stack([[float(fx[i](z[i])) for i in range(12)], [float(fy[i](z[i])) for i in range(12)], z], 1)
        if driver: w = smooth(-.24, -.16, z)*smooth(.42, .30, z); P[7:9, 0] -= .014*w[7:9]; P[9, 0] -= .008*w[9]
        t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P[:6], axis=0), axis=1))]; up_ = CubicSpline(t, P[:6])(np.r_[0, .10, .19, .28, .37, .46, .55, .64, .73, .82, .91]*t[-1]); lo = soft(np.r_[up_[-1:], P[5:]], [0, .02, .010, .006, .012, .03, .03, 0], 2); row = np.r_[up_, lo[1:]]; e = q*(1-q); cols.append(row)
    G = np.array(cols); sg = s*c.side; pre = 'DR' if sg > 0 else 'DL'; yb = np.interp(G[:, -1, 2], [-.58, -.3, -.16, .15, .35, .45], [-.318, -.327, -.327, -.3315, -.3285, -.305]); G = np.concatenate([G, np.stack([G[:, -1, 0]-.004, yb, G[:, -1, 2]], 1)[:, None]], 1); B_ = []
    for k, z0 in ((pre+'__Body_JambCover', -9), (pre+'__Body_Paint', -.36), (pre+'__Body_Trim', -.36), ('Body_Paint', -.36), ('Body_JambCover', -.30), ('Body_JambCover2', -.30)): p = car.P[k]; n = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); q = p*[sg, 1, 1]; B_.append(q[(n[:, 0]*sg < -1e-7) & (q[..., 0].min(1) > .60) & (q[..., 0].min(1) < .82) & (q[..., 2].min(1) > z0) & (q[..., 1].min(1) < .262)])
    p = car.P[pre+'__Body_JambCover']*[sg, 1, 1]; D_ = np.zeros(G.shape[:2])                        # (the backs that look outwards count too, but less: they are not seen)
    for TB, most in ((Tree(np.concatenate(B_)), .05), (Tree(p[(p[..., 0].min(1) > .60) & (p[..., 0].min(1) < .80) & (p[..., 1].min(1) < .262)]), .016)):
        D1 = np.zeros(G.shape[:2])
        for dy in (-.012, -.005, 0, .005, .012):
            for dz in (-.014, 0, .014): o_ = G.reshape(-1, 3)*[0, 1, 1]+[.50, dy, dz]; t, h = TB.hit(o_, np.tile([1., 0, 0], (len(o_), 1)), .4); D1 = np.maximum(D1, np.where((h >= 0) & (o_[:, 1] < .262) & (o_[:, 1] > -.335), G[..., 0].ravel()-(.50+t-.0035), 0).reshape(D1.shape))
        D_ = np.maximum(D_, np.clip(D1, 0, most))
    from scipy.ndimage import maximum_filter; D_ = np.maximum(D_, gaussian_filter1d(gaussian_filter1d(maximum_filter(D_, 3), .8, axis=0), .8, axis=1)); G[..., 0] -= D_; print('  door', pre, 'card moved in by up to %.3f' % D_.max())
    f0, f1 = G[0].copy(), G[-1].copy(); f0[:, 0] = np.maximum(f0[:, 0]+.02, .795); f0[:, 2] -= .003; f1[:, 0] = np.minimum(f1[:, 0]+.045, np.maximum(f1[:, 0], .800)); f1[:, 2] += .002; bot = lambda R: np.concatenate([R, R[-1:]*[1, 1, 1]+[.030, -.004, 0]]); G = np.array([bot(R) for R in [f0, *G, f1]]); g = to(grid(G), (-1, 0, 0)); add(hard, g, tone(g[0], LOW, .09, .16, 12), None, 40)
    q = G[1:-1, :-1].reshape(-1, 3); q = q[np.r_[True, np.linalg.norm(np.diff(q, axis=0), axis=1) > 1e-6]]; u = G[1:-1, :15].reshape(-1, 3); Iu, In = LinearNDInterpolator(u[:, [2, 1]], u[:, 0]), NearestNDInterpolator(q[:, [2, 1]], q[:, 0])
    def X(z, y): z, y = np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float)); k = np.stack([z, y], -1).reshape(-1, 2); a = Iu(k); return np.where(np.isfinite(a), a, In(k)).reshape(z.shape)
    lie = lambda o, lift, depth=.004, bevel=.001, holes=(), nx=6, ny=3: (lambda lo, hi: plate(o, depth, bevel, holes, xs=np.linspace(lo[0], hi[0], nx+1)[1:-1], ys=np.linspace(lo[1], hi[1], ny+1)[1:-1], bend=lambda z, y: -X(z, y)+lift))(o.min(0), o.max(0)); Q = Fr((0, 0, 0), (0, 0, 1), (0, 1, 0)); X0 = X
    # the stitched pad across the door
    zz = np.linspace(-.17, .63, 18); top_ = lambda z: float(np.interp(z, [-.17, -.12, .10, .35, .63], [-.045, -.018, .034, .078, .112])); q = np.stack([X(zz, [top_(z) for z in zz])-.0010, [top_(z) for z in zz], zz], 1); add(hard, tube(q, .0024, 4, (1, 0, 0)), (9, 9, 10)); add(hard, tube(q+[-.0010, .0052, 0], .0009, 3, (1, 0, 0)), (74, 74, 77));
    # the handle lies on a smooth plate of its own
    z_, y_ = [q_.ravel() for q_ in np.meshgrid(np.linspace(-.285, -.08, 14), np.linspace(.105, .190, 8))]; M_ = lambda z, y: np.stack([1+0*z, z+.18, y-.147, (z+.18)**2, (z+.18)*(y-.147), (y-.147)**2], -1); cf = np.linalg.lstsq(M_(z_, y_), X0(z_, y_), rcond=None)[0]; up0 = float(np.percentile(M_(z_, y_)@cf-X0(z_, y_), 99)); Bk = Tree(np.concatenate([p]+B_)); zf_, yf_ = [q_.ravel() for q_ in np.meshgrid(np.linspace(-.285, -.08, 70), np.linspace(.100, .195, 34))]; tb, hb = Bk.hit(np.stack([0*zf_+.50, yf_, zf_], 1), np.tile([1., 0, 0], (len(zf_), 1)), .4); up0 = max(up0, 0, float(np.clip(np.where(hb >= 0, M_(zf_, yf_)@cf-(.50+tb)-.0005, 0).max(), 0, .009))); print('  handle plate', pre, 'stands %.4f in front of the card' % up0); X = lambda z, y: M_(*np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float)))@cf-up0
    # the round vent that looks at the driver, the dark plate behind it, the silver bowl with the lever
    V = Fr.look((float(X0(-.250, .149))-.0350, .1490, -.2790), (-.76, .06, .65)); add(hard, lathe([(.0374, -.0042), (.0394, -.0062), (.0415, -.018), (.0400, -.040), (.0370, -.080)], 28), LOW, V, 60); add(hard, lathe([(.0318, -.0008), (.0326, .0026), (.0350, .0036), (.0382, .0006), (.0386, -.0048)], 32), SILVER, V, 40); add(hard, flip(lathe([(0, -.030), (.0300, -.030), (.0319, -.0008)], 24)), (7, 7, 8), V)
    for x in (-.0165, 0., .0165):                                                            # three broad bent blades, as on the photo
        hh = .0300*np.sqrt(1-(abs(x)/.0318)**2)-.0004; yb_ = np.linspace(-hh, hh, 7); G_ = np.array([[[x+.0050*(1-(y/hh)**2)+dx, y, z] for dx, z in ((-.0035, -.0200), (-.0015, -.0045), (.0015, -.0045), (-.0005, -.0200))] for y in yb_]); add(hard, out_of(grid(G_), (x, 0, -.013)), (33, 33, 35), V, 40)
    add(hard, bar(.0600, .0030, .008, faces='FUD'), (24, 24, 26), V.at(0, 0, -.0100)); add(hard, bar(.0070, .0120, .006, .0014), (46, 46, 49), V.at(.0050, 0, -.0006))
    o = spline(A((-.252, .1100), (-.200, .1015), (-.130, .1070), (-.088, .1290), (-.076, .1470), (-.088, .1650), (-.130, .1860), (-.200, .1930), (-.252, .1860), (-.2600, .1480)), 26, True); o = o if Polygon(o).exterior.is_ccw else o[::-1]; add(hard, lie(o, .0042, .012, .0022, nx=9, ny=5), (12, 12, 13), Q, 50)
    egg = spline(A((-.2255, .1470), (-.2120, .1170), (-.1800, .1060), (-.1380, .1130), (-.1040, .1320), (-.0890, .1470), (-.1040, .1620), (-.1380, .1805), (-.1800, .1870), (-.2120, .1770)), 32, True); egg = egg if Polygon(egg).exterior.is_ccw else egg[::-1]; m = egg.mean(0); ringz = lambda k, up_: np.c_[m+(egg-m)*k, -X(*(m+(egg-m)*k).T)+up_]
    add(hard, loft(np.array([ringz(1.04, -.0060), ringz(1.03, .0118), ringz(.955, .0152), ringz(.87, .0124), ringz(.82, .0070)])), SILVER, Q, 62); add(hard, lie(m+(egg-m)*.85, .0084, .001, 0, nx=4, ny=3), (9, 9, 10), Q)
    hd = np.array([p for p in m+(egg-m)*.80 if p[0] > -.178]); hd = hd[np.argsort(np.arctan2(hd[:, 1]-.147, hd[:, 0]+.150))]; hd = np.r_[hd, [(-.170, .147+.024), (-.163, .147), (-.170, .147-.024)]]; ct = hd.mean(0); hd = hd[np.argsort(np.arctan2(*(hd-ct).T[::-1]))]; add(D+'.Handle', lie(hd, .0136, .0045, .0022, nx=4, ny=2), SILVER, Q, 45); add(D+'.Handle', plate(rect(.024, .0115, .004, 2), .005, .0016), (150, 152, 155), Fr((float(X(-.128, .147))-.0176, .147, -.128), (0, 0, 1), (0, 1, 0)))
    # speaker, reflector, pocket
    X = X0
    z_, y_ = [q_.ravel() for q_ in np.meshgrid(np.linspace(-.425-.075, -.425+.075, 9), np.linspace(-.200-.075, -.200+.075, 9))]; m_ = np.hypot(z_+.425, y_+.200) < .084; z_, y_ = z_[m_], y_[m_]; A_ = np.stack([1+0*z_, z_+.425, y_+.200], 1); x_ = X(z_, y_); ab = np.linalg.lstsq(A_, x_, rcond=None)[0]; ab[0] -= float(np.clip(np.percentile(A_@ab-x_, 94), 0, .014))
    k = Fr.look((ab[0]-.0030, -.200, -.425), (-1, ab[2], ab[1])); add(hard, lathe([(0, .0060)]+[(r_, .0060-.0032*(r_/.078)**2-(.0011 if i % 2 else 0)) for i, r_ in enumerate(np.linspace(.020, .078, 6))]+[(.0800, .0042), (.0850, .0046), (.0885, -.002), (.0890, -.018)], 22), (25, 25, 27), k, 25)
    o = rect(.052, .026, .010, 3, .355, -.176); o = o if Polygon(o).exterior.is_ccw else o[::-1]; add(hard, lie(inset(o, -.0025), .0038, .004, .0006, nx=2, ny=1), (10, 10, 11), Q); add(hard, lie(o, .0078, .004, .0024, nx=2, ny=1), (168, 18, 16), Q)
    z_, y_ = [q_.ravel() for q_ in np.meshgrid(np.linspace(-.13, .16, 12), np.linspace(-.255, -.150, 7))]; Mp = lambda z, y: np.stack([1+0*z, z, y+.2, z*z, z*(y+.2), (y+.2)**2, z**3, z*z*(y+.2)], -1); cp = np.linalg.lstsq(Mp(z_, y_), X0(z_, y_), rcond=None)[0]; upp = float(np.clip(np.percentile(Mp(z_, y_)@cp-X0(z_, y_), 97), 0, .012)); X = lambda z, y: Mp(*np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float)))@cp-upp
    o = poly([(-.132, -.176), (.120, -.146), (.160, -.156), (.120, -.215), (.040, -.248), (-.110, -.258), (-.132, -.240)], .022, 3); add(hard, lie(o, .0040, .016, .0010, nx=9, ny=4), (14, 14, 15), Q, 60); X = X0                     # the map pocket, on a smooth plate of its own
    yl = lambda z: float(np.interp(z, [-.25, -.10, .10, .30], [-.118, -.105, -.072, -.050]))
    f = lambda z, dx=0, up_=0: Fr.look((.7075+dx, yl(z)+.0052+up_, z), (-.05, 1, (yl(z-.05)-yl(z+.05))/.1), (0, 0, -1))
    if driver:                                                                               # keys on the arm rest: two windows, locks, the round mirror knob in front; behind them the slot to pull the door
        add(hard, plate(rect(.050, .150, .008, 2), .010, .002), (20, 20, 22), f(-.045)); r2 = f(-.045)
        for x, y in ((-.0115, -.020), (.0115, -.020)): add(hard, bar(.0170, .0270, .007, .0022), (34, 34, 37), r2.at(x, y, .0058)); add(hard, bar(.0075, .0009, .0003, faces='F'), (168, 169, 171), r2.at(x, y-.004, .0062)); add(hard, bar(.0009, .0075, .0003, faces='F'), (168, 169, 171), r2.at(x, y+.005, .0062))
        for x, y in ((-.0115, .012), (.0115, .012)): add(hard, bar(.0155, .0140, .006, .0018), (34, 34, 37), r2.at(x, y, .0044)); add(hard, bar(.0055, .0010, .0003, faces='F'), (168, 169, 171), r2.at(x, y, .0048))
        knob(c, r2.at(0, .0480, .0012), .0095, .0120, part=hard, mark=None, n=13); add(hard, bar(.0014, .006, .0004, faces='F'), (190, 191, 193), r2.at(0, .0530, .0136)); sl = f(.105, .001); add(hard, plate(rect(.036, .105, .014, 3), .008, .002), (12, 12, 13), sl.at(0, 0, .0026))
    else:
        add(hard, plate(rect(.034, .150, .014, 3), .008, .002), (12, 12, 13), f(.045, .008).at(0, 0, .0026)); a, b = A(-.190, .078), A(-.040, -.118); d = unit(b-a); w_ = .0155                                                                                       # the long silver bar
        L_ = float(np.linalg.norm(b-a)); q3 = lambda t: A(0, (a+d*t)[1], (a+d*t)[0]); x0_, x1_ = float(X(*a)), float(X(*b)); ln = lambda t: x0_+(x1_-x0_)*t/L_; ts_ = np.linspace(.02, L_-.02, 9); off = .022+max(0., float(np.max([ln(t)-X(*(a+d*t)) for t in ts_]))); pa = np.array([q3(t)+[x_, 0, 0] for t, x_ in ((-.004, x0_+.006), (.001, x0_-.4*off), (.014, ln(.014)-off*.92), (.040, ln(.040)-off), (L_/2, ln(L_/2)-off-.002), (L_-.040, ln(L_-.04)-off), (L_-.014, ln(L_-.014)-off*.92), (L_-.001, x1_-.4*off), (L_+.004, x1_+.006))]); pa = spline(pa, 16); nn = A(-1, 0, 0); add(D+'.Hard', sweep(pa, rect(.0085, .036, .0035, 2), np.cross(A(0, d[1], d[0]), nn)), SILVER, None, 40)
        for t in (.050, .080, L_-.080, L_-.050): q = a+d*t; add(hard, lathe([(0, .0006), (.0032, .0006), (.0040, -.0004)], 10), (92, 93, 96), Fr.look((ln(t)-off-.0062, q[1], q[0]), (-1, 0, 0)))
    # what stays of the old door: the sill strip under the glass, the mirror triangle, the outer edge
    pre = 'DR' if s*c.side > 0 else 'DL'; c.m = 1
    p = car.P[pre+'__Body_Cabin']; l = comps(p); keep = np.zeros(len(p), bool)
    for i in range(l.max()+1):
        m_ = l == i; v = p[m_].reshape(-1, 3); lo, hi = v.min(0), v.max(0); keep[m_] = (lo[1] > .22 and hi[2] > .5) or (lo[1] > .24 and hi[1] > .38)
    c.raw(hard, p[keep], (20, 20, 22), 40, 'old'); sg = s*c.side; c.add(hard, lathe([(0, .0012), (.0125, .0006), (.0165, .0022), (.0190, .0020), (.0200, -.002)], 20), (24, 24, 26), Fr.look((sg*.7075, .2905, -.3290), (-sg*.93, .20, .32)))
    for part in ('Body_Leather', 'Body_Leather2'): p = car.P[pre+'__'+part]; ax = np.abs(p[..., 0]); m_ = (ax.min(1) > .803); c.raw(hard, p[m_], (24, 24, 26), 40, 'old')
