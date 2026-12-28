"""Carbon roof, windscreen, rear window, fin, wipers' cowl stays the M4's. All on one sheet Z(x, y) that runs into the painted rails."""
from flank import *
from keep import comps, take
def top_field():
    d = []; r = resample(C['rail'], 160)
    for s in (1, -1): d += [(s*(x-.012), y, z-.0055, 6. if y < 1.66 else .03) for x, y, z in r]+[(s*x, y, z, 1.) for x, y, z in ((.35, 1.935, 1.0835), (.50, 1.897, 1.0812), (.60, 1.864, 1.0785))]
    mids = [(-.198, 1.3285), (-.10, 1.363), (0, 1.386), (.2, 1.4075), (.4, 1.4185), (.55, 1.4205), (.75, 1.4155), (.95, 1.401), (1.1, 1.378), (1.234, 1.3455), (1.40, 1.292), (1.60, 1.219), (1.80, 1.1435), (1.969, 1.0805)]; m = np.array(mids); ys = np.linspace(-.198, 1.969, 60); from scipy.interpolate import PchipInterpolator
    d += [(0, y, float(z), 4.) for y, z in zip(ys, PchipInterpolator(m[:, 0], m[:, 1])(ys))]
    P, N = take('SeeThrough_Window_B'); k = (N[:, :, 2].mean(1) > .3)&(P[:, :, 1].max(1) < -.15); q = P[k].reshape(-1, 3)
    P, N = take('Body_Trim3_B'); k = (N[:, :, 2].mean(1) > .3)&(P[:, :, 1].max(1) < -.3); q = np.concatenate([q, P[k].reshape(-1, 3)])
    d += [(x, y, z+.0165*np.clip((y+.9)/.7, 0, 1), 1.) for x, y, z in q if abs(x) < .62-.2*(y+.8)]
    F = Field(-.84, .84, .07, -.98, 2.06, .07); return F.fit(np.array(d), stiff=6e-5, tol=.006)
R = cached('top', top_field); FT = tops(R)
def down(d): return lambda q: (FT(q)[0]-FT(q)[1]*d, FT(q)[1])
RX = lambda y: np.interp(y, C['rail'][:, 1], C['rail'][:, 0]); XG = np.linspace(-.8, .8, 21); YG = np.arange(-.96, 2.05, .075)
wt = lambda x: -.198+.125*x*x; rt = lambda x: 1.235-.2*x*x; rb = lambda x: 1.972-.30*x*x
def between(y0, y1, inset, n=26):                # outline between two cross lines and the rails
    xs = lambda f, e: brent(lambda x: RX(f(x))-inset-x); a, b = xs(y0, 0), xs(y1, 0); s = np.linspace(1, 0, 10); t = np.linspace(y0(a), y1(b), n)[1:-1]; half = np.vstack([np.stack([a*(1-s), y0(a*(1-s))], 1), np.stack([RX(t)-inset, t], 1), np.stack([b*s, y1(b*s)], 1)]); m = half[1:-1][::-1]*[-1, 1]; return np.vstack([half, m])
def brent(f):
    from scipy.optimize import brentq; return brentq(f, .3, .8)
def build(B):
    roof = between(lambda x: wt(x)+.007, lambda x: rt(x)-.004, .0165); roof = grow(grow(roof, -.02), .02)
    panel(B, 'Body_Carbon_Roof', FT, roof, r=.003, depth=.020, gu=XG, gv=YG, seg=.05); panel(B, 'Body_JambCover', flip(down(.022)), grow(roof, .03), r=.0004, depth=0, gu=XG[::2], gv=YG[::2], seg=.1)
    y = np.linspace(wt(.55)+.01, rt(.55)-.0, 26)                                       # the black strip in the ditch between rail and roof
    x = RX(y)-.0095; P, n = down(.0035)(np.stack([x, y], 1)); sweep(B, 'Body_TrimGloss', P, rounded([(-.0068, -.008), (.0068, -.008), (.0068, .0015), (-.0068, .0015)], .0012, 1), n, True, sharp=50)
    ws = between(lambda x: -.915+.13*x*x+.19*np.clip(abs(x)-.35, 0, 1)**2*4, wt, .0055); ws = grow(grow(ws, -.035, 8), .035, 8)
    rw = between(rt, rb, .0055); rw = grow(grow(rw, -.045, 8), .045, 8); hole = lambda p, f: grow(ring_(big(Polygon(p).intersection(f))), -.0)
    h1 = big(Polygon(ws).buffer(-.024).intersection(box(-1, -.80, 1, 3)).difference(box(-.115, -.30, .115, 1)).difference(Polygon([(-1, .1), (-1, wt(.5)-.045), (-.5, wt(.5)-.045), (-.25, wt(.25)-.045), (0, wt(0)-.045), (.25, wt(.25)-.045), (.5, wt(.5)-.045), (1, wt(.5)-.045), (1, .1)]))).buffer(-.022, quad_segs=6).buffer(.022, quad_segs=6)
    h2 = Polygon(rw).buffer(-.040).buffer(-.02).buffer(.02)
    for p, h in ((ws, h1), (rw, h2)):
        panel(B, 'SeeThrough_Window_Screen', FT, p, r=.0012, depth=.0042, gu=XG, gv=YG, seg=.05, steps=2)
        panel(B, 'Body_TrimGloss', down(.0046), grow(p, -.0015), [ring_(big(h))], r=.0005, depth=.001, hdepth=.0008, gu=XG, gv=YG, seg=.05, steps=1); panel(B, 'Body_JambCover', flip(down(.0075)), grow(p, .012), [ring_(big(h))], r=.0004, depth=0, gu=XG[::2], gv=YG[::2], seg=.08, steps=1)
        P, n = down(.0085)(densify(grow(p, .0015, 3), .07)); tube(B, 'Body_Rubber', P, .0032, 6, closed=True, up=(0, 0, 1))
    # the fin on the roof: the M4's own, set on this roof
    P, N = take('Body_Trim_B'); l = comps(P); g = [i for i in range(l.max()+1) if (P[l == i][..., 1].min() > .9) and P[l == i][..., 2].min() > 1.25 and abs(P[l == i][..., 0]).max() < .1]
    from keep import rounder
    for i in g:
        p, n = P[l == i], N[l == i]; c = p.reshape(-1, 3); dy = .0; old = np.array([[1.0, 1.352], [1.19, 1.318]]); z = lambda y: np.interp(y, old[:, 0], old[:, 1]); q = p.copy(); q[..., 1] += dy; q[..., 2] += R(0*q[..., 1], q[..., 1])-z(p[..., 1])-.001; B.add('Body_TrimGloss_Fin', *rounder(q, n, 2, 6, .008))
