"""Lexis LFA (the V10 two-seater of 2011, left-hand drive) and, through opt, its track sister lexis_lfa_circuit.
Studied 28 Dec 2026 from photos of the real car (links in the vault note "inside lexis_lfa"). All numbers in metres, in the car's own directions: the driver sits at X < 0,
so nothing is mirrored here (Cabin side 1) and build.py is called with --side left.
The old inside has the real car's shapes: dash, console, door cards, seats and wheel are taken over piece by piece in the kit's materials. New: the dial (face, moving ring, needle), the
drawing of every button, seams, right belt, clean window pillars, inside mirror, and every moving piece as a part of its own."""
import sys
from kit import *
from car import comps, ROOT
from scipy.ndimage import gaussian_filter
ID = 'lexis_lfa'
_B = sys.modules.get('__main__')
for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', PaddleL='Metal', PaddleR='Metal', DialRing='Metal', WheelMetal='Metal').items():      # moving pieces the kit has no kind for: they borrow a material
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS[_v])
if hasattr(_B, 'KINDS'): _B.KINDS['Pad'] = _B.KINDS['Gloss']; _B.GAME['WheelMetal'] = 'SteeringWheel_t20_Metal'; _B.GAME['Pad'] = 'SteeringWheel_t%d_Rim'      # this wheel's rim is carbon above and below
class Both(str):
    """'Detail' for the placer (it gets the picture), and still a moving piece for the builder (nothing of it is cut away or pushed)."""
    def __new__(s, too): q = str.__new__(s, 'Detail'); q.too = too; return q
    def __eq__(s, o): return str.__eq__(s, o) is True or o == s.too
    def __ne__(s, o): return not s == o
    __hash__ = str.__hash__
if hasattr(_B, 'kind') and not hasattr(_B, 'kind_lfa'):                                      # the dial's face is a lit picture like 'Dials', but a part of its own: it can slide aside with the ring as in the car
    _B.kind_lfa = _B.kind; _B.kind = lambda p: 'Dials' if p == 'DialFace' else Both('Pad' if p == 'Pad' else 'Pedal') if p in PICT else _B.kind_lfa(p); _B.GAME['DialFace'] = 'Body_Cabin_DialFace'; [_B.GAME.setdefault(k, 'Body_Cabin_'+k) for k in ('PaddleL', 'PaddleR', 'DialRing')]
if hasattr(_B, 'seal') and not hasattr(_B, 'seal_lfa'):                                      # the kit's rubber seal thinks of a rear bench: in this two-seater its rear heads would sit in the boot and paint the engine lid black
    _B.seal_lfa = _B.seal
    def _seal(c, car):
        g = car.P['SeeThrough_Window']; m = g.mean(1); car.P['SeeThrough_Window'] = g[(np.abs(m[:, 2]) < 1.35) & (m[:, 1] > .02)]; n = _B.seal_lfa(c, car); car.P['SeeThrough_Window'] = g
        for l in c.L:
            if l['tag'] == 'seal': x, y, z = np.moveaxis(l['p'], -1, 0); x = np.abs(x).max(1); q = (z.max(1) < .78) & (y.min(1) > -.10) & ~((z.max(1) > .55) & (x > .715)) & ~((z.min(1) < -.52) & (x > .74)); l.update({k: l[k][q] for k in ('p', 'n', 'c', 'uv')})
        c.L[:] = [l for l in c.L if len(l['p'])]; return n
    _B.seal = _seal
PICT = ('Pad', 'WheelMetal', 'PaddleL', 'PaddleR', 'DialRing')                              # moving pieces that wear the cabin's own picture: polished carbon and brushed metal with a roughness of their own
CX, CD = -.3870, -.3910                                                                      # middle of the wheel, middle of the dial
RED, INKY = (184, 21, 30), (17, 17, 19)
OPT = dict(id=ID, seat=RED, grip=RED, pull=RED, carpet=(120, 10, 18), foot=(120, 10, 18), dash='Leather', dashcol=INKY, trim=(204, 201, 196), tusk=(112, 106, 100), frame=(208, 208, 206), rail='Metal', move=(0, 0, 0), look='lfa', thread=(150, 30, 34), paddle=(208, 208, 206), pic='lexis_lfa/17.img', night=(24, 58, 112))

# ---------------------------------------------------------------- the old inside, piece by piece
SHORT = {'Body_Belt': 'B', 'Body_Cabin_p1': '1.', 'Body_Cabin_p2': '2.', 'Body_Cabin_p3': '3.', 'Body_Cabin_p4': '4.', 'SteeringWheel_t20': 'w', 'SteeringWheel_t20.001': 'c', 'SteeringWheel_t20.002': 'm', 'SteeringWheel_t20.003': 'n', 'Body_Carbon': 'C'}
class Old:
    """'2.66' = loose piece 66 of Body_Cabin_p2, w = the wheel, c = its carbon, C = the carbon inside. slot = the plain colour each face had in the old picture (2 plastic, 3 satin metal, 4 roof cloth, 6 leather, 9 drawn, 10 carpet, 1 screen, 0 11 red)."""
    def __init__(s, car, move=0.):
        s.p, s.n, s.uv, s.slot, s.box, s.used, s.free = {}, {}, {}, {}, {}, set(), set()
        for k, t in SHORT.items():
            if k not in car.P: continue
            p, n, u = car.P[k].copy(), car.N[k], car.UV[k] % 1
            if t == '3.': p[..., 2] -= .00848-.01523*p[..., 2]                               # today's game has the middle third 10 mm too far back and the rear 1 % too wide (measured on the open edges of the pieces): hence the cracks at the door's foot and on the pillars
            if t == '4.': p[..., 0] *= 1-.0107
            l = comps(p); p = p+move-A(0, .00038*(t == '3.'), 0);         # (numbered before the shift: the numbers hang on the rounding)
            x, y = u[..., 0].mean(1)*1024, (1-u[..., 1].mean(1))*1024; sl = np.where(y < 41, np.minimum((x//41).astype(int), 13), 9)
            for i in np.unique(l):
                q = l == i; lo, hi = p[q].reshape(-1, 3).min(0), p[q].reshape(-1, 3).max(0)
                if t == 'C' and not (lo[2] > -.56 and hi[2] < .30 and hi[1] < .26 and lo[1] > -.05 and np.abs([lo[0], hi[0]]).max() < .80 and lo[2] > -.56): continue
                j = t+str(i); s.p[j], s.n[j], s.uv[j], s.slot[j], s.box[j] = p[q], unit(n[q]), u[q], sl[q], (lo, hi)
        s.weld()
    def weld(s, tol=.0009):
        """The model was cut in thirds: corners of the middle and rear third go onto their neighbour's corners, no hairline stays."""
        from scipy.spatial import cKDTree
        for a, b in (('3', '12'), ('4', '3')):
            ids = [i for i in s.p if i[0] == a and i not in s.free]; X = np.concatenate([s.p[i] for i in ids]); Y = np.concatenate([s.p[i] for i in s.p if i[0] in b]).reshape(-1, 3); d, j = cKDTree(Y).query(X.reshape(-1, 3)); g = d < tol; q = X.reshape(-1, 3); q[g] = Y[j[g]]; X = q.reshape(-1, 3, 3); o = 0
            for i in ids: k = len(s.p[i]); s.p[i] = X[o:o+k]; o += k
        from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components      # corners that belong together get the very same numbers: the kit moves corners apart on a grid, two that differ by a hair would tear open
        ids = list(s.p); X = np.concatenate([s.p[i] for i in ids]).reshape(-1, 3); U, k = np.unique(X, axis=0, return_inverse=True); e = cKDTree(U).query_pairs(1.5e-4, output_type='ndarray'); l = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (len(U),)*2))[1]; m = np.stack([np.bincount(l, U[:, j]) for j in range(3)], 1)/np.bincount(l)[:, None]; X = m[l[k.ravel()]].reshape(-1, 3, 3); o = 0
        for i in ids: n = len(s.p[i]); s.p[i] = X[o:o+n]; o += n
    def mid(s, i): return (s.box[i][0]+s.box[i][1])/2
    def within(s, pre, lo, hi): return [i for i in s.p if i.startswith(pre) and (s.mid(i) > A(*lo)).all() and (s.mid(i) < A(*hi)).all() and i not in s.used]
# ---------------------------------------------------------------- the one picture (no maker's marks, no codes)
OX, OY, OW, OH = 0, 42, 600, 852                                                             # the old picture's corner with the button signs
DIM = [(32, 148, 82, 249), (170, 148, 242, 249), (428, 194, 498, 249), (512, 134, 585, 186), (40, 296, 118, 348), (242, 296, 318, 343), (484, 298, 594, 652), (130, 508, 330, 576), (352, 696, 578, 760), (512, 226, 580, 258)]
def signs(s, name):
    """The old picture's signs drawn sharp again: same places, clean edges, the unlit ones readable. The strip that carried the maker's name is plain black."""
    from PIL import Image
    im = Image.open(ROOT+'/build/repair/pics/'+name).convert('RGB').resize((1024, 1024), Image.LANCZOS); K = 2; im = im.crop((OX, OY, OX+OW, OY+OH)).resize((OW*K, OH*K), Image.BICUBIC); a = np.asarray(im).astype(float); a = gaussian_filter(a, (1.1, 1.1, 0)); l = a.max(2); sat = (a.max(2)-a.min(2)) > 46; st = lambda x: np.clip(x, 0, 1)**2*(3-2*np.clip(x, 0, 1)); o = 23+196*st((l-104)/46)
    for x0, y0, x1, y1 in DIM: q = (slice((y0-OY)*K, (y1-OY)*K), slice((x0-OX)*K, (x1-OX)*K)); o[q] = 23+150*st((l[q]-54)/18)
    out = np.repeat(o[..., None], 3, 2); beige = (l > 100) & (l < 175) & ~sat; q = np.zeros_like(beige); q[(428-OY)*K:, :130*K] = True; out[q & (l > 90)] = (150, 151, 154); out[sat] = np.clip(a[sat]*1.1, 0, 255)
    q = (slice((652-OY)*K, (697-OY)*K), slice((350-OX)*K, (584-OX)*K)); out[q] = (14, 14, 16)
    def f(p): p.I[0].paste(Image.fromarray(out.astype(np.uint8)).resize(p.I[0].size, Image.BICUBIC)); p.D[0] = ImageDraw.Draw(p.I[0])
    s.put('signs', OW/2, OH/2, f, 1.46, r=.5)
BLUE_, PALE = (40, 74, 138), (150, 182, 226)
def face(p, o):
    """The dial as in the car: blue ring with 0 below and 6 above, 30 degrees for a thousand turns, dots outside, red from 9."""
    c = p.w/2; R = 53.3; a = lambda v: rad(v*30-180); p.box(0, 0, p.w, p.h, (3, 3, 5), .2)
    for r in np.linspace(41.5, 27, 30): p.dot(c, c, r, tuple(int(x) for x in np.array(o['night'])*(1.25*((r-27)/14.5)**1.3)+3), .2)
    p.dot(c, c, 27, (4, 4, 6), .2)
    for i in range(101):
        q = a(i/10); d = A(np.sin(q), -np.cos(q)); big = i % 10 == 0; p.dot(*(c+d*46.6), .95 if big else .48, (236, 240, 246) if big else (150, 160, 176), .3)
    p.arc(c, c, 49.4, 90, 120, 3.4, (214, 26, 24)); p.arc(c, c, 52.6, -180, 180, .5, (70, 74, 84))
    for i in range(11): q = a(i); p.text(c+np.sin(q)*35.6, c-np.cos(q)*35.6, str(i), 6.1, (240, 243, 248), 'din')
    p.line([(c-14.5, c-3.2), (c+14.5, c-3.2)], .5, (190, 194, 200)); p.text(c+12.6, c+33.4, 'x1000', 2.5, (214, 220, 230), 'din'); p.text(c+12.6, c+36.9, 'r/min', 2.5, (214, 220, 230), 'din')
def sides(p, o):
    """The rest of the screen: temperatures and tank left, oil right, thin arcs round the ring."""
    c, y = 95, 70; p.box(0, 0, 190, 140, (3, 3, 5), .16); W = (206, 216, 232); ln = (92, 104, 126)
    for s in (-1, 1):
        for a0, a1, fill in ((62, 84, .45), (98, 126, .55)):
            p.arc(c, y, 86, s*a0, s*a1, .5, ln); m = [rad(s*(a0+(a1-a0)*k/4)) for k in range(5)]; [p.line([(c+np.sin(q)*86, y-np.cos(q)*86), (c+np.sin(q)*82.6, y-np.cos(q)*82.6)], .55, W) for q in m]
            q = np.linspace(a1-(a1-a0)*fill, a1, 14); P = [(c+np.sin(rad(s*k))*r, y-np.cos(rad(s*k))*r) for r, l in ((85.4, q), (82.4, q[::-1])) for k in l]; p.poly(P, PALE)
    T = lambda ang, t, h=3.6, r=77.5: p.text(c+np.sin(rad(ang))*r, y-np.cos(rad(ang))*r, t, h, W, 'din')
    for ang, t in ((-61, '130'), (-74, '100'), (-85, '40'), (-99, 'F'), (-127, 'E'), (61, '160'), (74, '100'), (85, '40'), (99, '8'), (113, '4'), (127, '0')): T(ang, t)
    icon(p, 'temp', 36, 50, 6.4, W, .7); icon(p, 'pump', 33, 92, 6.4, W, .7)
    for yy in (50, 92): p.poly([(150, yy), (158, yy), (161.5, yy-2.2), (162.4, yy-1.2), (158, yy+3.4), (150.6, yy+3.4)], W); p.line([(150.4, yy+.8), (147.6, yy-1.4)], .7, W)
def pictures(s, o):
    s.put('face', 107, 107, lambda p: face(p, o), 3.); s.put('sides', 190, 140, lambda p: sides(p, o), 2.05); signs(s, o['pic'])
    s.put('weave', *(1000*x for x in TILE['weave'][0]), weave, 2.6667, r=.07); s.put('brush', *(1000*x for x in TILE['brush'][0]), brush, 2., r=.36, m=.85); s.put('hole', 6, 6, lambda p: None, 2, (2, 2, 2), r=1.); return s.pack()
TILE = dict(weave=((.090, .120), (.012, .012)), brush=((.240, .140), (.060, .035)))          # size of the tile, how often it repeats (metres)
def weave(p):
    """Carbon under clear lacquer: 2 x 2 twill, bundles of 3 mm, true size. The lacquer's shine is in the roughness picture."""
    W, H = p.I[0].size; k = p.k; y, x = np.mgrid[:H, :W]; X, Y = (x+.5)/k/3, (y+.5)/k/3; i, j = np.floor(X).astype(int), np.floor(Y).astype(int); fx, fy = X-i, Y-j; up = (i+j) % 4 < 2
    a = np.where(up, fx, fy); l = np.where(up, (i+j) % 4+fy, (i+j) % 4-2+fx)/2; v = np.where(up, 98, 27)*(.62+.38*np.sin(pi*np.clip(l, 0, 1)))*(1-.55*np.abs(2*a-1)**5)*(1+.05*np.sin(a*2*pi*5)); p.I[0] = Image.fromarray(np.clip(v[..., None]*[.97, .985, 1.02], 0, 255).astype(np.uint8)); p.I[1] = Image.new('L', (W, H), int(.07*255))
def brush(p):
    """Satin metal brushed one way: fine long streaks, in the colour a little, in the shine a lot. It repeats without a seam."""
    W, H = p.I[0].size; w, h = round(W/4), round(H/4); g = np.random.default_rng(11); F = lambda sx, sy: (lambda n: n/n.std())(gaussian_filter(g.normal(0, 1, (h, w)), (sy, sx), mode='wrap')); n = np.tile(.8*F(110, .7)+.35*F(60, 1.5), (4, 4))
    n = np.asarray(Image.fromarray(n.astype(np.float32)).resize((W, H))); p.I[0] = Image.fromarray(np.repeat(np.clip(224+3.5*n, 0, 255)[..., None], 3, 2).astype(np.uint8)); p.I[1] = Image.fromarray(np.clip(255*(.36+.05*n), 40, 190).astype(np.uint8)); p.I[2] = Image.new('L', (W, H), int(.85*255))
def dress(c, l, look, st, most=None):
    """Lays the repeating tile on a piece. st = metres on the material (triangle x corner x 2). Every triangle starts again a whole number of repeats further, so nothing shifts; triangles too long for the tile are halved."""
    S, q = (A(*x) for x in TILE[look]); most = most or min(S-q)*.98; p, n, col = l['p'], l['n'], np.array(l['c'], float)
    for _ in range(16):
        e = np.linalg.norm(p-np.roll(p, -1, 1), axis=2); b = np.where(e.max(1) > most)[0]
        if not len(b): break
        k = e[b].argmax(1); r = [(k+x) % 3 for x in range(3)]; new = []
        for X in (p, n, col, st): x, y, z = (X[b, i] for i in r); h = (x+y)/2; new.append(np.concatenate([np.delete(X, b, 0), np.stack([x, h, z], 1), np.stack([h, y, z], 1)]))
        p, n, col, st = new
    st = st-np.floor(st.min(1)/q+1e-6)[:, None]*q; u = c.sheet.uv[look]; l.update(p=p, n=unit(n), c=col, uv=A(u[0], u[1])+np.clip(st/S, 0, 1)*A(u[2]-u[0], u[3]-u[1]))
def box_st(p, turn):
    """Metres on a flat-ish piece: seen from the side it faces most; turn = the brush runs along the car."""
    k = abs(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])).argmax(1)[:, None]; x, y, z = np.moveaxis(p, -1, 0); return np.stack([np.where(k == 2, x, z), np.where(k == 1, x, y)], -1) if turn else np.stack([np.where(k == 0, z, x), np.where(k == 1, z, y)], -1)
def rim_st(p, V):
    """Metres on the steering wheel's rim: along it, and round its section. V = the corners of the whole rim, so that all its pieces share one middle."""
    m = A(CX, *((V.min(0)+V.max(0))/2)[1:]); w = np.linalg.svd(V-m, full_matrices=False)[2][2]; x = unit(A(1, 0, 0)-w*w[0]); y = np.cross(w, x); q = p-m; X, Y, Z = q@x, q@y, q@w; t = np.arctan2(X, Y); r = np.hypot(X, Y); T = np.linspace(-pi, pi, 145); f = t.ravel(); mid = np.zeros(144); ok = np.zeros(144, bool)
    for i in range(144):
        g = np.abs((f-T[i]+pi) % (2*pi)-pi) < .05
        if g.sum() > 5: mid[i] = (r.ravel()[g].min()+r.ravel()[g].max())/2; ok[i] = True
    mid = np.interp(T[:-1], T[:-1][ok], mid[ok]); R = np.interp(t, T, np.r_[mid, mid[0]]); near = lambda a: a[:, :1]+(a-a[:, :1]+pi) % (2*pi)-pi; return np.stack([near(t)*.18, near(np.arctan2(Z, r-R))*.0172], -1)
def finish_(c):
    """Last step: carbon and metal get their picture. What stands still joins 'Detail' (one draw call for all of it)."""
    rim = np.concatenate([l['p'] for l in c.L if l['part'] == 'Pad'] or [np.zeros((1, 3, 3))]).reshape(-1, 3)
    for l in c.L:
        k = l['part']
        if k in ('Gloss', 'Pad') or l.get('look') == 'weave': dress(c, l, 'weave', l.pop('st') if 'st' in l else rim_st(l['p'], rim) if k == 'Pad' else box_st(l['p'], False)); l['c'] = np.full(l['p'].shape, 255.)
        elif k in ('Metal', 'WheelMetal', 'PaddleL', 'PaddleR', 'DialRing'): l['c'] = np.clip(np.array(l['c'], float)*1.12, 0, 255); dress(c, l, 'brush', box_st(l['p'], k in ('Metal', 'PaddleL', 'PaddleR')))
        if k in ('Gloss', 'Metal'): l['part'] = 'Detail'

# ---------------------------------------------------------------- what every old face becomes
GONE_ = ['3.64', '4.12', '4.50', '4.51']
def put(c, O, i, part, col, q=None, much=.0, sw=None, size=.14):
    p, n, u = O.p[i], O.n[i], O.uv[i]; q = np.ones(len(p), bool) if q is None else q
    if not q.any(): return
    p, n = p[q], n[q]; c.raw(part, p, col, 42, 'old', n)
    if much: c.L[-1]['c'] = tone(p.reshape(-1, 3), col, much, size).reshape(-1, 3, 3)
    if sw == 'signs':
        U = c.sheet.uv['signs']; x, y = u[q][..., 0]*1024, (1-u[q][..., 1])*1024; c.L[-1]['uv'] = np.stack([U[0]+(x-OX)/OW*(U[2]-U[0]), U[3]-(y-OY)/OH*(U[3]-U[1])], -1); c.L[-1]['c'] = np.full(p.shape, 255.)
    elif sw: c.L[-1]['uv'][:] = c.sheet.sw(sw); c.L[-1]['c'] = np.full(p.shape, 255.)
def rules(o):
    """piece -> colour of its leather, where it is not black."""
    return dict({i: o['seat'] for i in ('1.81', '4.10', '4.43', '3.111', '3.17', '3.29', '3.49')}, **{i: o['pull'] for i in ('2.5', '1.93', '3.2', '3.129')})
def take(c, O, o):
    R = rules(o); gone = set(GONE_)|set(O.within('3.', (-.62, -.10, -.235), (-.17, .23, .02)))|{i for i in O.p if i[0] in 'wmnc' or i == '2.66'}
    gone |= set(o['keep'])
    for i in O.p:
        if i in gone or i in O.used: continue
        s = O.slot[i]; y = 1024*(1-O.uv[i][..., 1].mean(1)); mid = O.p[i].mean(1)
        if i[0] == 'C':
            if len(O.p[i]) > 440: put(c, O, i, 'Gloss', (40, 40, 42))
            continue
        if i in ('2.27', '2.29', '2.21', '2.64'): s = np.where(s == 9, 10, s)
        if i[0] == 'B': put(c, O, i, 'Hard', (24, 24, 26), s != 3); put(c, O, i, 'Metal', o['trim'], s == 3); continue
        low = (s == 4) & (mid[:, 1] < .02) & (i in ('1.0', '2.0', '3.0')) | (s == 8); put(c, O, i, 'Carpet', o['carpet'], low, .12, size=.3); s = np.where(low, -1, s); put(c, O, i, o['dash'], R.get(i, o['dashcol']), s == 6, .10 if o['dash'] == 'Leather' else .20)
        if o['rail'] != 'Metal' and i in ('1.0', '3.0'): x = np.abs(mid[:, 0]); q = (s == 3) & (x > .080) & (x < .165) & (mid[:, 2] > -.42); put(c, O, i, o['rail'], (62, 62, 65), q); s = np.where(q, -1, s)      # the two long rails beside the console: carbon in the track car
        put(c, O, i, 'Hard', (22, 22, 24), np.isin(s, (2, 5, 12, 13)) | (s == 9) & (y >= 892), .10); put(c, O, i, 'Metal', o['tusk'] if abs(O.mid(i)[0]) > .60 and O.mid(i)[1] < .02 else o['trim'], s == 3); put(c, O, i, 'Metal', (120, 120, 122), s == 10)
        put(c, O, i, 'Suede', (40, 40, 42), s == 4, .06); put(c, O, i, 'Hard', (22, 22, 24), s == 7); put(c, O, i, 'Detail', None or (255,)*3, s == 1, sw='glass'); put(c, O, i, 'Detail', (255,)*3, np.isin(s, (0, 11)), sw='red')
        put(c, O, i, 'Detail', (255,)*3, (s == 9) & (y < 892), sw='signs')

# ---------------------------------------------------------------- the dial: ring, face and needle are parts of their own
FACE = Fr.look((CD, .1434, -.2952), (0, .1409, .9900))
def dial(c, O, o):
    D = FACE.at(0, 0, 0); D.o = D.o+A(*o['move']); D = Fr(D.o, D.x, D.y); u = c.sheet.uv; O.used |= {'2.66'}; put(c, O, '2.66', 'DialRing', (168, 170, 174), O.slot['2.66'] == 3)
    V, F = disc(circle(.0533, 56)); c.add('DialFace', (V, F, np.stack([(u['face'][0]+u['face'][2])/2+V[:, 0]/.107*(u['face'][2]-u['face'][0]), (u['face'][1]+u['face'][3])/2+V[:, 1]/.107*(u['face'][3]-u['face'][1])], 1)), fr=D.at(0, 0, .0004), keep=True)
    q = O.slot['2.4'] == 1; p = O.p['2.4'][q]; S = Fr.look(p.reshape(-1, 3).min(0)*.5+p.reshape(-1, 3).max(0)*.5, D.z); r = S.inv(p); c.raw('Dials', p, (255, 255, 255), 42, 'old', O.n['2.4'][q]); U = u['sides']; k = D.o-S.o; dx, dy = k@S.x, k@S.y      # the side scales sit round the ring
    c.L[-1]['uv'] = np.stack([U[0]+((r[..., 0]-dx)/.190+.5)*(U[2]-U[0]), U[1]+((r[..., 1]-dy)/.140+.5)*(U[3]-U[1])], -1); O.slot['2.4'][q] = -1
    L, w = .0440, .0010; g = A([-w, .0090, 0], [w, .0090, 0], [w*.5, L, 0], [-w*.5, L, 0]); V = np.r_[g+[0, 0, .0009], g]; F = np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]]); c.add('Needle_rpm', (V*[-1, -1, 1]+[0, 0, .0042], F), fr=D, sw='needlered', keep=True)
    f = D.at(0, 0, .0005); W = .107; mm = lambda x, y, z: ((x+W/2)*1000, (W/2-y)*1000, z)
    c.lamps(f, W, W, gap=3.4, left=mm(-.0225, .0150, 7), right=mm(.0225, .0150, 7), high=mm(-.0215, -.0045, 6), low=mm(.0215, -.0045, 6), engine=mm(-.0190, -.0150, 5.5), oil=mm(-.0114, -.0150, 5.5), battery=mm(-.0038, -.0150, 5.5), hand=mm(.0038, -.0150, 5.5), belt=mm(.0114, -.0150, 5.5), fuel=mm(.0190, -.0150, 5.5))
    c.info.update(dial=D, needles=dict(rpm=(0, 0, L, -180, 0)), scales=dict(rpm=('redline', '0:-180,9000:90')))
    c.info['texts'] = 'texts = { { 535, 385, 400, 190, "speed", { 240, 244, 250 }, "SourceSansBold", "m" }, { 535, 640, 160, 150, "gear", { 240, 244, 250 }, "SourceSansBold", "m" } }, size = { 1070, 1070 }'      # for the OwnDials row of the same plate: speed above the line, gear below

# ---------------------------------------------------------------- steering wheel, stalks, paddles
def letters(t, h):
    """Words as flat triangles, h high, middle at 0: a moving part has no picture of its own."""
    from matplotlib.textpath import TextPath; from matplotlib.font_manager import FontProperties
    P = [np.array(q) for q in TextPath((0, 0), t, size=100, prop=FontProperties(fname=WF_+'bahnschrift.ttf')).to_polygons()]; g = None
    for q in sorted([Polygon(q).buffer(0).simplify(1.6) for q in P if len(q) > 3], key=lambda q: -q.area): g = q if g is None else g.symmetric_difference(q)
    T = [np.array(q.exterior.coords)[:3] for x in getattr(g, 'geoms', [g]) for q in shapely.constrained_delaunay_triangles(x).geoms]; T = np.array([q if (q[1]-q[0])@(A([0, 1], [-1, 0])@(q[2]-q[0])) > 0 else q[::-1] for q in T]); V = T.reshape(-1, 2); lo, hi = V.min(0), V.max(0); V = (V-(lo+hi)/2)*h/(hi[1]-lo[1]); return np.c_[V, 0*V[:, 0]], np.arange(len(V)).reshape(-1, 3)
WF_ = 'C:/Windows/Fonts/'
def on(p, up=(0, 1, 0)):
    """The frame of a little flat label."""
    f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]).sum(0); q = p.reshape(-1, 3); return Fr.look((q.min(0)+q.max(0))/2, f, up)
def wheel(c, O, o):
    ids = ['2.57', '2.61', '2.81', '2.82', '2.84']+O.within('3.', (-.62, -.10, -.235), (-.17, .23, .02)); stay = lambda i: O.mid(i)[2]-o['move'][2] > -.080      # (the wheel that turns today is 3 % too flat, its carbon does not meet the grips: this is the other copy, true to size)
    for i in ids:
        s = O.slot[i]; m = O.p[i].mean(1); x, y, z = O.mid(i); O.used.add(i)
        if stay(i):
            r = np.hypot(m[:, 0]-CX, (m[:, 1]-.066)*1.0); lea = s == 6; put(c, O, i, 'WheelMetal', o['frame'], np.isin(s, (3, 10))); put(c, O, i, 'Wheel', o['grip'], lea & (r > .092)); put(c, O, i, 'Wheel', INKY, (lea & (r <= .092)) | np.isin(s, (2, 5, 12, 13, 0, 7, 9, 1))); continue
        part = {'2.57': 'StalkTurn', '3.31': 'StalkTurn', '3.32': 'StalkTurn', '3.53': 'StalkWipe', '3.57': 'StalkWipe', '3.59': 'StalkWipe', '3.34': 'PaddleL', '3.33': 'PaddleL', '3.35': 'PaddleL', '3.36': 'PaddleL', '3.50': 'PaddleR', '3.52': 'PaddleR', '3.56': 'PaddleR'}.get(i)
        if part: put(c, O, i, part, (22, 22, 24) if part[0] == 'S' else o['paddle'], None if part[0] == 'S' else s == 3); part[0] == 'P' and put(c, O, i, part, (30, 30, 31), s != 3); continue
        put(c, O, i, 'Metal', o['trim'], np.isin(s, (3, 10))); put(c, O, i, 'Detail', (255,)*3, s == 0, sw='red'); put(c, O, i, 'Hard', (22, 22, 24), ~np.isin(s, (0, 3, 10)), .06)
    for i in ('c0', 'c1'): put(c, O, i, 'Pad', (46, 46, 48)); O.used.add(i)
    put(c, O, 'c2', 'Wheel', (30, 30, 32)); O.used |= {i for i in O.p if i[0] in 'cmn'}
    f = on(O.p['3.51']); W = (212, 214, 218); c.add('Wheel', letters('ENGINE', .0030), W, f.at(0, .0022, .0012), keep=True); c.add('Wheel', letters('START', .0030), W, f.at(0, -.0022, .0012), keep=True)      # (in 'Wheel': the kit leaves that part where it is)
    ar = [on(O.p[i]) for i in ('3.37', '3.39', '3.40', '3.42')]; mid = np.mean([q.o for q in ar], 0)
    for q in ar: k = Fr.look(q.o, q.z, q.o-mid); c.add('Wheel', (A([-.0016, -.0010, 0], [.0016, -.0010, 0], [0, .0013, 0]), np.array([[0, 1, 2]])), W, k.at(0, 0, .0012), keep=True)

# ---------------------------------------------------------------- pedals, mirror, seams
def down(O, ids, P, d, lift):
    """Points let fall onto the old surface along d."""
    t = Tree(np.concatenate([O.p[i] for i in ids])); P = np.asarray(P, float); d = unit(A(*d)); h, k = t.hit(P, np.repeat(d[None], len(P), 0), 2.); ok = np.isfinite(h) & (k >= 0) & (h < 1.9); return P[ok]+d*(h[ok]-lift)[:, None]
def sew(c, P, up, col, part='Leather', step=.0075, w=.0011):
    """Single stitches in a row along a line."""
    P = np.asarray(P, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; at = lambda t: np.stack([np.interp(t, s, P[:, i]) for i in range(3)], -1)
    for t in np.arange(step/2, s[-1], step): a, b = at(t-.0026), at(t+.0026); c.add(part, bar(.0052, w, .0008, faces='F'), col, Fr((a+b)/2, b-a, np.cross(up, b-a)))
def more(c, O, o):
    mv = A(*o['move']); o['seats'] and o['seats'](c, O, o); O.p['2.73'] = O.p['2.73']+A(*o.get('gas', (0, .011, .044))); put(c, O, '2.73', 'Pedal_Gas', (150, 151, 154)); [put(c, O, i, 'Pedal_Brake', (150, 151, 154)) for i in ('2.71', '2.70', '2.69')]; O.used |= {'2.73', '2.71', '2.70', '2.69'}
    mirror_in(c, Fr.look(A(-.004, .431, -.108)+mv, (-.23, -.10, 1)), w=.222, h=.058, d=.030, r=.020)
    G = c.glasses; c.glass_band(G[comps(G) == 8], .012, off=.006)                            # no line of sky between the windscreen and the roof
    G = Fr.look(A(0, .0290, -.4100)+mv, (0, .229, .973)); c.add('Detail', plate(rect(.186, .0862, .003, 2), .003, .0008), fr=G.at(0, 0, .0040), sw='dark'); c.screen('screen', o['look'], G.at(0, 0, .0080), .177, .0785)      # the middle screen: a dark frame and in it a pane of sleeping glass (part Detail, as the kit wants it); the game's picture lands 3.6 mm in front
    red, z = o['thread'], np.linspace
    for x in (-.050, .050): sew(c, down(O, ['3.0', '4.0'], [(x+mv[0], .20, k+mv[2]) for k in z(.075, .50, 24)], (0, -1, 0), .0012), (0, 1, 0), red)
    sew(c, down(O, ['1.0'], [(k, .030+mv[1], -.262+mv[2]) for k in z(.150, .640, 26)], (0, -1, 0), .0012), (0, 1, 0), red)
    for s in (-1, 1): sew(c, down(O, ['3.1' if s < 0 else '3.130', '2.4' if s < 0 else '1.0'], [(s*.50, y+mv[1], k+mv[2]) for k, y in zip(z(.10, .50, 22), z(.135, .175, 22))], (s, 0, 0), .0012), (-s, 0, 0), red)

def slim(c, tol=.0007, emax=.16):
    """Fewer triangles where the shape does not need them (ct9a's way), but every open edge keeps all its points: the pieces are split by material, a moved edge would be a crack."""
    from ct9a import _thin; a = b = 0
    for l in c.L:
        if len(l['p']) < 40 or l['tag'] != 'old' or l['part'] in ('WheelMetal', 'Wheel', 'Pad') or l['part'].startswith('Needle') or l['part'] in ('Detail', 'Dials', 'DialFace', 'Mirror_In'): continue
        p = l['p'].reshape(-1, 3); _, i, inv = np.unique(np.round(p/2e-6).astype(np.int64), axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); V = p[i]; F = inv.reshape(-1, 3).astype(np.int64); F0 = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
        e = np.stack([F0, np.roll(F0, -1, 1)], 2).reshape(-1, 2); k = np.sort(e, 1); _, q, n = np.unique(k, axis=0, return_inverse=True, return_counts=True); e = e[n[q.ravel()] == 1]; G = _thin(V, np.concatenate([F0, np.c_[e, e[:, 1]], np.c_[e, e[:, 0]]]), .00025 if l['part'] == 'DialRing' else tol, emax, float(np.cos(rad(18)))); G = G[(G[:, 0] != G[:, 1]) & (G[:, 1] != G[:, 2]) & (G[:, 0] != G[:, 2])]
        o = np.argsort(inv, kind='stable'); st = np.r_[0, np.cumsum(np.bincount(inv, minlength=len(V)))]; N0, C0 = l['n'].reshape(-1, 3), l['c'].reshape(-1, 3); fn = unit(np.cross(V[G[:, 1]]-V[G[:, 0]], V[G[:, 2]]-V[G[:, 0]])); n, col = np.zeros((len(G), 3, 3)), np.zeros((len(G), 3, 3))
        for f in range(len(G)):
            for k in range(3): r = o[st[G[f, k]]:st[G[f, k]+1]]; j = r[np.argmax(N0[r]@fn[f])]; n[f, k] = N0[j]; col[f, k] = C0[j]
        a += len(F); b += len(G); l.update(p=V[G], n=n, c=col, uv=np.zeros((len(G), 3, 2)))
    print('  thinner: %d -> %d triangles' % (a, b))

def build(car, side=1, **kw):
    o = {**OPT, 'keep': [], 'seats': None, **kw}; c = Cabin(o['id'], 1, pictures(Sheet(), o)); src = car
    if o['id'] != ID: from car import Car; src = Car(ID)                                     # the sister has the very same inside, 3 mm higher and 6 mm further back in her body: her own copy is squeezed by 1 % in two of its four parts
    O = Old(src, A(*o['move'])); c.opt = o; c.glasses = car.P['SeeThrough_Window']; dial(c, O, o); wheel(c, O, o); more(c, O, o); take(c, O, o); slim(c); finish_(c); eye = [CX, .395, .185]
    c.info.update(eye=eye, tilt=20, wheel=None, old_wheel=None, cover=[], ref=['SeeThrough_Window', 'Body_Trim_p1', 'Body_Trim_p2', 'Body_Trim_p3', 'Body_Trim_p4', 'Body_Grille', 'Body_Lamp'], views=views(eye), old=[k for k in SHORT if k in car.P and k != 'Body_Carbon']+[k for k in car.P if k.startswith('Body_CabinStalk')])
    P = car.P['Body_Carbon']; l = comps(P); g = np.ones(len(P), bool)                         # the carbon of the old inside goes out of the car's shell (rows for carfix in the vault note): the new inside has its own
    for i in np.unique(l):
        q = P[l == i].reshape(-1, 3); a, b = q.min(0), q.max(0)
        if a[2] > -.56 and b[2] < .30 and b[1] < .30 and a[1] > -.084 and max(abs(a[0]), abs(b[0])) < .80: g[l == i] = False
    for t in (car.P, car.N, car.UV): t['Body_Carbon'] = t['Body_Carbon'][g]
    for k in list(car.P):                                                                    # the car's own grilles and lamps stay in the game: under a name with 'Trim' the checks and the test pictures know they are there
        if k.startswith(('Body_Grille', 'Body_Base')): [q.__setitem__(k.replace('Body_', 'Body_Trim'), q.pop(k)) for q in (car.P, car.N, car.UV)]
    return c
def views(eye):
    H = ['Paint', 'Trim']
    return dict(eye=dict(eye=eye, down=14, fov=66), pov=dict(eye=[CX, .36, .13], at=[CX+.03, .06, -.4], fov=52), dials=dict(eye=[CX, .24, .0], at=[CX, .14, -.3], fov=48, hide=['Wheel', 'Pad']), console=dict(eye=[-.02, .40, .16], at=[.0, -.04, -.24], fov=52), side=dict(eye=[.22, .36, .16], at=[-.22, .02, -.28], fov=66), dash=dict(eye=[0, .42, .30], at=[0, .06, -.6], fov=78),
        doorL=dict(eye=[.0, .20, -.05], at=[-.8, .0, -.05], fov=76), doorR=dict(eye=[.0, .20, -.05], at=[.8, .0, -.05], fov=76), seats=dict(eye=[0, .42, -.40], at=[0, -.02, .6], fov=84), feet=dict(eye=[-.36, -.06, .06], at=[-.42, -.30, -.70], fov=66, hide=['Wheel', 'Pad', 'Paddle']), roof=dict(eye=[0, .02, .40], at=[0, .50, -.14], fov=84), rear=dict(eye=[-.2, .44, -.1], at=[.1, .2, 1.2], fov=70),
        openL=dict(eye=[-1.35, .52, .30], at=[-.10, -.02, -.10], fov=58, hide=H+['Leather_door']), open=dict(eye=[-1.20, .55, .55], at=[-.05, .0, -.25], fov=62, hide=H), openR=dict(eye=[1.30, .55, .10], at=[.05, -.02, .0], fov=60, hide=H), top=dict(eye=[0, 2.2, .1], at=[0, 0, .1], fov=52, hide=H+['Suede']), pass_=dict(eye=[-CX, .395, .185], down=16, fov=70), outF=dict(eye=[-1.1, 1.0, -2.4], at=[0, .2, 0], fov=40), outL=dict(eye=[-2.4, .7, .1], at=[0, .15, .1], fov=40))
