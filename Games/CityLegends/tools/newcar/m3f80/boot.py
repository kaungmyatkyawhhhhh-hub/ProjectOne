"""Boot lid as one sheet S(x, v): deck, small lip, rear face, crease, plate field. v runs in metres from the lip: minus = deck, plus = down the back."""
import numpy as np; from scipy.interpolate import PchipInterpolator, RectBivariateSpline
from flank import *
yl = lambda a: 2.336-.42*a*a; zl = lambda a: 1.048-.02*a*a-.09*a**4; yg = lambda a: 1.955-.30*a*a
yc = lambda a: 2.362-.27*a*a; zc = lambda a: .889+.157*np.clip(np.sqrt((a-.365)**2+.0004)/2+(a-.365)/2, 0, 1); yb = lambda a: 2.348-.19*a*a; ZB = .640
def stations(a):
    d = .034*np.clip(1-(a/.37)**2, 0, 1)**.7+.0025; l, z, c, e = yl(a), zl(a), yc(a), zc(a); g = yg(a); D = l-g; m = lambda t: g+D*t; k = c-l
    side = a/.62; zz = lambda t: (1.0665-.0165*np.sin(np.pi*np.clip(t, 0, 1)*.86)**1+0*t)*(1-side**2)+side**2*np.interp(t, [0, .25, .5, .8, 1], [1.078, 1.066, 1.052, 1.037, zl(.62)])
    p = [(-.36*(1-t), m(t), zz(t)) for t in (0, .15, .3, .45, .6, .75, .87)]+[(-.012, l-.012, z-.0005), (0, l, z), (.005, l+.004, z-.003), (.009, l+.0055, z-.008), (.016, l+.005, z-.015), (.022, l+.0075, z-.021)]
    h = z-e
    for s in (.25, .45, .65, .85): p.append((h*s+.02*(1-s), l+k*(1-(1-s)**2.2), z-h*s))
    p += [(h-.004, c, e+.004), (h, c-.0005, e+.0005), (h+.003, c-.003, e-.003), (h+.008, c-d*.55, e-.0065), (h+.013, c-d*.95, e-.009), (h+.022, c-d, e-.018)]
    b = yb(a); f = c-d; H = e-.018-ZB
    for s in (.25, .5, .75, .92, 1.): p.append((h+.022+H*s, f+(b-f)*s**1.3-.004*np.sin(np.pi*s), e-.018-H*s))
    return np.array(p)
XS_ = np.linspace(0, .70, 36); VS = np.r_[np.linspace(-.36, -.03, 30), np.linspace(-.028, .03, 40), np.linspace(.034, .1, 16)]
def table():
    lo, hi = -.36, None; Y, Z = [], []; ends = [stations(a)[-1, 0] for a in XS_]; m = max(ends); v = np.unique(np.r_[VS, np.linspace(.1, m, 140)])
    for a in XS_: s = stations(a); Y.append(PchipInterpolator(s[:, 0], s[:, 1])(np.minimum(v, s[-1, 0]))); Z.append(PchipInterpolator(s[:, 0], s[:, 2])(np.minimum(v, s[-1, 0]))-np.maximum(v-s[-1, 0], 0))
    x = np.r_[-XS_[:0:-1], XS_]; Y, Z = (np.vstack([np.array(q)[:0:-1], q]) for q in (Y, Z)); return RectBivariateSpline(x, v, Y, kx=3, ky=1, s=0), RectBivariateSpline(x, v, Z, kx=3, ky=1, s=0), v
TY, TZ, TV = table()
def SB(q):
    x, v = q[..., 0], q[..., 1]; h = .0012; P = lambda x, v: np.stack([x, TY.ev(x, v), TZ.ev(x, v)], -1); a = P(x+h, v)-P(x-h, v); b = P(x, v+h)-P(x, v-h); n = np.cross(a, b); return P(x, v), n/np.linalg.norm(n, axis=-1, keepdims=True)
def deep(d): return lambda q: (SB(q)[0]-SB(q)[1]*d, SB(q)[1])
def v_of_z(x, z): v = np.linspace(.0, TV[-1], 900); zz = TZ.ev(np.full(900, x), v); return float(np.interp(-z, -zz, v))
def v_of_y(x, y): v = np.linspace(-.36, 0, 300); return float(np.interp(y, TY.ev(np.full(300, x), v), v))
EDGE = [(.612, v_of_y(.612, 1.90)), (.618, v_of_y(.618, 1.945)), (.624, v_of_y(.624, 2.02)), (.625, v_of_y(.625, 2.10)), (.624, -.012)]+[(x, v_of_z(x, z)) for x, z in ((.6165, 1.001), (.606, .967), (.602, .926), (.593, .87), (.580, .82), (.569, .777), (.545, .741), (.520, .712), (.490, .687), (.455, .668), (.41, .658), (.30, .654), (.15, .6535), (0, .6535))]
def outline(d=.003): e = np.array(EDGE); rw_ = lambda x: 1.972-.30*x*x+.0065; half = np.vstack([[(x, v_of_y(x, rw_(x))) for x in (0, .15, .3, .42, .52, .58, .602)], e]); p = np.vstack([half, half[1:-1][::-1]*[-1, 1]]); return ring_(big(Polygon(p).buffer(0).buffer(-d)))
def lid_lamp():                                   # outline of the lamp's inner half in (x, v)
    t, b = C['lamp_top'], C['lamp_bottom']; p = [(x, v_of_z(x, z)) for x, y, z in np.vstack([t[2::8], b[1:-1:5]])]; e = [(x, v_of_z(x, z)) for x, z in ((.569, .777), (.593, .87), (.602, .926))]; return ccw(np.array(p+e))
GU = np.linspace(-.66, .66, 34); GV = np.r_[np.linspace(-.36, -.04, 9), -.026, np.linspace(-.014, .026, 14), .035, .05, .07, .09, .11, np.linspace(.13, .22, 24), np.linspace(.23, .42, 9)]
def build(B):
    L = lid_lamp(); o = Polygon(outline()); cut = Polygon(L).buffer(.0015); m = shapely.affinity.scale(cut, -1, 1, origin=(0, 0)); g = big(o.difference(unary_union([cut, m]))); ow = pieces(g)[0]
    panel(B, 'Body_Paint_Boot', SB, ow[0], ow[1], r=.0032, depth=.028, gu=GU, gv=GV, seg=.02); panel(B, 'Body_JambCover', deep(.026), grow(outline(), .016), r=.0005, depth=.001, gu=GU[::2], gv=GV[::3], seg=.05)

    x = np.linspace(-.60, .60, 25); from top import FT, rb          # dark shelf between the rear window's foot and the lid: nobody looks through there
    rows = [(lambda P, n: P-n*.013)(*FT(np.stack([x, rb(x)-.045], 1))), (lambda P, n: P-n*.020)(*FT(np.stack([x, rb(x)-.004], 1))), (lambda P, n: P-n*.022)(*SB(np.stack([x, [v_of_y(a, rb(a)+.016) for a in x]], 1))), (lambda P, n: P-n*.026)(*SB(np.stack([x, [v_of_y(a, rb(a)+.06) for a in x]], 1)))]
    for a, b in zip(rows, rows[1:]):
        t = np.concatenate([np.stack([a[:-1], a[1:], b[1:]], 1), np.stack([a[:-1], b[1:], b[:-1]], 1)]); n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); n /= np.linalg.norm(n, axis=1, keepdims=True)
        if n[:, 2].mean() < 0: t, n = t[:, ::-1], -n
        B.add('Body_JambCover', t, np.repeat(n[:, None], 3, 1))
def trim_bumper(P, N, d=.0045):
    """the M4 bumper runs on under the lid: cut it 4.5 mm outside the lid's own edge, so a thin dark line stays"""
    q = SB(outline(0))[0]; g = Polygon(q[:, [0, 2]]).buffer(0).buffer(d); e = shapely.get_exterior_ring(g); near = lambda P: (P[:, :, 1].min(1) > 2.15)&(abs(P[:, :, 0]).min(1) < .66)&(P[:, :, 2].max(1) > .63)
    for _ in range(7):
        L = np.linalg.norm(P-np.roll(P, -1, 1), axis=2); k = near(P)&(L.max(1) > .024)&(shapely.distance(e, shapely.points(P.mean(1)[:, [0, 2]])) < L.max(1)*.8)
        if not k.any(): break
        p, n, l = P[k], N[k], L[k]; s = l > .024; m = (p+np.roll(p, -1, 1))/2; w = n+np.roll(n, -1, 1); w /= np.linalg.norm(w, axis=2, keepdims=True); A, B_ = [P[~k]], [N[~k]]
        Q, M = np.concatenate([p, m], 1), np.concatenate([n, w], 1); c = s.sum(1)
        def out(j, idx): A.append(Q[j][:, idx].reshape(-1, 3, 3)); B_.append(M[j][:, idx].reshape(-1, 3, 3))
        out(c == 3, [[0, 3, 5], [3, 1, 4], [5, 4, 2], [3, 4, 5]])
        for r_ in range(3): r = lambda t: [(x+r_) % 3+(3 if x > 2 else 0) for x in t]; out((c == 1)&s[:, r_], [r([0, 3, 2]), r([3, 1, 2])]); out((c == 2)&~s[:, r_], [r([0, 1, 4]), r([0, 4, 5]), r([5, 4, 2])])
        P, N = np.concatenate(A), np.concatenate(B_)
    from keep import clip
    from scipy.interpolate import NearestNDInterpolator, LinearNDInterpolator
    gx, gv = np.meshgrid(np.linspace(-.66, .66, 90), np.linspace(.05, .46, 70)); q = SB(np.stack([gx.ravel(), gv.ravel()], 1))[0]; Yb = LinearNDInterpolator(q[:, [0, 2]], q[:, 1]); Yn = NearestNDInterpolator(q[:, [0, 2]], q[:, 1])
    def f(p):                                       # gone: inside the lid's edge and not behind the lid's own face
        t = shapely.points(p[:, [0, 2]]); v = shapely.distance(e, t); v = np.where((p[:, 1] > 2.15)&shapely.contains_xy(g, p[:, 0], p[:, 2]), v, -v); z = np.maximum(p[:, 2], .656); y = Yb(p[:, 0], z); y = np.where(np.isfinite(y), y, Yn(p[:, 0], z)); return np.minimum(v, y+.0045-p[:, 1])
    return clip(P, N, f)
