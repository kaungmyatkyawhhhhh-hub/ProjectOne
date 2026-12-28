"""Door trims, drawn as right ones (X > 0), c.m = -1 puts them on the left: black sewn sweep from the ledge to the arm rest, dark wood over a silver line, red panel and arm rest, black below."""
from lexis_lx570_base import *
ledge = curve([-.92, -.60, -.35, -.10, .45, .80, 1.10], [.0, .004, .012, .022, .040, .050, .060])     # how much higher the window ledge lies than .258
YY = A(.2560, .2630, .2620, .2520, .2440, .2420, .2240, .2060, .2045, .1985, .1970, .1650, .1300, .1020, .0960, .0900, .0700, .0500, .0440, .0400, -.010, -.060, -.110, -.160, -.1800, -.1860, -.215, -.260, -.330, -.400, -.440, -.468, -.478)
def ypos(z): return YY+float(ledge(z))*smooth(.02, .20, YY)
def lever(c, P, f, w=.098, h=.054):
    """The deep hollow with its satin lever. f.x points to the back of the car."""
    o = rect(w, h, .020, 4); c.add(P, rim(o), fr=f, sw='dark', crease=50); c.add(P, recess(o, .020, .004), fr=f, sw='black'); t = np.linspace(-1, 1, 9); Q = np.stack([.002+t*.038, -.006+.006*t, .0015-.0080*(t < 0)*t*t+.004*(1-t*t)], 1); hh = np.interp(t, [-1, -.4, .5, 1], [.0220, .0150, .0110, .0090]); U = A((-.5, -.0020), (-.5, .0014), (-.3, .0036), (0, .0046), (.3, .0036), (.5, .0014), (.5, -.0020))
    c.add(P, facing(grid(np.array([np.stack([np.full(7, q[0]), q[1]+U[:, 0]*k, q[2]+U[:, 1]], 1) for q, k in zip(Q, hh)])), (0, 0, 1)), fr=f, sw='satin', crease=60)
def sewn(c, P, mat, D, st, k=.10):
    """quilt() for a door: on the mirrored side the corners of each face turn round, the picture's net has to follow; wide cells get split for the pictures."""
    new = []
    for i in range(P.shape[0]-1):
        new.append(float(i)); w = np.abs(P[i+1, :, 2]-P[i, :, 2]).max(); m = .078 if np.isin(mat[i], ('f', 'b')).any() else k if (mat[i] == 'W').any() else 9; new += [i+t for t in np.linspace(0, 1, int(np.ceil(w/m))+1)[1:-1]]
    new = np.array(new+[P.shape[0]-1.]); lo = np.minimum(new.astype(int), P.shape[0]-2); t = (new-lo)[:, None, None]; P = P[lo]*(1-t)+P[lo+1]*t; mat = mat[lo[:-1]]; st = np.stack([P[..., 2]+2, P[..., 1]+1], -1); L = {q: (D+'.'+a, b) for q, (a, b) in LOOKS.items()}; n0 = len(c.L); g = grid(P); n = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]).sum(0)
    if n[0] > 0: P, mat, st = P[::-1], mat[::-1], st[::-1]
    E.quilt(c, P, mat, L, None, 50, st)
    for l in c.L[n0:]:
        if 'st' in l and c.m < 0: q = l['st'][:, ::-1] if abs(l['p'][..., 1]+1-l['st'][:, ::-1, 1]).max() < abs(l['p'][..., 1]+1-l['st'][..., 1]).max() else l['st'][:, [0, 2, 1]]; assert abs(l['p'][..., 1]+1-q[..., 1]).max() < .001; l['st'] = q; l['uv'] = tiled_(c, l['look'], q)
    s = Lay(c, n0, len(c.L)); return s
tiled_ = lambda c, look, st: E.tiled(c, look, st)
def thread(c, s, P, name, part, w=.0085, step=.04):
    """Thread on a door (points of a right door, mirrored here because the surface already is where it belongs)."""
    P = (np.asarray(P, float)+A(.4, 0, 0))*[c.m, 1, 1]; Q, N = s(P, (c.m, 0, 0), .02)
    if len(Q) > 1: ribbon(c, part, Q*[c.m, 1, 1], N*[c.m, 1, 1], name, w, .0036, step); c.L[-1]['tag'] = 'sew'
    else: print('  no surface under door thread', name)
def switches(c, P, f, pic, w, h, keys):
    lay(c, P, rect(w+.006, h+.006, .007, 3), f, .0040, .008, .0014, sw='satin'); lay(c, P, rect(w, h, .005, 3), f, .0088, .005, .0010, pic=pic); picture_keys(c, pic, f.at(0, 0, .0092), w, h, keys, .0040, part=P)
sw_y = A(.262, .200, .150, .100, .060); sw_z = A(-.575, -.470, -.385, -.310, -.262)
sweep_z = lambda y: np.interp(y, sw_y[::-1], sw_z[::-1])
def door(c, car, s):
    c.m = s; drv = s < 0; D = 'Door_L' if drv else 'Door_R'; P_ = D+'.Detail'; add = c.add; hb = .040
    def X(z, y, zs):
        back = smooth(zs+hb, zs+hb+.02, z)*smooth(.052, .035, z); arm = np.interp(y, [.036, .046, .056, .092, .100, .106], [0, .80, 1, .94, .62, 0]); x = .7000-.012*smooth(.02, -.03, y)-.036*arm*back; x = x-.010*np.interp(y, [.1960, .2030, .2300, .258, .2700], [0, 1, 1.2, 1, .8])*back
        x = x-.020*np.exp(-((z-zs)/(hb*.85))**4)*smooth(-.03, .03, y); fr_ = smooth(zs-hb, zs-hb-.02, z)*smooth(-.60, -.545, z); x = x-.030*fr_*np.interp(y, [-.030, .030, .040, .082], [0, .9, 1, 0]); x = x-.018*smooth(-.180, -.192, y)*smooth(-.860, -.80, z)*smooth(.045, .02, z); return np.where(y < -.445, np.maximum(x, .690+.022*(-.445-y)/.03), x)
    U = [('f', t) for t in (0, .012, .10, .25, .42, .60, .76, .90)]+[('s', t) for t in (-1, -.80, -.4, 0, .4, .80, 1)]+[('r', t) for t in (.05, .10, .22, .40, .60, .80, .93, .985, 1.)]; net_ = []
    for k, t in U:
        y = YY.copy(); 
        for _ in range(3):
            zs = sweep_z(y-.0*y); z = -.905+(zs-hb+.905)*t if k == 'f' else zs+hb*t if k == 's' else zs+hb+(.060-zs-hb)*t; y = YY+ledge(z)*smooth(.02, .20, YY)
        zs = sweep_z(y); x = X(z, y-ledge(z)*smooth(.02, .20, YY), zs); lx = np.interp(z, [-.6, -.5, -.35, -.05, .06], [.744, .736, .725, .722, .721]); x[0], x[1] = lx[0], lx[1]-.008; x[2] = np.minimum(x[3]+.010, x[1]-.004); e = smooth(-.905, -.896, z)*smooth(.060, .052, z); x = x+(np.maximum(x, .7120)-x)*(1-e); net_.append(np.stack([x, y, z], 1))
    P = np.array(net_); n, m = len(U)-1, len(YY)-1; mat = np.full((n, m), 'S')
    for i in range(n):
        a, b = U[i], U[i+1]
        for r in range(m): y = (YY[r]+YY[r+1])/2; back = a[0] == 'r' or a == ('s', 1); mat[i, r] = 'B' if a[0] == 's' and a[1] < 1 and y > .03 else 'S' if not back or y < .040 else 'W' if .2060 < y < .2420 else 's' if .1985 < y < .2045 else 'k' if .1970 < y < .2420 else 'R' if y < .197 else 'B'
    L = sewn(c, P, mat, D, None); far = lambda z, y: float(X(z, np.array([y]), float(sweep_z(y)))[0])
    for sd in (-1, 1): thread(c, L, [(0, y, sweep_z(y)+sd*hb*.74) for y in (.250, .22, .19, .16, .13, .10, .075)], 'seamb', P_)
    thread(c, L, [(0, .0835, z) for z in (-.235, -.10, .035)], 'seamr', P_); thread(c, L, [(0, .176+float(ledge(z)), z) for z in (-.365, -.25, -.10, .035)], 'seamr', P_)
    f = Fr.look((far(-.560, .150), .1500, -.565), (-1, 0, 0), (0, 1, 0)); lever(c, P_, f if f.x[2] > 0 else f); 
    if drv: lay(c, P_, rect(.014, .048, .002, 1), Fr.look((far(-.660, .16), .160, -.650), (-1, 0, 0), (0, 1, 0)), .0042, .004, .0008, pic='mem')
    f = Fr.look((.6830, .0640, -.440), (-.80, .60, 0), (0, .6, .8)); f = Fr.look((.6830, .0640, -.440), (-.80, .60, 0), (0, 0, 1)).turn('z', 90)
    f = Fr((.6830, .0640, -.440), (0, 0, 1), (.60, .80, 0)); f = f if f.z[0] < 0 else Fr(f.o, (0, 0, -1), (.60, .80, 0)); f = f.at(0, 0, .0010)
    w, h, pic, ks = (.1180, .0440, 'win4', [(x-11, y-8, 22, 16) for x in (18, 46) for y in (11, 33)]) if drv else (.0440, .0300, 'win1', [(9, 5, 26, 20)]); switches(c, P_, f, pic, w, h, ks)
    f = Fr.look((.6820, -.320, -.630), (-1, 0, 0), (0, 1, 0)); add(P_, lathe([(.0700, .0020), (.0730, .0052), (.0775, .0044), (.0800, -.012)], 34), fr=f, sw='dark'); speaker(c, D, f.at(0, 0, .0030), circle(.0705, 28)); o = rect(.330, .075, .020, 3); f = Fr.look((.6820, -.290, -.250), (-1, 0, 0), (0, 1, 0)); add(P_, rim(o), fr=f, sw='dark', crease=50); add(P_, disc(o, .0036), fr=f, sw='black'); c.m = 1
def zend(y): return np.interp(y, [-.47, -.30, -.20, -.10, 0, .10, .20, .32], [.700, .725, .755, .800, .860, .940, 1.010, 1.055])
def reardoor(c, car, s):
    c.m = s; D = 'Door_L2' if s < 0 else 'Door_R2'; P_ = D+'.Detail'; add = c.add; V = A(0, .012, .10, .20, .255, .262, .275, .36, .46, .56, .66, .76, .85, .92, .985, 1.)
    def X(v, y): back = smooth(.262, .30, v)*smooth(.985, .95, v); arm = np.interp(y, [.036, .046, .056, .092, .100, .106], [0, .80, 1, .94, .62, 0]); x = .7000-.018*smooth(.02, -.03, y)-.036*arm*back-.010*np.interp(y, [.1960, .2030, .2300, .258, .2700], [0, 1, 1.2, 1, .8])*smooth(.2, .3, v); x = x-.016*smooth(-.180, -.192, y)*smooth(.02, .12, v)*smooth(.95, .85, v); return np.where(y < -.445, np.maximum(x, .690+.022*(-.445-y)/.03), x)
    net_ = []
    for v in V:
        y = YY.copy()
        for _ in range(3): z = .212+(zend(y)-.212)*v; y = YY+ledge(z)*smooth(.02, .20, YY)
        x = X(v, YY); x[0], x[1] = .6995, .6980; x[2] = x[3]+.003; e = smooth(0, .012, v)*smooth(1, .985, v); x = x+(np.maximum(x, .7120)-x)*(1-e); net_.append(np.stack([x, y, z], 1))
    P = np.array(net_); n, m = len(V)-1, len(YY)-1; mat = np.full((n, m), 'b')
    for i in range(n):
        v = (V[i]+V[i+1])/2
        for r in range(m): y = (YY[r]+YY[r+1])/2; mat[i, r] = 'b' if y < .040 or v < .262 else 'W' if .2060 < y < .2420 else 's' if .1985 < y < .2045 else 'd' if .1970 < y < .2420 else 'f' if y < .197 else 'b'
    L = sewn(c, P, mat, D, None); far = lambda z, y: float(X((z-.212)/(float(zend(y))-.212), np.array([y]))[0]); thread(c, L, [(0, .0835, z) for z in (.46, .65, .85)], 'seamr', P_)
    f = Fr.look((far(.310, .150), .185, .315), (-1, 0, 0), (0, 1, 0)); lever(c, P_, f, .090, .050); f = Fr.look((far(.300, .05), .060, .300), (-1, 0, 0), (0, 1, 0)); add(P_, lathe([(.0480, .0030), (.0500, .0070), (.0535, .0066), (.0555, -.002)], 30), fr=f, sw='chrome'); speaker(c, D, f.at(0, 0, .0044), circle(.0485, 24)); f = f.at(0, .0760, 0); add(P_, lathe([(0, .0040), (.0130, .0040), (.0150, .0064), (.0180, .0050), (.0190, -.002)], 20), fr=f, sw='dark') if False else None
    f = Fr((.6720, .1010+float(ledge(.44))*.2, .440), (0, 0, -1), (1, 0, 0)); f = f if f.z[1] > 0 else Fr(f.o, (0, 0, 1), (1, 0, 0)); switches(c, P_, f, 'win1', .0440, .0300, [(9, 5, 26, 20)])
    f = Fr.look((.6860, -.290, .440), (-1, 0, 0), (0, 1, 0)); o = rect(.250, .080, .020, 3); add(P_, rim(o), fr=f, sw='dark', crease=50); add(P_, disc(o, .0036), fr=f, sw='black'); c.m = 1
