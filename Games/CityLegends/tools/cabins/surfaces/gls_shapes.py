"""The X167 Royale's new shapes for v3 (studs, right side; the left is its mirror): full round rear backs, soft headrests, the middle panel with our own emblem, screens.
Every function gives lists of (group, p, n, uv pixels of the seat picture)."""
import numpy as np
from scipy.interpolate import PchipInterpolator as Pch
unit = lambda a: a/np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-12)
BACK, HEAD, PANEL = (4, 0, 516, 1020), (530, 4, 780, 444), (792, 4, 1020, 708)                    # places in the 1024 seat picture
XC = 1.12                                                                                          # middle of a rear seat
def grid(P, UV=None, face=None, loop=False, N=None):
    """a net of points -> triangles with soft normals; face(points) = rough outward direction; loop: the second direction closes"""
    P = np.asarray(P, float); Q = np.concatenate([P[:, -2:-1], P, P[:, 1:2]], 1) if loop else P; du = np.gradient(Q, axis=1); du = du[:, 1:-1] if loop else du; dv = np.gradient(P, axis=0)
    if N is None: N = unit(np.cross(du, dv))
    if face is not None: d = face(P); s = np.sign((N*d).sum(-1, keepdims=True)); s = np.where(np.abs(s.sum()) > .2*s.size, np.sign(s.sum()), s); N = N*s
    UV = np.zeros(P.shape[:2]+(2,)) if UV is None else UV; a, b, c, d = [(slice(None, -1), slice(None, -1)), (slice(None, -1), slice(1, None)), (slice(1, None), slice(1, None)), (slice(1, None), slice(None, -1))]
    T = lambda A: np.concatenate([np.stack([A[a], A[b], A[c]], 2).reshape(-1, 3, A.shape[-1]), np.stack([A[a], A[c], A[d]], 2).reshape(-1, 3, A.shape[-1])]); p, n, u = T(P), T(N), T(UV)
    f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); k = np.linalg.norm(f, axis=1) > 1e-9; flip = (f*n.sum(1)).sum(1) < 0; p[flip], n[flip], u[flip] = p[flip][:, ::-1], n[flip][:, ::-1], u[flip][:, ::-1]; return p[k], n[k], u[k]
def both(L):
    """the same on the left side"""
    out = []
    for g, p, n, u in L: out += [(g, p, n, u), (g, (p*[-1, 1, 1])[:, ::-1], (n*[-1, 1, 1])[:, ::-1], u[:, ::-1])]
    return out
# ---- rear back: y, z of the middle line from under the cushion over the top; half width, half width of the quilted middle, how far the bolster stands out, all along y
PATH = np.array([(-.70, 3.50), (-.62, 3.37), (-.50, 3.325), (-.27, 3.385), (.1, 3.51), (.4, 3.632), (.7, 3.738), (.95, 3.80), (1.07, 3.845), (1.16, 3.905), (1.205, 3.985), (1.205, 4.08), (1.17, 4.15)])
def widths(y, over):
    W = np.interp(y, [-.8, -.27, -.02, .74], [.565, .575, .74, .74]); W = np.where(y > .66, .46+.28*np.sqrt(np.clip(1-((y-.66)/.56)**2, 0, 1)), W); W = np.where(over, .46, W)
    m = Pch([-.8, -.5, -.1, .35, .8, 1.02, 1.3], [.40, .405, .395, .375, .40, .42, .42])(y); return W, np.minimum(m, W-.11), Pch([-.8, -.6, -.3, .2, .6, .95, 1.15, 1.3], [.02, .06, .11, .15, .14, .085, .035, .03])(y)
def back():
    d = np.r_[0, np.linalg.norm(np.diff(PATH, axis=0), axis=1).cumsum()]; f = Pch(d, PATH); s = np.linspace(0, d[-1], 200); C = f(s); w = 1+1.6*np.exp(-((s-d[9])/.25)**2)+.6*np.exp(-((s-.25)/.15)**2); c = np.cumsum(w); s = np.interp(np.linspace(c[0], c[-1], 54), c, s); C = f(s); t = unit(f(s, 1)); nn = np.stack([t[:, 1], -t[:, 0]], 1); over = s > d[10]
    W, m, hb = widths(C[:, 0], over); D = np.interp(s, [0, d[1], d[8], d[11], d[-1]], [.2, .36, .40, .12, .05]); row = BACK[3]-(s/d[-1])*(BACK[3]-BACK[1]); px = np.array([0, 186, 406, 512.]); out = []
    def sec(x, h, U): P = np.stack([x, C[:, :1]+nn[:, :1]*h, C[:, 1:]+nn[:, 1:]*h], -1); return P, np.stack([np.broadcast_to(BACK[0]+U, x.shape), np.broadcast_to(row[:, None], x.shape)], -1)
    for sg in (-1, 1):
        q = np.linspace(0, 1, 8)[None]; x = m[:, None]*q; out.append(sec(XC+sg*x, .022*(1-q**2)+x*0, px[1]*q))                         # quilted middle, a little full
        k = np.linspace(0, 1, 17)[None]; x = m[:, None]+(W-m)[:, None]*(1-np.cos(np.pi*k))/2; out.append(sec(XC+sg*x, hb[:, None]*np.sin(np.pi*k)**.8, px[1]+(px[2]-px[1])*k))
        k = np.linspace(0, 1, 5)[None]; x = W[:, None]*np.ones_like(k)+(.012*np.sin(np.pi*k)); out.append(sec(XC+sg*x, -D[:, None]*k, px[2]+(px[3]-px[2])*k))
    mid = np.array([XC, .2, 3.95]); return [('Seats_Rear',)+grid(P, U, lambda P: P-mid) for P, U in out]
def pillow(c, a, b, h, hb=None, tilt=0., taper=.07, nu=17, nv=17, px=None, face=-1, e=2.3):
    """a soft cushion: middle, half sizes, thickness to the front and back; px = where its front lies in the picture (half of it, mirrored)"""
    u, v = np.meshgrid(np.linspace(-1, 1, nu), np.linspace(-1, 1, nv)); s, t = np.sin(np.pi*u/2), np.sin(np.pi*v/2); x = a*s*np.sqrt(1-.27*t*t)*(1+taper*t); y = b*t*np.sqrt(1-.33*s*s); H = (np.clip(1-abs(s)**e, 0, 1)*np.clip(1-abs(t)**e, 0, 1))**.42; rim = (abs(u) == 1) | (abs(v) == 1); out = []
    for k, d in ((face, h), (-face, h if hb is None else hb)):
        if not d: continue
        P = np.stack([x, y, k*d*H], -1); du, dv = np.gradient(P, axis=1), np.gradient(P, axis=0); N = unit(np.cross(du, dv)); N *= np.sign(N[..., 2:]*k+1e-9); N[rim] = unit(np.stack([x/a**2, y/b**2, 0*x], -1))[rim]; ca, sa = np.cos(tilt), np.sin(tilt); M = np.array([[1, 0, 0], [0, ca, -sa], [0, sa, ca]]).T; U = None
        if px: U = np.stack([px[0]+abs(u)*(px[2]-px[0]), px[3]-(v+1)/2*(px[3]-px[1])], -1)
        out.append(grid(P@M+np.array(c), U, N=N@M))
    return out
def cushion(c, a, b, h, hb, tilt=0., n=4.6, dome=2.5, nu=17, px=None, face=-1, taper=0.):
    """v4: a flat cushion with fairly straight sides and round corners, as wide at the bottom as at the top"""
    q = np.sin(np.linspace(-1, 1, nu)*np.pi/2); s, t = np.meshgrid(q, q); rho = np.maximum(abs(s), abs(t)); k = rho/np.maximum((abs(s)**n+abs(t)**n)**(1/n), 1e-9); x, y = a*s*k*(1+taper*t), b*t*k; H = np.clip(1-rho**dome, 0, 1)**(1/dome); rim = rho > .9999; out = []; ca, sa = np.cos(tilt), np.sin(tilt); M = np.array([[1, 0, 0], [0, ca, -sa], [0, sa, ca]]).T
    for kk, d in ((face, h), (-face, hb)):
        P = np.stack([x, y, kk*d*H], -1); N = unit(np.cross(np.gradient(P, axis=1), np.gradient(P, axis=0))); N *= np.sign(N[..., 2:]*kk+1e-9); s_, t_ = abs(x)/abs(x).max(), y/abs(y).max(); g = unit(np.stack([np.sign(x)*abs(x/a)**(n-1)/a, np.sign(y)*abs(y/b)**(n-1)/b, 0*x], -1)); N[rim] = g[rim]; U = None if px is None else np.stack([px[0]+s_*(px[2]-px[0]), px[3]-(t_+1)/2*(px[3]-px[1])], -1); out.append(grid(P@M+np.array(c), U, N=N@M))
    return out
def heads(): return [("Seats_Rear",)+x for x in cushion((XC, 1.43, 3.925), .455, .325, .135, .13, .17, px=HEAD, taper=.02)]+[("Seats_Front",)+x for x in cushion((1.27, 1.49, .46), .45, .375, .15, .17, .12, px=HEAD, taper=.02)]
# ---- closed lines and tubes
def rrect(hw, hh, r, k=7):
    """rounded rectangle: points and outward directions, anticlockwise"""
    a = np.concatenate([np.linspace(0, np.pi/2, k)+i*np.pi/2 for i in range(4)]); n = np.stack([np.cos(a), np.sin(a)], 1); c = np.repeat([(hw-r, hh-r), (r-hw, hh-r), (r-hw, r-hh), (hw-r, r-hh)], k, 0); q = c+n*r; L = []
    for i in range(4):                                                                             # (points on the long straight sides too, so a tube can follow a bent surface)
        j = (i*k+k-1, ((i+1) % 4)*k); m = max(2, int(np.linalg.norm(q[j[1]]-q[j[0]])/.05)+1); L += [(q[i*k:i*k+k], n[i*k:i*k+k]), (q[j[0]]+(q[j[1]]-q[j[0]])*np.linspace(0, 1, m+1)[1:-1, None], np.repeat(n[j[0]][None], m-1, 0))]
    q, n = (np.concatenate([x[i] for x in L]) for i in (0, 1)); return np.concatenate([q, q[:1]]), np.concatenate([n, n[:1]])
def band(q, n, prof, put, out):
    """a strip of any cross-section round a closed line: prof = (outwards, up) pairs; put(xy, up) -> point in the car"""
    P = np.stack([put(q+n*o, h) for o, h in prof]); return grid(P, None, out, True)
def plate(q, put, h, up):
    """flat face inside a closed line"""
    P = put(q, h); c = P[:-1].mean(0); T = np.stack([np.repeat(c[None], len(P)-1, 0), P[:-1], P[1:]], 1); N = np.broadcast_to(up, T.shape).copy(); f = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); k = (f@up) < 0; T[k] = T[k][:, ::-1]; return T, N, np.zeros(T.shape[:2]+(2,))
def flatput(c, up, top):
    """a plane in the car: middle, outward direction, which way is up on it"""
    c, up, top = np.array(c, float), unit(np.array(up, float)), unit(np.array(top, float)); top = unit(top-up*(top@up)); right = np.cross(top, up); return lambda q, h: c+q[:, :1]*right+q[:, 1:2]*top+up*np.reshape(h, (-1, 1))
TUBE = lambda r, k=8: [(r*np.cos(a), r*np.sin(a)) for a in np.linspace(0, 2*np.pi, k+1)]
def star(c, up, top, R, lift=0., k=8, m=49):
    """our own Tri-Star emblem (build/brand31: four points in a ring), raised"""
    put = flatput(c, up, top); out = []; a = np.linspace(0, 2*np.pi, m); n = np.stack([np.cos(a), np.sin(a)], 1); ring = band(n*R*.93, n, [(x, y+lift) for x, y in TUBE(R*.07, k)], put, None)
    mid = put(n*R*.93, lift); p, N, u = ring; k = np.argmin(np.linalg.norm(p.mean(1)[:, None]-mid[None], axis=2), 1); s = np.sign((N.mean(1)*(p.mean(1)-mid[k])).sum(1))[:, None, None]; N = N*s; fl = np.sign((np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])*N.sum(1)).sum(1)) < 0; p[fl], N[fl] = p[fl][:, ::-1], N[fl][:, ::-1]; out.append(('Chrome', p, N, u))
    tip = np.array([(.58, 0), (0, .88), (-.58, 0), (0, -.88)])*R; wa = np.array([(.13, .13), (-.13, .13), (-.13, -.13), (.13, -.13)])*R; T = []
    for i in range(4): T += [(tip[i], wa[i]), (wa[i], tip[(i+1) % 4])]
    T = np.stack([np.stack([put(np.zeros((1, 2)), lift+R*.16)[0], put(a[None], lift)[0], put(b[None], lift)[0]]) for a, b in T]); f = unit(np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0])); k = f@unit(np.array(up, float)) < 0; T[k] = T[k][:, ::-1]; f[k] *= -1; out.append(('Chrome', T, np.repeat(f[:, None], 3, 1), np.zeros((8, 3, 2)))); return out
# ---- the panel between the rear seats
PY, PH, PW = .775, .425, .208                                                                       # middle height, half height, half width
ZP = Pch([.1, .33, .57, .81, 1.05, 1.17, 1.29, 1.45], np.array([3.57, 3.65, 3.72, 3.82, 3.935, 4.03, 4.15, 4.34])-.05)
def panel():
    def put(q, h): y = PY+q[:, 1]; z = ZP(y); d = ZP(y, 1); n = unit(np.stack([0*y, d, -np.ones_like(y)], 1)); return np.stack([q[:, 0], y, z], 1)+n*np.reshape(h, (-1, 1))
    front = lambda P: np.broadcast_to([0, .3, -1.], P.shape); out = []; r = .055; hy, hw, hh = .255, .118, .056; y = np.unique(np.round(np.r_[PH*np.sin(np.linspace(-np.pi/2, np.pi/2, 32)), hy-hh-.006, hy-hh, hy, hy+hh, hy+hh+.006], 4)); y = y[np.r_[True, np.diff(y) > .003]]; w = PW-r+np.sqrt(np.clip(r*r-np.clip(abs(y)-PH+r, 0, None)**2, 0, None)); w = np.maximum(w, .02); fr = np.array([0, .3, hw/PW, (hw+.006)/PW, .8, 1]); fr = np.r_[-fr[:0:-1], fr]; nx = len(fr); x = fr[None]*w[:, None]; Y = np.repeat(y[:, None], nx, 1); deep = (abs(Y-hy) < hh+.001)&(abs(fr)[None] < (hw+.001)/PW); P = put(np.stack([x.ravel(), Y.ravel()], 1), np.where(deep, -.05, 0).ravel()).reshape(len(y), nx, 3)      # (the handle sits in a real hollow, 17 mm deep)
    x0, y0, x1, y1 = PANEL; out.append(('Panel',)+grid(P, np.stack([x0+(x/PW+1)/2*(x1-x0), y1-(Y/PH+1)/2*(y1-y0)], -1), front)); q, n = rrect(PW, PH, r, 8)
    a = np.linspace(0, np.pi, 11); prof = [(-.004, -.012)]+[(.074*(1-np.cos(t)), .062*np.sin(t)**.75) for t in a]+[(.15, -.06), (.149, -.16)]; sq = n/np.maximum(abs(n).max(1), .7)[:, None]**.8; P = np.stack([put(q+sq*o*.9, h) for o, h in prof]); cen = put(q+sq*.068, -.06); out.append(('Red_Rear',)+grid(P, None, lambda P: P-cen[None], True))                 # the red leather frame, soft and round
    out.append(('Chrome',)+band(q, n, [(.002, -.004), (.001, .014), (-.002, .017), (-.006, .017), (-.009, .014), (-.010, -.004)], put, front))                                            # a fine bright line round the glass-black panel
    hq, hn = rrect(.126, .064, .034, 6); at = lambda q, h: put(q+[0, hy], h); out.append(('Chrome',)+band(hq, hn, [(.004, -.004), (.0035, .012), (0, .018), (-.004, .016), (-.006, .008), (-.0075, -.012)], at, front)); N = put(np.array([[0, hy]]), 0)[0]; d = ZP(PY+hy, 1); up = unit(np.array([0, d, -1.])); til = np.arctan(d)
    out += [('Chrome',)+x for x in cushion(N+np.array([0, -.026, 0])-up*.014, .104, .026, .020, 0, til, 5, 2., 11)]                                                    # slim flap in the lower half of the hollow
    for i in range(-4, 5):                                                                         # nine fine bright strips, free of the handle and the emblem
        x = i*.0245; ys = np.linspace(-PH+.035, PH-.02, 60); free = (abs(ys-hy) > .080) & (np.hypot(x, ys-.085) > .092); run = np.split(np.arange(60), np.where(np.diff(free.astype(int)) != 0)[0]+1)
        for r_ in run:
            if free[r_[0]] and len(r_) > 2: yy = ys[r_[::3]] if (len(r_)-1) % 3 == 0 else np.r_[ys[r_[::3]], ys[r_[-1]]]; out.append(('Chrome',)+grid(np.stack([put(np.stack([0*yy+x+w, yy], 1), h) for w, h in ((-.0048, -.004), (-.0035, .0165), (.0035, .0165), (.0048, -.004))]), None, front))
    ey = .085; out += star(put(np.array([[0, ey]]), 0)[0], unit(np.array([0, ZP(PY+ey, 1), -1.])), (0, 1, 0), .076, .018); return out
def tube(q, n, r, put, k=8):
    p, N, u = grid(np.stack([put(q+n*o, h) for o, h in TUBE(r, k)]), None, None, True); mid = put(q, 0.); i = np.argmin(np.linalg.norm(p.mean(1)[:, None]-mid[None], axis=2), 1); s = np.sign((N.mean(1)*(p.mean(1)-mid[i])).sum(1)); N = N*s[:, None, None]; f = np.sign((np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])*N.sum(1)).sum(1)) < 0; p[f], N[f] = p[f][:, ::-1], N[f][:, ::-1]; return p, N, u
# ---- the two screens: name, middle of the glass, outward, up on the picture, width, height
t = np.radians(12); SCREENS = {'PadRear': ((0, .335, 2.43), (0, np.cos(t), np.sin(t)), (0, np.sin(t), -np.cos(t)), .60, .375), 'PadConsole': ((0, -.126, .4475), (0, .452, .892), (0, .892, -.452), .462, .088)}
def screens():
    out = []
    for name, (c, up, top, w, h) in SCREENS.items():
        put = flatput(c, up, top); big = name == 'PadRear'; r = .035 if big else .014; f = .011 if big else .006; q, n = rrect(w/2, h/2, r); out.append((name,)+plate(q, put, 0, unit(np.array(up, float)))); cen = put(q+n*f/2, -.02)
        out.append(('Satin',)+band(q, n, [(0, -.004), (.001, .003), (f*.5, .005), (f, .002), (f+.001, -.012 if not big else -.03)], put, lambda P: P-cen[None]))
        if big: out.append(('Hard',)+band(q, n, [(f, -.028), (f-.012, -.045), (-.05, -.10)], put, lambda P: P-put(q*0, -.06)[None]))
    c, up, top, w, h = SCREENS['PadConsole']; put = flatput(c, up, top); a = np.linspace(-.2, .2, 2); k = np.linspace(0, 2*np.pi, 9); L = np.stack([put(np.stack([np.full(9, x), -.066+.011*np.sin(k)], 1), .006+.011*np.cos(k)) for x in (-.205, -.2, .2, .205)]); L[0] = L[0].mean(0); L[3] = L[3].mean(0); ax = put(np.array([[0, -.066]]), .006)[0]; out.append(('Chrome',)+grid(L, None, lambda P: (P-ax)*[0, 1, 1]+[[[-.01, 0, 0]], [[0, 0, 0]], [[0, 0, 0]], [[.01, 0, 0]]], True)); return out
def lid():
    """the rear armrest's soft leather lid: it lies over the old wood and lining, which crossed each other there (y of the top along z, studs)"""
    q, n = rrect(.318, .375, .07, 7); zc = 3.075; top = Pch([2.6, 2.75, 3.0, 3.2, 3.35, 3.46, 3.55], [.262, .268, .283, .286, .276, .250, .20]); put = lambda q, h: np.stack([q[:, 0], top(zc-q[:, 1])+.014*(1-(q[:, 0]/.318)**2)+h, zc-q[:, 1]], 1)
    sc = np.r_[.0005, np.linspace(.12, .88, 8)]; rings = [put(q*k, 0.) for k in sc]+[put(q+n*o, h) for o, h in ((-.030, 0), (-.024, -.006), (-.018, 0), (-.008, -.003), (0, -.014), (.005, -.03), (.006, -.07), (.004, -.16))]; return [('Cream',)+grid(np.stack(rings), None, lambda P: np.stack([P[..., 0]*.3, 0*P[..., 1]+.3, (P[..., 2]-zc)*.3], -1), True)]
def cover(s, smooth, side, uvof, t):
    """a clean new top for a seat middle, 4 mm above the old one: no cut edges under the seams"""
    import seats_gls as sg
    u = np.r_[-.012, 0, np.linspace(.03, .97, 13), 1, 1.012]; U, T = np.meshgrid(u, t); x = side*(sg.line(s['lo'], T)+(sg.line(s['hi'], T)-sg.line(s['lo'], T))*U); e = np.clip(np.minimum(U, 1-U)/.05, -1, 1); ends = np.clip(np.minimum(T-t[0], t[-1]-T)/.04, 0, 1); da = 3-s['t']; sgn = s['d'][da]
    h = smooth(np.stack([np.clip(U, .04, .96), T], -1)); h = h-np.where(e > 0, .012*ends+.018*np.sin(np.pi*np.clip(U, 0, 1))**.6*ends, -.02); P = np.zeros(U.shape+(3,)); P[..., 0], P[..., s['t']], P[..., da] = x, T, s['start']+sgn*h; out = np.zeros(3); out[da] = -sgn; return grid(P, uvof(P), lambda P: np.broadcast_to(out, P.shape))
