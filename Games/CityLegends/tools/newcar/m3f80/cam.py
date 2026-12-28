"""One camera per photo: solved from points known on both (cams.json: "size of the picture", pixel <-> metres), then lines of a model drawn over the photo.
python tools/newcar/m3f80/cam.py <photo> <model.npz> <out.png> [x0 y0 x1 y1 scale] [part words,..]"""
import sys, os, json, numpy as np, cv2
from scipy.optimize import least_squares
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.abspath(HERE+'/../../../build/new4/bnw_m3_f80')+'/'
def rot(r):
    a = np.linalg.norm(r); k = r/max(a, 1e-12); K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]]); return np.eye(3)+np.sin(a)*K+(1-np.cos(a))*K@K
class Cam:
    """eye, target, roll, focal in pixels; the middle of the uncut picture is the axis"""
    def __init__(s, q, W, H): s.q = np.array(q, float); s.W, s.H = W, H; s.set()
    def set(s):
        e, t, roll = s.q[:3], s.q[3:6], s.q[6]; f = t-e; f /= np.linalg.norm(f); r = np.cross(f, [0, 0, 1]); r /= np.linalg.norm(r); u = np.cross(r, f); c, d = np.cos(roll), np.sin(roll); s.e, s.f, s.r, s.u, s.F = e, f, r*c+u*d, u*c-r*d, s.q[7]
    def px(s, P): q = np.asarray(P, float)-s.e; z = q@s.f; return np.stack([s.W/2+s.F*(q@s.r)/z, s.H/2-s.F*(q@s.u)/z, z], -1)
    def ray(s, x, y): v = s.f+(np.asarray(x, float)-s.W/2)[..., None]/s.F*s.r+(s.H/2-np.asarray(y, float))[..., None]/s.F*s.u; return s.e, v/np.linalg.norm(v, axis=-1, keepdims=True)
    def on(s, x, y, axis, val): e, v = s.ray(x, y); t = (val-e[axis])/v[..., axis]; return e+v*t[..., None]     # where the pixel's line meets the plane axis = val
def solve(name):
    J = json.load(open(HERE+'/cams.json'))[name]; i = cv2.imread(OUT+'ref/'+name+'.jpg'); H, W = i.shape[:2]; P = np.array([p[2:5] for p in J['points']], float); X = np.array([p[:2] for p in J['points']], float); w = np.array([p[5] if len(p) > 5 else 1. for p in J['points']])
    e = np.array(J['eye'], float); t0 = np.array(J.get('look', [0, 0, .7]), float); F0 = J.get('f', W*1.4)
    def make(q): d = t0-e; return Cam([*q[:3], q[0]+d[0]+q[3], q[1]+d[1]+q[4], q[2]+d[2]+q[5]*1, q[6], q[7]*1000], W, H)
    def g(q):
        c = make(q); u = c.px(P); r = (u[:, :2]-X)*w[:, None]; return np.concatenate([r.ravel(), [(q[3]*d0[0]+q[4]*d0[1]+q[5]*d0[2])*50, q[6]*J.get('level', 20), (q[7]*1000/F0-1)*J.get('hold', 3), (q[2]-e[2])*J.get('high', 0)]])
    d0 = (t0-e)/np.linalg.norm(t0-e); s = least_squares(g, [*e, 0, 0, 0, 0, F0/1000], x_scale=[1, 1, .3, 1, 1, 1, .05, 1], loss='soft_l1', f_scale=4, max_nfev=2000); c = make(s.x); u = c.px(P)
    return c, i, X, u
def edges(D, words, c, deg=25):
    out = []
    for k in D.files:
        if not k.endswith('/p') or not any(w in k for w in words): continue
        P = D[k].astype(float); v, ix = np.unique(P.reshape(-1, 3).round(4), axis=0, return_inverse=True); f = ix.reshape(-1, 3); n = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12); face = (n*(c.e-v[f[:, 0]])).sum(1) > 0; E = {}
        for t, (a, b, d) in enumerate(f):
            for q in ((a, b), (b, d), (d, a)): E.setdefault(tuple(sorted(q)), []).append(t)
        for (a, b), t in E.items():
            if not face[t].any(): continue
            if len(t) == 1 or (len(t) == 2 and (n[t[0]]@n[t[1]] < np.cos(np.radians(deg)) or face[t[0]] != face[t[1]])): out.append((v[a], v[b]))
    return np.array(out)
def draw(i, c, L, col, s, x0, y0):
    a, b = c.px(L[:, 0]), c.px(L[:, 1])
    for p, q in zip(a, b):
        if p[2] > 0 and q[2] > 0: cv2.line(i, (int((p[0]-x0)*s*8), int((p[1]-y0)*s*8)), (int((q[0]-x0)*s*8), int((q[1]-y0)*s*8)), col, 1, cv2.LINE_AA, 3)
if __name__ == '__main__':
    c, i, X, u = solve(sys.argv[1]); print('eye', c.e.round(2), 'f/W', round(c.F/c.W, 2), 'roll', round(np.degrees(c.q[6]), 1)); [print('  ', x.round(0), (p[:2]-x).round(1)) for x, p in zip(X, u)]
    b = list(map(float, sys.argv[4:9])) if len(sys.argv) > 8 else [0, 0, c.W, c.H, 1]; x0, y0, x1, y1 = map(int, b[:4]); s = b[4]; o = cv2.resize(i[y0:y1, x0:x1], None, fx=s, fy=s, interpolation=cv2.INTER_CUBIC); D = np.load(sys.argv[2]); words = sys.argv[9].split(',') if len(sys.argv) > 9 else ['Paint']
    draw(o, c, edges(D, words, c), (0, 0, 255), s, x0, y0); cv2.imwrite(sys.argv[3], o)
