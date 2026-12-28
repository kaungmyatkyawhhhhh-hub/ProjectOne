"""The car's smooth sheets, all in metres (x left, -y front, z up): side, roof, glass, boot. Lower body = our M4's sheet (the real cars share it), everything above the belt = lines measured from photos."""
import os, sys, json, numpy as np; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from field import Field, sides, tops, backs
OUT = os.path.abspath(HERE+'/../../../build/new4/bnw_m3_f80')+'/'; M4 = np.load(OUT+'m4.npz'); C = {k: np.array(v, float) for k, v in json.load(open(HERE+'/curves.json')).items()}
def m4pts(names, step=.012, keep=None, phong=.75):
    """points on the M4's sheet, its flat triangles bulged out by their own shading (Phong tessellation)"""
    o, on = [], []
    for k in names:
        P, N = M4[k+'/p'].astype(float), M4[k+'/n'].astype(float); N = N/np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9)
        if keep is not None: q = keep(P.mean(1), N.mean(1)); P, N = P[q], N[q]
        L = np.linalg.norm(P-np.roll(P, 1, 1), axis=2).max(1); m = np.clip(np.ceil(L/step).astype(int), 1, 40)
        for n in np.unique(m):
            p, q = P[m == n], N[m == n]; i, j = np.meshgrid(np.arange(n), np.arange(n), indexing='ij'); b = np.stack([(i+1/3)/n, (j+1/3)/n], -1).reshape(-1, 2); b = b[b.sum(1) < 1]; b = np.c_[b, 1-b.sum(1)]
            x = np.einsum('kb,tbc->tkc', b, p); pr = x[:, :, None]-((x[:, :, None]-p[:, None])*q[:, None]).sum(-1, keepdims=True)*q[:, None]; y = (1-phong)*x+phong*(pr*b[None, :, :, None]).sum(2); o.append(y.reshape(-1, 3)); on.append(np.einsum('kb,tbc->tkc', b, q).reshape(-1, 3))
    return np.concatenate(o), np.concatenate(on)
def curve_y(c, col):                            # a line as a function of y (needs rising y)
    i = np.argsort(c[:, 1]); return lambda y: np.interp(y, c[i, 1], c[i, col])
def resample(c, n): d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(c, axis=0), axis=1))]; t = np.linspace(0, d[-1], n); return np.stack([np.interp(t, d, c[:, i]) for i in range(c.shape[1])], 1)
_b = np.polyfit([-.70, .344, 1.363], [.892, .953, .9855], 2)
def BELT(y): return np.polyval(_b, y)           # the window frame's lower edge, measured
def glass_field():
    """the side windows: from the belt to the frame's top with a slight barrel"""
    xb = belt_x; d = []; ys = np.linspace(-.70, 1.45, 60); fr = C['frame']; top = fr[:np.argmax(fr[:, 1])+1]; 
    for y in ys:
        zt, xt = np.interp(y, top[:, 1], top[:, 2]), np.interp(y, top[:, 1], top[:, 0]); zb, x0 = BELT(y), xb(y)
        for t in np.linspace(0, 1, 14):
            if zt-zb > .03: d.append((y, zb+t*(zt-zb), x0+t*(xt-x0)+.055*(zt-zb)*4*t*(1-t), 1.))
    f2 = resample(fr[fr[:, 1] > -.6], 300); d += [(q[1], q[2], q[0], 5.) for q in f2]; F = Field(-.95, 1.6, .06, .85, 1.42, .04); return F.fit(np.array(d), stiff=2e-4, along=(3, 1, 1))
def belt_x(y): return np.interp(y, [-.80, -.70, -.4, 0, .344, .8, 1.1, 1.363, 1.5], [.792, .790, .796, .800, .800, .796, .784, .762, .745])
def crease(y): return np.interp(y, [-.8, -.2, .4, 1.0, 1.4], [.757, .815, .862, .885, .897])
def evened(q):
    """the doors' big calm faces: the M4's sheet is made of long flat triangles and ripples there; one low polynomial per face takes the ripple out"""
    y, z = q[:, 1], q[:, 2]; faces = []
    for lo, hi, dy, dz in ((lambda y: .385+0*y, lambda y: crease(y)-.035, 3, 4), (lambda y: crease(y)+.02, lambda y: BELT(y)-.02, 3, 2), (lambda y: .29+0*y, lambda y: .335+0*y, 3, 1)):
        t = (z-lo(y))/(hi(y)-lo(y)); m = (y > -.95)&(y < .96)&(t > 0)&(t < 1)&(q[:, 0] > .7); A = lambda y, t, dy=dy, dz=dz: np.stack([y**i*t**j for i in range(dy+1) for j in range(dz+1)], 1); w = np.ones(m.sum())
        for _ in range(6): k = np.linalg.lstsq(A(y[m], t[m])*w[:, None], q[m, 0]*w, rcond=None)[0]; r = A(y[m], t[m])@k-q[m, 0]; w = 1/(1+(r/.003)**2)
        e = np.clip((.96-y[m])/.18, 0, 1); q[m, 0] += r*e; faces.append(lambda y, t, k=k, A=A: A(y, t)@k); print('  face %d points, ripple taken out: mean %.1f mm, 95%% %.1f' % (m.sum(), np.abs(r).mean()*1e3, np.percentile(np.abs(r), 95)*1e3))
    for a, b, za, zb in ((0, 1, lambda y: crease(y)-.035, lambda y: crease(y)+.02), (2, 0, lambda y: .335+0*y, lambda y: .385+0*y)):       # the fold between two faces: one shape all along
        t = (z-za(y))/(zb(y)-za(y)); m = (y > -.95)&(y < .96)&(t >= 0)&(t <= 1)&(q[:, 0] > .7); lin = (1-t[m])*faces[a](y[m], 1+0*t[m])+t[m]*faces[b](y[m], 0*t[m]); d = q[m, 0]-lin; B = np.stack([(t[m]*(1-t[m]))*t[m]**i for i in range(4)], 1); w = np.ones(m.sum())
        for _ in range(8): k = np.linalg.lstsq(B*w[:, None], d*w, rcond=None)[0]; r = B@k-d; w = 1/(1+(r/.002)**2)
        e = np.clip((.96-y[m])/.18, 0, 1); q[m, 0] += r*e; print('  fold: mean %.1f mm' % (np.abs(r).mean()*1e3))
    return q
def side_field():
    def keep(p, n): y, z = p[:, 1], p[:, 2]; return (p[:, 0] > .5)&(n[:, 0] > .25)&(y > -.95)&(y < 2.32)&(z > .24)
    q, n = m4pts(['Body_Paint_Door_L', 'Body_Paint_B', 'SeeThrough_Lens_Red_B'], .012, keep); y, z = q[:, 1], q[:, 2]; ok = (z < np.where(y < 1.33, BELT(y)-.022, .90))|((y < -.66)&(z < .97)); ok &= (n[:, 0] > .3)&((y > -.795)|(z > .82))&~((y > 1.66)&(z < .60))&~((y > 1.92)&(z > .93))
    ok &= ~((np.abs(y-.42) < .19)&(np.abs(z-.86) < .075))&~((np.abs(y-1.52) < .17)&(np.abs(z-.90) < .13))                                      # its door handle, its fuel flap
    zz = [(-.80, .3), (-.80, .62), (-.79, .75), (-.745, .84), (-.69, .895)]; d = np.abs(y-np.interp(z, [a[1] for a in zz], [a[0] for a in zz])); ok &= ~((d < .025)&(z < .9))
    zz = [(.44, .27), (.50, .43), (.57, .6), (.615, .77), (.605, .88), (.55, .97)]; d = np.abs(y-np.interp(z, [a[1] for a in zz], [a[0] for a in zz])); ok &= (d > .025)&(z > .285+.012*(y > .3))
    ok &= ~((np.hypot(y-1.406, z-.33) < .388)); q = evened(q[ok]); data = [np.c_[q[:, 1], q[:, 2], q[:, 0], np.full(len(q), 1.)]]
    def add(c, w, n=300): c = resample(np.atleast_2d(c), n) if len(c) > 1 else np.atleast_2d(c); data.append(np.c_[c[:, 1], c[:, 2], c[:, 0], np.full(len(c), w)])
    fr = C['frame'].copy(); add(fr[(fr[:, 1] > -.66)], 8, 500); add(C['rail'], 8, 500)
    add(np.array([[.600, 1.86, 1.079], [.618, 1.93, 1.066], [.624, 2.02, 1.052], [.625, 2.10, 1.040], [.624, 2.185, 1.026], [.616, 2.22, 1.0], [.606, 2.241, .967]]), 8, 80)
    G = glass_field(); a, b = np.meshgrid(np.linspace(-.6, 1.38, 90), np.linspace(.9, 1.36, 40), indexing='ij'); a, b = a.ravel(), b.ravel(); m = (b > BELT(a)+.01)&(b < np.interp(a, fr[:240, 1], fr[:240, 2])-.01); data.append(np.c_[a, b, G(a, b), np.full(len(a), .5)][m])
    F = Field(-.98, 2.36, .024, .2, 1.46, .016); F.data = np.concatenate(data); return F.fit(F.data, stiff=2.0e-5, along=(float(os.environ.get("AY", 22)), 6, 1))
def cached(name, make):
    p = OUT+'f_'+name+'.npz'; src = max(os.path.getmtime(HERE+'/'+f) for f in ('shape.py', 'field.py', 'curves.json'))
    if os.path.exists(p) and os.path.getmtime(p) > src: z = np.load(p); F = Field(*z['a']); F.c = z['c']; return F
    F = make(); u, v = F.k; np.savez(p, a=[F.b[0][0], F.b[0][1], u[1]-u[0], F.b[1][0], F.b[1][1], v[1]-v[0]], c=F.c); return F
if __name__ == '__main__':
    F = side_field(); r = F.res; print('side fit mm: mean %.2f 95%% %.2f' % (np.abs(r).mean()*1e3, np.percentile(np.abs(r), 95)*1e3)); w = np.abs(r) > .006; d = F.data[w]; print('far off', len(d), d[::max(1, len(d)//12), :3].round(3).tolist())
    for y in (-.4, 0, .4, .8, 1.2, 1.5, 1.8, 2.1): print(y, [round(float(F(y, z)), 3) for z in (.3, .5, .7, .8, .85, .9, .95, 1.0, 1.05, 1.1, 1.2, 1.3, 1.36, 1.4)])
