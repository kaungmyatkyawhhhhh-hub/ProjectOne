"""The shell of the lexis_lx570: light warm-grey lining and pillars with their handles, belts, sun roof, visors, mirror, the sides of the boot and its carpet, the tailgate's trim."""
from lexis_lx570_base import *
from lexis_lx570_doors import zend
from lexis_lx570_shell2 import top, boot_side, boot
def shell(c, car):
    add = c.add; xs = (0, .20, .39, .43, .55, .62, .660, .680); dy = (0, -.001, -.004, -.006, -.016, -.030, -.052, -.080); zs = A(-.470, -.40, -.30, -.200, -.03, .15, .330, .60, .90, 1.20, 1.50, 1.75, 1.90, 2.00, 2.06); y0 = A(.735, .768, .794, .806, .820, .828, .832, .856, .864, .866, .864, .860, .850, .826, .792)
    X = [-v for v in xs[:0:-1]]+list(xs); d = list(dy[:0:-1])+list(dy); wx = lambda z: np.interp(z, [-.47, -.30, 0, 1.6, 2.06], [.985, 1, 1, .99, .95]); G = np.array([[[x*wx(z), y+q*(.6 if z < -.35 else 1), z] for x, q in zip(X, d)] for z, y in zip(zs, y0)]); g = facing(skin(G, [inside(x=(-.392, .392), z=(-.201, .331))]), (0, -1, 0)); add('Suede', g, tone(g[0], ROOF, .05, .3, 3), crease=60)
    # the sun roof: a dark frame, tinted glass a little higher
    G = lambda k, dy_: np.array([(x*.39, float(np.interp(z, zs, y0))-.003+dy_, z) for x, z in [(a*k, b) for a, b in ((-1, -.200+(1-k)*.4), (1, -.200+(1-k)*.4), (1, .330-(1-k)*.4), (-1, .330-(1-k)*.4))]]); 
    for a, b, col, p in ((G(1.015, 0), G(.97, -.0035), ROOF2, 'Suede'), (G(.97, -.0035), G(.965, .004), (20, 20, 22), 'Hard'), (G(.965, .004), G(.90, .0045), (20, 20, 22), 'Hard')):
        q = facing(grid(np.array([np.r_[a, a[:1]], np.r_[b, b[:1]]])), (0, -1, 0)); add(p, q, col, crease=30)
    g = G(.90, .0045); add('Detail', facing(grid(np.array([[g[0], g[1]], [g[3], g[2]]])), (0, -1, 0)), sw='glass')
    for s in (-1, 1): pillars(c, s); boot_side(c, s)
    top(c); boot(c)
    g = car.P['SeeThrough_Window']; l = comps(g)
    for i in range(l.max()+1):
        v = g[l == i].reshape(-1, 3); m = v.mean(0)
        if np.ptp(v[:, 0]) > .8 and (m[2] < -.4 or m[2] > 1.9): c.glass_band(g[l == i], width=.014 if m[2] < 0 else .010, step=.16)
def strip(c, s, rows, col, part='Suede', out=None): c.add(part, facing(grid(np.array([[[s*x, y, z] for x, z in r] for y, r in rows])), out or (-s, 0, 0)), col, crease=55)
def pillars(c, s):
    add = c.add; a = np.array([(.262, -.900, .765), (.32, -.850, .757), (.42, -.775, .742), (.52, -.690, .722), (.62, -.600, .695), (.70, -.510, .672), (.745, -.430, .655)])
    strip(c, s, [(y, ((x-.070, z-.020), (x-.066, z+.010), (x-.044, z+.034), (x-.012, z+.050), (x+.010, z+.062))) for y, z, x in a], ROOF, out=(-s, 0, .6))
    P = np.array([(x-.040, y, z+.030) for y, z, x in a[1:6]]); P[1:4] += A(-.034, 0, .020); P[0] += A(-.010, 0, 0); P[-1] += A(-.010, 0, 0); add('Suede', sweep(spline(P*[s, 1, 1], 12), circle(1, 10)*[.0120, .0165], (0, 0, 1)), ROOF2, None, 60)      # the big handle
    f = Fr.look((s*.690, .300, -.870), (-s*.5, .25, 1)); add('Suede', plate(rect(.062, .064, .020, 3), .024, .008, seg=2), ROOF2, f.at(0, 0, .012), 60); lay(c, 'Hard', circle(.021, 16), f, .0170, .004, .0010, (60, 58, 56), seg=1)
    # over the doors
    G = np.array([[[s*x, y, z] for x, y in ((h+.030, v-.010), (h+.004, v-.012), (h-.012, v+.004), (h-.010, v+.034))] for z, h, v in ((-.400, .660, .705), (-.20, .672, .735), (.06, .676, .752), (.50, .676, .760), (.95, .672, .760), (1.12, .668, .756))]); add('Suede', facing(grid(G), (-s, -.4, 0)), ROOF2, crease=55)
    mid = ((-.470, .716), (-.10, .716), (.20, .716), (.28, .712)); up_ = ((.284, .712), (.45, .690), (.62, .655), (.78, .628)); bow_ = lambda x: ((x+.030, .066), (x+.004, .070), (x-.006, .084), (x-.006, .186), (x+.004, .200), (x+.030, .206)); strip(c, s, [(y, bow_(x)) for y, x in mid], SOFT, 'Leather'); strip(c, s, [(y, bow_(x)) for y, x in up_], ROOF)
    rear_ = lambda x, z: ((x+.030, z-.002), (x+.004, z), (x-.008, z+.014), (x-.008, z+.085), (x+.012, z+.110), (x+.080, z+.116)); strip(c, s, [(y, rear_(x, 1.066)) for y, x in ((.284, .706), (.45, .684), (.62, .650), (.78, .628))], ROOF); strip(c, s, [(y, ((x+.030, z), (x, z+.004), (x-.006, z+.016), (x-.006, 1.180), (x+.09, 1.190))) for y, x, z in ((-.05, .712, .850), (.05, .712, .912), (.15, .712, .985), (.284, .706, 1.050))], SOFT, 'Leather')
    # belts
    f = Fr.look((s*.6480, .640, .135), (-s, -.10, 0)); lay(c, 'Suede', rect(.056, .150, .010, 3), f, .0100, .008, .0030, ROOF2); add('Hard', rbox(.066, .026, .020, .006), (18, 18, 20), f.at(0, .010, .024)); belt(c, [(s*.622, .650, .137), (s*.640, .52, .142), (s*.664, .34, .146), (s*.680, .10, .148), (s*.686, -.12, .148), (s*.690, -.36, .148)], .046, (40, 40, 43), nrm=(-s, 0, 0)); add('Hard', rbox(.056, .022, .020, .004), (18, 18, 20), Fr.look((s*.6740, .20, .147), (-s, 0, 0))); add('Detail', plate(rect(.024, .040, .004, 2), .003, .0008), fr=Fr.look((s*.6640, .166, .147), (-s, 0, 0)), sw='satin')
    f = Fr.look((s*.638, .640, 1.125), (-s, 0, -.2)); add('Hard', rbox(.060, .026, .020, .006), (18, 18, 20), f.at(0, 0, .010)); belt(c, [(s*.622, .640, 1.110), (s*.640, .46, 1.095), (s*.655, .28, 1.050), (s*.655, .05, .985), (s*.650, -.10, .950)], .046, (40, 40, 43), nrm=(-s, 0, -.5))
    for z in (-.120, .620): e_ = np.array([(s*.640, .812, z-.105), (s*.622, .806, z-.090), (s*.612, .800, z-.065), (s*.612, .800, z+.065), (s*.622, .806, z+.090), (s*.640, .812, z+.105)])+A(0, .012 if z > 0 else -.012, 0); add('Suede', sweep(spline(e_, 11), circle(1, 8)*[.0085, .0115], (0, 1, 0)), ROOF2, None, 60)
