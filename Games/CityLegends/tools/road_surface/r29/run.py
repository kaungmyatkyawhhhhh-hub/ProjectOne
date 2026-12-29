"""python run.py <work> <cells>   lays paint and wear on the new road (road_drape.py's own code) and packs glb/; run once with the old
folder too, then glb_changed.py finds what is different"""
import os, sys
import numpy as np
import shapely
H = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(H))
import road_drape as rd


_at = rd.Road.at


def at(self, q):
    """a point right on a seam between two road triangles belongs to none by a hair: look 0.03 beside it (a whole line vanished)"""
    y = _at(self, q)
    for d in ((.03, .03), (-.03, .03), (.03, -.03), (-.03, -.03)):
        i = np.flatnonzero(np.isnan(y))
        if len(i):
            y[i] = _at(self, q[i] + [d[0], 0, d[1]])
    return y


rd.Road.at = at


def drape(work, cells, pack=True):
    rd.init_w = rd.W = work
    done = {}
    for c in cells:
        _, o, st = rd.cell_paint(c)
        if 'W' in o:                                         # tyre marks do not run over kerbs, islands and pavements
            P, N, U, C, I = o['W']
            I = np.asarray(I)
            t = I.reshape(-1, 3)
            R = rd.Road(rd.new_road(*map(int, c.split('x'))))
            q = P[t].mean(1) - [0, rd.WEAR - rd.PAINT, 0]
            ok = ~np.isnan(R.at(q))
            for part in ('kp', 'mg'):
                f = os.path.join(work, part, c + '.npz')
                for T in (np.load(f).values() if os.path.exists(f) else ()):
                    tr = shapely.STRtree(shapely.polygons(T[:, :, [0, 2]]))
                    i, j = tr.query(shapely.points(q[:, [0, 2]]), predicate='intersects')
                    ok[i[np.abs(T[j][:, :, 1].mean(1) - q[i, 1]) < 1.5]] = False
            print('wear pieces out', int((~ok).sum()))
            o['W'] = (P, N, U, C, t[ok].reshape(I.shape[:-1] + (-1,)) if I.ndim == 1 else t[ok])
        done[c] = o
        os.makedirs(os.path.join(work, 'paint29'), exist_ok=True)
        np.savez(os.path.join(work, 'paint29', c + '.npz'), **{k: v for k, v in o.items() if k != 'W' and len(v)})
        print(c, dict(st))
    if pack:
        rd.pack(work, cells, done)


if __name__ == '__main__':
    drape(sys.argv[1], sys.argv[2].split(','), len(sys.argv) < 4)
