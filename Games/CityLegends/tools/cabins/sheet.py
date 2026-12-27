"""The one picture of a cabin (1024): dials, radio, climate, clock, switches, cloth, chrome. Drawn four times too big in millimetres, then made small.
Three pictures come out: colour, roughness, metalness. s.put('radio', 178, 100, draw) reserves room; s.uv['radio'] = (u0, v0, u1, v1), v up.
Plain colours are swatches: s.sw('chrome') = one point of the picture. No maker's marks, no app pictures, no QR, bar or dot codes, links, handles or phone numbers, not even tiny
(house rule): a label is a few plain lines. The swatches are one plain strip from dark to light at the lower right, so that they never look like a code."""
import numpy as np, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
SS = 4; WF = 'C:/Windows/Fonts/'
FONT = dict(plain='arial.ttf', bold='arialbd.ttf', narrow='framd.ttf', din='bahnschrift.ttf', dig='consolab.ttf')
SWATCH = dict(chrome=((214, 216, 220), .16, 1), satin=((150, 151, 154), .38, 1), dark=((22, 22, 24), .55, 0), black=((9, 9, 10), .5, 0), gloss=((12, 12, 14), .12, 0), rubber=((26, 26, 28), .85, 0), red=((176, 24, 22), .4, 0),
    amber=((255, 118, 34), .5, 0), white=((226, 226, 222), .5, 0), green=((90, 230, 80), .4, 0), key=((38, 39, 43), .55, 0), grey=((92, 93, 97), .6, 0), needle=((255, 92, 26), .5, 0), lamp=((214, 208, 190), .3, 0), orange=((214, 96, 30), .6, 0), graphite=((58, 57, 56), .16, 0), needlered=((236, 44, 28), .5, 0), vinyl=((48, 49, 53), .68, 0), glass=((9, 10, 11), .10, 0), mirror=((150, 158, 166), .06, 1))
class Pen:
    """Draws on one piece, in millimetres from its upper left corner."""
    def __init__(s, w, h, k, col, r, m):
        s.k = k*SS; s.w, s.h = w, h; q = (max(1, round(w*s.k)), max(1, round(h*s.k))); s.I = [Image.new('RGB', q, tuple(col)), Image.new('L', q, int(r*255)), Image.new('L', q, int(m*255))]; s.D = [ImageDraw.Draw(i) for i in s.I]
    def _all(s, f, col, r, m):
        for d, c in zip(s.D, (None if col is None else tuple(int(x) for x in col), None if r is None else int(r*255), None if m is None else int(m*255))):
            if c is not None: f(d, c)
    def box(s, x0, y0, x1, y1, col=None, r=None, m=None, rad=0): k = s.k; s._all(lambda d, c: d.rounded_rectangle([x0*k, y0*k, x1*k, y1*k], rad*k, fill=c), col, r, m)
    def frame(s, x0, y0, x1, y1, w, col=None, r=None, m=None, rad=0): k = s.k; s._all(lambda d, c: d.rounded_rectangle([x0*k, y0*k, x1*k, y1*k], rad*k, outline=c, width=max(1, round(w*k))), col, r, m)
    def dot(s, x, y, R, col=None, r=None, m=None): k = s.k; s._all(lambda d, c: d.ellipse([(x-R)*k, (y-R)*k, (x+R)*k, (y+R)*k], fill=c), col, r, m)
    def ring(s, x, y, R, w, col=None, r=None, m=None): k = s.k; s._all(lambda d, c: d.ellipse([(x-R)*k, (y-R)*k, (x+R)*k, (y+R)*k], outline=c, width=max(1, round(w*k))), col, r, m)
    def arc(s, x, y, R, a0, a1, w, col=None, r=None, m=None):
        """Angles like a dial: degrees clockwise from straight up."""
        t = np.radians(np.linspace(a0, a1, max(3, int(abs(a1-a0)/2)+2))); s.line(np.stack([x+np.sin(t)*R, y-np.cos(t)*R], 1), w, col, r, m)
    def line(s, P, w, col=None, r=None, m=None): k = s.k; q = [(float(x)*k, float(y)*k) for x, y in P]; s._all(lambda d, c: d.line(q, fill=c, width=max(1, round(w*k)), joint='curve'), col, r, m)
    def poly(s, P, col=None, r=None, m=None): k = s.k; q = [(float(x)*k, float(y)*k) for x, y in P]; s._all(lambda d, c: d.polygon(q, fill=c), col, r, m)
    def text(s, x, y, t, h, col, font='plain', anchor='mm'): s.D[0].text((x*s.k, y*s.k), t, fill=tuple(col), font=ImageFont.truetype(WF+FONT[font], max(4, round(h*s.k*1.38))), anchor=anchor)
    def soft(s, x0, y0, x1, y1, col, blur, a=1., rad=0):
        """A soft glow or shadow."""
        k = s.k; M = Image.new('L', s.I[0].size, 0); ImageDraw.Draw(M).rounded_rectangle([x0*k, y0*k, x1*k, y1*k], rad*k, fill=int(255*a)); M = M.filter(ImageFilter.GaussianBlur(blur*k)); s.I[0].paste(Image.new('RGB', s.I[0].size, tuple(col)), (0, 0), M); s.D[0] = ImageDraw.Draw(s.I[0])
class Sheet:
    def __init__(s, size=1024): s.n = size; s.items = []; s.uv = {}; s.size_m = {}; s.sws = {}; s.done = False
    def put(s, name, w, h, draw, k=2., col=(20, 20, 22), r=.5, m=0): p = Pen(w, h, k, col, r, m); draw(p); s.size_m[name] = (w/1000, h/1000); s.items.append((name, max(4, round(w*k)), max(4, round(h*k)), p.I)); return s
    def pack(s):
        """Shelves, tallest first, two pixels of its own edge around every piece."""
        s.out = [Image.new('RGB', (s.n,)*2, (20, 20, 22)), Image.new('L', (s.n,)*2, 128), Image.new('L', (s.n,)*2, 0)]; x = y = 0; row = 0; E = 2
        SW = sorted(SWATCH.items(), key=lambda q: (q[1][2], sum(q[1][0]))); free = s.n-12*len(SW)
        for i, (k, (c, r, m)) in enumerate(SW):
            X, Y = s.n-12, s.n-(i+1)*12
            for o, v in zip(s.out, (c, int(r*255), int(m*255))): o.paste(v, (X, Y, X+12, Y+12))
            s.sws[k] = ((X+6)/s.n, 1-(Y+6)/s.n)
        for name, w, h, I in sorted(s.items, key=lambda i: -i[2]):
            if x+w+2*E > s.n-(14 if y+h+2*E > free else 0): x, y, row = 0, y+row, 0
            if y+h+2*E > s.n: raise SystemExit('the picture is full at '+name)
            for o, im in zip(s.out, I):
                im = im.resize((w, h), Image.LANCZOS if o is s.out[0] else Image.BOX)
                for d in (2, 1): o.paste(im.resize((w+2*d, h+2*d)), (x+E-d, y+E-d))
                o.paste(im, (x+E, y+E))
            s.uv[name] = ((x+E+.5)/s.n, 1-(y+E+h-.5)/s.n, (x+E+w-.5)/s.n, 1-(y+E+.5)/s.n); x += w+2*E; row = max(row, h+2*E)
        s.used = (y+row)/s.n; s.done = True; return s
    def sw(s, k): return s.sws[k]
    def save(s, stem):
        for o, t in zip(s.out, ('c', 'r', 'm')): o.save(stem+'_'+t+'.png', optimize=True)
        return [stem+'_'+t+'.png' for t in 'crm']

# ---------------------------------------------------------------- drawings every car can use
ORANGE = (255, 128, 44); LIT = (226, 228, 226); DIMW = (168, 170, 172)
def cloth(base=(41, 44, 58), line=(74, 80, 104), dark=(30, 32, 44), cell=52, seed=3, style='angles'):
    """Velour with a fine drawn pattern. angles = bundles of thin lines in crossing directions (90s Japan), ribs = plain ribs, plain = nothing."""
    def draw(p):
        g = np.random.default_rng(seed); W, H = p.w, p.h
        p.box(0, 0, W, H, base)
        if style == 'angles':
            sp = cell*.115                                                                   # bundles of dark lines in three directions, each lying over the one before, some bent round a corner
            for gx, gy, way in g.permutation([(x+(i % 2)*cell*.35, y, (i+j+i//2) % 3) for i, y in enumerate(np.arange(-cell*.5, H+cell*.5, cell*.52)) for j, x in enumerate(np.arange(-cell*.5, W+cell*.5, cell*.70))]):      # neighbours never run the same way: many lines side by side look like a barcode to the picture check
                a = np.radians((0, 57, -57)[int(way)]); n = g.integers(3, 6); L = cell*g.uniform(.9, 1.45); u, v = np.array([np.cos(a), np.sin(a)]), np.array([-np.sin(a), np.cos(a)]); o = np.array([gx, gy])+g.uniform(-.12, .12, 2)*cell; bend = np.radians(g.choice([-57, 57, 114, -114])); w = np.array([np.cos(a+bend), np.sin(a+bend)]); q = L*g.uniform(.3, .6)*(g.random() < .6); bg = np.array(base)*g.uniform(.92, 1.06)
                p.poly([o-u*L/2-v*sp*.6, o+u*L/2-v*sp*.6, o+u*L/2+v*(n-.4)*sp, o-u*L/2+v*(n-.4)*sp], bg)
                if q: k = o+u*L/2; p.poly([k-v*sp*.6, k-v*sp*.6+w*q, k+v*(n-.4)*sp-u*(n-.4)*sp*.9+w*(q-(n-.4)*sp), k+v*(n-.4)*sp-u*(n-.4)*sp*.9], bg)      # the bent leg covers what lies under it too: crossing lines turn into dots
                for i in range(n):
                    f = .72+.28*g.random(); col = np.array(base)*(1-f)+np.array(line)*f; c = o+v*sp*i; e = c+u*(L/2-i*sp*.9); p.line([c-u*L/2, e]+([e+w*(q-i*sp)] if q > i*sp*1.5 else []), sp*.44, col)
        elif style == 'ribs':
            for x in np.arange(0, W, 9): p.box(x, 0, x+1.6, H, dark); p.box(x+1.6, 0, x+3, H, line)
        a = np.asarray(p.I[0]).astype(float); n = g.normal(0, 1, (int(H*2), int(W*2))); n = np.asarray(Image.fromarray(n.astype(np.float32)).resize(p.I[0].size, Image.BICUBIC)); lo = np.asarray(Image.fromarray(g.normal(0, 1, (int(H/16)+2, int(W/16)+2)).astype(np.float32)).resize(p.I[0].size, Image.BICUBIC)); p.I[0] = Image.fromarray(np.clip(a*(1+.07*n[..., None]+.05*lo[..., None]), 0, 255).astype(np.uint8))
    return draw
def dial(p, x, y, R, a0, a1, steps, minor, names, col=ORANGE, size=None, red=None, inside=.72, w=.55, font='din'):
    """Ticks and numbers of a round gauge: steps = big ticks, minor = small ones between two of them."""
    n = steps*minor
    for i in range(n+1):
        big = i % minor == 0; a = np.radians(a0+(a1-a0)*i/n); c = (255, 40, 30) if red is not None and i/minor >= red-1e-6 else col; d = np.array([np.sin(a), -np.cos(a)]); o = np.array([x, y]); p.line([o+d*R, o+d*R*(.86 if big else .92)], w*(1.7 if big else 1), c)
    for i, t in enumerate(names):
        if t is None: continue
        a = np.radians(a0+(a1-a0)*i/(len(names)-1)); c = (255, 60, 44) if red is not None and i >= red else col; p.text(x+np.sin(a)*R*inside, y-np.cos(a)*R*inside, str(t), size or R*.17, c, font)
def icon(p, kind, x, y, s, col=LIT, w=None):
    """Small signs as on real switches, s = size in mm."""
    w = w or s*.09; L = lambda *q: p.line([(x+a*s, y+b*s) for a, b in q], w, col)
    if kind == 'hazard': L((-.5, .4), (0, -.45), (.5, .4), (-.5, .4)); L((-.24, .24), (0, -.16), (.24, .24), (-.24, .24))
    elif kind == 'fan':
        for a in range(4): t = a*np.pi/2+.4; p.poly([(x, y), (x+np.cos(t)*s*.45, y+np.sin(t)*s*.45), (x+np.cos(t+.75)*s*.42, y+np.sin(t+.75)*s*.42)], col)
    elif kind == 'front': L((-.5, .2), (-.38, -.25), (.38, -.25), (.5, .2), (-.5, .2)); [L((a, .5), (a+.06, .3), (a-.05, .1), (a, -.08)) for a in (-.2, 0, .2)]
    elif kind == 'rear': L((-.45, -.25), (.45, -.25), (.45, .25), (-.45, .25), (-.45, -.25)); [L((a, .5), (a+.06, .25), (a-.05, .05), (a, -.12)) for a in (-.2, 0, .2)]
    elif kind == 'car': L((-.5, .18), (-.5, 0), (-.3, -.05), (-.16, -.25), (.18, -.25), (.34, -.02), (.5, .03), (.5, .18), (-.5, .18))
    elif kind == 'recirc': icon(p, 'car', x, y, s, col, w); L((-.12, .02), (.12, .02), (.12, -.1), (-.06, -.1))
    elif kind == 'wiper': L((-.45, .3), (-.35, -.3), (.35, -.3), (.45, .3)); L((0, .3), (.22, -.12))
    elif kind == 'beam': p.arc(x-.05*s, y, .28*s, 0, 180, w, col); L((-.05, -.28), (-.05, .28)); [L((-.5, b), (-.18, b)) for b in (-.2, 0, .2)]
    elif kind == 'left': p.poly([(x-.45*s, y), (x, y-.36*s), (x, y+.36*s)], col)
    elif kind == 'right': p.poly([(x+.45*s, y), (x, y-.36*s), (x, y+.36*s)], col)
    elif kind == 'up': p.poly([(x, y-.4*s), (x-.36*s, y+.2*s), (x+.36*s, y+.2*s)], col)
    elif kind == 'down': p.poly([(x, y+.4*s), (x-.36*s, y-.2*s), (x+.36*s, y-.2*s)], col)
    elif kind == 'pump': p.box(x-.3*s, y-.4*s, x+.12*s, y+.42*s, col); p.box(x-.2*s, y-.3*s, x+.02*s, y-.08*s, (8, 8, 9)); L((.12, .1), (.3, .1), (.3, -.2), (.14, -.36))
    elif kind == 'temp': L((0, -.45), (0, .1)); p.dot(x, y+.18*s, .13*s, col); [L((0, b), (.2, b)) for b in (-.38, -.2, -.02)]; L((-.4, .42), (-.2, .32), (0, .42), (.2, .32), (.4, .42))
    elif kind == 'window': L((-.35, .35), (-.35, -.3), (.1, -.35), (.38, .05), (.38, .35), (-.35, .35))
    elif kind == 'lock': p.box(x-.28*s, y-.05*s, x+.28*s, y+.4*s, col); p.arc(x, y-.05*s, .2*s, -90, 90, w, col)
    elif kind == 'cig': p.box(x-.42*s, y+.02*s, x+.28*s, y+.16*s, col); L((.36, .1), (.36, -.1), (.24, -.2), (.28, -.4))
    elif kind == 'face': p.dot(x-.05*s, y-.3*s, .13*s, col); L((-.05, -.15), (-.08, .2), (.26, .2), (.3, .48)); L((-.5, -.05), (-.2, -.05)); L((-.3, -.14), (-.2, -.05), (-.3, .04))
def seg7(p, x, y, t, h, col, w=.16, gap=.28, off=None):
    """Digits like a real little display, h high, x = left edge; ':' and '.' take less room."""
    S = dict(zip('0123456789-', ('abcdef', 'bc', 'abged', 'abgcd', 'fgbc', 'afgcd', 'afgedc', 'abc', 'abcdefg', 'abcdfg', 'g'))); W = h*.5
    for ch in t:
        if ch in ':.': [p.dot(x+h*.06, y+h*b, h*w*.55, col) for b in ((.3, .7) if ch == ':' else (.96,))]; x += h*.26; continue
        q = dict(a=((0, 0), (W, 0)), b=((W, 0), (W, h/2)), c=((W, h/2), (W, h)), d=((0, h), (W, h)), e=((0, h/2), (0, h)), f=((0, 0), (0, h/2)), g=((0, h/2), (W, h/2)))
        for k, (a, b) in q.items():
            on = k in S.get(ch, ''); a, b = np.array(a), np.array(b); e = (b-a)/np.linalg.norm(b-a)*h*w*.42
            if on or off: p.line([a+e+[x, y], b-e+[x, y]], h*w, col if on else off)
        x += W+h*gap
    return x
