"""parts.npz -> game parts: names joined to few parts (each < 18,000 triangles), soft corner shading (ambient occlusion), checks. -> car_parts.npz"""
import sys, os, json, numpy as np; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import rast; OUT = os.path.abspath(HERE+'/../../../build/new4/bnw_m3_f80')+'/'
JOIN = {'Body_Paint_BumperR': 'Body_Paint_Rear', 'Body_Paint_Boot': 'Body_Paint_Rear', 'Body_Paint_Sill': 'Body_Paint_Rear', 'Body_Carbon_Roof': 'Body_Carbon', 'Body_TrimGloss_Fin': 'Body_TrimGloss', 'Body_Seal': 'Body_Rubber', 'SeeThrough_Window_Screen': 'SeeThrough_Window', 'Body_Exhaust': 'Body_Exhaust', 'Body_Mesh': 'Body_Grille'}
def ambient(parts, n=90):
    P = np.concatenate([p for k, (p, _) in parts.items() if 'SeeThrough' not in k]).astype(float); i = np.arange(n)+.5; ph = np.arccos(1-2*i/n); th = np.pi*(1+5**.5)*i; D = np.stack([np.cos(th)*np.sin(ph), np.sin(th)*np.sin(ph), np.cos(ph)], 1); W = 1500; S = 280.
    Q = {k: (p+q*.005).reshape(-1, 3) for k, (p, q) in parts.items()}; N = {k: q.reshape(-1, 3) for k, (p, q) in parts.items()}; num = {k: np.zeros(len(v)) for k, v in Q.items()}; den = {k: np.zeros(len(v)) for k, v in Q.items()}; c = np.array([0, .13, .72]); z = np.zeros((len(P), 5))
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
        if name in ('Body_Paint_Door', 'Body_Paint_Side', 'Body_Paint_Front'):          # inside a panel gap it is dark: the walls of the gaps are shaded down, so the lines read like on a photo
            from flank import F; q = p.reshape(-1, 3); y, z = q[:, 1], q[:, 2]; ok = (y > -.90)&(y < 1.55)&(z > .24)&(z < 1.02)|(y > 1.8)&(y < 2.24)&(z > .93)&(z < 1.08); d = np.where(ok, F(y, z)-abs(q[:, 0]), 0); d = np.where(d < .06, d, 0); a = a*(1-.78*np.clip((d.reshape(-1, 3)-.004)/.012, 0, 1))
        if k == 'Body_Paint_Boot':
            from boot import SB; from scipy.interpolate import LinearNDInterpolator; gx, gv = np.meshgrid(np.linspace(-.66, .66, 90), np.linspace(.03, .47, 80)); b = SB(np.stack([gx.ravel(), gv.ravel()], 1))[0]; Yb = LinearNDInterpolator(b[:, [0, 2]], b[:, 1]); q = p.reshape(-1, 3); d = np.nan_to_num(Yb(q[:, 0], np.maximum(q[:, 2], .642))-q[:, 1]); d = np.where((q[:, 2] < 1.0)&(d < .06), d, 0); a = a*(1-.8*np.clip((d.reshape(-1, 3)-.004)/.012, 0, 1))
        G.setdefault(name, []).append((p, n, a, np.full(len(p), {'': 0, 'L': 1, 'R': 2, 'L2': 3, 'R2': 4}[tag])))
    for k in [k for k, g in G.items() if sum(len(v[0]) for v in g) > 17500]:          # too big for one part: the doors' pieces apart from the body's, then left and right / front and back
        g = G.pop(k); H_ = [[v for v in g if v[3][0] == 0], [v for v in g if v[3][0] > 0]]; n = 0
        for q in H_:
            if not q: continue
            if sum(len(v[0]) for v in q) > 17500: m = [np.concatenate([v[i] for v in q]) for i in range(4)]; c = m[0].mean(1); w = 0 if abs(np.median(c[:, 0])) < .2 and 'Front' not in k else 0; h = c[:, w] > 0; q = [[tuple(x[h] for x in m)], [tuple(x[~h] for x in m)]]
            else: q = [q]
            for r in q: n += 1; G[k+'_p%d' % n] = r
    out = {k+'/'+c: np.concatenate([v[i] for v in g]).astype(np.float32) for k, g in G.items() for i, c in enumerate('pnad')}; np.savez_compressed(OUT+'car_parts.npz', **out)
    t = {k: sum(len(v[0]) for v in g) for k, g in G.items()}; A = np.concatenate([out[k+'/p'].reshape(-1, 3) for k in t]); print(json.dumps(t), 'all', sum(t.values()), 'max', max(t.values()), 'size', np.ptp(A, axis=0).round(3), 'low/high', A.min(0).round(3), A.max(0).round(3))
    from flank import HINGE; H = {}
    for t, (x, y) in HINGE.items(): H[t] = dict(hinge=[x, y, .62], axis=[0, 0, -1.]); H[t.replace('L', 'R')] = dict(hinge=[-x, y, .62], axis=[0, 0, 1.])
    json.dump(H, open(OUT+'hinges.json', 'w')); print(H)
