"""Ronin CT9A (the 2005-2007 rally saloon, 6-speed manual, Japanese car, driver on the right), second round.
Drawn from photos of three right-hand cars; the main one is the same version, colour and wheels as our outside: sizes, links and reasons in "City Legends/Cars against the real ones/inside ronin_ct9a.md".
What stays from round 1: eye, place of the wheel, roof, pillars, floor, door frames. All numbers in metres (pictures in millimetres)."""
import sys
from kit import *
from car import comps
ID = 'ronin_ct9a'
_B = sys.modules.get('__main__')                                                             # the stalks and the hand brake move: parts of their own
for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', Handbrake='Leather').items():
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS[_v])
# the blacks of the real car, none like the other: soft top, hard lower half, leather, suede (a green black), plates, holes
DASH, MIDP, LOW, FACE, LEA, LEA2, SUE, HOLE = (66, 67, 72), (56, 57, 61), (34, 34, 37), (23, 23, 25), (44, 45, 51), (28, 28, 31), (27, 34, 35), (6, 6, 7)
LINER, PILLAR, CARPET, CARD = (152, 150, 145), (142, 140, 136), (12, 13, 17), (64, 65, 70)
RED, GLOW = (156, 27, 30), (255, 74, 42)
# the dials on their face (metres from its middle): x, y, radius of the ring
KMH, RPM, TEMP, FUEL, LAMP = (-.1015, -.0062, .0475), (.0030, -.0020, .0515), (.0890, .0196, .0230), (.0800, -.0295, .0245), (.1295, -.0151, .0213)
HUB_T, HUB_F = (.0996, .0196), (.0906, -.0295)
FACE_O = [(-.1600, -.0570), (.1600, -.0570), (.1635, .0160), (.1350, .0300), (.1000, .0430), (.0600, .0520), (.0100, .0570), (-.0400, .0565), (-.0900, .0510), (-.1300, .0445), (-.1635, .0360)]
PER, REP = 3.0, dict(weave=.003, grain=.030)                                                 # the woven seat cloth repeats every 3 mm, the grain of the back doors every 30

def pictures(s):
    def dials(p):                                                                            # 327 x 114 mm
        p.box(0, 0, p.w, p.h, (13, 13, 14), .5); X, Y = lambda x: p.w/2+x*1000, lambda y: p.h/2-y*1000
        x, y = X(KMH[0]), Y(KMH[1]); dial(p, x, y, 43.6, -112, 110, 13, 10, [], col=GLOW, w=.5)
        for v in range(0, 261, 20):
            a = np.radians(-112+222*v/260); big = v in (0, 20, 60, 100, 140, 180, 220, 260); r = 30.4 if big else 35.0; p.text(x+np.sin(a)*r, y-np.cos(a)*r, str(v), 5.2 if big else 3.5, GLOW, 'din')
        p.text(x+1, y+15.5, 'km/h', 4.6, GLOW, 'din')
        x, y = X(RPM[0]), Y(RPM[1]); a = lambda v: -110+177*v/9; dial(p, x, y, 47.6, -110, 67, 9, 10, list(range(10)), col=GLOW, size=6.6, inside=.76, w=.55); p.arc(x, y, 45.6, a(7), a(9), 3.6, (232, 26, 24)); p.text(x-9, y-17, 'x1000r/min', 3.4, GLOW, 'din')
        t = np.radians(np.linspace(24, 58, 9)); p.poly([(x+np.sin(q)*13, y-np.cos(q)*13) for q in t]+[(x+np.sin(q)*29, y-np.cos(q)*29) for q in t[::-1]], (58, 13, 12))
        for i, w in enumerate(('TARMAC', 'GRAVEL', 'SNOW')): yy = y+4+i*6; p.frame(x+18.5, yy-2.7, x+40.5, yy+2.7, .3, (120, 36, 24)); p.dot(x+21.2, yy, 1.25, (120, 236, 60) if i == 0 else (40, 26, 22)); p.text(x+31.6, yy, w, 2.7, GLOW, 'narrow')
        p.box(x-18.5, y+26.5, x+14.5, y+43.5, (28, 26, 22), .3, rad=1); p.box(x-17, y+28, x+13, y+42, (146, 136, 106), .25); p.text(x-12.2, y+31.4, 'TRIP', 2.4, (44, 40, 32), 'narrow'); seg7(p, x+3.2, y+29.6, '0.0', 4.2, (44, 40, 32), .14); seg7(p, x-14, y+35.6, '086421', 5, (44, 40, 32), .15)
        for (cx, cy, _), (hx, hy), hi, lo, ic, a0, a1 in ((TEMP, HUB_T, 'H', 'C', 'temp', -132, -45), (FUEL, HUB_F, 'F', 'E', 'pump', -136, -44)):
            hx, hy = X(hx), Y(hy)
            for i, q in enumerate(np.radians(np.linspace(a0, a1, 9))): d = np.array([np.sin(q), -np.cos(q)]); o = np.array([hx, hy]); big = i % 4 == 0; p.line([o+d*21.5, o+d*(17 if big else 19)], 1. if big else .5, GLOW)
            p.arc(hx, hy, 21.5, a0, a1, .5, GLOW); q = np.radians(a1+17); p.text(hx+np.sin(q)*15.8, hy-np.cos(q)*15.8, hi, 4.4, GLOW, 'din'); q = np.radians(a0-14); p.text(hx+np.sin(q)*16.5, hy-np.cos(q)*16.5, lo, 4.4, GLOW, 'din'); icon(p, ic, hx-26.5, hy, 5.2, GLOW)
    s.put('dials', 327, 114, dials, 2.3)
    btn = lambda p, x, y, w, h, t=None, ic=None, z=2.8, col=(33, 34, 37): (p.box(x-.35, y-.35, x+w+.35, y+h+.35, (8, 8, 9), .4, rad=1), p.box(x, y, x+w, y+h, col, .45, rad=.8), p.text(x+w/2, y+h/2, t, z, DIMW, 'narrow') if t else None, icon(p, ic, x+w/2, y+h/2, z*1.5, DIMW) if ic else None)
    def radio(p):                                                                            # 182 x 53 mm: a disc unit of its time, our own drawing; the long window sleeps, the game writes in it
        p.box(0, 0, p.w, p.h, (24, 25, 28), .38); p.frame(.8, .8, p.w-.8, p.h-.8, .5, (62, 63, 68), .35); p.box(36, 5, 146, 9.6, (4, 4, 5), .3, rad=1.6); p.line([(36, 10.4), (146, 10.4)], .5, (70, 71, 76)); p.box(34, 15, 142, 32, (9, 7, 7), .1, rad=1)
        for x in (13, 169): p.dot(x, 26, 8.6, (8, 8, 9), .4)
        for i in range(6): btn(p, 39+i*17.2, 37.5, 14, 6.5, str(i+1), z=2.6, col=(46, 47, 51))
        for x, y, t in ((5, 5, 'CD'), (18, 5, 'MD'), (152, 5, 'EQ'), (165, 5, 'DISP'), (5, 42, 'AM'), (19, 42, 'FM'), (149, 42, 'SCAN'), (164, 42, 'TA')): btn(p, x, y, 11, 6, t, z=2.3)
    s.put('radio', 182, 53, radio, 2.2)
    def gauge(kind):
        def d(p):                                                                            # a small dark gauge, 46 mm: volts, oil temperature, boost
            p.box(0, 0, 46, 46, (21, 22, 25), .35); q = (190, 194, 200); a0, a1 = (-60, 60) if kind == 0 else (-90, 90) if kind == 1 else (-135, 120); n = (4, 4, 6)[kind]; dial(p, 23, 23+(5 if kind < 2 else 0), 19.5 if kind < 2 else 18.5, a0, a1, n, 5, (['8', '', '12', '', '16'], ['50', '', '100', '', '150'], ['1', '.5', '0', '.5', '1', '1.5', '2'])[kind], col=q, size=3.3, inside=.70, w=.5)
            p.text(23, 36 if kind < 2 else 33.5, ('V', 'OIL', 'x100')[kind], 3, q, 'narrow'); a = np.radians((18, -28, -40)[kind]); c = (23, 23+(5 if kind < 2 else 0)); u = np.array([np.sin(a), -np.cos(a)]); p.line([c-u*4, c+u*16.5], .95, (255, 112, 30)); p.dot(*c, 2.5, (10, 10, 11), .4)
        return d
    for i in range(3): s.put('g%d' % i, 46, 46, gauge(i), 2.1)
    def climate(p):                                                                          # 206 x 68 mm: air, fan, warmth
        p.box(0, 0, p.w, p.h, (26, 27, 30), .55); y = 29
        for a in np.linspace(-125, 125, 8): q = np.radians(a); p.dot(36+np.sin(q)*23, y-np.cos(q)*23, .7, DIMW)
        for a, ic in ((-90, 'face'), (-54, 'face'), (18, 'face'), (54, 'car'), (90, 'front')): q = np.radians(a); icon(p, ic, 36+np.sin(q)*28.5, y-np.cos(q)*27, 4.6, DIMW, .4)
        for k in range(13): a = -100+k*200/12; p.arc(103, y, 23.4, a, a+11, .5+1.7*k/12, DIMW)
        icon(p, 'fan', 103+30, y+6, 5.2, DIMW); p.text(103-29.5, y+5, 'OFF', 3, DIMW, 'narrow')
        for k in range(12): f = k/11; p.arc(170, y, 24, -128+k*22, -128+k*22+17, 1.8, (int(50+170*f), int(100-60*f), int(212-180*f)) if k in (0, 1, 2, 9, 10, 11) else DIMW)
        for a, t in ((-90, '20'), (0, '25'), (90, '30')): q = np.radians(a); p.text(170+np.sin(q)*29, y-np.cos(q)*27, t, 3.3, DIMW, 'narrow')
    s.put('climate', 206, 68, climate, 1.9)
    face = (30, 31, 34); small = lambda ic, lamp: lambda p: (p.box(0, 0, p.w, p.h, face, .5, rad=1), icon(p, ic, p.w/2, p.h/2+1.2, 7, LIT, .55), p.box(p.w/2-3, 1.6, p.w/2+3, 2.6, lamp))
    s.put('rear', 17, 13, small('rear', (60, 40, 24)), 2.2); s.put('recirc', 17, 13, small('recirc', (255, 128, 30)), 2.2)
    s.put('clock', 68, 21.5, lambda p: (p.box(0, 0, p.w, p.h, (8, 8, 9), .1, rad=1.2)), 1.2); s.put('hazard', 60, 21.5, lambda p: (p.box(0, 0, p.w, p.h, (158, 32, 40), .42, rad=1.5), icon(p, 'hazard', 30, 11, 9.5, (240, 232, 226), .8)), 2.)
    return pictures2(s)
def pictures2(s):
    """Second half of the pictures: switches, stalks, seat cloth, felt, grille."""
    def fold(p, kind):
        p.box(0, 0, p.w, p.h, (21, 22, 24), .45, rad=1.5)
        if kind == 'mirror': p.ring(p.w/2, 22, 12.5, .5, (70, 71, 76)); p.dot(p.w/2, 22, 12, (32, 33, 36), .45); [icon(p, k, p.w/2+x, 22+y, 3.6, LIT) for k, x, y in (('up', 0, -8), ('down', 0, 8), ('left', -8, 0), ('right', 8, 0))]; p.box(p.w/2-9, 2.6, p.w/2+9, 7, (34, 35, 38), .45, rad=1); p.text(p.w/2-6.4, 4.8, 'L', 2.8, LIT, 'narrow'); p.text(p.w/2+6.4, 4.8, 'R', 2.8, LIT, 'narrow'); p.box(p.w/2-1.4, 3, p.w/2+1.4, 6.6, (62, 63, 68), .4)
        if kind == 'fog': p.box(1.5, 1.5, p.w-1.5, p.h-1.5, (31, 32, 35), .45, rad=1.2); icon(p, 'beam', p.w/2, p.h*.40, 8.5, LIT, .7); p.line([(p.w/2-1, p.h*.40-3.6), (p.w/2+1, p.h*.40+3.8)], .6, LIT); p.box(p.w/2-1.5, p.h*.78, p.w/2+1.5, p.h*.78+1.6, (70, 200, 60))
        if kind == 'axle':                                                                   # two axles, four wheels, the coupling in the middle
            p.box(1.2, 1.2, p.w-1.2, p.h-1.2, (28, 29, 32), .4, rad=2); m = p.w/2; [p.box(m+a*5.6-1.25, y-3, m+a*5.6+1.25, y+3, LIT, rad=.6) for a in (-1, 1) for y in (7.4, 21.6)]; [p.line([(m-5, y), (m+5, y)], .8, LIT) for y in (7.4, 21.6)]; p.line([(m, 7.4), (m, 21.6)], .8, LIT); p.box(m-3, 12.2, m+3, 16.8, (28, 29, 32), .4, rad=.5); p.frame(m-3, 12.2, m+3, 16.8, .7, LIT, rad=.5); p.box(m-2, 25.4, m+2, 26.6, (255, 128, 30))
    s.put('mirror', 44, 38, lambda p: fold(p, 'mirror'), 2.); s.put('fog', 21, 32, lambda p: fold(p, 'fog'), 2.); s.put('axle', 18, 30, lambda p: fold(p, 'axle'), 2.4)
    s.put('st_wipe', 34, 15, lambda p: (p.box(0, 0, p.w, p.h, (23, 23, 25), .5), icon(p, 'wiper', 8, 7.6, 8, LIT, .7), [p.text(22, y, t, 2.7, LIT, 'narrow') for y, t in ((3.4, 'INT'), (7.6, 'LO'), (11.8, 'HI'))]), 2.4)
    s.put('st_light', 34, 15, lambda p: (p.box(0, 0, p.w, p.h, (23, 23, 25), .5), icon(p, 'beam', 26, 7.5, 9, LIT, .8), p.dot(13, 4.4, 1.6, LIT), p.dot(13, 4.4, .8, (23, 23, 25)), p.text(13, 10.8, 'OFF', 2.9, LIT, 'narrow')), 2.4)
    s.put('key', 50, 50, lambda p: (p.box(0, 0, 50, 50, (24, 24, 26), .5), [p.text(25+16*np.sin(np.radians(a)), 25-19*np.cos(np.radians(a)), t, 4.2, DIMW, 'narrow') for a, t in ((-100, 'LOCK'), (-48, 'ACC'), (0, 'ON'), (48, 'START'))]), 1.2)
    rock = lambda ic: lambda p: (p.box(0, 0, p.w, p.h, (17, 18, 20), .35, rad=1.6), p.box(1, p.h*.5, p.w-1, p.h-1, (30, 31, 34), .4, rad=1.2), p.line([(1.4, p.h*.48), (p.w-1.4, p.h*.48)], .6, (120, 122, 128)), icon(p, ic, p.w/2, p.h*.26, 5, LIT, .5))
    s.put('window', 17, 21, rock('window'), 2.); s.put('lock', 17, 12, lambda p: (p.box(0, 0, p.w, p.h, (17, 18, 20), .35, rad=1.6), icon(p, 'lock', p.w/2, p.h/2, 6, LIT, .5)), 2.)
    s.put('seat', 26, 16, lambda p: (p.box(0, 0, p.w, p.h, (20, 21, 23), .45, rad=1.2), icon(p, 'left', 7, 8, 5, DIMW), icon(p, 'right', 19, 8, 5, DIMW), p.box(12.4, 3, 13.6, 13, (70, 71, 76))), 2.)
    def weave(p):                                                                            # knitted cloth: rows of small dark meshes, every second row moved by half
        p.box(0, 0, p.w, p.h, (96, 98, 105), .8)
        for j in range(-1, int(p.h/(PER/2))+2): [p.dot(x+PER/2*(j % 2), j*PER/2+.4, .52, (17, 18, 20), .9) for x in np.arange(0, p.w+PER, PER)]
    s.put('weave', 66, 66, weave, 2.6); s.put('felt', 240, 120, cloth(base=(35, 38, 51), style='plain', seed=8), 1.1, r=.97)
    def mesh(p):                                                                             # the door grille
        p.box(0, 0, p.w, p.h, (37, 38, 41), .8)
        for j, y in enumerate(np.arange(1.2, p.h, 2.2)): [p.dot(x, y, .66, (10, 10, 11), .9) for x in np.arange(1.2+(j % 2)*1.25, p.w, 2.5)]
    def lacquer(low, k):                                                                     # black lacquer: what a cabin mirrors in it, painted soft (a light band along the lower edge, a thin one under the upper)
        def d(p):
            p.box(0, 0, p.w, p.h, (9, 9, 10), .09); w, h = p.I[0].size; x, y = np.meshgrid((np.arange(w)+.5)/w*p.w, p.h-(np.arange(h)+.5)/h*p.h); e = y-low(x); f = .30+.70*smooth(p.w*k[1], p.w*k[0], x); v = (104*smooth(k[2]-k[3], k[2]-k[3]+1.6, e)*smooth(k[2]+k[3]*.8, k[2]+k[3]*.2, e)+20*smooth(k[2]+k[3]*2.6, k[2]+k[3], e)*smooth(k[2]-k[3], k[2], e))*f+(28*np.exp(-((p.h-y-3.0)/1.2)**2) if len(k) < 5 else 84*smooth(4.2, 5.4, p.h-y)*smooth(10.4, 7.2, p.h-y))*(.4+.6*np.sin(x/p.w*pi)**2)
            p.I[0] = Image.fromarray(np.clip(A(9, 9, 10)+v[..., None]*A(.97, 1, 1.07), 0, 255).astype(np.uint8))
        return d
    s.put('strip', 830, 90, lacquer(curve([0, 25, 100, 200, 300, 375, 420, 450, 480, 830], [82, 76, 63, 51.5, 41.5, 32, 20.5, 7.5, 0, 0]), (.30, .62, 15, 5.5)), .8); s.put('frame', 318, 146, lacquer(lambda x: 0*x, (.05, .70, 8, 3.2, 1)), .8)
    def grain(p):                                                                            # the back doors' plastic: a leather grain that repeats every 30 mm without a seam
        n = 96; q = np.abs(np.fft.fftfreq(n))[:, None]**2+np.abs(np.fft.fftfreq(n))[None]**2; g = np.random.default_rng(4).normal(size=(n, n)); w = np.real(np.fft.ifft2(np.fft.fft2(g)*np.exp(-((np.sqrt(q)-.17)/.045)**2))); w = np.clip(w/w.std(), -1.6, 1.6); w = np.tile(w, (3, 3)); p.box(0, 0, p.w, p.h, (57, 58, 63), .62)
        p.I[0] = Image.fromarray(np.clip(A(57, 58, 63)*(1+.13*np.asarray(Image.fromarray(w.astype(np.float32)).resize(p.I[0].size, Image.BICUBIC))[..., None]), 0, 255).astype(np.uint8))
    s.put('grain', 90, 90, grain, 2.6); s.put('silver', 16, 16, lambda p: p.box(0, 0, 16, 16, (108, 109, 112), .40, .55), 1.5); s.put('mesh', 128, 112, mesh, 1.5); return s.pack()

# ---------------------------------------------------------------- 0. small helpers
def facing(g, D):
    """The shape turned so that most of it looks towards D."""
    V, F = g[0], g[1]; n = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]).sum(0); return g if n@A(*D) > 0 else flip(g)
def rays(o, n, m):
    """An outline as n points, one on every ray from m: two outlines treated so can be joined point by point."""
    B = Polygon(o).exterior; t = np.linspace(0, 2*pi, n, endpoint=False)+.01; return np.array([min(np.array([q.coords[0] for q in getattr(B.intersection(LineString([m, A(*m)+A(np.cos(a), np.sin(a))*2])), 'geoms', [B.intersection(LineString([m, A(*m)+A(np.cos(a), np.sin(a))*2]))])]), key=lambda p: np.hypot(*(p-m))) for a in t])
def line(c, P, r=.0009, col=(12, 12, 13), part='Hard', up=(0, 1, 0), closed=False): c.add(part, tube(np.asarray(P, float), r, 3, up, closed, caps=False), col)
def tiled(c, look, st):
    """Metres on the cloth (triangle x corner x 2) -> places in the picture; cloth that repeats starts again inside every triangle."""
    u, S = c.sheet.uv[look], A(*c.sheet.size_m[look]); pq = REP.get(look); st = st-np.floor(st.min(1)/pq)[:, None]*pq if pq else (st-st.reshape(-1, 2).min(0))/max(1, *(np.ptp(st.reshape(-1, 2), axis=0)/S)); return A(u[0], u[1])+np.clip(st/S, .002, .998)*A(u[2]-u[0], u[3]-u[1])
def quilt(c, P, mat, looks, fr=None, crease=62, ST=None, tag=''):
    """One skin of several materials: P = m x n x 3 net of points, mat = (m-1) x (n-1) letters (' ' = a hole), looks[letter] = (part, colour) or (part, 'picture'). ST = m x n x 2: metres on the cloth, for the pictures.
    The shine runs on over the borders: the normals are made for the whole skin."""
    m, n = P.shape[:2]; V, F = grid(P); i, j = F.min(1)//n, (F % n).min(1); let = np.asarray(mat)[i, j]; n0 = len(c.L)
    for k in dict.fromkeys(let):
        if k == ' ': continue
        f = F[let == k]; part, look = looks[k]
        if not isinstance(look, str): c.add(part, (V, f), (255, 255, 255) if look[0] == 'sw' else look, fr, crease, tag=tag, sw=look[1] if look[0] == 'sw' else None); continue
        st = np.asarray(ST, float).reshape(-1, 2)[f]; c.add(part, (V[f].reshape(-1, 3), np.arange(len(f)*3).reshape(-1, 3), tiled(c, look, st).reshape(-1, 2)), (255, 255, 255), fr, crease, tag=tag); c.L[-1].update(st=st, look=look)
    p = np.concatenate([l['p'] for l in c.L[n0:]]); N = normals(p.reshape(-1, 3), np.arange(len(p)*3).reshape(-1, 3), crease); k = 0
    for l in c.L[n0:]: l['n'] = N[k:k+len(l['p'])]; k += len(l['p'])
def lay(c, part, o, f, lift, depth, bevel, col=(255, 255, 255), sw=None, holes=(), seg=2, pic=None, fr=None, xs=(), ys=(), box=None):
    """A flat piece in frame f, lift in front of it; pic = its picture over the whole outline (or over box = x0, y0, x1, y1)."""
    b = None if pic is None else (*(box or (*np.min(o, 0), *np.max(o, 0))), *c.sheet.uv[pic]); c.add(part, plate(o, depth, bevel, holes, seg, b, xs, ys), col, f.at(0, 0, lift), 50, keep=pic is not None, sw=sw)

from numba import njit
@njit(cache=True)
def _thin(V, F, tol, emax, cmin):
    """Takes points out of a mesh (each slides onto a neighbour) as long as nothing moves more than tol; edges stay where they are, no triangle gets longer than emax."""
    nv, nf = len(V), len(F); alive = np.ones(nf, np.bool_); err = np.zeros(nv); nb = np.zeros(96, np.int64); ec = np.zeros(96, np.int64)
    for it in range(40):
        cnt = np.zeros(nv+1, np.int64)
        for f in range(nf):
            if alive[f]:
                for k in range(3): cnt[F[f, k]+1] += 1
        st = np.cumsum(cnt); adj = np.zeros(st[-1], np.int64); at = st[:-1].copy(); lock = np.zeros(nv, np.bool_); done = 0
        for f in range(nf):
            if alive[f]:
                for k in range(3): adj[at[F[f, k]]] = f; at[F[f, k]] += 1
        for q in range(nv):
            u = (q*7919+it*131) % nv
            if lock[u] or st[u+1] == st[u] or st[u+1]-st[u] > 40: continue
            m = 0
            for i in range(st[u], st[u+1]):
                for k in range(3):
                    w = F[adj[i], k]
                    if w == u: continue
                    j = 0
                    while j < m and nb[j] != w: j += 1
                    if j == m: nb[m] = w; ec[m] = 0; m += 1
                    ec[j] += 1
            b = 0; bad = False
            for j in range(m): b += ec[j] == 1; bad |= ec[j] > 2 or lock[nb[j]]
            if bad or (b != 0 and b != 2): continue
            best, bv = tol, -1
            for j in range(m):
                v = nb[j]
                if b == 2:
                    if ec[j] != 1: continue
                    for k in range(m):
                        if k != j and ec[k] == 1: w = nb[k]
                    d = V[w]-V[v]; l = np.sqrt((d**2).sum()); t = ((V[u]-V[v])*d).sum()/max(l*l, 1e-18)
                    if t < 0 or t > 1 or l > emax or np.sqrt(((V[u]-V[v]-t*d)**2).sum()) > tol*.5: continue
                common = 0
                for k in range(m):
                    if k == j: continue
                    hit = False
                    for i in range(st[v], st[v+1]): g = F[adj[i]]; hit |= g[0] == nb[k] or g[1] == nb[k] or g[2] == nb[k]
                    common += hit
                if common != ec[j]: continue
                cost = 0.; ok = True
                for i in range(st[u], st[u+1]):
                    g = F[adj[i]]
                    if g[0] == v or g[1] == v or g[2] == v: continue
                    a, e, c = V[g[0]], V[g[1]], V[g[2]]; n0 = np.cross(e-a, c-a); a, e, c = (V[v] if g[0] == u else a), (V[v] if g[1] == u else e), (V[v] if g[2] == u else c); n1 = np.cross(e-a, c-a); l0, l1 = np.sqrt((n0**2).sum()), np.sqrt((n1**2).sum()); L = max(((e-a)**2).sum(), ((c-a)**2).sum(), ((c-e)**2).sum())
                    if l1 < .03*L or L > emax*emax or (n0*n1).sum() < cmin*l0*l1: ok = False; break
                    cost = max(cost, abs(((V[u]-V[v])*n1).sum())/l1)
                if ok and cost+err[u] <= best: best = cost+err[u]; bv = v
            if bv < 0: continue
            for i in range(st[u], st[u+1]):
                f = adj[i]
                if F[f, 0] == bv or F[f, 1] == bv or F[f, 2] == bv: alive[f] = False
                else:
                    for k in range(3):
                        if F[f, k] == u: F[f, k] = bv
            err[bv] = max(err[bv], best); lock[u] = lock[bv] = True; done += 1
            for j in range(m): lock[nb[j]] = True
        if not done: break
    return F[alive]
def thin(c, tol=.00065, emax=.13):
    """Every piece (flat pictures left out) with only as many triangles as its shape needs; the shine stays as it was drawn."""
    a = b = 0
    for l in c.L:
        cloth = 'st' in l
        if l['tag'] or len(l['p']) < 40 or l['part'].startswith('Needle') or not cloth and np.ptp(l['uv'].reshape(-1, 2), axis=0).max() > 1e-9: continue
        p = l['p'].reshape(-1, 3); _, i, inv = np.unique(np.round(p/2e-6).astype(np.int64), axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); V = p[i]; F = inv.reshape(-1, 3).astype(np.int64); F0 = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]; G = _thin(V, F0.copy(), l['tol'] if 'tol' in l else .00095 if l['part'] in ('Leather', 'Suede', 'Carpet') or cloth and l['look'] == 'weave' else .00095 if l['part'].startswith('Door') else tol, .055 if cloth else emax, float(np.cos(rad(16)))); a += len(F); b += len(G)
        o = np.argsort(inv, kind='stable'); st = np.r_[0, np.cumsum(np.bincount(inv, minlength=len(V)))]; N0, C0 = l['n'].reshape(-1, 3), l['c'].reshape(-1, 3); fn = unit(np.cross(V[G[:, 1]]-V[G[:, 0]], V[G[:, 2]]-V[G[:, 0]])); n, col = np.zeros((len(G), 3, 3)), np.zeros((len(G), 3, 3))
        for f in range(len(G)):
            for k in range(3): r = o[st[G[f, k]]:st[G[f, k]+1]]; j = r[np.argmax(N0[r]@fn[f])]; n[f, k] = N0[j]; col[f, k] = C0[j]
        l.update(p=V[G], n=n, c=col, uv=tiled(c, l['look'], l['st'].reshape(-1, 2)[i][G]) if cloth else np.broadcast_to(l['uv'][:1, :1], (len(G), 3, 2)).copy())
        if cloth: l['st'] = l['st'].reshape(-1, 2)[i][G]
    print('  thinner: %d -> %d triangles' % (a, b)); return c

# ---------------------------------------------------------------- 1. the dash
ZW = curve([0, .3, .45, .58, .66, .72], [-1.082, -1.068, -1.042, -1.012, -.984, -.965]); TOP = curve([-1.10, -1.0, -.92, -.80, -.745, -.60], [.0790, .0835, .0812, .0735, .0640, .052])
LIP = curve([.150, .176, .20, .225, .26, .30, .345, .385, .43, .48, .52, .56, .60, .64, .72], [.050, .056, .067, .082, .102, .116, .1240, .1260, .124, .115, .102, .087, .073, .063, .057]); wide = lambda q: np.interp(q[..., 2], [-1.0, -.95, -.89, -.84, -.77, -.735, -.72, -.6], [.655, .684, .712, .726, .725, .706, .697, .694])
_a = rad(40); V = Fr.look((0, .0045, -.670), (0, np.sin(_a), np.cos(_a))); onV = lambda v, d=0.: (-.670-v*np.sin(_a)+d*np.cos(_a), .0045+v*np.cos(_a)+d*np.sin(_a))                                    # the leaning strip with the middle vents: (z, y) of a point v up on it
_s = rad(26); S = Fr.look((0, -.138, -.5865), (0, np.sin(_s), np.cos(_s))); sy = lambda y: (y+.138)/np.cos(_s); zs = lambda y: -.5865-(y+.138)*np.tan(_s)                                              # the leaning face of the middle stack
end = lambda x: smooth(.655, .70, abs(x)); KS = np.array((0, .08, .25, .45, .65, .84, 1.))
def left(x):
    w = ZW(abs(x))+.012; zz = w+(-.752-w)*KS; e = end(x); y = TOP(zz)-.012*e-.006*smooth(w+.09, w, zz); q = soft([(zz[-1], y[-1]), (-.728, .0565), (-.712, .0500), onV(.0475), onV(.0440)], [0, .012, .010, .006, 0], 3); return np.array(list(np.stack([zz[:-1], y[:-1]], 1))+list(q))
def right(x):
    l = float(LIP(x)); w = ZW(abs(x))+.012; e = end(x); zz = w+(-.672-w)*KS; y = TOP(zz)+(l-TOP(zz))*smooth(-.94, -.715, zz)-.010*e; q = soft([(zz[-1], y[-1]), (-.650, l-.0015-.010*e), (-.6345, l-.0040-.010*e), (-.6300, l-.0105-.008*e), (-.6375, l-.0165-.006*e)], [0, .010, .006, .005, 0], 3); return np.array(list(np.stack([zz[:-1], y[:-1]], 1))+list(q))
# below the strip: a swelling soft panel, a step (LEDGE), under it the glove box and the knee panel drawn back
LEDGE = curve([.10, .17, .22, .30, .40, .55, .69], [-.178, -.172, -.146, -.124, -.114, -.108, -.106]); BULGE = curve([-.262, -.235, -.21, -.185, -.160, -.135, -.105, -.085, -.060, -.044, -.0300, -.0268, .0375], [-.800, -.690, -.632, -.6165, -.610, -.6095, -.6115, -.6145, -.6215, -.6305, -.6418, -.6460, -.6990])
def front(x, s):
    """The section under the strip at x (s = side): (z, y) from the strip's upper edge down to the bottom."""
    a = abs(x); l = float(LEDGE(a)); y0 = .0375 if s < 0 or a < .178 else float(np.interp(a, [.178, .556, .564, .70], [-.0300, -.0300, -.0085, -.0085])); up = np.r_[y0, y0+(l-y0)*A(.13, .26, .40, .54, .68, .82, .94), l]; lo = np.r_[l-.0045, l-.0100, l+(-.258-l)*A(.22, .42, .60, .75, .87, .95, 1.)]; y = np.r_[up, lo]
    if y0 < 0 and a > .56: y[1:7] = (-.0160, -.0290, -.0420, -.0560, -.0690, -.0760)          # rows that end where the outer vent's opening ends
    if y0 > 0 and a > .54: y[1:8] = (.0200, -.0060, -.0190, -.0320, -.0450, -.0580, -.0680)
    z = BULGE(y)-.0020; z[len(up):] -= .0100*np.r_[0, 1, 1, 1, .9, .7, .4, .2, .1]
    k = 1-smooth(np.interp(y, [-.16, -.05], [.115, .150]), .245, a); st = zs(np.maximum(y, -.250))-.0090; z = np.where(y > -.030, z, z+(st-z)*k); return np.stack([z-.016*smooth(.672, .70, a), y], 1)
XF = np.r_[.10, .112, .124, .136, .148, .160, .172, .185, .20, .22, .245, .28, .33, .39, .45, .51, .5655, .588, .612, .636, .660, .6765, .685, .692]
VENT = {-1: (-.0350, -.6060), 1: (-.0460, .6170)}                                              # the end vents: y and x of the opening's middle, 111 x 60 mm
def dash(c):
    add = c.add
    for f, xs in ((left, np.r_[-.727, -.703, -.688, -.672, -.655, np.linspace(-.62, .12, 12), .150, .178]), (right, np.r_[.178, .19, .205, .225, .25, np.linspace(.28, .50, 10), .53, .56, .60, .64, .668, .685, .703, .727])):
        s = np.array([f(x) for x in xs]); P = np.stack([np.repeat(xs[:, None], s.shape[1], 1), s[..., 1], s[..., 0]], -1); g = grid(np.swapaxes(P, 0, 1)); add('Hard', g, tone(g[0], DASH, .13, .16), crease=50); q = c.L[-1]['p']; q[..., 0] = np.clip(q[..., 0], -wide(q), wide(q))
    # the airbag lid (a fine line), the de-mist slots at the windscreen, the little slanted grilles at the pillars
    o = cuts(rect(.36, .15, .018, 3, -.40, -.905), xs=np.linspace(-.56, -.24, 6), ys=(-.96, -.87)); line(c, np.stack([o[:, 0], TOP(o[:, 1])+.0002, o[:, 1]], 1), .0011, (20, 20, 22), closed=True)
    for x0, x1 in ((-.50, -.08), (.08, .50)): xm = np.linspace(x0, x1, 9); add('Hard', sweep(np.stack([xm, TOP(ZW(np.abs(xm))+.040)-.0012+.0046, ZW(np.abs(xm))+.040], 1), rect(.0105, .0014), (0, 1, 0)), (12, 12, 13))
    for s in (-1, 1):
        f = Fr.look((s*.612, float(TOP(-.815)) if s < 0 else .0745, -.815), (0, 1, .10), (s*.22, 0, -1)); o = poly([(-.035, -.026), (.035, -.026), (.030, .026), (-.030, .026)], .006, 3); add('Hard', plate(inset(o, -.0042), .010, .0030, [(o, .0036, .001)]), DASH, f.at(0, 0, .0076)); add('Hard', disc(o, .0040), HOLE, f)
        for k in range(5): add('Hard', bar(.066-.0016*k, .0026, .0060, faces='FUD'), (30, 30, 33), f.at(0, -.0195+k*.0098, .0072).turn('x', -25))
    # the panel under the strip, all along; its openings are where the end vents sit
    for s in (-1, 1):
        yv, xv = VENT[s]; hole = inside(x=(.5650, .6770), y=(yv-.0345, yv+.0305)); Q = np.stack([np.stack([np.full(18, s*x), q[:, 1], q[:, 0]], -1) for x in XF for q in (front(s*x, s),)], 1)
        g = skin(Q, [lambda q, h=hole: h(q*[s, 1, 1])]); g = g if s > 0 else flip(g); add('Hard', g, tone(g[0], MIDP, .12, .15, 7), crease=38)
    q = np.stack([[[x, front(abs(x), -1)[i, 1], front(abs(x), -1)[i, 0]] for x in (-.10, 0, .10)] for i in range(18)]); add('Hard', facing(grid(q), (0, 0, 1)), LOW, crease=38)
    # the closed ends of the dash, seen with a door open
    for s, f in ((-1, left), (1, right)):
        q = [tuple(v) for v in f(s*.690) if -.96 < v[0]]+[tuple(v) for v in front(s*.690, s)]+[(-.955, -.270)]; o = Polygon(q).buffer(0); o = max(getattr(o, 'geoms', [o]), key=lambda g: g.area); V_, F_ = fill(np.array(o.exterior.coords)[:-1][::1 if o.exterior.is_ccw else -1]); add('Hard', facing((np.c_[np.full(len(V_), s*.6905), V_[:, 1], V_[:, 0]], F_), (s, 0, 0)), LOW)
    face = lambda x, y, s: float(np.interp(-y, -front(s*x, s)[:, 1], front(s*x, s)[:, 0]))      # z of the panel at (x, y)
    # ---- the end vents: a round-cornered frame, five blades, upright vanes, the thumb wheel on the outer side
    for s in (-1, 1):
        yv, xv = VENT[s]; xv = s*abs(xv); za, zb = face(.62, yv+.032, s), face(.62, yv-.036, s); up = unit(A(0, .068, za-zb)); f = Fr.look((xv, yv, (za+zb)/2+.0080), np.cross(A(1, 0, 0), up), up); o = rect(.1300, .0800, .013, 4, s*.0070, 0); h = rect(.1000, .0560, .007, 3, -s*.0060, 0); w = rect(.0085, .0400, .003, 2, s*.0610, 0)
        lay(c, 'Hard', o, f, 0, .032, .0042, FACE, holes=[(h, .004, .0012), (w, .003, .0008)], seg=3); vent(c, f.at(-s*.0060, 0, -.0025), .0995, .0555, 5, .030, -10, vanes=7, r=.0068); add('Hard', recess(inset(w, -.0004), .008, .0005), HOLE, f.at(0, 0, -.0020)); g = lathe_x(.0165, .0062, 16); add('Hard', g, (34, 34, 37), f.at(s*.0610, 0, -.0125))
    # ---- glove box: the lid's line, the little square pull; on the driver's side the sunk plate with the fog lamp and mirror switches
    P = [(x, float(LEDGE(x))-.0125) for x in np.linspace(.652, .235, 9)]+[(.2285, -.17), (.232, -.205)]+[(x, -.226) for x in np.linspace(.245, .640, 7)]+[(.655, -.205), (.657, -.16)]; line(c, [[-x, y, face(x, y, -1)+.0004] for x, y in P], .0014, (12, 12, 13), up=(0, 0, 1), closed=True)
    f = Fr.look((-.430, -.1440, face(.43, -.144, -1)), (0, -.06, 1)); lay(c, 'Hard', rect(.0820, .0400, .006, 3), f, .0050, .008, .0020, LOW, holes=[(rect(.0700, .0280, .004, 2), .004, .0010)]); add('Hard', recess(rect(.0704, .0284, .004, 2), .0060, .001), (15, 15, 17), f.at(0, 0, .0040)); lay(c, 'Hard', rect(.0660, .0140, .003, 2, 0, .0062), f, .0046, .003, .0012, (34, 34, 37))
    f = Fr.look((.6030, -.1420, face(.603, -.142, 1)), (0, .02, 1)); o = rect(.1180, .0500, .006, 3); lay(c, 'Hard', inset(o, -.0045), f, .0050, .010, .0020, (33, 33, 36), holes=[(o, .003, .0010)]); add('Hard', recess(inset(o, -.0003), .0010, 0), (15, 15, 17), f.at(0, 0, .0030)); picture(c, 'mirror', f.at(.0270, 0, .0070), .0440, .0380, .003, .006, .0012); picture(c, 'fog', f.at(-.0215, 0, .0072), .0210, .0320, .002, .006, .0012); lay(c, 'Hard', rect(.0210, .0320, .002, 2, -.0460, 0), f, .0066, .006, .0012, (24, 24, 26))
    return face

# ---------------------------------------------------------------- 2. the shining black strip with the middle vents; the hood with the dials
def strip(c):
    add = c.add; low = [(.1760, -.0445), (.1760, .0445), (-.6430, .0445), (-.6500, .0400), (-.6250, .0315), (-.5500, .0185), (-.4500, .0070), (-.3500, -.0030), (-.2750, -.0125), (-.2300, -.0240), (-.2000, -.0370), (-.1720, -.0445)]
    B = poly([(-.1640, -.0360), (.1640, -.0360), (.1600, .0315), (-.1600, .0315)], .007, 3); lay(c, 'Detail', poly(low, [.004, .004, .004, .003]+[.05]*6+[.03, .03], 4), V, 0, .012, .0042, pic='strip', holes=[(B, .0040, .0010)], seg=3)
    hv = [rect(.0980, .0520, .006, 3, s*.1035, -.0020) for s in (-1, 1)]; hw = [rect(.0080, .0360, .002, 1, s*.0445, -.0020) for s in (-1, 1)]; hc, hh = rect(.0690, .0225, .002, 1, 0, .0140), rect(.0610, .0225, .002, 1, 0, -.0145)
    lay(c, 'Hard', inset(B, .0006), V, .0012, .014, .0015, (46, 47, 50), holes=[(h, .003, .0010) for h in hv+hw]+[(h, .004, .0008) for h in (hc, hh)])
    for h in hv: vent(c, V.at(*(h.min(0)+h.max(0))/2, -.0010), .0975, .0515, 5, .030, vanes=3, r=.0058)
    for h in hw: m = (h.min(0)+h.max(0))/2; add('Hard', recess(inset(h, -.0003), .008, .0005), HOLE, V.at(0, 0, -.0005)); add('Hard', lathe_x(.0150, .0060, 16), (30, 30, 33), V.at(*m, -.0112))
    for h, n, z in ((hc, 'clock', -.0024), (hh, 'hazard', .0040)): q, w = (h.min(0)+h.max(0))/2, np.ptp(h, axis=0)-.0012; picture(c, n, V.at(*q, z), *w, .0015, .007, .0012)
    c.screen('seg', 'ct9aClock', V.at(0, .0140, -.0024), .046, .0155, glass=False)
    # behind the slits round the strip: else one looks into the engine bay
    add('Hard', bar(.856, .036, .002, faces='F'), (12, 12, 13), Fr.look((-.247, .037, -.7085), (0, 0, 1))); add('Hard', bar(.060, .110, .002, faces='F'), (12, 12, 13), Fr.look((.182, .000, -.7125), (0, 0, 1)))
def hood(c):
    add = c.add; BP = Fr.look((.385, .036, -.6465), (0, -.10, 1)); by = lambda y: (y-.036)/.995; tx = lambda x, d: by(float(LIP(x))-d)
    out = [(.697-.385, by(-.0120)), (.697-.385, tx(.69, .0125)-.006)]+[(x-.385, tx(x, .0125)) for x in (.68, .64, .60, .56, .52, .48, .43, .385, .345, .30, .26, .225, .20, .183)]+[(.183-.385, by(-.052)), (.5615-.385, by(-.052)), (.5615-.385, by(-.0120))]; out = poly(out, [.004, .006]+[0]*14+[.004, .004, .010], 3)
    clu = poly([(-.170, by(-.046)), (.163, by(-.046)), (.1665, tx(.5515, .0190)-.004)]+[(x-.385, tx(x, .0175)) for x in (.52, .48, .43, .385, .345, .30, .26)]+[(-.1715, tx(.2135, .0190))], [.022, .022, .022]+[.03]*7+[.02], 4); add('Hard', plate(out, .016, .003, [(clu, .005, .003)], 2), (50, 51, 55), BP)
    # where the flat top of the passenger's side runs against the hood: the step between the two
    lf, rt = left(.178), right(.178); q = [tuple(v) for v in rt if v[0] > -.985]+[(BP([0, by(y), 0])[2], y) for y in (.030, .0, -.050)]+[onV(v) for v in (-.0475, -.02, .01, .0440)]+[tuple(v) for v in lf[::-1] if v[0] > -.985]
    from shapely.ops import polygonize, unary_union
    for o in polygonize(unary_union(LineString(q+q[:1]))):
        if o.area > 2e-6: V_, F_ = fill(np.array(o.exterior.coords)[:-1][::1 if o.exterior.is_ccw else -1]); add('Hard', (np.c_[np.full(len(V_), .1782), V_[:, 1], V_[:, 0]], np.r_[F_, F_[:, ::-1]]), DASH)
    # the hollow, and at its bottom the grey speckled face: five round windows with thin silver rings, two dark triangles for the arrows
    D = Fr.look((.385, .018, -.722), (0, np.sin(rad(20)), np.cos(rad(20)))); pl = poly(FACE_O, [.018, .018, .016]+[.03]*7+[.016], 3); n = 60; a = BP(np.c_[rays(inset(clu, -.0020), n, (0, by(.035))), np.full(n, -.005)]); b = D(np.c_[rays(inset(pl, .0022), n, (0, 0)), np.full(n, .0052)]); add('Hard', facing(flip(grid(np.array([a, a+(b-a)*.5, b]), cv=True)), (0, 0, 1)), (22, 22, 24), crease=50)
    ring = [circle(r-.0016, 36 if r > .04 else 22, x, y) for x, y, r in (KMH, RPM, TEMP, FUEL, LAMP)]; tri = [poly([(x-.0165, .0445+k), (x+.0165, .0445-k), (x+.002, .0265)], .0022, 2) for x, k in ((-.0485, -.0012), (.0560, .0030))]
    lay(c, 'Hard', pl, D, .0085, .0060, .0010, (114, 115, 119), holes=[(h, .0070, .0006) for h in ring]+[(h, .0060, .0010) for h in tri]); c.L[-1]['tol'] = .00012; u = c.sheet.uv['dials']; W, H = c.sheet.size_m['dials']
    for x, y, r in (KMH, RPM, TEMP, FUEL, LAMP): add('Detail', lathe([(r-.0019, .0092), (r-.0013, .0126), (r-.0002, .0124), (r+.0004, .0080)], 36 if r > .04 else 22), fr=D.at(x, y), sw='satin')
    for h in ring+tri: V_, F_ = fill(inset(h, -.0018)); add('Dials', (np.c_[V_, np.zeros(len(V_))], F_, np.stack([u[0]+(V_[:, 0]/W+.5)*(u[2]-u[0]), u[1]+(V_[:, 1]/H+.5)*(u[3]-u[1])], 1)), fr=D, keep=True)
    L = lambda x, y, z: (W*500+x*1000, H*500-y*1000, z); w = LAMP; c.lamps(D, W, H, gap=12.5, left=L(-.0480, .0375, 9.5), right=L(.0565, .0375, 9.5), high=L(w[0], w[1]-.0125, 7.5), belt=L(w[0], w[1]+.0115, 8.5), engine=L(w[0]-.0085, w[1], 8), abs=L(w[0]+.0085, w[1], 8), battery=L(KMH[0]-.0165, KMH[1]-.0265, 9), oil=L(KMH[0]-.0050, KMH[1]-.0330, 10), hand=L(KMH[0]+.0160, KMH[1]-.0265, 9.5), airbag=L(RPM[0]+.0330, RPM[1]-.0240, 8.5), fuel=L(.0960, -.0390, 5.5))
    lay(c, 'Hard', poly([(-.112, -.0582), (.118, -.0582), (.108, -.0530), (-.100, -.0530)], .001, 2), D, .0170, .0085, .0010, (15, 15, 17)); add('Hard', lathe([(0, .0170), (.0030, .0168), (.0036, .0155), (.0036, .0060)], 10), (18, 18, 20), D.at(.0465, -.0440))
    needles = dict(speed=(*KMH[:2], .0385, -112, 0), rpm=(*RPM[:2], .0410, -110, 0), fuel=(*HUB_F, .0195, -136, 0), waterCH=(*HUB_T, .0195, -132, 0))
    for k, (x, y, l, a, _) in needles.items():
        g = np.array([[-.0016, -.007, 0], [.0016, -.007, 0], [.0006, l, 0], [-.0006, l, 0]]); bl = (np.r_[g+[0, 0, .0050], g+[0, 0, .0038]], np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])); r = rad(-a); R = np.array([[np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1]])
        add('Needle_'+k, (bl[0]@R+[x, y, 0], bl[1]), fr=D, sw='needlered', keep=True); q = dict(speed=.0092, rpm=.0092).get(k, .0068); add('Hard', shift(lathe([(0, .0100), (q*.84, .0098), (q, .0088), (q, 0)], 20), x, y, 0), (26, 26, 28), D, keep=True)
    # the second piece of the shining strip, right of the dials: a blank and the switch for the middle coupling
    o = poly([(x-.385, by(y)) for x, y in ((.5740, .0005), (.6500, .0005), (.6820, .0100), (.6925, .0245), (.6720, .0345), (.6400, .0405), (.6000, .0495), (.5740, .0580))], [.004, .02, .02, .004, .02, .03, .03, .004], 3); lay(c, 'Detail', o, BP, .0045, .008, .0032, pic='strip', box=(.02, -.044, .82, .046), seg=3)
    lay(c, 'Hard', rect(.0215, .0330, .003, 2, .5975-.385, by(.0240)), BP, .0085, .006, .0014, (24, 24, 26)); picture(c, 'axle', BP.at(.6300-.385, by(.0205), .0095), .0180, .0300, .0025, .008, .0016); c.info.update(needles=needles, dial=D, scales=dict(speed=('kmh', '0:-112,260:110'), rpm=('redline', '0:-110,9000:67'), fuel=('share', '0:-136,1:-44'), waterCH=('share', '0:-132,1:-45')))

# ---------------------------------------------------------------- 3. the middle: radio, three small gauges, three knobs for the air
def stack(c):
    add = c.add; T, Bt = sy(-.0365), sy(-.1800); trap = lambda w0, w1, y0, y1, r: poly([(-w1, y1), (w1, y1), (w0, y0), (-w0, y0)], r, 4); inner = trap(.1400, .0890, T-.0110, Bt+.0130, [.016, .016, .008, .008]); h0 = T-.0190; H = rect(.1790, .1080, .002, 2, 0, h0-.0558)          # (smaller than the radio and the gauges in it: no gap to look through)
    lay(c, 'Detail', trap(.1580, .0850, T, Bt, [.024, .024, .012, .012]), S, 0, .016, .0045, pic='frame', holes=[(inner, .0030, .0012)], seg=3); lay(c, 'Detail', inset(inner, .0004), S, -.0026, .010, .0004, sw='gloss', holes=[(H, .005, .0010)]); add('Hard', plate(rect(.200, .125, .004, 1, 0, h0-.0558), .002, .0005), HOLE, S.at(0, 0, -.0120))
    f = S.at(0, h0-.0268, -.0050); din(c, f, 'radio', .1812, .0528, keys=[(39+i*17.2, 37.5, 14, 6.5) for i in range(6)]+[(x, y, 11, 6) for x, y in ((5, 5), (18, 5), (152, 5), (165, 5), (5, 42), (19, 42), (149, 42), (164, 42))], lip=.0050)
    for x in (13, 169): knob(c, f.at(x/1000-.091, .0005, .0050), .0074, .0125, col=(60, 61, 65), n=14, mark='white')
    c.look('ct9aRadio', font='RobotoMono', bg=(14, 8, 8), fg=(255, 62, 40), dim=(108, 30, 22), acc=(255, 62, 40), lcd=True); c.screen('line', 'ct9aRadio', *on_pic(f.at(0, 0, .0050), .1812, .0528, 36, 17.5, 140, 29.5), glass=False)
    g = S.at(0, h0-.0830, 0); xs = (-.0585, 0, .0585); lay(c, 'Hard', rect(.1812, .0570, .002, 1), g, .0002, .010, .0010, (38, 39, 42), holes=[(circle(.0236, 20, x), .003, .0006) for x in xs])
    for i, x in enumerate(xs): q = g.at(x, 0, 0); add('Hard', lathe([(.0205, -.0030), (.0210, .0030), (.0226, .0040), (.0240, .0030), (.0246, -.0020)], 22), (17, 17, 19), q); add('Detail', plate(circle(.0212, 16), .002, .0003, uvbox=(-.023, -.023, .023, .023, *c.sheet.uv['g%d' % i])), fr=q.at(0, 0, -.0020), keep=True)
    # the block for the air: three knobs, two small keys between them
    k = S.at(0, sy(-.2165), 0); lay(c, 'Hard', rect(.2240, .0820, .010, 4), k, .0050, .022, .0042, (27, 27, 30), holes=[(rect(.2070, .0690, .003, 2), .004, .0010)], seg=3); picture(c, 'climate', k.at(0, 0, .0016), .2058, .0678, .003, .006, .0008)
    for x in (36, 103, 170): q = k.at(x/1000-.103, .0050, .0016); add('Hard', lathe([(.0196, 0), (.0196, .0050), (.0184, .0062), (.0165, .0062)], 22), (18, 18, 20), q); knob(c, q.at(0, 0, .0050), .0158, .0160, col=(52, 53, 57), n=22)
    for n, x in (('rear', -.0335), ('recirc', .0335)): picture(c, n, k.at(x, -.0235, .0062), .0170, .0130, .0015, .006, .0010)

# ---------------------------------------------------------------- 4. between the seats: the silver plate with the boot, cups, hand brake, arm rest
_p = rad(25.7); PF = Fr.look((0, -.3390, -.3850), (0, np.cos(_p), np.sin(_p)), (0, 0, -1)); yP = lambda z: -.3390-(np.asarray(z)+.3850)*np.tan(_p)
RAIL = [(-.565, -.236, .095, .148), (-.545, -.252, .088, .142), (-.529, -.2712, .078, .132), (-.475, None, .0775, .122), (-.425, None, .074, .112), (-.385, None, .071, .106), (-.345, None, .067, .102), (-.315, None, .058, .099), (-.298, -.3830, .050, .0970), (-.284, -.3895, .048, .0965), (-.262, -.3920, .048, .0965), (-.16, -.3920, .048, .0965), (-.046, -.3920, .048, .0965)]
def console(c):
    add = c.add
    for s in (-1, 1):
        G = np.array([[(s*x, (float(yP(z)) if y is None else y)+d, z) for x, d in ((a, -.0060), (a+.004, .0008), ((a+b)/2, .0014), (b-.006, .0004), (b, -.0080), (b+.002, -.0450), (b+.004, -.1050), (b+.014, -.5750-(float(yP(z)) if y is None else y)))] for z, y, a, b in RAIL]); g = facing(grid(G), (s, .3, 0)); add('Hard', g, tone(g[0], LOW, .12, .15, 5), crease=45)
    add('Hard', facing(grid(np.array([[(x, y, z) for x in (-.060, 0, .060)] for y, z in ((-.3795, -.3120), (-.3850, -.2960), (-.3898, -.2840), (-.3920, -.2720), (-.3925, -.2600))])), (0, 1, 0)), LOW, crease=60)
    # the plate, the lighter, the ash tray's lid with its thumb hollow
    o = poly([(-.0600, -.0960), (.0600, -.0960), (.0740, -.0600), (.0790, 0), (.0845, .1000), (.0855, .1600), (-.0855, .1600), (-.0845, .1000), (-.0790, 0), (-.0740, -.0600)], [.030, .030, .06, .1, .1, .006, .006, .1, .1, .06], 3); ash = rect(.0820, .0790, .008, 3, .0270, .1090); hl = circle(.0200, 18, -.0480, .1130); hb = circle(.0640, 34)
    lay(c, 'Detail', o, PF, .0040, .0085, .0026, pic='silver', holes=[(hb, .006, .0016), (ash, .004, .0010), (hl, .004, .0012)], seg=3); L = inset(ash, .0008); dip = lambda x, y: -.0065*np.exp(-((x-.030)/.021)**2)*smooth(.1000, .0720, y); add('Hard', plate(L, .008, .0014, xs=np.linspace(-.005, .062, 7), ys=(.0755, .0830, .0930, .1030), bend=dip), (50, 51, 55), PF.at(0, 0, .0036), 60); add('Hard', disc(inset(ash, -.002), -.0035), HOLE, PF); add('Hard', recess(inset(hl, -.0032), .010), HOLE, PF.at(0, 0, .0010)); lighter(c, PF.at(-.0480, .1130, .0010), .0118)
    lay(c, 'Detail', rect(.0760, .0170, .002, 1, -.0300, -.0790), PF, .0078, .0045, .0008, sw='dark')
    # boot: a rolled leather edge, folds, four double seams; on it the silver collar and the sewn leather ball (they move)
    add('Leather', lathe([(.0590, -.004), (.0596, .0050), (.0618, .0082), (.0646, .0076), (.0662, .0040), (.0662, -.002)], 32), LEA2, PF); bt = A(0, .0300, .0880); bo = boot(circle(.0600, 40), (bt[0], bt[1], .0165), bt[2], folds=4, rings=9, n=36, wave=.0078, seed=4); Q = bo[0][:324].reshape(9, 36, 3); at_ = sorted([(float(i), 0) for i in range(36)]+[(i+d, k) for i in (3, 4, 12, 13, 21, 22, 30, 31) for d, k in ((.38, 0), (.44, 1), (.56, 1), (.62, 0))])          # (the seams are drawn up out of the skin itself: loose threads on it would be pushed away)
    net = np.array([[(lambda q, m: q+k*.0011*(q-m)/max(np.linalg.norm(q-m), 1e-6)+[0, 0, k*.0004])(Q[r, int(u)]*(1-u % 1)+Q[r, (int(u)+1) % 36]*(u % 1), Q[r].mean(0)) for u, k in at_] for r in range(9)]); g = facing(grid(net, cu=False, cv=True), (0, 0, 1)); add('Leather', g, np.where(np.tile([k for _, k in at_], 9)[:, None] == 1, (70, 70, 74), (27, 27, 30)), PF, 75); c.L[-1]['tol'] = .0003
    K = Fr(PF(bt), (1, 0, 0), (0, .10, -1)); p = 'GearLever'; add(p, lathe([(.0070, .0360), (.0168, .0345), (.0190, .0320), (.0190, .0285), (.0165, .0262), (.0142, .0240), (.0140, .0140), (.0162, .0080), (.0200, .0030), (.0204, -.0010), (.0180, -.0030)], 26), (128, 130, 135), K, 35)
    add(p, lathe([(0, .0990), (.0110, .0984), (.0180, .0950), (.0228, .0880), (.0246, .0790), (.0240, .0700), (.0212, .0600), (.0176, .0510), (.0150, .0430), (.0140, .0370), (.0100, .0355)], 28), (30, 30, 33), K, 60)
    for q in (0, 90, 180, 270): b = rad(q); R = A((.0110, .0988), (.0184, .0954), (.0233, .0882), (.0251, .0790), (.0245, .0700), (.0217, .0600), (.0181, .0510), (.0155, .0430)); line(c, K(np.stack([R[:, 0]*np.cos(b), R[:, 0]*np.sin(b), R[:, 1]], 1)), .0008, (13, 13, 14), p, K.x*np.sin(b)-K.y*np.cos(b))
    t = K.at(0, 0, .0990)
    for x0, y0, x1, y1 in ((-.0070, -.0045, -.0070, .0045), (-.0015, -.0045, -.0015, .0045), (.0040, -.0045, .0040, .0045), (-.0070, 0, .0095, 0), (.0095, -.0045, .0095, 0)): d = A(x1-x0, y1-y0); n = np.hypot(*d); d = d/n; add(p, bar(n+.0010, .0011, .0010, faces='FUDLR'), (96, 97, 101), Fr(t([(x0+x1)/2, (y0+y1)/2, .0008]), t.x*d[0]+t.y*d[1], -t.x*d[1]+t.y*d[0]), keep=True)
    c.info.setdefault('moves', {}).update(Lever=dict(part=p, at=PF([0, 0, 0]).round(4).tolist(), axis=[1, 0, 0]))
    # behind it: the seat heater's switch, two cups in one silver-edged hollow, the hand brake on the driver's side
    f = Fr.look((0, -.3920, -.1600), (0, 1, 0), (0, 0, -1)); two = Polygon(circle(.0365, 28, -.0300, .0420)).union(Polygon(circle(.0365, 28, -.0300, -.0430))).union(Polygon(rect(.050, .085, 0, 1, -.0300, 0))); cup = np.array(two.exterior.coords)[:-1]; cup = cup if two.exterior.is_ccw else cup[::-1]; slot = rect(.0400, .1500, .012, 3, .0570, -.0180)
    lay(c, 'Hard', rect(.1880, .2260, .010, 3), f, .0048, .009, .0024, FACE, holes=[(cup, .004, .0010), (slot, .004, .0014)]); add('Hard', recess(inset(cup, -.0003), .055, .004), (14, 14, 16), f.at(0, 0, .0005)); add('Detail', loft([ring3(inset(cup, .0006), .0038), ring3(inset(cup, -.0004), .0080), ring3(inset(cup, -.0024), .0082), ring3(inset(cup, -.0036), .0048)]), fr=f, sw='satin', crease=60); add('Hard', recess(inset(slot, -.0003), .030, .002), HOLE, f)
    picture(c, 'seat', f.at(-.0300, .0960, .0086), .0260, .0160, .0015, .005, .0010); arm = Fr.look((0, -.3000, .1250), (0, 1, 0), (0, 0, -1)); g = shift(rbox(.1560, .3300, .0480, .019, 2), 0, 0, -.0220); g[0][:, 2] += .012*np.cos(np.clip(g[0][:, 0]/.078, -1, 1)*pi/2)*(g[0][:, 2] > -.02); add('Suede', g, (30, 31, 39), arm, 60); add('Hard', shift(rbox(.1440, .3240, .26, .014, 1, faces='LRUD'), 0, 0, -.1760), LOW, arm)
def brake(c):
    a, b = A(.0580, -.4040, -.0560), A(.0545, -.2900, -.2930); d = unit(b-a); L = np.linalg.norm(b-a); f = Fr.look(a, d, (0, 1, 0)); n = 14; e = np.linspace(0, 2*pi, n, endpoint=False); ring = lambda t, r, k=1.18: f(np.c_[np.cos(e)*r, np.sin(e)*r*k, np.full(n, t*L)])
    c.add('Handbrake', loft([ring(t, r) for t, r in ((.30, .0100), (.34, .0140), (.40, .0156), (.50, .0142), (.62, .0136), (.76, .0142), (.88, .0156), (.935, .0150), (.950, .0120))], cap1=True), LEA2, None, 60); c.add('Handbrake', loft([ring(t, r, 1) for t, r in ((.940, .0100), (.958, .0100), (.966, .0078), (.990, .0078), (1., .0062))], cap1=True), (156, 158, 162), None, 40)
    line(c, [f([0, .0184*1.0-.0012*abs(t-.7)*4, t*L]) for t in np.linspace(.40, .92, 8)], .0008, (13, 13, 14), 'Handbrake', f.x); e2 = np.linspace(0, 2*pi, 18, endpoint=False); R = []
    for t, kx, ky, dy in ((-.02, .0230, .010, -.004), (.03, .0215, .0220, .004), (.09, .0205, .0190, .002), (.15, .0205, .0230, .002), (.21, .0180, .0180, 0), (.27, .0178, .0205, 0), (.32, .0150, .0165, 0), (.36, .0130, .0150, 0)): R.append(f(np.c_[np.cos(e2)*kx*(1+.05*np.sin(3*e2+t*40)), dy+np.sin(e2)*ky*(1+.05*np.cos(4*e2+t*31)), np.full(18, t*L)]))
    c.add('Leather', loft(np.array(R)), (25, 25, 27), None, 70); c.info.setdefault('moves', {}).update(Handbrake=dict(part='Handbrake', at=a.round(4).tolist(), axis=[1, 0, 0], deg=20))
def feet(c):
    """Drilled light metal pads with round rubber studs, a foot rest of the same kind, mats."""
    def pad(part, x, y, z, up, w, h, studs, arm):
        f = Fr.look((x, y, z), (0, np.sin(rad(up)), np.cos(rad(up)))); q = dict(sw='satin') if part == 'Detail' else {}; k = dict(sw='rubber') if part == 'Detail' else {}; bend = lambda u, v: -(v/h)**2*.010; c.add(part, plate(poly([(-w/2, -h/2), (w/2, -h/2), (w*.46, h/2), (-w*.46, h/2)], .008, 3), .006, .0018, ys=(0,) if h < .1 else (-h/4, 0, h/4), bend=bend), (150, 152, 156), f, 50, **q)
        for u, v in studs: c.add(part, lathe([(0, .0044), (.0052, .0042), (.0062, -.001)], 6), (22, 22, 24), f.at(u*w, v*h, bend(0, v*h)), **k)
        if arm: b = f([0, 0, -.008]); q = A(*arm); c.add(part, tube([b, (b+q)/2+A(0, 0, -.020), q], np.array([[.005, .010]]*3), 6, (0, 0, 1)), (32, 32, 34))
    six = [(u, v) for u in (-.28, .28) for v in (-.30, 0, .30)]
    pad('Pedal_Clutch', .250, -.425, -.845, 28, .060, .066, six, (.250, -.20, -.955)); pad('Pedal_Brake', .372, -.420, -.840, 28, .068, .062, six, (.372, -.20, -.955)); pad('Pedal_Gas', .492, -.455, -.868, 32, .048, .150, [(u, v) for v in (-.40, -.24, -.08, .08, .24, .40) for u in ((-.24, .24) if int(v*100) % 32 else (0,))], (.492, -.20, -.955)); pad('Detail', .168, -.470, -.868, 28, .066, .190, [(u, v) for v in (-.36, -.18, 0, .18, .36) for u in (-.25, .25)], None)
    for x, z0, z1 in ((-.40, -.80, -.28), (.40, -.80, -.28), (-.38, .20, .47), (.38, .20, .47)):
        f = Fr.look((x, -.5735, (z0+z1)/2), (0, 1, 0), (0, 0, -1)); g = plate(rect(.41, z1-z0, .05, 3), .010, .005, xs=(-.1, .1), ys=(-.1, .1), seg=1); c.add('Carpet', g, tone(g[0], (17, 18, 24), .35, .07, 5), f)

# ---------------------------------------------------------------- 5. the wheel: thick leather rim, three broad flat arms flaring out of a raised ring with eight small bolts, a round grained airbag lid
TILT = 24; WH = Fr.look((.385, .012, -.452), (0, np.sin(rad(TILT)), np.cos(rad(TILT)))); R_ = .183; G_ = .0165
def wheel(c):
    add = lambda g, col, fr=WH, cr=42, **k: c.add('Wheel', g, col, fr, cr, **k)
    # rim: the outer half of the upper arc is wrapped in holed leather, a hair thicker; a dark seam where the two meet
    a = np.unique(np.round(np.r_[np.linspace(0, 360, 53), 23, 24.5, 155.5, 157], 2)); t = A(-180, -150, -118, -92, -84, -56, -28, 0, 28, 56, 84, 92, 118, 150, 180); top = (a >= 24) & (a <= 156); q, u = np.meshgrid(rad(a), rad(t), indexing='ij'); k = G_*(1+.07*(np.exp(-((a-26)/16)**2)+np.exp(-((a-154)/16)**2)))[:, None]+.0011*(top[:, None] & (abs(t) < 88)); r = R_-G_+k*np.cos(u)*.94; P = np.stack([r*np.cos(q), r*np.sin(q), k*np.sin(u)*1.06], -1)
    P[-1] = P[0]; P[:, -1] = P[:, 0]; mid, tm = (a[1:]+a[:-1])/2, abs((t[1:]+t[:-1])/2); mat = np.where((mid[:, None] > 24.4) & (mid[:, None] < 155.6), np.where(tm < 83, 'p', np.where(tm < 93, 's', 'l')), np.where((tm < 93) & (((mid > 22.9) & (mid < 24.6)) | ((mid > 155.4) & (mid < 157.1)))[:, None], 's', 'l')); quilt(c, P, mat, dict(p=('Wheel', (56, 57, 61)), l=('Wheel', (36, 36, 39)), s=('Wheel', (11, 11, 12))), WH, 60)
    for i in range(72):
        q = rad(5*i+2.5); ri = R_-2*G_*.97+.0002; o = WH([ri*np.cos(q), ri*np.sin(q), .0004]); z = -(np.cos(q)*WH.x+np.sin(q)*WH.y); add(bar(.0070, .0012, .0008, faces='F'), (66, 66, 71), Fr(o, WH.z, np.cross(z, WH.z)).at(0, 0, .0010).turn('z', 55 if i % 2 else 125))
    # the cover with its three arms: one plate, rising from the ring out to the rim
    h = A((20.5, -131), (23, -112), (30, -92), (42, -74), (58, -55), (77, -38), (97, -25), (121, -19), (121, 26), (99, 29), (81, 36), (66, 47), (48, 59), (24, 66.5))/1000; o = np.r_[h, [[0, .0685]], h[::-1]*[-1, 1]]; rr = [.003]+[.02]*6+[.003, .003]+[.02]*5; o = poly(o, rr+[.02]+rr[::-1], 3); up = lambda x, y: -.0340+.0215*smooth(.062, .132, np.hypot(x, y))
    add(plate(o, .012, .0034, seg=2, xs=(-.108, -.092, -.076, .076, .092, .108), ys=(-.118, -.102, -.086, -.070), bend=up), (42, 42, 45), cr=55)
    for ang, w0, dy in ((0, .0455, .0035), (180, .0455, .0035), (270, .0420, 0)):
        q = rad(ang); d, v = A(np.cos(q), np.sin(q)), A(-np.sin(q), np.cos(q))*(1 if ang != 180 else -1); e = np.linspace(0, 2*pi, 16, endpoint=False); ce, se = np.cos(e), np.sin(e); sq = lambda x, p: np.sign(x)*abs(x)**p
        rg = lambda rad_, w, th, z: np.c_[(d*rad_+A(0, dy*(1 if rad_ < .14 else .3)))+(sq(ce, .55)*w/2)[:, None]*v, z+sq(se, .7)*th]; f = lambda g: g if np.linalg.det(np.c_[d, v]) > 0 else flip(g)
        add(f(flip(grid(np.array([rg(r1, w, th, z) for r1, w, th, z in ((.1160, w0*.94, .0050, -.0150), (.1165, w0+.0030, .0072, -.0150), (.1205, w0+.0030, .0074, -.0142), (.1210, w0*.94, .0060, -.0142))]), cv=True))), (56, 57, 61), cr=40)
        add(f(flip(grid(np.array([rg(r1, w, th, z) for r1, w, th, z in ((.1200, w0+.0005, .0064, -.0143), (.1300, w0+.0040, .0078, -.0118), (.1390, w0+.0130, .0100, -.0080), (.1470, w0+.0310, .0120, -.0040), (.1540, w0+.0620, .0128, -.0012), (.1610, w0+.0950, .0110, 0))]), cv=True))), (36, 36, 39), cr=60)
    add(lathe([(.0568, -.0350), (.0573, -.0290), (.0592, -.0264), (.0640, -.0274), (.0670, -.0300), (.0682, -.0352)], 38), (62, 63, 67), cr=50)
    for i in range(8): b = pi/4*i; add(lathe([(0, 0), (.0018, .0013), (.0031, -.0015)], 7), (20, 20, 22), WH.at(.0616*np.cos(b), .0616*np.sin(b), -.0268), 30)
    pr = A((0, -.0186), (.0110, -.0187), (.0170, -.0190), (.0180, -.0202), (.0190, -.0191), (.0300, -.0200), (.0430, -.0225), (.0515, -.0258), (.0556, -.0304), (.0562, -.0350)); add(lathe(pr, 34), (47, 47, 51), cr=60)
    for s in (-1, 1): x = np.linspace(.0195, .0550, 7); line(c, WH(np.stack([s*x, 0*x+.0010, np.interp(x, pr[:, 0], pr[:, 1])+.0002], 1)), .0008, (13, 13, 14), 'Wheel', WH.y)
    add(lathe([(.034, -.046), (.042, -.064), (.044, -.084)], 18), (22, 22, 24))
    # the cover behind it, the two stalks (parts of their own), the key
    o = lambda k, dy, z: ring3(rect(.118*k, .104*k, .026*k, 3)+[0, dy], z); g = loft([o(.9, -.014, -.235), o(1, -.014, -.110), o(1, -.014, -.070), o(.93, -.014, -.064)], cap1=True); c.add('Hard', g, (35, 35, 38), WH, 45); c.add('Hard', loft([o(1.012, -.0145, -.0945), o(1.012, -.0145, -.0925)]), HOLE, WH)
    for s, part, pic, L in ((1, 'StalkTurn', 'st_light', .216), (-1, 'StalkWipe', 'st_wipe', .168)):
        a, b = A(s*.0500, .0170, -.0900), A(s*L, .0340, -.0800); n = np.linalg.norm(b-a); d = (b-a)/n; w = n-.052; X = (0, .030, w-.012, w-.004, w+.003, n-.004, n); k = A((.0085, .0080), (.0072, .0064), (.0066, .0056), (.0072, .0062), (.0110, .0074), (.0118, .0080), (.0088, .0054)); f = Fr.look(WH(a), WH.x*d[0]+WH.y*d[1]+WH.z*d[2], WH.y)
        e = np.linspace(0, 2*pi, 14, endpoint=False); g = loft([f(np.c_[sq(np.cos(e), .8)*kz, sq(np.sin(e), .8)*ky, np.full(14, x)]) for x, (ky, kz) in zip(X, k)], cap1=True); c.add(part, g, (24, 24, 27), None, 45); c.add('Hard', lathe([(.0100, .0060), (.0135, .0050), (.0145, -.002)], 16), (17, 17, 18), f)
        q = WH(a+d*(n-.0265)+A(0, 0, .0084)); u_ = c.sheet.uv[pic]; c.add('Detail', plate(rect(.0340, .0150, .003, 2), .0015, .0003, uvbox=(-.017, -.0075, .017, .0075, *u_)), fr=Fr(q, (WH.x*d[0]+WH.y*d[1]+WH.z*d[2])*s, WH.y), keep=True); c.info.setdefault('moves', {})[part] = dict(part=part, at=WH(a).round(4).tolist(), axis=WH.z.round(4).tolist())
    ignition(c, Fr.look((.4545, -.0520, -.5600), (.42, .12, 1)), R=.0185, pic='key'); c.info.update(wheel=WH.o.tolist(), tilt=TILT)

# ---------------------------------------------------------------- 6. front seats: one shell with a built-in head, two belt openings, deep sides in leather, woven grey wings, dark suede in the middle, double red seams
def halves(bs, bc, w, z, hb, side, neck=None):
    """Half a section across a seat: x and z from the middle outwards. bs = half the suede, bc = the ridge of the side with its double seam, w = the outer edge, hb = how high the side stands, side = [(x, z)...] down and round to the back."""
    bc = max(bc, .5*w)
    x = A(0, .5*bs, bs-.009, bs, bs+.009, bs+(bc-bs)*.42, bs+(bc-bs)*.74, bc-.0056, bc-.0036, bc, bc+.0020, bc+(w-bc)*.58, w); h = A(-.0060, -.0045, -.0010, -.0062, .0010, hb*.27, hb*.70, hb*.955, hb*.985, hb, hb*.985, hb*.70-.006, hb*.18-z*.42)
    if neck is not None: x[1:5] = A(.020, .058, .098, .106)*min(1, (bc-.0090)/.106); x[5:7] = x[4]+(bc-.0056-x[4])*A(.35, .7); h[:5] = 0          # (never past the ridge: the skin would fold over)
    return np.r_[x, [p[0] for p in side]], np.r_[z+h, [p[1] for p in side]]
def full(rows, ys, wrap):
    """All rows as a net, right to left (then it looks towards +z); wrap = closed behind."""
    out = []
    for i, ((x, z), y) in enumerate(zip(rows, ys)): X = np.r_[x[::-1], -x[1:]]; Z = np.r_[z[::-1], z[1:]]; X, Z = (np.r_[0, X, 0], np.r_[wrap[i], Z, wrap[i]]) if wrap is not None else (X, Z); out.append(np.stack([X, np.broadcast_to(y, X.shape), Z], 1))
    return np.array(out)
LOOKS = dict(S=('Suede', SUE), L=('Leather', LEA), B=('Leather', (24, 24, 26)), W=('Detail', 'weave'), r=('Leather', RED))
def frontseat(c, s):
    add = c.add; b = A(s*.392, -.405, .130); k = Fr(b+A(0, -.05, -.005), (-1, 0, 0), (0, np.cos(rad(19)), np.sin(rad(19)))).at(0, 0, -.085)
    # ---- the back
    W = curve([0, .06, .16, .24, .31, .38, .44, .49, .535, .562, .580, .596, .612, .630, .66, .70, .735, .760, .778, .788, .792], [.205, .228, .262, .276, .270, .246, .226, .217, .215, .211, .202, .185, .167, .157, .151, .144, .128, .105, .078, .051, .028]); HB = curve([0, .08, .2, .3, .42, .52, .60, .66], [.036, .070, .092, .092, .070, .036, .008, 0]); ZC = curve([0, .08, .2, .35, .5, .60, .68, .74, .770, .784, .792], [.062, .078, .084, .078, .078, .080, .094, .094, .082, .064, .040]); BS = curve([0, .15, .3, .42, .465, .487], [.126, .130, .130, .122, .108, .084]); BC = curve([0, .25, .42, .55, .62, .70, .792], [.042, .052, .046, .034, .040, .050, .036]); BZ = lambda y: np.interp(y, [0, .30, .60, .70, .792], [-.044, -.044, -.022, -.004, .010])
    ys = A(0, .030, .080, .140, .2000, .2024, .260, .320, .3700, .3724, .420, .458, .487, .530, .560, .580, .600, .622, .640, .680, .720, .750, .770, .784, .792); rows = []
    for y in ys: w, z = float(W(y)), float(ZC(y)); rows.append(halves(float(BS(y)), w-float(BC(y)), w, z, float(HB(y)), [(w-.002, z*.18+max(0, BZ(y)+.030)*.8), (w-min(.030, w*.3), BZ(y))], 1 if y > .56 else None))
    e0, e1 = rows[0], rows[-1]; rows = [(e0[0]*.96, 0*e0[1]+.010)]+rows+[(e1[0]*.9, 0*e1[1]+.012)]; yy = np.r_[-.003, ys, .7925]; P = full(rows, yy, np.minimum(BZ(yy)-.008, [r[1].min()-.004 for r in rows])); n = len(yy)-1; half = 14; mat = np.full((n, 2*half+2), 'L')
    for i in range(n):
        y = (yy[i]+yy[i+1])/2; seam = yy[i+1]-yy[i] < .003 and .1 < y < .45; line_ = ['r' if seam else 'S' if .0 < y < .487 else ' ' if .585 < y < .622 and j in (1, 2) else 'W' if .487 < y < .585 else 'L' for j in range(3)]+['W' if .015 < y < .572 else 'L']*4+['r' if .015 < y < .60 else 'L', 'L', 'r' if .015 < y < .60 else 'L']+['L', 'L', 'L', 'B']
        mat[i] = ['B']+line_[::-1]+line_+['B']
    quilt(c, P, mat, LOOKS, k, 62, P[..., :2]); m = k.at(0, .606, float(ZC(.606))); hs = [rect(.0690, .0290, .0135, 4, x*.0565, 0) for x in (-1, 1)]; lay(c, 'Hard', rect(.2320, .0580, .025, 5), m, .0062, .012, .0048, (20, 20, 22), holes=[(h, .006, .0030) for h in hs], seg=3)
    for h in hs: add('Hard', recess(inset(h, -.0004), .050, .004), (5, 5, 6), m)
    q = Fr(k([0, .235, -.0555]), -k.x, k.y); lay(c, 'Leather', poly([(-.150, -.130), (.150, -.130), (.158, .110), (0, .122), (-.158, .110)], [.035, .035, .012, .2, .012], 3), q, .0040, .012, .0036, (27, 28, 31), seg=1); lay(c, 'Leather', poly([(-.152, .092), (.152, .092), (.1575, .110), (0, .122), (-.1575, .110)], [.003, .003, .010, .2, .010], 2), q, .0085, .006, .0020, (36, 37, 41), seg=1)          # the map pocket on the back, with its hem
    # ---- the cushion
    f = Fr(b+A(0, -.075, .03), (1, 0, 0), (0, np.sin(rad(12)), -np.cos(rad(12)))); W = curve([0, .08, .22, .36, .43, .475, .500, .512], [.222, .240, .252, .252, .245, .230, .212, .198]); HB = curve([0, .06, .16, .30, .39, .45, .49, .512], [.020, .052, .074, .072, .054, .030, .010, .002]); ZC = curve([0, .10, .20, .34, .44, .475, .498, .509, .512], [.074, .067, .067, .072, .074, .068, .050, .022, -.060]); BC = curve([0, .2, .4, .512], [.044, .050, .048, .034]); BS = curve([0, .3, .44, .512], [.136, .140, .150, .152])
    ys = A(0, .040, .100, .1650, .1674, .230, .285, .3300, .3324, .385, .430, .460, .482, .498, .507, .512); rows = [halves(float(BS(y)), float(W(y)-BC(y)), float(W(y)), float(ZC(y)), float(HB(y)), [(float(W(y))+.002, min(.018, float(ZC(y))-.02)), (float(W(y))-.010, -.082)]) for y in ys]; P = full(rows, ys, None); P[-1, :, 2] = np.minimum(P[-1, :, 2], -.060); n = len(ys)-1; mat = np.full((n, 28), 'L')
    for i in range(n): y = (ys[i]+ys[i+1])/2; line_ = ['r' if ys[i+1]-ys[i] < .003 else 'S']*3+['W' if y < .165 else 'L']*4+['r', 'L', 'r']+['L', 'L', 'L', 'B']; mat[i] = line_[::-1]+line_
    quilt(c, P, mat, LOOKS, f, 62, P[..., :2])
    # ---- under it: rails, frame, the lever and cover on the door's side, the buckle in the middle
    rails(c, b, (-.19, .19), 12, .018, (20, 20, 22)); add('Hard', bar(.43, .43, .035, .008), (22, 22, 24), Fr(A(b[0], b[1]-.13, b[2]-.2), (1, 0, 0), (0, np.sin(rad(12)), -np.cos(rad(12))))); g = Fr.look(b+A(s*.2520, -.1050, -.1300), (s, 0, 0)); o = poly([(-.1900, -.0350), (.1700, -.0350), (.1850, .0200), (.0400, .0420), (-.1650, .0050)], [.012, .02, .02, .04, .012], 3); add('Hard', plate(o if s > 0 else (o*[-1, 1])[::-1], .016, .0045, seg=2), (26, 26, 28), g, 50)
    q = b+A(-s*.2720, -.0300, -.0400); g = Fr(q, (0, .2, -1), (0, 1, 0)) if s < 0 else Fr(q, (0, -.2, 1), (0, 1, 0)); add('Hard', rbox(.0280, .0850, .0170, .0045), (16, 16, 18), g); add('Detail', key(.0130, .0190, .0030, .0008), fr=Fr(q+A(0, .0445, 0), (1, 0, 0), (0, 0, -1)), sw='red')

# ---------------------------------------------------------------- 7. the rear bench: two suede places whose backs grow into leather head bumps, wide leather sides, the arm rest in its frame
KB = Fr(A(0, -.475, .905), (-1, 0, 0), (0, np.cos(rad(25)), np.sin(rad(25)))).at(0, 0, -.080); KC = Fr(A(0, -.495, .945), (1, 0, 0), (0, np.sin(rad(7)), -np.cos(rad(7))))
def backz(x, y):
    """How far the bench's back stands out at x (from the middle), y (up along it)."""
    a = np.abs(x); t = np.clip((a-.306)/.146, -1, 1); arm = smooth(.0790, .0735, a)*smooth(.0705, .0760, y)*smooth(.5345, .5290, y); z = .080+.016*smooth(.0790, .1000, a)*smooth(.1560, .125, a)+.012*(a < .079)*(1-arm)-.004*(a < .079)*arm+.004*arm; z = z-.007*np.exp(-((a-.0790)/.0025)**2)*smooth(.066, .072, y)*smooth(.539, .533, y)
    return z+.013*np.sqrt(np.clip(1-t**4, 0, 1))*smooth(0, .06, y)+.022*np.sqrt(np.clip(1-t**4, 0, 1))*smooth(.515, .590, y)-.006*np.exp(-((a-.1560)/.003)**2)-.006*np.exp(-((a-.4565)/.003)**2)+.034*smooth(.461, .575, a)*smooth(.672, .610, a)
def bench_(c):
    add = c.add; xs = A(0, .040, .070, .0745, .0790, .0835, .118, .152, .156, .160, .165, .173, .187, .210, .245, .307, .369, .404, .427, .441, .449, .4525, .4565, .461, .520, .580, .625, .650, .656); H = np.where((xs > .158) & (xs < .454), .640+.095*np.clip(1-np.abs((xs-.306)/.146)**2.7, 0, 1)**(1/2.7), np.where(xs < .158, .690, .672-.050*smooth(.48, .656, xs)))
    ys = A(0, .030, .0705, .0760, .150, .230, .300, .3740, .3764, .4460, .4484, .490, .5290, .5345); rows = [(np.full(len(xs), y), backz(xs, y)) for y in ys]; q = .5345
    for h, d in ((q+(H-q)*.36, 0), (q+(H-q)*.70, .001), (H-.0165, .004), (H-.0140, .0055), (H-.0040, .016), (H, .034), (H-.0040, .066), (H-.030, .100)): rows.append((h, backz(xs, np.minimum(h, .60))-d))
    P = np.array([np.stack([np.r_[xs[::-1], -xs[1:]], np.r_[y[::-1], y[1:]], np.r_[z[::-1], z[1:]]], 1) for y, z in rows]); n, m = len(rows)-1, len(xs)-1; mat = np.full((n, 2*m), 'L')
    for i in range(n):
        y = (ys[i]+ys[i+1])/2 if i+1 < len(ys) else .6; seam = i+1 < len(ys) and .3 < y < .47 and ys[i+1]-ys[i] < .003; half = [('r' if seam else 'S') if .1585 < (xs[j]+xs[j+1])/2 < .4535 and y < .5295 else 'r' if i == len(ys)+2 and .160 < (xs[j]+xs[j+1])/2 < .452 else 'B' if i+1 < len(ys) and ((.0744 < (xs[j]+xs[j+1])/2 < .0836 and .0705 < y < .5290) or (i in (2, 12) and (xs[j]+xs[j+1])/2 < .0836)) else 'L' for j in range(m)]; mat[i] = half[::-1]+half
    quilt(c, P, mat, LOOKS, KB, 58, P[..., :2])
    # the cushion: a red seam along its front edge, leather in the middle and at the ends
    xs = A(0, .050, .100, .1455, .1495, .1540, .235, .310, .390, .4700, .4745, .4790, .530, .580, .620, .648, .656); ys = A(0, .040, .100, .180, .2200, .2224, .300, .370, .415, .4400, .4424, .4560, .4660, .4700); dz = A(0, .004, .006, .004, .003, .003, .001, 0, -.001, -.006, -.0072, -.024, -.052, -.150); m, n = len(xs)-1, len(ys)-1
    zc = lambda x, i: .076+dz[i]+(.007*np.sqrt(np.clip(1-np.abs((x-.312)/.160)**4, 0, 1))+.010*(1-(x/.150)**2)*(x < .1495)-.006*np.exp(-((x-.1495)/.003)**2)-.006*np.exp(-((x-.4745)/.003)**2)+.026*smooth(.479, .580, x)*smooth(.672, .62, x)*(1-ys[i]/.6))*min(1, (1-ys[i]/.47)*6+.15)
    P = np.array([np.stack([np.r_[xs[::-1], -xs[1:]], np.full(2*m+1, ys[i]), np.r_[zc(xs, i)[::-1], zc(xs, i)[1:]]], 1) for i in range(n+1)]); mat = np.full((n, 2*m), 'L')
    for i in range(n): half = ['r' if i == 9 else 'B' if i > 10 else ('r' if i == 4 else 'S') if .152 < (xs[j]+xs[j+1])/2 < .472 else 'L' for j in range(m)]; mat[i] = half[::-1]+half
    quilt(c, P, mat, LOOKS, KC, 58, P[..., :2])
    for s in (-1, 1):                                                                        # the padded sides up to the wheel houses
        zb = lambda y: .862+(y+.425)*.466; G = np.array([[[s*(x0 if x0 < .66 else min(x0, xm)), y, zb(y)+d] for x0, d in ((.625, .055), (.634, .006), (.650, -.012), (.672, -.012), (.690, .004), (.702, .035), (.706, .09))] for y, xm in ((-.52, .700), (-.42, .695), (-.28, .690), (-.12, .690), (.02, .700), (.10, .705), (.125, .706), (.130, .706))]); G[-1, :, 2] += .07; add('Leather', facing(grid(G), (0, 0, -1)), LEA, crease=60)
        # the belt over the side, its tongue half way, the way down into the gap
        yy = A(.655, .635, .560, .420, .300, .210, .120, .050, .012); x = .5120-.030*smooth(.45, .02, yy); d = A(-.012, .004, .0075, .0075, .0075, .0075, .0075, .010, .012); pt = KB(np.stack([-s*x, yy, backz(x, yy)+d], 1)); belt(c, pt, .046, (48, 49, 53), nrm=KB.z); e = Fr(pt[5], -KB.x, KB.y).at(0, 0, .0045); g = Fr(e.o, (1, 0, 0), KB.y); add('Hard', rbox(.0600, .0230, .0110, .0035), (17, 17, 19), g); add('Detail', shift(plate(rect(.0230, .0400, .004, 2), .0030, .0008, [(rect(.0120, .0120, .002, 2, 0, -.009), .003, .0004)]), 0, -.0300, .0010), fr=g, sw='satin')
    for x, tw in ((-.105, 12), (.075, -10), (.120, 16)): g = Fr.look(KC([x, .050, .1000]), KC.y*.75+KC.z*.75, KC.z).turn('z', tw); add('Hard', shift(rbox(.0300, .0190, .0680, .0045), 0, 0, -.0200), (17, 17, 19), g); add('Detail', key(.0200, .0120, .0030, .0010), fr=g.at(0, 0, .0165), sw='red')

# ---------------------------------------------------------------- 8. doors
ip = lambda *q: (lambda z: np.interp(z, q[0], q[1]))
def keep_old(c, car, D):
    """The door's window frame and its outer edge stay the old ones."""
    k = D+'__Body_Cabin'; p = car.P[k]; l = comps(p); y, ax = p[..., 1], np.abs(p[..., 0]); q = (l == 0) & ((y.min(1) > .050) | (ax.min(1) > (.752 if '2' not in D else .756)))
    c.raw({'DR': 'Door_R', 'DL': 'Door_L', 'DR2': 'Door_R2', 'DL2': 'Door_L2'}[D]+('.Hard' if '2' not in D else '.Detail'), p[q], (24, 24, 26) if '2' not in D else (255, 255, 255), 40, 'old')
    if '2' in D: c.L[-1]['uv'][:] = c.sheet.sw('dark')
def behind(car, q, sg, z0, z1):
    """How far out a card may lie at (z, y): the black back of the old card stays in the door, 5 mm behind the new one."""
    from scipy.interpolate import RegularGridInterpolator
    from scipy.ndimage import minimum_filter
    T = Tree(np.concatenate([car.P[k] for k in car.P if k == q+'__Body_JambCover'])); zz, yy = np.linspace(z0, z1, 161), np.linspace(-.56, .13, 116); O = np.array([[sg*.45, y, z] for z in zz for y in yy]); t, _ = T.hit(O, np.tile([sg, 0., 0.], (len(O), 1)), 1.); tab = np.where(t < 1, .45+t, .80).reshape(len(zz), len(yy)); f = RegularGridInterpolator((zz, yy), minimum_filter(tab, 5), bounds_error=False, fill_value=.80)
    def far(z, y): z, y = np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float)); return f(np.stack([z.ravel(), y.ravel()], 1)).reshape(z.shape)-.0050
    return far
def handle(c, D, f, w=.1120, h=.0540, deep=.021):
    """The hollow with its raised rim, the bowed chrome lever that fills most of it, the lock's knob behind it. f.x points to the back of the car."""
    o = rect(w, h, .015, 3); R = lambda g, col, sw, fr=f, cr=50: c.add(D+('.Hard' if '2' not in D and sw != 'chrome' and sw != 'key' and sw != 'red' else '.Detail'), g, col, fr, cr, sw=sw if '2' in D or sw in ('chrome', 'key', 'red') else None)
    R(loft([ring3(inset(o, -.0060), -.002), ring3(inset(o, -.0046), .0034), ring3(inset(o, -.0018), .0042), ring3(o, .0030), ring3(o, 0)]), (34, 35, 38), 'dark'); R(recess(o, deep, .004), (10, 10, 11), 'black')
    t = np.linspace(-1, 1, 8); P = np.stack([-.0100+t*.0390, .0030*t**2-.0010, -.0010-.0085*np.abs(np.minimum(t+.15, 0))**1.5-.0040*np.maximum(t-.1, 0)**2], 1); hh = np.interp(t, [-1, -.5, .4, 1], [.0150, .0190, .0225, .0190]); U = A((-.5, -.0020), (-.5, .0014), (-.36, .0036), (0, .0046), (.36, .0036), (.5, .0014), (.5, -.0020)); R(facing(grid(np.array([np.stack([np.full(7, q[0]), q[1]+U[:, 0]*k, q[2]+U[:, 1]], 1) for q, k in zip(P, hh)])), (0, 0, 1)), (255,)*3, 'chrome', cr=60)
    q = f.at(w*.375, h*.12, -.0060 if deep > .015 else -.0030); R(key(.0150, .0200, .0100, .0020), (255,)*3, 'key', q); R(bar(.0085, .0045, .0004, faces='F'), (255,)*3, 'red', q.at(0, .0045, .0006))
def rocker(c, D, f, x, y, name='window', w=.0165, l=.0205): lay(c, D+'.Detail', rect(w, l, .002, 2, x, y), f, .0088, .006, .0012, pic=name)
def door(c, car, s):
    """A front door, drawn as the driver's (right) one; s = -1: the other side with one window switch."""
    c.m = s; right_ = s*c.side > 0; D = 'Door_R' if right_ else 'Door_L'; far = behind(car, 'DR' if right_ else 'DL', 1 if right_ else -1, -.90, .16); add = c.add
    up = ip([-.80, -.70, -.56, -.40, -.20, 0, .10], [.712, .703, .6995, .703, .709, .711, .714]); lo = ip([-.76, -.70, -.64, -.56, -.48, -.12, -.02, .08], [.701, .690, .671, .667, .688, .687, .700, .708]); ai = ip([-.66, -.58, -.50, -.26, -.20, -.08, .04, .08], [.678, .652, .635, .631, .631, .640, .648, .655]); yl = ip([-.60, -.50, -.38, -.26, -.14, -.02, .10], [.0545, .0550, .0600, .0655, .0700, .0760, .0810])
    yt = curve([-.700, -.690, -.675, -.655, -.635, -.600, -.563, -.470, -.383, -.182, .086, .13], [-.198, -.182, -.158, -.132, -.113, -.098, -.086, -.069, -.061, -.036, -.012, -.010]); YB = -.2035
    AY = curve([-.300, -.270, -.245, -.225, -.2075, -.2035, -.185, -.169, -.161, -.1565, -.146, -.120], [.16, .42, .74, .90, .965, 1., 1., .955, .81, .34, .14, 0]); fr = curve([-.70, -.29, -.20, -.08, .05], [-.80, -.79, -.735, -.700, -.695])
    PM, PH = A(-.428, -.3265), A(.182, .0765)                                                # the pocket: middle and half size
    def pock(z, y):
        """Rounds the net off round the pocket: (z, y) -> new (z, y) and m, 1 on the pocket's edge, less inside."""
        a, b = (z-PM[0])/PH[0], (y-PM[1])/PH[1]; m = np.maximum(np.abs(a), np.abs(b)); k = m/np.maximum((np.abs(a)**4.5+np.abs(b)**4.5)**(1/4.5), 1e-9); k = 1+(k-1)*smooth(1.62, 1.05, m); return PM[0]+a*k*PH[0], PM[1]+b*k*PH[1], m
    def X(z, y):
        """The card at (z, y): roll, arm rest with its nose, the lower half standing forward, the hollow pocket in it."""
        z, y = np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float)); a = smooth(-.700, -.600, z)*smooth(.100, .040, z); base = up(z)+(lo(z)-.020-up(z))*smooth(-.17, -.30, y)*smooth(-.80, -.70, z)*smooth(.125, .08, z); x = base+(ai(z)-base)*a*AY(np.clip(y, -.300, -.120))*(y > -.3000)*(y < -.1200)
        x = x+.007*smooth(.012, -.014, z-fr(np.clip(y, -.7, .05))); x = np.where(y < -.490, x+(.733-x)*smooth(-.490, -.533, y), x); return np.minimum(x, far(z, y))
    Z = A(-.862, -.855, -.845, -.830, -.810, -.785, -.755, -.728, -.702, -.690, -.675, -.6450, -.628, -.610, -.596, -.581, -.560, -.5330, -.495, -.440, -.390, -.340, -.305, -.275, -.260, -.246, -.222, -.180, -.110, -.050, 0, .034, .060, .086, .0885, .100, .112, .121, .128)
    ph = A(.0055, -.0485, 0, 0, -.045, -.085, -.120, -.146, -.1565, -.161, -.169, -.185, YB, YB-.0035, -.228, -.2500, -.2562, -.2626, -.295, -.358, -.3904, -.3968, -.4030, -.440, -.485, -.515, -.533, -.541); net, st = [], []
    for z in Z:
        h, t, u = float(yl(z)), float(yt(z)), float(up(z)); f = float(smooth(-.862, -.800, z)*smooth(.128, .108, z)); y = ph.copy(); on = -.690 <= z <= .0885; t = t if on else -.0605
        y[2], y[3] = t+.0012, t-.0012; y[0] = max(y[0], t+.0080); y[1] = max(y[1], t+.0050); y[4:12] = np.minimum(y[4:12], t-.0020-.0006*np.arange(8)); y[12] = min(YB, t-.0080) if on else YB; y = np.r_[y[:13], np.minimum(y[13:], y[12]-.0035)]; sh = -.062*np.clip((-.012-y)/.19, 0, 1)*smooth(-.10, .086, z)*smooth(.128, .0885, z); zz = z+sh*np.clip((y+.30)/.09, 0, 1)
        zz, y, mm = (lambda q: (np.where(y < -.21, q[0], zz), np.where(y < -.21, q[1], y), np.where(y < -.21, q[2], 9.)))(pock(zz, y)); x = X(zz, y); x = np.where(mm < .9, x+(np.minimum(lo(zz)+.006, np.minimum(far(zz, y-.016), far(zz, y+.016)))-x)*smooth(.99, .845, mm), x-.0032*smooth(1.12, 1.0, mm)*smooth(.88, .95, mm)); x[3:13] += .0022 if on and abs(z-.0885) > .001 else 0; x = np.minimum(x, far(zz, y)+.003); top = A((.748 if z < -.80 else .757, h-.0065), (.744, h), (.731, h-.001), (.718, h-.0085), (u+.003, h-.020)); x, y, zz = np.r_[top[:, 0], x], np.r_[top[:, 1], y], np.r_[np.full(5, z), zz]; x = x+(np.maximum(np.interp(y, [-.54, -.51, -.40, -.10, -.05], [.745, .711, .711, .721, .745])+.9*(z+.862) if z < -.5 else .754, x)-x)*(1-f); net.append(np.stack([x, y, zz], 1)); st.append(np.stack([zz, np.cumsum(np.r_[0, np.linalg.norm(np.diff(np.stack([x, y], 1), axis=0), axis=1)])], 1))
    P, T = np.array(net)[:, ::-1], np.array(st)[:, ::-1]; n, m = P.shape[0]-1, P.shape[1]-1; mat = np.full((n, m), 'H'); zm = (Z[1:]+Z[:-1])/2
    for i in range(n):
        for j in range(m):
            r = m-1-j                                                                        # (cell r = between point r and r+1, counted from the window down)
            mat[i, j] = 'F' if 8 <= r < 17 and -.690 < zm[i] < .086 else 'U' if r < 7 else 'k' if r in (7, 17) and -.690 < zm[i] < .086 else 'D' if 21 < r < 25 and -.590 < zm[i] < -.265 else 'H'
            if r == 5 and -.6450 < zm[i] < -.5330: mat[i, j] = ' '
    quilt(c, P, mat, dict(H=(D+'.Hard', (53, 54, 58)), U=(D+'.Hard', CARD), D=(D+'.Hard', (19, 19, 21)), k=(D+'.Hard', (15, 15, 17)), F=(D+'.Detail', 'felt')), None, 52, T)
    handle(c, D, Fr.look((float(X(-.589, -.0215))-.0050, -.0215, -.589), (-1, 0, 0)))
    q = A((-.800, .036), (-.700, .0345), (-.620, .0300), (-.540, .0200), (-.470, -.0020), (-.420, -.0300), (-.384, -.0585)); q = spline(q, 15); line(c, np.stack([X(q[:, 0], q[:, 1])-.0004, q[:, 1], q[:, 0]], 1), .0019, (12, 12, 13), D+'.Hard', (1, 0, 0))
    # on the arm rest: the silver switch plate, behind it the black cup to pull the door shut
    f = Fr.look((.6615, -.1572, -.5000), (-.18, 1, 0), (0, 0, -1)); lay(c, D+'.Detail', poly([(-.0280, -.1050), (.0290, -.1050), (.0295, .0600), (.0275, .1080), (.0130, .1160), (-.0060, .1050), (-.0255, .0500)], [.004, .004, .03, .010, .010, .02, .04], 3), f, .0046, .008, .0022, pic='silver')
    for x, y in ([(-.0115, .0060), (.0125, .0060), (-.0105, .0420), (.0130, .0420)] if s > 0 else [(.0010, .0260)]): rocker(c, D, f, x, y, w=.0215, l=.0290)
    if s > 0: rocker(c, D, f, .0100, .0800, 'lock', .0190, .0140)
    bezel(c, D+'.Hard', Fr.look((.6605, -.1582, -.3120), (-.18, 1, 0), (0, 0, -1)).at(0, 0, .0004), rect(.0430, .1500, .018, 3), .0075, .0052, .042, (30, 30, 33), taper=.004)
    # the lip of the pocket, the grille in the lower front corner, two plugs
    o = poly([(-.575, -.3935), (-.285, -.3935), (-.270, -.3600), (-.580, -.3540)], [.018, .018, .010, .012], 3); XL = lambda z, y: lo(z)-.0215+0*y; on_card(c, D, XL, o, 0, .0050, .0022, None, 'Hard', (36, 36, 39), nx=9, ny=1)
    on_card(c, D, X, poly([(-.774, -.287), (-.700, -.287), (-.556, -.482), (-.765, -.465), (-.803, -.420), (-.803, -.381)], [.02, .012, .008, .03, .02, .03], 4), .0050, .009, .0026, 'mesh', nx=5, ny=4)
    for z, y in ((-.828, -.047), (.103, -.106)): add(D+'.Hard', lathe([(0, .0030), (.0060, .0030), (.0072, .0020), (.0076, -.002)], 10), (22, 22, 24), Fr.look((float(X(z, y)), y, z), (-1, 0, 0)))
    keep_old(c, car, 'DR' if right_ else 'DL'); c.m = 1
def reardoor(c, car, s):
    """A back door, all of it in one part with the picture (its plastic has its own drawn grain)."""
    c.m = s; right_ = s*c.side > 0; D = 'Door_R2' if right_ else 'Door_L2'; add = c.add; far = behind(car, 'DR2' if right_ else 'DL2', 1 if right_ else -1, .17, 1.07); zend = curve([-.55, -.47, -.42, -.36, -.30, -.20, -.10, 0, .05, .115], [.848, .856, .872, .900, .924, .968, 1.015, 1.062, 1.085, 1.112])          # (as far as the bench's padded side: else a black gap)
    u0, u1, yl = ip([.20, .32, .98], [.720, .717, .6845]), ip([.20, .32, .98], [.720, .716, .6715]), ip([.20, .32, .44, .62, .98], [.062, .082, .099, .105, .113]); ai = ip([.30, .36, .42, .48, .54, .60, .66, .74, .80, .86, .90], [.712, .675, .652, .636, .614, .612, .615, .619, .643, .676, .674])
    w1, w2 = ip([.32, .38, .44, .50, .56, .62, .68, .74, .80, .86], [.716, .690, .663, .637, .613, .6125, .616, .626, .664, .674]), ip([.32, .44, .56, .62, .74, .86], [.722, .706, .694, .687, .676, .671]); yt = ip([.20, .885], [-.045, .016]); yb = ip([.20, .82], [-.164, -.206])
    def X(z, y):
        z, y = np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float)); t = np.clip((-.06-y)/.09, 0, 1); x = u0(z)+(u1(z)-u0(z))*t; arm = np.interp(y, [-.300, -.235, -.206, -.160, -.151, -.146, -.140, -.128], [.75, .93, 1, 1, .92, .70, .30, 0]); x = np.where(y > -.300, x+(np.minimum(ai(z), x)-x)*arm*(y < -.128), x)
        low_ = w1(z)+(w2(z)-w1(z))*smooth(-.300, -.370, y); x = np.where(y < -.235, x+(low_-x)*smooth(-.235, -.300, y), x); return np.minimum(x, far(z, y))
    VV = np.r_[0, .02, .05, .109, .165, .231, .285, .335, .39, .45, .51, .57, .63, .69, .75, .80, .845, .885, .92, .97, 1.]; ph = A(.0480, -.0080, 0, 0, -.060, -.100, -.128, -.140, -.146, -.151, -.160, -.185, 0, 0, -.235, -.265, -.300, -.340, -.400, -.460, -.505, -.533, -.541); net, st = [], []
    for v in VV:
        y = ph.copy(); z = .200+(zend(y)-.200)*v; t, b = yt(z[2]), yb(z[12]); y[2], y[3] = t+.0012, t-.0012; y[0] = max(y[0], t+.0100); y[1] = max(y[1], t+.0050); y[4] = min(y[4], t-.004); y[12], y[13] = b, b-.0035; y[11] = max(y[11], b+.006); z0 = float(z[2]); h = float(yl(.200+(1.04-.200)*v)); y = np.r_[h-.0065, h, h-.001, h-.0085, h-.022, y]; z = .200+(zend(y)-.200)*v; f = smooth(0, .04, v)
        x = X(z, y); x[:5] = u0(z[:5])+A(.040, .030, .016, .006, .002); on = .02 < v < .90; x[8:18] += .0022 if on else 0; x = np.minimum(x, far(z, y)+.003); x = x+(np.maximum(.752, x)-x)*(1-f)+.0110*(v == 1); net.append(np.stack([x, y, z], 1)); st.append(np.stack([z, np.cumsum(np.r_[0, np.linalg.norm(np.diff(np.stack([x, y], 1), axis=0), axis=1)])], 1))
    P, T = np.array(net)[:, ::-1], np.array(st)[:, ::-1]; n, m = len(VV)-1, P.shape[1]-1; mat = np.full((n, m), 'V'); vm = (VV[1:]+VV[:-1])/2
    for i in range(n):
        for j in range(m): r = m-1-j; mat[i, j] = ' ' if r == 5 and .109 < vm[i] < .231 else 'F' if 8 <= r < 17 and .02 < vm[i] < .885 else 'k' if r in (7, 17) and .02 < vm[i] < .885 else 'V'
    quilt(c, P, mat, dict(V=(D+'.Detail', 'grain'), F=(D+'.Detail', 'felt'), k=(D+'.Detail', ('sw', 'black'))), None, 52, T)
    zc = .3480; f = Fr.look((float(X(zc, .020))-.0060, .0200, zc), (-1, 0, 0)); handle(c, D, f, .1100, deep=.0100)
    f = Fr.look((.6480, -.1455, .4400), (-.16, 1, 0), (0, 0, -1)); lay(c, D+'.Detail', poly([(-.0110, -.0450), (.0200, -.0450), (.0180, .0480), (.0060, .0480)], [.006, .006, .008, .008], 3), f, .0046, .007, .0020, pic='silver'); rocker(c, D, f, .0050, 0, w=.0160); f = Fr.look((.6420, -.1475, .5650), (-.16, 1, 0), (0, 0, -1)); o = rect(.0300, .1050, .013, 3)
    add(D+'.Detail', loft([ring3(inset(o, -.0060), -.002), ring3(inset(o, -.0048), .0038), ring3(inset(o, -.0020), .0046), ring3(o, .0036), ring3(o, 0)]), fr=f, sw='dark'); add(D+'.Detail', recess(o, .035, .004), fr=f, sw='black'); keep_old(c, car, 'DR2' if right_ else 'DL2'); c.m = 1

# ---------------------------------------------------------------- 9. what stays from the old shell, roof, belts; all together
def old(c, car):
    """The old shell's roof lining, pillars, floor and rear shelf come over with new colours; its dash, tunnel, seats, bench and head rests go."""
    p = car.P['Body_Cabin']; l = comps(p); m = p.mean(1); ax = np.abs(m[:, 0]); a0 = l == 0; low = m[:, 1] < -.30; n = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); under = a0 & (m[:, 2] < -.55) & (m[:, 1] > -.42) & (m[:, 1] < -.10) & (n[:, 1] < -.3) | a0 & (m[:, 2] < -.55) & (m[:, 1] > -.42) & (m[:, 1] < .04) & (np.abs(m[:, 0]) > .66) & (np.sign(m[:, 0])*n[:, 0] > .5); done = under.copy(); c.taken = {}          # under = the old dash's underside, it would lie across the pedals, and its two ends, which touch the doors
    def take(q, to, col, crease=45): q = q & ~done; c.raw(to, p[q], col, crease, 'old'); done[:] |= q
    done |= a0 & (ax < .540) & (m[:, 2] > 1.12) & (m[:, 2] < 1.29) & (m[:, 1] > .10) & (m[:, 1] < .32); take(a0 & (m[:, 1] > .25), 'Hard', LINER); take((l == 41) | (l == 2), 'Hard', PILLAR); take(a0 & (m[:, 2] > 1.12) & (m[:, 1] > .10) & (m[:, 1] < .25), 'Suede', (40, 40, 43))
    take(a0 & (m[:, 2] < -.42) & (m[:, 1] > .10) & (ax > .60), 'Hard', PILLAR); take(a0 & (m[:, 2] < -.80) & (m[:, 1] < -.27) & (ax < .70), 'Carpet', CARPET); take(a0 & low & ~((m[:, 2] > .40) & (ax < .60)) & ~((ax < .21) & (m[:, 2] < .42)), 'Carpet', CARPET); take(a0 & (m[:, 2] > .55) & (ax > .60) & (m[:, 1] < .25), 'Suede', (34, 34, 37)); take(a0 & (ax > .70) & (m[:, 1] < .10) & (m[:, 2] < .55), 'Carpet', CARPET)
    c.taken['Body_Cabin'] = done & ~under & ~(a0 & (ax < .540) & (m[:, 2] > 1.12) & (m[:, 2] < 1.29) & (m[:, 1] > .10) & (m[:, 1] < .32))
    q = a0 & (m[:, 2] < -.64) & (m[:, 2] > -.86) & (m[:, 1] > .04) & (m[:, 1] < .24) & (np.sign(m[:, 0])*n[:, 0] > .4); f = p[q][:, ::-1]-n[q][:, None]*.0045; c.raw('Hard', f, PILLAR, 45)          # the pillar's foot, seen from the seats (the old one only had an outer side)
    c.add('Hard', facing(grid(np.array([[[x, y, z] for x in (-.700, -.35, 0, .35, .700)] for y, z in ((-.258, -.800), (-.272, -.900), (-.285, -.965), (-.315, -.9685))])), (0, -1, 0)), (20, 20, 22))          # the board under the dash, down to the toe board
def roof(c, car):
    for s in (-1, 1): visor(c, Fr((s*.285, .4415, -.325), (1, -s*.035, 0), (0, -.06, -1)), .38, .135, LINER, t=.012); c.L[-1]['part'] = 'Hard'
    roomlamp(c, Fr.look((0, .4558, -.285), (0, -1, -.08), (0, 0, -1))); mirror_in(c, Fr.look((0, .393, -.372), (.28, -.05, 1)), w=.235, h=.062, stem=(0, .455, -.405), part='Detail'); g = car.P['SeeThrough_Window']; l = comps(g); [c.glass_band(g[l == i], step=.13) for i in (0, 2)]
    c.add('Suede', facing(grid(np.array([[[x, y, z] for x in (-.650, -.32, 0, .32, .650)] for y, z in ((.040, 1.262), (.100, 1.270), (.186, 1.2820), (.1990, 1.2880), (.2030, 1.3000), (.2030, 1.3220))])), (0, .4, -1)), (40, 40, 43))          # the shelf's front edge, where the old head rests stood
    for s in (-1, 1):                                                                        # the front belts: from the ring on the pillar's inner side down beside the seat, behind its shoulder, tongue at the height of the window's edge
        n = A(-s*.3, 0, -.95); way = A((s*.579, .385, .222), (s*.611, .20, .217), (s*.628, .10, .213), (s*.645, 0, .208), (s*.662, -.08, .204), (s*.680, -.16, .200), (s*.692, -.24, .196), (s*.694, -.32, .193), (s*.695, -.42, .193))
        belt(c, way, nrm=n, col=(44, 45, 49)); c.add('Hard', rbox(.050, .060, .022, .007, 1), (96, 95, 93), Fr.look((s*.577, .405, .223), n))
        g = Fr.look(A(s*.6348, .060, .2111)+n*.003, n, (-s*.17, 1, .045)); c.add('Hard', rbox(.0580, .0220, .0120, .0035), (18, 18, 20), g); c.add('Detail', shift(plate(rect(.0230, .0400, .004, 2), .0030, .0008), 0, -.0290, .0010), fr=g, sw='satin')
def strays(car):
    """Five loose painted triangles beside the front seats (tools/cars/carfix/sides/ronin_ct9a.json takes them out of the game's car): away here too, or the rubber over painted edges would draw them black."""
    q = car.P['Body_Paint']; m = (np.abs(np.abs(q[..., 0])-.61).max(1) < .045) & (q[..., 1].min(1) > -.26) & (q[..., 1].max(1) < .12) & (q[..., 2].min(1) > .03) & (q[..., 2].max(1) < .22); assert m.sum() in (0, 5), 'the loose triangles beside the seats changed: %d' % m.sum()
    for D in (car.P, car.N, car.UV): D['Body_Paint'] = D['Body_Paint'][~m]
def build(car, side=1):
    strays(car); c = Cabin(ID, side, pictures(Sheet())); eye = [.385, .312, -.015]
    dash(c); strip(c); hood(c); stack(c); console(c); brake(c); feet(c); wheel(c)
    for s in (-1, 1): frontseat(c, s)
    bench_(c); old(c, car); roof(c, car)
    for s in (-1, 1): door(c, car, s); reardoor(c, car, s)
    thin(c); c.info.update(cover=['Body_JambCover'], room=((-.80, -.595, -1.06), (.80, .58, 1.16), .745), merge=dict(Leather='Hard', Carpet='Suede'), eye=eye, ref=['Body_Alu', 'Body_Base', 'Body_Exhaust', 'Body_Exhaust2', 'Body_Engine', 'SeeThrough_Lens_Clear', 'SeeThrough_Lens_Red', 'SeeThrough_Lens_Red2'], old=['Body_Cabin', 'Body_CabinCarbon', 'Body_CabinMetal', 'Body_CabinTile', 'SteeringWheel_t24', 'SteeringWheel_t24.001'],
        views=dict(p_main=dict(eye=[.53, .44, .20], at=[.16, -.14, -.60], fov=52), p_left=dict(eye=[-.50, .40, .22], at=[.03, -.15, -.60], fov=52), p_eye=dict(eye=[.43, .29, .02], at=[.375, -.035, -.60], fov=46), p_stack=dict(eye=[.08, .09, -.05], at=[-.005, -.085, -.62], fov=38), p_lever=dict(eye=[.10, .17, -.08], at=[.005, -.30, -.375], fov=42), p_dials=dict(eye=[.385, .17, -.33], at=[.385, .022, -.72], fov=40),
            p_seatR=dict(eye=[1.25, .38, -.78], at=[.16, -.08, .16], fov=42, hide=['Door_R.', 'DR__', 'Paint', 'Trim', 'JambCover', 'Cover']), p_seatL=dict(eye=[-1.25, .38, -.78], at=[-.16, -.08, .16], fov=42, hide=['Door_L.', 'DL__', 'Paint', 'Trim', 'JambCover', 'Cover']), p_rear=dict(eye=[.12, .36, .22], at=[-.03, -.17, 1.0], fov=64), p_beltL=dict(eye=[-.05, .38, -.30], at=[-.38, .08, .30], fov=48), p_beltR=dict(eye=[.05, .38, -.30], at=[.42, .04, .28], fov=48), p_doorR=dict(eye=[-.40, .02, -.37], at=[.70, -.24, -.37], fov=34, only=['Door_R.', 'DR__']), p_doorL=dict(eye=[.40, .02, -.37], at=[-.70, -.24, -.37], fov=34, only=['Door_L.', 'DL__']), p_doorR2=dict(eye=[-.40, .04, .60], at=[.70, -.22, .62], fov=36, only=['Door_R2', 'DR2__']), eye=dict(eye=eye, down=12, fov=60), dials=dict(eye=eye, at=[.385, .02, -.72], fov=26), console=dict(eye=[.34, .34, .12], at=[0, -.19, -.52], fov=56), dash=dict(eye=[0, .32, .15], at=[0, -.05, -.70], fov=66), wide=dict(eye=[-.42, .40, .25], at=[.18, -.10, -.62], fov=66), wheel=dict(eye=[.30, .22, .0], at=[.40, 0, -.56], fov=50), doorR=dict(eye=[.08, .20, -.15], at=[.72, -.14, -.36], fov=66), seats=dict(eye=[0, .33, -.55], at=[0, -.16, .55], fov=80), rear=dict(eye=[0, .33, .12], at=[0, -.12, 1.0], fov=72), feet=dict(eye=[.38, -.02, -.2], at=[.37, -.40, -.88], fov=70), top=dict(eye=[0, 2.3, -.05], at=[0, 0, -.05], fov=52, hide=['Paint', 'Trim', 'old', 'Cover']), outR=dict(eye=[2.6, .6, -.6], at=[0, .05, 0], fov=40), outF=dict(eye=[1.1, 1.0, -2.7], at=[0, .1, -.2], fov=40)))
    return c
