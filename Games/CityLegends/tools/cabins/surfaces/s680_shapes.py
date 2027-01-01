"""The Z223 Royale's new shapes for v3 (studs; the car's middle is x = .03): one clean leather skin over every seat cushion and back, flat headrests with their soft pillow,
our own emblem on the wood and the two pockets, the rear tablet, thread on the doors. Lists of (group, p, n, uv pixels of the seat picture)."""
import numpy as np
from scipy import ndimage
import gls_shapes as gs
XM = .03; unit = gs.unit; HEADBOX = (530, 4, 780, 444); SEAM = (530, 470, 1020, 490)
def mirror(L): return [(g, p*[-1, 1, 1]+[2*XM, 0, 0], n*[-1, 1, 1], u) for g, p, n, u in L]
def fix(L):
    """every triangle turned the way its normals look"""
    out = []
    for g, p, n, u in L: f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); s = (f*n.sum(1)).sum(1) < 0; p, n, u = p.copy(), n.copy(), u.copy(); p[s], n[s], u[s] = p[s][:, ::-1], n[s][:, ::-1], u[s][:, ::-1]; out.append((g, p, n, u))
    return out
# name: middle of the right seat, looks along, from, along (1 up, 2 back), ends, rows, quilted half width along it, bolster extra
SKINS = {'rear back': dict(xc=1.205, d=1, start=2.3, t=1, ends=(-.475, 1.015), rows=24, ext=(0, .36), W=((-.5, .815), (.3, .815), (.55, .775), (.8, .695), (.9, .64), (.97, .56), (1.03, .44)), m=((-.5, .47), (.2, .46), (.7, .50), (1.02, .46)), bump=.035, lim=(1.5, 4.9)),
    'rear seat': dict(xc=1.205, d=-1, start=.1, t=2, ends=(1.625, 3.10), rows=20, ext=(1, .24), W=((1.6, .51), (1.68, .60), (1.78, .67), (2., .765), (2.3, .82), (2.7, .82), (3.2, .80)), m=((1.6, .56), (3.2, .48)), bump=.02, lim=(1.5, 3.9)),
    'front back': dict(xc=1.235, d=1, start=-1.1, t=1, ends=(-.645, .90), rows=24, ext=(0, .22), W=((-.7, .765), (.1, .77), (.28, .75), (.5, .685), (.72, .61), (.82, .54), (.90, .43)), m=((-.7, .44), (.2, .45), (.6, .47), (.9, .36)), bump=.02, lim=(-2.2, .8)),
    'front seat': dict(xc=1.235, d=-1, start=.1, t=2, ends=(-2.02, -.36), rows=20, ext=(1, .30), W=((-2.05, .38), (-1.98, .52), (-1.9, .62), (-1.7, .725), (-1.45, .795), (-1.1, .81), (-.3, .78)), m=((-2, .52), (-.3, .46)), bump=.02, lim=(-2.3, .6))}
EDGE = {}
def under(p, leather):
    """old leather that lies right under the new one"""
    out = np.zeros(len(p), bool); x = abs(p[..., 0]-XM)+XM
    for t, W, S, s in EDGE.values(): a, d = p[..., s['t']], (p[..., 3-s['t']]-s['start'])*s['d']; w = np.interp(a, t, W); c = ndimage.map_coordinates(S, [np.interp(a, t, np.arange(len(t))), (x-s['xc']+.95)/.02], order=1, mode='nearest'); out |= leather & ((abs(x-s['xc']) < w+.03)&(a > t[0]-.02)&(a < t[-1]+.02)&(d > c-.03)&(d < c+.19)).all(1)
    return out
def skin(name, s, T):
    """looks at the old seat (T, without its quilt strips), smooths it and lays new leather 4 mm over it, its edges tucked into the old one"""
    ax, da = s['t'], 3-s['t']; t = np.linspace(*s['ends'], 90); x = np.arange(-.95, .951, .02); X, Tt = np.meshgrid(x, t); o = np.zeros(X.shape+(3,)); o[..., 0] = s['xc']+X; o[..., ax] = Tt; o[..., da] = s['start']; d = np.zeros(3); d[da] = s['d']
    h, _ = T.hit(o.reshape(-1, 3), np.repeat([d], X.size, 0), 3); h = h.reshape(X.shape); h[~np.isfinite(h)] = np.nan; mid = np.nanmedian(h[:, abs(x) < .3], 1); mid = ndimage.median_filter(mid, 9, mode='nearest')
    ok = (abs(h-mid[:, None]) < .42)&(np.abs(np.gradient(np.nan_to_num(h, nan=9), axis=1)) < .09)
    W = gs.Pch(*np.array(s['W']).T)(t)+.018; H = np.where(ok, h, np.nan)
    for i in range(len(t)): q = np.isfinite(H[i])&(abs(x) <= W[i]+.02); H[i] = np.interp(x, x[q], H[i, q])
    H = ndimage.median_filter(H, (7, 3), mode='nearest'); S = ndimage.gaussian_filter(H, (4, 2), mode='nearest'); S = (S+S[:, ::-1])/2; S = np.minimum(S, ndimage.gaussian_filter(H, (1, 1), mode='nearest')+.012)-.014                       # the same on both sides, never under the old one
    rows = np.linspace(0, len(t)-1, s['rows']); m = np.minimum(np.interp(t, *np.array(s['m']).T), W-.13); U = np.r_[0, .35, .7, .93, 1]; B = np.linspace(0, 1, 9)[1:]; P, UV = [], []; arc = np.r_[0, np.hypot(np.diff(t), np.diff(mid)).cumsum()]; print('  skin %s: half width %.2f to %.2f, %.0f mm long' % (name, W.min(), W.max(), arc[-1]/3*1000))
    for r in rows:
        i = r; f = lambda a: np.interp(i, np.arange(len(t)), a); w, mm = f(W), f(m); xx = np.r_[U*mm, mm+(w-mm)*B, w+.008, w+.006]; k = np.r_[U*0, B, 1, 1]; row = lambda sg: ndimage.map_coordinates(S, [np.full(len(xx), i), (sg*xx-x[0])/.02], order=1, mode='nearest')
        e = np.clip((len(t)-1-r if s['ext'][0] == 0 else r)/8, 0, 1); z = (row(1)+row(-1))/2-s['bump']*np.sin(np.pi*k)**.8*e+.012*np.exp(-((xx-mm)/.03)**2); thin = np.interp(f(t), [.5, .9], [1, .25]) if name == 'front back' else 1.; z[-4:] += np.array([.01, .04, .11, .24])*thin; z += (1-e)**2*.12*max(thin, .5)
        for a in (1,): P.append(np.stack([xx, np.full(len(xx), f(t)), s['start']+s['d']*z], 1)); u = np.r_[U*186, 186+220*B, 412, 418]; UV.append(np.stack([gs.BACK[0]+u, np.full(len(xx), 1020-(0 if s['ext'][0] else s['ext'][1]/3*1250)-f(arc)/3*1000*1.25)], 1))
    j, l = s['ext']; P, UV = [x if j else x[::-1] for x in (P, UV)]; g = (mid[-20:].mean()-mid[-40:-20].mean())/20/(t[1]-t[0]) if j else -(mid[20:40].mean()-mid[:20].mean())/20/(t[1]-t[0])
    for q in (.5, 1): P.append(P[-1 if q < 1 else -2]+np.array([0, (1 if j else -1)*l*q, 0])+np.array([0, 0, 1])*(s['d']*g*l*q)); UV.append(np.clip(UV[-1]+[0, (-1 if j else 1)*l*.5/3*1250], 1, 1023))
    P, UV = np.array(P), np.array(UV); EDGE[name] = (t, W, S, s); out = []
    for sg in (1, -1):
        Q = np.zeros(P.shape); Q[..., 0] = s['xc']+sg*P[..., 0]; Q[..., ax] = P[..., 1]; Q[..., da] = P[..., 2]; N = unit(np.cross(np.gradient(Q, axis=1), np.gradient(Q, axis=0))); ref = np.broadcast_to(-d, Q.shape).copy(); ref[:, -4:, 0] = sg*1.5; N *= np.sign((N*ref).sum(-1))[..., None]; N[:, 0, 0] = 0; out.append(('Seats',)+gs.grid(Q, UV, None, N=unit(N)))
    return out
def pillow(c, a, b, h, hb, tilt=0., n=5., dome=2.6, nu=13, px=None): return gs.cushion(c, a, b, h, hb, tilt, n, dome, nu, px)
def heads():
    """real: a flat block on the seat and a soft flat pillow strapped in front of it"""
    L = []
    for c, a, b, h, d, tl in (((1.205, 1.285, 3.965), .405, .285, .15, .17, .15), ((1.235, 1.25, .475), .375, .315, .15, .17, .10)): L += [('Nappa',)+x for x in pillow(c, a, b, h, d, tl, 5.5, 3.2, 11)]
    for c, a, b, tl in (((1.205, 1.265, 3.795), .44, .275, .15), ((1.235, 1.225, .315), .405, .30, .10)): L += [('Seats',)+x for x in pillow(c, a, b, .115, .055, tl, 5., 2.5, 13, HEADBOX)]
    return L
FLAPLINE = np.array([(243, 157), (270, 157.5), (300, 158), (314, 157), (318, 150), (325, 143.5), (332, 142), (377, 142), (384, 143.5), (391, 150), (395, 157), (410, 158), (440, 157.5), (466, 157)], float)
FLAP = np.array([[-.00544, 0, 0], [0, .00509, .00205], [3.15983, -.66074, .1068]])                    # place of a picture pixel on the right front seat's back
def line(q, out, r=.008, closed=False, group='Chrome', flat=.7):
    """a fine bright bead along points that lie on a surface (out = its outward direction)"""
    q = np.asarray(q, float); t = unit(np.roll(q, -1, 0)-np.roll(q, 1, 0) if closed else np.gradient(q, axis=0)); out = np.broadcast_to(out, q.shape); s = unit(np.cross(t, out)); P = np.stack([q+s*r*a+out*b*r for a, b in ((-1, -2.), (-.72, .35), (.72, .35), (1, -2.))]); P = np.concatenate([P, P[:, :1]], 1) if closed else P; return (group,)+gs.grid(P, None, lambda P: np.broadcast_to(out[:1], P.shape), N=np.stack([np.concatenate([x, x[:1]]) if closed else x for x in (unit(out-.9*s), unit(out-.3*s), unit(out+.3*s), unit(out+.9*s))]))
def pocket(T):
    Q = np.stack(np.meshgrid(np.linspace(246, 463, 24), np.linspace(44, 228, 20)), -1).reshape(-1, 2); o = np.c_[Q, np.ones(len(Q))]@FLAP; z = o[:, 2].copy(); o[:, 2] = 1.5; h, _ = T.hit(o, np.repeat([[0, 0, -1.]], len(o), 0), 3); h = 1.5-h; i = np.isfinite(h)&(abs(h-z) < .1); B2 = lambda q: np.stack([((q[:, 0]-354)/100)**a*((q[:, 1]-136)/100)**b for a, b in ((0, 0), (1, 0), (0, 1), (2, 0), (1, 1), (0, 2), (4, 0))], 1)
    for _ in range(6): X = np.linalg.lstsq(B2(Q[i]), h[i], rcond=None)[0]; i &= np.abs(B2(Q)@X-h) < .012
    print('  pocket: the metal follows the wood to %.1f mm' % (abs(B2(Q[i])@X-h[i]).max()/3*1000), i.sum())
    def flap(q): q = np.asarray(q, float); p = np.c_[q, np.ones(len(q))]@FLAP; p[:, 2] = B2(q)@X; return p
    up = unit(np.cross(FLAP[1], FLAP[0])); up = up*np.sign(up[2]); c = np.array([354.5, 136.]); q, n = gs.rrect(115*.0054, 97*.0054, 46*.0054, 7); q = q[:-1]/.0054; keep = np.r_[True, np.linalg.norm(np.diff(q, axis=0), axis=1) > 1e-6]; q = q[keep]; ring = flap(c+q*[1, 1])+up*.012
    f = FLAPLINE; B = [line(ring, up, .012, True), line(flap(f)+up*.0195, up, .011)]; e = flap(np.array([[354.5, 193.]]))[0]; return B+gs.star(e, up, (0, 1, 0), .085, .018, 6, 33)
TABLET = ((XM, -.021, 2.405), (0, 1., 0), (0, 0, -1.), .46, .36)                                        # middle of the glass, outward, up on its picture, width, height
def tablet():
    c, up, top, w, h = TABLET; put = gs.flatput(c, up, top); q, n = gs.rrect(w/2, h/2, .03, 6); cen = put(q+n*.006, -.02); return [('PadRear',)+gs.plate(q, put, 0, np.array(up)), ('Satin',)+gs.band(q, n, [(0, -.004), (.002, .004), (.009, .005), (.014, .001), (.015, -.013)], put, lambda P: P-cen[None])]
def emblem():
    y, z = 1.045, 4.588; d = np.array([0, .10, .29]); up = unit(np.array([0, d[2], -d[1]])); return gs.star((XM, y, z), up, (0, d[1], d[2]), .105, .02, 8, 41)
def threads(T, G, sides=(-1, 1)):
    """big diamonds on the upper door cards: one 10 mm seam with two rows of stitches, laid wherever straight looks from the seats hit plain leather -> triangles, normals, (along mm, across 0..1)"""
    import resurface as rs
    A, B, C = [], [], []
    for sd in sides:
        for z0, z1, y0, y1 in ((.50, 3.05, -.085, .655),):
            for sl in (-1, 1):
                for c0 in np.arange(-6, 9, .5):                                                   # y = .62*z*sl + c
                    z = np.arange(z0, z1, .035); y = .75*sl*(z-(z0+z1)/2)+c0*.62+.28; i = (y > y0)&(y < y1); z, y = z[i], y[i]
                    if len(z) < 5: continue
                    o = np.stack([np.full(len(z), XM+sd*1.9), y, z], 1); h, k = T.hit(o, np.repeat([[sd*1., 0, 0]], len(o), 0), 1.); hx = np.where(k >= 0, G['g'][k], ''); ok = np.isfinite(h)&np.isin(hx, ['Nappa', 'Lining'])&(abs(G['f'][k][:, 0]) > .45); ok &= ~np.r_[False, abs(np.diff(np.nan_to_num(h, nan=9, posinf=9))) > .06]; run = np.split(np.arange(len(z)), np.where(~ok)[0])
                    for r in run:
                        r = r[ok[r]]
                        if len(r) < 6: continue
                        r = r[1:-1]; P = o[r]+np.array([sd, 0, 0])*h[r][:, None]; V = G['f'][k[r]]; V = V*-np.sign(V[:, :1]*sd); w = np.ones(5)/5; sm = lambda a: np.stack([np.convolve(np.pad(a[:, j], 2, 'reflect', reflect_type='odd'), w, 'valid') for j in range(3)], 1); P, V = (sm(P), unit(sm(V))) if len(r) > 4 else (P, V)
                        st = np.r_[np.arange(0, len(r)-1, 2), len(r)-1]; P, V = P[st]/3, V[st]; a, b = rs.ribbon(P, V, .011, .0035); s = np.r_[0, np.linalg.norm(np.diff(P, axis=0), axis=1).cumsum()]*1000; c = []
                        for i, q in enumerate(a): j = i//2; d = unit(P[j+1]-P[j]); x = np.cross(d, V[j]); v = q-P[j]-V[j]*.0035; c.append(np.stack([s[j]+v@d*1000, .5+v@x/.011], 1))
                        A.append(a*3); B.append(b); C.append(np.array(c))
    A, B, C = (np.concatenate(x) for x in (A, B, C)); print('  door seams: %d triangles' % len(A)); x0, y0, x1, y1 = SEAM; u = np.stack([x0+6+(C[..., 0]-C[..., 0].min(1, keepdims=True)+C[..., 0].min(1, keepdims=True) % 7)*2, y0+1+C[..., 1]*(y1-y0-2)], -1); return A, B, np.minimum(u, [x1-2, y1])
