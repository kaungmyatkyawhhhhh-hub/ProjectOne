"""python box_check.py <work> <boxes.json ...>   how far any box stands over the drawn road, pavement or island (sampled inside the box, 0.45 off)"""
import json, sys
import numpy as np
import shapely
from ring_boxes import top, ROAD, UP
for f in sys.argv[2:]:
    B = json.load(open(f))
    G, H, W = [], [], []
    for n, b in enumerate(B):
        u, v = (np.linspace(-s / 2 + .05, s / 2 - .05, max(3, int(s / .45))) for s in (b['sx'], b['sz']))
        d = np.stack(np.meshgrid(u, v), -1).reshape(-1, 2)
        G.append(d + (b['x'], b['z'])), H.append(b['top'] + d @ (b['slopeX'], b['slopeZ'])), W.append(np.full(len(d), n))
    G, H, W = np.concatenate(G), np.concatenate(H), np.concatenate(W)
    o = np.full(len(G), np.nan)
    key = (G // 1000).astype(int)
    for k in np.unique(key, axis=0):
        m = (key == k).all(1)
        q = G[m]
        o[m] = top(sys.argv[1], shapely.box(*q.min(0) - 1, *q.max(0) + 1), q, ROAD + UP)
    e = H - o
    worst = np.full(len(B), -9.0)
    np.fmax.at(worst, W, e)
    i = np.argsort(-worst)[:5]
    print(f, 'boxes', len(B), 'over by more than 0.1:', int((worst > .1).sum()), '0.3:', int((worst > .3).sum()), 'worst', [(B[j]['x'], B[j]['z'], round(float(worst[j]), 2)) for j in i], '| nothing drawn under', round(float(np.isnan(e).mean()), 3))
    if (worst > .12).any():                                        # a kerb's edge between two test points: that box goes
        json.dump([b for b, w in zip(B, worst) if w <= .12], open(f, 'w'), indent=0)
        print('  taken out:', int((worst > .12).sum()))
