"""Split the place's road surface meshes (RMeshR) by real surface (27 Nov 2026, owner: "not every small road is
asphalt, the big roads & overhead roads are always asphalt"; vault `City Legends/2026-11-27 Roads - realistic surfaces
by road type.md`).

Kinds written (YangonRoadSurface.LOOK gives each its MaterialVariant + colour):
  R   big roads (OSM trunk / primary / secondary / tertiary + links) and every flyover deck: asphalt
  RP  (in the R mesh, vertex tint) sparse repair patches on R (rectangles along a lane, some long thin trench patches): same asphalt, darker
  RT  (in the R mesh, vertex tint) sparse tar-sealed crack seams on R (thin strips along / across a lane): same asphalt, near-black, glossier
  RC  small streets (residential / service / living_street / unclassified / track): cast concrete (OSM: untagged
      residential lanes in the owner's Yangon clips are pale concrete; OSM concrete / paving_stones / sett too)
  RA  small streets OSM-tagged asphalt / paved: rough lane asphalt (the asphalt variant, lighter and greyer)
  RU  small streets OSM-tagged unpaved / ground / gravel / dirt / compacted: packed gravel (YgnGravel)
Every piece is the old triangle cut exactly on the patch outline (roads05_clip), in the same plane: nothing new sits
over the road, so nothing can z-fight, and the paint (0.08 over the road) is untouched.

    python road_surface_split.py <work dir>
work dir holds match.json (roadbugs_index.py with RB_OUT=<work dir>, meshes_place.txt = Studio RMLIST rows of RMeshR
only). Writes <work dir>/glb/rsurf_<n>.glb (meshes KIND_<cell>s<k>_<box>), <work dir>/swap.json {old place row -> new
mesh names} and stats.json. Network: NET (roads05 P1-P12, the place's roads), OSM: build/osm_ygn/roads.json.

(24 Dec 2026, owner's picture of a street corner) The edge between a big road and a side street is cut EXACTLY along the
big road's own edge (BigArea); before, whole triangles went to one side or the other and every street mouth ended in white
spikes on the asphalt. Meshes are welded (road_pack), so the files are about a quarter of the size.
"""
import collections, json, math, os, sys
from multiprocessing import Pool
import numpy as np
import shapely
from shapely.geometry import Polygon, LineString, box as sbox
from scipy.spatial import cKDTree

os.environ.setdefault('YANGON_SCALE', '1to1')
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'yangon', 'city'))
sys.stdout.reconfigure(encoding='utf-8')
import geo
import roads05_clip
from roadbugs_index import read_glb
sys.path.insert(0, HERE)
import road_pack, road_tjoin

NET = os.path.join(ROOT, 'build', 'city_1to1', 'roads05_P1_P2_P3_P4_P5_P6_P7_P8_P9_P10_P11_P12', 'roads.json')
OSM = os.path.join(ROOT, 'build', 'osm_ygn', 'roads.json')
BIG = {'motorway', 'trunk', 'primary', 'secondary', 'tertiary', 'motorway_link', 'trunk_link', 'primary_link',
       'secondary_link', 'tertiary_link'}
SURF = {'asphalt': 'RA', 'paved': 'RA', 'concrete': 'RC', 'concrete:lanes': 'RC', 'concrete:plates': 'RC',
        'paving_stones': 'RC', 'sett': 'RC', 'unpaved': 'RU', 'ground': 'RU', 'gravel': 'RU', 'dirt': 'RU',
        'compacted': 'RU', 'fine_gravel': 'RU', 'sand': 'RU', 'earth': 'RU', 'mud': 'RU'}
# patches and tar seams ride in the R mesh as vertex colours (a .glb's vertex colour tints the MaterialVariant): no extra
# meshes for them (each is a unique mesh asset to stream)
ONLY = set(c for c in os.environ.get('RSURF_ONLY', '').split(',') if c)   # pilot: only these cells
TINT = {'RP': (196, 196, 200), 'RT': (110, 110, 116)}
rng = np.random.default_rng(1127)


# ------------------------------------------------------------------------------------------------ network
def segments():
    """every sample pair of every road and deck: p0, p1 (x, y, z), half, cls ('R' or small kind), road index"""
    d = json.load(open(NET, encoding='utf-8'))
    roads = d['roads']
    small_kind = osm_surface(roads)
    S = []
    for i, r in enumerate(roads):
        cls = 'R' if r.get('hw') in BIG else small_kind.get(i, 'RC')
        s = r['s']
        for a, b in zip(s, s[1:]):
            S.append((a[:3], b[:3], max(a[6], a[7], b[6], b[7]), cls, i))
    for k, dk in enumerate(d['decks']):
        s = dk['s']
        for a, b in zip(s, s[1:]):
            S.append((a[:3], b[:3], max(a[6], a[7], b[6], b[7]), 'R', -1 - k))
    return roads, d['decks'], S


def osm_surface(roads):
    """small road index -> RA / RU where OSM tags the ways under it (majority of its samples), else nothing (RC)"""
    ways = json.load(open(OSM, encoding='utf-8'))['roads']
    pts, kinds = [], []
    for w in ways:
        t = w['t']
        k = SURF.get(t.get('surface', ''))
        if not k or t.get('highway') in BIG or t.get('highway') in ('footway', 'path', 'steps', 'cycleway', 'pedestrian'):
            continue
        P = [geo.world(lon, lat) for lon, lat in w['p']]
        for a, b in zip(P, P[1:]):
            n = max(1, int(math.dist(a, b) / 6))
            for j in range(n):
                f = (j + 0.5) / n
                pts.append((a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f))
                kinds.append(k)
    tree = cKDTree(np.array(pts))
    out = {}
    for i, r in enumerate(roads):
        if r.get('hw') in BIG:
            continue
        xz = np.array([(q[0], q[2]) for q in r['s']])
        dd, ii = tree.query(xz, distance_upper_bound=max(10.0, r['half'] * 0.8))
        votes = collections.Counter(kinds[j] for dist, j in zip(dd, ii) if np.isfinite(dist))
        if votes and sum(votes.values()) >= 0.5 * len(xz):
            out[i] = votes.most_common(1)[0][0]
    return out


MOUTH = 14.0   # a surface outside every big road belongs to a small street whose edge is this near


class BigArea:
    """the big roads' (and big roundabouts') own surface as polygons, in overlapping runs, each with its heights"""

    def __init__(self, roads, decks, rings):
        G, lo, hi = [], [], []
        for s in [r['s'] for r in roads if r.get('hw') in BIG] + [d['s'] for d in decks]:
            a = np.array([q[:8] for q in s], float)
            n = np.stack([-a[:, 4], a[:, 3]], 1)
            L = a[:, [0, 2]] - n * a[:, 6:7]
            R = a[:, [0, 2]] + n * a[:, 7:8]
            for k in range(0, max(1, len(a) - 1), 8):
                e = min(len(a), k + 12)
                q = np.stack([L[k:e - 1], L[k + 1:e], R[k + 1:e], R[k:e - 1]], 1)
                g = shapely.make_valid(shapely.polygons(q))
                G.append(shapely.union_all(g).buffer(0.02, join_style='mitre'))
                lo.append(a[k:e, 1].min())
                hi.append(a[k:e, 1].max())
        big = {r['name'] for r in roads if r.get('hw') in BIG}
        for c in rings:
            if any(x in big for x in c['arms']):
                G.append(shapely.Point(c['c'][0], c['c'][2]).buffer(c['r_out'] + 0.1, quad_segs=48))
                lo.append(c['c'][1])
                hi.append(c['c'][1])
        self.G, self.lo, self.hi = np.array(G, object), np.array(lo), np.array(hi)
        self.tree = shapely.STRtree(self.G)

    def cut(self, T):
        """triangles -> (on a big road, off it); a triangle over the edge is cut on it, in its own plane"""
        P = shapely.polygons(T[:, :, [0, 2]])
        y0, y1 = T[:, :, 1].min(1) - 4, T[:, :, 1].max(1) + 4
        i, j = self.tree.query(P, predicate='covered_by')
        ok = (self.lo[j] <= y1[i]) & (self.hi[j] >= y0[i])
        ins = np.zeros(len(T), bool)
        ins[i[ok]] = True
        rest = np.flatnonzero(~ins)
        i, j = self.tree.query(P[rest], predicate='intersects')
        ok = (self.lo[j] <= y1[rest[i]]) & (self.hi[j] >= y0[rest[i]])
        i, j = i[ok], j[ok]
        IN, OUT = [T[ins]], [T[np.setdiff1d(rest, rest[i])]]
        for k in np.unique(i):
            t = T[rest[k]]
            a, b = cut(t[None], shapely.union_all(self.G[j[i == k]]))
            IN.append(a)
            OUT.append(b)
        return np.concatenate(IN), np.concatenate(OUT)


class Classifier:
    def __init__(self, S):
        self.A = np.array([s[0] for s in S], float)
        self.B = np.array([s[1] for s in S], float)
        self.H = np.array([s[2] for s in S], float)
        self.C = [s[3] for s in S]
        self.Rd = np.array([s[4] for s in S])
        self.tree = cKDTree(((self.A + self.B) / 2)[:, [0, 2]])

    def many(self, P, k=48):
        """kind of the road surface at each world point (n, 3): the biggest road whose corridor (and level) holds
        it, else the closest road at its level, else R (vectorised over the k nearest sample segments)"""
        k = min(k, len(self.A))
        _, I = self.tree.query(P[:, [0, 2]], k=k)
        A, B = self.A[I], self.B[I]                     # (n, k, 3)
        ab = B - A
        L2 = ab[..., 0] ** 2 + ab[..., 2] ** 2
        t = ((P[:, None, 0] - A[..., 0]) * ab[..., 0] + (P[:, None, 2] - A[..., 2]) * ab[..., 2]) / np.maximum(L2, 1e-9)
        t = np.clip(t, 0, 1)
        Q = A + ab * t[..., None]
        lat = np.hypot(P[:, None, 0] - Q[..., 0], P[:, None, 2] - Q[..., 2])
        over = lat - self.H[I]
        big = np.array([c == 'R' for c in self.C])[I]
        ok = np.abs(P[:, None, 1] - Q[..., 1]) <= 4.0
        # rank: inside a big corridor (0), inside a small one (1), outside: by distance past the edge
        score = np.where(over <= 1.5, np.where(big, -1e6, -1e5) + over, over)
        score = np.where(ok, score, np.inf)
        j = np.argmin(score, axis=1)
        C = np.array(self.C, dtype=object)
        seg = I[np.arange(len(P)), j]
        out = C[seg]
        bad = ~np.isfinite(score[np.arange(len(P)), j])
        out[bad] = 'R'
        road = self.Rd[seg]
        road[bad] = -1
        return out, road, np.where(bad, np.inf, over[np.arange(len(P)), j])


# ------------------------------------------------------------------------------------------------ patches, seams
def big_overlays(roads, decks):
    """sparse repair patches (RP) and tar seams (RT) along the big roads: list of (kind, polygon xz, y)"""
    out = []
    lines = [(r['s'], r) for r in roads if r.get('hw') in BIG] + [(dk['s'], dk) for dk in decks]
    for s, r in lines:
        acc = 0.0
        nxt = rng.uniform(40, 160)
        for a, b in zip(s, s[1:]):
            L = math.hypot(b[0] - a[0], b[2] - a[2])
            acc += L
            while acc > nxt:
                f = 1 - (acc - nxt) / max(L, 1e-6)
                x, y, z = (a[i] + (b[i] - a[i]) * f for i in range(3))
                dx, dz = a[3], a[4]
                nx, nz = -dz, dx
                hl, hr = a[6], a[7]
                side = rng.uniform(-hl + 3, hr - 3) if hl + hr > 8 else 0.0
                cx, cz = x + nx * side, z + nz * side
                roll = rng.random()
                if roll < 0.55:      # repair patch: 5-16 long, 4-10 wide, a little skewed
                    l, w = rng.uniform(5, 16), rng.uniform(4, min(10, hl + hr - 2))
                    out.append(('RP', _rect(cx, cz, dx, dz, l, w, rng.uniform(-0.12, 0.12)), y))
                elif roll < 0.68:    # utility trench patch: long and thin along the lane
                    l, w = rng.uniform(30, 90), rng.uniform(2.2, 3.2)
                    out.append(('RP', _rect(cx, cz, dx, dz, l, w, 0), y))
                elif roll < 0.85:    # sealed crack along the lane (wavy)
                    out.append(('RT', _wavy(cx, cz, dx, dz, rng.uniform(25, 70), 0.45), y))
                else:                # sealed crack across the lane
                    out.append(('RT', _wavy(cx, cz, nx, nz, rng.uniform(8, 14), 0.4), y))
                nxt += rng.uniform(50, 170)
    return out


def _rect(cx, cz, dx, dz, l, w, skew):
    c, s = math.cos(skew), math.sin(skew)
    ux, uz = dx * c - dz * s, dx * s + dz * c
    vx, vz = -uz, ux
    return Polygon([(cx + ux * l / 2 * i + vx * w / 2 * j, cz + uz * l / 2 * i + vz * w / 2 * j)
                    for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))])


def _wavy(cx, cz, dx, dz, l, w):
    nx, nz = -dz, dx
    n = max(3, int(l / 6))
    pts, off = [], 0.0
    for k in range(n + 1):
        t = -l / 2 + l * k / n
        off += rng.normal(0, 0.5)
        pts.append((cx + dx * t + nx * off, cz + dz * t + nz * off))
    return LineString(pts).buffer(w / 2, cap_style='flat', join_style='mitre', mitre_limit=2.0)


def street_uv(T, rid, roads):
    """small-street concrete: road-local UVs in texture tiles (U = along / 64, V = across / 32 from the centre line) so
    the concrete map's slab joints, centre joint and tyre paths follow the street (road_textures.concrete_street).
    Roblox projects a MaterialVariant in WORLD space on a MeshPart (tested 27 Nov: the joints ran at 45 degrees on a
    diagonal street), so these meshes wear a SurfaceAppearance, which does use the mesh UVs (YangonRoadSurface).
    Vertex colours don't show under a SurfaceAppearance: corners stay white."""
    V = T.reshape(-1, 3)
    R = np.repeat(rid, 3)
    UV = np.zeros((len(V), 2))
    C = np.full((len(V), 3), 255.0)
    for r in np.unique(R):
        m = R == r
        if r < 0:
            UV[m] = V[m][:, [0, 2]] / 32.0
            continue
        sm = roads[r]['s']
        P = np.array([(q[0], q[2]) for q in sm], float)
        line = LineString(P)
        pts = shapely.points(V[m][:, 0], V[m][:, 2])
        u = shapely.line_locate_point(line, pts)
        a = shapely.get_coordinates(shapely.line_interpolate_point(line, u))
        b = shapely.get_coordinates(shapely.line_interpolate_point(line, np.minimum(u + 0.5, line.length)))
        b2 = shapely.get_coordinates(shapely.line_interpolate_point(line, np.maximum(u - 0.5, 0)))
        d = b - b2
        q = V[m][:, [0, 2]] - a
        t = np.hypot(q[:, 0], q[:, 1]) * np.sign(d[:, 0] * q[:, 1] - d[:, 1] * q[:, 0] + 1e-12)
        seed = np.random.default_rng(r)
        UV[m, 0] = (u + seed.uniform(0, 64)) / 64.0
        UV[m, 1] = t / 32.0
    return UV.reshape(-1, 3, 2), np.clip(C, 0, 255).reshape(-1, 3, 3)


# ------------------------------------------------------------------------------------------------ main
def cut(T, poly):
    """T split into (inside poly, outside poly), both exact and in the old triangles' planes"""
    if len(T) == 0:
        return T, T
    polys = shapely.polygons(T[:, :, [0, 2]])
    hit = shapely.intersects(polys, poly) & (shapely.area(shapely.intersection(polys, poly)) > 1e-6)
    if not hit.any():
        return T[:0], T
    miss, T = T[~hit], T[hit]
    # every hit triangle cut both ways explicitly (clip_tris keeps a triangle whole when its 3 corners are outside a
    # polygon, but a patch smaller than the triangle can sit inside it: the patch area was counted twice)
    ins, outs = [], []
    for t in T:
        n = np.cross(t[1] - t[0], t[2] - t[0])
        tp = Polygon(t[:, [0, 2]])
        if not tp.is_valid or abs(n[1]) < 0.05 * np.linalg.norm(n):   # walls stay whole (as clip_tris)
            outs.append(t)
            continue
        up = n[1] > 0
        for g, acc in ((tp.intersection(poly), ins), (tp.difference(poly), outs)):
            for xz in roads05_clip._tris_of(g):
                q = np.stack([xz[:, 0], roads05_clip._lift(t, xz), xz[:, 1]], 1)
                m = np.cross(q[1] - q[0], q[2] - q[0])
                acc.append(q if (m[1] > 0) == up else q[[0, 2, 1]])
    I = np.array(ins).reshape(-1, 3, 3)
    O = np.concatenate([miss, np.array(outs).reshape(-1, 3, 3)])
    return I, O


def area(T):
    return float(np.abs(np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])[:, 1]).sum() / 2) if len(T) else 0.0


def one(m):
    """one old mesh -> {kind: [(triangles, colours, uvs)]}, area in"""
    T = np.asarray(read_glb(m['glb'] if m['glb'].startswith('p8:') else os.path.join(ROOT, m['glb']))[m['name']], float)
    out = collections.defaultdict(list)
    a0 = area(T)
    TB, TS = N['big'].cut(T)
    if len(TS):
        cls, rid, over = N['small'].many(TS.mean(1))
        cls = np.where(over <= MOUTH, cls, 'R')
        for k in ('RA', 'RU'):
            if (cls == k).any():
                out[k].append((TS[cls == k], None, None))
        rc = cls == 'RC'
        if rc.any():
            uv, cs = street_uv(TS[rc], rid[rc], N['roads'])
            out['RC'].append((TS[rc], cs, uv))
        TB = np.concatenate([TB, TS[cls == 'R']])
    if len(TB):   # overlays on this mesh's big triangles (same level only)
        ov = N['ov']
        lo, hi = TB[:, :, [0, 2]].min((0, 1)), TB[:, :, [0, 2]].max((0, 1))
        near = N['otree'].query(sbox(lo[0], lo[1], hi[0], hi[1]))
        ymin, ymax = TB[:, :, 1].min() - 4, TB[:, :, 1].max() + 4
        for k in ('RT', 'RP'):   # seams win over patches where they cross
            gs = [ov[i][1] for i in near if ov[i][0] == k and ymin <= ov[i][2] <= ymax]
            if gs and len(TB):
                ins, TB = cut(TB, shapely.union_all(gs))
                if len(ins):
                    out['R'].append((ins, np.broadcast_to(np.array(TINT[k], float), (len(ins), 3, 3)), None))
        out['R'].append((TB, None, None))
    return m['cell'], dict(out), a0


N = {}


def setup():
    d = json.load(open(NET, encoding='utf-8'))
    roads, decks, S = segments()
    ov = big_overlays(roads, decks)
    N.update(roads=roads, big=BigArea(roads, decks, d['roundabouts']), small=Classifier([s for s in S if s[3] != 'R']),
             ov=ov, otree=shapely.STRtree([g for _, g, _ in ov]))


def _join(job):
    cell, parts, near = job
    a = road_tjoin.open_edges(parts)
    new, near = road_tjoin.fix(parts, near)
    new, _ = road_tjoin.fix(new, near)      # (an edge bent onto its corners can touch one more)
    return cell, new, a, road_tjoin.open_edges(new), sum(len(p[1]) for p in parts), sum(len(p[1]) for p in new)


def share_corners(cells):
    """one cell's surfaces (all kinds) and the cells beside it meet corner on corner (road_tjoin.py)"""
    by = collections.defaultdict(list)
    for (k, cell), parts in cells.items():
        by[cell] += [(k, t, c, u) for t, c, u in parts if len(t)]
    pts = {c: np.unique(np.round(np.concatenate([p[1].reshape(-1, 3) for p in ps]), 3), axis=0) for c, ps in by.items()}
    box = {c: (v.min(0) - 1, v.max(0) + 1) for c, v in pts.items()}

    def jobs():
        for c in sorted(by, key=lambda c: -len(pts[c])):
            lo, hi = box[c]
            near = [v[((v >= lo) & (v <= hi)).all(1)] for o, v in pts.items() if o != c and (box[o][0] <= hi).all() and (box[o][1] >= lo).all()]
            yield c, by[c], np.concatenate(near) if near else None
    out, S = collections.defaultdict(list), collections.Counter()
    with Pool(min(7, len(by))) as pool:
        for cell, new, a, b, n0, n1 in pool.imap_unordered(_join, jobs()):
            for k, t, c, u in new:
                out[(k, cell)].append((t, c, u))
            S.update(edges_with_loose_corners_before=a[0], after=b[0], triangles_before=n0, triangles_after=n1)
    print(dict(S))
    return out


def main(work):
    match = json.load(open(os.path.join(work, 'match.json')))['match']
    rows = [m for _, m in sorted(match.items(), key=lambda kv: str(kv[0])) if m['kind'] == 'R' and (not ONLY or m['cell'] in ONLY)]
    cells, stats = collections.defaultdict(list), collections.Counter()
    with Pool(min(8, len(rows)), setup) as pool:
        for cell, out, a0 in pool.imap_unordered(one, rows):
            stats['area_in'] += a0
            for k, parts in out.items():
                for t, c, u in parts:
                    stats['area_out'] += area(t)
                    stats['tris_' + k] += len(t)
                    cells[(k, cell)].append((t, c, u))
    # self-check: the cut keeps the surface (area in = area out within 0.1%)
    print(dict(stats))
    assert abs(stats['area_out'] - stats['area_in']) < 0.001 * stats['area_in'] + 1, (stats['area_in'], stats['area_out'])
    json.dump(dict(stats), open(os.path.join(work, 'stats.json'), 'w'), indent=1)
    road_pack.write(work, 'rsurf', share_corners(cells), snap=False)


if __name__ == '__main__':
    main(sys.argv[1])
