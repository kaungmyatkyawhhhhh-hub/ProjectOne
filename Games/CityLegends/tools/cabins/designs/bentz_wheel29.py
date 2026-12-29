"""The Bentz steering wheels of 29 Dec 2026 (CLA45, CLS63, G63): what the three share. Each car's design keeps its own outlines and sizes and calls these pieces.
Everything in the wheel's own frame (metres, x right, y up, z to the driver). Two parts: 'Wheel' = smooth leather and black plastic (our leather material), 'Pad' = everything with the picture (cushion, silver, keys, badge, holed leather, sewing).
hook(tilt name): 'Pad' wears the car's picture but turns with the wheel; finish(): shade in the corners, faces nobody can see go out."""
import sys
from bentz_wheel29_pics import *
from shapely.ops import unary_union
def hook(name):
    """Call at import. While the builder sorts moving from still pieces 'Pad' is a wheel piece; afterwards it is a pictured one (CabinPlace27: kind Detail)."""
    B = sys.modules.get('__main__'); 
    if not hasattr(B, 'KINDS'): return
    B.GAME['Pad'] = name
    if hasattr(B, 'pad29'): return
    B.pad29 = [False]; k0, a0 = B.kind, B.assemble; B.kind = lambda p: 'Detail' if p == 'Pad' and B.pad29[0] else k0(p)
    def assemble(*a, **k): r = a0(*a, **k); B.pad29[0] = True; return r
    B.assemble = assemble
def put(c, W, part, V, F, uv=None, col=(255, 255, 255), crease=50, N=None):
    """uv: one place (a plain colour), or a place for every corner of every triangle."""
    P = W(np.asarray(V, float)); F = np.asarray(F); N = normals(P, F, crease) if N is None else N; n = len(F); uv = np.zeros(2) if uv is None else np.asarray(uv, float); C = np.asarray(col, float); C = C[F].reshape(-1, 3) if C.ndim == 2 else C
    c.add(part, (P[F].reshape(-1, 3), np.arange(3*n).reshape(-1, 3), np.broadcast_to(uv.reshape(-1, 2) if uv.ndim > 1 else uv, (3*n, 2))), C, None, crease, keep=True, tag='wheel29'); c.L[-1]['n'] = N; return N
def dot(c, name): u = uvbox(c.sheet, name); return A((u[0]+u[2])/2, (u[1]+u[3])/2)              # the middle of a piece: its plain colour
def lay_(c, name, V, box):
    """Corner places in the picture: x0, y0, x1, y1 of the shape cover the piece."""
    u = uvbox(c.sheet, name); a = np.clip((np.asarray(V)[..., 0]-box[0])/(box[2]-box[0]), 0, 1); b = np.clip((np.asarray(V)[..., 1]-box[1])/(box[3]-box[1]), 0, 1); return np.stack([u[0]+a*(u[2]-u[0]), u[1]+b*(u[3]-u[1])], -1)
def tile_(c, name, st, S, per):
    """Metres (triangle x corner x 2) on a picture of S metres that repeats every per."""
    st = st-np.floor(st.min(1)/per+1e-6)[:, None]*A(*per); return lay_(c, name, st, (0, 0, *S))

def rim(c, W, r_of, GW, side, seams, zone, flare, look, period, col, RY=0., smooth_col=None, step=7.5):
    """The leather ring. r_of(sin) = the grip's middle, side(deg) = how thick, seams = where the leathers meet, zone(deg) = True where the holed leather or suede lies,
    flare = [(from, to, how far in)]: there the leather reaches in to the key panel. look = picture of the side zones."""
    T = A(170, 138, 114, 90, 64, 34, 4, -32, -76, -128, -190)[::-1]; e = [s+d for s in seams for d in (-.55, 0, .55)]; b = np.arange(0, 360, step); b = b[[min(abs((x-q+180) % 360-180) for q in seams) > 2.4 for x in b]]
    a = np.unique(np.round(np.r_[b, np.mod(e, 360)], 3)); a = np.r_[a, a[0]+360]; q = rad(a); aw = (a+180) % 360-180; fl = np.zeros(len(a)); f1 = np.zeros(len(a))
    for x0, x1, d in flare: v = ((a-(x0+x1)/2+180) % 360-180)/((x1-x0)/2); k_ = 1-smooth(.62, 1.75, np.abs(v)); fl += d*k_; f1 += k_
    U = rad(T); k = (GW*side(a))[:, None]; dip = np.where([min(abs((x-s+180) % 360-180) for s in seams) < .1 for x in a], .0013, 0.)[:, None]; k = k-dip; inn = smooth(.0, .95, -np.cos(U))[None]
    rr = r_of(np.sin(q))[:, None]+k*np.cos(U)*.93-fl[:, None]*inn; zz = k*np.sin(U)*1.05*(1-.42*inn*f1[:, None])-.0085*inn*f1[:, None]; P = np.stack([rr*np.cos(q)[:, None], rr*np.sin(q)[:, None]+RY, zz], -1); P[-1] = P[0]; P[:, -1] = P[:, 0]
    V, F = grid(P); n = P.shape[1]; i, j = F.min(1)//n, (F % n).min(1); wp = W(V); N = normals(wp, F, 70); mid = (a[1:]+a[:-1])/2; dark = np.array([min(abs((x-s+180) % 360-180) for s in seams) < .55 for x in mid]); zn = np.array([zone((x+180) % 360-180) for x in mid]); lab = np.where(dark[i], 'd', np.where((j == n-2) & (f1[i]+f1[i+1] < .5), 's', np.where(zn[i], 'p', 'l')))
    arc = np.r_[0, np.cumsum(np.linalg.norm(np.diff(np.c_[r_of(np.sin(q))*np.cos(q), r_of(np.sin(q))*np.sin(q)], axis=0), axis=1))]; I, J = np.divmod(F, n); st = np.stack([arc[I], np.abs(U[J]-U[0])*GW*1.05+.05], -1)
    C = A(*(smooth_col or col)); f = lab == 'l'; shine = 1+.22*np.exp(-((aw[I]-90)/52)**2)*np.clip(np.sin(U[J]), 0, 1); put(c, W, 'Wheel', V[F[f]].reshape(-1, 3), np.arange(3*f.sum()).reshape(-1, 3), None, C*shine[f].reshape(-1, 1), N=N[f])
    f = lab == 'd'; put(c, W, 'Wheel', V, F[f], None, (11, 11, 12), N=N[f]); f = lab == 'p'; put(c, W, 'Pad', V, F[f], tile_(c, look, st[f], (.032, .032), (.0032, .0032) if look == 'holes' else (.008, .008)), N=N[f])
    f = lab == 's'; t = st[f].copy(); t[..., 1] = (J[f]-(n-2))*.009; put(c, W, 'Pad', V, F[f], tile_(c, 'sewing', t, (.040, .009), (period/1000, 9.)), N=N[f])

def cushion_(c, W, o, dome, R, hw, y0, y1, xs, ys, depth=.026, bev=.0080, seg=3, dip=.0060, n=28):
    """The airbag's cushion: outline o, soft edge, the leather sinks in round the badge (radius R)."""
    f = lambda x, y: dome(x, y)-dip*smooth(R+.0150, R+.0005, np.hypot(x, y)); ring = lambda r: circle(r, n); g = plate(o, depth, bev, [(ring(R+.0150), 0, 0)], seg=seg, xs=sorted({0., *xs}), ys=ys, bend=dome)
    rs = (R+.0150, R+.0090, R+.0036, R+.0012); q = grid(np.array([np.c_[ring(r), f(ring(r)[:, 0], ring(r)[:, 1])] for r in rs]), cv=True); q = q if np.cross(q[0][q[1][0, 1]]-q[0][q[1][0, 0]], q[0][q[1][0, 2]]-q[0][q[1][0, 0]])[2] > 0 else flip(q)
    V, F = join(g[:2], q); T = V[F]; put(c, W, 'Pad', V, F, lay_(c, 'cushion', np.stack([np.abs(T[..., 0]), T[..., 1]], -1), (0, y0, hw, y1)), crease=62); gleam(c, .55); return f(R, 0)
def badge_(c, W, R, z, n=28, rise=.0016):
    """Black plate, bright ring, the shield standing up from it: one closed skin, nothing lies on top of anything."""
    s = shield(SH)*(R-.0014); g = plate(circle(R-.0014, n), .001, 0, [(inset(s, -.0006), 0, 0)]); g = (g[0][:], g[1][np.abs(g[0][g[1]][..., 2]).max(1) < 1e-9]); f = W.at(0, 0, z); L = lambda V: lay_(c, 'badge', V, (-(R-.0014), -(R-.0014), R-.0014, R-.0014))
    put(c, f, 'Pad', *g, L(g[0][g[1]])); V, F = disc(inset(s, .0011), rise); put(c, f, 'Pad', V, F, L(V[F])); o, i = inset(s, -.0006), inset(s, .0011); w = inset(s, .0001); sk = c.sheet.sw('chrome')
    q = grid(np.array([np.c_[o, 0*o[:, 0]], np.c_[w, 0*o[:, 0]+rise*1.12], np.c_[i, 0*o[:, 0]+rise]]), cv=True); v = q[0][q[1]]; q = q if np.cross(v[:, 1]-v[:, 0], v[:, 2]-v[:, 0])[:, 2].sum() > 0 else flip(q); put(c, f, 'Pad', *q, sk, crease=40)
    q = lathe([(R-.0016, -.0004), (R-.0010, .0017), (R+.0006, .0021), (R+.0016, .0008), (R+.0018, -.0030)], n); put(c, f, 'Pad', *q[:2], sk, crease=70)
def oc(P): P = np.asarray(P, float); return P if Polygon(P).exterior.is_ccw else P[::-1]
def tidy(g, r=.0025, e=.0006):
    """Outline(s) with soft corners and no slivers."""
    g = g.buffer(-r, quad_segs=3).buffer(2*r, quad_segs=3).buffer(-r, quad_segs=3).simplify(.00012); out = []
    for p in getattr(g, 'geoms', [g]):
        if p.area < 1e-5: continue
        L = []
        for ring in (p.exterior, *p.interiors): q = np.array(ring.coords)[:-1]; q = q[np.linalg.norm(q-np.roll(q, 1, 0), axis=1) > e]; L.append(oc(q))
        out.append((L[0], L[1:]))
    return out
def gleam(c, lo=.56, hi=1.):
    """The light a satin surface catches: faces turned up are bright, faces turned down dark, a little brighter towards the top."""
    l = c.L[-1]; n, y = l['n'], l['p'][..., 1]; t = .82+.60*np.clip(n[..., 1]-.36, -1, 1)+.12*np.clip((y-y.mean())/.08, -1, 1); l['c'] = l['c']*np.clip(t, lo, hi)[..., None]
def silver_(c, W, S, lb, openings=(), depth=.011, bev=.0028, seg=2, xs=(), ys=()):
    """The satin metal: S = shapely shape; openings = outlines for keys (dark ground 6 mm under the face). The back is closed with a black skin."""
    sk = dot(c, 'silver'); blk = c.sheet.sw('black')
    for o, inn in tidy(S):
        h = [q for q in openings if Polygon(o).contains(Polygon(q).representative_point())]; g = plate(o, depth, bev, [(q, depth, bev) for q in inn]+[(q, .0062, .0008) for q in h], seg=seg, xs=xs, ys=ys, bend=lb); put(c, W, 'Pad', *g[:2], sk, crease=58)
        gleam(c)
        for G in getattr(unary_union([Polygon(q).buffer(.0014, join_style=2) for q in h]), 'geoms', [unary_union([Polygon(q).buffer(.0014, join_style=2) for q in h])] if h else []):
            V, F = fill(oc(np.array(G.exterior.coords)[:-1]), (), [x for x in xs], []); put(c, W, 'Pad', np.c_[V, lb(V[:, 0], V[:, 1])-.0060], F, blk)
        V, F = fill(inset(o, .0004), inn, xs, ()); put(c, W, 'Wheel', np.c_[V, lb(V[:, 0], V[:, 1])-depth+.0004], F[:, ::-1], None, (16, 16, 17))
def bil(q):
    """-1..1 square -> the four corners q (upper left, upper right, lower right, lower left)."""
    q = np.asarray(q, float); return lambda x, y: ((1-x)*(1+y)/4)[..., None]*q[0]+((1+x)*(1+y)/4)[..., None]*q[1]+((1+x)*(1-y)/4)[..., None]*q[2]+((1-x)*(1-y)/4)[..., None]*q[3]
def keys_(c, W, q, lb, name, up=.0002, ribs=True, bev=.0007):
    """Five keys with gaps and four thin ribs on the diagonals, their faces from the picture `name` (50 x 34 mm); q = the corners of the field."""
    m = bil(q); u0, v0, u1, v1 = c.sheet.uv[name]
    for k in KQ:
        o = oc(np.array(k, float)*[1, -1]); g = plate(o, 5.0, .7, uvbox=(0, -34, 50, 0, u0, v0, u1, v1)); V = m(g[0][:, 0]/25-1, g[0][:, 1]/17+1); V = np.c_[V, lb(V[:, 0], V[:, 1])+up+g[0][:, 2]/1000]; put(c, W, 'Pad', V, g[1], g[2][g[1]])
    if ribs:
        for sx in (-1, 1):
            for sy in (-1, 1): a, b = A(sx*.90, sy*.90), A(sx*.42, sy*.40); a, b = m(*a[:, None])[0], m(*b[:, None])[0]; d = unit(b-a); n = A(-d[1], d[0])*.00042; g = plate(oc(np.array([a-n, b-n, b+n, a+n])), .0030, 0, bend=lambda x, y: lb(x, y)-.0002); put(c, W, 'Pad', *g[:2], c.sheet.sw('dark'), crease=30)
def button_(c, W, q, lb, name, up=.0004):
    """A small key in its opening; q = corners upper left, upper right, lower right, lower left (as the sign reads)."""
    m = bil(q); g = plate(rect(2, 2), .0050, 0); o = oc(m(*np.array(rect(2, 2)).T)); g = plate(inset(o, .0007), .0052, .0008, seg=1); V = g[0]; f = np.linalg.lstsq(np.c_[np.asarray(q), np.ones(4)], A((0, 1), (1, 1), (1, 0), (0, 0)), rcond=None)[0]; st = np.clip(np.c_[V[:, :2], np.ones(len(V))]@f, 0, 1); V = np.c_[V[:, :2], lb(V[:, 0], V[:, 1])+up+V[:, 2]]; put(c, W, 'Pad', V, g[1], lay_(c, name, st[g[1]], (0, 0, 1, 1)), crease=40); gleam(c)
def paddle_(c, W, s, o, bend, col, at):
    """A shift tab: pressed metal, softly dished, round edge; at = its hinge."""
    n = 'PaddleL' if s < 0 else 'PaddleR'; o = oc(np.asarray(o)*[-s, 1]); xm = np.mean(o[:, 0]); g = plate(o, .0040, .0013, seg=1, back=True, xs=(xm,), ys=(.030,), bend=lambda x, y: bend(x, y)-.0016*np.clip(1-((x-xm)/.020)**2, 0, 1)); c.add(n, g[:2], col, W, 60)
    gleam(c, .55)
    if at is not None: c.info.setdefault('moves', {})[n] = dict(part=n, at=W(at).round(4).tolist(), axis=W.y.round(4).tolist())
def finish(c, W, n0, most=9000, metal=.45):
    """Shade in the corners from the wheel itself, then the faces nobody can see from any side go out (the wheel turns as one, so this holds in every position)."""
    L = [l for l in c.L[n0:] if l['part'] in ('Wheel', 'Pad')]; T = Tree(np.concatenate([l['p'] for l in c.L[n0:]])); k = np.arange(40)+.5; h = np.sqrt(k/40); a = k*2.399963; D = np.stack([h*np.cos(a), h*np.sin(a), np.sqrt(1-h*h)], 1); tot = out = 0
    for l in L:
        P, N = l['p'], l['n']; m = P.mean(1, keepdims=True); s = shade((P+(m-P)*.05).reshape(-1, 3), N.reshape(-1, 3), T, .042, 64, .0005).reshape(-1, 3); lo = .32 if l['part'] != 'Pad' else metal if np.ptp(l['uv'], axis=(0, 1)).max() < 1e-9 else .45; l['c'] = l['c']*(lo+(1-lo)*np.clip(s*1.12, 0, 1))[..., None]      # (metal: how dark one-colour pieces may get in their corners)
        fn = unit(np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0])); see = np.zeros(len(P), bool); t = unit(np.cross(fn, np.where(np.abs(fn[:, :1]) < .9, A(1, 0, 0), A(0, 1, 0)))); b = np.cross(fn, t)
        for w in A((1, 1, 1), (6, 1, 1), (1, 6, 1), (1, 1, 6), (4, 4, 1), (1, 4, 4), (4, 1, 4)):
            q = np.where(~see)[0]
            if not len(q): break
            o = np.einsum('j,njc->nc', w/w.sum(), P[q])+fn[q]*.0002; d = (D[None, :, :1]*t[q, None]+D[None, :, 1:2]*b[q, None]+D[None, :, 2:]*fn[q, None]); x, _ = T.hit(np.repeat(o, len(D), 0), d.reshape(-1, 3), .6); see[q] = (x.reshape(len(q), -1) >= .5999).any(1)
        out += (~see).sum(); tot += see.sum()
        for z in ('p', 'n', 'uv', 'c'): l[z] = np.asarray(l[z])[see]
    c.L[:] = [l for l in c.L if len(l['p'])]; pd = sum(len(l['p']) for l in c.L if l['part'].startswith('Paddle')); print('  wheel: %d triangles (Wheel %d, Pad %d, paddles %d), %d hidden ones left out' % (tot+pd, *(sum(len(l['p']) for l in c.L if l['part'] == x) for x in ('Wheel', 'Pad')), pd, out)); assert tot+pd <= most
