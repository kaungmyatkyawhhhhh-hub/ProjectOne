"""Toyoka AE86 (the light rear-drive coupe of 1985, home market, early GT trim, 5-speed manual, maroon and red inside), driver on the right.
Studied 28 Dec 2026 from photos of the real car (links in the vault note "inside toyoka_ae86"). All numbers in metres.
The car's source model has the real one's shapes: dash, doors, seats, pillars and floor are taken over piece by piece and get the real colours;
dials, climate panel, radio, switches, wheel seam, lever pattern, pedal ribs, mats, mirror and roof are new."""
import sys
from kit import *
from car import comps
from ct9a import thin
from pleiad_gc8 import field, lay, noise, to
ID = 'toyoka_ae86'
MAROON, LOW, POST, CARPET, MAT = (74, 43, 44), (37, 27, 28), (43, 32, 33), (52, 27, 28), (36, 24, 25)
POD, BLACK, DARK, HOLE = (74, 75, 81), (25, 25, 27), (17, 17, 19), (10, 10, 11)
RED, SEATRED, BROWN, VINYL = (142, 26, 25), (158, 27, 22), (55, 32, 33), (41, 28, 28)
ROOF, SILVER, LEATHER = (112, 101, 95), (150, 151, 155), (29, 29, 31)
_B = sys.modules.get('__main__')                                                             # moving pieces the kit has no kind for yet: they borrow a material
for _k, _v in dict(StalkTurn='Hard', Handbrake='Leather').items():
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS[_v])
# the dial face: its frame, size, and the dials in it (x, y from its middle)
DIAL = Fr.look((.3275, .1875, -.6225), (0, .628, .778)); PW, PH = .331, .107
SPD, REV, SMALL = (-.0640, -.0135), (.0540, -.0135), dict(fuel=-.1390, oilBar=.0980, waterCH=.1365)
RD, SY = .0490, -.0405                                                                       # radius of the two big scales; where the three small needles turn
kmh, krpm = (lambda v: -115+212*v/180), (lambda v: -115+25.75*v)
AMBER, INK, REDN = (246, 164, 42), (232, 232, 226), (232, 52, 52)

# ---------------------------------------------------------------- the one picture (no maker's marks, no codes)
def ticks(p, x, y, R, f, vs, long, w, col): [p.line([(x+np.sin(rad(f(v)))*R, y-np.cos(rad(f(v)))*R), (x+np.sin(rad(f(v)))*(R-long), y-np.cos(rad(f(v)))*(R-long))], w, col(v)) for v in vs]
def face(p):
    X, Y = lambda x: (x+PW/2)*1000, lambda y: (PH/2-y)*1000; p.box(0, 0, p.w, p.h, (13, 13, 15), .35)
    x, y = X(SPD[0]), Y(SPD[1]); R = RD*1000; c = lambda v: AMBER if v > 99 else INK
    ticks(p, x, y, R, kmh, np.arange(0, 181, 5), 3.2, .55, c); ticks(p, x, y, R, kmh, range(0, 181, 10), 4.4, 1., c); ticks(p, x, y, R, kmh, range(0, 181, 20), 6.4, 2.1, c)
    for v in range(0, 181, 20): a = rad(kmh(v)); r = R-(11.8 if v < 100 else 13.2); p.text(x+np.sin(a)*r, y-np.cos(a)*r, str(v), 5., c(v), 'wide')
    p.text(x+36, y+18.4, 'km/h', 3.8, INK, 'din')
    for yy, w, t in ((-14.5, 11.5, '61374'), (12.5, 9.5, '286')):                              # the two counters
        p.box(x-w-1, y+yy-3.3, x+w+1, y+yy+3.3, (4, 4, 5), .3); [p.text(x-w+2.2+i*4.45+(1 if w < 11 else 0), y+yy, ch, 4.3, (222, 222, 214), 'dig') for i, ch in enumerate(t)]
    x, y = X(REV[0]), Y(REV[1]); c = lambda v: REDN if v > 7.65 else AMBER if v > 7.25 else INK
    ticks(p, x, y, R, krpm, np.arange(0, 8.01, .1), 3.3, .5, c); ticks(p, x, y, R, krpm, np.arange(0, 8.1, .5), 4.2, .7, c); ticks(p, x, y, R, krpm, range(9), 6., 1.8, c)
    for v in range(9): a = rad(krpm(v)); p.text(x+np.sin(a)*(R-11), y-np.cos(a)*(R-11), str(v), 5.4, c(v), 'wide')
    p.text(x+2, y+15.2, 'x1000 r/min', 3.5, INK, 'din')
    for k, lo, hi, t in (('fuel', 'E', 'F', 'FUEL'), ('oilBar', 'L', 'H', 'OIL'), ('waterCH', 'C', 'H', 'TEMP')):
        x, y = X(SMALL[k]), Y(SY)-17.5; p.box(x-17, y-2.6, x+17, y+9.6, (24, 24, 27), .35, rad=1); p.line([(x-14.5, y), (x+14.5, y)], .8, INK); k == 'waterCH' and p.line([(x+10, y), (x+14.5, y)], .9, REDN)
        [p.line([(x+d, y-1.3), (x+d, y+.4)], .7, INK) for d in (-14.3, -7.2, 0, 7.2, 14.3)]; p.text(x-13, y+4.4, lo, 3.2, INK, 'din'); p.text(x+13, y+4.4, hi, 3.2, REDN if k == 'waterCH' else INK, 'din'); p.text(x, y+4.4, t, 3., (196, 196, 192), 'din')
def panel(p):                                                                                # heater and air conditioner: two rows of slides
    p.box(0, 0, p.w, p.h, (15, 15, 17), .4); X, Y = lambda x: x*1000+117, lambda y: (.104-y)*1000; w = (222, 224, 222)
    for x0, x1, y in ((-87, -1, .0925), (34, 88, .0925), (-87, -1, .0655), (34, 65, .0655)): p.box(117+x0, Y(y)-1.5, 117+x1, Y(y)+1.5, (5, 5, 6), .6, rad=1)
    for t, x, c in (('VENT', -76, (70, 130, 240)), ('B/L', -55, (70, 130, 240)), ('HEAT', -35, (236, 60, 50)), ('DEF', -14, AMBER), ('RECIRC', 44, INK), ('FRESH', 76, INK)): p.dot(117+x-8.5, Y(.0845), .9, c); p.text(117+x+1, Y(.0845), t, 3.1, w, 'din')
    p.text(117-49, Y(.0755), 'AUTO AIR CONDITIONER', 2.9, (190, 210, 60), 'din'); p.text(117-100, Y(.0655), 'TEMP', 2.9, w, 'din')
    for i in range(80): a = i/80; y = Y(.0600); p.box(117-85+a*83, y+1.9*(1-a), 117-85+(a+.0135)*83, y+2.2, (40+int(190*a), 80-int(36*a), 200-int(160*a))); p.box(117-85+a*83, y+2.2, 117-85+(a+.0135)*83, y+2.5, (30, 30, 32))
    [p.text(117+x, Y(.0735), t, 2.8, w, 'din') for t, x in (('OFF', 36), ('LO', 46), ('M', 55), ('HI', 64))]; icon(p, 'fan', 117+73, Y(.0655), 5, w)
def eq(p):                                                                                   # upper half of the radio: seven slides
    X, Y = lambda x: x+88, lambda y: -42-y; p.box(0, 0, 176, 50, (14, 14, 16), .35); p.frame(1.2, 1.2, 174.8, 48.8, .4, (64, 65, 68)); g = (176, 180, 178)
    for i, x in enumerate((-62, -46, -31, -15, 1, 16, 32)): p.box(X(x)-.9, Y(-50), X(x)+.9, Y(-88), (4, 4, 5)); p.text(X(x), Y(-46.4), ('60', '150', '400', '1k', '2.4k', '6k', '15k')[i], 2.5, g, 'din')
    for y in (-55, -69, -83): p.line([(X(-74), Y(y)), (X(-67), Y(y))], .35, g); p.line([(X(37), Y(y)), (X(43), Y(y))], .35, g)
    [p.text(X(-79), Y(y), t, 2.6, g, 'din') for y, t in ((-55, '+10'), (-69, '0'), (-83, '-10'))]; p.text(X(70), Y(-48), 'EQUALIZER', 2.5, g, 'din'); p.text(X(70), Y(-76), 'LEVEL', 2.5, g, 'din')
    for i in range(6): p.box(X(60)+i*3.4, Y(-80), X(62.4)+i*3.4, Y(-84), (60, 200, 90) if i < 4 else (206, 60, 40))
def tape(p):                                                                                 # lower half: cassette door, scale, keys
    X, Y = lambda x: x+88, lambda y: -92-y; p.box(0, 0, 176, 50, (15, 15, 17), .35); p.frame(1.2, 1.2, 174.8, 48.8, .4, (64, 65, 68)); g = (176, 180, 178)
    p.box(X(-73), Y(-97), X(-3), Y(-108.5), (4, 4, 5), .2, rad=1); p.line([(X(-69), Y(-102.6)), (X(-7), Y(-102.6))], .5, (52, 53, 56)); p.box(X(-74), Y(-112.5), X(0), Y(-125.5), (8, 16, 14), .12, rad=1)
    [p.text(X(-68+i*12.4), Y(-116.2), t, 2.9, (110, 214, 190), 'din') for i, t in enumerate(('88', '92', '96', '100', '104', '108'))]; [p.text(X(-68+i*12.4), Y(-122), t, 2.7, (224, 170, 70), 'din') for i, t in enumerate(('54', '60', '80', '100', '130', '160'))]
    p.box(X(-32.5), Y(-113.4), X(-31.7), Y(-124.6), (240, 60, 40)); [p.text(X(x), Y(y), t, 2.5, g, 'din') for x, y, t in ((43.5, -96.6, 'VOL'), (70.5, -96.6, 'TUNE'), (43.5, -121, 'BAL'), (70.5, -121, 'TONE'))]
def switch(w, h, ic):
    def f(p): p.box(0, 0, w, h, (21, 21, 23), .45); p.box(w*.10, h*.10, w*.90, h*.90, (31, 31, 34), .4, rad=1.2); [icon(p, k, w*x, h*y, s, c) for k, x, y, s, c in ic]
    return f
def pictures(s):
    s.put('face', PW*1000, PH*1000, face, 3.0, r=.35); s.put('panel', 234, 50, panel, 2.3); s.put('eq', 176, 50, eq, 2.3); s.put('tape', 176, 50, tape, 2.3); W, G = LIT, (80, 214, 120)
    s.put('mirr', 39, 49, switch(39, 49, [('up', .5, .22, 5, W), ('down', .5, .78, 5, W), ('left', .20, .5, 5, W), ('right', .80, .5, 5, W)]), 2.); s.put('rear', 16, 33, switch(16, 33, [('rear', .5, .3, 9, AMBER)]), 2.4)
    s.put('fog', 32, 18, switch(32, 18, [('beam', .5, .5, 9, G)]), 2.4); s.put('pop', 32, 18, switch(32, 18, [('beam', .36, .5, 8, W), ('up', .72, .5, 5, W)]), 2.4); s.put('haz', 20, 22, lambda p: (p.box(0, 0, 20, 22, (168, 26, 24), .4), icon(p, 'hazard', 10, 11.4, 11, W)), 2.4)
    def ring(p):
        p.box(0, 0, 62, 62, (16, 16, 18), .5)
        for i in range(60): a = rad(i*6); d = A(np.sin(a), -np.cos(a)); p.line([d*28.6+31, d*(25.8 if i % 5 else 24.2)+31], .5 if i % 5 else .9, (206, 207, 208) if i % 5 == 0 else (128, 129, 132))
    s.put('ring', 62, 62, ring, 2.); s.put('wipe', 20, 20, lambda p: (p.box(0, 0, 20, 20, (24, 24, 26), .45), icon(p, 'wiper', 10, 10, 13, W)), 2.2); s.put('lamp_', 20, 20, lambda p: (p.box(0, 0, 20, 20, (24, 24, 26), .45), icon(p, 'beam', 10, 10, 13, W)), 2.2)
    return s.pack()
from sheet import FONT; FONT['wide'] = 'bahnschrift.ttf'

# ---------------------------------------------------------------- the source inside, piece by piece
SRC = dict(SM_Body_101_MI_Cabin_004='B', SM_Body_101_MI_Cabin_005='L', SM_Body_101_MI_Cabin_006='C', SM_Body_101_MI_Cabin_007='G', SM_Body_101_MI_Cabin_008='R', SM_Body_101_MI_Cabin_010='F', SM_Body_101_MI_Cabin_011='S', SM_Body_101_MI_Cabin_012='H', SM_Body_101_MI_Cabin_013='T', SM_Body_101_MI_Cabin_014='E',
    SM_Body_101_MI_Cabin_017='Q')
SRC.update({'plastic1_:AE86MI_Cabin_Leather': 'WL', 'plastic1_AE86:AE86MI_Cabin1': 'WC', 'MI_Exhaust_008_AE86:MI_Cabin_Lea': 'KL', 'MI_Exhaust_013': 'KB', 'MI_Glass_008': 'RB', 'MI_Glass_005': 'RL', 'MI_Glass_009': 'RC', 'Glass3_AE86:MI_Cabin1': 'MB', 'Glass3_AE86:MI_Cabin_:': 'ML', 'Glass3_AE86:MI_Cabin_Leat': 'MC'})
class Old:
    """The pieces of the source inside, laid onto the game's size (fitted on the left door glass: 1.590, the same on all three axes). 'B3' = piece 3 of the plastic, biggest first; L vinyl, C red vinyl, G gear boot, R roof, F carpet, S and T seat cloth, H seat vinyl, E belts, WL and WC wheel, R. and M. doors, K hatch."""
    def __init__(s, car):
        s.p, s.n, s.box, s.used = {}, {}, {}, set()
        for k in car.P:
            t = next((v for a, v in SRC.items() if a in k), None) if k.startswith('src/') else None
            if t is None: continue
            p = car.P[k]*1.5901468+A(0, -.593852525, -.696185939); l = comps(p)
            for j, i in enumerate(np.argsort(-np.bincount(l), kind='stable')): q = l == i; s.p[t+str(j)], s.n[t+str(j)] = p[q], car.N[k][q]
        s.box = {i: (q.reshape(-1, 3).min(0), q.reshape(-1, 3).max(0)) for i, q in s.p.items()}
    def pick(s, *ids): return np.concatenate([s.p[i] for i in ids])
    def within(s, lo, hi, pre): return [i for i, (a, b) in s.box.items() if i.rstrip('0123456789') == pre and (a > A(*lo)).all() and (b < A(*hi)).all() and i not in s.used]
    def rest(s, pre): return [i for i in s.box if i.rstrip('0123456789') == pre and i not in s.used]
    def take(s, c, part, col, *ids, much=0., where=None, size=.14, sw=None, once=True):
        """where(middle, normal) picks some of the triangles (the rest can be taken with another colour)."""
        for i in ids:
            if once: s.used.add(i)
            p, n = s.p[i], s.n[i]
            if where is not None: f = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); q = where(p.mean(1), f); p, n = p[q], n[q]
            if not len(p): continue
            c.raw(part, p, col, 42, 'old', unit(n))
            if much: c.L[-1]['c'] = tone(p.reshape(-1, 3), col, much, size).reshape(-1, 3, 3)
            if sw: c.L[-1]['uv'][:] = c.sheet.sw(sw); c.L[-1]['c'][:] = 255
    def paint(s, c, pic, b, *ids, part='Detail', ax=(0, 1), way=1):
        """Lays a drawing straight on these pieces: b = x0, y0, x1, y1 in the car."""
        u = c.sheet.uv[pic]
        for i in ids: s.used.add(i); p = s.p[i]; c.raw(part, p, (255, 255, 255), 42, 'pic', unit(s.n[i])); x, y = (np.clip((p[..., a]-lo)/(hi-lo), 0, 1) for a, lo, hi in ((ax[0], b[0], b[2]), (ax[1], b[1], b[3]))); c.L[-1]['uv'] = np.stack([u[0]+x*(u[2]-u[0]), u[1]+y*(u[3]-u[1])], -1)

# ---------------------------------------------------------------- 1. dash
isdash = lambda m, n: (m[:, 2] < -.44) & (m[:, 1] > .055) & ~ispost(m, n)
ispost = lambda m, n: (m[:, 1] > .262) | (m[:, 2] > -.44) & (m[:, 1] > .10)
def dash(c, O):
    add = c.add; T = O.take
    T(c, 'Hard', MAROON, 'L0', much=.10, where=isdash); T(c, 'Suede', POST, 'L0', much=.05, where=ispost); T(c, 'Hard', LOW, 'L0', much=.08, where=lambda m, n: ~isdash(m, n) & ~ispost(m, n))
    pod = lambda m, n: (np.abs(m[:, 0]-.3275) > .172) & (n[:, 2] > -.4) & ((m[:, 2] > -.545) | (np.abs(m[:, 0]-.3275) > .24)) & (m[:, 1] > .125)      # the two grey boxes beside the dials
    T(c, 'Hard', POD, 'B0', much=.04, where=pod); T(c, 'Hard', DARK, 'B0', where=lambda m, n: ~pod(m, n)); T(c, 'Hard', MAROON, 'L16', 'L25', much=.06); T(c, 'Hard', BLACK, 'B1', 'B54', 'B89', 'B40', much=.06); T(c, 'Hard', MAROON, 'L20', 'L21', much=.08)
    T(c, 'Leather', RED, 'C2', 'C3', 'C5', much=.07); T(c, 'Leather', (112, 20, 20), 'C4'); T(c, 'Hard', LOW, 'L22', 'L26', much=.05); T(c, 'Hard', BLACK, 'L8', 'B3', much=.06)
    O.paint(c, 'panel', (-.117, .054, .117, .104), 'B43'); O.paint(c, 'eq', (-.088, -.092, .088, -.042), 'B94'); O.paint(c, 'tape', (-.088, -.142, .088, -.092), 'B35')
    O.paint(c, 'mirr', (.164, .079, .203, .128), 'B19'); O.paint(c, 'rear', (.217, .091, .233, .124), 'B138'); O.paint(c, 'fog', (.448, .107, .480, .125), 'B149'); O.paint(c, 'pop', (.499, .107, .531, .124), 'B150'); O.paint(c, 'haz', (.361, .145, .381, .167), 'B41')
    for i in O.within((-.13, .054, -.60), (.13, .108, -.53), 'B'):                            # slides of the climate panel: slots black, grips light
        T(c, 'Detail', (0, 0, 0), i, sw='dark' if i in ('B242', 'B243', 'B246', 'B248', 'B170') else 'white' if i in ('B268', 'B269', 'B272') else 'key')
    for i in O.within((-.09, -.145, -.56), (.09, -.040, -.515), 'B'): z = O.box[i]; big = len(O.p[i]); T(c, 'Detail', (0, 0, 0), i, sw='satin' if big in (60, 58) else 'dark' if big < 10 else 'graphite' if big > 90 else 'grey')
    # clock: sleeping glass in its frame
    T(c, 'Hard', DARK, 'B49', *O.within((-.13, .218, -.70), (-.02, .246, -.60), 'B')); f = Fr.look((-.0743, .2283, -.6666), (0, .43, .903)); add('Detail', quad(.060, .0135)[:2], fr=f, sw='glass'); c.screen('seg', 'ae86Clock', f, .0464, .0111, glass=False)
    # round vents and the two big knobs; ring = the scale round a knob
    for x, i, ic in ((.1045, 'B5', 'wipe'), (.5525, 'B4', 'lamp_')):
        T(c, 'Hard', (30, 30, 32), i); K = O.p[i]; P = K.reshape(-1, 3); f = Fr.look((P.min(0)+P.max(0))/2, face_of(K), (0, 1, 0)); q = f.inv(P); r = np.hypot(q[:, 0], q[:, 1]); top = q[:, 2].max(); R = r.max(); base = q[r > R*.9, 2].max()
        u = c.sheet.uv['ring']; t = np.linspace(0, 2*pi, 48, endpoint=False); d = np.stack([np.cos(t), np.sin(t)], 1); g = grid(np.array([np.c_[d*(R*k), np.full(48, base+GAP)] for k in (.985, .80)]), cv=True); uv = np.stack([(u[0]+u[2])/2+g[0][:, 0]/R*(u[2]-u[0])*.478, (u[1]+u[3])/2+g[0][:, 1]/R*(u[3]-u[1])*.478], 1); add('Detail', to((g[0], g[1], uv), (0, 0, 1)), fr=f)
    T(c, 'Hard', (27, 27, 29), *O.within((.07, .225, -.80), (.145, .295, -.46), 'B'), *O.within((.51, .225, -.80), (.58, .295, -.46), 'B'))
    T(c, 'Hard', (27, 27, 29), *O.within((-.17, .15, -.70), (.012, .215, -.54), 'B'), *O.within((-.64, .155, -.70), (-.52, .260, -.52), 'B'))
def face_of(K): f = np.cross(K[:, 1]-K[:, 0], K[:, 2]-K[:, 0]); n = unit(f); return unit(f[(n@unit(A(0, .4, .92))) > .93].sum(0))

# ---------------------------------------------------------------- 2. the dials
def dials(c, O):
    add, D = c.add, DIAL; u = c.sheet.uv['face']; add('Dials', quad(PW, PH, u), fr=D, keep=True)
    O.take(c, 'Hard', DARK, 'B98', 'B39'); needles = {}
    for n, (x, y), L, a in (('speed', SPD, .0415, kmh(0)), ('rpm', REV, .0415, krpm(0)), *((k, (x, SY), .0170, -40) for k, x in SMALL.items())):
        big = L > .02; z, w = (.0098, .0013) if big else (.0080, .0007); g = A([-w, -.010 if big else 0, 0], [w, -.010 if big else 0, 0], [w*.6, L, 0], [-w*.6, L, 0]); r = rad(-a); R = A([np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1]); V = np.r_[g+[0, 0, .0010], g]
        F = np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]]); add('Needle_'+n, (V@R+[x, y, z], F), fr=D, sw='lamp' if big else 'orange', keep=True); needles[n] = (x, y, L, a, 0)
        if big: add('Hard', shift(lathe([(0, z+.0062), (.0062, z+.0060), (.0074, z+.0046), (.0074, .0040)], 24), x, y, 0), (24, 24, 26), D, keep=True); [add('Hard', shift(lathe([(0, .0052), (.0016, .0048), (.0020, .0010)], 8), x+s*.0155, y, 0), (20, 20, 22), D) for s in (-1, 1)]
        else: add('Hard', plate(rect(.0350, .0120, .001, 1), .0070, .0006), (15, 15, 17), D.at(x, y-.0005, .0126))      # its foot is hidden under a black bridge
    X, Y = lambda x: (x+PW/2)*1000, lambda y: (PH/2-y)*1000
    c.lamps(D, PW, PH, left=(146, 18, 8.5), right=(175, 18, 8.5), hand=(160.5, 42, 8.5), battery=(160.5, 54, 8.5), engine=(160.5, 66, 8.5), high=(X(REV[0]), Y(REV[1])+27, 9), oil=(X(SMALL['oilBar']), 62, 8), fuel=(X(SMALL['fuel']), 62, 8))
    c.info.update(needles=needles, dial=D, scales=dict(speed=('kmh', '0:-115,180:97'), rpm=('redline', '0:-115,8000:91'), fuel=('share', '0:-40,1:40'), oilBar=('bar', '0:-40,8:40'), waterCH=('share', '0:-40,1:40')))

# ---------------------------------------------------------------- 3. wheel, column, pedals, levers
WH = Fr.look((.3286, .1577, -.3452), (0, .3653, .9309)); RI = .1550                           # middle of the rim, its inner radius
def wheel(c, O):
    T, add = O.take, c.add; T(c, 'Wheel', LEATHER, 'WL0', much=.05); T(c, 'Wheel', (31, 31, 33), 'WL1', much=.04); T(c, 'Wheel', (12, 12, 13), 'WL2', 'WL3', 'WL4'); T(c, 'Wheel', SILVER, 'WC0'); T(c, 'Wheel', DARK, 'WC1')
    t = Tree(O.p['WL0']); n = 84; a = (np.arange(n)+.5)*2*pi/n; d = np.cos(a)[:, None]*WH.x+np.sin(a)[:, None]*WH.y; h, _ = t.hit(np.repeat(WH.o[None], n, 0), d, 9)
    for q, r, i in zip(a, h, range(n)):                                                        # sewn by hand along the inside of the rim
        if r > .150: add('Wheel', bar(.0062, .0012, .0008, faces='F'), (92, 90, 90), Fr.look(WH([r*np.cos(q), r*np.sin(q), 0])-d[i]*.0011, -d[i], WH.z).turn('z', 24))
    P = O.p['WL1']; f = Tree(P); up = lambda x, y: float(WH.inv(WH([x, y, .05])+(-WH.z)*f.hit(WH([x, y, .05])[None], -WH.z[None], 9)[0][0])[2])
    o = poly([(-.055, .012), (-.046, .034), (0, .040), (.046, .034), (.055, .012), (.024, -.050), (-.024, -.050)], .008, 2); o = cuts(o, xs=np.linspace(-.05, .05, 7), ys=(-.02, .01)); add('Wheel', tube(np.array([WH([x, y, up(x, y)+.0001]) for x, y in o]), .0009, 4, WH.z, closed=True), (15, 15, 16))      # pressed line along the pad's edge
    z = up(0, -.040)+.0006; g = WH.at(0, -.0400, z)
    for s in ([(-.0046, .0010), (-.0020, .0010), (.0030, .0036), (.0030, -.0036), (-.0020, -.0010), (-.0046, -.0010), (-.0046, .0010)],): add('Wheel', tube(g(np.c_[A(*[p for q in s for p in q]).reshape(-1, 2), np.zeros(len(s))]), .00045, 3, WH.z), (150, 150, 150))
    # column: key barrel, tilt lever, the one stalk on the right (indicator and beam); the wipers are the big knob left of the dials
    T(c, 'Hard', (30, 30, 32), 'B7', 'B70'); T(c, 'Detail', (0, 0, 0), 'B44', sw='satin'); T(c, 'StalkTurn', (26, 26, 28), 'B63')
    c.info.update(wheel=WH.o.tolist(), tilt=22)
def pedals(c, O):
    T, add = O.take, c.add
    for n, pad, arm in (('Clutch', 'B42', 'B115'), ('Brake', 'B45', 'B136'), ('Gas', 'B53', None)):
        k = 'Pedal_'+n; T(c, k, (33, 33, 35), pad); arm and T(c, k, (30, 30, 32), arm); K = O.p[pad]; P = K.reshape(-1, 3); fn = unit(np.cross(K[:, 1]-K[:, 0], K[:, 2]-K[:, 0])); ar = np.linalg.norm(np.cross(K[:, 1]-K[:, 0], K[:, 2]-K[:, 0]), axis=1); m = fn@unit(A(0, .55, .83)) > .85; nn = unit((fn*ar[:, None])[m].sum(0)); f = Fr.look(K[m].reshape(-1, 3).mean(0), nn, (0, 1, 0)); q = f.inv(K[m].reshape(-1, 3)); w, h = np.ptp(q[:, 0]), np.ptp(q[:, 1]); mid = (q.min(0)+q.max(0))/2; t = Tree(K); N = 6 if n != 'Gas' else 9
        for i in range(N):                                                                     # rubber ribs, following the pad
            y = mid[1]+h*.82*((i+.5)/N-.5); d, _ = t.hit(f([mid[0], y, .05])[None], -f.z[None], 9)
            if np.isfinite(d[0]): add(k, bar(w*.74, h*.045, .004, faces='FUDLR'), (20, 20, 21), f.at(mid[0], y, .05-d[0]+.0034))
    T(c, 'Hard', (30, 30, 32), 'B132')
    add('Pedal_Gas', tube([(.523, -.215, -.8620), (.523, -.150, -.8900), (.515, -.060, -.8800)], .0055, 6, (1, 0, 0)), (30, 30, 32))
def levers(c, O):
    T, add = O.take, c.add; T(c, 'Leather', (24, 24, 26), 'G0', much=.06); T(c, 'GearLever', (24, 24, 26), 'G1', much=.04)
    P = O.p['G1'].reshape(-1, 3); hi = P[P[:, 1] > P[:, 1].max()-.010]; lo = P[P[:, 1] < P[:, 1].min()+.008]; ax = unit((hi.min(0)+hi.max(0))/2-(lo.min(0)+lo.max(0))/2); t = Tree(O.p['G1']); m = (hi.min(0)+hi.max(0))/2; f = Fr.look(m, ax*.8+A(0, .2, .12), (0, 0, -1)); z = lambda x, y: .03-float(t.hit(f([x, y, .03])[None], -f.z[None], 9)[0][0])+.0004
    line = lambda q: add('GearLever', tube(np.array([f([x, y, z(x, y)]) for x, y in q]), .00055, 3, f.z), (216, 216, 212))
    for x in (-.0055, 0, .0055): line([(x, -.0050), (x, 0), (x, .0050)])                       # the pattern on top: 1-3-5 over 2-4-R
    line([(-.0055, 0), (-.0028, 0), (0, 0), (.0028, 0), (.0055, 0)])
    T(c, 'Handbrake', (27, 27, 29), 'B23', much=.05); T(c, 'Handbrake', (150, 151, 154), 'B213'); T(c, 'Handbrake', (18, 18, 20), 'B128', 'B220'); T(c, 'Hard', (24, 24, 26), 'B18', 'B274')
    T(c, 'Hard', LOW, 'L5', much=.06); T(c, 'Hard', (44, 31, 32), 'B25', much=.06); T(c, 'Suede', (40, 30, 32), 'Q0'); T(c, 'Hard', DARK, 'B12', 'B13', 'B31', 'B32')
    for i, x in (('B31', -.072), ('B32', .072)): b = O.box[i]; add('Detail', key(.017, .012, .003, .0008), fr=Fr.look((x, b[1][1]-.010, b[0][2]+.012), (0, .75, -.66)).at(0, 0, .004), sw='red')

# ---------------------------------------------------------------- 4. seats, belts
def seats(c, O):
    T = O.take; T(c, 'Suede', BROWN, 'S1', 'S2', 'S0', 'S3', much=.10, size=.09); T(c, 'Suede', SEATRED, 'T0', 'T1', 'T2', 'T3', 'T4', 'T5', 'T6', much=.09, size=.09); T(c, 'Leather', VINYL, *O.rest('H'), much=.07)
    T(c, 'Leather', VINYL, 'L1', 'L2', 'L3', 'L4', 'L10', 'L11', 'L37', 'L38', much=.05); T(c, 'Suede', (45, 33, 35), 'E0', 'E1')

# ---------------------------------------------------------------- 5. roof, floor, everything that is left
def body(c, car, O):
    add, T = c.add, O.take; T(c, 'Suede', ROOF, 'R0', much=.04); T(c, 'Suede', (118, 107, 101), 'R1', 'R2', much=.04); T(c, 'Suede', CARPET, 'F0', much=.12, size=.10)
    mid = O.box['B90']; T(c, 'Suede', ROOF, 'L53'); T(c, 'Detail', (0, 0, 0), 'B90', sw='lamp')
    O.used |= {'B2', 'B124', 'B172', 'B221'}; T(c, 'Hard', (22, 22, 24), 'B158', 'B251'); c.mirror(Fr.look((.003, .5085, -.2290), (.265, -.205, .942)), w=.226, h=.064, d=.034, stem=(0, .556, -.236), part='Detail')
    T(c, 'Suede', POST, 'KL0', 'KL1', much=.05); T(c, 'Leather', RED, 'C0', 'C1', much=.07)
    G = car.P['SeeThrough_Window']; l = comps(G); [c.glass_band(G[l == i], .013, side=.018, off=.0062) for i in np.unique(l) if abs(G[l == i].reshape(-1, 3).mean(0)[0]) < .1 and G[l == i].reshape(-1, 3).mean(0)[2] < 0 and (l == i).sum() > 20]
    H = field(O.pick('F0'), 'y', (-.60, .60), (-.82, -.20), -.12, -1, .6, .012)
    for x in (-.350, .350): lay(c, 'Suede', 'top', H, rect(.340, .420, .040, 3, x, -.530), .0070, .007, .003, col=MAT, nx=6, ny=8)
    T(c, 'Leather', LOW, *O.rest('L'), much=.05); T(c, 'Hard', (27, 27, 29), *O.rest('B')); T(c, 'Hard', (27, 27, 29), *O.rest('KB'))

# ---------------------------------------------------------------- 6. doors
def door(c, O, s):
    D, d = ('Door_R', 'R') if s > 0 else ('Door_L', 'M'); H, V, T = D+'.Hard', D+'.Leather', O.take
    T(c, V, LOW, d+'L0', much=.09); T(c, V, POST, d+'L1', much=.06); T(c, V, RED, d+'C0', much=.08); T(c, H, (30, 24, 25), d+'B0', d+'B3'); T(c, H, (21, 21, 23), d+'B1', d+'B2'); T(c, H, (34, 34, 36), d+'B4', d+'B5'); T(c, H, (22, 22, 24), *O.rest(d+'L'), *O.rest(d+'B'))

def build(car, side=1):
    c = Cabin(ID, side, pictures(Sheet())); c.taken = {}; O = Old(car); dash(c, O); dials(c, O); wheel(c, O); pedals(c, O); levers(c, O); seats(c, O); [door(c, O, s) for s in (1, -1)]; body(c, car, O)
    tags = [l['tag'] for l in c.L]; [l.update(tag='') for l in c.L if l['tag'] != 'pic']; thin(c, .0006); [l.update(tag=q) for l, q in zip(c.L, tags)]
    eye = [.330, .424, .163]; hide = ['Paint', 'Trim', 'lining']; no = lambda s: ['Door_%s.' % s, 'D%s__' % s, 'Paint', 'Trim', 'JambCover', 'Cover']
    c.info.update(cover=['Body_JambCover'], room=((-.80, -.46, -1.04), (.80, .75, 1.45), .70), merge=dict(Carpet='Suede'), eye=eye, ref=['Body_Grille', 'Body_Lamp', 'Body_Paint_p1', 'SeeThrough_Lens_Clear'],
        old=['Body_Cabin_p%d' % i for i in (1, 2, 3, 4)]+['Body_CabinCloth', 'Body_CabinLabel', 'Body_Leather2', 'Body_Leather3', 'Body_Leather4']+['Body_Leather_p%d' % i for i in (1, 2, 3, 4)]+['Body_Screen', 'Body_Suede', 'SteeringWheel_t22', 'SteeringWheel_t22.001', 'SteeringWheel_t22.002'],
        views=dict(eye=dict(eye=eye, down=12, fov=60), left=dict(eye=[.62, .44, .16], at=[-.10, -.02, -.52], fov=60), console=dict(eye=[.28, .42, .16], at=[0, -.08, -.36], fov=55), dash=dict(eye=[0, .42, .28], at=[0, .04, -.60], fov=66), dials=dict(eye=[.3275, .36, -.10], at=[.3275, .185, -.62], fov=42),
            doorR=dict(eye=[.02, .30, -.06], at=[.70, .0, -.10], fov=70), doorL=dict(eye=[-.02, .30, -.06], at=[-.70, .0, -.10], fov=70), seats=dict(eye=[0, .42, -.52], at=[0, 0, .5], fov=78), rear=dict(eye=[-.10, .46, .20], at=[.10, .02, 1.0], fov=72), roof=dict(eye=[0, .10, .20], at=[0, .62, -.12], fov=95), feet=dict(eye=[.33, .06, .06], at=[.36, -.27, -.85], fov=62), stack=dict(eye=[.12, .28, -.05], at=[.01, -.02, -.58], fov=48), lever=dict(eye=[.26, .22, .10], at=[0, -.12, -.28], fov=46),
            seatR=dict(eye=[1.35, .50, -.70], at=[.25, 0, .10], fov=46, hide=no('R')), seatL=dict(eye=[-1.35, .50, -.70], at=[-.25, 0, .10], fov=46, hide=no('L')), wheel=dict(eye=[.33, .34, .16], at=[.3286, .13, -.42], fov=46), top=dict(eye=[0, 2.4, .1], at=[0, 0, .1], fov=52, hide=hide), brake=dict(eye=[.30, .30, -.30], at=[0, -.17, .05], fov=48),
            b_R=dict(eye=[.32, .36, .74], at=[.10, .05, -.5], fov=78), b_L=dict(eye=[-.32, .36, .74], at=[-.10, .05, -.5], fov=78), ps=dict(eye=[-.33, .42, .16], at=[.05, -.12, -.6], fov=75), ps2=dict(eye=[-.33, .42, .16], at=[-.62, -.25, -.6], fov=75), dr2=dict(eye=[.33, .42, .16], at=[.62, -.25, -.6], fov=75),
            m_cat=dict(eye=[.10, .33, .22], at=[.10, .015, -.55], fov=50), m_fupo=dict(eye=[.06, .40, .22], at=[.16, .03, -.55], fov=62), m_wheel=dict(eye=[.3286, .300, .22], at=[.3286, .10, -.45], fov=47), m_across=dict(eye=[-.02, .46, .30], at=[.22, .02, -.40], fov=70), m_through=dict(eye=[1.75, .52, -.62], at=[.20, .10, .02], fov=44, hide=['Door_R.', 'DR__']), m_seat=dict(eye=[1.35, .55, -.75], at=[-.05, .08, .05], fov=48, hide=['Door_R.', 'DR__']),
            outR=dict(eye=[2.6, .75, -.5], at=[0, .15, 0], fov=40), outF=dict(eye=[1.1, 1.1, -2.7], at=[0, .2, -.2], fov=40), outB=dict(eye=[1.3, 1.1, 3.0], at=[0, .2, .5], fov=40))); return c
