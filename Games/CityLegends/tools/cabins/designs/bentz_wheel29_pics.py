"""The picture of the Bentz wheels (29 Dec 2026): cushion leather with the horn marks pressed in, our round badge "Tri-Star Silber", holed leather or suede, sewing, satin silver, small silver keys, the key signs.
One patch 'whl' of the car's sheet; PLACE says where each piece lies in it (pixels of the finished picture). No maker's marks, no lettering except AIRBAG."""
from kit import *
from scipy.ndimage import gaussian_filter as gf
Q = 4                                                                                        # drawn four times too big, like everything on the sheet
def noise(h, w, s, seed): n = gf(np.random.default_rng(seed).normal(size=(h, w)), s, mode='wrap'); return n/n.std()
def lines(h, w, k, L, width):
    """A soft mask (0..1) of drawn lines; L = lists of (x, y) in mm, k = pixels a mm."""
    I = Image.new('L', (w, h), 0); D = ImageDraw.Draw(I)
    for P in L: D.line([(x*k, y*k) for x, y in P], fill=255, width=max(1, round(width*k)), joint='curve')
    return np.asarray(I, float)/255
def pebble(h, w, k, seed, much=.10):
    """Leather grain lit from above."""
    n = noise(h, w, .30*k, seed)-.8*noise(h, w, .75*k, seed+1); n /= n.std(); d = np.roll(n, -max(1, round(.10*k)), 0)-np.roll(n, max(1, round(.10*k)), 0); d /= d.std(); return 1+much*np.clip(d, -2, 2)*.6+much*.35*np.clip(n, -2, 1), n
def cushion(hw, hh, col=(47, 47, 49), horn=None, word=None, word_y=0, seed=3):
    """The right half (mirrored by the triangles), hw x hh mm from the middle of the top edge."""
    def d(h, w):
        k = h/hh; v, n = pebble(h, w, k, seed, .13); y, x = np.mgrid[:h, :w]/k; v = v*(1+.36*np.exp(-((y-.13*hh)/(.13*hh))**2)-.16*np.clip((y/hh-.5)/.5, 0, 1)); r = np.clip(.47-.03*n, .35, .6); m = np.zeros((h, w))
        if horn:
            X, Y = horn; e = np.linspace(0, 2*pi, 24); m = lines(h, w, k, [[(X+a, Y+b) for a, b in ((-6.4, -3.4), (-3.2, -.9), (6.2, -.9), (6.2, .7), (-3.2, .9), (-6.4, 3.4), (-6.4, -3.4))], [(X+.8+3.1*np.cos(q), Y+1.4+2.1*np.sin(q)) for q in e]], .62)
        if word:                                                                             # half of a word that reads the same in a mirror does not exist: the word is drawn by the wheel itself as bars
            pass
        m = gf(m, .10*k); low = np.roll(m, round(.42*k), 0); v = v*(1-.50*m)+.24*np.clip(low-m, 0, 1); return v[..., None]*A(*col), r+.12*m, 0*m
    return d
def shield(s=1.): t = np.linspace(0, 1, 6)[1:]; R = [(-.36, .40), (-.36, -.02)]+[(-.36+.36*q**1.7, -.02-.46*q**.72) for q in t]; R = np.array(R); return np.r_[R, (R[:-1]*[-1, 1])[::-1]]*s        # counter-clockwise from the upper left, in parts of the badge's radius
SH = 1.32                                                                                    # the shield's size on the badge
def badge(h, w):
    """Laurel in silver on black; in the shield a black mountain with snow on white, three silver waves on black."""
    n = 900; X = lambda P: [(n/2+x*n/2, n/2-y*n/2) for x, y in P]; y, x = np.mgrid[:n, :n]; I = Image.new('L', (n, n), 0); D = ImageDraw.Draw(I)
    for s in (-1, 1):
        t = np.radians(np.linspace(-82, 48, 40)); D.line(X([(s*np.cos(a)*.79, np.sin(a)*.79) for a in t]), fill=190, width=9)
        for a in np.linspace(-72, 50, 8):
            for o in (-1, 1):
                q = rad(a); p = A(np.cos(q), np.sin(q))*.79; f = q+pi/2-o*.62; u, v = A(np.cos(f), np.sin(f)), A(-np.sin(f), np.cos(f)); e = np.linspace(0, 1, 9); L = .215; B = .046*np.sin(pi*e**.8); P = np.r_[[p+u*L*z+v*b for z, b in zip(e, B)], [p+u*L*z-v*b for z, b in zip(e[::-1], B[::-1])]]; D.polygon(X(P*[s, 1]), fill=255)
    m = gf(np.asarray(I, float)/255, 1.2); g = gf(m, 4.5); lit = np.clip((np.roll(g, -4, 0)-np.roll(g, 4, 0))*2.6, -1, 1); C = np.full((n, n, 3), 1.)*A(13, 13, 15); C = C*(1-m[..., None])+m[..., None]*np.clip(178+90*lit, 40, 245)[..., None]*A(.985, .99, 1.01)
    S = Image.new('RGB', (n, n), (226, 227, 229)); D = ImageDraw.Draw(S); D.rectangle([n/2, 0, n, n], fill=(16, 16, 18)); Y_ = lambda P: X(np.array(P)*1.32); D.polygon(Y_([(-.40, -.20), (-.25, .10), (-.19, .02), (-.085, .27), (0, .10), (0, -.6), (-.40, -.6)]), fill=(16, 16, 18)); D.polygon(Y_([(-.085, .27), (-.135, .15), (-.105, .165), (-.08, .115), (-.045, .165), (-.028, .158)]), fill=(232, 233, 235)); D.polygon(Y_([(-.25, .10), (-.285, .03), (-.255, .045), (-.232, .015), (-.215, .053)]), fill=(232, 233, 235))
    for y0 in (.22, .06, -.10): e = np.linspace(.035, .345, 40); D.line(Y_([(a, y0+.032*np.sin((a-.035)/.31*4*pi)) for a in e]), fill=(222, 224, 228), width=32, joint='curve')
    D.line(X([(0, .6), (0, -.7)]), fill=(150, 152, 156), width=9); M = Image.new('L', (n, n), 0); ImageDraw.Draw(M).polygon(X(shield(SH*1.03)), fill=255); M = np.asarray(M, float)[..., None]/255; Z = np.asarray(S, float)*(1.05-.16*(y/n))[..., None]; C = C*(1-M)+Z*M; met = m*.75*(1-M[..., 0]); r = .20+.12*m
    f = lambda a: np.asarray(Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).resize((w, h), Image.LANCZOS), float); return f(C), f(r*255)/255, f(met*255)/255
def holes(h, w):
    """Holed leather: a hole every 3.2 mm, rows set off by half; a tile of 32 mm."""
    k = w/32; y, x = (np.mgrid[:h, :w]+.5)/k; near = lambda a, o: (a-o+1.6) % 3.2-1.6; r = np.minimum(np.hypot(near(x, 0), near(y, 0)), np.hypot(near(x, 1.6), near(y, 1.6))); r2 = np.minimum(np.hypot(near(x, 0), near(y, .42)), np.hypot(near(x, 1.6), near(y, 2.02))); a = 1-smooth(.42, .66, r); b = (1-smooth(.62, .95, r2))*(1-a); n = noise(h, w, .22*k, 9); return ((1+.035*n)*(1-.80*a)+.38*b)[..., None]*A(40, 40, 42), np.clip(.50+.25*a, 0, 1), 0*a
def suede(h, w):
    """Suede: fine short hair, a little lighter and darker, no shine."""
    k = w/32; p = round(8*k); n = gf(np.random.default_rng(5).normal(size=(p, p)), (.22*k, .13*k), mode='wrap'); n /= n.std(); b = noise(p, p, .8*k, 6); T_ = lambda z: np.tile(z, (h//p+2, w//p+2))[:h, :w]; v = T_(1+.085*n+.018*b); return v[..., None]*A(80, 80, 83), T_(.93+0*n), 0*v
def sewing(col, base, kind='cross', period=5.):
    """40 x 9 mm: the seam where the two edges meet, thread over it. cross = a lattice of threads, side = short stitches left and right."""
    def d(h, w):
        k = w/40; y, x = (np.mgrid[:h, :w]+.5)/k; n = noise(h, w, .25*k, 4); C = ((1+.05*n)*(1-.62*np.exp(-((y-4.5)/.42)**2)-.12*np.exp(-((y-4.5)/2.)**2)))[..., None]*A(*base); p = period; L = []
        for i in range(-2, int(40/p)+3):
            if kind == 'cross': L += [[(i*p, 1.5), (i*p+p*.98, 7.5)], [(i*p, 7.5), (i*p+p*.98, 1.5)]]
            else: L += [[(i*p+.5, 2.7), (i*p+p*.72, 2.5)], [(i*p+.5, 6.3), (i*p+p*.72, 6.5)]]
        m = gf(lines(h, w, k, L, .78), .07*k); s = np.roll(m, round(.38*k), 0)*(1-m); g = gf(m, .20*k); lit = np.clip((np.roll(g, -1, 0)-np.roll(g, 1, 0))*3, -.5, .5); C = C*(1-.55*s[..., None]); C = C*(1-m[..., None])+m[..., None]*(1+lit)[..., None]*A(*col); return C, .55+.15*m, 0*m
    return d
def silver(h, w): n = noise(h, w, 2.2, 8); return (1+.012*n)[..., None]*A(224, 225, 228), .33+.02*n, np.full((h, w), .55)
def small(kind, dark=False):
    """A small key, 18 x 9 mm: the arrow back, or a mouth that speaks."""
    def d(h, w):
        k = w/18; C, r, m = silver(h, w); ink = A(66, 67, 70)
        if dark: C, r, m = np.full((h, w, 3), 1.)*A(36, 37, 40), np.full((h, w), .45), np.zeros((h, w)); ink = A(205, 206, 206)
        L = [[(12, 6.4), (12, 4.2), (6.6, 4.2)], [(8.4, 2.6), (6.4, 4.2), (8.4, 5.8)]] if kind == 'back' else [[(8.4, 2.0), (7.4, 3.6), (6.5, 4.6), (7.3, 5.0), (7.4, 6.6), (9.0, 6.9)]]+[[(10.2+i*1.3+np.cos(a)*(.6+i*.3)-.6, 5+np.sin(a)*(1.0+i*.75)) for a in np.linspace(-1.1, 1.1, 8)] for i in range(2)]
        q = gf(lines(h, w, k, L, .75), .06*k)[..., None]; return C*(1-q)+ink*q, r, m*(1-q[..., 0])
    return d
KQ = ([(2, 1), (48, 1), (34.2, 9.6), (15.8, 9.6)], [(2, 33), (48, 33), (34.2, 24.4), (15.8, 24.4)], [(1, 2.2), (1, 31.8), (14.6, 23.6), (14.6, 10.4)], [(49, 2.2), (49, 31.8), (35.4, 23.6), (35.4, 10.4)], [(16.2, 11.2), (33.8, 11.2), (33.8, 22.8), (16.2, 22.8)])     # the five keys on their 50 x 34 mm picture
def signs(kind):
    def d(p):
        W_ = (222, 223, 222); X, Y = 25, 17; p.box(0, 0, p.w, p.h, (9, 9, 10), .45)
        for q in KQ: p.poly(q, (37, 38, 41), .42); a, b = np.min(q, 0), np.max(q, 0)
        for x0, y0, x1, y1 in ((4, 1, 46, 1.9), (16.2, 11.2, 33.8, 12.0)): p.box(x0, y0, x1, y1, (54, 55, 59))
        if kind == 'L': p.text(X, Y, 'OK', 5.2, W_, 'plain'); [p.poly(q, W_) for q in ([(25, 3.0), (22.6, 7.2), (27.4, 7.2)], [(25, 31.2), (22.6, 27), (27.4, 27)], [(4.6, 17), (8.8, 14.6), (8.8, 19.4)], [(45.4, 17), (41.2, 14.6), (41.2, 19.4)])]
        else:
            p.box(22.6, 4.9, 27.4, 5.8, W_); p.box(24.55, 2.95, 25.45, 7.75, W_); p.box(22.6, 28.4, 27.4, 29.3, W_); p.line([(21.4, 15.3), (23.3, 15.3), (26.6, 12.7), (26.6, 21.3), (23.3, 18.7), (21.4, 18.7), (21.4, 15.3)], .7, W_); p.line([(20.6, 13.2), (29.2, 21.2)], .7, W_)
            p.arc(8, 19.4, 4.4, -62, 62, .75, W_); p.line([(4.1, 17.4), (4.0, 20.2), (6.3, 20.2), (6.3, 18.6), (9.7, 18.6), (9.7, 20.2), (12.0, 20.2), (11.9, 17.4)], .7, W_); p.arc(46.2, 21.6, 6.0, -82, -8, .75, W_); p.arc(46.2, 21.6, 4.0, -78, -12, .7, W_); p.line([(40.3, 20.8), (42.3, 21.2)], .9, W_); p.line([(45.4, 15.7), (45.8, 17.6)], .9, W_)
    return d
def patch(s, name, W, H, place):
    """Several drawings in one piece of the sheet: place = {name: (x, y, w, h, drawing)} in pixels of the finished picture (several pieces next to each other fill a gap the sheet's shelves leave open)."""
    def d(p):
        o = [np.zeros((H*Q, W*Q, 3)), np.full((H*Q, W*Q), .5), np.zeros((H*Q, W*Q))]
        for x, y, w, h, f in place.values():
            for a, b in zip(o, f(h*Q, w*Q)): a[y*Q:(y+h)*Q, x*Q:(x+w)*Q] = b
        for i, a in enumerate(o): p.I[i] = Image.fromarray(np.clip(a if i == 0 else a*255, 0, 255).astype(np.uint8))
    s.put(name, W, H, d, 1.); s.whl = {**getattr(s, 'whl', {}), **{k: (name, W, H, *v[:4]) for k, v in place.items()}}; return s
def one(s, name, w, h, drawing): return patch(s, 'w_'+name, w, h, {name: (0, 0, w, h, drawing)})
def uvbox(s, name, e=.75):
    """u0, v0, u1, v1 of one piece, e pixels in from its edge."""
    n, W, H, x, y, w, h = s.whl[name]; a, b, c, d = s.uv[n]; U = lambda q: a+q/W*(c-a); V = lambda q: d-q/H*(d-b); return U(x+e), V(y+h-e), U(x+w-e), V(y+e)
