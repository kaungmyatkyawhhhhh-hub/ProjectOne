"""Does every car have both its sides? (28 Dec 2026: the Subaru GDB missed its right rear side panel and nobody saw it, because our pictures
always showed the left.)  python tools/cars/sides.py [ids]     Compares each outer part with its own mirror image, in the offline copies of
build/repair/cars/*.npz (tools/cars/carfix_geo.py). Says where skin has nothing opposite. A real one-sided thing (exhaust, fuel flap) is listed too: look."""
import glob, json, os, re, sys
import numpy as np
from scipy.spatial import cKDTree
ROOT = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../..'); NOT = ('Cabin', 'Engine', 'ENGINE', 'Interior', 'INTER', 'Plate', 'Cover', 'Leather', 'CUERO', 'Seat')


def points(T, step=.006, cap=500):
    a = np.linalg.norm(np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]), axis=1) / 2; k = np.clip(np.ceil(a / step), 1, cap).astype(int); i = np.repeat(np.arange(len(T)), k)
    r = np.random.default_rng(1).random((len(i), 2)); m = r.sum(1) > 1; r[m] = 1 - r[m]; return T[i, 0] + (T[i, 1] - T[i, 0]) * r[:, :1] + (T[i, 2] - T[i, 0]) * r[:, 1:], (a / k)[i]


def car(f):
    Z = np.load(f); J = json.loads(str(Z['J'])); P = Z['P'].reshape(-1, 3, 3); by, out = {}, []
    for p in J['parts']:
        if p.get('n') and p['name'].startswith('Body_') and not any(w in p['name'] for w in NOT): by.setdefault(re.sub(r'(_p\d+|\.\d+|\d+)+$', '', p['name']), []).append(P[p['first']:p['first'] + p['n']])
    wide = max(np.abs(np.concatenate(v)[:, :, 0]).max() for v in by.values())
    for name, v in by.items():
        S, a = points(np.concatenate(v))
        for s, side in ((1, 'right'), (-1, 'left')):
            A, m = S[S[:, 0] * s > -.05], (S[:, 0] * -s > .45 * wide); B, b = S[m] * [-1, 1, 1], a[m]
            if len(A) < 20 or not len(B): continue
            gone = cKDTree(A).query(B, distance_upper_bound=.3)[0] > .14; area = b[gone].sum()
            if area > .35: q = B[gone]; out.append((area, name, side, [round(float(x), 1) for x in np.percentile(q[:, 1], [5, 95])], [round(float(x), 1) for x in np.percentile(q[:, 2], [5, 95])]))
    return out


if __name__ == '__main__':
    L = [ROOT + '/build/repair/cars/%s.npz' % c for c in sys.argv[1:]] or sorted(glob.glob(ROOT + '/build/repair/cars/*.npz')); n = 0
    for f in L:
        for area, name, side, y, z in sorted(car(f), reverse=True)[:4]:
            n += 1; print('%-24s %-34s missing on the %-5s %5.1f square studs, height %s to %s, front(-) back(+) %s to %s' % (os.path.basename(f)[:-4], name, side, area, *y, *z), flush=True)
    print('%d cars, %d places' % (len(L), n))
