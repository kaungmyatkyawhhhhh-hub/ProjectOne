"""Paint that is lit from the wrong side: corners whose shading direction (normal) stands far off the face they belong to. They show as white or dark
smears on a glossy car (28 Dec 2026: the fuel flap of the R34).   python tools/cars/shading.py [ids]
Reads build/repair/cars/*.npz; only parts whose shape comes from the file that was really imported. Small slivers are left out: nobody sees them."""
import glob, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import carfix_geo as geo, carfix
FAR = np.cos(np.radians(60))


def bad(c, q):
    """-> which faces are lit wrong, their areas"""
    s = slice(q['first'], q['first']+q['n']); p, n = c['P'][s].astype(float), c['N'][s].astype(float); f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); a = np.linalg.norm(f, axis=1); f /= np.maximum(a, 1e-12)[:, None]
    n /= np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-9); d = (n*f[:, None]).sum(2); e = np.linalg.norm(p-np.roll(p, 1, 1), axis=2).max(1); thin = a/np.maximum(e, 1e-9)  # (height over the longest side)
    return (d.min(1) < FAR) & (thin > .02), a/2


if __name__ == '__main__':
    n = 0
    for f in [ROOT for ROOT in (geo.ROOT+'build/repair/cars/%s.npz' % c for c in sys.argv[1:])] or sorted(glob.glob(geo.ROOT+'build/repair/cars/*.npz')):
        cid = os.path.basename(f)[:-4]; c = geo.load(cid, lambda *a: 0); out = []
        for q in c['parts']:
            if not q['n'] or not carfix.PAINT.match(q['name']): continue
            k, a = bad(c, q)
            if a[k].sum() < .12: continue
            m = carfix.tri(c, q)[k].mean(1); i = np.round(m/.5).astype(int); u, w = np.unique(i, axis=0, return_inverse=True); s = np.bincount(w.ravel(), a[k]); j = s.argmax()
            out.append((a[k].sum(), q['name'], q['folder'].replace('@doors', ''), int(k.sum()), str(q['src'])[-4:] == '.fbx', (u[j]*.5).round(1).tolist(), s[j]))
        for t, name, where, k, sure, at, s in sorted(out, reverse=True)[:4]:
            n += 1; print('%-22s %-18s %-12s %4d faces, %5.2f square studs%s, worst spot %s (%.2f)' % (cid, name, where[:12], k, t, '' if sure else ' (shape not certain)', at, s), flush=True)
    print(n, 'parts')
