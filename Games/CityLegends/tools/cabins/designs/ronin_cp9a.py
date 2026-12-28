"""Ronin CP9A (the 1999 rally saloon, sixth of its line, 5-speed manual, Japanese car, driver on the right) and, by options, its champion's edition (ronin_cp9a_champ.py).
The old inside of this very car was a true 1:1 shell with its own soft shine: what is right in it stays (dash, middle pod, tunnel, seats, door cards), sorted by its loose pieces, in new materials. Everything the eye rests on is new: dials, wheel, lever, pedals,
panels, radio, cloth, thread, mirror, belts. Sizes, links and reasons: "City Legends/Cars against the real ones/inside ronin_cp9a.md". Metres; pictures in millimetres."""
import sys
from kit import *
from car import Car, comps
from ct9a import facing, line, lay, rocker, tiled, REP, _thin
ID = 'ronin_cp9a'
_B = sys.modules.get('__main__')                                                             # the stalks and the hand brake move: parts of their own
for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', Handbrake='Leather').items():
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS[_v])
# the blacks, none like the other: soft dash, the pod's plate, the hard lower half, leather, suede, holes
DASH, POD, LOW, FACE, LEA, SUE, HOLE = (56, 58, 64), (45, 46, 51), (42, 43, 47), (26, 26, 29), (31, 31, 34), (37, 40, 50), (6, 6, 7)
CARD, FELT, LINER, PILLAR, CARPET, BELT = (43, 44, 49), (22, 28, 36), (160, 158, 154), (152, 150, 147), (24, 25, 30), (47, 47, 50)
# what differs between the two sisters
GSR = dict(id='ronin_cp9a', face=(33, 62, 150), face2=(33, 62, 150), num=(238, 240, 244), needle='needlered', tick=(238, 240, 244), small=(238, 240, 244), cloth=((70, 72, 140), (25, 25, 58), (150, 156, 214)), thread=(120, 124, 170), wheelthread=(96, 100, 128), gsr=True, name='cp9a')
CHAMP = dict(GSR, id='ronin_cp9a_champ', face=(12, 12, 13), face2=(26, 19, 17), num=(255, 74, 42), tick=(255, 74, 42), small=(228, 224, 216), cloth=((150, 24, 30), (52, 10, 14), (214, 74, 74)), thread=(176, 32, 34), wheelthread=(190, 34, 34), gsr=False, name='cp9aT')
REP.update(dots=.006)
# the dial windows on their face, from the middle of the plate: x, y, radius (metres)
DF = Fr.look((.3375, .1190, -.6757), (0, .4472, .8944)); RPM, KMH, TEMP, FUEL = (-.0976, -.0008, .0387), (.0011, .0050, .0484), (.1097, .0126, .0223), (.1097, -.0234, .0223)
HT, HF = (.1245, .0126), (.1230, -.0234); FW, FH = 246., 104.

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
        for (cx, cy, _), h, hi, lo, ic, a0, a1 in ((TEMP, HT, 'H', 'C', 'temp', -128, -52), (FUEL, HF, 'F', 'E', 'pump', -128, -52)):
            c = (X(cx), Y(cy)); p.box(c[0]-23, c[1]-(23 if ic == 'temp' else 17.8), c[0]+24, c[1]+(17.8 if ic == 'temp' else 23), o['face2'], .5); hh = (X(h[0]), Y(h[1])); S = o['small']
            for i, v in enumerate(np.linspace(a0, a1, 13)): p.line([q(hh, 22.6, v), q(hh, 19.4 if i % 6 == 0 else 20.6, v)], 1.5 if i in (0, 12) else .55, S)
            ital(p, *q(hh, 26.6, a1+3), hi, 4.2, S); ital(p, *q(hh, 26.8, a0-1), lo, 4.2, S); icon(p, ic, hh[0]-28.4, hh[1], 5, S)
        p.box(X(.0530), 2, X(.0850), p.h-4, (52, 47, 44), .42)                                # the grey lamp window: the lamps in it are dark until the game lights them
    s.put('dials', FW, FH, dials, 2.95)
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
        s.c, s.used, src = c, set(), car if car.id == ID else Car(ID); s.P, s.N = {}, {}; f = move or (lambda p: p)
        for k in src.P:
            b = k.split('__')[-1]
            if k.startswith('src/') or b not in CODE: continue
            l = comps(src.P[k]); pre = k.split('__')[0]+'.' if '__' in k else ''
            for i in np.unique(l): s.P[pre+CODE[b]+str(i)] = f(src.P[k][l == i]); s.N[pre+CODE[b]+str(i)] = src.N[k][l == i]
    def get(s, names, where=None):
        names = names.split() if isinstance(names, str) else names; s.used |= set(names); p, n = np.concatenate([s.P[k] for k in names]), np.concatenate([s.N[k] for k in names])
        if where is not None: q = where(p.mean(1), unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]))); p, n = p[q], n[q]
        return p, n
    def keep(s, part, names, col=(255, 255, 255), where=None, sw=None, much=.10, tag='old'):
        """Pieces as they are, with their own shine, in a new material."""
        p, n = s.get(names, where); s.c.raw(part, p, (255, 255, 255) if sw else (0, 0, 0), tag=tag, n=n); l = s.c.L[-1]
        if sw: l['uv'][:] = s.c.sheet.sw(sw)
        else: l['c'] = tone(p.reshape(-1, 3), col, much, .16).reshape(p.shape)
    def paint(s, part, names, pic, x, y, where=None):
        """A picture laid once over the whole piece, seen along x and y."""
        p, n = s.get(names, where); s.c.raw(part, p, (255, 255, 255), tag='old', n=n); q = np.stack([p@A(*x), p@A(*y)], -1); lo, hi = q.reshape(-1, 2).min(0), q.reshape(-1, 2).max(0); u = s.c.sheet.uv[pic]; S = A(*s.c.sheet.size_m[pic]); k = max((hi-lo)/S) if pic == 'felt' else max(1, *((hi-lo)/S)); s.c.L[-1]['uv'] = A(u[0], u[1])+np.clip((q-lo)/(S*k), .003, .997)*A(u[2]-u[0], u[3]-u[1])
    def cloth(s, names, where=None, look='dots', most=.052):
        """The pieces in woven cloth: cut small enough that the pattern can start again in every triangle."""
        p, n = s.get(names, where); done = []
        while len(p):
            e = np.linalg.norm(p-np.roll(p, -1, 1), axis=2); big = e.max(1) > most; done.append((p[~big], n[~big])); p, n, e = p[big], n[big], e[big]
            if len(p): k = e.argmax(1); r = np.arange(len(p)); a, b, d = [(p[r, (k+j) % 3], n[r, (k+j) % 3]) for j in range(3)]; m = ((a[0]+b[0])/2, unit(a[1]+b[1])); p = np.concatenate([np.stack([a[0], m[0], d[0]], 1), np.stack([m[0], b[0], d[0]], 1)]); n = np.concatenate([np.stack([a[1], m[1], d[1]], 1), np.stack([m[1], b[1], d[1]], 1)])
        p, n = [np.concatenate([q[i] for q in done]) for i in (0, 1)]; fn = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); up = np.where(np.abs(fn[:, 1:2]) < .72, A(0, 1, 0), A(0, 0, -1)); x = unit(np.cross(up, fn)); y = np.cross(fn, x); st = np.stack([(p*x[:, None]).sum(-1), (p*y[:, None]).sum(-1)], -1); s.c.raw('Detail', p, (255, 255, 255), tag='old', n=n); s.c.L[-1]['uv'] = tiled(s.c, look, st)
    def frame(s, names, out, up=(0, 1, 0)):
        """The flat front of a piece as a frame (middle, in front) with its width and height."""
        p, _ = s.get(names); g = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); d = unit(A(*out)); w = g[(unit(g)@d) > .8]; z = unit(w.sum(0)) if len(w) else d; x = unit(np.cross(A(*up), z)); y = np.cross(z, x); q = p.reshape(-1, 3); m = [(q@v).min()/2+(q@v).max()/2 for v in (x, y)]+[(q@z).max()]
        return Fr(x*m[0]+y*m[1]+z*m[2], x, y), float(np.ptp(q@x)), float(np.ptp(q@y))
