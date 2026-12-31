"""jc31_floor.py: invisible solid floor under the new paving of Junction City: few flat boxes, none over road or pavement by more than a stud"""
import numpy as np
from shapely.geometry import Point
from shapely.prepared import prep
import jc31_spec as S, jc31_site as Z
from jc31_spec import P


def boxes(T, step=6., tol=.10):
    R = prep(Z.road["R"].buffer(.3)); U, V = np.arange(-66, 520, step), np.arange(-24, 264, step); ok = np.zeros((len(V), len(U)), bool); Y = np.zeros(ok.shape); Tp = prep(T.buffer(1.2))
    for j, v in enumerate(V):
        for i, u in enumerate(U):
            c = P(u + step / 2, v + step / 2)
            if Tp.contains(Point(c)) and not R.intersects(Z.fr((u, v), (u + step, v), (u + step, v + step), (u, v + step))): ok[j, i] = True; Y[j, i] = Z.y_of(*c)
    out = []
    while ok.any():
        j, i = np.argwhere(ok)[0]; best = None
        for h in range(1, len(V) - j + 1):                                   # the largest box from this cell whose height differs little
            if not ok[j:j + h, i].all(): break
            w = 1
            while i + w < len(U) and ok[j:j + h, i + w].all() and np.ptp(Y[j:j + h, i:i + w + 1]) < 2 * tol: w += 1
            if np.ptp(Y[j:j + h, i:i + w]) >= 2 * tol: break
            if best is None or w * h > best[0]: best = (w * h, h, w)
        _, h, w = best; y = (Y[j:j + h, i:i + w].max() + Y[j:j + h, i:i + w].min()) / 2; ok[j:j + h, i:i + w] = False; c = P(U[i] + w * step / 2, V[j] + h * step / 2); out.append([round(float(q), 3) for q in (c[0], y - 2.02, c[1], w * step, 4., h * step, -S.YAW, 0)])
    return out
