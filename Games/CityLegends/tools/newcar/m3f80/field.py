"""A smooth sheet w = f(u, v): cubic B-spline net fitted to points (and slopes), stiff like a thin steel plate where there are none. Curvature is continuous, so reflections run clean."""
import numpy as np, scipy.sparse as sp; from scipy.sparse.linalg import spsolve; from scipy.interpolate import BSpline
class Field:
    def __init__(s, u0, u1, hu, v0, v1, hv):
        s.b = [(u0, u1), (v0, v1)]; s.k = []
        for a, b, h in ((u0, u1, hu), (v0, v1, hv)): n = max(4, int(round((b-a)/h))); t = np.linspace(a, b, n+1); d = t[1]-t[0]; s.k.append(np.r_[a-3*d, a-2*d, a-d, t, b+d, b+2*d, b+3*d])
        s.n = [len(k)-4 for k in s.k]
    def B(s, x, a, d=0):
        k = s.k[a]; x = np.clip(np.asarray(x, float), s.b[a][0], s.b[a][1]-1e-9); h = k[1]-k[0]; i = np.floor((x-k[0])/h).astype(int); i = np.clip(i, 3, s.n[a]-1); t = (x-k[i])/h
        if d == 0: w = np.stack([(1-t)**3, 3*t**3-6*t**2+4, -3*t**3+3*t**2+3*t+1, t**3], -1)/6
        elif d == 1: w = np.stack([-3*(1-t)**2, 9*t**2-12*t, -9*t**2+6*t+3, 3*t**2], -1)/6/h
        else: w = np.stack([6*(1-t), 18*t-12, -18*t+6, 6*t], -1)/6/h/h
        return i[..., None]+np.arange(-3, 1), w
    def row(s, u, v, du=0, dv=0):
        iu, wu = s.B(u, 0, du); iv, wv = s.B(v, 1, dv); m = len(iu); c = (iu[:, :, None]*s.n[1]+iv[:, None, :]).reshape(m, -1); w = (wu[:, :, None]*wv[:, None, :]).reshape(m, -1); return sp.csr_matrix((w.ravel(), (np.repeat(np.arange(m), 16), c.ravel())), (m, s.n[0]*s.n[1]))
    def fit(s, data, stiff=1e-4, slopes=(), it=3, tol=.004, along=(1, 1, 1)):
        """data: (u, v, w, weight); slopes: (u, v, axis, value, weight). Points that do not fit the sheet lose their say."""
        d = np.asarray(data, float); A = s.row(d[:, 0], d[:, 1]); gu, gv = np.meshgrid(*[np.linspace(a+1e-6, b-1e-6, 2*n) for (a, b), n in zip(s.b, s.n)], indexing='ij'); gu, gv = gu.ravel(), gv.ravel(); R = (s.row(gu, gv, 2, 0)*along[0], s.row(gu, gv, 1, 1)*2**.5*along[1], s.row(gu, gv, 0, 2)*along[2]); K = sum(r.T@r for r in R)*(stiff**2*np.prod([b-a for a, b in s.b])/len(gu)); extra, rhs = sp.csr_matrix(K.shape), 0
        for a in (0, 1):
            q = np.array([(x[0], x[1], x[3], x[4]) for x in slopes if x[2] == a], float)
            if len(q): G = s.row(q[:, 0], q[:, 1], 1-a, a); W = sp.diags(q[:, 3]**2/len(d)); extra = extra+G.T@W@G; rhs = rhs+G.T@W@q[:, 2]
        w = d[:, 3].copy()
        for i in range(it): W = sp.diags(w**2/len(d)); s.c = spsolve((A.T@W@A+K+extra+sp.eye(K.shape[0])*1e-13).tocsc(), A.T@W@d[:, 2]+rhs); r = A@s.c-d[:, 2]; w = np.where(d[:, 3] > 5, d[:, 3], d[:, 3]/(1+(r/tol)**2))
        s.res = r; return s
    def __call__(s, u, v, du=0, dv=0): u, v = np.broadcast_arrays(np.asarray(u, float), np.asarray(v, float)); return (s.row(u.ravel(), v.ravel(), du, dv)@s.c).reshape(u.shape)
def sides(F, x=1):                              # (y, z) -> point, outward normal on the car's left side
    def S(q): y, z = q[..., 0], q[..., 1]; a, b = F(y, z, 1, 0), F(y, z, 0, 1); n = np.stack([np.ones_like(a), -a, -b], -1); return np.stack([F(y, z), y, z], -1), n/np.linalg.norm(n, axis=-1, keepdims=True)
    return S
def tops(F):                                    # (x, y) -> point, upward normal
    def S(q): x, y = q[..., 0], q[..., 1]; a, b = F(x, y, 1, 0), F(x, y, 0, 1); n = np.stack([-a, -b, np.ones_like(a)], -1); return np.stack([x, y, F(x, y)], -1), n/np.linalg.norm(n, axis=-1, keepdims=True)
    return S
def backs(F):                                   # (x, z) -> point, normal to the rear
    def S(q): x, z = q[..., 0], q[..., 1]; a, b = F(x, z, 1, 0), F(x, z, 0, 1); n = np.stack([-a, np.ones_like(a), -b], -1); return np.stack([x, F(x, z), z], -1), n/np.linalg.norm(n, axis=-1, keepdims=True)
    return S
