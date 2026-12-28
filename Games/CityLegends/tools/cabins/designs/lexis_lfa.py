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
CX, CD = -.3870, -.3910                                                                      # middle of the wheel, middle of the dial
RED, INKY = (150, 20, 28), (27, 27, 29)
OPT = dict(id=ID, seat=RED, grip=RED, pull=RED, carpet=(104, 10, 18), foot=(104, 10, 18), dash='Leather', dashcol=INKY, spine='Leather', trim=(176, 173, 168), frame=(186, 186, 184), rail='Metal', thread=(150, 30, 34), pic='lexis_lfa/17.img', night=(24, 58, 112))

# ---------------------------------------------------------------- the old inside, piece by piece
SHORT = {'Body_Belt': 'B', 'Body_Cabin_p1': '1.', 'Body_Cabin_p2': '2.', 'Body_Cabin_p3': '3.', 'Body_Cabin_p4': '4.', 'SteeringWheel_t20': 'w', 'SteeringWheel_t20.001': 'c', 'SteeringWheel_t20.002': 'm', 'SteeringWheel_t20.003': 'n', 'Body_Carbon': 'C'}
class Old:
    """'2.66' = loose piece 66 of Body_Cabin_p2, w = the wheel, c = its carbon, C = the carbon inside. slot = the plain colour each face had in the old picture (2 plastic, 3 satin metal, 4 roof cloth, 6 leather, 9 drawn, 10 carpet, 1 screen, 0 11 red)."""
    def __init__(s, car):
        s.p, s.n, s.uv, s.slot, s.box, s.used = {}, {}, {}, {}, {}, set()
        for k, t in SHORT.items():
            if k not in car.P: continue
            p, n, u = car.P[k], car.N[k], car.UV[k] % 1; l = comps(p); x, y = u[..., 0].mean(1)*1024, (1-u[..., 1].mean(1))*1024; sl = np.where(y < 41, np.minimum((x//41).astype(int), 13), 9)
            for i in np.unique(l):
                q = l == i; lo, hi = p[q].reshape(-1, 3).min(0), p[q].reshape(-1, 3).max(0)
                if t == 'C' and not (lo[2] > -.56 and hi[2] < .30 and hi[1] < .26 and lo[1] > -.05 and np.abs([lo[0], hi[0]]).max() < .80 and lo[2] > -.56): continue
                j = t+str(i); s.p[j], s.n[j], s.uv[j], s.slot[j], s.box[j] = p[q], unit(n[q]), u[q], sl[q], (lo, hi)
    def mid(s, i): return (s.box[i][0]+s.box[i][1])/2
    def within(s, pre, lo, hi): return [i for i in s.p if i.startswith(pre) and (s.mid(i) > A(*lo)).all() and (s.mid(i) < A(*hi)).all() and i not in s.used]
def same_names(O, car0):
    """The track car's pieces under the standard car's numbers (same shapes, 3 to 8 mm shifted, other order)."""
    R = Old(car0); D = A(.0, .0045, .0065); taken = set(); out = {}
    for j in sorted(R.p, key=lambda j: -len(R.p[j])):
        a, b = R.box[j]; c = [(np.abs(O.box[i][0]-a-D).sum()+np.abs(O.box[i][1]-b-D).sum()+.0002*abs(len(O.p[i])-len(R.p[j])), i) for i in O.p if i not in taken]
        if c and min(c)[0] < .09: i = min(c)[1]; taken.add(i); out[j] = i
    N = {j: i for j, i in out.items()}; N.update({'x'+i: i for i in O.p if i not in taken})
    for f in ('p', 'n', 'uv', 'slot', 'box'): g = getattr(O, f); setattr(O, f, {j: g[i] for j, i in N.items()})
    return O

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
    icon(p, 'temp', 24, 45, 6.4, W, .7); icon(p, 'pump', 25, 92, 6.4, W, .7)
    for yy in (46, 92): p.poly([(160, yy), (168, yy), (171.5, yy-2.2), (172.4, yy-1.2), (168, yy+3.4), (160.6, yy+3.4)], W); p.line([(160.4, yy+.8), (157.6, yy-1.4)], .7, W)
def pictures(s, o):
    s.put('face', 107, 107, lambda p: face(p, o), 3.); s.put('sides', 190, 140, lambda p: sides(p, o), 2.05); signs(s, o['pic'])
    def mesh(p):
        p.box(0, 0, p.w, p.h, (20, 20, 22), .8)
        g = np.random.default_rng(5); a = np.asarray(p.I[0]).astype(float); n = np.asarray(Image.fromarray(g.normal(0, 1, (p.I[0].size[1]//5, p.I[0].size[0]//5)).astype(np.float32)).resize(p.I[0].size, Image.BICUBIC)); p.I[0] = Image.fromarray(np.clip(a*(1+.35*n[..., None]), 0, 255).astype(np.uint8))
    s.put('mesh', 60, 60, mesh, 1.6); return s.pack()

# ---------------------------------------------------------------- what every old face becomes
GONE_ = ['2.61', '2.57', '2.81', '2.82', '2.84', '2.58', '4.12', '4.50', '4.51']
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
    seat = {i: o['seat'] for i in ('4.10', '4.43', '3.111', '3.17')}; return dict(seat, **{i: o['pull'] for i in ('3.10', '3.134')})
def take(c, O, o):
    R = rules(o); gone = set(GONE_)|set(O.within('3.', (-.62, -.10, -.235), (-.17, .23, .02)))|{i for i in O.p if i[0] in 'wmnc' or i[1:2] in 'wmnc' or i.startswith('2.66')}
    if o['keep']: gone |= set(o['keep'])
    for i in O.p:
        if i in gone or i in O.used: continue
        m = O.mid(i); s = O.slot[i]; y = 1024*(1-O.uv[i][..., 1].mean(1)); mid = O.p[i].mean(1)
        if i.lstrip('x')[0] == 'C':
            if np.ptp(O.box[i][0]-O.box[i][1]) > .1 or len(O.p[i]) == 118: put(c, O, i, 'Gloss', (62, 62, 64))
            continue
        if i.lstrip('x')[0] == 'B': put(c, O, i, 'Hard', (24, 24, 26), s != 3); put(c, O, i, 'Metal', o['trim'], s == 3); continue
        L = np.isin(s, (6, 8)); put(c, O, i, 'Leather', R.get(i, o['dashcol']), L, .10)
        put(c, O, i, 'Hard', (22, 22, 24), np.isin(s, (2, 5, 12, 13)) | (s == 9) & (y >= 892), .10); put(c, O, i, 'Metal', o['trim'], np.isin(s, (3,))); put(c, O, i, 'Metal', (120, 120, 122), s == 10)
        put(c, O, i, 'Suede', (40, 40, 42), s == 4, .06); put(c, O, i, 'Hard', (22, 22, 24), s == 7); put(c, O, i, 'Detail', None or (255,)*3, s == 1, sw='glass'); put(c, O, i, 'Detail', (255,)*3, np.isin(s, (0, 11)), sw='red')
        put(c, O, i, 'Detail', (255,)*3, (s == 9) & (y < 892), sw='signs')

def build(car, side=1, **kw):
    o = {**OPT, 'keep': [], **kw}; c = Cabin(o['id'], 1, pictures(Sheet(), o)); O = Old(car)
    if o['id'] != ID: from car import Car; same_names(O, Car(ID))
    c.opt = o; take(c, O, o); eye = [CX, .395, .185]
    c.info.update(eye=eye, tilt=20, wheel=None, old_wheel=None, cover=[], ref=['SeeThrough_Window', 'Body_Trim_p1', 'Body_Trim_p2', 'Body_Trim_p3', 'Body_Trim_p4', 'Body_Grille', 'Body_Lamp'], views=views(eye), old=[k for k in SHORT if k in car.P and k != 'Body_Carbon']+[k for k in car.P if k.startswith('Body_CabinStalk')])
    return c
def views(eye):
    H = ['Paint', 'Trim']
    return dict(eye=dict(eye=eye, down=14, fov=66), pov=dict(eye=[CX, .36, .13], at=[CX+.03, .06, -.4], fov=52), dials=dict(eye=[CX, .24, .0], at=[CX, .14, -.3], fov=48, hide=['Wheel', 'Pad']), console=dict(eye=[-.02, .40, .16], at=[.0, -.04, -.24], fov=52), side=dict(eye=[.22, .36, .16], at=[-.22, .02, -.28], fov=66), dash=dict(eye=[0, .42, .30], at=[0, .06, -.6], fov=78),
        doorL=dict(eye=[.0, .20, -.05], at=[-.8, .0, -.05], fov=76), doorR=dict(eye=[.0, .20, -.05], at=[.8, .0, -.05], fov=76), seats=dict(eye=[0, .42, -.40], at=[0, -.02, .6], fov=84), feet=dict(eye=[-.38, .02, -.12], at=[-.40, -.32, -.75], fov=82), roof=dict(eye=[0, .02, .40], at=[0, .50, -.14], fov=84), rear=dict(eye=[-.2, .44, -.1], at=[.1, .2, 1.2], fov=70),
        openL=dict(eye=[-1.35, .52, .30], at=[-.10, -.02, -.10], fov=58, hide=H+['Leather_door']), open=dict(eye=[-1.20, .55, .55], at=[-.05, .0, -.25], fov=62, hide=H), openR=dict(eye=[1.30, .55, .10], at=[.05, -.02, .0], fov=60, hide=H), top=dict(eye=[0, 2.2, .1], at=[0, 0, .1], fov=52, hide=H+['Suede']), pass_=dict(eye=[-CX, .395, .185], down=16, fov=70), outF=dict(eye=[-1.1, 1.0, -2.4], at=[0, .2, 0], fov=40), outL=dict(eye=[-2.4, .7, .1], at=[0, .15, .1], fov=40))
