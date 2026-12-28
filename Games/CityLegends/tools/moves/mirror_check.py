"""Is every door mirror's picture in front of the car's own glass? (28 Dec 2026: the Chaser's mirrors were torn, its glass
bulges 7 mm.) python tools/moves/mirror_check.py <mounts.csv> [ids]   The csv = SteerMount and the biggest body part of every
built car, printed by a Play. Only the middle of the glass counts: at the edge the frame may stand in front. Says how far the bodywork stands in front of the picture and on what share of it."""
import sys, os, re, json
sys.path.insert(0, 'tools/cars')
import numpy as np, carfix_geo as geo
src = open('src/client/CarScreensData.lua', encoding='utf-8').read(); D = {}; cur = None
v = r'v\(([^)]*)\)'
for l in src.splitlines():
    m = re.match(r'\t(\w+) = \{$', l); cur = m.group(1) if m else cur
    m = re.search(r'\t([LR]) = \{ at = ' + v + ', face = ' + v + r', w = ([\d.]+), h = ([\d.]+), push = ([\d.]+), o = "(\d+)"', l)
    if m: D.setdefault(cur, {})[m[1]] = (np.array(eval('[' + m[2] + ']'), float), np.array(eval('[' + m[3] + ']'), float), float(m[4]), float(m[5]), float(m[6]), m[7])
write = '--write' in sys.argv; want = [a for a in sys.argv[2:] if a != '--write']; bad = 0; OUT = 'tools/moves/mirror_push.json'
table = json.load(open(OUT)) if os.path.exists(OUT) else {}
for row in open(sys.argv[1]).read().split('\n')[1:]:
    r = row.split(','); cid = r[0]; x = [float(a) for a in r[1:4]]; q, s = np.array([float(a) for a in r[5:8]]), np.array([float(a) for a in r[8:11]])
    if cid not in D or (want and cid not in want): continue
    if r[4] == '?' : print(cid, 'no part to line up by: look yourself'); continue
    c = geo.load(cid); P = c['P']
    b = min(c['parts'], key=lambda p: np.abs(np.array(p['size']) - s).sum() + .2 * np.abs(np.array(p['at'])[[0, 2]] - q[[0, 2]]).sum())
    if np.abs(np.array(b['size']) - s).sum() > .15: print(cid, 'biggest part not found offline: look yourself'); continue
    mount = np.array(x) + np.array(b['at']) - q
    T = P.astype(float); mid = T.mean(1)
    for side, (at, n, w, h, push, o) in sorted(D[cid].items()):
        n = n / np.linalg.norm(n); up = np.array([0, 1, 0]) - n * n[1]; up /= np.linalg.norm(up); rt = np.cross(up, n)
        pos = mount + at * 3; near = T[(np.abs(mid - pos) < .8).all(1)]; best = {}
        a, e1, e2 = near[:, 0], near[:, 1] - near[:, 0], near[:, 2] - near[:, 0]; hits = []; tot = 0
        for i in range(2, 10):
            l_, r_ = int(o[i * 4:i * 4 + 2]) / 99, int(o[i * 4 + 2:i * 4 + 4]) / 99; y = .5 - .5 * np.cos(np.pi * (i + .5) / 12)
            for k in np.linspace(l_ + .2 * (r_ - l_), r_ - .2 * (r_ - l_), 9):
                p = pos + rt * (k - .5) * w * 3 - up * (y - .5) * h * 3 - n * .09; tot += 1
                pv = np.cross(np.tile(n, (len(a), 1)), e2); det = (e1 * pv).sum(1); ok = np.abs(det) > 1e-12; det = np.where(ok, det, 1)
                t = p - a; u = (t * pv).sum(1) / det; qv = np.cross(t, e1); vv = (qv @ n) / det; d = (e2 * qv).sum(1) / det
                g = d[ok & (u >= 0) & (vv >= 0) & (u + vv <= 1) & (d >= 0) & (d < .2)]
                if len(g): hits.append((g.max() - .09) / 3 * 1000)
        hits = np.array(hits); front = hits[hits > (push + .0016) * 1000 - .3] if len(hits) else hits
        share = len(front) / tot; need = front.max() if len(front) else 0
        if share > .04: bad += 1
        top = np.percentile(hits, 92) / 1000 if len(hits) else 0
        if top > push + .0001: table.setdefault(cid, {})[side] = round(top, 4) # (CarScreens adds 1.6 mm)
        print(f"{cid:26} {side} glass found {len(hits)/tot:4.0%} in front {share:4.0%} up to {need:4.1f} mm, middle value {np.median(hits) if len(hits) else 0:5.1f}, now {(push + .0016) * 1000:.1f}" + ('  <-- TORN' if share > .04 else ''))
print('mirrors torn:', bad)
if write: json.dump(table, open(OUT, 'w'), indent=1, sort_keys=True); print('written', OUT, len(table), 'cars; now run screens_data.py')
