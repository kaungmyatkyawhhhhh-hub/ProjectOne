"""What sits on the sides: flares, wheel houses, rub strips, handles, hinges, steps, side pipes, flaps, vent strips."""
from side import *

def open_sweep(B, part, path, prof, up, mirror=True, **k): sweep(B, part, path, prof, up, mirror, **k)
def smooth_line(p, m=.03): p = densify(np.vstack([p]), m); return p
def path_of(a, m=.045):                          # the arch line, evenly dense, open
    out = [a[0]]
    for q, b in zip(a, a[1:]): k = max(1, int(math.ceil(np.linalg.norm(b-q)/m))); out += [q+(b-q)*i/k for i in range(1, k+1)]
    return np.array(out)

def flares(B):
    # across the flare: (away from the opening, outwards x). Broad rounded face, turned-in lip, soft shoulder down to the body
    face = [(.0, -.010), (.000, .074), (.0012, .0810), (.0050, .0860), (.0110, .0885), (.0185, .0888), (.0560, .0815), (.0635, .0785), (.0690, .0728), (.0725, .0650), (.0790, .0300), (.0805, .012), (.0805, -.012)]
    inner = [(.074, -.012), (.0725, .029), (.0665, .062), (.0625, .070), (.0560, .0745), (.0185, .0815), (.0110, .0810), (.0075, .077), (.007, .072), (.007, -.010)]
    prof = np.array([(-s, w) for s, w in face+inner])
    for a, z0, z1 in ((ARCH1, .462, .462), (ARCH2, .452, .585)):
        p = path_of(a); k = np.arange(len(p)); mid = len(p)//2
        def cut(p, z):                             # start the line exactly at height z
            i = next(i for i in range(len(p)) if p[i][1] > z); q = p[i-1]+(p[i]-p[i-1])*(z-p[i-1][1])/(p[i][1]-p[i-1][1]); return np.vstack([[q], p[i:]])
        p = cut(p, z0); p = cut(p[::-1], z1)[::-1]
        x = np.array([XS(y, .757) for y, z in p])+.002; P = np.stack([x, p[:, 0], p[:, 1]], 1); sweep(B, 'Body_Paint_Flare', P, prof, (1, 0, 0), True, sharp=48)
        # the black rubber between flare and body
        o = np.array(LineString(p).offset_curve(.0835, quad_segs=8).coords) if LineString(p).offset_curve(.0835).centroid.y > LineString(p).centroid.y else np.array(LineString(p).offset_curve(-.0835, quad_segs=8).coords)
        o = path_of(o, .06); sweep(B, 'Body_Rubber', np.stack([XS(o[:, 0], o[:, 1])+.001, o[:, 0], o[:, 1]], 1), rounded([(-.005, -.004), (.006, -.004), (.006, .006), (-.005, .009)], .003, 2), (1, 0, 0), True, sharp=60)
    # wheel houses: a dark shell from the flare to the frame rail, closed inside
    for a, dz in ((ARCH1, 0), (ARCH2, 0)):
        l = path_of(np.array(LineString(a).offset_curve(-.012 if LineString(a).offset_curve(-.012).length > LineString(a).length else .012, quad_segs=6).coords), .08); l = l if l[0][0] < l[-1][0] else l[::-1]
        g = np.gradient(l, axis=0); g /= np.linalg.norm(g, axis=1, keepdims=True); n = np.stack([0*g[:, 0], g[:, 1], -g[:, 0]], 1); xs = (.842, .800, .60, .43)
        rows = [(np.stack([np.full(len(l), x)-(taper(l[:, 0]) if x > .7 else 0), l[:, 0], l[:, 1]], 1), n) for x in xs]; strip(B, 'Body_Under', rows, True, closed=False); strip(B, 'Body_Under', [(p-np.array(n)*.004, -np.array(n)) for p, n in rows][::-1], True, closed=False)
        p, m = rows[0]; o = np.broadcast_to([1., 0, 0], p.shape); strip(B, 'Body_Under', [(p, o), (p-np.array(m)*.004, o)], True, closed=False)      # the open edge between the two skins
        T = np.array([np.array(t.exterior.coords)[:3] for t in shapely.constrained_delaunay_triangles(Polygon(l)).geoms]); B.add('Body_Under', np.concatenate([np.full(T.shape[:2]+(1,), .43), T], -1), np.broadcast_to([1., 0, 0], T.shape[:2]+(3,)), True)

TRIM = [(0, -1.905, -.968, 'Body'), (0, -.952, -.772, 'Body'), (1, -.738, -.052, 'L|'), (2, .306, .822, 'L2|'), (3, 1.132, 2.085, 'Body')]
def strips(B):
    for kind, a, b, tag in TRIM:
        S = QUART if kind == 3 else SIDE; t = tag if tag != 'Body' else ''; y = np.linspace(a, b, max(2, int((b-a)/.25)+1)); line = lambda y, z, o: np.array([on(S, q, z, o)[0] for q in y])
        sweep(B, t+'Body_Trim', line(y, .9745, .000), rounded([(-.0190, -.002), (-.0190, .009), (-.0155, .0135), (.0155, .0135), (.0190, .009), (.0190, -.002)], .002, 2), (1, 0, 0), True, sharp=30)
        for s, w in ((1, .0125), (-1, .0125)): pass
        sweep(B, t+'Body_Chrome', line(np.array([a+.006, b-.006]) if kind != 0 else y+np.linspace(.006, -.006, len(y)), .9745, .0145), rounded([(-.0068, 0), (.0068, 0), (.0052, .0030), (-.0052, .0030)], .001, 2), (1, 0, 0), True, sharp=30)

def handle(B, tag, y0, y1):                        # the fixed grab handle with the round push button at its rear end
    x = lambda y: float(XS(y, .9745)); X = x((y0+y1)/2); K = dict(mirror=True)
    block(B, tag+'Body_Trim', (X+.004, y0+.024, .9745), (.022, .048, .040), .006, **K); block(B, tag+'Body_Trim', (X+.004, y1-.033, .9745), (.026, .070, .044), .007, **K)
    p = [(X+.012, y0+.010, .9745), (X+.030, y0+.034, .9745), (X+.0385, y0+.062, .9745), (X+.0400, (y0+y1)/2, .9745), (X+.0385, y1-.070, .9745), (X+.032, y1-.044, .9745), (X+.018, y1-.012, .9745)]
    sweep(B, tag+'Body_TrimGloss', catmull(p, 5), rounded([(-.0165, -.006), (.0165, -.006), (.0165, .0055), (-.0165, .0055)], .005, 3), (1, 0, 0), True, sharp=50)
    o = (X+.0335, y1-.033, .9745); lathe(B, tag+'Body_TrimGloss', o, (1, 0, 0), [(.0150, -.012), (.0150, .0045), (.0135, .0060), (.0112, .0060), (.0112, .0030)], 24, True); lathe(B, tag+'Body_Chrome', o, (1, 0, 0), [(.0104, .000), (.0104, .0075), (.0090, .0092), (.0, .0100)], 24, True)
def catmull(p, n=6):
    p = np.array(p, float); q = np.vstack([2*p[0]-p[1], p, 2*p[-1]-p[-2]]); out = []
    for i in range(1, len(q)-2):
        for t in np.linspace(0, 1, n, endpoint=False): a, b, c, d = q[i-1:i+3]; out.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return np.array(out+[p[-1]])
def hinge(B, y, z, h=.082, S=SIDE, part='Body_Paint_Hinge', M=True):  # outside hinge: a barrel in three knuckles with its two leaves
    P, n = on(S, y, z); X = P[0]; r = .0078
    for i, (a, b) in enumerate(((-.5, -.19), (-.175, .175), (.19, .5))):
        lathe(B, part, (X+.0075, y, z), (0, 0, 1), [(0, h*a), (r-.0012, h*a), (r, h*a+.0012), (r, h*b-.0012), (r-.0012, h*b), (0, h*b)], 14, M, up=(1, 0, 0))
    lathe(B, 'Body_Trim', (X+.0075, y, z), (0, 0, 1), [(.0052, -h*.5-.004), (.0052, h*.5+.004), (0, h*.5+.004)], 10, M, up=(1, 0, 0))
    block(B, part, (X+.0012, y-.0135, z), (.0055, .020, h*.94), .002, mirror=M)

def step(B):
    K = dict(mirror=True); y0, y1 = -.875, .868
    # ribbed black sill under the doors
    for i in range(4): z = .4815-.0165*i; sweep(B, 'Body_Trim', [(.8265+.0015*i, q, z) for q in (-.897, .0, .84-.012*i)], rounded([(-.0072, -.004), (.0072, -.004), (.0050, .0070), (-.0050, .0070)], .0025, 2), (1, 0, 0), **K)
    sweep(B, 'Body_Trim', [(.8165, -.898, .447), (.8165, .835, .447)], rounded([(-.050, -.02), (.050, -.02), (.050, .003), (-.050, .003)], .003, 2), (1, 0, 0), **K)
    # the board: outline across (x out, z up)
    prof = [(.790, .352), (.905, .347), (.934, .352), (.946, .364), (.946, .380), (.936, .392), (.905, .4000), (.800, .4065), (.790, .404)]
    pr = rounded([(-(x-.86), z-.375) for x, z in prof], .007, 3); sweep(B, 'Body_Trim', [(.86, y0+.012, .375), (.86, y1-.012, .375)], pr, (0, 0, 1), sharp=30, **K)
    for i in range(5): x = .812+.0165*i; z = .4056-.0605*(x-.80); sweep(B, 'Body_Rubber', [(x, y0+.03, z), (x, y1-.03, z)], [(-.0050, -.002), (.0050, -.002), (.0034, .0080), (-.0034, .0080)], (0, 0, 1), sharp=30, **K)
    for x, z, a, w in ((.9150, .3990, 24, .0130), (.9467, .3735, 86, .0100)):                    # two bright rails: on the edge and on the front
        n = np.array([math.sin(math.radians(a)), 0, math.cos(math.radians(a))]); sweep(B, 'Body_Steel', [(x, y0+.012, z), (x, y1-.012, z)], rounded([(-w, -.002), (w, -.002), (w*.72, .0056), (-w*.72, .0056)], .0015, 3), n, sharp=50, **K)
    for y, s in ((y0, -1), (y1, 1)):                                                    # end caps, cut at a slant
        cap = rounded([(.782, .338), (.912, .333), (.955, .356), (.957, .388), (.938, .407), (.865, .416), (.834, .452), (.782, .452)], .012, 4); S = flat((0, y+s*.030, 0), (1, 0, 0), (0, 0, 1)); S = S if s < 0 else flip(S)
        panel(B, 'Body_TrimGloss', S, cap, r=.007, depth=.048, **K)

def pipes(B):                                      # two bright tips a side, flat under the step, cut slanting
    for y in (.560, .700):
        d = np.array([.90, -.36, -.06]); d /= np.linalg.norm(d); tip = np.array([.915, y-.055, .291]); a = tip-d*.33; q = np.cross((0, 0, 1), d); q /= np.linalg.norm(q); w = np.cross(d, q); t = np.linspace(0, 2*np.pi, 32, endpoint=False)
        ell = lambda rx, rz: (np.cos(t)[:, None]*q*rx+np.sin(t)[:, None]*w*rz, np.cos(t)[:, None]*q*rz+np.sin(t)[:, None]*w*rx)
        def ringat(o, rx, rz, slant=True): e, n = ell(rx, rz); n = n/np.linalg.norm(n, axis=1, keepdims=True); P = o+e; P = P+d*((o[0]-P[:, 0])/d[0]*.75)[:, None] if slant else P; return P, n
        rows = [ringat(a, .040, .031, False), ringat(tip-d*.10, .046, .035, False), ringat(tip-d*.005, .048, .0365)]; strip(B, 'Body_Steel', rows, True)
        o1, n1 = ringat(tip, .0475, .036); o2, n2 = ringat(tip, .0415, .030); lip = np.tile(np.array([.93, -.36, 0]), (32, 1)); o0, n0 = rows[-1]; strip(B, 'Body_Steel', [(o0, n0), (o1, n1*.5+lip*.7)], True); strip(B, 'Body_Steel', [(o1, lip), (o2, lip)], True)
        i2, _ = ringat(tip-d*.16, .040, .029, False); strip(B, 'Body_Steel', [(o2, -n2), (ringat(tip-d*.05, .041, .0298)[0], -n2)], True); strip(B, 'Body_Under', [(ringat(tip-d*.05, .041, .0298)[0], -n2), (i2, -n2)], True)
        c = i2.mean(0); B.add('Body_Under', np.stack([i2, np.roll(i2, -1, 0), np.tile(c, (32, 1))], 1), np.broadcast_to(d, (32, 3, 3)), True)

def build(B, _):
    flares(B); strips(B); handle(B, 'L|', -.040, .208); handle(B, 'L2|', .834, 1.072); step(B); pipes(B)
    for y in (-.7595, .2830):
        for z in (1.066, .704): hinge(B, y, z)
    # air strip behind the rear side window
    P = [on(QUART, 2.030, z, .002)[0] for z in np.linspace(1.285, 1.765, 9)]; sweep(B, 'Body_Trim', P, rounded([(-.014, -.004), (.014, -.004), (.011, .010), (-.011, .010)], .005, 3), (1, 0, 0), True, sharp=50)
    sweep(B, 'Body_JambCover', [p+np.array([.0118, 0, 0]) for p in P[1:-1]], [(-.0035, 0), (.0035, 0), (.0035, .0025), (-.0035, .0025)], (1, 0, 0), True)
    # rubber flaps behind the wheels
    for y, z0, z1, x0, x1 in ((-.900, .245, .46, .60, .905), (1.955, .235, .47, .60, .905)):
        panel(B, 'Body_Rubber', flat((0, y+.006+(.012 if y < 0 else 0), 0), (-1, 0, 0), (0, 0, 1)), rounded([(-x1, z0, .035), (-x0, z0, .035), (-x0, z1, .005), (-x1, z1, .005)], n=4), r=.003, depth=.010, back=True, mirror=True)
