"""Real F80 points in metres from five photos at once (cameras and points solved together). Seeds and trust = our M4 where both cars share the part.
python tools/newcar/m3f80/bundle.py -> cams_solved.json, points.json.  A name ending in * is the mirrored point (the far side)."""
import json, os, sys, numpy as np, cv2; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from scipy.optimize import least_squares; from cam import Cam, OUT
J = json.load(open(HERE+'/bundle_in.json')); K = list(J['points']); IX = {k: i for i, k in enumerate(K)}; X0 = np.array([J['points'][k][:3] for k in K], float); SG = np.array([J['points'][k][3] for k in K], float); V = list(J['views'])
size = {v: cv2.imread(OUT+'ref/'+v+'.jpg').shape[1::-1] for v in V}; q0 = []; rows = []
for i, v in enumerate(V):
    w = J['views'][v]; q0 += [*w['eye'], *w['look'], 0, w['f']/1000, 0, 0, 0]          # eye, look, roll, f, body up, principal point shift
    for k, p in w['px'].items():
        far = k.endswith('*'); n = k.rstrip('*'); rows.append((i, IX[n], (-1 if far else 1)*w['side'], p[0], p[1], p[2] if len(p) > 2 else 1.))
R = np.array(rows); vi, ki = R[:, 0].astype(int), R[:, 1].astype(int); n = len(V); q0 = np.array(q0); M = 11; wheel = np.array([k.startswith('w_') for k in K])
def unpack(q): return q[:n*M].reshape(n, M), q[n*M:].reshape(-1, 3)
def proj(C, X):
    out = np.zeros((len(R), 2))
    for i, v in enumerate(V):
        m = vi == i; W, H = size[v]; c = Cam(np.r_[C[i, :7], C[i, 7]*1000], W, H); P = X[ki[m]].copy(); P[:, 2] += np.where(wheel[ki[m]], 0, C[i, 8]); P[:, 0] *= R[m, 2]; u = c.px(P); out[m] = u[:, :2]+C[i, 9:11]*1000
    return out
def res(q):
    C, X = unpack(q); e = (proj(C, X)-R[:, 3:5])*R[:, 5:6]/2.; e = np.sign(e)*np.sqrt(np.minimum(e*e, 1e9)); h = np.sqrt(2*(np.sqrt(1+(e/3)**2)-1))*3*np.sign(e)
    pr = (X-X0)/SG[:, None]; c = np.array([J['views'][v].get('shift', .02) for v in V]); f = [np.log(C[i, 7]*1000/J['views'][v]['f'])/J['views'][v].get('fs', .4) for i, v in enumerate(V)]
    return np.concatenate([h.ravel(), pr.ravel(), C[:, 8]/.012, (C[:, 9:11]/c[:, None]).ravel(), C[:, 6]/.05, f, (C[:, 3:6]-q0[:n*M].reshape(n, M)[:, 3:6])[:, 1]*.0, (np.linalg.norm(C[:, 3:6]-C[:, :3], axis=1)-6)*.01, C[:, 3]*.0+(C[:, 3]-np.array([J['views'][v]['look'][0] for v in V]))*.3])
s = least_squares(res, np.r_[q0, X0.ravel()], x_scale='jac', max_nfev=400); C, X = unpack(s.x); u = proj(C, X); err = np.linalg.norm(u-R[:, 3:5], axis=1)
json.dump({v: dict(q=[*C[i, :7], C[i, 7]*1000], up=C[i, 8], shift=(C[i, 9:11]*1000).tolist(), side=J['views'][v]['side']) for i, v in enumerate(V)}, open(HERE+'/cams_solved.json', 'w'), indent=0)
json.dump({k: X[i].round(4).tolist() for i, k in enumerate(K)}, open(HERE+'/points.json', 'w'), indent=0)
for i, v in enumerate(V): m = vi == i; print(v, 'eye', C[i, :3].round(2), 'f/W', round(C[i, 7]*1000/size[v][0], 2), 'roll', round(np.degrees(C[i, 6]), 2), 'up', round(C[i, 8], 3), 'shift', (C[i, 9:]*1000).round(), 'err px', err[m].mean().round(1), {K[ki[r]]: round(err[r], 1) for r in np.where(m)[0][np.argsort(-err[m])][:5]})
for i, k in enumerate(K): print('%-9s %s  moved %s mm  seen %d' % (k, X[i].round(3), ((X[i]-X0[i])*1000).round(), (ki == i).sum()))
