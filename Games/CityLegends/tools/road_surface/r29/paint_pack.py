"""python paint_pack.py <road dir> <work>   lays <work>/paint_src on the roads of <road dir>, writes <work>/paint29 and <work>/glb (lines only)"""
import collections, os, sys, time
from multiprocessing import Pool
import numpy as np
import shapely
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import run
rd = run.rd
import inspect, json
TOL = .025
exec(compile(inspect.getsource(rd.drape).replace('> 0.025)', '> TOL)').replace('R.', 'R.').replace('lift(', 'rd.lift('), 'drape', 'exec'))      # rd.drape with a tolerance


B7 = np.array([(1, 1, 1), (4, 1, 1), (1, 4, 1), (1, 1, 4), (2, 2, .3), (2, .3, 2), (.3, 2, 2), (20, 1, 1), (1, 20, 1), (1, 1, 20)], float)
B7 = np.concatenate([B7, np.random.default_rng(5).dirichlet((1, 1, 1), 16)])
B7 /= B7.sum(1)[:, None]


def near_y(R, q):
    """height of the road closest below a point, whatever level; nan = none"""
    out = np.full(len(q), np.nan)
    for d in ((0, 0), (.03, .03), (-.03, .03), (.03, -.03), (-.03, -.03)):
        m = np.flatnonzero(np.isnan(out))
        if len(m):
            i, j = R.tree.query(shapely.points(q[m][:, [0, 2]] + d), predicate='intersects')
            y = rd.lift(R.T[j], q[m][i][:, [0, 2]])
            o = np.argsort(-np.abs(q[m][i][:, 1] - y - .1), kind='stable')
            out[m[i[o]]] = y[o]
    return out


def init(road, work):
    global WORK, ROOM
    ROOM = json.load(open(os.path.join(work, 'room.json')))                # cell -> triangles its lines may have: today's + 5 % of the whole cell
    rd.W, WORK = road, work


def one(c):
    z = np.load(os.path.join(WORK, 'paint_src', c + '.npz'))
    T = rd.new_road(*map(int, c.split('x')))
    o, st = {}, collections.Counter()
    if len(T):
        R = rd.Road(T)
        for tol in (.025, .04, .055, .065):                        # few cuts where a cell would get more than 5 % heavier (the paint lies .08 over the road)
            globals()['TOL'] = tol
            D = {k: drape(z[k], R, rd.PAINT) for k in z.files}
            if sum(len(d[0]) for d in D.values()) <= ROOM.get(c, 0):
                break
        st['cells with fewer cuts'] += tol > .025
        for k, (t, miss, cut) in D.items():
            q = (B7 @ t).reshape(-1, 3)                      # crumbs that hang between two levels at the end of a ramp go out
            h = q[:, 1] - near_y(R, q)
            bad = (~((h > .021) & (h < .29))).reshape(-1, len(B7)).any(1)
            n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])[:, 1]
            t = t[~bad & (np.abs(n) > 1e-4)]
            st['between levels, out'] += int(bad.sum())
            o[k] = t.astype(np.float32).astype(float)
            st.update({k + ' in': len(z[k]), k + ' out': len(t), k + ' off road': miss, k + ' cut': cut})
    np.savez(os.path.join(WORK, 'paint29', c + '.npz'), **{k: v for k, v in o.items() if len(v)})
    return c, o, st


if __name__ == '__main__':
    road, work = sys.argv[1:3]
    t0 = time.time()
    os.makedirs(os.path.join(work, 'paint29'), exist_ok=True)
    cells = sorted(f[:-4] for f in os.listdir(os.path.join(work, 'paint_src')))
    done, st = {}, collections.Counter()
    with Pool(4, init, (road, work)) as p:
        for c, o, s in p.imap_unordered(one, cells):
            done[c] = o
            st.update(s)
    print(dict(st))
    rd.pack(work, cells, done)
    print(round(time.time() - t0), 's')
