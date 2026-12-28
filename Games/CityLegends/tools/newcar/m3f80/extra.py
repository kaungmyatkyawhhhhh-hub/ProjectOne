"""Back underside: painted valance between the pipes, four round pipes, dark mesh behind the front openings."""
from flank import *; from keep import take
def pipes(B):
    for x in (.262, .362):
        o = (x, 2.412, .3285); r = .0455                                         # (radius, back from the tip)
        lathe(B, 'Body_Exhaust', o, (0, 1, 0), [(r-.002, -.20), (r-.0005, -.12), (r, -.01), (r+.0004, -.003), (r-.0005, .0), (r-.0030, .0012), (r-.0052, .0), (r-.0060, -.004)], 40, True, sharp=50)
        lathe(B, 'Body_Steel', o, (0, 1, 0), [(r-.0060, -.004), (r-.0068, -.045)], 40, True, sharp=50)
        lathe(B, 'Body_Under', o, (0, 1, 0), [(r-.0068, -.045), (r-.0075, -.16), (.001, -.165)], 24, True, sharp=50)
def valance(B):
    # section of the painted piece: from under the bumper's edge down between the pipes, set back like the real one
    top, low = .402, .312; xl = lambda z: np.interp(z, [low, .345, top], [.205, .172, .172])
    def S(q):
        x, z = q[..., 0], q[..., 1]; f = lambda x, z: (x, 2.427-.10*x*x-.55*np.clip(.36-z, 0, 1)**1.35-.012*np.clip((z-.385)/.02, 0, 1)**2, z)
        return surf(f)(q)
    T = lambda q: (S(q)[0], S(q)[1]*np.where(S(q)[1][..., 1:2] < 0, -1, 1))
    h_ = rounded([(.205, low, 0), (.200, .33, .03), (.196, .3705, .022), (.225, .3895, .02), (.31, .3935, .05), (.383, .3855, .04), (.419, .3585, .04), (.443, .3275, 0), (.4595, .331, 0), (.4345, .3665, .04), (.397, .3950, .04), (.31, .404, 0)], n=5)      # the painted lip runs on over the pipes and down to the bumper's corner
    o = np.vstack([h_, h_[::-1]*[-1, 1]])
    panel(B, 'Body_Paint_BumperR', T, o, r=.005, depth=.03, gu=np.linspace(-.3, .3, 13), gv=np.linspace(low, top, 8), seg=.03, steps=3)
    panel(B, 'Body_Under', flat((0, 2.395, 0), (-1, 0, 0), (0, 0, 1)), rect(-.43, .285, .43, .42, .03), r=.003, depth=.02)
def build(B): pipes(B); valance(B)
def honeycomb(B):
    """the wide six-sided mesh in the three front openings: thin ridged bars just ahead of the M4's dark backing"""
    P, N = take('Body_Grille_B'); from keep import comps; l = comps(P); w, h = .0215, .0098                 # half a cell wide, half a cell high
    for i in range(l.max()+1):
        q = P[l == i]; c = q.reshape(-1, 3); A = lambda x, z: np.stack([np.ones_like(x), x, x*x, z], -1); k = np.linalg.lstsq(A(c[:, 0], c[:, 2]), c[:, 1], rcond=None)[0]; Y = lambda x, z: A(x, z)@k-.007
        g = unary_union([Polygon(t[:, [0, 2]]).buffer(1e-4) for t in q if Polygon(t[:, [0, 2]]).area > 1e-9]); x0, z0, x1, z1 = g.bounds; E = {}
        for a in range(int((x1-x0)/(1.5*w))+3):
            for b in range(int((z1-z0)/(2*h))+3):
                cx, cz = x0+a*1.5*w, z0+(b*2+(a % 2))*h; v = [(cx+w*math.cos(t)*1.0, cz+h*math.sin(t)/math.sin(math.pi/3)) for t in np.arange(6)*math.pi/3]
                for s in range(6): e = tuple(sorted((tuple(np.round(v[s], 5)), tuple(np.round(v[(s+1) % 6], 5))))); E[e] = 1
        for a, b in E:
            m = LineString([a, b]).intersection(g)
            if m.geom_type != 'LineString' or m.length < .002: continue
            a, b = (np.array(p) for p in (m.coords[0], m.coords[-1])); d = (b-a)/np.linalg.norm(b-a); n = np.array([-d[1], d[0]])*.0021; r = []
            for o, y, nn in ((n, .005, (n[0]/.0021, -.35, n[1]/.0021)), (0*n, -.0015, (0, -1., 0)), (-n, .005, (-n[0]/.0021, -.35, -n[1]/.0021))): p = np.array([a+o, b+o]); r.append((np.stack([p[:, 0], Y(p[:, 0], p[:, 1])+y, p[:, 1]], 1), np.tile(np.array(nn, float), (2, 1))))
            strip(B, 'Body_Mesh', r, closed=False)
def build(B): pipes(B); valance(B); honeycomb(B)

def liners(B):
    """four clean wheel houses instead of the M4's crumpled ones: a round roof inside the arch and a flat wall behind the wheel"""
    from flank import F
    for yc, r in ((-1.406, .392), (1.4095, .398)):
        t = np.radians(np.linspace(-6, 186, 33)); y, z = yc+r*np.cos(t), .335+r*np.sin(t); xo = np.array([min(float(F(np.clip(a, -.75, 2.2), max(b, .30))), .93) if yc > 0 else .885-.10*np.clip((b-.50)/.25, 0, 1)*0 for a, b in zip(y, z)])-np.where((yc > 0)&(y < 1.36), .062, .040); xi = .56
        a, b = np.stack([xo, y, z], 1), np.stack([0*y+xi, y, z], 1); n = -np.stack([0*t, np.cos(t), np.sin(t)], 1); i = np.arange(len(t)-1); j = i+1
        P = np.concatenate([np.stack([a[i], b[j], a[j]], 1), np.stack([a[i], b[i], b[j]], 1)]); N = np.concatenate([np.stack([n[i], n[j], n[j]], 1), np.stack([n[i], n[i], n[j]], 1)]); g = np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]); k = (g*N[:, 0]).sum(1) < 0; P[k] = P[k][:, ::-1]; N[k] = N[k][:, ::-1]
        B.add('Body_Under', P, N, True); c = np.array([xi, yc, .335]); W = np.stack([np.broadcast_to(c, b[i].shape), b[i], b[j]], 1); m = np.cross(W[:, 1]-W[:, 0], W[:, 2]-W[:, 0])[:, 0] < 0; W[m] = W[m][:, ::-1]; B.add('Body_Under', W, np.broadcast_to([1., 0, 0], W.shape).copy(), True)
_b = build
def build(B):
    _b(B); liners(B); out = []
    for P, N in B.d['Body_Mesh']: P, N = np.asarray(P, float).copy(), np.asarray(N, float); g = np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]); m = (g*N.mean(1)).sum(1) < 0; P[m] = P[m][:, ::-1]; g[m] *= -1; g /= np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-12); out.append((P, np.repeat(g[:, None], 3, 1)))
    B.d['Body_Mesh'] = out
