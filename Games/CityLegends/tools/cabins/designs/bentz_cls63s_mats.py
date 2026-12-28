"""bentz_cls63s, repair round: carbon you can see, leather with creases and uneven sheen, and the rubber that stays inside."""
from kit import *
from scipy.ndimage import gaussian_filter
import ct9a as E
PER_L = .048                                                                                 # the leather repeats every 48 mm
def redraw(p, rgb, r):
    """Puts finished pictures (0..255, 0..1) in the pen."""
    p.I[0] = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)); p.I[1] = Image.fromarray(np.clip(r*255, 0, 255).astype(np.uint8)) if np.ndim(r) else Image.new('L', p.I[0].size, int(r*255)); p.D[0], p.D[1] = ImageDraw.Draw(p.I[0]), ImageDraw.Draw(p.I[1])
def twill(p):
    """Carbon under clear lacquer: 2 x 2 twill, bundles of 3 mm, true size, light ones on nearly black ones; the shine is in the roughness picture (the LFA's way)."""
    W, H = p.I[0].size; k = p.k; y, x = np.mgrid[:H, :W]; X, Y = (x+.5)/k/3, (y+.5)/k/3; i, j = np.floor(X).astype(int), np.floor(Y).astype(int); fx, fy = X-i, Y-j; up = (i+j) % 4 < 2
    a = np.where(up, fx, fy); l = np.where(up, (i+j) % 4+fy, (i+j) % 4-2+fx)/2; v = np.where(up, 104, 25)*(.62+.38*np.sin(pi*np.clip(l, 0, 1)))*(1-.55*np.abs(2*a-1)**5)*(1+.05*np.sin(a*2*pi*5)); redraw(p, v[..., None]*[.97, .985, 1.02], .07)
def hide(col, seed=5, dark=.11, r=.44):
    """Leather: fine grain, soft lighter and darker places, short thin creases that mostly run one way. Repeats without a seam. Creases are duller, worn places shine more."""
    def d(p):
        k = p.k; n = round(PER_L*1000*k); g = np.random.default_rng(seed); F = lambda s: (lambda q: q/q.std())(gaussian_filter(g.normal(size=(n, n)), s, mode='wrap')); C = Image.new('L', (3*n, 3*n), 0); D = ImageDraw.Draw(C)
        for _ in range(34):
            x, y = g.uniform(0, n, 2); a = g.normal(.15, .38); L = g.uniform(5, 15)*k; t = np.linspace(-.5, .5, 9); b = g.normal(0, .16); w = g.uniform(.35, .75)*k; c = int(g.uniform(110, 255))
            px_ = x+L*(t*np.cos(a)-b*(t*t-.1)*np.sin(a)); py_ = y+L*(t*np.sin(a)+b*(t*t-.1)*np.cos(a))
            for ox in (0, 1, 2):
                for oy in (0, 1, 2): D.line([(u+ox*n, v+oy*n) for u, v in zip(px_, py_)], fill=c, width=max(1, round(w)))
        q = gaussian_filter(np.asarray(C, np.float32)[n:2*n, n:2*n]/255, .22*k, mode='wrap'); lip = np.roll(q, (round(.55*k), 0), (0, 1)); m = F(7*k); v = 1+.045*F(.30*k)+.016*m-dark*q+.45*dark*np.clip(lip-q, 0, 1); s = r-.026*m+.10*q+.02*F(.5*k)
        W, H = p.I[0].size; T_ = lambda z: np.tile(z, (H//n+2, W//n+2))[:H, :W]; redraw(p, T_(v)[..., None]*A(*col), T_(np.clip(s, .24, .7)))
    return d
def dress(c, l, look, st, S, q):
    """Lays the repeating tile on a piece; triangles too long for the tile are halved."""
    S, q = A(*S), A(*q); most = min(S-q)*.98; p, n, col = l['p'], l['n'], np.array(l['c'], float)
    for _ in range(16):
        e = np.linalg.norm(p-np.roll(p, -1, 1), axis=2); b = np.where(e.max(1) > most)[0]
        if not len(b): break
        k = e[b].argmax(1); r = [(k+x) % 3 for x in range(3)]; new = []
        for X in (p, n, col, st): x, y, z = (X[b, i] for i in r); h = (x+y)/2; new.append(np.concatenate([np.delete(X, b, 0), np.stack([x, h, z], 1), np.stack([h, y, z], 1)]))
        p, n, col, st = new
    st = st-np.floor(st.min(1)/q+1e-6)[:, None]*q; u = c.sheet.uv[look]; l.update(p=p, n=unit(n), c=np.full(p.shape, 255.), uv=A(u[0], u[1])+np.clip(st/S, .001, .999)*A(u[2]-u[0], u[3]-u[1]))
def flat_st(p):
    """Metres on a flat-ish piece, seen from the side it faces most."""
    k = np.abs(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])).argmax(1)[:, None]; x, y, z = np.moveaxis(p, -1, 0); return np.stack([np.where(k == 0, z, x), np.where(k == 1, z, y)], -1)
EYES = [A(x*q, y, z) for x, y, z in ((.36, .35, -.1), (.40, .05, -.65), (.40, -.20, -.70), (.45, .0, -.2), (.36, .35, .85), (.40, -.15, .55), (.12, .15, -.70)) for q in (-1, 1)]
def tuck(c, car, n0):
    """The rubber skins that the builder lays by itself: a corner that lies behind the body goes back in front of it (9 mm along the look), a piece wholly behind it goes."""
    B = Tree(car.tris(lambda k: ('Paint' in k or 'Trim_' in k or 'Window' in k) and not k.startswith('src/'))); out = moved = 0
    for l in c.L[n0:]:
        P = np.array(l['p'], float); V = np.concatenate([P.reshape(-1, 3), P.mean(1)]); best = np.full(len(V), 9.); at = V.copy()
        for e in EYES:
            d = V-e; L = np.maximum(np.linalg.norm(d, axis=1), 1e-6); d = d/L[:, None]; t, _ = B.hit(np.repeat(e[None], len(V), 0), d, 9); g = np.where(L-t > .0015, L-t, 0); b = g < best; best[b] = g[b]; at[b] = (e+d*(t-.009)[:, None])[b]
        m = len(P); bad = best[:3*m].reshape(-1, 3) > 0; gone = bad.all(1) & (best[3*m:] > 0); Q = np.where(bad[..., None], at[:3*m].reshape(-1, 3, 3), P); e0 = np.linalg.norm(P-np.roll(P, 1, 1), axis=2).max(1); gone |= bad.any(1) & (np.linalg.norm(Q-np.roll(Q, 1, 1), axis=2).max(1) > e0+.02)
        out += gone.sum(); moved += (bad.any(1) & ~gone).sum(); l['p'] = Q; k = ~gone
        for a in ('p', 'n', 'uv', 'c'): l[a] = np.asarray(l[a])[k]
    print('  rubber tucked in: %d triangles drawn back, %d left out' % (moved, out))
def hook(main):
    """build.py lays the rubber in seal(); this runs right after it."""
    f = getattr(main, 'seal', None); g = getattr(main, 'shade', None)
    if g is not None and not getattr(g, 'lifts', False):                                     # baked shade is measured from just above the sewn seams: they no longer leave dark smudges on the leather
        def shade(P, N, tree, far=.35, rays=64, lift=.0012): return g(P, N, tree, far, rays, .0048 if far == .30 else lift)
        shade.lifts = True; main.shade = shade
    if f is None or getattr(f, 'tucks', False): return
    def seal(c, car, *a, **k): n0 = len(c.L); n = f(c, car, *a, **k); tuck(c, car, n0); return n
    seal.tucks = True; main.seal = seal
def thin(c, tol=.00065, emax=.13):
    """(ct9a's, with longer triangles where the leather picture is big enough.) Every piece (flat pictures left out) with only as many triangles as its shape needs; the shine stays as it was drawn."""
    a = b = 0
    for l in c.L:
        cloth = 'st' in l
        if l['tag'] or len(l['p']) < 40 or l['part'].startswith('Needle') or not cloth and np.ptp(l['uv'].reshape(-1, 2), axis=0).max() > 1e-9: continue
        p = l['p'].reshape(-1, 3); _, i, inv = np.unique(np.round(p/2e-6).astype(np.int64), axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); V = p[i]; F = inv.reshape(-1, 3).astype(np.int64); F0 = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]; G = E._thin(V, F0.copy(), l['tol'] if 'tol' in l else .00095 if l['part'] in ('Leather', 'Suede', 'Carpet') or cloth and l['look'] == 'weave' else .00095 if l['part'].startswith('Door') else tol, .070 if cloth and l['look'] in ('redl', 'blkl') else .055 if cloth else emax, float(np.cos(rad(16)))); a += len(F); b += len(G)
        o = np.argsort(inv, kind='stable'); st = np.r_[0, np.cumsum(np.bincount(inv, minlength=len(V)))]; N0, C0 = l['n'].reshape(-1, 3), l['c'].reshape(-1, 3); fn = unit(np.cross(V[G[:, 1]]-V[G[:, 0]], V[G[:, 2]]-V[G[:, 0]])); n, col = np.zeros((len(G), 3, 3)), np.zeros((len(G), 3, 3))
        for f in range(len(G)):
            for k in range(3): r = o[st[G[f, k]]:st[G[f, k]+1]]; j = r[np.argmax(N0[r]@fn[f])]; n[f, k] = N0[j]; col[f, k] = C0[j]
        l.update(p=V[G], n=n, c=col, uv=E.tiled(c, l['look'], l['st'].reshape(-1, 2)[i][G]) if cloth else np.broadcast_to(l['uv'][:1, :1], (len(G), 3, 2)).copy())
        if cloth: l['st'] = l['st'].reshape(-1, 2)[i][G]
    print('  thinner: %d -> %d triangles' % (a, b)); return c
