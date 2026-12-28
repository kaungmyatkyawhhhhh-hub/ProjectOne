"""Toyoka Chaser (the 1996-2001 sports saloon, 5-speed manual), driver on the right.
Studied 27 Dec 2026 from photos of a 2001 car (links in the vault note "JDM insides - kit and first car"). All numbers in metres."""
import sys
from PIL import Image, ImageDraw, ImageFont
from shapely.geometry import LineString, Polygon, box
from shapely.ops import unary_union
from kit import *
from sheet import FONT, WF, LIT, DIMW
from car import comps
ID = 'toyoka_chaser'
_B = sys.modules.get('__main__')                                                            # (28 Dec) pieces that move in the game are parts of their own; they keep the material they had
for _k in ('StalkTurn', 'StalkWipe', 'Handbrake'):
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS['Hard'])
DASH, LOW, FACE, VELOUR, LINER, PILLAR, CARPET, WEAVE = (39, 39, 42), (35, 36, 39), (30, 31, 33), (56, 56, 67), (160, 156, 150), (134, 132, 128), (44, 45, 50), (62, 61, 43)

# the signs on pieces that move: they can't carry the picture (only the part Detail has it), so the same signs are cut into their little plate as coloured faces, level with it
GLYPH = {'O': [[(.3, 0), (.7, 0), (1, .22), (1, .78), (.7, 1), (.3, 1), (0, .78), (0, .22), (.3, 0)]], 'F': [[(0, 1), (0, 0), (1, 0)], [(0, .48), (.85, .48)]], 'A': [[(0, 1), (.5, 0), (1, 1)], [(.2, .66), (.8, .66)]], 'U': [[(0, 0), (0, .8), (.25, 1), (.75, 1), (1, .8), (1, 0)]],
    'T': [[(0, 0), (1, 0)], [(.5, 0), (.5, 1)]], 'I': [[(.5, 0), (.5, 1)]], 'N': [[(0, 1), (0, 0), (1, 1), (1, 0)]], 'L': [[(0, 0), (0, 1), (1, 1)]], 'H': [[(0, 0), (0, 1)], [(1, 0), (1, 1)], [(0, .48), (1, .48)]], 'M': [[(0, 1), (0, 0), (.5, .8), (1, 0), (1, 1)]], 'S': [[(1, .14), (.7, 0), (.25, 0), (0, .24), (1, .74), (.75, 1), (.3, 1), (0, .86)]],
    '1': [[(.1, .22), (.75, 0), (.75, 1)]], '2': [[(0, .2), (.25, 0), (.75, 0), (1, .24), (0, 1), (1, 1)]], '3': [[(0, .12), (.3, 0), (.75, 0), (1, .22), (.7, .47), (.4, .47)], [(.7, .47), (1, .74), (.75, 1), (.25, 1), (0, .86)]], '4': [[(.72, 1), (.72, 0), (0, .7), (1, .7)]], '5': [[(.95, 0), (.12, 0), (.04, .46), (.7, .4), (1, .68), (.72, 1), (.25, 1), (0, .88)]], 'R': [[(0, 1), (0, 0), (.7, 0), (1, .25), (.7, .5), (0, .5)], [(.55, .5), (1, 1)]]}
def pen(q, w): return LineString(q).buffer(w/2, cap_style='flat', join_style='mitre', mitre_limit=1.8)
def ink(f, ch):
    """Where the letter's black really is, from its pen point on the base line: left, top, right, bottom."""
    im = Image.new('L', (900, 900)); ImageDraw.Draw(im).text((200, 600), ch, fill=255, font=f, anchor='ls'); return A(*im.getbbox())-[200, 600, 200, 600]
def words(t, x, y, h, font):
    """The same words at the same place as sheet.text draws them, every letter from a few strokes (mm, y down)."""
    f = ImageFont.truetype(WF+FONT[font], 400); k = h*1.38/400; x0 = x-f.getlength(t)*k/2; up, dn = f.getmetrics(); I = ink(f, 'I'); base = y+(up-(up+dn)/2)*k; top = base+I[1]*k; w = (I[2]-I[0])*k*1.08; R = []
    for n, ch in enumerate(t):
        if ch == ' ': continue
        b = ink(f, ch)*k; l = x0+f.getlength(t[:n])*k+b[0]+w/2; wide = max(b[2]-b[0]-w, 0); H = base-top
        for q in GLYPH[ch]: e = lambda i: w/2*(q[i][1] in (0, 1) and abs(q[i][0]-q[i+1 if i == 0 else i-1][0]) > .5); R.append(pen([(l+u*wide, top+w/2*(0 if (i in (0, len(q)-1) and v in (0, 1) and not e(0 if i == 0 else -1)) else 1-2*v)+v*H) for i, (u, v) in enumerate(q)], w).intersection(box(-99, top, 99, base)))
    return R
def signs(c, part, fr, o, size, marks, base, side=()):
    """A small plate o (metres) with its signs = [(colour, [shapes in mm of the old picture])]; side = [(inset, z)...] its edge from below."""
    W, H = size; m = lambda g: Polygon(A(*g.exterior.coords[:-1])*[.001, -.001]+[-W/2000, H/2000], [A(*q.coords[:-1])*[.001, -.001]+[-W/2000, H/2000] for q in g.interiors]); poly_ = lambda g: [q for q in getattr(g, 'geoms', [g]) if q.geom_type == 'Polygon' and q.area > 1e-11]
    rest = Polygon(o); V, F, C, n = [], [], [], 0
    def lay(g, col):
        nonlocal n
        for q in poly_(g): v, f = fill(A(*q.exterior.coords[:-1]), [A(*h.coords[:-1]) for h in q.interiors])[:2]; V.append(np.c_[v[:, :2], np.zeros(len(v))]); F.append(np.asarray(f)+n); C.append(np.broadcast_to(A(*col), (len(v), 3))); n += len(v)
    for col, S in marks: g = unary_union([m(q) for s in S for q in poly_(s)]).simplify(.00002).intersection(rest); rest = rest.difference(g); lay(g, col)
    lay(rest, base)
    if side: v, f = loft([ring3(inset(o, i), z) for i, z in side])[:2]; V.append(v); F.append(np.asarray(f)+n); C.append(np.broadcast_to(A(*base), (len(v), 3)))
    c.add(part, (np.concatenate(V), np.concatenate(F)), np.concatenate(C), fr, 30, keep=True)
def stalk_signs():
    ic = lambda x, y, z, *L: [pen([(x+a*z, y+b*z) for a, b in q], .6) for q in L]; arrow = lambda x, y, z, d: Polygon([(x+d*.45*z, y), (x, y-.36*z), (x, y+.36*z)]); half = [(-.05+.28*np.sin(t), -.28*np.cos(t)) for t in np.linspace(0, pi, 7)]
    return dict(StalkWipe=[(LIT, ic(7, 5.5, 7, [(-.45, .3), (-.35, -.3), (.35, -.3), (.45, .3)], [(0, .3), (.22, -.12)])), (DIMW, words('INT  LO  HI', 22, 3.4, 2.6, 'narrow')+[pen([(14, 6.4), (31, 6.4)], .4)]+words('MIST', 22, 8.8, 2.3, 'narrow'))],
        StalkTurn=[(LIT, ic(28, 5.5, 7, half, [(-.05, -.28), (-.05, .28)], *[[(-.5, b), (-.18, b)] for b in (-.2, 0, .2)])), (DIMW, words('OFF   AUTO', 12, 3.6, 2.6, 'narrow')+[pen([(3, 6.4), (21, 6.4)], .4)]), ((90, 230, 80), [arrow(6, 8.9, 3, -1), arrow(17, 8.9, 3, 1)])])
def knob_signs(): return [(LIT, [pen(q, .7) for q in ([(7, 8.5), (7, 17.5)], [(13, 8.5), (13, 17.5)], [(19, 8.5), (19, 17.5)], [(7, 13), (19, 13)])]+[z for x, y, t in ((7, 5.6, '1'), (7, 20.6, '2'), (13, 5.6, '3'), (13, 20.6, '4'), (19, 5.6, '5'), (19, 20.6, 'R')) for z in words(t, x, y, 3.6, 'din')])]
def own_stalks(c, wh, n0, w=.112, reach=-.062, stalk=.135):
    """kit.column (from piece n0 on: cover, seam, left stalk, right stalk): the stalks become parts of their own, with their signs."""
    S = stalk_signs(); o = rect(.0352, .0102, .0016, 1)
    for i, sx, part in ((n0+2, -1, 'StalkWipe'), (n0+3, 1, 'StalkTurn')):
        c.L[i]['part'] = part; a, b = A(sx*w*.42, .014, reach-.022), A(sx*(w*.42+stalk), .03, reach-.012); d = unit(b-a)
        signs(c, part, Fr(wh(a+(b-a)*.79+A(0, 0, .0114)), wh.x*d[0]*sx+wh.y*d[1]*sx, wh.y), o, (36, 11), S[part], (26, 26, 28), ((-.0004, -.002), (-.0004, -.0004), (0, 0)))
def pictures(s):
    s.put('cloth', 400, 400, cloth(base=(60, 61, 77), line=(34, 35, 46), cell=19), 1.45, r=.95)
    def dials(p):                                                                       # 386 x 100 mm, black, no rings, everything glows orange
        p.box(0, 0, p.w, p.h, (7, 7, 8), .62); X, Y = p.w/2, 51
        dial(p, X-68, Y, 41, -135, 135, 9, 4, [0, 20, 40, 60, 80, 100, 120, 140, 160, 180], size=6.3, inside=.70); p.text(X-68, Y+13.5, 'km/h', 3.6, ORANGE, 'din'); p.box(X-68-23, Y+20.5, X-68+9, Y+28, (212, 84, 26), .3); seg7(p, X-68-20, Y+22.3, '086421', 4, (30, 12, 6), .17)
        dial(p, X+68, Y, 41, -135, 135, 8, 5, [0, 1, 2, 3, 4, 5, 6, 7, 8], size=7.2, inside=.70, red=7); p.arc(X+68, Y, 39.5, 101.3, 135, 2.2, (232, 34, 26)); p.text(X+68, Y+15, 'x1000r/min', 3.4, ORANGE, 'din')
        for cx, hi, lo, ic in ((X-132, 'F', 'E', 'pump'), (X+150, 'H', 'C', 'temp')):
            for i, a in enumerate(np.linspace(-145, -35, 5)): q = np.radians(a); d = np.array([np.sin(q), -np.cos(q)]); o = np.array([cx, Y+2]); p.line([o+d*21, o+d*(17 if i % 2 else 15)], 1.1 if i % 2 == 0 else .7, (255, 60, 40) if ic == 'pump' and i == 0 else ORANGE)
            p.text(cx-6, Y-20, hi, 5, ORANGE, 'din'); p.text(cx-6, Y+24, lo, 5, ORANGE, 'din'); icon(p, ic, cx+4, Y-9, 7, ORANGE)
        for x in (16, p.w-16): p.dot(x, p.h-14, 3.2, (20, 20, 22), .4)
    s.put('dials', 386, 100, dials, 1.75)
    def radio(p):                                                                       # a factory double-height map screen of its time, our own drawing
        p.box(0, 0, p.w, p.h, (20, 21, 23), .45); p.frame(.6, .6, p.w-.6, p.h-.6, .5, (44, 45, 49), .4); x0, y0, x1, y1 = 26, 8, 152, 82; p.box(x0-3, y0-3, x1+3, y1+3, (8, 8, 9), .2, rad=2); p.box(x0, y0, x1, y1, (9, 10, 11), .1)                       # sleeping glass: the game draws the living map on it (c.screen below)
        for i, t in enumerate(('MAP', 'DEST', 'MENU', 'AUDIO')): y = 9+i*18.5; p.box(4, y, 20, y+15, (30, 31, 34), .5, rad=1.2); p.text(12, y+7.5, t, 3, DIMW, 'narrow')
        for i, t in enumerate(('FM', 'AM', 'CD', 'TAPE')): y = 9+i*18.5; p.box(158, y, 174, y+15, (30, 31, 34), .5, rad=1.2); p.text(166, y+7.5, t, 3, DIMW, 'narrow')
        p.box(30, 87, 148, 90.5, (5, 5, 6), .3, rad=1.5); p.dot(12, 90, 5, (34, 35, 38), .35); p.ring(12, 90, 5, .5, (70, 71, 75)); p.text(12, 97.2, 'VOL', 2.6, DIMW, 'narrow'); p.box(158, 86, 174, 94, (30, 31, 34), .5, rad=1.2); icon(p, 'up', 166, 90, 4, DIMW)
    s.put('radio', 178, 100, radio, 2.)
    def climate(p):
        p.box(0, 0, p.w, p.h, (23, 24, 26), .5); p.frame(.5, .5, p.w-.5, p.h-.5, .4, (46, 47, 50), .4)
        for i, k in enumerate(('front', 'rear')): p.box(9+i*20, 6, 27+i*20, 19, (32, 33, 36), .55, rad=1); icon(p, k, 18+i*20, 11, 7, DIMW, .55); p.text(18+i*20, 16.6, k.upper(), 2.3, DIMW, 'narrow')
        p.box(51, 5, 117, 23, (9, 9, 10), .12, rad=1)
        for i, k in enumerate(('car', 'recirc')): p.box(125+i*20, 6, 143+i*20, 19, (32, 33, 36), .55, rad=1); icon(p, k, 134+i*20, 11.6, 9, DIMW, .5); p.box(131+i*20, 16, 137+i*20, 17.2, (80, 220, 70) if i else (30, 44, 30))
        for x, w, t in ((9, 15, 'A/C'), (26, 17, 'MODE'), (45, 34, None), (81, 17, 'OFF'), (100, 18, 'AUTO')):
            p.box(x, 32, x+w, 44, (32, 33, 36), .55, rad=1)
            if t: p.text(x+w/2, 38, t, 3.2, DIMW, 'narrow')
            else: icon(p, 'left', x+5, 38, 4, DIMW); icon(p, 'fan', x+w/2, 38, 7, DIMW); icon(p, 'right', x+w-5, 38, 4, DIMW)
        for x in (16.5, 109): p.box(x-3, 28.6, x+3, 29.8, (90, 230, 80))
        p.text(152, 27, 'TEMP', 2.6, DIMW, 'narrow'); p.arc(152, 38, 11.5, -130, 130, .5, DIMW)
    s.put('climate', 178, 50, climate, 2.)
    def clock(p): p.box(0, 0, p.w, p.h, (8, 8, 9), .14, rad=1.5); [(p.text(12+i*13, 20, t, 3, DIMW, 'narrow'), p.box(9+i*13, 23, 15+i*13, 26, (40, 41, 44), .5, rad=.6)) for i, t in enumerate(('H', 'M', ':00'))]
    s.put('clock', 50, 30, clock, 2.2)
    s.put('hazard', 31, 17, lambda p: (p.box(0, 0, p.w, p.h, (32, 33, 36), .5), icon(p, 'hazard', 15.5, 8.6, 9, (214, 40, 34), .8)), 2.2)
    s.put('swing', 17, 26, lambda p: (p.box(0, 0, p.w, p.h, (30, 31, 34), .5), [p.line([(5, 5+i*2.6), (8, 4+i*2.6), (12, 5+i*2.6)], .6, DIMW) for i in range(3)], p.text(8.5, 17, 'SWING', 2.6, DIMW, 'narrow')), 2.)
    def mirror(p):
        p.box(0, 0, p.w, p.h, (18, 18, 20), .3, rad=3); p.text(7, 5.5, 'L', 3, DIMW, 'narrow'); p.text(33, 5.5, 'R', 3, DIMW, 'narrow'); p.box(11, 3, 29, 8, (36, 37, 40), .5, rad=1); p.box(5, 12, 35, 41, (34, 35, 38), .5, rad=2); p.text(20, 26.5, 'MIRROR', 3.4, LIT, 'narrow'); [icon(p, k, x, y, 3.6, LIT) for k, x, y in (('up', 20, 16.5), ('down', 20, 36.5), ('left', 8.5, 26.5), ('right', 31.5, 26.5))]
    s.put('mirror', 40, 45, mirror, 2.)
    s.put('dimmer', 26, 34, lambda p: (p.box(0, 0, p.w, p.h, (22, 23, 25), .5, rad=1.5), icon(p, 'beam', 7, 9, 7, DIMW), p.box(13, 5, 21, 29, (12, 12, 13), .5), [p.box(13.5, 6+i*3.2, 20.5, 7.6+i*3.2, (44, 45, 48), .6) for i in range(7)]), 2.)
    s.put('trc', 19, 13, lambda p: (p.box(0, 0, p.w, p.h, (30, 31, 34), .5), p.text(9.5, 4.4, 'TRC', 3.4, DIMW, 'narrow'), p.text(9.5, 9, 'OFF', 3.4, DIMW, 'narrow')), 2.); s.put('snow', 19, 13, lambda p: (p.box(0, 0, p.w, p.h, (30, 31, 34), .5), p.text(9.5, 6.5, 'PWR', 3.4, DIMW, 'narrow')), 2.)
    s.put('stalk_wiper', 36, 11, lambda p: (p.box(0, 0, p.w, p.h, (26, 26, 28), .55), icon(p, 'wiper', 7, 5.5, 7, LIT, .6), p.text(22, 3.4, 'INT  LO  HI', 2.6, DIMW, 'narrow'), p.line([(14, 6.4), (31, 6.4)], .4, DIMW), p.text(22, 8.8, 'MIST', 2.3, DIMW, 'narrow')), 2.2)
    s.put('stalk_light', 36, 11, lambda p: (p.box(0, 0, p.w, p.h, (26, 26, 28), .55), icon(p, 'beam', 28, 5.5, 7, LIT, .6), p.text(12, 3.6, 'OFF   AUTO', 2.6, DIMW, 'narrow'), p.line([(3, 6.4), (21, 6.4)], .4, DIMW), icon(p, 'left', 6, 8.9, 3, (90, 230, 80)), icon(p, 'right', 17, 8.9, 3, (90, 230, 80))), 2.2)
    s.put('key', 50, 50, lambda p: (p.box(0, 0, 50, 50, (24, 24, 26), .5), [p.text(25+16*np.sin(np.radians(a)), 25-19*np.cos(np.radians(a)), t, 4.2, DIMW, 'narrow') for a, t in ((-100, 'LOCK'), (-48, 'ACC'), (0, 'ON'), (48, 'START'))]), 1.3)
    s.put('shift', 26, 26, lambda p: (p.box(0, 0, 26, 26, (18, 18, 20), .4), [p.line(q, .7, LIT) for q in (((7, 8.5), (7, 17.5)), ((13, 8.5), (13, 17.5)), ((19, 8.5), (19, 17.5)), ((7, 13), (19, 13)))], [p.text(x, y, t, 3.6, LIT, 'din') for x, y, t in ((7, 5.6, '1'), (7, 20.6, '2'), (13, 5.6, '3'), (13, 20.6, '4'), (19, 5.6, '5'), (19, 20.6, 'R'))]), 2.4)
    def win(p, four=True):                                                               # gloss black plate: windows, lock
        p.box(0, 0, p.w, p.h, (11, 11, 12), .1); xs = [p.w/2-8.5, p.w/2+8.5] if four else [p.w/2]
        for j in range(2 if four else 1):
            for x in xs: y = 40+j*30; p.box(x-7.4, y-11, x+7.4, y+11, (36, 37, 40), .45, rad=1.4); p.box(x-6.4, y+1, x+6.4, y+10, (74, 76, 80), .4, rad=1); icon(p, 'window', x, y-5, 5.6, DIMW, .5)
        if four: [p.box(x-6.6, 8, x+6.6, 20, (34, 35, 38), .45, rad=1) for x in xs]; icon(p, 'lock', xs[0], 14, 5.5, DIMW, .5); icon(p, 'window', xs[1], 14, 5.5, DIMW, .5)
    s.put('win4', 44, 92, win, 1.8); s.put('win1', 34, 62, lambda p: win(p, False), 1.8)
    def mesh(p):
        p.box(0, 0, p.w, p.h, (30, 31, 34), .85)
        for i, y in enumerate(np.arange(1.2, p.h, 2.5)): [p.dot(x, y, .72, (10, 10, 11)) for x in np.arange(1.2+(i % 2)*1.4, p.w, 2.8)]
    s.put('mesh', 110, 90, mesh, 1.2)
    def note(p): p.box(0, 0, p.w, p.h, (196, 194, 186), .7, rad=2); p.box(0, 0, p.w, 9, (222, 122, 48), .7); [p.box(6, 15+i*6, p.w-6-(i*17 % 23), 17+i*6, (150, 148, 141)) for i in range(6)]
    s.put('note', 120, 54, note, .8); return s.pack()

def build(car, side=1):
    c = Cabin(ID, side, pictures(Sheet())); add = c.add
    # ---- 1. the dash. Lines across the car: from the windscreen over the top to the front edge
    ZW = curve([0, .3, .5, .6, .66, .70, .745], [-1.150, -1.130, -1.090, -1.050, -1.008, -.972, -.905]); LIP = curve([-.16, -.13, -.10, -.05, 0, .1, .15, .2, .3, .38, .46, .56, .64, .70, .745], [.2135, .232, .246, .253, .258, .265, .269, .276, .290, .2965, .2945, .282, .264, .240, .224])
    TOP = curve([-1.15, -1.0, -.87, -.822], [.2445, .2285, .2125, .2035])
    def end(x, r=.05): return smooth(.745-r, .752, abs(x))                                  # both ends of the dash roll away towards the doors
    KS = (0, .1, .28, .48, .68, .86, 1); grow = lambda x: smooth(-.30, -.155, x)
    def top(x):                                                                              # windscreen to just before the edge: flat on the left, rising to the brow on the right
        w = ZW(abs(x))+.010; l = float(LIP(x)); e = end(x, .07); zz = w+(-.83-w)*np.array(KS); k = smooth(-.24, -.04, x); y = TOP(zz)*(1-k)+(TOP(-1.15)+(l-TOP(-1.15))*smooth(w-.10, -.80, zz))*k; return np.stack([zz, y-.018*e-.008*smooth(w+.11, w, zz)], 1)
    SH = A((-.812, .1995), (-.7995, .186), (-.7945, .168), (-.7925, .150)); out_ = lambda x: .0115*smooth(-.27, -.165, x)       # the face swells towards the middle vents
    def edge(x):                                                                             # the shoulder (left) turns into the brow's lip (right)
        l = float(LIP(x)); g = smooth(-.165, -.105, x); return (SH+[out_(x), 0])*(1-g)+A((-.797, l+.001), (-.780, l-.006), (-.7815, l-.020), (-.800, l-.0275))*g
    def left(x):                                                                             # passenger side: top, shoulder, face, glove box
        e = end(x); t = top(x); o_ = out_(x); q = soft(np.r_[t[-1:], edge(x), [(-.7925+o_, .112), (-.7925+o_*.6, .062)]], [0, .014, .012, .012, .02, .03, 0], 3); g = [(-.7925+o_*.6, .062), (-.7975+o_*.6, .0595), (-.7975+o_*.6, .0565), (-.7925+o_*.6, .054)]; low = soft([(-.7925+o_*.6, .054), (-.8+o_*.3, .0), (-.836, -.036), (-.93, -.052), (-1.03, -.05)], [0, .03, .035, .03, 0], 3)
        p = np.array(list(t[:-1])+list(q)+g[1:]+list(low[1:])); m2 = p[:, 0] > -.88; p[:, 0] -= .03*e**2*m2; p[:, 1] -= .016*e**2*m2*(p[:, 1] > .1); return p
    LX = [-.655, -.6515, -.6485, -.645, -.215, -.2115, -.2085, -.205]; xs = np.unique(np.r_[-.748, -.744, -.735, -.72, -.712, -.672, np.linspace(-.63, -.24, 10), -.195, -.178, -.16, LX]); sec = np.array([left(x) for x in xs]); P = np.stack([np.repeat(xs[:, None], sec.shape[1], 1), sec[..., 1], sec[..., 0]], -1)
    m = (np.abs(xs+.65) < .002) | (np.abs(xs+.21) < .002); k0 = int(np.where(np.abs(sec[len(xs)//2][:, 1]-.054) < 1e-6)[0][0]); P[m, k0:, 2] -= .0035                                     # the glove box lid's shut lines
    ks = len(KS)+3; fold = np.array([P[-1, ks:]+[dx, 0, -dz] for dx, dz in ((.009, .003), (.016, .010), (.020, .020), (.021, .045))]); g1 = skin(np.swapaxes(P, 0, 1), [inside(x=(-.713, -.629), y=(.103, .187), z=(-.83, -.7))]); g2 = grid(np.swapaxes(np.concatenate([P[-1:, ks:], fold]), 0, 1))   # the fold beside the middle vents
    def right(x):
        l = float(LIP(x)); t = top(x); e = end(x, .07); q = soft(np.r_[t[-1:], edge(x), [(-.845, edge(x)[3, 1]-.0035)]], [0, .014, .012, .010, .01, 0], 3); r = np.array(list(t[:-1])+list(q)); r[:, 0] -= .02*e**2*(r[:, 0] > -.85); return r
    xr = np.unique(np.r_[-.16, -.15, -.14, -.13, -.12, -.108, np.linspace(-.09, .66, 16), .68, .70, .715, .727, .737, .744, .748]); sr = np.array([right(x) for x in xr]); Q = np.stack([np.repeat(xr[:, None], sr.shape[1], 1), sr[..., 1], sr[..., 0]], -1); g = join(g1, g2, grid(np.swapaxes(Q, 0, 1))); add('Hard', g, tone(g[0], DASH, .13, .16), crease=55); q = c.L[-1]['p']; w = np.interp(q[..., 2], [-1.0, -.95, -.90, -.86], [.680, .708, .734, .76]); q[..., 0] = np.clip(q[..., 0], -w, w)   # (narrower at the pillars' feet)
    # the brow comes down again beside the right vent, like the fold on the left
    yy = np.array([.229, .222, .205, .18, .14, .10, .07, .045]); col = lambda y: [(.7215, -.800), (.7225, -.786), (.7265, -.7795), (.7315, -.7785), (.7370, -.7825), (.7415, -.794), (.7425, -.815), (.7425, -.86)]; add('Hard', grid(np.array([[[x, y-(.012*smooth(.733, .7485, x) if y > .2 else 0), z-(.012 if i == 0 else .003 if i == 1 else 0)] for x, z in col(y)] for i, y in enumerate(yy)])), DASH, crease=60)
    # the airbag lid on top (a fine line all round) and the de-mist grilles at both ends
    ty = lambda x, z: TOP(z)+.0004
    o = rect(.34, .125, .016, 3, -.42, -1.005); q = np.r_[o, o[:1]]; q = np.concatenate([a+(b-a)*np.linspace(0, 1, 5, endpoint=False)[:, None] for a, b in zip(q[:-1], q[1:]) if np.linalg.norm(b-a) > .05] + [])
    o = cuts(o, xs=np.linspace(-.56, -.28, 5), ys=(-1.04, -.98)); add('Hard', tube(np.stack([o[:, 0], TOP(o[:, 1])+.0002, o[:, 1]], 1), .0013, 3, closed=True), (20, 20, 22))
    for s in (-1, 1):
        f = Fr.look((s*.66, TOP(-.93)+.0028 if s < 0 else .2475, -.93), (0, 1, .1), (0, 0, -1)); add('Hard', plate(rect(.10, .021, .008, 2), .005, .0015, [(rect(.092, .013, .005, 2), .003, .0008)]), LOW, f); add('Hard', recess(rect(.092, .013, .005, 2), .003, 0), (12, 12, 13), f); add('Hard', bar(.0025, .013, .003, faces='FLR'), LOW, [f.at(x, 0, 0) for x in np.linspace(-.04, .04, 11)])
    # end vent, passenger side: a little frame of its own with the wheel beside it
    f = Fr.look((-.672, .1465, -.7885), (0, .10, 1)); o = rect(.104, .096, .014, 3); h = rect(.074, .070, .007, 2, .007, 0); add('Hard', plate(o, .012, .003, [(h, .003, .001)]), FACE, f); vent(c, f.at(.007, 0, 0), .074, .070, 5, .02, r=.007); add('Hard', lathe_x(.010, .005, 10), (30, 31, 33), f.at(-.039, 0, -.004))
    # the glove box latch
    f = Fr.look((-.42, .028, -.7945), (0, -.12, 1)); add('Hard', plate(rect(.066, .026, .003, 2), .006, .0015, [(rect(.056, .017, .002, 2), .003, .0008)]), LOW, f.at(0, 0, .0035)); add('Hard', plate(rect(.056, .017, .002, 2), .003, .0008), (34, 35, 38), f.at(0, 0, .0010).turn('x', 6))
    # ---- 2. the dark plate with the vents, the clock and the dials' opening
    V = Fr.look((0, .185, -.785), (0, np.sin(rad(9)), np.cos(rad(9)))); vy = lambda y: (y-.185)/np.cos(rad(9)); b, t = vy(.141), lambda x: vy(float(LIP(x))-.027)
    out = [(-.139, b), (.722, b), (.722, t(.70)-.004)]+[(x, t(x)) for x in (.68, .64, .60, .56, .52, .46, .42, .38, .34, .30, .25, .2, .15, .1, .05, 0, -.05, -.09)]+[(-.139, vy(.2065))]; out = poly(out, [.012, .012, .014]+[0]*18+[.030], 4)
    dt = lambda x: t(x)-.010; clu = poly([(.196, vy(.147)), (.584, vy(.147)), (.592, dt(.575)-.006), (.54, dt(.54)), (.46, dt(.46)), (.38, dt(.38)), (.30, dt(.30)), (.235, dt(.235)), (.188, dt(.195)-.004)], [.014, .014, .02, 0, .03, .03, .03, 0, .02], 3)
    hv = [rect(.079, .052, .006, 2, -.083, 0), rect(.083, .052, .006, 2, .0165, 0), rect(.082, .066, .008, 2, .655, vy(.187))]; hs = [rect(.017, .026, .002, 1, -.034, .006), rect(.050, .030, .002, 1, .092, .010), rect(.031, .017, .002, 1, .092, -.0165)]
    add('Hard', plate(out, .02, .003, [(h, .003, .0014) for h in hv]+[(clu, .004, .003)]+[(h, .004, .0008) for h in hs]), FACE, V)
    for h in hv: q = h.mean(0); q = (h.min(0)+h.max(0))/2; s = np.ptp(h, axis=0); vent(c, V.at(*q, 0), *s, 5 if s[0] < .0815 or s[1] < .06 else 5, .026, vanes=3)
    add('Hard', lathe_x(.010, .005, 10), (30, 31, 33), V.at(.7075, vy(.187), -.005))
    for h, n, z in zip(hs, ('swing', 'clock', 'hazard'), (.001, -.0025, .002)): q = (h.min(0)+h.max(0))/2; s = np.ptp(h, axis=0)-.0012; f = V.at(*q, z); c.add('Detail', plate(rect(*s, .0015, 1), .006, .001, uvbox=(-s[0]/2, -s[1]/2, s[0]/2, s[1]/2, *c.sheet.uv[n])), fr=f, keep=True)
    # the hollow with the dials: its floor is a part of its own, leaning like the real one
    D = Fr.look((.388, .188, -.852), (0, np.sin(rad(19)), np.cos(rad(19)))); a3 = V(np.c_[inset(clu, -.0), np.full(len(clu), -.004)]); flo = D.inv(a3)[:, :2]; flo = flo*[.985, .93]; b3 = D(np.c_[flo, np.zeros(len(flo))]); add('Hard', flip(grid(np.array([a3, a3+(b3-a3)*.5, b3]), cv=True)), (25, 25, 27), crease=60)
    u = c.sheet.uv['dials']; W, H = c.sheet.size_m['dials']; F2 = fill(flo); add('Dials', (np.c_[F2[0], np.zeros(len(F2[0]))], F2[1], np.stack([u[0]+(F2[0][:, 0]/W+.5)*(u[2]-u[0]), u[1]+(F2[0][:, 1]/H+.5)*(u[3]-u[1])], 1)), fr=D, keep=True)
    x, y = 193, 51; c.lamps(D, W, H, left=(x-17, 17, 9), high=(x, 17, 7.5), right=(x+17, 17, 9), engine=(x-13, 45, 7), oil=(x, 45, 7), battery=(x+13, 45, 7), hand=(x-13, 56, 7), abs=(x, 56, 7), tc=(x+13, 56, 7), fuel=(x-132+7, y+15, 7))      # the ten lamps of the old drawn cluster (made from a photo of the real one), here between the two big dials
    needles = dict(speed=(-.068, -.001, .036, -135, 0), rpm=(.068, -.001, .036, -135, 0), fuel=(-.132, -.003, .019, -52, 0), waterCH=(.150, -.003, .019, -145, 0))
    for n, (x, y, L, a, _) in needles.items():                                               # pointing where it rests; at = middle of its dial
        q = Fr((0, 0, 0)); g = np.array([[-.0013, -.008, 0], [.0013, -.008, 0], [.0006, L, 0], [-.0006, L, 0]]); bl = (np.r_[g+[0, 0, .0048], g+[0, 0, .0036]], np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])); r = rad(-a); R = np.array([[np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1]]); c.add('Needle_'+n, (bl[0]@R+[x, y, 0], bl[1]), fr=D, sw='needle', keep=True); k = .0075 if L > .03 else .0045; c.add('Hard', shift(lathe([(0, .0088), (k*.8, .0086), (k, .0076), (k, 0)], 16), x, y, 0), (12, 12, 13), D, keep=True)
    add('Hard', lathe([(0, .014), (.0024, .0135), (.003, .012), (.003, 0)], 10), (16, 16, 18), [D.at(-.171, -.034, 0), D.at(.171, -.034, 0)])
    # ---- 3. the lacquered weave: middle stack and the strip under the dials, one piece
    S = Fr.look((0, .065, -.7665), (0, np.sin(rad(15.6)), np.cos(rad(15.6)))); sy = lambda y: (y-.065)/np.cos(rad(15.6)); T0, T1, B0 = sy(.1375), sy(.076), sy(-.122)
    out = poly([(-.112, B0), (.108, B0), (.114, T1), (.40, T1-.004), (.712, T1+.006), (.722, T0-.022), (.718, T0), (-.119, T0)], [.008, .008, .03, 0, .02, .012, .006, .012], 4); mid = lambda y: sy(y)
    Hr, Hc, Hp, Ha = rect(.181, .103, .003, 2, -.004, sy(.0745)), rect(.181, .053, .003, 2, -.004, sy(-.0105)), rect(.100, .036, .004, 2, -.043, sy(-.0605)), poly([(-.086, sy(-.112)), (.076, sy(-.112)), (.084, sy(-.0855)), (-.094, sy(-.0855))], .004, 2)
    Hl, Hs, Hd = circle(.0135*1.5, 20, .055, sy(-.0605)), rect(.030, .042, .003, 2, .150, sy(.106)), rect(.027, .035, .002, 1, .192, sy(.106)); Hm = rect(.041, .046, .004, 2, .652, sy(.108)); wy = .3785
    add('Gloss', plate(out, .014, .003, [(h, .006, .0012) for h in (Hr, Hc, Hp, Ha, Hl, Hs, Hd, Hm)], seg=2), WEAVE, S)
    din(c, S.at(-.004, sy(.0745), -.006), 'radio', keys=[(4, 9+i*18.5, 16, 15) for i in range(4)]+[(158, 9+i*18.5, 16, 15) for i in range(4)]+[(158, 86, 16, 8)], lip=.003); knob(c, S.at(-.004-.089+.012, sy(.0745)+.05-.09, -.003), .006, .012, n=14); c.add('Hard', bar(.112, .0022, .006), (4, 4, 5), S.at(-.004, sy(.0745)-.0385, .0010))
    din(c, S.at(-.004, sy(-.0105), -.006), 'climate', h=.05, keys=[(9, 6, 18, 13), (29, 6, 18, 13), (125, 6, 18, 13), (145, 6, 18, 13), (9, 32, 15, 12), (26, 32, 17, 12), (45, 32, 34, 12), (81, 32, 17, 12), (100, 32, 18, 12)], lip=.003); knob(c, S.at(-.004-.089+.152, sy(-.0105)+.025-.038, -.003), .0095, .015)
    # ---- 3b. living displays (the game draws them): the map, the peach climate glass, the orange clock
    c.look('chaserLcd', font='Arimo', bg=(186, 132, 106), fg=(44, 27, 22), dim=(122, 86, 68), acc=(44, 27, 22), lcd=True); c.look('chaserClock', bg=(9, 8, 8), fg=(255, 104, 36), dim=(112, 48, 20), acc=(255, 104, 36), lcd=True)
    c.screen('screen', 'chaser', *on_pic(S.at(-.004, sy(.0745), -.003), .178, .100, 26, 8, 152, 82), glass=False); c.screen('climate', 'chaserLcd', *on_pic(S.at(-.004, sy(-.0105), -.003), .178, .050, 52, 6, 116, 22), glass=False)
    c.screen('seg', 'chaserClock', *on_pic(V.at(.092, .010, -.0025), .050, .030, 5, 4, 45, 16.5), glass=False)
    add('Hard', recess(inset(Hp, -.0004), .015, .0005), (20, 20, 22), S.at(0, 0, -.0055)); add('Hard', bar(.092, .0022, .012, faces='FUD'), (32, 33, 35), [S.at(-.043, sy(-.0605)+y, -.004) for y in np.linspace(-.0135, .0135, 6)]); lighter(c, S.at(.055, sy(-.0605), 0))
    f = S.at(0, 0, .0016); q = inset(Ha, .0012); add('Gloss', plate(q, .008, .0025), (60, 59, 41), f); add('Hard', recess(inset(Hs, -.0004), .025), (12, 12, 13), S.at(0, 0, -.0055))
    for n, h, z in (('dimmer', Hd, .002), ('mirror', Hm, .002)): q = (h.min(0)+h.max(0))/2; s = np.ptp(h, axis=0)-.001; c.add('Detail', plate(rect(*s, .002, 1), .008, .0012, uvbox=(-s[0]/2, -s[1]/2, s[0]/2, s[1]/2, *c.sheet.uv[n])), fr=S.at(*q, z), keep=True)
    q = (Hm.min(0)+Hm.max(0))/2; u = c.sheet.uv['mirror']; fx, fy = lambda x: u[0]+x/40*(u[2]-u[0]), lambda y: u[3]-y/45*(u[3]-u[1]); c.add('Detail', shift(key(.030, .029, .004, .0014, (fx(5), fy(41), fx(35), fy(12))), 0, -.004, .0065), fr=S.at(*q, 0), keep=True); add('Hard', knob_dimmer(), (30, 31, 34), S.at(.196, sy(.106), .004))
    ignition(c, S.at(.5035, sy(.079), -.004), pic='key')
    # ---- 4. under it: the knee panel with its shelf, the column, the wheel
    kp = np.array([(-.782, .078), (-.774, .070), (-.7735, .052), (-.780, .046), (-.7815, .043), (-.777, .038), (-.782, .004), (-.800, -.034), (-.838, -.062), (-.93, -.07), (-1.03, -.066)]); xk = np.r_[.112, .118, .16, np.linspace(.2, .66, 8), .70, .73, .742]; add('Hard', grid(np.array([[[x, y, z-.02*smooth(.70, .75, x)-.012*smooth(.135, .108, x)] for x in xk] for z, y in kp])), LOW, crease=40)
    add('Hard', plate(rect(.105, .046, .005, 2), .005, .002), (40, 41, 45), Fr.look((.595, .013, -.7785), (0, -.14, 1))); add('Hard', plate(rect(.058, .03, .004, 2), .004, .002), (34, 35, 38), Fr.look((.69, .013, -.7790), (.05, -.14, 1)))
    tilt = 18; wh = Fr.look((.379, .133, -.587), (0, np.sin(rad(tilt)), np.cos(rad(tilt)))); steering(c, wh, R=.187, grip=.0155, dish=.028, col=(33, 33, 35), padcol=(37, 37, 40), lid=True, wear=.9, padpart='Pad'); n0 = len(c.L); column(c, wh, L=.205, w=.112, h=.10, col=(41, 42, 46), reach=-.062); own_stalks(c, wh, n0)
    # ---- 5. the console: soft rails from the vents down to the seats, the boot, the hand brake, the armrest
    rail = A((.150, -.795), (.125, -.7795), (.05, -.757), (-.02, -.739), (-.08, -.716), (-.13, -.690), (-.172, -.655), (-.198, -.610), (-.212, -.55), (-.220, -.46), (-.226, -.36), (-.229, -.25))
    for s in (-1, 1):
        q = rail.copy()
        if s > 0: q = np.r_[[(.085, -.800), (.068, -.784)], rail[3:]]
        R0 = spline(q[::-1], 24)[::-1]; T = unit(np.gradient(R0, axis=0)); Nn = np.stack([-T[:, 1], T[:, 0]], 1); Nn = np.where((Nn[:, 1] < 0)[:, None], -Nn, Nn); yy = R0[:, 0]; Rg = []
        xi = np.interp(-yy, [-.15, -.06, .10, .19, .23], [.1175, .1145, .108, .084, .082]); xo = np.interp(-yy, [-.15, -.06, .02, .10, .19, .23], [.150, .162, .166, .156, .126, .118]) if s < 0 else np.interp(-yy, [-.08, .0, .08, .19, .23], [.205, .186, .166, .126, .118]); hi = np.interp(-yy, [-.15, -.09, .0, .12, .2], [-.004, .002, .008, .012, .0125]) if s < 0 else np.interp(-yy, [-.08, -.04, .03, .12, .2], [-.004, .003, .009, .012, .0125])
        for (y, z), n, a, b2, h in zip(R0, Nn, xi, xo, hi):
            w = b2-a; Rg.append([[s*(a+w*u_), y+n[0]*v_, z+n[1]*v_] for u_, v_ in ((0, -.02), (0, h*.2), (.08, h*.7), (.25, h), (.5, h*.98), (.75, h*.55), (.92, h*.55-.010), (1., h*.55-.026), (1.02, -.075))])
        g = grid(np.array(Rg)); sk = np.array([[[r[-1][0], r[-1][1]*(1-k)-.412*k, r[-1][2]*(1-k)+(min(r[-1][2], -.40)-.05*(r[-1][2] < -.5))*k] for k in (0, .3, .65, 1)] for r in Rg]); g3 = grid(sk); add('Hard', g if s > 0 else flip(g), DASH, crease=60); add('Hard', g3 if s > 0 else flip(g3), LOW, crease=60)
    B = Fr.look((0, -.222, -.541), (0, 1, .12), (0, 0, -1)); hole = rect(.108, .136, .022, 4, 0, -.018); add('Gloss', plate(poly([(-.084, -.115), (.084, -.115), (.096, .085), (-.096, .085)], [.01, .01, .004, .004], 2), .01, .003, [(hole, .008, .002)], seg=2), WEAVE, B); q = B.at(0, 0, 0)
    c0 = S(np.array([[-.107, B0+.004, -.002], [.103, B0+.004, -.002]])); d0 = B(np.array([[-.095, .083, -.002], [.095, .083, -.002]])); add('Gloss', grid(np.array([c0[::1], (c0+d0)/2+[0, -.006, -.004], d0])), WEAVE)   # the bend between stack and console
    for n, x in (('snow', -.026), ('trc', .026)): picture(c, n, B.at(x, .069, .0045), .019, .013, .001, .005, .001)
    g_ = B.at(0, -.018, -.008); gear_manual(c, g_, h=.205, pic='shift', base=rect(.106, .134, .02, 4), lean=(0, .012)); i = next(i for i, l in enumerate(c.L) if l['tag'] == 'lever'); assert c.L[i]['part'] == 'Detail'; del c.L[i]; signs(c, 'GearLever', Fr(g_([0, .012, .1025]), g_.x, g_.y).at(0, 0, .1059), circle(.0129, 20), (26, 26), knob_signs(), (18, 18, 20))   # the shift picture is on the lever itself
    add('Hard', plate(rect(.156, .175, .008, 2), .01, .004, [(rect(.132, .15, .006, 2), .003, .001)]), LOW, Fr.look((0, -.2275, -.335), (0, 1, .02), (0, 0, -1))); add('Hard', plate(rect(.130, .148, .006, 2), .004, .002), (36, 37, 40), Fr.look((0, -.2275, -.335), (0, 1, .02), (0, 0, -1)))
    n0 = len(c.L); handbrake(c, (.066, -.215, -.262), (.054, -.1, -.52), R=.0125)
    for l in c.L[n0:n0+2]: l['part'] = 'Handbrake'                                           # grip and button move, the boot stays
    f = Fr.look((0, -.105, .062), (0, 1, 0), (0, 0, -1)); add('Suede', shift(rbox(.176, .40, .066, .022, 2), 0, 0, -.033), VELOUR, f, 60); add('Hard', shift(rbox(.164, .385, .19, .012, 1, faces='LRUD'), 0, 0, -.165), LOW, f)
    q = Fr.look((0, -.2305, .02), (0, 1, 0), (0, 0, -1)); add('Hard', plate(rect(.236, .55, .012, 2), .165, .006), LOW, q)
    # ---- 6. pedals (left to right clutch, brake, gas: never mirrored), foot rest
    for n, x, w, h, y, z, up in (('Pedal_Clutch', .245, .062, .058, -.305, -.925, 25), ('Pedal_Brake', .365, .07, .058, -.30, -.92, 25), ('Pedal_Gas', .487, .052, .15, -.335, -.958, 32)): pedal(c, n, Fr.look((x, y, z), (0, np.sin(rad(up)), np.cos(rad(up)))), w, h, 5 if h < .1 else 8, arm=(x, -.09, -1.03 if h < .1 else -1.02))
    pedal(c, 'Hard', Fr.look((.165, -.335, -.96), (0, .55, 1)), .07, .20, 7, None, (34, 34, 36))
    for s in (-1, 1): sx = .727 if s*side > 0 else .717; q = grid(np.array([[[s*sx, y, z] for z in (-.99, -.95, -.90, -.878)] for y in (-.40, -.2, .06)])); add('Suede', q if s < 0 else flip(q), (44, 45, 49))   # the lining in front of the doors
    # ---- 7. seats, belts, the bench
    for s in (-1, 1): seat(c, (s*.408, -.225, .015), W=.50, cush=.50, back=.585, rake=21, pitch=9, style='normal', col=VELOUR, insert=.74, seams=(-.19, .19), buckle=-s)
    n0 = len(c.L); bench(c, -.17, .83, 1.29, cush=.47, back=.50, rake=26, pitch=7, col=VELOUR, arm=.2)
    for l in c.L[n0:]:                                                                       # behind its cushions the bench is as narrow as the wheel houses leave it
        p = l['p']; w = .497+.15*np.clip(smooth(-.13, .0, p[..., 1])+smooth(.875, .855, p[..., 2]), 0, 1); p[..., 0] = np.clip(p[..., 0], -np.minimum(w, .636), np.minimum(w, .636)); m = (np.abs(p[..., 0]) < .12); p[..., 1] = np.where(m, np.maximum(p[..., 1], -.345), p[..., 1])
    for s in (-1, 1):                                                                        # the bench's side pieces, in front of the wheel houses
        G = [[[min(x, .686+.08*max(0, y+.30)), y, min(.845+max(0, y+.03)*.49+dz+dd, .866+1.2*max(0, y+.10))] for x, dd in ((.505, .07), (.512, .022), (.535, .004), (.58, 0), (.64, .002), (.685, .010), (.712, .030), (.719, .075))] for y, dz in ((-.43, .012), (-.40, 0), (-.22, .0), (-.06, .006), (.04, 0), (.13, 0), (.195, .003), (.222, .014), (.232, .035), (.233, .12))]; g = grid(np.array(G)); g = (g[0]*[s, 1, 1], g[1] if s > 0 else g[1][:, ::-1]); add('Suede', g if np.cross(*(g[0][g[1][60]][1:]-g[0][g[1][60]][0]))[2] < 0 else flip(g), VELOUR, crease=65)
    for s in (-1, 1):
        belt(c, [(s*.622, .43, .172), (s*.640, .2, .185), (s*.655, 0, .19), (s*.662, -.22, .20), (s*.668, -.37, .20)], nrm=(.0, 0, 1)); add('Hard', rbox(.02, .05, .045, .006), (60, 60, 62), Fr((s*.628, .45, .172))); add('Detail', bar(.05, .03, .003, faces='FUDLR'), fr=Fr.look((s*.647, -.08, .176), (-s*.3, 0, -1)), sw='satin')
        sx = .7225 if s*side > 0 else .7135; q = grid(np.array([[[s*sx, y, z] for z in (.965, 1.0, 1.05, 1.09)] for y in (.10, .20, .262)])); add('Suede', q if s < 0 else flip(q), PILLAR)      # the lining beside the bench's top
        belt(c, [(s*.56, .335, 1.17), (s*.545, .2, 1.085), (s*.53, 0, .985), (s*.52, -.13, .905)], nrm=(1, 0, 0), col=(70, 71, 74)); add('Hard', rbox(.07, .02, .05, .006), (40, 41, 44), Fr((s*.56, .345, 1.185)))
    # ---- 8. what stays from the old model: lining, pillars, window frames, floor, shelf
    pillars(c, car); old(c, car); posts(c, car)
    visor(c, Fr((.285, .6040, -.287), (1, -.055, 0), (0, -.2, -1)), .40, .145, LINER, t=.012); visor(c, Fr((-.285, .6040, -.287), (1, .055, 0), (0, -.2, -1)), .40, .145, LINER, t=.012)
    picture(c, 'note', Fr.look((.335, .5970, -.287), (.055, -1, .2), (0, -.2, -1)), .115, .05, .003, .002, .0006)
    roomlamp(c, Fr.look((0, .619, -.29), (0, -1, -.12), (0, 0, -1))); mirror_in(c, Fr.look((0, .523, -.372), (.28, -.06, 1)), w=.235, h=.062, stem=(0, .618, -.375), part='Detail')
    for x, z0, z1 in ((-.40, -.93, -.32), (.405, -.90, -.32), (-.36, .02, .42), (.36, .02, .42)): add('Carpet', plate(rect(.40, z1-z0, .05, 3), .010, .004), (40, 43, 46), Fr.look((x, -.411, (z0+z1)/2), (0, 1, 0), (0, 0, -1)))
    # ---- 8b. the black band along the windscreen and the rear window, and the filler beside the dash's ends (one looked into the front wing there)
    g = car.P['SeeThrough_Window']; l = comps(g); [c.glass_band(g[l == i]) for i in range(l.max()+1)]
    for s in (-1, 1): q = grid(np.array([[[s*x, y, -.893] for x in (.64, .70, .768)] for y in (.18, .212, .242)])); c.add('Hard', q if s < 0 else flip(q), (17, 17, 19), keep=True)
    # ---- 9. doors
    door(c, car, 1); door(c, car, -1)
    for s in (-1, 1): reardoor(c, car, s)
    eye = [.379, .443, -.08]
    c.info = dict(cover=['Body_JambCover', 'Body_JambCover2'], merge=dict(Leather='Hard'), tilt=tilt, eye=eye, ref=['Body_Chrome', 'Body_Base', 'Body_Exhaust', 'Body_ExhaustHole', 'Body_LampTail', 'SeeThrough_Lens_Clear', 'SeeThrough_Lens_Red', 'SeeThrough_Lens_Orange'], old=['Body_Cabin_p1', 'Body_Cabin_p2', 'Body_CabinTile', 'Body_CabinTrim', 'Body_CabinLamp', 'SteeringWheel_t18'], needles=needles, dial=D, scales=dict(speed=('kmh', '0:-135,180:135'), rpm=('redline', '0:-135,8000:135'), fuel=('share', '0:-145,1:-35'), waterCH=('share', '0:-145,1:-35')), wheel=wh.o.tolist(),
        views=dict(eye=dict(eye=eye, down=12, fov=60), pil=dict(eye=eye, at=[.62, .42, -.62], fov=52), pilL=dict(eye=eye, at=[-.62, .42, -.62], fov=40), through=dict(eye=[1.5, .35, -.5], at=[.6, 0, .18], fov=46, hide=['DR__', 'Door_R.']), throughL=dict(eye=[-1.5, .35, -.5], at=[-.6, 0, .18], fov=46, hide=['DL__', 'Door_L.']), console=dict(eye=[.36, .46, .12], at=[.0, -.05, -.62], fov=55), doorR=dict(eye=[.10, .30, -.15], at=[.75, .02, -.42], fov=62), dash=dict(eye=[0, .42, .12], at=[0, .06, -.78], fov=66), wide=dict(eye=[-.42, .50, .22], at=[.18, .0, -.70], fov=66), wheel=dict(eye=[.30, .33, -.10], at=[.40, .12, -.70], fov=50),
            seats=dict(eye=[0, .42, -.62], at=[0, -.05, .5], fov=78), rear=dict(eye=[0, .42, .10], at=[0, -.02, 1.1], fov=70), top=dict(eye=[0, 2.4, -.05], at=[0, 0, -.05], fov=50, hide=['Paint', 'Trim', 'old']), pov=dict(eye=[.379, .47, .0], down=5, fov=75), feet=dict(eye=[.36, .1, -.25], at=[.36, -.25, -1], fov=70), edge=dict(eye=eye, at=[.62, .42, -.72], fov=52), edgeL=dict(eye=eye, at=[-.60, .30, -1.0], fov=40), real1=dict(eye=[.379, .475, .0], down=9, yaw=-6, fov=62), real29=dict(eye=[-.62, .52, -.12], at=[.16, -.05, -.72], fov=66, hide=['DL', 'Door_L']), real33=dict(eye=[-.75, .06, -.37], at=[.75, -.045, -.40], fov=42, only=['DR__', 'Door_R.']), real28=dict(eye=[.16, .36, -.16], at=[.385, .10, -.66], fov=46), outR=dict(eye=[2.6, .7, -.6], at=[0, .15, 0], fov=40), outF=dict(eye=[1.1, 1.1, -2.7], at=[0, .2, -.2], fov=40)))
    return c
def knob_dimmer(): g = lathe_x(.011, .007, 14); return g
def old(c, car):
    """Pieces of the old model that close the car up: they come over with a new colour."""
    c.taken = {}
    def take(part, want, to, col, crease=40):
        p = car.P[part]; l = comps(p); n = l.max()+1; ids = [i for i in range(n) if want(p[l == i].reshape(-1, 3).min(0), p[l == i].reshape(-1, 3).max(0), (l == i).sum())]; m = np.isin(l, ids)
        if col == PILLAR: q = p.mean(1); t, h = c.trim.hit(q, unit(A(0, .35, -.2)-q), .045); m &= ~((h >= 0) & (t < .045))      # what lies under the new pillar trim is not needed
        c.taken[part] = m; c.raw(to, p[m], col, crease, 'old')
    take('Body_CabinTile', lambda a, b, n: n > 500, 'Suede', LINER, 45)
    take('Body_Cabin_p1', lambda a, b, n: a[1] > .19 and b[2] < -.3 and b[0]-a[0] > 1.2, 'Hard', (24, 24, 26))
    take('Body_Cabin_p2', lambda a, b, n: a[1] > .2 and n not in (368, 115, 175, 48) and abs(a[0]) > .5 or (n == 144), 'Suede', PILLAR)
    take('Body_Cabin_p2', lambda a, b, n: n in (223, 166), 'Suede', PILLAR); take('Body_Cabin_p2', lambda a, b, n: n in (208,), 'Carpet', CARPET); take('Body_Cabin_p2', lambda a, b, n: n in (72, 175), 'Suede', (52, 53, 58))
def rows_of(want, spare):
    """How far each point of a net must come towards you: the largest need of its neighbours, softened."""
    from scipy.ndimage import maximum_filter, gaussian_filter
    return np.maximum(gaussian_filter(maximum_filter(want, (3, 3), mode='nearest'), (.8, .6), mode='nearest'), want)+spare
def pillars(c, car):
    """One smooth wide trim over each front pillar, from the windscreen's glass to the door's seal, with one seam to the roof (the old one was torn along the glass)."""
    T = Tree(car.tris(lambda k: k.split('__')[-1] in ('Body_Cabin_p2', 'Body_JambCover2', 'Body_JambCover', 'Body_Paint_p7', 'Body_Paint_p8', 'Body_Trim_p2') and '__' not in k and not k.startswith('src/')))
    Y = A(.28, .36, .44, .52, .58); f = lambda *v: np.polynomial.Polynomial.fit(Y, v, 2); GX, GZ, CX, CZ, EX, EZ = f(.696, .660, .623, .584, .546), f(-.870, -.744, -.616, -.485, -.381), f(.715, .677, .638, .599, .566), f(-.795, -.672, -.545, -.412, -.300), f(.715, .677, .639, .598, .566), f(-.741, -.622, -.493, -.352, -.240)
    ys = np.r_[.225, np.linspace(.250, .575, 8)]; c.trim = []
    for s in (-1, 1):
        G = []
        for y in ys:
            p = A((GX(y)-.013, GZ(y)+.011), (CX(y)-.0045, CZ(y)), (EX(y)-.0085, EZ(y)+.003)); m = (p[0]+p[1])/2+[-.0035, .001]; k = p[1]+(p[2]-p[1])*.5+[-.0035, 0]; q = spline(np.array([p[0], m, p[1], k, p[2]]), 9); q = np.r_[[p[0]+[.004, -.004]], q, [p[2]+[.004, .003], p[2]+[.020, .005]]]; G.append([[s*x, y, z] for x, z in q])
        G = np.array(G); n = np.cross(np.gradient(G, axis=0), np.gradient(G, axis=1)); n = unit(n); n = n*np.sign((n*(A(0, .35, -.2)-G)).sum(-1, keepdims=True)); I = G[:, 1:-2]; ni = n[:, 1:-2]; O = (I+ni*.05).reshape(-1, 3); t, h = T.hit(O, -ni.reshape(-1, 3), .12); gap = np.tile(np.where(np.arange(I.shape[1]) < 5, .0545, .0595), I.shape[0]); need = np.where((h >= 0) & (t < gap), gap-t, 0).reshape(I.shape[:2]); print('  pillar trim', s, 'comes in by up to %.1f mm' % (need.max()*1000)); d = np.minimum(rows_of(need, 0), .022); G[:, 1:-2] += ni*d[..., None]; G[:, 0] += ni[:, 0]*d[:, :1]; G[:, -2:] += ni[:, -1:]*d[:, -1:, None]
        g = grid(G); fn = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]); g = g if (fn*(A(0, .35, -.2)-g[0][g[1]].mean(1))).sum() > 0 else flip(g); c.raw('Hard', g[0][g[1]], PILLAR, 70, 'pillar'); c.trim.append(g[0][g[1]])
        e = np.concatenate([G[-1:, 1:-2], G[-1:, 1:-2]-n[-1:, 1:-2]*.012+[0, .004, 0]]); g = grid(e); t_ = g[0][g[1]]; fn = np.cross(t_[:, 1]-t_[:, 0], t_[:, 2]-t_[:, 0]); t_ = t_ if fn[:, 1].sum() > 0 else t_[:, ::-1]; c.raw('Hard', t_, (30, 30, 31), 40, 'pillar')        # its upper edge: the dark seam to the roof
    c.trim = Tree(np.concatenate(c.trim))
def posts(c, car):
    """A black cover over the inner half of each middle post, seen when a front door is open: before, two strips of body paint stood there with a hole between them."""
    T = Tree(car.tris(lambda k: ('Paint' in k or 'JambCover' in k or 'Trim' in k) and '__' not in k and not k.startswith('src/'))); Y = A(-.290, -.24, -.19, -.13, -.06, .03, .12, .17, .20, .228); X = A(0, .5, 1)
    for s in (-1, 1):
        dy = np.linspace(-.02, .02, 5); O = np.array([[s*x, min(y+e, .236), -.14] for y in Y for e in dy for x in (.757, .765, .775, .785, .795, .802)]); t, h = T.hit(O, np.tile([0, 0, 1.], (len(O), 1)), .32); z = np.where(h >= 0, t-.14, np.nan).reshape(len(Y), -1); z = np.nanmin(z, 1)-.0035; print('  post', s, (z*1000).round())
        P = np.array([[[s*(x0+(.815-x0)*x), y, d] for x in X] for y, d, x0 in zip(Y, z, np.interp(Y, [-.2, .10, .20], [.753, .7515, .7450]))]); P = np.concatenate([P[:, :1]+[0, 0, .022], P, P[:, -1:]+[0, 0, .022]], 1); g = grid(P); q = g[0][g[1]]; fn = np.cross(q[:, 1]-q[:, 0], q[:, 2]-q[:, 0]); q = q if fn[:, 2].sum() < 0 else q[:, ::-1]; c.raw('Hard', q, (20, 20, 22), 40, 'post')
def inward(c, n0, s):
    """This model's left doors stand 10 mm closer to the middle than its right ones (measured): the left cards follow."""
    if s*c.side < 0:
        for l in c.L[n0:]: l['p'] = l['p']+[.010, 0, 0]
def keep_old(c, car, D, x0):
    """The outer edge of the door (seen when it is open) and the window strips stay the old ones."""
    for part in ('Body_Cabin_p1', 'Body_Cabin_p2', 'Body_CabinTile', 'Body_CabinTrim'):
        k = D+'__'+part
        if k not in car.P: continue
        p = car.P[k]; l = comps(p); q = np.zeros(len(p), bool)
        for i in range(l.max()+1):
            m = l == i; lo, hi = p[m].reshape(-1, 3).min(0), p[m].reshape(-1, 3).max(0); ax = np.abs(p[m][..., 0]); q[m] = (lo[1] > .2) or ax.min() > .79 or False
            if not q[m].any() and m.sum() > 200: q[np.where(m)[0]] = ax.min(1) > x0
        c.raw({'DR': 'Door_R', 'DL': 'Door_L', 'DR2': 'Door_R2', 'DL2': 'Door_L2'}[D]+('.Hard' if '2' not in D else '.Detail'), p[q], (40, 41, 45) if '2' not in D else (255, 255, 255), 40, 'old')
        if '2' in D: c.L[-1]['uv'][:] = c.sheet.sw('key')
def door(c, car, s):
    """A front door, drawn as the driver's (right) one; s = -1: the same for the other side with one window switch."""
    n0 = len(c.L); c.m = s; D = 'Door_R' if s*c.side > 0 else 'Door_L'; yA = lambda z: float(np.interp(z, [-.80, -.70, -.40, -.10, -.02, .10], [.026, .024, .0125, .0045, -.0005, -.012])); dr = lambda z: float(np.interp(z, [-.70, -.02], [.030, .004])); rampf, rampr = lambda z: smooth(-.905, -.80, z), lambda z: smooth(.085, -.035, z)
    def prof(z):
        f, r, y = rampf(z), rampr(z), yA(z); a = r*smooth(-.83, -.70, z); low = f*smooth(.10, -.01, z); up = .748-.004*np.sin(pi*np.clip((z+.9)/1.0, 0, 1)); dish = smooth(-.83, -.77, z)*smooth(-.24, -.33, z)
        g = smooth(-.72, -.86, z); q = [(.764-.018*g, .2475-.004*g), (.755-.010*g, .2435-.003*g), (.7475, .234), (up, .215), (up, .160), (up, .082), (up, y+.022), (up-.004*a, y+.010), (up-.012*a, y+.003), (.718+(up-.718)*(1-a), y+.0025), (.670+(up-.670)*(1-a), y+.0018), (.660+(up-.660)*(1-a), y+.0015), (.6465+(up-.6465)*(1-a), y-.006), (.6405+(up-.6405)*(1-a), y-.022), (.643+(up-.643)*(1-a), y-.042-dr(z)*.6), (.650+(up-.650)*(1-a), y-.055-dr(z))]
        x1 = .742-.098*low; dx = x1+dish*(.683-x1); q += [(dx+(.003 if dish < .5 else 0), y-.064-dr(z)), (dx, y-.080-dr(z)), (dx, -.140), (dx-.002*dish, -.154), (x1+.0005, -.166), (x1-.0015, -.180), (x1-.001, -.255), (x1+.006, -.277), (x1+.022, -.290), (.788-.022*g, -.299+.002*g)]; return q
    Z = np.r_[-.885, -.880, -.875, -.85, -.825, -.80, -.775, -.74, -.70, -.65, -.604, -.466, -.40, -.336, -.234, -.17, -.10, -.06, -.02, .02, .06, .106]; P = card(c, D, Z, prof, LOW, holes=[inside(z=(-.605, -.465), y=(.080, .162)), inside(z=(-.337, -.233), x=(.668, .720), y=(-.04, .06))])
    from scipy.interpolate import RegularGridInterpolator
    ys = np.linspace(-.30, .235, 80); tab = np.array([np.interp(ys[::-1], np.array(prof(z))[::-1, 1], np.array(prof(z))[::-1, 0])[::-1] for z in Z]); I = RegularGridInterpolator((Z, ys), tab, bounds_error=False, fill_value=None); X = lambda z, y: I(np.stack([np.asarray(z, float), np.asarray(y, float)], -1)).reshape(np.shape(z))
    ins = poly([(-.640, .112), (-.634, .158), (-.585, .180), (.028, .2225), (.046, .204), (-.020, .026), (-.16, .031), (-.575, .049), (-.630, .068)], [.02, .02, .03, .02, .03, .03, 0, .03, .02], 3); on_card(c, D, X, ins, .0035, .006, .002, 'cloth', holes=[(rect(.114, .056, .014, 3, -.535, .1175), .002, .0005)])
    c.add(D+'.Hard', tube(np.stack([X(ins[:, 0], ins[:, 1])-.002, ins[:, 1], ins[:, 0]], 1), .0055, 6, (1, 0, 0), closed=True), (50, 51, 55)); h = Fr.look((.7405, .1175, -.535), (-1, 0, 0)); door_handle(c, D, h, .108, .050, flipx=-1)
    tweeter(c, D, Fr.look((X(-.677, .176)-.001, .176, -.677), (-1, 0, 0)), .023); w = poly([(-.764, -.150), (-.764, -.088), (-.36, -.083), (-.335, -.094), (-.365, -.148)], [.014, .02, .03, .03, .03], 4); on_card(c, D, X, w, .0025, .005, .0015, None, 'Hard', (33, 34, 37), nx=14, ny=3)   # the pocket's floor, a shade darker, with a clean round edge
    g = poly([(-.754, -.143), (-.752, -.110), (-.705, -.094), (-.520, -.097), (-.585, -.140), (-.65, -.144)], [.010, .012, .016, .025, .02, .01], 3); on_card(c, D, X, g, .0100, .010, .0035, 'mesh', col=(255, 255, 255))
    k = rect(.46, .058, .020, 3, -.565, -.226); on_card(c, D, X, k, .0025, .004, .0015, None, 'Hard', (30, 30, 34), nx=8, ny=1); l = Fr.look((X(-.255, -.238)-.0005, -.238, -.255), (-1, 0, 0)); bezel(c, D+'.Hard', l, rect(.072, .030, .005, 2), .004, .0025, .006); c.add(D+'.Detail', disc(rect(.071, .029, .005, 2), .0018), fr=l, sw='lamp')
    # on top of the armrest: the gloss switch plate, then the hollow to pull the door shut
    f = lambda z, dz=0: Fr.look((.694, yA(z)+.0020+dz, z), (-.02, 1, (yA(z-.08)-yA(z+.08))/.16), (0, 0, -1)); n, w, L = ('win4', .044, .092) if s > 0 else ('win1', .034, .062); o = poly([(-.030, -.105), (.030, -.105), (.030, .075), (.016, .118), (-.030, .118)], [.006, .006, .02, .012, .006], 3); q = f(-.50); c.add(D+'.Detail', plate(o, .006, .002), fr=q.at(0, 0, .0035), sw='gloss')
    u = c.sheet.uv[n]; pc = plate(rect(w, L, .002, 1), .002, .0006, uvbox=(-w/2, -L/2, w/2, L/2, *u)); c.add(D+'.Detail', pc, fr=q.at(0, -.015, .0050), keep=True); W, H = c.sheet.size_m[n]
    for x, y in ([(-8.5, 40), (8.5, 40), (-8.5, 70), (8.5, 70)] if s > 0 else [(0, 40)]):
        x0, y0 = W*500+x-7.4, y-11; b = (u[0]+x0/(W*1000)*(u[2]-u[0]), u[3]-(y0+22)/(H*1000)*(u[3]-u[1]), u[0]+(x0+14.8)/(W*1000)*(u[2]-u[0]), u[3]-y0/(H*1000)*(u[3]-u[1])); g = key(.0142, .0215, .005, .0015, b); V = g[0].copy(); V[:, 2] += np.where(V[:, 2] > -.004, (V[:, 1]/.011)*-.0014, 0); c.add(D+'.Detail', shift((V, g[1], g[2]), x/1000, H/2-y/1000-.015, .0075), fr=q, keep=True)
    r = f(-.285); bezel(c, D+'.Hard', r.at(.003, 0, -.0005), rect(.044, .098, .016, 4), .007, .004, .034, taper=.005)
    inward(c, n0, s); keep_old(c, car, 'DR' if s*c.side > 0 else 'DL', .757); c.m = 1
def reardoor(c, car, s):
    """The back doors: everything in one part with the picture (nobody sits there to look at the grain)."""
    n0 = len(c.L); c.m = s; D = 'Door_R2' if s*c.side > 0 else 'Door_L2'; zend = curve([-.30, -.26, -.2, -.1, 0, .1, .2, .25], [.60, .66, .72, .80, .885, .965, .99, 1.02]); yA = lambda z: float(np.interp(z, [.2, .36, .5, .7, .82], [.018, .0135, .0095, .0055, -.004])); r0 = lambda z: smooth(.165, .26, z)
    def prof(z):
        r, y = r0(z), yA(z); q = [(.764, .245), (.752, .240), (.743, .228), (.740, .205), (.741, .13), (.741, y+.02), (.735, y+.006), (.652, y+.001), (.644, y-.010), (.6425, y-.030), (.650, y-.048)]; q = [(a+(.744-a)*(1-r) if b < .03 else a, b) for a, b in q]; x1 = .744-(.744-.6425)*r; r *= smooth(.30, .37, z)*smooth(.655, .60, z); q += [(x1+.036*r, y-.062), (x1+.036*r, -.15), (x1+.02*r, -.172), (x1, -.19), (x1, -.25), (x1+.02, -.278), (.742, -.29)]; return q
    T = np.r_[0, .02, .05, .09, .15, .25, .36, .48, .6, .72, .82, .9, .96, 1.]; G = []
    for t in T:
        row = []
        for i in range(18):
            z = .165+t*.7; x, y = prof(z)[i]; ze = float(zend(y)); z2 = .146+(ze-.146)*t; x, y = prof(.165+t*(.8 if y > .02 else .62))[i]; back = smooth(.94, 1., t); row.append([x+(.744-x)*back-.012*(t < .01) if x < .744 else x, y, z2])
        G.append(row)
    g = flip(grid(np.array(G))); c.add(D+'.Detail', g, sw='vinyl', crease=55); ins = poly([(.268, .122), (.272, .160), (.955, .217), (.948, .15), (.868, .030), (.76, .022), (.287, .074)], [.02, .02, .02, .03, .04, .03, .03], 3); X = lambda z, y: np.full(np.shape(z), .7405); on_card(c, D, X, ins, .0035, .006, .002, 'cloth', nx=3, ny=2); c.add(D+'.Detail', tube(np.c_[np.full(len(ins), .7393), ins[:, 1], ins[:, 0]], .0060, 4, (1, 0, 0), closed=True), sw='dark')
    f = Fr.look((.737, .118, .365), (-1, 0, 0)); o = rect(.112, .054, .014, 3); c.add(D+'.Detail', plate(inset(o, -.006), .008, .003, [(o, .004, .001)]), fr=f.at(0, 0, .004), sw='dark'); c.add(D+'.Detail', recess(o, .007, .002), fr=f.at(0, 0, 0), sw='black'); n = np.linspace(-1, 1, 5); c.add(D+'.Detail', sweep(f(np.stack([-.012+n*.036, np.full(5, -.005), .004*np.cos(n*1.4)-.001], 1)), rect(.006, .016), f.y), sw='chrome')
    m = poly([(.20, -.155), (.20, -.075), (.24, -.052), (.46, -.075), (.40, -.15)], [.01, .01, .01, .03, .02], 3); on_card(c, D, lambda z, y: np.full(np.shape(z), .676), m, .004, .008, .002, 'mesh', nx=1, ny=1); inward(c, n0, s); keep_old(c, car, 'DR2' if s*c.side > 0 else 'DL2', .757); c.m = 1
