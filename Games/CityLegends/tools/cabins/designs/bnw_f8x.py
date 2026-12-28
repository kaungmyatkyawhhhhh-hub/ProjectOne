"""What the two-door BNW M4 F82 and the four-door M3 F80 share (2014-16, manual, driver on the LEFT): colours, the picture, small helpers.
Everything is drawn in real places (driver at X < 0, nothing mirrored): Cabin(ID, 1), but call build.py with --side left.
  from bnw_f8x import *;  from bnw_f8x_dash import dash;  _wheel: wheel, pedals;  _console: console;  _seat: seat
  c = Cabin(ID, 1, pictures(Sheet())); dash(c); wheel(c); pedals(c); console(c); seat(c, -1); seat(c, 1)
Another body: `with moved(c, dx, dy, dz): dash(c)` shifts all that is drawn inside it (screens, lamps, needles too). House rule: no maker's marks, the wheel's middle is plain."""
import sys
from contextlib import contextmanager
from kit import *
from sheet import LIT, DIMW
_B = sys.modules.get('__main__')
if hasattr(_B, 'KINDS'):
    for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', Handbrake='Leather').items(): _B.KINDS.setdefault(_k, _B.KINDS[_v])
    if not hasattr(_B, 'kind_f8x'):                                                          # the wheel's keys and silver need the picture, and they turn with the wheel: a part of its own
        _B.kind_f8x = _B.kind; _B.kind = lambda p: 'Detail' if p == 'WheelPic' else _B.kind_f8x(p); _B.GAME['WheelPic'] = 'SteeringWheel_t21_Pic'
BLACK, SOFT, HARD, DEEP, RED, REDL, THREAD, LINER, FLOOR, WEAVE = (33, 33, 36), (38, 38, 41), (30, 30, 32), (13, 13, 14), (150, 33, 27), (166, 38, 29), (196, 84, 70), (58, 58, 62), (30, 30, 33), (74, 76, 82)
CX = -.366                                                                                   # the driver's middle
MERGE = {'Hard': 'Leather', 'Carpet': 'Suede', 'Door_R.Hard': 'Door_R.Leather', 'Door_L.Hard': 'Door_L.Leather'}
EYE = A(CX, .40, .20)

@contextmanager
def moved(c, dx=0, dy=0, dz=0):
    d = A(dx, dy, dz); n, s, w, g, i = len(c.L), len(c.screens), c.warn, c.glass, c.info.get('dial'); yield c
    for l in c.L[n:]: l['p'] = l['p']+d
    f = lambda q: Fr(q.o+d, q.x, q.y)
    for q in c.screens[s:]: q['fr'] = f(q['fr'])
    if c.warn is not w: c.warn['fr'] = f(c.warn['fr'])
    if c.glass is not g: c.glass['fr'] = f(c.glass['fr'])
    if c.info.get('dial') is not i: c.info['dial'] = f(c.info['dial'])
def facing(g, to):
    """The skin turned so that it looks towards the point `to` (most of it)."""
    V, F = g[0], g[1]; t = V[F]; n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); return g if (n*(A(*to)-t.mean(1))).sum() > 0 else flip(g)
def skin_(c, part, P, col, to=(0, .45, .1), crease=50, even=True, **k): g = facing(grid(np.asarray(P, float)), to); c.add(part, g, tone(g[0], col, .07, .16) if even and np.ndim(col) == 1 else col, crease=crease, **k); return g
def fewer(P, tol=.0007):
    """A line of points without those that lie (nearly) on the straight between their neighbours."""
    P = np.asarray(P, float); k = [0, len(P)-1]; st = [(0, len(P)-1)]
    while st:
        a, b = st.pop(); d = P[b]-P[a]; q = P[a+1:b]
        if len(q): e = q-P[a]; t = np.clip(e@d/max(d@d, 1e-12), 0, 1); h = np.linalg.norm(e-t[:, None]*d, axis=1); i = h.argmax(); (k.append(a+1+i), st.extend([(a, a+1+i), (a+1+i, b)])) if h[i] > tol else None
    return P[sorted(k)]
def thread(c, P, col=THREAD, r=.0010, part='Leather', up=(0, 1, 0), sw=None): c.add(part, tube(fewer(P), r, 3, up, caps=False), col, crease=80, sw=sw)
def thinner(l, tol, emax=.16, cmin=18):
    """One piece with fewer triangles where its shape does not need them; colours and light stay those of the full one."""
    from ct9a import _thin
    p = l['p'].reshape(-1, 3); _, i, inv = np.unique(np.round(p/2e-6).astype(np.int64), axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); V = p[i]; F = inv.reshape(-1, 3).astype(np.int64); F0 = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
    G = _thin(V, F0, tol, emax, float(np.cos(rad(cmin)))); G = G[(G[:, 0] != G[:, 1]) & (G[:, 1] != G[:, 2]) & (G[:, 0] != G[:, 2])]; o = np.argsort(inv, kind='stable'); st = np.r_[0, np.cumsum(np.bincount(inv, minlength=len(V)))]; N0, C0 = l['n'].reshape(-1, 3), l['c'].reshape(-1, 3); fn = unit(np.cross(V[G[:, 1]]-V[G[:, 0]], V[G[:, 2]]-V[G[:, 0]])); n, col = np.zeros((len(G), 3, 3)), np.zeros((len(G), 3, 3))
    for f in range(len(G)):
        for k in range(3): r = o[st[G[f, k]]:st[G[f, k]+1]]; j = r[np.argmax(N0[r]@fn[f])]; n[f, k] = N0[j]; col[f, k] = C0[j]
    l.update(p=V[G], n=n, c=col, uv=np.zeros((len(G), 3, 2)))
def slim(c, tol=.0005, least=90):
    a = b = 0
    for l in c.L:
        if len(l['p']) < least or l.get('whole') or 'chaser' in l['src'] or l['tag'] == 'old' or l['part'].split('.')[-1] not in ('Leather', 'Hard', 'Suede', 'Carpet', 'Wheel', 'GearLever', 'Handbrake'): continue
        a += len(l['p']); thinner(l, tol); b += len(l['p'])
    print('  thinner: %d -> %d triangles' % (a, b))
def spare(l, c, eyes, near=.035):
    """Backs that stick out in front of our own parts go away; those that close a gap stay."""
    T = Tree(np.concatenate([q['p'] for q in c.L if q is not l])); P = l['p']; W = [(a/7, b/7, 1-(a+b)/7) for a in range(1, 6) for b in range(1, 7-a)]; S = np.einsum('kj,njc->nkc', A(*W), P).reshape(-1, 3); see, need = np.zeros(len(S), bool), np.zeros(len(S), bool)
    for e in eyes: d = S-A(*e); r = np.linalg.norm(d, axis=1); u = d/r[:, None]; t, h = T.hit(np.broadcast_to(A(*e), S.shape)+0., u, 6.); v = ~((h >= 0) & (t < r-1e-4)); see |= v; need |= v & ~((h >= 0) & (t < r+near))
    k = len(W); out = see.reshape(-1, k).any(1) & ~need.reshape(-1, k).any(1); [l.__setitem__(q, l[q][~out]) for q in ('p', 'n', 'c', 'uv')]; print('  backs in front of our parts: %d gone' % out.sum())
def thin_backs(tol=.0026, eyes=((-.366, .40, .20), (.366, .40, .20), (0, .44, .3), (.03, .345, .30), (-.36, .25, .05), (.36, .25, .05), (0, .42, -.3), (-.3, .4, .9), (.3, .4, .9), (0, .1, .2))):
    """The car's own black backs are one-sided and only fill gaps: 3 mm there is never seen, and it saves thousands of triangles."""
    if not hasattr(_B, 'cover') or hasattr(_B, 'cover_f8x'): return
    _B.cover_f8x = _B.cover
    def cover(c, car):
        n0 = len(c.L); _B.cover_f8x(c, car)
        for l in c.L[n0:]: n = len(l['p']); thinner(l, tol, .6, 40); spare(l, c, eyes); print('  backs: %d -> %d' % (n, len(l['p'])))
    _B.cover = cover
def double(c, P, side, gap=.007, col=THREAD, part='Leather', seam=True, r=.0010):
    """A sewn seam: a dark line with a thread left and right of it. side = the way across."""
    P = np.asarray(P, float); s = unit(np.broadcast_to(A(*side), P.shape)); [thread(c, P+s*gap/2*k, col, r, part) for k in (-1, 1)]
    if seam: thread(c, P, DEEP, .0012, part)
def along(xs, f): return np.array([f(x) for x in xs], float)
def radial(o, n, mid):
    """A closed outline as n points at even angles round `mid` (so that two different outlines have the same points)."""
    a = np.linspace(0, 2*pi, n, endpoint=False); E = Polygon(o).exterior; R = []
    for q in a:
        p = E.intersection(LineString([mid, A(*mid)+A(np.cos(q), np.sin(q))*2])); p = p if p.geom_type == 'Point' else list(p.geoms)[-1]; R.append((p.x, p.y))
    return np.array(R)
def pic_plate(c, part, name, fr, o=None, d=.006, b=.0012, scale=1.):
    """A plate with outline o (or the picture's own box) wearing a picture, the picture's middle at the frame's middle."""
    W, H = np.array(c.sheet.size_m[name])*scale; o = rect(W, H, .002, 2) if o is None else o; c.add(part, plate(o, d, b, uvbox=(-W/2, -H/2, W/2, H/2, *c.sheet.uv[name])), fr=fr, keep=True)
def keys_up(c, part, name, fr, K, up=.0024, d=.004, b=.0007, r=.0008):
    """Keys cut out of a picture lying in fr and set forward: K = [(x0, y0, x1, y1) mm from its upper left]."""
    W, H = c.sheet.size_m[name]; u0, v0, u1, v1 = c.sheet.uv[name]; U = lambda x: u0+x/1000/W*(u1-u0); Vv = lambda y: v1-y/1000/H*(v1-v0)
    for x0, y0, x1, y1 in K: w, h = (x1-x0)/1000, (y1-y0)/1000; c.add(part, plate(rect(w, h, r, 1), d, b, uvbox=(-w/2, -h/2, w/2, h/2, U(x0), Vv(y1), U(x1), Vv(y0))), fr=fr.at((x0+x1)/2000-W/2, H/2-(y0+y1)/2000, up), keep=True)

# ---------------------------------------------------------------- the picture
KEYC, PIANO = (33, 34, 37), (10, 10, 12)
DW, DH = 356, 124                                                                             # the dials' face, mm
BIG, SMALL = ((116, 58, 47.), (240, 58, 47.)), ((41, 84, 21.5), (315, 84, 21.5))              # middle x, y, radius in mm: speed, revs; fuel, oil
def dials(p):
    p.box(0, 0, p.w, p.h, (11, 11, 13), .5); W1, G, RD = (232, 233, 230), (150, 152, 152), (232, 40, 30)
    for i, (x, y, R) in enumerate(BIG):
        p.dot(x, y, R+2.6, (30, 31, 33), .35); p.ring(x, y, R+2.4, 1.6, (196, 198, 200), .2, 1); p.ring(x, y, R+.8, .5, (70, 72, 74)); p.dot(x, y, R, (54, 57, 58), .5); p.soft(x-R*.55, y-R*.6, x+R*.55, y+R*.2, (74, 78, 78), 14, .5, 20); p.dot(x, y, R*.52, (44, 46, 48), .5); p.ring(x, y, R*.52, .35, (88, 90, 90))
    x, y, R = BIG[0]; dial(p, x, y, R, -120, 120, 10, 4, [None]*11, W1, w=.5); [p.text(x+np.sin(rad(a))*R*.70, y-np.cos(rad(a))*R*.70, str(v), 5.6, W1, 'din') for v in range(0, 201, 20) for a in [-120+v*1.2]]
    for v in range(0, 321, 20): a = rad(-120+v/1.609*1.2); p.text(x+np.sin(a)*R*.42, y-np.cos(a)*R*.42, str(v) if v % 40 == 0 else '.', 2.5, G, 'din')
    p.text(x, y-R*.22, 'MPH', 2.8, W1, 'din'); x, y, R = BIG[1]; dial(p, x, y, R, -120, 120, 8, 4, [None]*9, W1, w=.5, red=7.4); [p.text(x+np.sin(rad(a))*R*.70, y-np.cos(rad(a))*R*.70, str(v), 6.8, W1 if v < 8 else RD, 'din') for v in range(1, 9) for a in [-120+v*30]]
    p.arc(x, y, R*.975, 104, 120, 1.6, RD); p.text(x, y-R*.34, '1/min x1000', 2.6, W1, 'din'); p.text(x-R*.62, y+R*.36, 'READY', 2.8, G, 'din')
    for x, y, R in BIG: p.poly([(x-R*1.10, y+R*1.12), (x-R*.60, y+R*.60), (x-R*.2, y+R*.36), (x+R*.2, y+R*.36), (x+R*.60, y+R*.60), (x+R*1.10, y+R*1.12)], (11, 11, 13), .3, 0)      # both are cut open at the foot
    p.box(66, 101, 290, 121, (7, 7, 9), .12, 0, 2)                                            # the dark display strip under them
    for i, (x, y, R) in enumerate(SMALL):
        p.dot(x, y, R+1.8, (30, 31, 33), .35, 0); p.ring(x, y, R+1.6, 1.3, (190, 192, 194), .2, 1); p.dot(x, y, R, (46, 49, 50), .5, 0); T = ('0', '1/2', '1') if i == 0 else ('160', '250', '340'); dial(p, x, y, R, -90, 90, 4, 2, [None]*5, W1, w=.45); [p.text(x+np.sin(rad(a))*R*.58, y-np.cos(rad(a))*R*.58, t, 4., W1, 'din') for t, a in zip(T, (-78, 0, 78))]
        icon(p, 'pump' if i == 0 else 'temp', x, y+R*.52, 5.5, W1, .5)
    p.arc(41, 84, 20.6, -90, -70, 1.1, RD)
RADIO, CLIM = (262, 36), (262, 42)
RKEYS = [(6, 4, 28, 14.5), (6, 21.5, 28, 32), *[(54+i*19.4, 4, 72.4+i*19.4, 13.5) for i in range(8)], (212, 4, 233, 14.5), (236, 4, 257, 14.5), (212, 21.5, 233, 32), (236, 21.5, 257, 32)]
def radio(p):
    p.box(0, 0, p.w, p.h, PIANO, .1); p.box(52, 17, 210, 33, (7, 7, 8), .08); p.box(70, 22.5, 192, 25.4, (3, 3, 4), .6, rad=1.2)
    for i, k in enumerate(RKEYS): p.box(*k, KEYC, .5); p.line([(k[0]+.6, k[1]+.5), (k[2]-.6, k[1]+.5)], .35, (74, 75, 79)); t = ['MODE', 'TONE', *'12345678', None, None, None, None][i]; x, y = (k[0]+k[2])/2, (k[1]+k[3])/2; p.text(x, y, t, 4.2 if len(t) == 1 else 3.2, LIT, 'narrow') if t else icon(p, ('left', 'right', 'down', 'up')[i-10], x, y, 4.4, LIT)
CKEYS = [(6, 5, 25, 19), (6, 22, 25, 36), *[(62+i*17.7, 25, 78.6+i*17.7, 36.5) for i in range(8)], (237, 5, 256, 19), (237, 22, 256, 36)]
def climate(p):
    p.box(0, 0, p.w, p.h, PIANO, .1); p.box(62, 4, 203, 21, (7, 7, 8), .08, rad=1); IC = ('face', 'fan', 'front', 'fan', 'car', 'recirc', 'temp', 'front', 'rear', 'face', 'fan', 'temp')
    for k, ic in zip(CKEYS, IC): p.box(*k, KEYC, .5); p.line([(k[0]+.6, k[1]+.5), (k[2]-.6, k[1]+.5)], .35, (74, 75, 79)); icon(p, ic, (k[0]+k[2])/2, (k[1]+k[3])/2, 7, LIT, .55)
    for x in (43, 219): p.dot(x, 21, 16, (15, 15, 17), .3); [p.arc(x, 21, 14.6, a, a+14, 1.2, (40+int((a+130)*.8), 60, 210-int((a+130)*.7))) for a in range(-130, 116, 22)]
WL = [((3, 5), (30, 2), (30, 17.5), (4.5, 19)), ((32, 2), (57, 1.5), (57, 17), (32, 17.5)), ((5.5, 29), (30, 30), (30, 45), (13, 41)), ((32, 30), (57, 29.5), (57, 46), (32, 45.2))]
def wheelkeys(p, right=False):
    """The four keys in one spoke; the silver wing with its roller lies between them."""
    p.box(0, 0, p.w, p.h, (17, 17, 19), .5); S = [('+', 'SET', '-', 'RES'), ('VOL', '+', 'TEL', '-')][right]
    for i, (q, t) in enumerate(zip(WL, S)):
        q = [(p.w-a, b) for a, b in q] if right else q; red = not right and i == 3; p.poly(q, (188, 26, 22) if red else KEYC, .45); x, y = np.mean(q, 0); p.text(x, y, t if not red else '2', 5.4 if len(t) < 2 or red else 4.0, (240, 236, 230), 'din')
    p.poly([(p.w-a, b) if right else (a, b) for a, b in [(1, 21), (16, 19.6), (60, 19.0), (60, 28.4), (16, 28), (1, 25.5)]], (178, 180, 184), .28, 1)
def pictures(s, more=None):
    s.put('dials', DW, DH, dials, 2.35); s.put('radio', *RADIO, radio, 1.95); s.put('climate', *CLIM, climate, 1.95); s.put('wkL', 60, 48, lambda p: wheelkeys(p), 2.6); s.put('wkR', 60, 48, lambda p: wheelkeys(p, True), 2.6)
    def perf(p):
        p.box(0, 0, p.w, p.h, (150, 33, 27), .5)
        for i, y in enumerate(np.arange(1, p.h, 2.05)): [p.dot(x, y, .42, (84, 17, 14), .8) for x in np.arange(1+(i % 2)*1.0, p.w, 2.05)]
    s.put('perf', 196, 150, perf, 1.25)
    def mesh(p): p.box(0, 0, p.w, p.h, (27, 28, 30), .8); [[p.dot(x, y, .62, (7, 7, 8)) for x in np.arange(1+(i % 2)*1.15, p.w, 2.3)] for i, y in enumerate(np.arange(1, p.h, 2.0))]
    s.put('mesh', 100, 100, mesh, 1.3)
    def nav(p):                                                                               # the round knob's plate: seven keys around it
        p.box(0, 0, p.w, p.h, (14, 14, 16), .3, rad=3); K = [(3, 3, 24, 14, 'MEDIA'), (3, 16, 21, 27, 'RADIO'), (26, 3, 42, 23, 'MENU'), (44, 3, 65, 14, 'TEL'), (47, 16, 65, 27, 'NAV'), (6, 79, 33, 91, 'BACK'), (35, 79, 62, 91, 'OPTION')]
        for a, b, d, e, t in K: p.box(a, b, d, e, KEYC, .5, rad=1); p.text((a+d)/2, (b+e)/2, t, 3.3, LIT, 'narrow')
    s.put('nav', 68, 94, nav, 2.); s.put('navtop', 52, 52, lambda p: (p.box(0, 0, 52, 52, (30, 31, 34), .35), [p.line([(26+np.sin(a)*21+np.sin(a+b)*2.6, 26-np.cos(a)*21-np.cos(a+b)*2.6) for b in (0, 2.1, 4.2, 0)], .5, LIT) for a in np.arange(4)*pi/2]), 1.7)
    def ckeys(p):
        p.box(0, 0, p.w, p.h, (18, 18, 20), .5)
        for i in range(6): y = 3+i*15.6; p.box(3, y, 23, y+13, KEYC, .5, rad=1); x = 13; m = y+6.5; (icon(p, ('car', 'temp', 'up', 'beam', 'car', 'pump')[i], x-2*(i == 0), m, 6.4, LIT, .5), p.text(20, m, 'OFF', 2.3, LIT, 'narrow') if i == 0 else None)
    s.put('ckeys', 26, 97, ckeys, 1.9)
    s.put('shift', 34, 34, lambda p: (p.box(0, 0, 34, 34, (12, 12, 13), .12), [p.line(q, .8, LIT) for q in (((13, 12), (13, 22)), ((19, 12), (19, 22)), ((25, 12), (25, 22)), ((7, 12), (7, 17), (25, 17)))], [p.text(x, y, t, 4.6, LIT, 'din') for x, y, t in ((7, 8, 'R'), (13, 8, '1'), (19, 8, '3'), (25, 8, '5'), (13, 26.5, '2'), (19, 26.5, '4'), (25, 26.5, '6'))]), 2.1)
    s.put('hazard', 34, 62, lambda p: (p.box(0, 0, 34, 62, (20, 20, 22), .45), p.box(5, 4, 29, 24, KEYC, .5, rad=2), icon(p, 'hazard', 17, 14, 11, (226, 44, 34), .9), p.box(5, 26, 29, 46, KEYC, .5, rad=2), icon(p, 'lock', 17, 36, 9, LIT), [p.box(5+i*1.2, 51, 6.3+i*1.2, 57, (40+i*9, 60, 215-i*9)) for i in range(20)]), 1.7)
    def lights(p): p.box(0, 0, p.w, p.h, (22, 22, 24), .5); p.dot(62, 26, 20, (30, 31, 33), .45); [icon(p, k, 62+np.sin(rad(a))*16.5, 26-np.cos(rad(a))*16.5, 5, LIT, .4) for k, a in (('beam', 0), ('beam', 55), ('car', -55))]; [p.box(5, 6+i*15, 27, 18+i*15, KEYC, .5, rad=1) for i in range(3)]; [icon(p, 'beam', 16, 12+i*15, 6, LIT, .45) for i in range(3)]
    s.put('lights', 86, 54, lights, 1.6)
    def win(p):
        p.box(0, 0, p.w, p.h, (12, 12, 13), .14, rad=3)
        for i, x in enumerate((14, 36)): p.box(x-9, 26, x+9, 50, KEYC, .45, rad=1.5); p.box(x-7.5, 39, x+7.5, 49, (56, 57, 61), .4, rad=1); icon(p, 'window', x, 32.5, 6.4, LIT, .5)
        p.dot(25, 12.5, 8.5, KEYC, .45); [p.line([(25+np.sin(a)*6-np.cos(a)*1.4, 12.5-np.cos(a)*6-np.sin(a)*1.4), (25+np.sin(a)*7.4, 12.5-np.cos(a)*7.4), (25+np.sin(a)*6+np.cos(a)*1.4, 12.5-np.cos(a)*6+np.sin(a)*1.4)], .5, LIT) for a in np.arange(4)*pi/2]
    s.put('win', 50, 56, win, 1.9); s.put('start', 30, 30, lambda p: (p.box(0, 0, 30, 30, (150, 20, 18), .3), p.text(15, 9, 'START', 3.4, (240, 232, 226), 'narrow'), p.text(15, 14.5, 'STOP', 3.4, (240, 232, 226), 'narrow'), p.text(15, 20, 'ENGINE', 3.0, (240, 232, 226), 'narrow')), 1.8)
    if more: more(s)
    return s.pack()
