"""One line of the car seen in several photos -> the same line in metres. fit(seen, start): seen = {view: [pixel polylines]}, start = rough 3D polyline (near side +x)."""
import sys, os, numpy as np; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from scipy.interpolate import BSpline; from scipy.optimize import least_squares; from over import View
VS = {}
def view(n):                                   # 'c02*' = the far side of that photo, seen as if it were the near one
    if n not in VS: VS[n] = View(n.rstrip('*')); VS[n].side *= -1 if n.endswith('*') else 1
    return VS[n]
def even(p, n):
    p = np.asarray(p, float); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; t = np.linspace(0, d[-1], n); return np.stack([np.interp(t, d, p[:, i]) for i in range(p.shape[1])], 1)
def basis(k, m): t = np.r_[[0]*3, np.linspace(0, 1, k-2), [1]*3]; return BSpline.design_matrix(np.clip(np.linspace(0, 1, m), 0, 1-1e-9), t, 3).toarray()
def fit(seen, start, k=12, m=300, smooth=.02, ends=None, soft=.004, near=None, say=''):
    """ends: {0 or -1: (x, y, z)} fixed ends; near = (surface weight function p -> residuals) extra residuals"""
    B = basis(k, m); P0 = even(start, m); C = np.linalg.lstsq(B, P0, rcond=None)[0]; L = [(view(v), np.concatenate([even(q, max(6, int(np.linalg.norm(np.diff(np.asarray(q, float), axis=0), axis=1).sum()/6))) for q in ps])) for v, ps in seen.items()]
    D3 = np.diff(np.eye(k), 3, axis=0); 
    for it in range(12):
        X = B@C; T = np.gradient(X, axis=0); rows, rhs = [], []; e = []
        for v, q in L:
            u = v.px(X); d = ((q[:, None]-u[None, :, :2])**2).sum(2); i = d.argmin(1); ok = (i > 0)&(i < m-1); w1 = v.px(X+T*1e-3)[:, :2]-u[:, :2]; n = np.stack([-w1[:, 1], w1[:, 0]], 1); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9); mm = u[:, 2]/v.c.F
            J = np.stack([(v.px(X+np.eye(3)[a]*1e-4)[:, :2]-u[:, :2])/1e-4 for a in range(3)], 2); r = ((q-u[i, :2])*n[i]).sum(1)*mm[i]; g = np.einsum('ij,ijk->ik', n[i], J[i])*mm[i][:, None]; w = 1/(1+(r/soft)**2)/len(q)**.5; w = np.where(ok, w, 0); e.append((r[ok]*1000).round(1))
            for a in [0]: rows.append(((g*w[:, None])[:, None, :]*B[i][:, :, None]).reshape(len(q), -1)); rhs.append(r*w)
        A = np.concatenate(rows); b = np.concatenate(rhs)
        for a in range(3): Z = np.zeros((len(D3), k*3)); Z[:, a::3] = D3*smooth; A = np.vstack([A, Z]); b = np.r_[b, -smooth*(D3@C)[:, a]]
        A = np.vstack([A, np.eye(k*3)*1e-3]); b = np.r_[b, np.zeros(k*3)]
        for s_, p in (ends or {}).items():
            for a in range(3): z = np.zeros(k*3); z[(0 if s_ == 0 else k-1)*3+a] = 10; A = np.vstack([A, z]); b = np.r_[b, 10*(p[a]-C[0 if s_ == 0 else -1, a])]
        if near is not None:
            for a, t, val, w in near(X): A = np.vstack([A, w*np.kron(B[t], np.eye(3)[a])]); b = np.r_[b, w*(val-X[t, a])]
        C = C+np.linalg.lstsq(A, b, rcond=None)[0].reshape(k, 3)
    print(say, {v: 'mean %.1f max %.1f mm' % (np.abs(x).mean(), np.abs(x).max()) for v, x in zip(seen, e)}); return B@C
