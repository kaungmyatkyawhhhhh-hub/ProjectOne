"""Ronin CP9A (the 1999 rally saloon, sixth of its line, 5-speed manual, Japanese car, driver on the right) and, by options, its champion's edition (ronin_cp9a_champ.py).
The old inside of this very car was a true 1:1 shell with its own soft shine: what is right in it stays (dash, middle pod, tunnel, seats, door cards), sorted by its loose pieces, in new materials. Everything the eye rests on is new: dials, wheel, lever, pedals,
panels, radio, cloth, thread, mirror, belts. Sizes, links and reasons: "City Legends/Cars against the real ones/inside ronin_cp9a.md". Metres; pictures in millimetres."""
import sys
from kit import *
from car import Car, comps
from ct9a import facing, line, lay, quilt, tiled, thin, REP
ID = 'ronin_cp9a'
_B = sys.modules.get('__main__')                                                             # the stalks and the hand brake move: parts of their own
for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', Handbrake='Leather').items():
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS[_v])
# the blacks, none like the other: soft dash, the pod's plate, the hard lower half, leather, suede, holes
DASH, POD, LOW, FACE, LEA, SUE, HOLE = (60, 60, 64), (46, 46, 49), (43, 43, 46), (26, 26, 29), (31, 31, 34), (37, 40, 50), (6, 6, 7)
CARD, FELT, LINER, PILLAR, CARPET, BELT = (43, 44, 49), (22, 28, 36), (160, 158, 154), (152, 150, 147), (24, 25, 30), (47, 47, 50)
# what differs between the two sisters
GSR = dict(id='ronin_cp9a', face=(27, 52, 128), face2=(27, 52, 128), num=(238, 240, 244), needle='needlered', tick=(238, 240, 244), small=(238, 240, 244), cloth=((82, 86, 164), (27, 27, 64), (158, 164, 224)), thread=(104, 108, 160), wheelthread=(172, 176, 198), gsr=True, name='cp9a', posts=['Body_Paint_p3'])
PIPE = -.150                                                                                   # z of the welt across the seat cushion
CHAMP = dict(GSR, id='ronin_cp9a_champ', face=(12, 12, 13), face2=(26, 19, 17), num=(255, 74, 42), tick=(255, 74, 42), small=(228, 224, 216), cloth=((168, 34, 40), (62, 13, 17), (222, 86, 84)), thread=(176, 32, 34), wheelthread=(214, 44, 42), gsr=False, name='cp9aT', posts=['Body_Paint_p2'], posts2=(-.355, ['Body_Paint_p1'], 400), lift=.0006)
REP.update(dots=.006); DL2_BELT, DL2_TONGUE = ('DL2.c1', 'DL2.c2', 'DL2.c4'), ('DL2.b2', 'DL2.b3')
# the dial windows on their face, from the middle of the plate: x, y, radius (metres)
DF = Fr.look((.3375, .1190, -.6757), (0, .4472, .8944)); RPM, KMH, TEMP, FUEL = (-.0976, -.0008, .0387), (.0011, .0050, .0484), (.1097, .0126, .0223), (.1097, -.0234, .0223)
HT, HF = (.1245, .0126), (.1230, -.0234); FW, FH = 284., 112.

def pictures(s, o):
    X, Y = lambda x: FW/2+x*1000, lambda y: FH/2-y*1000
    def ital(p, x, y, t, h, col):                                                            # leaning numbers, like the real ones
        k = p.k; f = ImageFont.truetype(WF+'arialbi.ttf', max(4, round(h*k*1.38))); p.D[0].text((x*k, y*k), t, fill=tuple(col), font=f, anchor='mm')
    def dials(p):
        p.box(0, 0, p.w, p.h, (13, 13, 14), .5); N, T = o['num'], o['tick']; q = lambda c, r, a: (c[0]+np.sin(np.radians(a))*r, c[1]-np.cos(np.radians(a))*r)
        c = (X(RPM[0]), Y(RPM[1])); p.dot(*c, 41, o['face'], .5); a = lambda v: -132+262*v/9
        p.arc(*c, 36.4, a(7), a(9), 3.4, (228, 30, 30))
        for i in range(91):
            v = i/10; big = i % 10 == 0; mid = i % 5 == 0; p.line([q(c, 38, a(v)), q(c, 33.2 if big else 35 if mid else 35.8, a(v))], 1.1 if big else .5, T)
        for v in range(10): ital(p, *q(c, 27.2, a(v)), str(v), 6.3, N)
        ital(p, c[0]+1, c[1]+16, 'x1000', 3.6, N); ital(p, c[0]+1, c[1]+20.5, 'r/min', 3.6, N); [p.dot(c[0]+x, c[1]+.6, 1.2, (10, 10, 12)) for x in (-13, 13)]
        c = (X(KMH[0]), Y(KMH[1])); p.dot(*c, 51, o['face'], .5); a = lambda v: -124+1.24*v
        for i in range(91):
            v = i*2; big = i % 10 == 0; mid = i % 5 == 0; p.line([q(c, 47.6, a(v)), q(c, 41.6 if big else 43.6 if mid else 44.8, a(v))], 1.2 if big else .5, T)
        for v in range(0, 181, 20): ital(p, *q(c, 34.6, a(v)), str(v), 6.4 if v < 100 else 6.0, N)
        ital(p, c[0]+35.5, c[1]+17.8, 'km/h', 3.6, N); [p.dot(c[0]+x, c[1]+.2, 1.2, (10, 10, 12)) for x in (-14.5, 14.5)]
        x, y = c[0]+1, c[1]+18.4; p.box(x-17, y-6, x+17, y+6, (16, 16, 17), .4, rad=.8); p.box(x-16, y-5.1, x+16, y+5.1, (147, 133, 92), .25); p.text(x+9, y-2.9, 'ODO', 2.4, (40, 36, 26), 'narrow'); seg7(p, x-12, y-1.2, '086421', 5, (40, 36, 26), .15)
        for (cx, cy, _), h, hi, lo, ic, a0, a1 in ((TEMP, HT, 'H', 'C', 'temp', -119, -60), (FUEL, HF, 'F', 'E', 'pump', -119, -60)):
            c = (X(cx), Y(cy)); p.box(c[0]-23, c[1]-(23 if ic == 'temp' else 17.8), c[0]+24, c[1]+(17.8 if ic == 'temp' else 23), o['face2'], .5); hh = (X(h[0]), Y(h[1])); S = o['small']
            for i, v in enumerate(np.linspace(a0, a1, 13)): p.line([q(hh, 22.6, v), q(hh, 19.4 if i % 6 == 0 else 20.6, v)], 1.5 if i in (0, 12) else .55, S)
            ital(p, *q(hh, 27.4, a1+3), hi, 3.9, S); ital(p, *q(hh, 27.4, a0-3), lo, 3.9, S); icon(p, ic, hh[0]-28.4, hh[1], 5, S)
        p.box(X(-.0800), Y(-.0340), X(.0860), p.h, (15, 15, 16), .5); [p.box(X(x-.009), 0, X(x+.009), Y(.0440), (20, 62, 42), .5) for x in (-.0476, .0484)]; p.box(X(.0530), 2, X(.0850), Y(-.0345), (52, 47, 44), .42)                                # the grey lamp window: the lamps in it are dark until the game lights them
    s.put('dials', FW, FH, dials, 2.75)
    btn = lambda p, x, y, w, h, t=None, ic=None, z=2.6, col=(31, 32, 35): (p.box(x-.4, y-.4, x+w+.4, y+h+.4, (7, 7, 8), .4, rad=1.2), p.box(x, y, x+w, y+h, col, .45, rad=1), [p.text(x+w/2, y+h/2+(i-(len(t.split())-1)/2)*z*1.05, u, z, LIT, 'narrow') for i, u in enumerate(t.split())] if t else None, icon(p, ic, x+w/2, y+h/2, z*1.9, LIT, .45) if ic else None)
    def climate(p):                                                                          # 216 x 62: keys, fan rocker, blue window, four keys, the ribbed knob
        p.box(0, 0, p.w, p.h, (27, 28, 31), .5)
        for i, (t, ic) in enumerate(((None, 'snow'), ('OUT TEMP', None), ('OFF', None))): btn(p, 10, 8+i*15.6, 15, 14, t, ic, 2.5)
        btn(p, 28, 8, 13, 45.2); icon(p, 'fan', 34.5, 30.6, 5.6, LIT, .5); p.poly([(32.6, 17), (36.4, 17), (34.5, 13.6)], LIT); p.poly([(32.6, 44), (36.4, 44), (34.5, 47.4)], LIT)
        p.box(47, 7, 121, 53, (7, 7, 9), .3, rad=2); p.box(50, 10, 118, 50, (9, 12, 38), .14, rad=1)
        for i, (x, y, ic) in enumerate(((127, 8, 'recirc'), (143, 8, 'front'), (127, 31, 'face'), (143, 31, 'rear'))): btn(p, x, y, 14.6, 21.6, None, ic, 3.)
        p.text(186, 7.4, 'TEMP', 3, LIT, 'narrow'); p.poly([(175, 7.4), (178.6, 5.6), (178.6, 9.2)], (70, 130, 226)); p.poly([(197, 7.4), (193.4, 5.6), (193.4, 9.2)], (226, 60, 50)); p.text(186, 56.6, 'AUTO', 3, LIT, 'narrow')
        for a in range(-140, 141, 20): p.dot(186+np.sin(np.radians(a))*20.4, 32-np.cos(np.radians(a))*20.4, .45, DIMW)
    s.put('climate', 216, 62, climate, 1.9)
    def clock(p):                                                                            # 122 x 34: the long rounded clock
        p.box(0, 0, p.w, p.h, (35, 36, 40), .45); p.box(36, 6.2, 87, 27, (7, 7, 9), .3, rad=3); p.box(38.4, 8.4, 84.6, 24.8, (9, 12, 34), .14, rad=1.6)
        for x, y, t in ((13, 17, 'SET'), (97, 11.6, 'H'), (97, 22.6, 'M')): p.box(x, y-3.4, x+(17 if t == 'SET' else 13), y+3.4, (27, 28, 31), .4, rad=3.3); p.text(x+(8.5 if t == 'SET' else 6.5), y, t, 3, LIT, 'narrow')
    s.put('clock', 122, 34, clock, 1.8)
    s.put('hazard', 24, 24, lambda p: (p.box(0, 0, 24, 24, (24, 24, 27), .4), p.dot(12, 12, 9.6, (31, 32, 35), .4), icon(p, 'hazard', 12, 11.6, 12, (226, 50, 40), 1.)), 2.4)
    return pictures2(s, o, btn)
def pictures2(s, o, btn):
    """Radio, switches, stalks, cloth, grille."""
    keys = [(44+i*15.6, 39.5, 13, 6.5) for i in range(6)]+[(8, 6, 13, 6), (8, 38, 13, 6), (156, 6, 14, 6), (156, 22, 14, 6), (156, 38, 14, 6)]
    def radio(p):                                                                            # 178 x 50: a disc radio of its time, our own drawing; the long window sleeps
        p.box(0, 0, p.w, p.h, (22, 23, 26), .4); p.frame(.7, .7, p.w-.7, p.h-.7, .5, (58, 59, 64), .35); p.box(44, 5, 148, 9.4, (4, 4, 5), .3, rad=1.6); p.line([(44, 10.2), (148, 10.2)], .4, (66, 67, 72)); p.box(44, 14, 148, 34, (7, 8, 12), .1, rad=1); p.dot(27, 26, 10.4, (9, 9, 10), .4)
        for (x, y, w, h), t in zip(keys, ('1', '2', '3', '4', '5', '6', 'SRC', 'EQ', 'OPEN', 'BAND', 'DISP')): btn(p, x, y, w, h, t, z=2.5, col=(44, 45, 49))
    s.put('radio', 178, 50, radio, 2.0); s.keys = keys
    def mir(p):                                                                              # 48 x 46: left/right slider, the four-arrow pad, the folding key
        p.box(0, 0, p.w, p.h, (25, 26, 29), .45, rad=1.5); p.box(12, 4, 36, 10, (12, 12, 13), .4, rad=1); p.box(21, 3.6, 27, 10.4, (56, 57, 62), .4, rad=.8); p.text(7.6, 7, 'L', 3.4, LIT, 'narrow'); p.text(40.4, 7, 'R', 3.4, LIT, 'narrow')
        p.box(5, 15, 29, 42, (33, 34, 38), .42, rad=2.4); [icon(p, k, 17+x, 28.5+y, 4, LIT) for k, x, y in (('up', 0, -8.6), ('down', 0, 8.6), ('left', -7.6, 0), ('right', 7.6, 0))]; btn(p, 33, 15, 11.6, 27); icon(p, 'recirc', 38.8, 22, 6, LIT, .5); p.line([(35, 28.5), (42.6, 28.5)], .5, (10, 10, 11)); p.text(38.8, 35.5, 'OUT', 2.6, LIT, 'narrow')
    s.put('mirror', 48, 46, mir, 2.); s.put('blank', 26, 40, lambda p: (p.box(0, 0, p.w, p.h, (25, 26, 29), .45, rad=1.5), p.box(5, 9, 21, 31, (12, 12, 13), .4, rad=1.6), p.box(6.4, 10.4, 19.6, 20, (36, 37, 41), .4, rad=1), icon(p, 'beam', 13, 15.4, 6, LIT, .5)), 2.)
    s.put('st_wipe', 34, 15, lambda p: (p.box(0, 0, p.w, p.h, (23, 23, 25), .5), icon(p, 'wiper', 7, 7.6, 7, LIT, .7), [p.text(23, y, t, 2.8, LIT, 'narrow') for y, t in ((3.2, 'INT'), (7.5, 'LO'), (11.8, 'HI'))]), 2.2)
    s.put('st_light', 34, 15, lambda p: (p.box(0, 0, p.w, p.h, (23, 23, 25), .5), icon(p, 'beam', 27, 7.5, 8, LIT, .8), p.dot(15, 4.4, 1.8, LIT), p.dot(15, 4.4, .9, (23, 23, 25)), p.text(15, 11, 'OFF', 3, LIT, 'narrow')), 2.2)
    s.put('key', 46, 46, lambda p: (p.box(0, 0, 46, 46, (24, 24, 26), .5), [p.text(23+15*np.sin(np.radians(a)), 23-17*np.cos(np.radians(a)), t, 3.8, DIMW, 'narrow') for a, t in ((-100, 'LOCK'), (-48, 'ACC'), (0, 'ON'), (48, 'START'))]), 1.2)
    rock = lambda ic: lambda p: (p.box(0, 0, p.w, p.h, (18, 19, 21), .38, rad=1.8), p.box(1.2, p.h*.5, p.w-1.2, p.h-1.2, (32, 33, 37), .42, rad=1.2), p.line([(1.6, p.h*.48), (p.w-1.6, p.h*.48)], .6, (104, 106, 112)), icon(p, ic, p.w/2, p.h*.27, 5.4, LIT, .5))
    s.put('window', 18, 24, rock('window'), 2.); s.put('lock', 18, 24, rock('lock'), 2.); s.put('belt', 24, 24, lambda p: (p.box(0, 0, 24, 24, (20, 21, 23), .4, rad=1.5), p.box(4, 4, 20, 20, (33, 34, 38), .4, rad=1.5), icon(p, 'rear', 12, 10.4, 7, LIT, .5), p.box(10, 16.4, 14, 17.4, (255, 128, 30))), 1.8)
    def dots(p):                                                                             # woven cloth: little light stitches in rows, every second row moved by half, on a dark ground
        b, d, l = o['cloth']; p.box(0, 0, p.w, p.h, d, .85); P = 6.
        for j in range(-1, int(p.h/(P/2))+2):
            for x in np.arange(0, p.w+P, P): x0, y0 = x+P/2*(j % 2), j*P/2; p.box(x0-1.12, y0-1.02, x0+1.12, y0+1.02, b, .7, rad=.7); p.box(x0-.62, y0-.72, x0+.62, y0+.02, l, .6, rad=.35)
    s.put('dots', 72, 72, dots, 2.7)
    def mesh(p):                                                                             # the door grille: fine holes
        p.box(0, 0, p.w, p.h, (36, 37, 41), .8)
        for j, y in enumerate(np.arange(1.2, p.h, 2.4)): [p.dot(x, y, .7, (9, 9, 10), .9) for x in np.arange(1.2+(j % 2)*1.35, p.w, 2.7)]
    s.put('mesh', 160, 150, mesh, 1.1)
    s.put('felt', 180, 90, cloth(base=FELT, style='plain', seed=8), 1.2, r=.97); s.put('silver', 40, 40, lambda p: (p.box(0, 0, 40, 40, (172, 174, 178), .34, .55)), .6); return s.pack()

# ---------------------------------------------------------------- 0. the true shell and what one can do with its pieces
CODE = dict(Body_Cabin_p1='a', Body_Cabin_p2='b', Body_Leather='l', Body_CabinCloth='c', Body_CabinMetal='m', Body_CabinDecal='d', Body_CabinRubber='r')
class Shell:
    """The loose pieces of the 1999 car's old inside: 'l1' = the dash, 'DR.c0' = the cloth of the right front door ... (list and pictures: build/cabins27/ronin_cp9a/pieces.py). move = into the sister's body."""
    def __init__(s, c, car, move=None):
        s.c, s.used, src = c, set(), car if car.id == ID else Car(ID); s.P, s.N = {}, {}; f = move or (lambda p: p); s.at = {}; s.kept = {}; c.taken = {}
        for k in src.P:
            b = k.split('__')[-1]
            if k.startswith('src/') or b not in CODE: continue
            l = comps(src.P[k]); pre = k.split('__')[0]+'.' if '__' in k else ''
            for i in np.unique(l): s.P[pre+CODE[b]+str(i)] = f(src.P[k][l == i]); s.N[pre+CODE[b]+str(i)] = src.N[k][l == i]; s.at[pre+CODE[b]+str(i)] = (k, np.where(l == i)[0])
    def get(s, names, where=None):
        names = names.split() if isinstance(names, str) else names; s.used |= set(names); p, n = np.concatenate([s.P[k] for k in names]), np.concatenate([s.N[k] for k in names])
        if where is not None: q = where(p.mean(1), unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]))); p, n = p[q], n[q]
        return p, n
    def stay(s, names, where):
        for k in names.split() if isinstance(names, str) else names:                         # (the body's black backs behind what stays stay too)
            b, i = s.at[k]
            if b in s.c.taken: p = s.P[k]; s.c.taken[b][i if where is None else i[where(p.mean(1), unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])))]] = True
    def keep(s, part, names, col=(255, 255, 255), where=None, sw=None, much=.10, tag='old'):
        """Pieces as they are, with their own shine, in a new material."""
        p, n = s.get(names, where); s.stay(names, where); s.c.raw(part, p, (255, 255, 255) if sw else (0, 0, 0), tag=tag, n=n); l = s.c.L[-1]
        if sw: l['uv'][:] = s.c.sheet.sw(sw)
        else: l['c'] = tone(p.reshape(-1, 3), col, much, .16).reshape(p.shape)
    def paint(s, part, names, pic, x, y, where=None):
        """A picture laid once over the whole piece, seen along x and y."""
        p, n = s.get(names, where); s.c.raw(part, p, (255, 255, 255), tag='old', n=n); q = np.stack([p@A(*x), p@A(*y)], -1); lo, hi = q.reshape(-1, 2).min(0), q.reshape(-1, 2).max(0); u = s.c.sheet.uv[pic]; S = A(*s.c.sheet.size_m[pic]); k = max((hi-lo)/S) if pic == 'felt' else max(1, *((hi-lo)/S)); s.c.L[-1]['uv'] = A(u[0], u[1])+np.clip((q-lo)/(S*k), .003, .997)*A(u[2]-u[0], u[3]-u[1])
    def cloth(s, names, where=None, look='dots', most=.072):
        """The pieces in woven cloth: cut small enough that the pattern can start again in every triangle."""
        p, n = s.get(names, where); s.stay(names, where); s.c.raw('Detail', p, (255, 255, 255), tag='old', n=n); s.c.L[-1].update(weave=(look, most), tol=.0009)
    def frame(s, names, out, up=(0, 1, 0)):
        """The flat front of a piece as a frame (middle, in front) with its width and height."""
        p, _ = s.get(names); g = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); d = unit(A(*out)); w = g[(unit(g)@d) > .8]; z = unit(w.sum(0)) if len(w) else d; x = unit(np.cross(A(*up), z)); y = np.cross(z, x); q = p.reshape(-1, 3); m = [(q@v).min()/2+(q@v).max()/2 for v in (x, y)]+[(q@z).max()]
        return Fr(x*m[0]+y*m[1]+z*m[2], x, y), float(np.ptp(q@x)), float(np.ptp(q@y))

def woven(c):
    """The cloth pieces cut small enough that the pattern can start again in every triangle (after thinning)."""
    for l in c.L:
        if 'weave' not in l: continue
        look, most = l.pop('weave'); p, n = l['p'], l['n']; done = []
        while len(p):
            e = np.linalg.norm(p-np.roll(p, -1, 1), axis=2); big = e.max(1) > most; done.append((p[~big], n[~big])); p, n, e = p[big], n[big], e[big]
            if len(p): k = e.argmax(1); r = np.arange(len(p)); a, b, d = [(p[r, (k+j) % 3], n[r, (k+j) % 3]) for j in range(3)]; m = ((a[0]+b[0])/2, unit(a[1]+b[1])); p = np.concatenate([np.stack([a[0], m[0], d[0]], 1), np.stack([m[0], b[0], d[0]], 1)]); n = np.concatenate([np.stack([a[1], m[1], d[1]], 1), np.stack([m[1], b[1], d[1]], 1)])
        p, n = [np.concatenate([q[i] for q in done]) for i in (0, 1)]; fn = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); up = np.where(np.abs(fn[:, 1:2]) < .72, A(0, 1, 0), A(0, 0, -1)); x = unit(np.cross(up, fn)); y = np.cross(fn, x); st = np.stack([(p*x[:, None]).sum(-1), (p*y[:, None]).sum(-1)], -1); l.update(p=p, n=n, c=np.full(p.shape, 255.), uv=tiled(c, look, st))
def tent(base, top, h, folds=4, rings=10, n=40, wave=.008, seed=6):
    """A leather boot like the kit's, but wide at the foot: it stands like a tent and falls in deep folds."""
    a = np.linspace(0, 2*pi, n, endpoint=False); ctr = base.mean(0); E = Polygon(base).exterior; b = np.array([np.array(E.intersection(LineString([ctr, ctr+A(np.cos(q), np.sin(q))])).coords[0]) for q in a]); T = A(*top[:2])+np.stack([np.cos(a), np.sin(a)], 1)*top[2]; R = []
    for s in np.linspace(0, 1, rings): k = .30*s+.70*s**2.2 if s < 1 else 1.; k = .55*s+.45*s**.7; q = b*(1-k)+T*k; w = np.sin(pi*min(1, s*1.02))*wave; d = unit(q-(ctr*(1-k)+A(*top[:2])*k)); q = q+d*(w*(1.3*np.cos(a*folds)+.9*np.sin(a*3+s*7+seed)*s))[:, None]; R.append(np.c_[q, h*s**1.15+.004*np.sin(a*folds*2+s*9)*np.sin(pi*s)])
    return loft(np.array(R))
# ---------------------------------------------------------------- 1. dash, pod, dials
def small(S, box, not_=()):
    """The loose pieces of the body whose middle lies in a box ((x0, y0, z0), (x1, y1, z1))."""
    lo, hi = A(*box[0]), A(*box[1]); return [k for k, p in S.P.items() if '.' not in k and k not in not_ and k not in ('l1', 'a27', 'a94', 'c0', 'b14') and np.all(((p.reshape(-1, 3).min(0)+p.reshape(-1, 3).max(0))/2 > lo) & ((p.reshape(-1, 3).min(0)+p.reshape(-1, 3).max(0))/2 < hi))]
def dash(c, S, o):
    add = c.add; S.keep('Hard', 'l1', DASH, much=.12); S.keep('Hard', 'a27', POD, much=.06); S.keep('Hard', 'a94', FACE, lambda m, n: (n@DF.z < .97) | (np.abs((m-DF.o)@DF.z) > .004), much=.05); S.keep('Hard', 'a94', (66, 65, 66), lambda m, n: ~((n@DF.z < .97) | (np.abs((m-DF.o)@DF.z) > .004)), much=.14)
    pod = small(S, ((-.17, -.012, -.575), (.112, .112, -.48))); rad_ = small(S, ((-.115, -.140, -.60), (.080, -.040, -.48))); sw = small(S, ((.505, .055, -.62), (.580, .182, -.50)))
    F1, w1, h1 = S.frame('a30', (.105, .20, .97)); F2, w2, h2 = S.frame('a32', (.10, .29, .95)); F3, w3, h3 = S.frame('a82', (.12, .30, .95)); F4, w4, h4 = S.frame('a33', (.105, .16, .98)); print('  panels', *[(f.o.round(4).tolist(), f.z.round(3).tolist(), round(w, 4), round(h, 4)) for f, w, h in ((F1, w1, h1), (F2, w2, h2), (F3, w3, h3), (F4, w4, h4))])
    S.used |= set(pod+rad_+sw); vents = small(S, ((-.70, -.02, -1.0), (.70, .23, -.49)), not_=pod+rad_+sw+["b45", "b44", "b48", "b47", "b50", "b51"]); vents = [k for k in vents if k[0] == "a"]; S.keep('Hard', vents, (17, 17, 19), much=.05); S.keep('Hard', small(S, ((-.46, -.14, -.63), (-.35, -.06, -.57))), (30, 31, 34), much=.05); S.keep('Hard', small(S, ((-.12, -.21, -.56), (.08, -.140, -.48))), (38, 39, 43), much=.05); S.keep('Hard', 'a113', DASH, much=.08)
    # the climate panel with its keys, the ribbed knob; the clock; the hazard button; the little red lamp
    W, H = .216, .062; pan = lambda f, dz, o_, pic, w, h, d=.012, b=.0016: add('Detail', plate(o_, d, b, uvbox=(-w/2, -h/2, w/2, h/2, *c.sheet.uv[pic])), fr=f.at(0, 0, dz), keep=True)
    f = F1.at(0, 0, .0006); pan(f, 0, rect(W, H, .012, 4), 'climate', W, H); cut(c, f, 'climate', W, H, [(10, 8+i*15.6, 15, 14) for i in range(3)]+[(28, 8, 13, 45.2)]+[(127, 8, 14.6, 21.6), (143, 8, 14.6, 21.6), (127, 31, 14.6, 21.6), (143, 31, 14.6, 21.6)])
    c.screen('climate', o['name']+'Climate', *on_pic(f, W, H, 51, 11, 117, 49), glass=False); q = f.at(.186-W/2, H/2-.032, 0); add('Hard', lathe([(.0172, .0002), (.0172, .0040), (.0160, .0052), (.0140, .0052)], 24), (20, 20, 22), q); knob(c, q.at(0, 0, .0040), .0132, .0170, col=(33, 34, 38), n=26)
    f = F2.at(0, 0, .0010); pan(f, 0, rect(.122, .034, .0168, 6), 'clock', .122, .034, .014, .0030); cut(c, f, 'clock', .122, .034, [(13, 13.6, 17, 6.8), (97, 8.2, 13, 6.8), (97, 19.2, 13, 6.8)]); c.screen('seg', o['name']+'Clock', *on_pic(f, .122, .034, 42, 9.5, 81, 23.5), glass=False)
    f = F3.at(0, 0, .0020); add('Detail', plate(circle(.0100, 20), .008, .0012, uvbox=(-.012, -.012, .012, .012, *c.sheet.uv['hazard'])), fr=f, keep=True); add('Hard', lathe([(.0104, -.003), (.0106, .0012), (.0124, .0012), (.0132, -.004)], 22), (24, 24, 27), f)
    f = F2.at(-.0745, -.004, -.0010); add('Detail', lathe([(0, .0030), (.0024, .0026), (.0034, 0), (.0034, -.004)], 10), fr=f, sw='red')
    # the radio, under it an open pocket
    f = F4.at(0, 0, .0046); bw, bh = .1745, .1020; at = -.0005; r1, r2 = rect(.1664, .0470, .002, 1, 0, .0238), rect(.1640, .0400, .004, 2, 0, -.0236); lay(c, 'Hard', rect(bw, bh, .005, 3, 0, 0), f.at(0, at, 0), .0010, .014, .0024, FACE, holes=[(r1, .003, .0008), (r2, .004, .0010)]); add("Hard", recess(inset(r2, -.0004), .024, .003), HOLE, f.at(0, at, -.0034)); g = f.at(0, at+.0238, .0006-o.get('lift', 0)); z = .1660/178; K = [tuple(v*z*1000 for v in q) for q in c.sheet.keys]; pic = lambda *q: on_pic(g.at(0, 0, .0024), .1660, 50*z, *(v*z*1000 for v in q)); din(c, g, 'radio', .1660, 50*z, keys=K, lip=.0024)
    knob(c, g.at((27-89)*z, -.001, .0024), .0094, .0130, col=(64, 65, 70), n=20); c.screen('line', o['name']+'Radio', *pic(47, 16.5, 145, 31.5), glass=False)
    lk = dict(font='RobotoMono', lcd=True); c.look(o['name']+'Clock', bg=(9, 12, 34), fg=(255, 178, 62), dim=(38, 36, 48), acc=(255, 178, 62), **lk); c.look(o['name']+'Climate', bg=(9, 12, 38), fg=(255, 170, 70), dim=(52, 46, 54), acc=(255, 170, 70), **lk); c.look(o['name']+'Radio', bg=(7, 8, 12), fg=(120, 214, 236), dim=(22, 44, 52), acc=(120, 214, 236), **lk)
    # right of the dials: a small sunk switch, below it the switch for the outside mirrors
    fa, wa, ha = S.frame('a119', (-.09, .33, .94)); fb, wb, hb = S.frame('a116', (-.08, .29, .95)); print('  switches', fa.o.round(4), round(wa, 4), round(ha, 4), fb.o.round(4), round(wb, 4), round(hb, 4))
    picture(c, 'blank', fa.at(0, 0, .0004), wa*.93, ha*.95, .004, .010, .0018); picture(c, 'mirror', fb.at(0, 0, .0004), wb*.96, hb*.98, .004, .010, .0018)
    # the ends of the dash are hollow shells: a black end just inside each, seen only through the open door
    e = np.array([(.15, -.90), (.15, -.70), (.10, -.62), (-.02, -.575), (-.18, -.575), (-.27, -.62), (-.36, -.70), (-.40, -.90)])
    for s in (-1, 1):
        q = np.c_[np.full(8, s*.640), e]; t = np.stack([np.repeat(q.mean(0)[None], 8, 0), q, np.roll(q, -1, 0)], 1); n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])
        c.raw('Hard', t if n[0, 0]*s > 0 else t[:, ::-1], (17, 17, 19), 40, 'dash end')
def cut(c, fr, pic, w, h, keys):
    """Real buttons cut out of a picture and set forward."""
    u0, v0, u1, v1 = c.sheet.uv[pic]
    for x, y, a, b in keys: a, b, x, y = a/1000, b/1000, x/1000, y/1000; q = (u0+x/w*(u1-u0), v1-(y+b)/h*(v1-v0), u0+(x+a)/w*(u1-u0), v1-y/h*(v1-v0)); c.add('Detail', shift(key(a, b, .003, .0009, q, r=.0014), x+a/2-w/2, h/2-y-b/2, .0040), fr=fr, keep=True)
def dials(c, S, o):
    """The printed faces 5 mm behind the windows of the grey plate, hubs, needles, lamps."""
    add = c.add; W, H = FW/1000, FH/1000; D = DF.at(0, 0, -.0050); u = c.sheet.uv['dials']; add('Dials', plate(rect(.2800, .1100, .010, 2), .002, 0, uvbox=(-W/2, -H/2, W/2, H/2, *u)), fr=D, keep=True)
    needles = dict(speed=(*KMH[:2], .0385, -124, 0), rpm=(*RPM[:2], .0310, -132, 0), fuel=(*HF, .0195, -119, 0), waterCH=(*HT, .0195, -119, 0))
    for k, (x, y, l, a, _) in needles.items():
        wd = .0013 if l > .03 else .0010; g = np.array([[-wd, -.004, 0], [wd, -.004, 0], [wd*.45, l, 0], [-wd*.45, l, 0]]); bl = (np.r_[g+[0, 0, .0062], g+[0, 0, .0050]], np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])); r = rad(-a); R = np.array([[np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1]])
        add('Needle_'+k, (bl[0]@R+[x, y, 0], bl[1]), fr=D, sw='white' if k == 'waterCH' and not o['gsr'] else 'needlered', keep=True); q = dict(speed=.0100, rpm=.0100).get(k, .0066); add('Hard', shift(lathe([(0, .0110), (q*.86, .0108), (q, .0096), (q, 0)], 22), x, y, 0), (30, 30, 32), D, keep=True)
    L = lambda x, y, z: (W*500+x*1000, H*500-y*1000, z)
    c.lamps(D, W, H, gap=3.8, high=L(.0660, .0265, 7), oil=L(.0700, .0165, 7.5), battery=L(.0715, .0060, 7.5), hand=L(.0715, -.0045, 7.5), engine=L(.0705, -.0150, 7.5), abs=L(.0685, -.0250, 7), left=L(-.0476, .0505-.0010, 4.), right=L(.0484, .0510-.0010, 4.), fuel=L(.0985, -.0400, 4.5))
    add('Hard', lathe([(0, .0200), (.0034, .0198), (.0042, .0184), (.0042, .0040)], 12), (20, 20, 22), D.at(.0400, -.0280)); c.info.update(needles=needles, dial=D, scales=dict(speed=('kmh', '0:-124,180:99.2'), rpm=('redline', '0:-132,9000:130'), fuel=('share', '0:-119,1:-60'), waterCH=('share', '0:-119,1:-60')))

# ---------------------------------------------------------------- 2. tunnel, lever, hand brake, pedals
def console(c, S, o):
    add = c.add; S.keep('Hard', 'b14', LOW, much=.10); S.keep('Leather', 'b26', LEA, much=.08); T = o['thread']
    # the square rocker behind the lever, sunk in the tunnel
    f, w, h = S.frame('b28', (0, 1, 0), (0, 0, -1)); picture(c, 'belt', f.at(0, 0, .0008), w*.92, h*.92, .002, .008, .0016)
    # boot: square base, soft folds, a double seam from every corner; the lever with its sewn pear of leather moves
    p, _ = S.get('l3'); q = p.reshape(-1, 3); y0 = float(np.percentile(q[:, 1], 2)); base = rect(.124, .150, .022, 5); f = Fr.look((0, y0+.0115, -.2960), (0, 1, .12), (0, 0, -1)); print('  boot', q.min(0).round(3), q.max(0).round(3)); n = 40; h = .098; top = (0, .004, .0170)
    add('Leather', loft([ring3(inset(base, -.0050), -.004), ring3(inset(base, -.0050), .0040), ring3(inset(base, -.0020), .0062), ring3(inset(base, .0030), .0050)]), (28, 28, 31), f); bo = tent(base, top, h); add('Leather', bo, (32, 32, 35), f, 75); Q = bo[0][:n*10].reshape(10, n, 3)
    for a in (45, 135, 225, 315):                                                            # (the thread follows the skin itself)
        i = int(round(a/360*n)) % n
        for d in (-.28, .28):
            j = (i+(1 if d > 0 else -1)) % n; P = [Q[r, i]*(1-abs(d))+Q[r, j]*abs(d) for r in range(1, 10)]; m = Q.mean(1); P = [v+unit(v-m[r+1])*.0010+A(0, 0, .0006) for r, v in enumerate(P)]; line(c, f(np.array(P)), .0007, T, 'Leather')
    K = Fr(f(A(*top[:2], h)), f.x, f.y).turn('x', -4); g = 'GearLever'; add(g, lathe([(.0172, .0100), (.0178, .0040), (.0186, -.0040), (.0172, -.0100)], 24), (25, 25, 28), K)
    pr = A((0, .1020), (.0100, .1015), (.0172, .0985), (.0222, .0925), (.0246, .0840), (.0248, .0750), (.0228, .0630), (.0196, .0500), (.0170, .0370), (.0156, .0230), (.0152, .0080)); add(g, lathe(pr, 28), (30, 30, 33), K, 60)
    for a in (90, 210, 330):
        for d in (-3.2, 3.2): b = rad(a+d); R = pr[1:]+[.0006, .0002]; line(c, K(np.stack([R[:, 0]*np.cos(b), R[:, 0]*np.sin(b), R[:, 1]], 1)), .00055, T, g, K.x*np.sin(b)-K.y*np.cos(b))
    c.info.setdefault('moves', {}).update(Lever=dict(part=g, at=f([0, 0, 0]).round(4).tolist(), axis=[1, 0, 0]))
def brake(c, S):
    """The black hand brake beside the driver, its soft grip thicker towards the end, a silver button."""
    p, _ = S.get('b35'); q = p.reshape(-1, 3); lo, hi = q.min(0), q.max(0); a = A(.0660, lo[1]+.012, hi[2]-.030); b = A(.0660, -.1180, -.1500); d = unit(b-a); L = np.linalg.norm(b-a); f = Fr.look(a, d, (0, 1, 0)); print('  brake', lo.round(3), hi.round(3)); n = 16; e = np.linspace(0, 2*pi, n, endpoint=False); ring = lambda t, r, k=1.22: f(np.c_[np.cos(e)*r, np.sin(e)*r*k, np.full(n, t*L)]); h = 'Handbrake'
    c.add(h, loft([ring(t, r) for t, r in ((-.10, .0100), (.10, .0105), (.30, .0112), (.36, .0128), (.44, .0140), (.55, .0142), (.66, .0140), (.78, .0144), (.88, .0154), (.930, .0150), (.945, .0125))], cap1=True), (29, 29, 32), None, 60)
    c.add(h, loft([ring(t, r, 1) for t, r in ((.94, .0092), (.985, .0092), (1., .0076))], cap1=True), (138, 140, 145), None, 40); [c.add(h, loft([ring(t, r) for t, r in ((x-.006, .0146), (x, .0128), (x+.006, .0146))]), (14, 14, 15)) for x in (.40,)]
    c.info.setdefault('moves', {}).update(Handbrake=dict(part=h, at=a.round(4).tolist(), axis=[1, 0, 0], deg=20))
def feet(c, S):
    """Light metal pads with punched holes, rubber rings in them, a foot rest of the same kind, grey mats with a sewn edge."""
    def pad(part, name, up, w, h, holes, arm=True, turn=0):
        p, _ = S.get(name); q = p.reshape(-1, 3); m = (q.min(0)+q.max(0))/2; f = Fr.look((m[0], m[1], q[:, 2].max()-.018), (0, np.sin(rad(up)), np.cos(rad(up)))).turn('z', turn); det = part == 'Detail'; ho = [circle(.0052, 7, x*w, y*h) for x, y in holes]
        c.add(part, plate(poly([(-w/2, -h/2), (w/2, -h/2), (w*.46, h/2), (-w*.46, h/2)], .009, 3), .005, .0014, holes=[(k, .004, .0006) for k in ho]), (166, 168, 172), f, 50, **(dict(sw='satin') if det else {})); c.add(part, plate(rect(w*.92, h*.94, .006, 2), .003, .0004), (15, 15, 16), f.at(0, 0, -.0058), **(dict(sw='black') if det else {}))
        if arm: b = f([0, h*.1, -.010]); t = A(m[0], -.215, -.835); c.add(part, tube([b, (b+t)/2+A(0, .010, -.026), t], np.array([[.005, .010]]*3), 6, (0, 0, 1)), (34, 34, 36))
    six = [(x, y) for x in (-.27, .27) for y in (-.30, 0, .30)]+[(0, -.15), (0, .15)]
    pad('Pedal_Clutch', 'm9', 30, .070, .070, six); pad('Pedal_Brake', 'm17', 30, .074, .068, six); pad('Pedal_Gas', 'm21', 34, .050, .130, [(x, y) for y in (-.38, -.13, .13, .38) for x in (-.22, .22)]+[(0, y) for y in (-.26, 0, .26)]); pad('Detail', 'm6', 30, .068, .190, [(x, y) for y in (-.38, -.19, 0, .19, .38) for x in (-.25, .25)], False)
    S.used |= {'m8', 'm19', 'm22'}
def mats(c, S):
    for x in (-1, 1): c.add('Carpet', bar(.166, .190, .036, faces='FLRD'), CARPET, Fr.look((x*.600, -.4185, -.7330), (0, 1, 0), (0, 0, -1)))          # over the painted step in front of the wheel house
    p, n = S.get('c0'); T = Tree(p); T.n = None
    for x, z0, z1, w in ((-.310, -.80, -.20, .36), (.330, -.64, -.20, .37), (-.33, .30, .56, .40), (.33, .30, .56, .40)):
        zz = np.linspace(z0, z1, 5); t, _ = T.hit(np.array([[x, .0, z] for z in zz]), np.tile([0., -1., 0.], (5, 1)), 2.); y = 0-t; k = np.polyfit(zz, y, 1); m = (z0+z1)/2; f = Fr.look((x, np.polyval(k, m)+.0100, m), (0, 1, -k[0]), (0, 0, -1)); g = plate(rect(w, z1-z0, .045, 4), .008, .003, xs=np.arange(-.18, .19, .06), ys=np.arange(-.24, .25, .08), seg=1); c.add('Carpet', g, tone(g[0], (60, 60, 64), .10, .05, 5), f); o = rect(w, z1-z0, .045, 5); c.add('Hard', tube(np.c_[inset(o, .004), np.full(len(o), .0014)], .0042, 5, (0, 0, 1), closed=True), (20, 20, 23), f)

# ---------------------------------------------------------------- 3. the wheel: thick leather rim with thumb swellings, a shield of grained plastic, the silver ring with six bolts round a plain black middle
TILT = 26; R_, G_ = .1870, .0158; DOME = lambda x, y: -.0225+.0125*np.sqrt(np.clip(1-(np.asarray(x)/.135)**2-((np.asarray(y)+.010)/.150)**2, .02, 1))
def wheel(c, S, o, at):
    WH = Fr.look(at, (0, np.sin(rad(TILT)), np.cos(rad(TILT)))); add = lambda g, col, fr=WH, cr=42, **k: c.add('Wheel', g, col, fr, cr, **k); LE = (35, 35, 38); X = lambda s: s if s > 0 else s
    a = np.linspace(0, 2*pi, 61); t = np.linspace(0, 2*pi, 15); bu = sum(np.exp(-(((a-rad(q)+pi) % (2*pi)-pi)/rad(11))**2) for q in (41, 139)); k = G_*(1+.16*bu-.02*np.cos(a))[:, None]; r = R_-G_+k*np.cos(t)*.95-.0012*(np.cos(t) < -.99); P = np.stack([r*np.cos(a)[:, None], r*np.sin(a)[:, None], k*np.sin(t)*1.08], -1); P[-1] = P[0]; P[:, -1] = P[:, 0]; q = np.arange(60*0, 0)
    g = grid(P[:-1, :-1], cu=True, cv=True); V = g[0]; an = np.degrees(np.arctan2(V[:, 1], V[:, 0])); wear = sum(np.exp(-((an-x)/20)**2) for x in (30, 150))*np.clip(.3+V[:, 2]/G_*.7, 0, 1); add(g, A(*LE)*(1+.42*wear[:, None]), cr=60)
    N = 112
    for i in range(N):                                                                       # the thread along the inner side of the rim, small and close
        q = 2*pi*(i+.5)/N; h = G_*(1+.16*sum(np.exp(-(((q-rad(x)+pi) % (2*pi)-pi)/rad(11))**2) for x in (41, 139))-.02*np.cos(q)); w = rad(46); ri = R_-G_-h*np.cos(w)*.95; d = np.cos(q)*WH.x+np.sin(q)*WH.y; e = -np.sin(q)*WH.x+np.cos(q)*WH.y; out = unit(-d*np.cos(w)+WH.z*np.sin(w)); up = np.cross(out, e); add(bar(.0052, .0011, .0006, faces='F'), o['wheelthread'], Fr(WH([ri*np.cos(q), ri*np.sin(q), h*np.sin(w)*1.08])+out*(.0025+o.get('lift', 0)), e*.90+up*(.42 if i % 2 else -.42), np.cross(out, e*.90+up*(.42 if i % 2 else -.42))))
    # the shield
    h = A((.0265, -.1080), (.0310, -.0850), (.0450, -.0560), (.0700, -.0290), (.1010, -.0040), (.1060, .0060), (.1060, .0540), (.1000, .0585), (.0550, .0650)); O = poly(np.r_[h, [[0, .0668]], h[::-1]*[-1, 1]], [.002, .03, .05, .05, .014, .006, .003, .010, .06, .1, .06, .010, .003, .006, .014, .05, .05, .03, .002], 4)
    add(plate(O, .030, .0036, seg=3, xs=np.linspace(-.09, .09, 9), ys=np.linspace(-.09, .054, 8), bend=DOME), (45, 46, 50), cr=62)
    # leather arms: from under the shield out into the rim
    sq = lambda x, p: np.sign(x)*abs(x)**p; e = np.linspace(0, 2*pi, 18, endpoint=False); ce, se = np.cos(e), np.sin(e)
    for ang, rows in ((0, ((.0990, .0500, .0100, -.0225, .0290), (.1035, .0540, .0115, -.0215, .0285), (.1180, .0530, .0125, -.0170, .0270), (.1330, .0590, .0135, -.0110, .0240), (.1450, .0800, .0145, -.0055, .0190), (.1530, .1100, .0145, -.0020, .0140), (.1620, .1420, .0110, 0, .0100))), (180, None), (270, ((.1040, .0510, .0100, -.0240, 0), (.1090, .0550, .0115, -.0225, 0), (.1230, .0560, .0125, -.0170, 0), (.1370, .0650, .0135, -.0100, 0), (.1480, .0900, .0145, -.0050, 0), (.1560, .1240, .0140, -.0015, 0), (.1630, .1500, .0110, 0, 0)))):
        rows = rows or keep_; keep_ = rows; q = rad(ang); d, v = A(np.cos(q), np.sin(q)), A(-np.sin(q), np.cos(q))*(1 if ang != 180 else -1); f = (lambda g: g) if np.linalg.det(np.c_[d, v]) > 0 else flip; rg = []
        for r1, w, th, z, dy in rows: s_ = dy+sq(ce, .6)*w/2; bow = smooth(.125, .160, r1)*s_**2/(2*.165); rg.append(np.c_[(r1-bow)[:, None]*d+s_[:, None]*v, z+sq(se, .75)*th])
        add(f(flip(grid(np.array(rg), cv=True))), LE, cr=60)
        if ang != 270:                                                                       # the horn field: a flat patch with small raised dots
            x0 = .1200; B = WH.at(0, 0, 0); s = 1 if ang == 0 else -1
            for i, (x, y) in enumerate([(x, y) for x in (-.0085, 0, .0085) for y in (-.0135, -.0045, .0045, .0135)]): add(lathe([(0, .0010), (.0013, .0008), (.0021, -.0010)], 6), (50, 50, 54), WH.at(s*(x0+x), .0268+y+x*-.1, -.0170+.0126+x*.42).turn('y', -s*22))
    # the ring, its bolts, the plain middle with a pressed edge
    z0 = float(DOME(0, .0)); add(lathe([(.0232, z0+.0012), (.0238, z0+.0040), (.0250, z0+.0048), (.0412, z0+.0044), (.0432, z0+.0030), (.0440, z0-.0010)], 44), (176, 178, 182), cr=40); add(lathe([(0, z0+.0044), (.0165, z0+.0040), (.0172, z0+.0028), (.0182, z0+.0040), (.0214, z0+.0032), (.0230, z0+.0006)], 36), (22, 22, 24), cr=40)
    for i in range(6): b = rad(30+60*i); f = WH.at(.0332*np.cos(b), .0332*np.sin(b), z0+.0046); add(lathe([(.0021, .0016), (.0036, .0016), (.0042, .0004), (.0042, -.001)], 10), (20, 20, 22), f, 30); add(disc(circle(.0021, 6), .0006), HOLE, f)
    add(lathe([(.036, -.046), (.046, -.062), (.048, -.088)], 20), (22, 22, 24))
    # behind it: the old cover, two stalks (parts of their own), the key
    S.keep('Hard', 'b45', (40, 41, 45), much=.06)
    for s, part, pic, L in ((1, 'StalkTurn', 'st_light', .206), (-1, 'StalkWipe', 'st_wipe', .204)):
        a, b = A(s*.0480, .0060, -.1040), A(s*L, .0240, -.1060); n = np.linalg.norm(b-a); d = (b-a)/n; w = n-.052; Xs = (0, .030, w-.014, w-.004, w+.004, n-.008, n-.006, n); k = A((.0095, .0090), (.0085, .0075), (.0080, .0068), (.0090, .0078), (.0128, .0100), (.0134, .0106), (.0122, .0098), (.0104, .0080)); f = Fr.look(WH(a), WH.x*d[0]+WH.y*d[1]+WH.z*d[2], WH.y); e = np.linspace(0, 2*pi, 14, endpoint=False)
        c.add(part, loft([f(np.c_[sq(np.cos(e), .85)*kz, sq(np.sin(e), .85)*ky, np.full(14, x)]) for x, (ky, kz) in zip(Xs, k)], cap1=True), (25, 25, 28), None, 45); m = WH(a+d*(n-.0290)+A(0, 0, .0132)); c.add('Detail', plate(rect(.0360, .0150, .003, 2), .0015, .0003, uvbox=(-.018, -.0075, .018, .0075, *c.sheet.uv[pic])), fr=Fr(m, (WH.x*d[0]+WH.y*d[1]+WH.z*d[2])*s, WH.y), keep=True, tag='stalk'); c.info.setdefault('moves', {})[part] = dict(part=part, at=WH(a).round(4).tolist(), axis=WH.z.round(4).tolist())
    p, _ = S.get('b47'); q = p.reshape(-1, 3); m = (q.min(0)+q.max(0))/2; ignition(c, Fr.look(m+A(.004, 0, -.004), (.50, .10, 1)), R=.0165, pic='key'); S.used |= {'m16', 'm15', 'b50'}; c.info.update(wheel=WH.o.tolist(), tilt=TILT)

# ---------------------------------------------------------------- 4. seats, bench, belts
def seats(c, S, o):
    """GSR: dark suede in the middle and on the head, woven cloth on the sides and in the panel under the belt openings. Champion: the other way round, a red middle between dark sides."""
    mid, side, pan = ('b4 b6', 'b36 b40'), ('c4', 'c9'), ('c7', 'c10')
    for i in (0, 1):
        plain = lambda k, w=None: S.keep('Suede', k, SUE, w, much=.10)
        if o['gsr']: plain(mid[i]); S.cloth(side[i]); S.cloth(pan[i])
        else: S.cloth(mid[i]); plain(side[i]); plain(pan[i])
    S.keep('Hard', 'l2 l4', (24, 24, 27), much=.04); S.keep('Hard', 'b5 b38', (26, 26, 29), much=.05); rest = [k for k in ('b17', 'b37') if k in S.P]
    for k in rest: S.keep('Hard', k, (20, 20, 22))
_k = rad(20.5); KB = Fr(A(0, -.2300, .9300), (-1, 0, 0), (0, np.cos(_k), np.sin(_k))); KC = Fr(A(0, -.2420, .9300), (1, 0, 0), (0, np.sin(rad(8)), -np.cos(rad(8))))
def backz(x, y):
    """How far the bench's back stands out at x (from the middle), y (up along it)."""
    a = np.abs(x); t = np.clip((a-.3230)/.1760, -1, 1); up = np.sqrt(np.clip(1-t**4, 0, 1)); lid = smooth(.0790, .0735, a)*smooth(.1005, .1060, y)*smooth(.5245, .5190, y)
    z = .008*up*smooth(0, .06, y)+.016*up*smooth(.500, .580, y)+.024*smooth(.146, .110, a)-.0100*smooth(.0790, .0750, a)*smooth(.094, .100, y)*smooth(.531, .525, y)+.0085*lid-.007*np.exp(-((a-.1470)/.003)**2)-.007*np.exp(-((a-.4990)/.003)**2)
    return z+.088*smooth(.505, .610, a)*(1-smooth(.10, .60, y))-.010*smooth(.62, .655, a)
def bench(c, S, o):
    """Two places in woven cloth with round suede heads, a plain suede middle with the arm rest's lid, suede ends."""
    XB = A(0, .040, .070, .0745, .0790, .0835, .110, .1430, .1470, .1510, .165, .205, .250, .300, .350, .400, .445, .475, .492, .4990, .506, .530, .560, .595, .625, .645, .655); H = np.where((XB > .149) & (XB < .497), .628+.085*np.clip(1-np.abs((XB-.323)/.176)**2.6, 0, 1)**(1/2.6), np.where(XB < .149, .648, .642-.050*smooth(.50, .655, XB)))
    ys = A(0, .030, .070, .1005, .1060, .160, .215, .270, .325, .3790, .3802, .3826, .3838, .435, .4850, .5190, .5245); rows = [(np.full(len(XB), y), backz(XB, y)-(.0032 if y in (.3802, .3826) else 0)*((XB > .150) & (XB < .497))) for y in ys]; q = ys[-1]
    for h, d in ((q+(H-q)*.20, 0), (q+(H-q)*.45, 0), (q+(H-q)*.72, .001), (H-.0200, .004), (H-.0060, .013), (H, .030), (H-.0060, .064), (H-.034, .100)): rows.append((h, backz(XB, np.minimum(h, .60))-d))
    full_ = lambda x, y, z: np.stack([np.r_[x[::-1], -x[1:]], np.r_[y[::-1], y[1:]], np.r_[z[::-1], z[1:]]], 1); P = np.array([full_(XB, y, z) for y, z in rows]); n, m = len(rows)-1, len(XB)-1; mat = np.full((n, 2*m), 'S'); xm = (XB[1:]+XB[:-1])/2; looks = dict(S=('Suede', SUE), W=('Detail', 'dots'), t=('Suede', o['thread']), k=('Suede', (20, 22, 28)))
    for i in range(n):
        half = ['W' if .148 < x < .498 and i < 14 else 'k' if .0744 < x < .0836 and 3 <= i < 16 or x < .0836 and i in (3, 15) else 'S' for x in xm]; half = ['t' if i == 10 and k == 'W' else k for k in half]; mat[i] = half[::-1]+half
    quilt(c, P, mat, looks, KB, 58, P[..., :2])
    XC = A(0, .050, .100, .1430, .1470, .1510, .200, .250, .300, .350, .400, .450, .4950, .4990, .5030, .540, .575, .600); ys = A(-.016, .045, .090, .135, .180, .215, .2162, .2186, .2198, .265, .310, .355, .390, .412, .426, .434, .438); dz = A(0, .002, .003, .003, .002, .001, 0, 0, 0, 0, -.001, -.004, -.010, -.020, -.036, -.062, -.220); m, n = len(XC)-1, len(ys)-1
    zc = lambda x, i: .008+dz[i]+(.008*np.sqrt(np.clip(1-np.abs((x-.323)/.176)**4, 0, 1))+.016*(1-(x/.146)**2)*(x < .1465)-.007*np.exp(-((x-.1470)/.003)**2)-.007*np.exp(-((x-.4990)/.003)**2)+.020*smooth(.503, .570, x)*(1-ys[i]/.5)-.030*smooth(.575, .60, x)-(.0032 if i in (6, 7) else 0)*((x > .15) & (x < .497)))*min(1, (1-ys[i]/.438)*6+.15)
    P = np.array([full_(XC, np.full(m+1, ys[i]), zc(XC, i)) for i in range(n+1)]); mat = np.full((n, 2*m), 'S'); xm = (XC[1:]+XC[:-1])/2
    for i in range(n): half = ['t' if i == 6 and .148 < x < .498 else 'W' if .148 < x < .498 and i < 14 else 'S' for x in xm]; mat[i] = half[::-1]+half
    quilt(c, P, mat, looks, KC, 58, P[..., :2])
    for x, tw in ((-.120, 14), (.092, -10), (.136, 14)): g = Fr.look(KC([x, .040, .0360]), KC.y*.75+KC.z*.75, KC.z).turn('z', tw); c.add('Hard', shift(rbox(.0300, .0190, .0680, .0045), 0, 0, -.0200), (17, 17, 19), g); c.add('Detail', key(.0200, .0120, .0030, .0010), fr=g.at(0, 0, .0178), sw='red')
def rest(c, S):
    """Floor, pillars, roof, rear shelf, belts, seals: out of the true shell, in new materials."""
    ax = lambda m: np.abs(m[:, 0]); y, z = (lambda m: m[:, 1]), (lambda m: m[:, 2]); benchp = lambda m, n: (z(m) > .46) & (ax(m) < .668) & (y(m) > -.415) & (y(m) < .43) & ~((y(m) > .27) & (ax(m) > .51) & (z(m) > 1.13)) & ~((n[:, 1] > .9) & (z(m) > 1.29)) & ~((z(m) > 1.17) & (y(m) > .425)); up = lambda m, n: ~((z(m) > 1.05) & (y(m) < .345)) & ((y(m) > .27) | (z(m) < -.35) & (y(m) > .13)) & ~benchp(m, n) & ~shelf(m, n); shelf = lambda m, n: (z(m) > 1.05) & (y(m) > .20) & (y(m) < .46) & (ax(m) < .655) & ~benchp(m, n)
    S.keep('Hard', 'c0', LINER, up, much=.05); S.keep('Suede', 'c0', (38, 39, 44), shelf); S.keep('Carpet', 'c0', CARPET, lambda m, n: ~up(m, n) & ~shelf(m, n) & ~benchp(m, n) & (y(m) < -.18), much=.2); S.keep('Hard', 'c0', LOW, lambda m, n: ~up(m, n) & ~shelf(m, n) & ~benchp(m, n) & (y(m) >= -.18)); S.keep('Carpet', 'c1', CARPET, much=.2)
    for x in (-1, 1): c.add('Hard', plate(rect(.080, .100, .004, 1), .004, .0006), LOW, Fr.look((x*.6440, .1750, .2460), (-x*.94, -.33, 0)))          # the door post behind the belt: the old one had a hole there
    S.keep('Hard', 'l0 l5', LOW, much=.08); S.keep('Hard', 'c5 c11 c6 c8', LINER, much=.03); S.keep('Hard', 'b8 b9 b52 b53 b10 b13 b43 b51', (128, 126, 122), much=.03); S.keep('Hard', 'b25 b24 b32', (120, 118, 114), much=.02); S.keep('Hard', 'b11 b46 m3 m10', (22, 22, 24)); S.keep('Hard', 'r0 r3', (18, 18, 20))
    S.keep('Hard', 'c2 c13 c3 c12 DR2.c1 DR2.c3 DR2.c4 '+' '.join(DL2_BELT), BELT, much=.12); S.keep('Hard', 'b2 b3 b56 b57', (118, 117, 114), much=.03); S.keep('Hard', 'b0 b58 b1 b55 DR2.b0 DR2.b1 '+' '.join(DL2_TONGUE), (22, 22, 24)); S.keep('Detail', 'm0 m1 m20 m23', sw='satin'); S.keep('Hard', 'DR.l0 DR.l1 DR.l4 DR.l5 DR.a0 DL.l1 DL.l3', DASH); S.keep('Hard', 'b27 b30 b31 b29 r2', (22, 22, 24)); S.keep('Hard', 'a121', (24, 24, 26))

# ---------------------------------------------------------------- 5. doors, roof, all together
NAMES = dict(DR=dict(card='l2', felt='c0', grille='m0', strip='l3', bezel='b5', lever='b7', knob='b6', frame='r0', drop='d0 d1 b0 b1 b2 b3 b4'), DL=dict(card='l0', felt='c0', grille='m0', strip='l2', bezel='b0', lever='b1', knob='b2', frame='r0', drop=''),
             DR2=dict(card='l0', felt='c2', strip='l2', pull='l1', bezel='l3', lever='b3', knob='b2', frame='c0 r0', drop=''), DL2=dict(card='l0', felt='c3', strip='l2', pull='l3', bezel='l1', lever='b1', knob='b0', frame='c0 r0', drop=''))
def doors(c, S, o):
    for D, N in NAMES.items():
        part = dict(DR='Door_R', DL='Door_L', DR2='Door_R2', DL2='Door_L2')[D]; g = lambda k: ' '.join(D+'.'+q for q in N[k].split()); s = 1 if 'R' in D else -1; front_ = '2' not in D; H = part+'.Hard'
        S.keep(H, g('card'), CARD, much=.09); S.keep(H, g('bezel'), (26, 26, 29), much=.03); S.keep(H, g('frame'), (24, 24, 26), much=.03); S.keep(H, g('strip'), (30, 31, 34), much=.04); S.used |= set(g('drop').split())
        if front_:
            S.paint(part+'.Detail', g('felt'), 'felt', (0, 0, 1), (0, 1, 0)); S.paint(part+'.Detail', g('grille'), 'mesh', (0, 0, 1), (0, 1, 0)); S.keep(part+'.Detail', g('lever'), sw='gloss'); S.keep(part+'.Detail', g('knob'), sw='key')
            up = unit(A(-s*.127, .989, .076)); fr = lambda x, y, z: Fr((s*x, y, z), unit(np.cross(A(0, 0, -1)-up*(-up[2]), up)), A(0, 0, -1)-up*(-up[2]))
            for x, y, z, pic, w, h in (((.6608, -.0375, -.3180, 'window', .0175, .031), (.6835, -.0350, -.3170, 'window', .0175, .031), (.6630, -.0325, -.3775, 'window', .0175, .031), (.6850, -.0305, -.3765, 'window', .0175, .031), (.6625, -.0300, -.4290, 'lock', .0150, .021)) if s > 0 else ((.6720, -.0330, -.3500, 'window', .0185, .032),)):
                c.add(part+'.Detail', plate(rect(w, h, .002, 2), .008, .0014, uvbox=(-w/2, -h/2, w/2, h/2, *c.sheet.uv[pic]), ys=(0,), bend=lambda a, b, h=h: .10*np.abs(b)), fr=fr(x, y, z).at(0, 0, .0020), keep=True)
        else:
            S.keep(H, g('felt'), FELT, much=.10); S.keep(H, g('lever'), (15, 15, 16)); S.keep(H, g('knob'), (60, 61, 64)); S.keep(H, g('pull'), (20, 20, 22))
def roof(c, S, car, at):
    p, _ = S.get('b12'); q = p.reshape(-1, 3); m = (q.min(0)+q.max(0))/2; mirror_in(c, Fr.look((-.0245, m[1], q[:, 2].max()-.004), at), w=.246, h=.062, d=.030, part='Detail')
def bands(c, car):
    g = car.P['SeeThrough_Window']; l = comps(g); big = sorted(np.unique(l), key=lambda i: -np.linalg.norm(np.cross(g[l == i][:, 1]-g[l == i][:, 0], g[l == i][:, 2]-g[l == i][:, 0]), axis=1).sum())[:2]; [c.glass_band(g[l == i], step=.13) for i in big]
def posts(c, car, keys, low=-.44, lock=(), ring=0):
    """The body's own painted door posts (hinge side, lock side) in one even black skin: the kit would blacken them in shreds, only where a head sees them."""
    J = Tree(np.concatenate([car.P[k] for k in car.P if ('JambCover' in k and not (ring and '__' in k) or k in list(keys)+list(lock)) and not k.startswith('src/')]))
    Dc = Tree(np.concatenate([car.P[k] for k in ('DR__Body_JambCover', 'DL__Body_JambCover')])) if ring else None
    from peek import _cast
    def under(p, n):                                                                         # already behind the body's own black sheet, or the back layer of a double one
        two = np.ones(len(J.i), bool); r = np.zeros(len(p), int)
        for w in ((1/3, 1/3, 1/3), (.7, .15, .15), (.15, .7, .15), (.15, .15, .7)): r += _cast(np.einsum('j,njk->nk', A(*w), p)+n*.0003, n, .012, J.B, J.K, J.S, two, False)[1] >= 0
        return r >= 4
    for k in list(keys)+list(lock):
        p = car.P[k]; m = p.mean(1); a = np.abs(m[:, 0]); f = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); q = (a > .60) & (m[:, 1] > low) & (m[:, 1] < .24) & ((k not in lock) | (m[:, 2] > 0) & ((a < .80) | (f[:, 0]*np.sign(m[:, 0]) < .5))) & ~((f[:, 1] > .6) & (m[:, 1] < -.30)) & ((m[:, 2] < -.57) & (m[:, 2] > -.93) & (m[:, 1] < .205) & (f[:, 2]*.6-f[:, 0]*np.sign(m[:, 0]) > -.3) | (m[:, 2] > .085) & (m[:, 2] < .53) & (f[:, 2] < .3))
        if ring and k in keys: l = comps(p); n = np.bincount(l)[l]; q = (n < ring) & (a > .59) & (a < .86) & (m[:, 1] < np.where(m[:, 2] < 0, np.where(f[:, 1] > .8, .165, .150), .215)) & (m[:, 1] > np.where(m[:, 2] < 0, -.420, -.355)) & (m[:, 2] > -.95) & (m[:, 2] < .40)      # a door frame that is a loose piece of its own: all of it
        if ring and k in lock: w = np.abs(p[..., 0]); q = (w.min(1) > .640) & (w.max(1) < .850) & (p[..., 1].min(1) > -.425) & (p[..., 1].max(1) < .235) & (p[..., 2].min(1) > -.95) & (p[..., 2].max(1) < .40) & (f[:, 0]*np.sign(m[:, 0]) < .7)      # and the big faces round it
        p, f = p[q], f[q]; q = ~under(p, f); p, f = p[q], f[q]
        _, ix = np.unique(np.round(p.reshape(-1, 3)/2e-4).astype(np.int64), axis=0, return_inverse=True); ix = ix.ravel(); g = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); ok = np.linalg.norm(g, axis=1) > 1e-8; v = np.zeros((ix.max()+1, 3)); np.add.at(v, ix, np.repeat(g, 3, 0)); v = unit(v); w = np.ones(len(v)); np.minimum.at(w, ix, (v[ix]*np.repeat(f, 3, 0)).sum(1)); v = (v*.0042/np.maximum(w, .5)[:, None])[ix].reshape(p.shape); print('  posts', k, ok.sum())
        l = comps(p[ok])*8+np.abs(f[ok]).argmax(1)*2+(np.take_along_axis(f[ok], np.abs(f[ok]).argmax(1)[:, None], 1)[:, 0] > 0)
        if ring: g = _cast((p.mean(1)+f*.0015)[ok], f[ok], .0055, Dc.B, Dc.K, Dc.S, np.ones(len(Dc.i), bool), False)[1] >= 0; far = {i for i in np.unique(l[g])}      # the shut door's own black sheet hangs just there: a little further out
        else: far = ()
        [c.raw('Hard', (p+v*(1.95 if i in far else 1))[ok][l == i], (17, 17, 19), 40, 'post') for i in np.unique(l)]
def piping(c, o):
    """The woven welt behind the front roll of each cushion: it lies on the cushion, so it is felt for from above."""
    from peek import _cast
    T = np.concatenate([l['p'] for l in c.L if l['part'] in ('Suede', 'Detail') and l['tag'] == 'old']); t = Tree(T); two = np.ones(len(T), bool); d = np.tile(A(0., -1., 0.), (15, 1))
    for x0 in (-.335, .335):
        x = np.linspace(-.128, .128, 15); O_ = np.stack([x0+x, np.full(15, .10), PIPE-.030*(np.abs(x)/.128)**4], -1); h = _cast(O_, d, 1., t.B, t.K, t.S, two, False)[0]; q = O_+d*h[:, None]; print('  piping', q[[0, 7, 14]].round(3).tolist()); line(c, q[h < .9]+A(0, .0004, 0), .0024, o['cloth'][0], 'Suede')
def shifted(c, f):
    """The finished inside, moved into the sister's body."""
    for l in c.L: l['p'] = f(l['p'])
    seen = set()
    for q in [s.get('fr') for s in c.screens]+[c.warn['fr'], c.glass['fr'], c.info['dial']]:
        if id(q) not in seen: seen.add(id(q)); q.o = f(q.o)
    c.info['wheel'] = f(A(*c.info['wheel'])).tolist()
    for m in c.info['moves'].values(): m['at'] = f(A(*m['at'])).round(4).tolist()
def make(car, side, o, move=None, wheel_at=(.3400, .1270, -.3550), eye=(.343, .405, .055)):
    s = Sheet(); pictures(s, o); c = Cabin(o['id'], side, s); S = Shell(c, car)
    dash(c, S, o); dials(c, S, o); console(c, S, o); brake(c, S); feet(c, S); mats(c, S); wheel(c, S, o, wheel_at); seats(c, S, o); bench(c, S, o); rest(c, S); doors(c, S, o); roof(c, S, car, (.30, -.06, 1))
    piping(c, o)
    if move: shifted(c, move); wheel_at, eye = move(A(*wheel_at)), move(A(*eye))
    for l in c.L:
        if 'fits' in o and l['part'].startswith('Door_'): l['p'] = o['fits'](l['p'], l['part'])
    bands(c, car); posts(c, car, o['posts'], *o.get('posts2', ()))
    left = sorted((k for k in S.P if k not in S.used), key=lambda k: -len(S.P[k])); print('  old pieces left out:', ' '.join('%s(%d)' % (k, len(S.P[k])) for k in left if len(S.P[k]) > 5))
    for l in c.L:                                                                            # fewer triangles where nobody sees the difference, the old shell too
        l['was'] = l['tag']; l['tag'] = l['tag'] if l['tag'] == 'band' or l['part'].startswith('Pedal') and 0 else ''; l.setdefault('tol', .0010 if l['was'] == 'old' else .00065)
    thin(c); woven(c)
    for l in c.L: l['tag'] = l.pop('was')
    X = wheel_at[0]; ey = list(eye)
    c.info.update(cover=['Body_JambCover', 'Body_JambCover2'], merge=dict(Leather='Hard', Carpet='Suede'), eye=ey, ref=o['ref'], old=o['old'], views=dict(
        eye=dict(eye=ey, down=14, fov=62), dials=dict(eye=ey, at=[X, .115, -.68], fov=24), console=dict(eye=[.30, .42, .16], at=[0, -.10, -.45], fov=56), dash=dict(eye=[0, .40, .15], at=[0, .02, -.70], fov=66), wide=dict(eye=[-.42, .46, .25], at=[.14, -.02, -.62], fov=62), wheel=dict(eye=[.20, .33, .12], at=[.36, .10, -.50], fov=50), stack=dict(eye=[.06, .24, -.10], at=[-.02, .02, -.58], fov=52),
        doorR=dict(eye=[-.05, .27, -.10], at=[.72, -.05, -.30], fov=62), doorL=dict(eye=[.05, .27, -.10], at=[-.72, -.05, -.30], fov=62), doorR2=dict(eye=[-.30, .15, .62], at=[.70, .0, .66], fov=52), seats=dict(eye=[0, .42, -.50], at=[0, -.05, .55], fov=80), rear=dict(eye=[0, .42, .15], at=[0, -.02, 1.05], fov=70), feet=dict(eye=[.34, .10, -.15], at=[.36, -.36, -.80], fov=62), posts=dict(eye=[1.3, .6, .25], at=[.2, -.05, -.5], fov=52, hide=['Door_R.', 'DR__']), cushion=dict(eye=[.62, .45, .10], at=[.30, -.13, -.10], fov=52), lever=dict(eye=[.16, .28, -.05], at=[.0, -.16, -.30], fov=46),
        open=dict(eye=[1.35, .52, -.78], at=[.15, .02, .08], fov=44, hide=['Door_R.', 'DR__']), openL=dict(eye=[-1.25, .55, -.55], at=[.10, .0, -.40], fov=46, hide=['Door_L.', 'DL__']), top=dict(eye=[0, 2.4, .05], at=[0, 0, .05], fov=52, hide=['Paint', 'Trim', 'Cover']), outR=dict(eye=[2.6, .75, -.6], at=[0, .15, 0], fov=40), outF=dict(eye=[1.1, 1.1, -2.7], at=[0, .2, -.2], fov=40)))
    return c
GSR.update(ref=['Body_Base', 'Body_Chrome', 'Body_Rubber', 'Body_Trim_p2', 'SeeThrough_Window'], old=['Body_CabinCloth', 'Body_CabinDecal', 'Body_CabinMetal', 'Body_CabinRubber', 'Body_Cabin_p1', 'Body_Cabin_p2', 'Body_Leather', 'SteeringWheel_t26', 'SteeringWheel_t26.001', 'SteeringWheel_t26.002', 'SteeringWheel_t26.003', 'SteeringWheel_t26_Fix1', 'SteeringWheel_t26.001_Fix1', 'Body_CabinCloth_Fix2'])
def build(car, side=1): return make(car, side, GSR)
