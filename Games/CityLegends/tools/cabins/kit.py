"""The cabin kit: every piece of an inside, set by numbers. Metres, X right, Y up, Z back, 0 = the car's root.
Design with the driver on the RIGHT (X > 0); Cabin(side=-1) mirrors all of it, pieces with writing or a fixed order (keep=True) stay readable.
c.add('Hard', shape, colour, frame) puts a shape into a part. Parts (= materials, build.py KINDS): Hard Suede Carpet Gloss Leather Detail ..., doors 'Door_R.Hard'.
In Detail, sw='chrome' gives a piece one plain colour of the picture; pic='radio' lays that drawing on its face."""
import os, sys
from geo import *
from sheet import *
A = lambda *x: np.array(x, float)

GAP = .0036                                                                                  # two faces that look the same way: at least this far apart (metres). Far out on the map corners snap to steps of 1.3 mm, faces closer than 2.7 mm flicker there
def line_():
    """The line of the design file that is being drawn (for the check's list)."""
    f = sys._getframe(1)
    while f and '/designs/' not in f.f_code.co_filename.replace('\\', '/'): f = f.f_back
    return '' if f is None else '%s:%d' % (os.path.basename(f.f_code.co_filename), f.f_lineno)
class Cabin:
    def __init__(s, cid, side=1, sheet=None): s.id, s.side, s.sheet, s.L = cid, side, sheet or Sheet(), []; s.info = {}; s.screens, s.looks, s.glass, s.warn = [], {}, None, None; s.m = 1   # m = -1: what is added now goes to the other side of the car (left doors)
    def add(s, part, g, col=(255, 255, 255), fr=None, crease=42, keep=False, sw=None, tag=''):
        """fr: a frame or a list of frames (the same piece several times)."""
        if g is None or not len(g[1]): return s
        for f in (fr if isinstance(fr, (list, tuple)) else [fr]):
            V, F = np.asarray(g[0], float), np.asarray(g[1]); U = np.asarray(g[2], float) if len(g) > 2 else np.zeros((len(V), 2)); C = np.asarray(col, float)
            if sw: U = np.broadcast_to(s.sheet.sw(sw), (len(V), 2)); C = A(255, 255, 255)
            if s.side*s.m < 0 and keep: m = A(-1, 1, 1); f = f or Fr(); f2 = Fr(f.o*m, -(f.x*m), f.y*m); V = f2(V)
            else:
                V = V if f is None else f(V)
                if s.side*s.m < 0: V = V*A(-1, 1, 1); F = F[:, ::-1]
            c = C[F] if C.ndim == 2 else np.broadcast_to(C, (len(F), 3, 3)); s.L.append(dict(part=part, p=V[F], n=normals(V, F, crease), uv=U[F], c=c.copy(), tag=tag, src=line_()))
        return s
    def raw(s, part, p, col, crease=42, tag='', n=None):
        """Triangles that are already in the car (taken over from the old model): no mirroring."""
        p = np.asarray(p, float); V = p.reshape(-1, 3); F = np.arange(len(V)).reshape(-1, 3); s.L.append(dict(part=part, p=p, n=normals(V, F, crease) if n is None else n, uv=np.zeros(p.shape[:2]+(2,)), c=np.broadcast_to(A(*col), p.shape).copy(), tag=tag, src=line_())); return s

    def glass_band(s, glass, width=.012, out=.028, off=.004, side=None, step=.07):
        """The black band along the edge of a windscreen or rear window, 4 mm inside the glass: `width` inwards on the glass, `out` outwards under the body's edge (that strip faces inwards only: nobody outside sees it), so no sky shows between the glass and the
        pillar trim. glass = the triangles of that one window (car.P['SeeThrough_Window'], one loose piece), side = another width along the pillars."""
        from scipy.interpolate import griddata
        from shapely.ops import unary_union
        p = np.asarray(glass, float); f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])
        if np.linalg.norm(f.sum(0)) < .5*np.linalg.norm(f, axis=1).sum(): p = p[f@(p.reshape(-1, 3).mean(0)-A(0, .1, .1)) > 0]      # glass with an inner and an outer side: the outer one counts, together they have no direction
        n = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]).sum(0)); m = p.reshape(-1, 3).mean(0); n = n if n@(m-A(0, .1, .1)) > 0 else -n
        x = unit(np.cross(A(0, 1, 0), n)); y = np.cross(n, x); T = lambda q: np.stack([(q-m)@x, (q-m)@y, (q-m)@n], -1); q = T(p.reshape(-1, 3)); o = unary_union([Polygon(t[:, :2]).buffer(1e-4) for t in q.reshape(-1, 3, 3)]); o = max(getattr(o, 'geoms', [o]), key=lambda g: g.area).exterior
        N = int(o.length/step); O = np.array([o.interpolate(i/N, normalized=True).coords[0] for i in range(N)]); C = np.array(o.simplify(.004).coords)[:-1]; O = np.array(sorted([tuple(v) for v in np.r_[O, C]], key=lambda v: o.project(shapely.Point(v)))); O = O[np.linalg.norm(O-np.roll(O, 1, 0), axis=1) > .012]
        d = unit(np.roll(O, -1, 0)-O); e = np.roll(d, 1, 0); sg = 1 if o.is_ccw else -1; a, b = [np.stack([-v[:, 1], v[:, 0]], 1)*sg for v in (d, e)]; w = np.array([side if side and abs(v[0]) > .6 else width for v in a]); wb = np.roll(w, 1); 
        def shift_(w, wb): return np.array([O[i]+(np.linalg.solve(np.array([a[i], b[i]]), [w[i], wb[i]]) if abs(np.linalg.det(np.array([a[i], b[i]]))) > .15 else a[i]*w[i]) for i in range(len(O))])
        I, X = shift_(w, wb), shift_(0*w-out, 0*w-out)
        def up(v): z = griddata(q[:, :2], q[:, 2], v); z = np.where(np.isnan(z), griddata(q[:, :2], q[:, 2], v, 'nearest'), z); return m+v[:, :1]*x+v[:, 1:]*y+(z-off)[:, None]*n
        U, V = up(O), up(I); Y = U+(X-O)[:, :1]*x+(X-O)[:, 1:]*y+(off-.001)*n; r = lambda v: np.roll(v, -1, 0); t, o_ = [np.concatenate([np.stack(q, 1) for q in L]) for L in (((U, r(U), r(V)), (U, r(V), V)), ((Y, r(Y), r(U)), (Y, r(U), U)))]; f = np.cross(o_[:, 1]-o_[:, 0], o_[:, 2]-o_[:, 0])@n > 0; o_[f] = o_[f][:, ::-1]; s.raw('Hard', np.concatenate([t, t[:, ::-1], o_]), (14, 14, 16), 30, 'band'); return s
    def screen(s, kind, look, fr, w, h, id=None, glass=True, **x):
        """A living display: the game draws it (client/CarScreens), the cabin only has dark sleeping glass there. fr = middle of the glass, z towards the driver, w x h metres.
        kind: screen (map, radio), seg (digital clock), needle (clock with hands), line (thin radio display), climate, dial, round, knob. look = a name from tools/moves/screens_data.py or one made with c.look().
        glass=False: your own picture is already dark there. x = more fields of the row; push = metres in front of the glass (.0036 unless you say more; never less, it flickers)."""
        n = id or dict(screen='main', seg='clock', needle='clock', line='radio').get(kind, kind); k = sum(q['id'].rstrip('0123456789') == n for q in s.screens); s.screens.append(dict(id=n+(str(k+1) if k else ''), kind=kind, look=look, fr=fr, w=w, h=h, x=dict(dict(push=GAP), **x), m=s.side*s.m))
        if glass: s.add('Detail', plate(rect(w+.003, h+.003, .001, 1), .003, .0006), fr=fr, sw='glass')
        return s
    def eye_(s): return A(*s.info['eye'])*A(s.side, 1, 1)                                     # the driver's eye on the side he sits
    def look(s, name, **k): s.looks[name] = k; return s                                       # a display's colours, fields as in screens_data.py; give it a name no other car uses
    def lamps(s, fr, w, h, gap=GAP*1000, **at):
        """The warning lamps on the car's own dial face (the game lights them: starter test, handbrake, low fuel ...). fr, w, h = the dial picture as placed (metres), name=(x mm, y mm, size mm) from the picture's upper left corner,
        gap = mm in front of the face. Only lamps the real car has. Paint nothing there: a lamp that is off is not seen. Every car whose needles are its own needs this, or it has no warning lamps at all."""
        bad = [k for k in at if k not in LAMPS]; assert not bad, 'no such lamp: %s (there are: %s)' % (bad, ', '.join(LAMPS)); assert len(at) >= 3, 'a dial has at least 3 lamps'
        for k, (x, y, z) in at.items(): assert z/2 <= x <= w*1000-z/2 and z/2 <= y <= h*1000-z/2, 'lamp %s lies outside the dial picture' % k
        s.warn = dict(fr=fr, w=w, h=h, gap=gap, at=at, m=s.side*s.m); return s
    def mirror(s, fr, **k): mirror_in(s, fr, **k); return s                                   # the inside mirror; its living picture comes with it
LAMPS = ['left', 'right', 'high', 'low', 'hand', 'brake', 'tc', 'tcoff', 'fuel', 'engine', 'battery', 'oil', 'abs', 'airbag', 'belt', 'temp']      # (Live.LAMP in client/DashGauges/Live.lua)
def on_pic(fr, w, h, x0, y0, x1, y1, z=0): """A piece of a w x h (metres) picture in fr, corners in mm from its upper left: (frame, width, height) for c.screen(kind, look, *on_pic(..)).""" ; return fr.at((x0+x1)/2000-w/2, h/2-(y0+y1)/2000, z), (x1-x0)/1000, (y1-y0)/1000
def tone(V, col, much=.10, size=.10, seed=3):
    """One colour that is not dead even: soft lighter and darker clouds (size in metres), for big plain surfaces. Give the result to add() as the colour, for the same corners."""
    V = np.asarray(V, float); g = np.random.default_rng(seed); out = np.zeros(len(V))
    for a, k in ((.65, 1.), (.35, 2.3)): d = unit(g.normal(size=(6, 3))); out += a*np.sin(V@d.T*(2*pi/size*k*.5)+g.uniform(0, 6.3, 6)).mean(1)*2
    return np.clip(np.asarray(col, float)*(1+much*np.clip(out, -1, 1))[:, None], 0, 255)
# ---------------------------------------------------------------- small things
def key(w, h, d=.004, b=.0012, uv=None, r=0): o = rect(w, h, r, 2); return plate(o, d, b, uvbox=None if uv is None else (-w/2, -h/2, w/2, h/2, *uv))
def bar(w, h, d, b=0, faces='FUDLR'):
    """A plain little box, face at z = 0, depth d; b = soft front edge."""
    if b: return key(w, h, d, b)
    x, y = w/2, h/2; P = dict(F=[(-x, -y, 0), (x, -y, 0), (x, y, 0), (-x, y, 0)], U=[(-x, y, 0), (x, y, 0), (x, y, -d), (-x, y, -d)], D=[(-x, -y, -d), (x, -y, -d), (x, -y, 0), (-x, -y, 0)], L=[(-x, -y, -d), (-x, -y, 0), (-x, y, 0), (-x, y, -d)], R=[(x, -y, 0), (x, -y, -d), (x, y, -d), (x, y, 0)], B=[(x, -y, -d), (-x, -y, -d), (-x, y, -d), (x, y, -d)])
    V = np.array([P[f] for f in faces], float).reshape(-1, 3); k = np.arange(len(faces))*4; return V, np.concatenate([np.stack([k, k+1, k+2], 1), np.stack([k, k+2, k+3], 1)])
def loft(rings, cap0=False, cap1=False, closed=True):
    """Skin through outlines (m x n x 3). Outline counter-clockwise seen from the end it grows towards."""
    R = np.asarray(rings, float); g = [flip(grid(R, cv=closed))] if closed else [grid(R)]
    for on, i, s in ((cap0, 0, 0), (cap1, -1, 1)):
        if on: c = R[i]; k = len(c); j = np.arange(k); f = np.stack([j, (j+1) % k, np.full(k, k)], 1); g.append((np.r_[c, c.mean(0)[None]], f if s else f[:, ::-1]))
    return join(*g)
def ring3(o, z): o = np.asarray(o, float); return np.c_[o, np.broadcast_to(z, len(o))]
def picture(c, name, fr, w, h, r=.002, d=.004, b=.0012, part='Detail'): c.add(part, plate(rect(w, h, r, 2), d, b, uvbox=(-w/2, -h/2, w/2, h/2, *c.sheet.uv[name])), fr=fr, keep=True); return c
def screw(c, fr, R=.004): c.add('Hard', lathe([(0, 0), (R*.8, 0), (R, -R*.3)], 8), (30, 30, 32), fr)
def recess(outer, depth, taper=0., back=True, inner=None, seg=1):
    """The inside of an opening: walls going in from z = 0 to -depth (seen from the front), with a back wall."""
    o = np.asarray(outer, float); i = inset(o, taper) if inner is None else np.asarray(inner, float); z = np.linspace(0, 1, seg+1); R = np.array([ring3(o+(i-o)*t, -depth*t) for t in z]); g = flip(grid(R, cv=True))
    return join(g, disc(i, -depth)) if back else g
def groove(c, part, path, w=.0022, d=.0015, col=(14, 14, 16), up=(0, 1, 0)): c.add(part, tube(path, w, 3, up, caps=False), col)

# ---------------------------------------------------------------- vents, knobs, radio, climate
def vent(c, fr, w, h, n=5, depth=.028, tilt=-14, vanes=3, tab=True, col=(26, 26, 29), r=.006, part='Hard', wheel=None):
    """The inside of a round-cornered air vent: slats, upright vanes behind them, a little tab. The panel around it needs a hole w x h."""
    c.add(part, recess(rect(w, h, r, 2), depth, 0), (15, 15, 17), fr); p = h/n
    for i in range(n): c.add(part, bar(w-.001, .0026, .015, faces='FUD'), col, fr.at(0, -h/2+p*(i+.5), -.0015).turn('x', tilt))
    for x in np.linspace(-w/2, w/2, vanes+2)[1:-1]: c.add(part, bar(.0018, h, .006, faces='FLR'), (18, 18, 20), fr.at(x, 0, -.018))
    if tab: c.add('Detail', key(min(.026, w*.3), .0042, .006, .0012), fr=fr.at(0, 0 if n % 2 else p/2, .0022), sw='satin')
    if wheel: c.add(part, lathe_x(.009, .005, 10), (30, 30, 32), fr.at(*wheel, -.004))
def lathe_x(R, w, n=12):
    """A little ribbed wheel you turn with a finger, axis = x."""
    g = lathe([(R*.96, w/2), (R, w/2-.0006), (R, -w/2+.0006), (R*.96, -w/2)], n); V = g[0][:, [2, 1, 0]]*[1, 1, -1]; return V, g[1]
def knob(c, fr, R=.012, h=.014, part='Hard', col=(34, 34, 37), ridge=True, mark='white', n=20):
    """A turning knob with a grip and a line that shows where it points (up)."""
    pr = [(0, h), (R*.72, h), (R*.86, h*.93), (R*.9, h*.8), (R*.93, h*.12), (R*1.12, 0), (R*1.12, -.002)]; g = lathe(pr, n)
    if ridge: a = np.arctan2(g[0][:, 1], g[0][:, 0]); s = (g[0][:, 2] > h*.1) & (g[0][:, 2] < h*.85); g[0][s, :2] *= (1-.05*(np.round(a[s]/(2*pi/n)) % 2))[:, None]
    c.add(part, g, col, fr, 35)
    if mark: c.add('Detail', bar(.0016, R*.5, .001), fr=fr.at(0, R*.5, h+.0012), sw=mark)
def lighter(c, fr, R=.0135):
    """The round cigarette lighter in its ring."""
    c.add('Hard', lathe([(R*1.28, 0), (R*1.42, .001), (R*1.5, -.003)], 20), (24, 24, 26), fr); c.add('Hard', lathe([(R*1.28, -.012), (R*1.28, 0)], 20), (12, 12, 13), fr)
    c.add('Detail', lathe([(0, .0083), (R*.86, .0083), (R*.95, .0072), (R, .003), (R, -.012)], 20), fr=fr, sw='satin'); c.add('Detail', lathe([(0, .0099), (R*.7, .0099), (R*.74, .0094)], 16), fr=fr, sw='key')
def din(c, fr, pic, w=.178, h=.1, keys=(), lip=.004, col=(17, 17, 19)):
    """A radio or a panel of 1 or 2 DIN with its picture; keys = [(x mm, y mm, w, h)...] from the upper left: real buttons cut out of the picture and set forward."""
    u0, v0, u1, v1 = c.sheet.uv[pic]; c.add('Detail', plate(rect(w, h, .003, 2), .012, .0015, uvbox=(-w/2, -h/2, w/2, h/2, u0, v0, u1, v1)), fr=fr.at(0, 0, lip), keep=True)
    for x, y, a, b in keys:
        a, b, x, y = a/1000, b/1000, x/1000, y/1000; q = (u0+x/w*(u1-u0), v1-(y+b)/h*(v1-v0), u0+(x+a)/w*(u1-u0), v1-y/h*(v1-v0)); c.add('Detail', shift(key(a, b, .003, .0009, q), x+a/2-w/2, h/2-y-b/2, lip+.0038), fr=fr, keep=True)

# ---------------------------------------------------------------- steering wheel and column
def steering(c, fr, R=.1875, grip=.0155, part='Wheel', spokes=3, pad=None, col=(33, 33, 36), padcol=(43, 44, 49), n=54, m=10, dish=.03, stitch=60, thumb=True, buttons=(), lid=False, wear=0., padpart=None):
    """fr: middle of the rim, z towards the driver. spokes 3 (9, 3, 6 o'clock) or 4; pad = outline of the airbag cover in parts of R (None = the usual shield); thin wheels: grip .011, thick .017.
    lid = the seam round the airbag lid and two small horn marks. wear 0..1 = the rim rubbed lighter at 10 and 2. padpart='Pad' = the middle as a part of its own with grained plastic (one part more)."""
    a = np.linspace(0, 2*pi, n, endpoint=False); t = np.linspace(0, 2*pi, m, endpoint=False); bump = np.zeros(n)
    if thumb:
        for q in (rad(28), rad(152)): bump += .13*np.exp(-((a-q+pi) % (2*pi)-pi)**2/.022)
    G = grip*(1+bump)[:, None]; inn = (np.cos(t) < -.99)*.0014                                   # the sewn seam runs along the inside
    rr = R-grip+G*np.cos(t)*.94+inn; zz = G*np.sin(t)*1.06; P = np.stack([rr*np.cos(a)[:, None], rr*np.sin(a)[:, None], zz], -1); g = grid(P, cu=True, cv=True)
    if wear: V = g[0]; q = np.arctan2(V[:, 1], V[:, 0]); k = sum(np.exp(-((q-rad(x))/rad(17))**2) for x in (33, 147))*np.clip(.45+V[:, 2]/grip*.75, 0, 1)*wear; rim = A(*col)*(1-k[:, None])+A(*col)*[1.85, 1.80, 1.74]*k[:, None]
    c.add(part, g, rim if wear else col, fr)
    if stitch:
        for i in range(stitch):
            q = 2*pi*(i+.5)/stitch; ri = R-2*grip+.0009
            c.add(part, bar(.0052, .0011, .0008, faces='F'), (92, 93, 97), Fr(fr([ri*np.cos(q), ri*np.sin(q), .0004]), -np.cos(q)*0*fr.x+(-np.sin(q)*fr.x+np.cos(q)*fr.y)*.93+fr.z*(.37 if i % 2 else -.37), fr.z))
    O = np.array(pad if pad is not None else [(-.63, .0), (-.60, .19), (-.44, .275), (-.22, .325), (0, .34), (.22, .325), (.44, .275), (.60, .19), (.63, .0), (.50, -.13), (.38, -.27), (.295, -.45), (.262, -.62), (-.262, -.62), (-.295, -.45), (-.38, -.27), (-.50, -.13)])*R; O = poly(O, [.018, .03, .05, .05, .05, .05, .05, .03, .018, .04, .05, .04, .008, .008, .04, .05, .04] if pad is None else .02, 2)
    z0 = -dish; dome = lambda V: z0+.030*np.sqrt(np.clip(1-((V[:, 0]/(R*.86))**2+((V[:, 1]+.1*R)/(R*.95))**2), .02, 1))+.0028*smooth(.40*R, .30*R, np.hypot(V[:, 0], V[:, 1])); rings = []
    ctr = A(0, .0*R)
    for k, dz in ((1, -.022), (1, -.006), (.988, -.0016), (.955, 0), (.82, 0), (.68, 0), (.54, 0), (.42, 0), (.22, 0)): q = ctr+(O-ctr)*k; rings.append(np.c_[q, dome(q)+dz])
    pp = padpart or part; c.add(pp, loft(rings, cap1=True), padcol, fr, 50)
    if lid:
        q = O*.83; q = cuts(q, xs=np.linspace(-.5*R, .5*R, 9), ys=np.linspace(-.45*R, .2*R, 7)); up = dome(q); c.add(pp, tube(np.c_[q, up+.0001], .0008, 4, (0, 0, 1), closed=True), A(*padcol)*.42, fr)
        for s in (-1, 1):                                                                    # a little trumpet left and right, pressed into the lid
            o = np.array([s*.40*R, -.035*R]); e = .002; z = lambda x, y: float(dome(np.array([[x, y]]))[0]); n = unit(A(-(z(o[0]+e, o[1])-z(o[0]-e, o[1]))/2/e, -(z(o[0], o[1]+e)-z(o[0], o[1]-e))/2/e, 1)); f = Fr.look(fr(A(*o, z(*o)+.0009)), fr.x*n[0]+fr.y*n[1]+fr.z*n[2], fr.y)
            c.add(pp, plate(poly([(-.0052, -.0014), (-.0022, -.0014), (.0024, -.0044), (.0024, .0044), (-.0022, .0014), (-.0052, .0014)]), .0012, .0002), A(*padcol)*2.1, f, keep=True); [c.add(pp, tube(np.stack([.0024+r*np.cos(t), r*np.sin(t), 0*t-.0002], 1), .0003, 3, (0, 0, 1)), A(*padcol)*2.1, f, keep=True) for r in (.0030, .0050) for t in [np.linspace(-.7, .7, 5)]]
    ends = {3: ((180, .25, .27), (0, .25, .27), (270, .52, .50)), 4: ((196, .2, .16), (-16, .2, .16), (238, .16, .16), (302, .16, .16)), 5: ()}[spokes] if isinstance(spokes, int) else spokes
    for ang, w0, w1 in ends:                                                                 # leather arms: broad at the rim, tucked under the pad
        q = rad(ang); u, v = A(np.cos(q), np.sin(q)), A(-np.sin(q), np.cos(q)); off = (.10 if spokes == 3 and ang in (0, 180) else 0)*R; rg = []
        for k, w, th, z in ((.45, w0, .013, z0+.0065), (.63, w0, .013, z0+.0055), (.73, w1*.97, .0125, z0*.5), (.83, w1*1.16, .0125, z0*.2), (.93, w1*1.7, .012, z0*.04)):
            e = np.linspace(0, 2*pi, 16, endpoint=False); ce, se = np.cos(e), np.sin(e); wx = np.sign(ce)*np.abs(ce)**.6*w*R/2; wz = np.sign(se)*np.abs(se)**.75*th; mid = u*k*R+A(0, off*(1 if k < .7 else .8)); rg.append(np.c_[mid+wx[:, None]*v, z+wz])
        c.add(part, flip(grid(np.array(rg), cv=True)), col, fr, 60)                          # (without flip the arms look inwards: you see through them)
    for x, y, w, h, pic in buttons: c.add('Wheel', key(w, h, .004), (28, 28, 30), fr.at(x, y, z0+.02))
    c.add(part, lathe([(.034, z0-.012), (.042, z0-.03), (.044, z0-.05)], 18), (22, 22, 24), fr)
def column(c, fr, L=.2, w=.105, h=.095, col=(38, 39, 43), left=None, right=None, stalk=.135, reach=-.055):
    """The cover behind the wheel with its two stalks. fr = the wheel's frame. left/right = picture names for the stalk ends."""
    o = lambda k, dy, z: ring3(rect(w*k, h*k, .024*k, 3)+[0, dy], z)
    c.add('Hard', loft([o(.9, -.012, -L), o(1, -.012, -.09), o(1, -.012, reach-.003), o(.93, -.012, reach)], cap1=True), col, fr, 45); c.add('Hard', loft([o(1.012, -.0125, -.0925), o(1.012, -.0125, -.0905)]), (12, 12, 13), fr)
    for sx, pic in ((-1, left), (1, right)):
        a, b = A(sx*w*.42, .014, reach-.022), A(sx*(w*.42+stalk), .03, reach-.012); d = unit(b-a); P = [a+(b-a)*t for t in (0, .55, .6, .97, 1.)]; k = [.0062, .0062, .0092, .0098, .0075]
        c.add('Hard', sweep(np.array([fr(p) for p in P]), circle(1, 10), fr.y, scale=np.array([(q, q*.8) for q in k])), (26, 26, 28), None, 40)
        if pic: f = Fr(fr(a+(b-a)*.79+A(0, 0, .0114)), fr.x*d[0]*sx+fr.y*d[1]*sx, fr.y); c.add('Detail', plate(rect(.036, .011, .002, 1), .002, .0004, uvbox=(-.018, -.0055, .018, .0055, *c.sheet.uv[pic])), fr=f, keep=True)
def ignition(c, fr, R=.0235, pic=None):
    """The round key barrel with its collar, key in it."""
    c.add('Hard', lathe([(R*1.02, .012), (R*1.3, .012), (R*1.45, .006), (R*1.5, -.012)], 24), (36, 37, 41), fr); c.add('Detail' if pic else 'Hard', disc(circle(R*1.02, 20), .0105)+((circle(.5, 20)*[1, 1]*[c.sheet.uv[pic][2]-c.sheet.uv[pic][0], c.sheet.uv[pic][3]-c.sheet.uv[pic][1]]+[(c.sheet.uv[pic][0]+c.sheet.uv[pic][2])/2, (c.sheet.uv[pic][1]+c.sheet.uv[pic][3])/2],) if pic else ()), (255, 255, 255) if pic else (24, 24, 26), fr, keep=bool(pic))
    c.add('Detail', lathe([(0, .0165), (R*.5, .0165), (R*.56, .015), (R*.58, .0106)], 18), fr=fr, sw='satin'); c.add('Detail', bar(.0026, .021, .026, faces='FLRUD'), fr=fr.at(0, 0, .036).turn('z', -20), sw='satin'); c.add('Hard', bar(.006, .024, .018, .002), (18, 18, 20), fr.at(0, 0, .052).turn('z', -20))

# ---------------------------------------------------------------- between the seats and at the feet
def boot(base, top, h, folds=5, rings=9, n=32, wave=.0045, seed=1):
    """A sewn leather boot: base outline (n x 2, local x/y), top ring (x, y, radius), h high along z. Folds hang around it."""
    g = np.random.default_rng(seed); t = np.linspace(0, 1, rings); a = np.linspace(0, 2*pi, n, endpoint=False); L = LineString(np.r_[base, base[:1]]); ctr = base.mean(0); b = []
    for q in a: p = Polygon(base).exterior.intersection(LineString([ctr, ctr+A(np.cos(q), np.sin(q))*1.])); b.append(np.array(p.coords[0]) if p.geom_type == 'Point' else ctr)
    b = np.array(b); T = A(*top[:2])+np.stack([np.cos(a), np.sin(a)], 1)*top[2]; R = []
    for i, s in enumerate(t):
        k = s**.62; q = b*(1-k)+T*k; w = np.sin(pi*min(1, s*1.05))*wave; d = unit(q-(ctr*(1-k)+A(*top[:2])*k)); q = q+d*(w*(1.6*np.sin(a*folds+s*4+.7)+1.1*np.sin(pi*2.6*s+np.sin(a*2)*1.2))[:, None]); R.append(np.c_[q, h*(s**.9)+.0025*np.sin(a*3+s*7)*np.sin(pi*s)])
    return loft(np.array(R))
def gear_manual(c, fr, h=.17, pic=None, part='GearLever', R=.0215, base=None, col=(28, 28, 31), lean=(0, 0), knobtop=.055):
    """fr = middle of the boot's base, z up out of the console, y forward. Boot stays (Leather), the lever with its knob is a part of its own."""
    base = rect(.082, .1, .014, 3) if base is None else base; c.add('Leather', boot(base, (lean[0], lean[1], .0125), h*.55), (27, 27, 30), fr, 75); d = unit(A(lean[0]*1.5, lean[1]*1.5, h*.55)); k = Fr(fr([lean[0], lean[1], h*.5]), fr.x, fr.y)
    c.add('Leather', loft([ring3(circle(.0158, 14)+[lean[0], lean[1]], h*.53), ring3(circle(.0150, 14)+[lean[0], lean[1]], h*.6), ring3(circle(.0115, 14)+[lean[0], lean[1]], h*.615)]), (20, 20, 22), fr); c.add(part, tube([k([0, 0, 0]), k([0, 0, h*.5-knobtop+.012])], .0062, 10, k.y, caps=False), (120, 121, 124))
    H = h*.5; pr = [(0, H), (R*.62, H-.0004), (R*.86, H-.003), (R, H-.010), (R*.98, H-.022), (R*.78, H-.036), (R*.56, H-.047), (R*.5, H-knobtop), (R*.3, H-knobtop)]; c.add(part, lathe(pr, 22), col, k, 60)
    if pic: u = c.sheet.uv[pic]; g = disc(circle(R*.6, 20)); o = g[0]; c.add('Detail', g+(np.stack([u[0]+(o[:, 0]/(R*1.2)+.5)*(u[2]-u[0]), u[1]+(o[:, 1]/(R*1.2)+.5)*(u[3]-u[1])], 1),), fr=k.at(0, 0, H+.0034), keep=True, tag='lever'); c.add(part, lathe([(R*.6, H+.0034), (R*.66, H+.0024), (R*.70, H-.003)], 20), col, k, 60)
def gear_auto(c, fr, w=.075, l=.16, pic=None, part='GearLever', h=.1, slot=.012, at=.3, col=(28, 28, 31)):
    """A straight automatic gate: gloss plate with a slot, the letters beside it (pic), a T-shaped lever with a button. y forward, at = where the lever stands (0 back .. 1 front)."""
    o = rect(w, l, .012, 3); s = rect(slot, l*.78, slot*.49, 3, -w*.12, 0); c.add('Detail', plate(o, .006, .0015, [(s, .02, .001)], uvbox=(-w/2, -l/2, w/2, l/2, *c.sheet.uv[pic]) if pic else None), fr=fr.at(0, 0, .004), keep=True, sw=None if pic else 'gloss'); c.add('Hard', recess(s, .02, 0), (8, 8, 9), fr)
    y = (at-.5)*l*.74; k = fr.at(-w*.12, y, 0); c.add(part, tube([k([0, 0, -.012]), k([0, 0, h*.62])], .005, 8, k.y, caps=False), (150, 151, 154)); q = Fr(k([0, 0, h*.62]), k.x, k.y); e = [(.012, .017), (.0165, .022), (.02, .028), (.021, .031), (.018, .029), (.009, .016)]; z = (0, .008, .018, .03, .04, .046)
    c.add(part, loft([ring3(circle(a, 18, ry=b), zz) for (a, b), zz in zip(e, z)], cap1=True), col, q, 60); c.add('Detail', key(.008, .012, .004, .001), fr=Fr(q([-.0205, .004, .026]), q.y, q.z).turn('y', 0), sw='satin', tag='lever')
def handbrake(c, base, tip, R=.0125, up=(0, 1, 0), col=(27, 27, 30)):
    """base = where it leaves the console, tip = end of the button. A leather grip, a sewn boot, a chrome-less push button."""
    a, b = A(*base), A(*tip); d = unit(b-a); L = np.linalg.norm(b-a); q = lambda t: a+(b-a)*t
    c.add('Leather', sweep([q(t) for t in (.36, .4, .55, .8, .93, .955)], circle(1, 14), up, scale=np.array([(k, k*1.12) for k in (R*.8, R*.95, R, R*1.04, R*1.02, R*.8)])), col, None, 50); c.add('Hard', sweep([q(t) for t in (.95, .99, 1.)], circle(1, 12), up, scale=np.array([(.0062,)*2, (.0062,)*2, (.0048,)*2])), (20, 20, 22))
    n = 16; e = np.linspace(0, 2*pi, n, endpoint=False); Rg = []; f = Fr.look(a, d, up)
    for t, k in ((-.04, 1.9), (.06, 1.75), (.14, 1.95), (.2, 1.5), (.27, 1.6), (.33, 1.2), (.4, 1.12)): Rg.append(f(np.c_[np.cos(e)*R*k*(1+.05*np.sin(3*e+t*30)), np.sin(e)*R*k*1.25*(1+.04*np.cos(4*e+t*20)), np.full(n, t*L)]))
    c.add('Leather', loft(np.array(Rg)), (24, 24, 27), None, 70)
def pedal(c, part, fr, w, h, ribs=5, arm=None, col=(30, 30, 32), across=True):
    """A rubber pad, face = z. arm = the point (car) its lever goes up to."""
    c.add(part, plate(rect(w, h, .006, 2), .012, .002, bend=lambda x, y: -(y/h)**2*.012), col, fr, 50)
    for i in range(ribs):
        k = (i+.5)/ribs-.5
        if across: c.add(part, bar(w*.84, h/ribs*.42, .005, faces='FUDLR'), (22, 22, 24), fr.at(0, k*h*.9, .0060-(k*.9)**2*.012))
        else: c.add(part, bar(w/ribs*.42, h*.84, .005, faces='FUDLR'), (22, 22, 24), fr.at(k*w*.9, 0, .0060))
    if arm is not None: a = fr([0, 0, -.012]); b = A(*arm); m = (a+b)/2+A(0, -.0, -.02); c.add(part, tube([a, m, b], (np.array([[.005, .010]]*3)), 6, (0, 0, 1)), (34, 34, 36))

# ---------------------------------------------------------------- seats
def pillow(W, H, D, side=.05, sidew=.2, crown=.012, nx=20, ny=9, seams=(), edge=.02, topw=1., tilt=None, back=True, ins=None, groove_=.0035, round_=.24, corner=0., waist=0., fold=0., shape=None):
    """An upholstered cushion lying in its frame: x across, y along (0..H), z out. side/sidew: how far the side bolsters stand up and how wide (part of W).
    seams = x positions (part of W/2) with a sewn groove, fold = how deep the padding sinks towards it. corner = how round the far corners are, waist = how much narrower it starts (parts of W), shape = your own width along the height: v 0..1 -> part of W (a bucket seat's shoulders and head). Returns (front shape, its columns' x, its rows' y, index grid)."""
    X = np.unique(np.round(np.r_[np.linspace(-1, 1, nx+1), -.985, -.95, .95, .985, *[(s-.012, s, s+.012) for s in seams], *([(s-.07, s+.07) for s in seams if abs(s) < .3] if fold else [])], 4)); X = X[(np.abs(X) <= 1)]; Y = np.r_[0, .03, .1, np.linspace(.22, .82, max(2, ny-5)), .92, *((.96, .985) if corner else (.975,)), 1.]; g = np.zeros((len(Y), len(X), 3))
    for i, v in enumerate(Y):
        w = W/2*(1+(topw-1)*v**1.5)*(1-corner*(1-np.sqrt(1-np.clip((v-.80)/.2, 0, .985)**2)))*(1-waist*np.exp(-(v/.22)**2))*(1 if shape is None else shape(v)); e = np.clip(np.minimum(v, 1-v)/.16, 0, 1); round_y = np.sqrt(np.clip(1-(1-e)**2, 0, 1)); ax = np.abs(X); ex = np.clip((1-ax)/round_, 0, 1); round_x = np.sqrt(np.clip(1-(1-ex)**2, 0, 1)); b = smooth(1-sidew*1.5, 1-sidew*.55, ax)*side*np.sin(pi*np.clip(v*.9+.08, 0, 1))**.5; z = (D+b+crown*np.cos(ax*pi/2)*np.sin(pi*v))*(.35+.65*np.minimum(round_x, round_y)); z = np.where((ax >= 1) | (v <= 0) | (v >= 1), D*.3, z)
        for s in seams: z = z-groove_*(np.abs(X-s) < .004)*round_y-(fold*np.exp(-((X-s)/.045)**2)*round_y if abs(s) < .3 else 0)
        g[i] = np.stack([X*w, np.full(len(X), v*H), z], 1)
    if tilt is not None: g[..., 2] += tilt(g[..., 0], g[..., 1])
    return g, X, Y
def cushion(c, fr, W, H, D, insert=.62, col=(47, 50, 66), pic='cloth', ppm=None, seams=(.0,), backcol=None, shell=.8, row=(0, 9), part='Suede', **k):
    """pillow() in velour with its middle (|x| < insert) in the drawn cloth, and a plain back."""
    g, X, Y = pillow(W, H, D, seams=tuple(seams)+(-insert, insert), **k); m = grid(np.swapaxes(g, 0, 1)); n = len(Y); P = m[0][m[1]]; ax = np.abs(P[..., 0]).max(1); yy = P[..., 1].mean(1)
    cx = np.abs(P.mean(1)[:, 0]); lim = insert*W/2*(1+((k.get('topw', 1.)-1)*(yy/H)**1.5)); ins = (cx < lim*.995) & (yy > row[0]*H) & (yy < row[1]*H) if pic else np.zeros(len(P), bool)
    F = m[1]; c.add(part, (m[0], F[~ins]), col, fr, 60)
    if ins.any():
        u = c.sheet.uv[pic]; S = c.sheet.size_m[pic]; V = m[0]; lo = V[F[ins].ravel()].min(0); uu = (V[:, 0]-lo[0])/S[0]; vv = (V[:, 1]-lo[1])/S[1]; f = max(1., uu[F[ins].ravel()].max(), vv[F[ins].ravel()].max()); c.add('Detail', (V, F[ins], np.stack([u[0]+uu/f*(u[2]-u[0]), u[1]+vv/f*(u[3]-u[1])], 1)), (255, 255, 255), fr, 60, keep=False)
    o = np.concatenate([g[0], g[1:, -1], g[-1, ::-1][1:], g[1:-1, 0][::-1]]); inn = o.copy(); mid = o.mean(0); inn[:, :2] = mid[:2]+(o[:, :2]-mid[:2])*.93; inn[:, 2] = -D*shell; o2 = o.copy(); o2[:, 2] = -D*shell*.6; q = loft(np.array([inn, o2, o])); b = (np.r_[inn, inn.mean(0)[None]], np.stack([(np.arange(len(inn))+1) % len(inn), np.arange(len(inn)), np.full(len(inn), len(inn))], 1)); c.add(part, join(q, b), backcol or col, fr, 60)
def rails(c, b, xs, pitch, h, col=(22, 22, 24)):
    """The two seat rails, h high; their tops lie inside the leaning frame plate above them (level tops would cross it at a flat angle and flicker)."""
    for x in xs:
        V, F = bar(.035, .5, h, faces='FUDLR')[:2]; V = V.copy(); u = V[:, 2] > -1e-6; V[u, 2] = .0075+V[u, 1]*np.tan(rad(pitch)); c.add('Hard', (V, F), col, Fr(A(b[0]+x, b[1]-.155, b[2]-.2), (1, 0, 0), (0, 0, -1)))
def seat(c, base, W=.5, cush=.50, back=.60, rake=20, pitch=11, style='normal', col=(47, 50, 66), insert=.60, seams=(-.21, .21), head=True, side=None, pic='cloth', rail=True, foot=-.43, buckle=None):
    """base = the point where cushion and back meet, middle of the seat, on the seating surface. style: normal, sporty (deeper sides) or bucket (one shell, no head rest).
    rake = how far the back leans, pitch = how far the cushion's front stands up."""
    s1, s2 = side or dict(normal=(.022, .032), sporty=(.045, .06), bucket=(.07, .085))[style]; b = A(*base); f = Fr(b+A(0, -.075, .03), (1, 0, 0), unit(A(0, np.sin(rad(pitch)), -np.cos(rad(pitch))))); f = Fr(b+A(0, -.075, .03), (1, 0, 0), (0, np.sin(rad(pitch)), -np.cos(rad(pitch))))
    cushion(c, f, W, cush, .075, insert, col, pic, seams=seams, side=s1, sidew=.22, topw=.96, crown=.012, ny=9, shell=1.1, corner=.16, fold=.005, tilt=lambda x, y: -.03*np.clip((y-cush*.8)/(cush*.2), 0, 1)**2)
    k = Fr(b+A(0, -.05, -.005), (-1, 0, 0), (0, np.cos(rad(rake)), np.sin(rad(rake)))).at(0, 0, -.085); cushion(c, k, W*1.0, back, .085, insert*.98, col, pic, seams=seams, side=s2, sidew=.24, topw=.86 if style != 'bucket' else .74, crown=.02, ny=10, shell=.65, corner=.26, waist=.07, fold=.007, tilt=lambda x, y: .016*np.exp(-((y-back*.3)/.12)**2))
    if head and style != 'bucket':
        h = k.at(0, back+.075, .03).turn('x', 6); r = np.linspace(-1, 1, 6); g = []
        for v, w, d in ((-.105, .78, .55), (-.095, .90, .82), (-.055, .99, 1), (.0, 1, 1), (.05, .95, .94), (.082, .86, .78), (.1, .72, .52), (.107, .54, .22)): o = rect(.265*w, .112*d, .045*d, 3); g.append(np.stack([o[:, 0], np.full(len(o), v), -o[:, 1]+.012*np.cos(o[:, 0]/.13*1.2)], 1))
        c.add('Suede', loft(np.array(g), True, True), col, h, 60); [c.add('Detail', tube([k([x, back-.03, .03]), h([x, -.09, 0])], .0055, 8, k.z, caps=False), sw='satin') for x in (-.07, .07)]
    if rail:
        rails(c, b, (-W*.38, W*.38), pitch, b[1]-foot-.16)
        c.add('Hard', bar(W*.86, .43, .035, .008), (26, 26, 28), Fr(A(b[0], b[1]-.13, b[2]-.2), (1, 0, 0), (0, np.sin(rad(pitch)), -np.cos(rad(pitch)))))
    if buckle: q = b+A(buckle*(W/2+.018), -.045, -.03); g = Fr(q, (0, .2, -1), (0, 1, 0)) if buckle > 0 else Fr(q, (0, -.2, 1), (0, 1, 0)); c.add('Hard', rbox(.026, .075, .016, .004), (18, 18, 20), g); c.add('Detail', key(.017, .02, .003, .0008), fr=Fr(q+A(0, .0395, 0), (1, 0, 0), (0, 0, -1)), sw='red')
def belt(c, pts, w=.047, col=(34, 35, 38), part='Hard', nrm=(1, 0, 0), t=.0016): c.add(part, sweep(np.array(pts, float), rect(w, t), nrm), col, None, 60)
def bench(c, y, z, W, cush=.48, back=.56, rake=24, pitch=8, col=(47, 50, 66), pic='cloth', arm=.19, insert=.62):
    """The rear bench: two places with cloth middles, a plain middle with the armrest lid. y, z = where cushion and back meet."""
    w = (W-arm)/2; b = A(0, y, z); kb = lambda x: Fr(A(x, y-.05, z), (-1, 0, 0), (0, np.cos(rad(rake)), np.sin(rad(rake)))).at(0, 0, -.08); kc = lambda x: Fr(A(x, y-.07, z+.04), (1, 0, 0), (0, np.sin(rad(pitch)), -np.cos(rad(pitch))))
    for s in (-1, 1):
        x = s*(arm/2+w/2); cushion(c, kc(x), w-.002, cush, .07, insert, col, pic, seams=(0.,), nx=12, ny=7, side=.012, sidew=.2, shell=2.4); cushion(c, kb(x), w-.002, back, .08, insert, col, pic, seams=(0.,), nx=12, ny=8, side=.016, sidew=.2, shell=.4, row=(0, .74))
    cushion(c, kc(0), arm-.004, cush, .074, 0, col, None, nx=6, ny=7, side=0, shell=2.4); cushion(c, kb(0), arm-.004, back, .078, 0, col, None, nx=6, ny=8, side=0, shell=.4); c.add('Suede', plate(rect(arm*.74, back*.6, .02, 3), .02, .005), col, kb(0).at(0, back*.5, .112), 60)

# ---------------------------------------------------------------- roof
def visor(c, fr, w=.4, h=.155, col=(134, 130, 126), t=.016): c.add('Suede', rbox(w, h, t, .0075, 2), col, fr, 60)
def roomlamp(c, fr, pic=None, w=.16, l=.075): c.add('Hard', plate(rect(w, l, .02, 4), .012, .004), (120, 117, 113), fr); c.add('Detail', key(w*.34, l*.6, .005, .001), fr=[fr.at(-w*.27, 0, .004), fr.at(w*.27, 0, .004)], sw='lamp'); c.add('Hard', key(.018, .012, .006, .001), (60, 60, 62), [fr.at(-.012, 0, .005), fr.at(.012, 0, .005)])
def mirror_in(c, fr, w=.245, h=.062, d=.035, stem=None, part='Mirror_In', back=(20, 20, 22), r=.022):
    """The mirror in the middle: shell in Hard, its glass a part of its own (picture area 0..1, left edge = the car's right: a picture shot out of the back comes out mirrored)."""
    o = rect(w, h, r, 4); c.add('Hard', loft([ring3(inset(o, .02), -d), ring3(inset(o, .006), -d*.7), ring3(o, -d*.25), ring3(o, .002), ring3(inset(o, .002), .0035), ring3(inset(o, .005), .0035), ring3(inset(o, .0055), 0)], cap0=True), back, fr, 50); i = inset(o, .0055); V, F = disc(i, 0); c.glass = dict(fr=fr, o=i, m=c.side*c.m)
    if part == 'Detail': c.add(part, (V, F), fr=fr, sw='mirror')                               # no part of its own: shiny metal in the picture
    else: c.add(part, (V, F, np.stack([.5-V[:, 0]/w, V[:, 1]/h+.5], 1)), (255, 255, 255), fr)
    if stem is not None: c.add('Hard', tube([fr([0, 0, -d*.8]), A(*stem)], (np.array([[.009, .009], [.013, .013]])), 10, (1, 0, 0), caps=False), back)

# ---------------------------------------------------------------- doors
def bezel(c, part, fr, o, wide=.006, h=.004, depth=.018, col=(28, 28, 31), inside=(16, 16, 18), taper=.004):
    """A raised frame around an opening with a hollow in it (door handles, pull cups, speaker rims)."""
    c.add(part, loft([ring3(inset(o, -wide), -.002), ring3(inset(o, -wide*.8), h*.8), ring3(inset(o, -wide*.35), h), ring3(o, h*.8), ring3(o, 0)]), col, fr, 50); c.add(part, recess(o, depth, taper), inside, fr, 50)
def door_handle(c, D, fr, w=.105, h=.052, flipx=1):
    """The hollow with the chrome lever and the little lock knob. fr.x points to the front of the car (flipx = -1: to the back)."""
    o = rect(w, h, .014, 4); bezel(c, D+'.Hard', fr, o, .006, .004, .02); a, b = -flipx*w*.12, 0; f = fr.at(flipx*w*.08, -h*.1, -.002); n = 7; t = np.linspace(-1, 1, n); P = np.stack([t*w*.34, np.full(n, 0.), .004*np.cos(t*1.4)-.002], 1); c.add(D+'.Detail', sweep(f(P), rect(.006, .017, .0025, 2), fr.y), fr=None, sw='chrome')
    q = fr.at(-flipx*w*.33, h*.12, -.006); c.add(D+'.Detail', key(.016, .02, .01, .002), sw='key', fr=q); c.add(D+'.Detail', bar(.009, .005, .0004, faces='F'), sw='red', fr=q.at(0, .0045, .0006))
def tweeter(c, D, fr, R=.021): c.add(D+'.Hard', lathe([(0, .0015), (R*.5, .001), (R*.86, -.0005), (R*.9, .0018), (R, .0022), (R*1.06, -.003)], 22), (27, 27, 30), fr)
def speaker(c, D, fr, o, pic='mesh', col=(255, 255, 255), rim=.004):
    """A flat grille in the door, any outline, with the drawn dot pattern."""
    u = c.sheet.uv[pic]; S = c.sheet.size_m[pic]; lo = o.min(0); f = max(1, *(np.ptp(o, axis=0)/S)); c.add(D+'.Detail', plate(o, .008, .003, uvbox=(*lo, *(lo+np.array(S)*f), *u)), col, fr, 50)
def on_card(c, D, X, o, lift=.004, depth=.006, bevel=.002, pic=None, kindof='Detail', col=(255, 255, 255), nx=6, ny=4, at=0., holes=()):
    """A piece lying on a bent door card. o = outline in (z, y) of the car, X(z, y) = how far in the card stands; it follows the card, lift above it."""
    o = np.asarray(o, float); lo, hi = o.min(0), o.max(0); f = Fr((0, 0, 0), (0, 0, 1), (0, 1, 0)); uv = None                    # local x = z of the car, local y = y, out = -x (towards the middle)
    if pic: u = c.sheet.uv[pic]; S = np.array(c.sheet.size_m[pic]); k = max(1, *((hi-lo)/S)); uv = (*lo, *(lo+S*k), *u)
    c.add(D+'.'+kindof, plate(o, depth, bevel, holes, uvbox=uv, xs=np.linspace(lo[0], hi[0], nx+1)[1:-1], ys=np.linspace(lo[1], hi[1], ny+1)[1:-1], bend=lambda z, y: -X(z, y)+lift+at), col, f, 60)
def skin(P, holes=()):
    """grid() with openings: holes = [f(corner points k x 4 x 3) -> which cells go]."""
    P = np.asarray(P, float); m, n = P.shape[:2]; Q = np.stack([P[:-1, :-1], P[1:, :-1], P[1:, 1:], P[:-1, 1:]], 2).reshape(-1, 4, 3); gone = np.zeros(len(Q), bool)
    for h in holes: gone |= h(Q)
    V, F = grid(P); cell = np.arange((m-1)*(n-1)); I = np.arange(m*n).reshape(m, n); lo = np.minimum.reduce([F[:, 0], F[:, 1], F[:, 2]]); i, j = lo//n, np.minimum.reduce([F[:, k] % n for k in range(3)]); return V, F[~gone[i*(n-1)+j]]
def inside(x=None, y=None, z=None, e=1e-4):
    """For skin(): the cells that lie wholly in this box."""
    return lambda Q: np.all([np.all((Q[..., k] > r[0]-e) & (Q[..., k] < r[1]+e), 1) for k, r in enumerate((x, y, z)) if r is not None], 0)
def card(c, D, Z, prof, col, part='Hard', holes=()):
    """The door card's skin: prof(z) -> points (x, y) from the window ledge down, always the same number."""
    P = np.array([[[x, y, z] for x, y in prof(z)] for z in Z]); c.add(D+'.'+part, flip(skin(P, holes)), col, None, 55); return P
