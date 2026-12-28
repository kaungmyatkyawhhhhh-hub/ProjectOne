"""BNW M3 F80: colours and surfaces. The shared F8x pieces are drawn in the coupe's orange-red; here they become black leather with light grey thread.
Doors and carbon wear tiles of the car's own picture (one part per door, 22 parts are the limit), each black with its own shine: leather, soft plastic, hard plastic, rubber."""
from bnw_f8x import *
from scipy.ndimage import gaussian_filter
LEA, SOF, HAR, RUB, THR = (31, 30, 30), (45, 45, 48), (35, 36, 39), (19, 19, 20), (128, 128, 131)
# (28 Dec: Roblox ignores corner colours on parts with our picture, the doors were white: the tiles themselves are dark now)
BASE = 218.; DARK = dict(hide=(46, 45, 46), soft=(33, 33, 36))                                                                                  # how light the grey tiles are: a corner colour of col*255/BASE gives col
def redraw(p, rgb, r): p.I[0] = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)); p.I[1] = Image.fromarray(np.clip(r*255, 0, 255).astype(np.uint8)); p.D[0], p.D[1] = ImageDraw.Draw(p.I[0]), ImageDraw.Draw(p.I[1])
def grain(r, much, fine, seed, per=40):
    """A tile that repeats every `per` mm without a seam: grain, soft clouds, a few thin creases when much is big; the shine moves with it."""
    def d(p):
        n = round(per*p.k); g = np.random.default_rng(seed); F = lambda s: (lambda q: q/q.std())(gaussian_filter(g.normal(size=(n, n)), s*p.k, mode='wrap')); a, b = F(fine), F(5.); v = BASE*(1+much*a+.028*b); s = r-.045*b+much*.8*a; W, H = p.I[0].size; T_ = lambda z: np.tile(z, (H//n+2, W//n+2))[:H, :W]; redraw(p, T_(v)[..., None]*np.ones(3), T_(np.clip(s, .1, .95)))
    return d
def twill(p):
    """2 x 2 carbon under clear lacquer, bundles of 3 mm."""
    W, H = p.I[0].size; y, x = np.mgrid[:H, :W]; X, Y = (x+.5)/p.k/3, (y+.5)/p.k/3; i, j = np.floor(X).astype(int), np.floor(Y).astype(int); fx, fy = X-i, Y-j; up = (i+j) % 4 < 2; a = np.where(up, fx, fy); l = np.where(up, (i+j) % 4+fy, (i+j) % 4-2+fx)/2
    v = np.where(up, 84, 22)*(.62+.38*np.sin(pi*np.clip(l, 0, 1)))*(1-.55*np.abs(2*a-1)**5); redraw(p, v[..., None]*[.97, .985, 1.02], np.full((H, W), .09))
TILE = dict(hide=(.170, .040), soft=(.170, .040), twill=(.072, .012))                        # size and repeat in metres
def more(s):
    s.items = [i for i in s.items if i[0] not in ('perf', 'win', 'mesh')]; L = np.array([29, 28, 28])
    def perf(p):
        p.box(0, 0, p.w, p.h, L+17, .60)
        for i, y in enumerate(np.arange(1, p.h, 2.05)): [p.dot(x, y, .45, (9, 9, 9), .85) for x in np.arange(1+(i % 2)*1.0, p.w, 2.05)]
    s.put('perf', 196, 150, perf, 1.25); s.put('hide', 170, 170, grain(.50, .035, .55, 5), 1.); s.put('soft', 170, 170, grain(.74, .055, .75, 8), 1.); s.put('twill', 72, 72, twill, 2.2)
    def rw(p): p.box(0, 0, p.w, p.h, (12, 12, 13), .14, rad=3); p.box(5, 4, 23, 28, KEYC, .45, rad=1.5); p.box(6.5, 16, 21.5, 27, (56, 57, 61), .4, rad=1); icon(p, 'window', 14, 10, 6.4, LIT, .5)
    s.put('rwin', 28, 32, rw, 1.9)
    def w4(p):                                                                               # driver's door: mirror knob, four window switches
        p.box(0, 0, p.w, p.h, (12, 12, 13), .14, rad=3); p.dot(21, 10.5, 7.5, KEYC, .45); [p.line([(21+np.sin(a)*4.6-np.cos(a)*1.3, 10.5-np.cos(a)*4.6-np.sin(a)*1.3), (21+np.sin(a)*6.2, 10.5-np.cos(a)*6.2), (21+np.sin(a)*4.6+np.cos(a)*1.3, 10.5-np.cos(a)*4.6+np.sin(a)*1.3)], .5, LIT) for a in np.arange(4)*pi/2]
        for x in (3, 22):
            for y in (22, 47): p.box(x, y, x+17, y+22, KEYC, .45, rad=1.5); p.box(x+1.5, y+11, x+15.5, y+21, (54, 55, 59), .4, rad=1); icon(p, 'window', x+8.5, y+6, 5.6, LIT, .5)
    def mesh(p): p.box(0, 0, p.w, p.h, (84, 85, 88), .5); [[p.dot(x, y, .62, (10, 10, 11)) for x in np.arange(1+(i % 2)*1.15, p.w, 2.3)] for i, y in enumerate(np.arange(1, p.h, 2.0))]
    s.put('mesh', 100, 100, mesh, 1.3); s.put('win4', 42, 72, w4, 1.9)
    def rc(p):                                                                               # the strip under the rear vents: two keys, a turning knob between them
        p.box(0, 0, p.w, p.h, PIANO, .16, rad=2)
        for x, t in ((5, 'fan'), (79, 'car')): p.box(x, 7, x+28, 29, KEYC, .5, rad=1.5); p.line([(x+1, 7.6), (x+27, 7.6)], .35, (74, 75, 79)); icon(p, t, x+14, 18, 9, LIT, .6)
        p.dot(56, 18, 15, (15, 15, 17), .3); [p.arc(56, 18, 14.6, a, a+14, 1.1, (40+int((a+130)*.8), 60, 210-int((a+130)*.7))) for a in range(-130, 116, 22)]
    s.put('rclim', 112, 36, rc, 1.6)
def calm(s, top=122):
    """Bare metal is never near white in the colour picture: the game's sun would burn it out. The light silver is brought to `top` of 255."""
    c = np.asarray(s.out[0]).astype(float); m = np.asarray(s.out[2])/255.; l = c.max(2); k = np.where(l > 40, np.minimum(1, (top*(l/214)**.35)/np.maximum(l, 1)), 1); f = 1+(k-1)*np.clip(m*1.3, 0, 1); s.out[0] = Image.fromarray(np.clip(c*f[..., None], 0, 255).astype(np.uint8)); return s
def black(c):
    """The coupe's orange-red -> black leather, its threads -> light grey."""
    for l in c.L:
        if l['part'].split('.')[-1] == 'Detail': continue
        C = np.array(l['c'], float); r, g = C[..., 0], np.maximum(C[..., 1], 1); q = r/g; big = (q > 3.4) & (r > 100); dark = (q > 3.4) & ~big; t = (q > 1.35) & ~big & ~dark
        if big.any(): C[big] = np.outer(r[big]/(158 if r[big].mean() > 160 else 150), LEA)
        C[dark] = (12, 12, 12); C[t] = THR; l['c'] = C
def paint(c, want, col, part=None):
    """Another black (and material) for the pieces that want(l) picks; the soft clouds stay."""
    for l in c.L:
        if want(l): C = np.array(l['c'], float); l['c'] = C/max(C.mean(), 1)*np.mean(col)*(np.array(col)/np.mean(col)); l['part'] = part or l['part']
def dark(path):
    """Run on the exported colour picture: brings the two light tiles down to DARK (done for the picture in the game)."""
    from PIL import Image as I; im = I.open(path); a = np.asarray(im).astype(float).copy(); a[295:469, 302:476, :3] *= np.array(DARK['hide'])/BASE; a[295:469, 476:650, :3] *= np.array(DARK['soft'])/BASE; I.fromarray(a.clip(0, 255).round().astype(np.uint8), im.mode).save(path)
def dress(c, l, look, keep=True):
    """Lays the repeating tile on a piece by the side it faces most; triangles too long for the tile are halved."""
    S, q = TILE[look]; most = (S-q)*.98; p, n, col = l['p'], l['n'], np.array(l['c'], float); f = np.abs(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])).argmax(1)[:, None]; x, y, z = np.moveaxis(p, -1, 0); st = np.stack([np.where(f == 0, z, x), np.where(f == 1, z, y)], -1)
    for _ in range(16):
        e = np.ptp(st, axis=1).max(1); b = np.where(e > most)[0]
        if not len(b): break
        d = np.linalg.norm(p-np.roll(p, -1, 1), axis=2)[b]; k = d.argmax(1); r = [(k+i) % 3 for i in range(3)]; new = []
        for X in (p, n, col, st): u, v, w = (X[b, i] for i in r); h = (u+v)/2; new.append(np.concatenate([np.delete(X, b, 0), np.stack([u, h, w], 1), np.stack([h, v, w], 1)]))
        p, n, col, st = new
    st = st-np.floor(st.min(1)/q+1e-6)[:, None]*q; u = c.sheet.uv[look]; l.update(p=p, n=unit(n), c=np.clip(col*255/BASE, 0, 255) if keep else np.full(p.shape, 255.), uv=A(u[0], u[1])+np.clip(st/S, .002, .998)*A(u[2]-u[0], u[3]-u[1]))
def finish_look(c):
    """After thinning: carbon and doors into the picture part."""
    for l in c.L:
        D, _, k = l['part'].rpartition('.')
        if k == 'Gloss': dress(c, l, 'twill', False); l['part'] = D+'.Detail' if D else 'Detail'
        elif D.startswith('Door') and k in ('Leather', 'Hard'): dress(c, l, 'hide' if k == 'Leather' else 'soft'); l['part'] = D+'.Detail'
