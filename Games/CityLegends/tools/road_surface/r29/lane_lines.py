"""The line between every two traffic lanes of the whole map (29 Dec 2026), from src/shared/YangonLanes1to1_*.lua.
    dividers() -> list of dict(p = points (n, 3) every 4 studs in driving direction, c = chainage that is the same in lanes side by side)
    near(q)    -> what drives there: index of the nearest lane points"""
import numpy as np
from scipy.ndimage import gaussian_filter1d
from scipy.spatial import cKDTree
from kit import lanes
STEP = 4.0


class Traffic:
    def __init__(self):
        P, H, S, L, self.names = [], [], [], [], []
        for n, (r, w, l, k, p) in enumerate(lanes((-1e6, -1e6, 1e6, 1e6))):
            d = np.r_[0, np.cumsum(np.hypot(*np.diff(p[:, [0, 2]], axis=0).T))]
            keep = np.r_[True, np.diff(d) > 1e-3]
            d, p = d[keep], p[keep]
            s = np.arange(0, d[-1], STEP)
            if len(s) < 3:
                continue
            q = np.column_stack([np.interp(s, d, p[:, i]) for i in range(3)])
            q[:, [0, 2]] = gaussian_filter1d(q[:, [0, 2]], 1.6, axis=0, mode='nearest')      # corners of the 24-stud steps
            h = np.gradient(q[:, [0, 2]], axis=0)
            P.append(q), H.append(h / np.maximum(np.linalg.norm(h, axis=1), 1e-9)[:, None]), S.append(s), L.append(np.full(len(s), len(self.names)))
            self.names.append((r, w, l))
        self.P, self.H, self.S, self.L = map(np.concatenate, (P, H, S, L))
        self.tree = cKDTree(self.P[:, [0, 2]])
        self.beside()

    def beside(self):
        """right[i], left[i] = the point of the lane next to it (same way), -1 = none; opp[i] = a lane the other way within 26"""
        n = len(self.P)
        self.right, self.lat, self.opp = np.full(n, -1), np.full(n, np.nan), np.full(n, np.nan)
        best, bo = np.full(n, 99.0), np.full(n, 99.0)
        for a in range(0, n, 40000):
            i = np.arange(a, min(n, a + 40000))
            nb = self.tree.query_ball_point(self.P[i][:, [0, 2]], 26.0)
            ii, j = np.repeat(i, [len(x) for x in nb]), np.concatenate([np.array(x, int) for x in nb])
            m = self.L[ii] != self.L[j]
            ii, j = ii[m], j[m]
            d = self.P[j] - self.P[ii]
            h = self.H[ii]
            lon, lat = d[:, 0] * h[:, 0] + d[:, 2] * h[:, 1], -d[:, 0] * h[:, 1] + d[:, 2] * h[:, 0]
            dot = (h * self.H[j]).sum(1)
            ok = (np.abs(lon) < 2.6) & (np.abs(d[:, 1]) < 2.5)
            m = ok & (dot > 0.95) & (lat > 1.0) & (lat < 17)
            o = np.lexsort((lat[m], ii[m]))
            u, f = np.unique(ii[m][o], return_index=True)
            self.right[u], self.lat[u] = j[m][o][f], lat[m][o][f]
            m = ok & (dot < -0.95) & (lat < -3)
            o = np.lexsort((-lat[m], ii[m]))
            u, f = np.unique(ii[m][o], return_index=True)
            self.opp[u] = -lat[m][o][f]
        self.left = np.full(n, -1)
        i = np.flatnonzero(self.right >= 0)
        self.left[self.right[i]] = i
        lead = np.arange(n)
        for _ in range(12):
            lead = np.where(self.left[lead] >= 0, self.left[lead], lead)
        self.chain = self.S[lead] + 0.0
        self.lead = self.L[lead]

    def dividers(self):
        out = []
        good = (self.right >= 0) & (self.lat > 6.5) & (self.lat < 16.5)
        n = len(good)
        new = np.r_[True, (np.diff(self.L) != 0) | (np.abs(np.diff(np.nan_to_num(self.lat))) > 1.6) | (np.diff(good.astype(int)) != 0)]
        st = np.flatnonzero(new)
        for a, b in zip(st, np.r_[st[1:], n]):
            if not good[a] or b - a < 4:
                continue
            i = np.arange(a, b)
            m = (self.P[i] + self.P[self.right[i]]) / 2
            h = self.H[i]
            # exactly beside the point: half the sideways distance
            q = self.P[i][:, [0, 2]] + np.column_stack([-h[:, 1], h[:, 0]]) * self.lat[i][:, None] / 2
            q = gaussian_filter1d(q, 2.0, axis=0, mode='nearest') if len(q) > 8 else q
            out.append(dict(p=np.column_stack([q[:, 0], m[:, 1], q[:, 1]]), c=self.chain[i], lane=int(self.L[a]), w=self.lat[i], lead=self.lead[i]))
        return out


if __name__ == '__main__':
    import pickle, sys, time
    t = time.time()
    T = Traffic()
    D = T.dividers()
    pickle.dump((T, D), open(sys.argv[1], 'wb'))
    print(len(T.P), 'lane points', len(D), 'lines', round(sum(len(d['p']) for d in D) * STEP / 3000), 'km', round(time.time() - t), 's')
    print('distance between lanes', np.histogram(T.lat[T.right >= 0], [1, 5, 6.5, 8, 9, 10, 11, 12, 13, 15, 17]))
