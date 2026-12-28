"""The one picture of the lexis_lx570 inside: dials, centre panel, clock, keys, striped dark wood, holed red leather, thread. Millimetres. Nothing here is a maker's word or a code."""
from lexis_lx570_base import *
KEYC = (30, 31, 33)
def fft_noise(n, m, fx, fy, seed):
    """Soft noise that repeats at its edges; fx, fy = how fine it is along x and y (waves per picture)."""
    w = np.random.default_rng(seed).normal(size=(n, m)); X = np.fft.fftfreq(m)*m; Y = (np.fft.fftfreq(n)*n)[:, None]; q = np.real(np.fft.ifft2(np.fft.fft2(w)*np.exp(-(X/fx)**2-(Y/fy)**2))); return q/q.std()
def paint(p, a): p.I[0] = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0])
def woodpic(p):
    """Ebony: dark, with fine red-brown stripes along x that wander and fade; a piece of 100 x 40 mm, twice each way."""
    w, h = p.I[0].size; W, H = w//8, h//8; wob = fft_noise(H, W, 1.6, 2.2, 3)*.9; yy = np.arange(H)[:, None]+wob*H/40; line_ = fft_noise(1, 256, 24, 1, 11)[0]; s = np.interp(yy % H, np.linspace(0, H, 257), np.r_[line_, line_[0]]); s = s*(.70+.30*fft_noise(H, W, 3, 6, 7)); fine = fft_noise(H, W, 5, 40, 5)
    t = np.clip(.42+.42*s+.07*fine, 0, 1)[..., None]; a = np.tile(A(16, 11, 10)*(1-t)+A(68, 41, 32)*t, (2, 2, 1)); paint(p, np.asarray(Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)).astype(float))
def perfpic(p):
    """Cabernet leather with small holes in shifted rows, 4 mm apart, and the soft grain of the skin; 60 x 60 mm, repeats."""
    w, h = p.I[0].size; g = np.asarray(Image.fromarray((fft_noise(h//4, w//4, 30, 30, 2)).astype(np.float32)).resize((w, h), Image.BICUBIC)); c = np.asarray(Image.fromarray((fft_noise(h//4, w//4, 3, 3, 9)).astype(np.float32)).resize((w, h), Image.BICUBIC)); a = A(151, 50, 36)*(1+.035*g)[..., None]
    x, y = np.meshgrid((np.arange(w)+.5)/w*60, (np.arange(h)+.5)/h*60); d = np.minimum(np.hypot((x+2) % 4-2, (y+2) % 4-2), np.hypot(x % 4-2, y % 4-2)); a = a*(1-.50*np.clip((.80-d)/.45, 0, 1))[..., None]; paint(p, a)
def stitch(base, th, two=False):
    """A sewn joint: a dark fold and thread beside it, 100 x 9.4 mm."""
    def d(p):
        p.box(0, 0, p.w, p.h, base, .60); p.box(0, 4.3, p.w, 5.1, tuple(int(i*.42) for i in base), .7)
        for y in ((2.1, 7.3) if two else (2.4,)): [p.line([(x+.8, y), (x+4.7, y+.15)], 1.0, th, .7) for x in np.arange(0, 100, 5.5556)]
    return d
def satin(p, x0, y0, x1, y1, r=1.):
    p.box(x0, y0, x1, y1, (150, 149, 146), .30, 1, rad=r); p.soft(x0+.6, y0+.3, x1-.6, y0+(y1-y0)*.35, (206, 204, 200), .8, .8)
def btn(p, x, y, w, h, t=None, size=2.7, ic=None, col=KEYC, fg=WHITE_, font='narrow'):
    p.box(x-.4, y-.4, x+w+.4, y+h+.4, (8, 8, 9), .5, rad=1.); p.box(x, y, x+w, y+h, col, .42, rad=.8); p.line([(x+.8, y+.35), (x+w-.8, y+.35)], .3, tuple(min(255, int(i*1.8)) for i in col))
    if t: p.text(x+w/2, y+h/2, t, size, fg, font)
    if ic: icon(p, ic, x+w/2, y+h/2, min(h*.6, w*.5), fg, .45)
# ---- the dials: 384 x 132 mm
DR = (-84., 78.); RY0 = 68.; RR = (45., 53.)                                                  # middles (from the picture's middle), radius: revs, speed
SMALL = [(-151, 47), (-151, 91), (150.5, 47), (150.5, 91)]; SR = 19.5
ANG = (lambda v: -133+v*266/7, lambda v: -133+v*266/260)
def dials(p):
    p.box(0, 0, p.w, p.h, (7, 7, 8), .5); M = p.w/2; F = (214, 218, 222)
    for i, (dx, R) in enumerate(zip(DR, RR)):
        x, y = M+dx, RY0; p.dot(x, y, R+1.2, (4, 4, 5), .5); p.dot(x, y, R, (92, 93, 95), .30, 1); p.ring(x, y, R, .8, (196, 197, 199), .24, 1); p.dot(x, y, R-6.2, (238, 240, 242), .4); p.dot(x, y, R-7.6, (15, 15, 17), .42)
        for k, a in enumerate(np.linspace(R-9, 9, 13)): p.ring(x, y, a, .5, (21, 21, 23) if k % 2 else (18, 18, 20))
        p.soft(x-R*.55, y-R*.72, x+R*.1, y-R*.45, (40, 40, 43), 6, .7); a_ = ANG[i]
        for v in (np.arange(0, 7.01, .5) if i == 0 else np.arange(0, 261, 10)):
            t = np.radians(a_(v)); d = A(np.sin(t), -np.cos(t)); big = v == int(v) if i == 0 else v % 20 == 0; p.line([A(x, y)+d*(R-.4), A(x, y)+d*(R-(6.4 if big else 4.2))], 1.1 if big else .6, (16, 16, 18), .5, 0)
        for v in (range(8) if i == 0 else range(0, 261, 20)): t = np.radians(a_(v)); r = R-(13.2 if i == 0 else 13.6); p.text(x+np.sin(t)*r, y-np.cos(t)*r, str(v), 6.2 if i == 0 else 5.0, F, 'din')
        if i == 0: p.arc(x, y, R-7.0, a_(6), a_(7), 1.6, (226, 34, 30)); p.text(x, y+20, 'x1000', 2.7, F, 'din'); p.text(x, y+24.4, 'r/min', 2.7, F, 'din')
        else: p.text(x, y+25, 'km/h', 3.2, F, 'din')
        p.arc(x, y, R-.2, 146, 214, 13.5, (7, 7, 8), .5, 0)
    # the display between the two
    X = M-3.; p.box(X-24, 24, X+24, 96, (10, 11, 13), .14, rad=2); p.frame(X-24, 24, X+24, 96, .5, (44, 46, 50), rad=2); icon(p, 'car', X, 44, 17, (150, 156, 164), .7); p.line([(X-20, 58), (X+20, 58)], .35, (90, 96, 104)); p.text(X-19, 65, 'ECO', 3.4, (92, 200, 120), 'din', 'lm'); p.text(X+19, 65, '14.2', 3.6, F, 'din', 'rm'); p.line([(X-20, 72), (X+20, 72)], .35, (90, 96, 104))
    p.text(X-19, 80, 'D', 7.2, F, 'din', 'lm'); p.text(X+19, 80, '24°C', 4.2, F, 'din', 'rm'); p.text(X-19, 90.5, 'ODO', 2.6, (170, 174, 180), 'din', 'lm'); p.text(X+19, 90.5, '4357 km', 3.7, F, 'din', 'rm')
    # four small ones, two on each side
    for j, ((dx, y), (lo, hi, ic)) in enumerate(zip(SMALL, (('C', 'H', 'temp'), ('L', 'H', None), ('9', '19', None), ('E', 'F', 'pump')))):
        x = M+dx; p.dot(x, y, SR+.8, (74, 75, 78), .34, 1); p.dot(x, y, SR-.2, (13, 13, 15), .42)
        for q in np.linspace(-52, 52, 7): t = np.radians((-90 if j < 2 else 90)+q); d = A(np.sin(t), -np.cos(t)); big = abs(abs(q)-52) < 1 or abs(q) < 1; p.line([A(x, y)+d*(SR-1.4), A(x, y)+d*(SR-(5.6 if big else 3.6))], .9 if big else .55, F)
        s = 1 if j < 2 else -1; p.text(x+s*2.5, y+12.6, lo, 4.2, F, 'din'); p.text(x+s*2.5, y-12.6, hi, 4.2, F, 'din')
        if ic: icon(p, ic, x+s*9.5, y, 6.5, F)
        elif j == 1: p.box(x+6, y-1.4, x+12.5, y+2.4, F); p.line([(x+12.5, y), (x+15.4, y-2.2)], .8, F)
        else: p.frame(x-14.5, y-2.2, x-7.5, y+2.4, .7, F); p.line([(x-13.4, y-3.2), (x-12, y-3.2)], .9, F); p.line([(x-10, y-3.2), (x-8.6, y-3.2)], .9, F)
        if j in (1, 2): t = np.radians((-90 if j < 2 else 90)+(-6 if j == 1 else 8)); d = A(np.sin(t), -np.cos(t)); p.line([A(x, y)-d*2, A(x, y)+d*(SR-4.6)], 1.2, (244, 246, 248)); p.dot(x, y, 3.6, (22, 22, 24), .4)
