"""The shell of the lexis_lx570: light warm-grey lining and pillars with their handles, belts, sun roof, visors, mirror, the sides of the boot and its carpet, the tailgate's trim."""
from lexis_lx570_base import *
from lexis_lx570_doors import zend
from lexis_lx570_shell2 import top, boot_side, boot
def shell(c, car):
    add = c.add; xs = (0, .20, .39, .43, .490, .520, .536, .544); dy = (0, -.001, -.004, -.006, -.012, -.022, -.038, -.060); zs = A(-.470, -.40, -.30, -.200, -.03, .15, .330, .350, .60, .90, 1.20, 1.50, 1.75, 1.90, 2.00, 2.06); y0 = A(.735, .768, .794, .806, .820, .828, .832, .8345, .856, .864, .866, .864, .860, .850, .826, .792)
    X = [-v for v in xs[:0:-1]]+list(xs); d = list(dy[:0:-1])+list(dy); wx = lambda x, z: x+np.sign(x)*smooth(.43, .544, abs(x))*np.interp(z, [-.47, -.30, -.15, 1.02, 1.16, 1.75, 2.06], [.05, .055, 0, 0, .110, .105, .07]); G = np.array([[[wx(x, z), y+q*(1.3 if z < -.35 else 1), z] for x, q in zip(X, d)] for z, y in zip(zs, y0)]); g = facing(skin(G, [inside(x=(-.392, .392), z=(-.201, .331))]), (0, -1, 0)); add('Suede', g, ROOF, crease=60)
    # the sun roof: a dark frame, tinted glass a little higher
    G = lambda k, dy_: np.array([(x*.39, float(np.interp(z, zs, y0))-.003+dy_, z) for x, z in [(a*k, b) for a, b in ((-1, -.200+(1-k)*.4), (1, -.200+(1-k)*.4), (1, .330-(1-k)*.4), (-1, .330-(1-k)*.4))]]); 
    for a, b, col, p in ((G(1.015, 0), G(.97, -.0035), ROOF2, 'Suede'), (G(.97, -.0035), G(.965, .004), (21, 20, 19), 'Hard'), (G(.965, .004), G(.90, .0045), (21, 20, 19), 'Hard')):
        q = facing(grid(np.array([np.r_[a, a[:1]], np.r_[b, b[:1]]])), (0, -1, 0)); add(p, q, col, crease=30)
    g = G(.90, .0045); add('Detail', facing(grid(np.array([[g[0], g[1]], [g[3], g[2]]])), (0, -1, 0)), sw='glass')
    for s in (-1, 1): pillars(c, s); boot_side(c, s)
    for s in (-1, 1):                                                                        # the slot the windows sink into, closed
        for zz, yy in ((np.linspace(-.60, .05, 5), lambda z: np.interp(z, (-.7, -.5, -.3, .05), (.249, .254, .265, .281))), (np.linspace(.30, .98, 5), lambda z: np.interp(z, (.3, 1.), (.288, .313)))): add('Door_%s.Detail' % (('L' if s < 0 else 'R')+('2' if zz[0] > 0 else '')), facing(grid(np.array([[[s*x, float(yy(z)), z] for x in (.728, .834)] for z in zz])), (0, 1, 0)), sw='black')
    top(c); boot(c); hatch(c)
    g = car.P['SeeThrough_Window']; l = comps(g)
    for i in range(l.max()+1):
        v = g[l == i].reshape(-1, 3); m = v.mean(0)
        if np.ptp(v[:, 0]) > .8 and (m[2] < -.4 or m[2] > 1.9): c.glass_band(g[l == i], width=.034 if m[2] < 0 else .016, side=.014 if m[2] < 0 else None, off=.0190, step=.16)
        elif m[2] > 1 and np.ptp(v[:, 2]) > .5: c.glass_band(g[l == i], width=.024, off=.0155, step=.14)
def strip(c, s, rows, col, part='Hard', out=None): c.add(part, facing(grid(np.array([[[s*x, y, z] for x, z in r] for y, r in rows])), out or (-s, 0, 0)), col, crease=55)
def hatch(c):
    """The dark frame round the rear window, on the inside of the tailgate: it lies 5 cm in front of the glass and turns out to it."""
    zg = lambda y: np.interp(y, [.35, .82], [2.400, 2.070]); I = A((-.42, .752), (0, .757), (.42, .752), (.478, .690), (.492, .62), (.545, .50), (.565, .435), (.545, .402), (0, .392), (-.545, .402), (-.565, .435), (-.545, .50), (-.492, .62), (-.478, .690)); O_ = A((-.585, .800), (0, .806), (.585, .800), (.655, .735), (.680, .64), (.715, .50), (.735, .40), (.745, .262), (0, .262), (-.745, .262), (-.735, .40), (-.715, .50), (-.680, .64), (-.655, .735)); put = lambda P, d: np.c_[P[:, 0], P[:, 1], zg(P[:, 1])-d]; mid = I*.90+O_*.10
    G = np.array([put(O_, .040), put(mid, .050), put(I*.985+O_*.015, .046), put(I, .038), put(I, .012)]); G = np.concatenate([G, G[:, :1]], 1); c.add('Hard', facing(grid(G), (0, -.3, -1)), SOFT, crease=50)
def pillars(c, s):
    add = c.add; a = np.array([(.262, -.900, .765), (.32, -.850, .757), (.42, -.775, .728), (.52, -.690, .702), (.62, -.600, .672), (.70, -.510, .650), (.745, -.430, .632)])
    strip(c, s, [(y, ((x-.070, z-.020), (x-.066, z+.010), (x-.044, z+.034), (x-.012, z+.050), (x+.010, z+.062))) for y, z, x in a], ROOF, out=(-s, 0, .6))
    P = np.array([(x-.040, y, z+.030) for y, z, x in a[1:6]]); P[1:4] += A(-.034, 0, .020); P[0] += A(-.010, 0, 0); P[-1] += A(-.010, 0, 0); add('Hard', sweep(spline(P*[s, 1, 1], 12), circle(1, 10)*[.0120, .0165], (0, 0, 1)), ROOF2, None, 60)      # the big handle
    f = Fr.look((s*.690, .300, -.870), (-s*.5, .25, 1)); add('Hard', plate(rect(.062, .064, .020, 3), .024, .008, seg=2), ROOF2, f.at(0, 0, .012), 60); lay(c, 'Hard', circle(.021, 16), f, .0170, .004, .0010, (60, 58, 56), seg=1)
    # over the doors
    G = np.array([[[s*x, y, z] for x, y in ((.640 if z > -.3 else .665, v), (.580 if z > -.3 else .610, v-.004), (h+.004, v+.014), (h, v+.036), (h+.008, .014+float(np.interp(z, (-.40, -.2, 0, .3, .6, 1.12), (.735, .756, .764, .776, .800, .808)))))] for z, h, v in ((-.400, .594, .670), (-.20, .570, .690), (0, .548, .716), (.12, .546, .716), (.30, .546, .728), (.50, .546, .740), (.95, .546, .738), (1.10, .556, .700))]); add('Hard', facing(grid(G), (-s, -.4, 0)), ROOF2, crease=55)
    mid = ((-.470, .716), (-.10, .716), (.20, .716), (.28, .712)); up_ = ((.284, .710), (.45, .688), (.55, .668), (.62, .640), (.70, .600), (.765, .562)); bow_ = lambda x: ((x+.030, .066), (x+.004, .070), (x-.006, .084), (x-.006, .186), (x+.004, .200), (x+.030, .206)); wide_ = lambda x: bow_(x)[:4]+((x-.002, .262), (x+.006, .294), (x+.034, .316)); strip(c, s, [(y, bow_(x)) for y, x in mid], SOFT, 'Leather'); strip(c, s, [(y, wide_(x)) for y, x in up_], ROOF)
    rear_ = lambda x, z: ((x+.030, z-.002), (x+.004, z), (x-.008, z+.014), (x-.008, z+.085), (x+.012, z+.110), (x+.080, z+.116)); strip(c, s, [(y, rear_(x, 1.066)) for y, x in ((.284, .700), (.45, .692), (.53, .658), (.575, .624), (.66, .594), (.72, .566), (.78, .546))], ROOF); strip(c, s, [(y, ((x+.030, z), (x, z+.004), (x-.006, z+.016), (x-.006, 1.180), (x+.09, 1.190))) for y, x, z in ((-.05, .697, .850), (.05, .697, .912), (.15, .697, .985), (.284, .700, 1.050))], SOFT, 'Leather')
    # belts
    f = Fr.look((s*.6200, .640, .135), (-s, -.10, 0)); lay(c, 'Hard', rect(.056, .150, .010, 3), f, .0100, .008, .0030, ROOF2); add('Hard', rbox(.066, .026, .020, .006), (19, 18, 17), f.at(0, .010, .024)); belt(c, [(s*.594, .650, .137), (s*.630, .52, .142), (s*.664, .34, .146), (s*.680, .10, .148), (s*.686, -.12, .148), (s*.690, -.36, .148)], .046, (41, 40, 39), nrm=(-s, 0, 0)); add('Hard', rbox(.056, .022, .020, .004), (19, 18, 17), Fr.look((s*.6740, .20, .147), (-s, 0, 0))); add('Detail', plate(rect(.024, .040, .004, 2), .003, .0008), fr=Fr.look((s*.6640, .166, .147), (-s, 0, 0)), sw='satin')
    f = Fr.look((s*.594, .640, 1.125), (-s, 0, -.2)); add('Hard', rbox(.060, .026, .020, .006), (19, 18, 17), f.at(0, 0, .010)); belt(c, [(s*.574, .640, 1.110), (s*.630, .46, 1.095), (s*.655, .28, 1.050), (s*.655, .05, .985), (s*.650, -.10, .950)], .046, (41, 40, 39), nrm=(-s, 0, -.5))
    for z in (-.120, .620): e_ = np.array([(s*.548, .768, z-.105), (s*.528, .762, z-.090), (s*.518, .756, z-.065), (s*.518, .756, z+.065), (s*.528, .762, z+.090), (s*.548, .768, z+.105)])+A(0, .006 if z > 0 else -.006, 0); add('Hard', sweep(spline(e_, 9), circle(1, 6)*[.0085, .0115], (0, 1, 0)), ROOF2, None, 60)
