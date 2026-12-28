"""parts.npz -> game parts: names joined to few parts (each < 18,000 triangles), soft corner shading (ambient occlusion), checks. -> car_parts.npz"""
import sys, os, json, numpy as np; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import rast; OUT = os.path.abspath(HERE+'/../../../build/new4/bentz_g63')+'/'
JOIN = {'Body_Paint_Front': 'Body_Paint_p1', 'Body_Paint_Hood': 'Body_Paint_p1', 'Body_Paint_BumperF': 'Body_Paint_p1', 'Body_Paint_Wing': 'Body_Paint_p2', 'Body_Paint_Flare': 'Body_Paint_p2', 'Body_Paint_Hinge': 'Body_Paint_p2', 'Body_Paint_Frame': 'Body_Paint_p3', 'Body_Paint_Door': 'Body_Paint_p3',
        'Body_Paint_Mirror': 'Body_Paint_p3', 'Body_Paint_Quarter': 'Body_Paint_p4', 'Body_Paint_Tailgate': 'Body_Paint_p4', 'Body_Paint_Roof': 'Body_Paint_p4', 'Body_Paint_Spare': 'Body_Paint_p4', 'Body_Paint_Bumper': 'Body_Paint_p4', 'LampFx_Stop_High': 'LampFx_Stop'}
def ambient(parts, n=90):
    P = np.concatenate([p for k, (p, _) in parts.items() if 'SeeThrough' not in k]).astype(float); i = np.arange(n)+.5; ph = np.arccos(1-2*i/n); th = np.pi*(1+5**.5)*i; D = np.stack([np.cos(th)*np.sin(ph), np.sin(th)*np.sin(ph), np.cos(ph)], 1); W = 1500; S = 280.
    Q = {k: (p+q*.005).reshape(-1, 3) for k, (p, q) in parts.items()}; N = {k: q.reshape(-1, 3) for k, (p, q) in parts.items()}; num = {k: np.zeros(len(v)) for k, v in Q.items()}; den = {k: np.zeros(len(v)) for k, v in Q.items()}; c = np.array([0, .13, 1.0]); z = np.zeros((len(P), 5))
    for d in D:
        a = np.cross(d, [0, 0, 1] if abs(d[2]) < .9 else [1, 0, 0]); a /= np.linalg.norm(a); b = np.cross(d, a); pr = lambda X: np.stack([W/2+(X-c)@a*S, W/2+(X-c)@b*S, 1/(5+(X-c)@d)], -1)  # ras keeps the largest 1/z: hand it 1/height
        T = pr(P); zb = np.zeros((W, W)); rast.ras(T, np.zeros_like(P), z, W, W, zb, np.zeros((W, W, 5)), np.zeros((W, W, 3)), np.zeros((W, W), np.int64), 0); sky = 1. if d[2] > 0 else .55
        for k in Q:
            w = np.clip(N[k]@d, 0, None); q = pr(Q[k]); ix = np.clip(q[:, 0].astype(int), 0, W-1); iy = np.clip(q[:, 1].astype(int), 0, W-1); top = zb[iy, ix]; h = 5+(Q[k]-c)@d; num[k] += w*(h > top-.006)*sky; den[k] += w*(1. if d[2] > 0 else .75)
    return {k: np.clip(num[k]/np.maximum(den[k], 1e-6), 0, 1).reshape(-1, 3) for k in Q}
if __name__ == '__main__':
    D = rast.load(OUT+'parts.npz'); AO = ambient(D); G = {}
    for k, (p, n) in D.items():
        tag, name = k.split('|') if '|' in k else ('', k); name = JOIN.get(name, name)
        low = .62 if 'Paint' in name else .40; a = low+(1-low)*np.clip(AO[k]*1.25, 0, 1)
        if any(w in name for w in ('SeeThrough', 'LampFx', 'Chrome', 'Steel', 'Bowl', 'Mirror')) and 'Paint' not in name: a = np.ones_like(a)
        if 'LampFx_Turn' in name and not name.endswith(('_L', '_R')): raise SystemExit(name)
        G.setdefault(name, []).append((p, n, a, np.full(len(p), {'': 0, 'L': 1, 'R': 2, 'L2': 3, 'R2': 4}[tag])))
    for k in [k for k, g in G.items() if sum(len(v[0]) for v in g) > 17500]:          # too big for one part: the doors' pieces apart from the body's
        g = G.pop(k); G[k+'_p1'] = [v for v in g if v[3][0] == 0]; G[k+'_p2'] = [v for v in g if v[3][0] > 0]
    out = {k+'/'+c: np.concatenate([v[i] for v in g]).astype(np.float32) for k, g in G.items() for i, c in enumerate('pnad')}; np.savez_compressed(OUT+'car_parts.npz', **out)
    t = {k: sum(len(v[0]) for v in g) for k, g in G.items()}; A = np.concatenate([out[k+'/p'].reshape(-1, 3) for k in t]); print(json.dumps(t), 'all', sum(t.values()), 'max', max(t.values()), 'size', np.ptp(A, axis=0).round(3), 'low/high', A.min(0).round(3), A.max(0).round(3))
    from dims import XS; H = {}                                    # the door axes go through the middle of the outside hinge barrels
    for t, y in (('L', -.7595), ('L2', .2830)):
        a, b = (np.array([float(XS(y, z))+.0075, y, z]) for z in (.704, 1.066)); a[0] = (a[0]+b[0])/2; d = np.array([0, 0, -1.]); H[t] = dict(hinge=a.tolist(), axis=d.tolist()); H[t.replace('L', 'R')] = dict(hinge=[-a[0], *a[1:].tolist()], axis=[d[0], -d[1], -d[2]])
    json.dump(H, open(OUT+'hinges.json', 'w'))
