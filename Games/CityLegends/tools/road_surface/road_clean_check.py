"""road_clean.py's independent check (24 Dec 2026): old pieces against the new meshes, from the files only.

    python road_clean_check.py <work dir> <cell> [picture folder]
Old top area not covered by a new top within 0.15 in height, new top area where nothing was, both listed by place (worst
first), and one top-down picture of the worst place of each kind (left old, right new).
"""
import collections, json, os, sys
import numpy as np, shapely
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'yangon', 'city'))
from roadbugs_index import read_glb
G = {'KR': 'K', 'KW': 'K', 'P': 'P', 'L': 'L', 'LY': 'LY', 'LZ': 'LZ'}


def tops(T):
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); L = np.linalg.norm(n, axis=1)
    return T[(n[:, 1] > 0.5 * L) & (L > 1e-6)]


def samples(T, step=0.5):
    """random points on the triangles, one per `step` area"""
    rng = np.random.default_rng(1)
    a = np.linalg.norm(np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]), axis=1) / 2
    k = rng.choice(len(T), size=min(60000, max(200, int(a.sum() / step))), p=a / a.sum())
    r = np.sort(rng.random((len(k), 2)), 1)
    w = np.stack([r[:, 0], r[:, 1] - r[:, 0], 1 - r[:, 1]], 1)
    return (T[k] * w[:, :, None]).sum(1), a.sum()


def uncovered(S, T, dy=0.15, near=0.1):
    """samples with no top of T within `near` in plan and dy in height"""
    t = shapely.STRtree(shapely.polygons(T[:, :, [0, 2]]))
    i, j = t.query(shapely.points(S[:, [0, 2]]), predicate='dwithin', distance=near)
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    y = T[j, 0, 1] - (n[j, 0] * (S[i, 0] - T[j, 0, 0]) + n[j, 2] * (S[i, 2] - T[j, 0, 2])) / n[j, 1]
    ok = np.zeros(len(S), bool); ok[i[np.abs(y - S[i, 1]) < dy]] = True
    return ~ok


def draw(old, new, x, z, r, out):
    im = Image.new('RGB', (1400, 700), (20, 60, 20)); d = ImageDraw.Draw(im)
    for k, T in enumerate((old, new)):
        c = T[:, :, [0, 2]].mean(1); T = T[(abs(c[:, 0] - x) < 6 * r) & (abs(c[:, 1] - z) < 6 * r)]
        L = Image.new('RGB', (700, 700), (20, 60, 20)); dl = ImageDraw.Draw(L)
        for t in T[np.argsort(T[:, :, 1].mean(1))]:
            dl.polygon([((p[0] - x + r) * 350 / r, (p[2] - z + r) * 350 / r) for p in t], fill=(150, 146, 138), outline=(0, 0, 0))
        im.paste(L, (700 * k, 0))
    d.line([(700, 0), (700, 700)], fill=(255, 0, 0), width=2); im.save(out)


def main(work, cell, pics=None):
    M = json.load(open(os.path.join(work, 'match.json')))['match']
    rows = [v for v in M.values() if v['cell'] == cell]
    if not any(v['kind'] == 'P' for v in rows):
        rows += [v for v in json.load(open(os.path.join(ROOT, 'build/city_1to1/roadbugs_25nov/match.json')))['match'].values() if v['cell'] == cell and v['glb'].startswith('p8:')]
    new = np.load(os.path.join(work, 'npz', cell + '.npz')); old = collections.defaultdict(list); c = {}
    for v in rows:
        if v['kind'] in G:
            if v['glb'] not in c: c[v['glb']] = read_glb(v['glb'] if v['glb'].startswith('p8:') else os.path.join(ROOT, v['glb']))
            old[G[v['kind']]].append(c[v['glb']][v['name']])
    for k, L in old.items():
        O, N = tops(np.concatenate(L)), tops(new[k])
        for tag, A, B in (('lost', O, N), ('added', N, O)):
            S, area = samples(A); bad = uncovered(S, B); P = S[bad]
            print(cell, k, tag, 'share %.4f of %.0f' % (bad.mean(), area), end=' ')
            if len(P):
                q, n = np.unique(np.round(P[:, [0, 2]] / 20) * 20, axis=0, return_counts=True); o = np.argsort(-n)[:3]
                print([(int(a[0]), int(a[1]), int(b)) for a, b in zip(q[o], n[o])], 'of', len(P), end='')
                if pics and bad.mean() > 0.002: draw(O, N, *q[o[0]], 22, os.path.join(pics, '%s_%s_%s.png' % (cell, k, tag)))
            print()


if __name__ == '__main__':
    main(*sys.argv[1:])
