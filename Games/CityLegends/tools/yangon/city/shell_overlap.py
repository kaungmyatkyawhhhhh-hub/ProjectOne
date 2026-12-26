"""(26 Dec 2026, owner: "2 buildings inside each other") the plain boxes that fill the ordinary buildings are rectangles laid
over the real outline (shells.collision): on an L / U / bent house they reach over the house next door. The outlines
themselves do not overlap (within a district). This finds every box that stands in somebody else's outline, cuts it to its own
building, and writes what to swap in Studio.
  python tools/yangon/city/shell_overlap.py        -> build/city_1to1/shellfix_26dec/fix.json + a count
Input: build/city_1to1/buildings_P*/ (plots.json = the outlines, Shell_*.txt = the boxes as placed)."""
import json, math, os, sys, time
from collections import Counter, defaultdict
from concurrent.futures import ProcessPoolExecutor
from shapely.geometry import Polygon
from shapely.strtree import STRtree
from shapely.ops import unary_union

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..', '..', 'build', 'city_1to1')
OUT = os.path.join(ROOT, 'shellfix_26dec')
TAGS = ['P%d' % k for k in range(1, 13)]
BOX = 260.0    # what one more box may cost, in sq studs of overshoot (fewer boxes = fewer draw calls)
DEEP = 25.0   # sq studs of somebody else's outline under a box that count


def rect(x, z, sx, sz, yw):
    c, s = math.cos(yw), math.sin(yw)
    return Polygon([(x + c * u + s * v, z - s * u + c * v) for u, v in ((-sx / 2, -sz / 2), (sx / 2, -sz / 2), (sx / 2, sz / 2), (-sx / 2, sz / 2))])


def load():
    plots, boxes = [], []
    for t in TAGS:
        d = os.path.join(ROOT, 'buildings_' + t)
        for r in json.load(open(os.path.join(d, 'plots.json'))):
            g = Polygon(r['poly']).buffer(0)
            if g.geom_type == 'MultiPolygon':
                g = max(g.geoms, key=lambda q: q.area)
            plots.append(dict(id=r['id'], t=t, wall=r['wall'], base=r['base'], floors=r['floors'], arch=r['arch'], g=g))
        for f in sorted(os.listdir(d)):
            if f.startswith('Shell_'):
                for l in open(os.path.join(d, f)):
                    a = l.split()
                    if a and a[0] == 'S':
                        x, y, z, sx, sy, sz, yw = map(float, a[2:9])
                        boxes.append(dict(t=t, tile=a[1], x=x, y=y, z=z, sx=sx, sy=sy, sz=sz, yw=yw, wall=a[9], flat=a[10], g=rect(x, z, sx, sz, yw)))
    return plots, boxes


def owners(plots, boxes):
    """the building a box belongs to: same district, same wall, the outline it covers most of"""
    tree = STRtree([p['g'] for p in plots])
    lost = 0
    for b in boxes:
        best = None
        for j in tree.query(b['g'], predicate='intersects'):
            p = plots[j]
            if p['t'] != b['t'] or p['wall'] != b['wall']:
                continue
            a = p['g'].intersection(b['g']).area
            # (its foot = the base - 1, a step of 0.04 down for each box)
            foot = abs((b['y'] - b['sy'] / 2) - (p['base'] - 1.0))
            s = a - 1000 * max(0.0, foot - 1.0)
            if best is None or s > best[0]:
                best = (s, j)
        b['own'] = best[1] if best else None
        lost += best is None
    return tree, lost


def frame(g):
    r = g.minimum_rotated_rectangle
    if r.geom_type != 'Polygon':
        return None
    c = list(r.exterior.coords)
    e = max(((c[k + 1][0] - c[k][0], c[k + 1][1] - c[k][1]) for k in range(2)), key=lambda v: math.hypot(*v))
    n = math.hypot(*e)
    return (e[0] / n, e[1] / n) if n > 1e-6 else None


def aligned(g, e):
    """the box round g along the direction e: centre, e, half length, half width"""
    u = [x * e[0] + z * e[1] for x, z in g.exterior.coords]
    v = [-x * e[1] + z * e[0] for x, z in g.exterior.coords]
    cu, cv = (min(u) + max(u)) / 2, (min(v) + max(v)) / 2
    return (cu * e[0] - cv * e[1], cu * e[1] + cv * e[0]), e, (max(u) - min(u)) / 2, (max(v) - min(v)) / 2


def poly_of(b):
    (cx, cz), e, hl, hw = b
    return Polygon([(cx + e[0] * s * hl - e[1] * t * hw, cz + e[1] * s * hl + e[0] * t * hw) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))])


def best_box(g, main):
    """along the building's own direction, or the piece's own when that is much tighter"""
    b = aligned(g, main)
    f = frame(g)
    if f:
        o = aligned(g, f)
        if o[2] * o[3] < 0.9 * b[2] * b[3]:
            return o
    return b


def cut(g, main, bad, depth):
    """boxes over the piece g; bad = what they must not cover"""
    b = best_box(g, main)
    r = poly_of(b)
    into = r.intersection(bad).area
    over = max(0.0, r.area - g.area)
    cost0 = 4 * into + over
    if depth == 0 or g.area < 60 or (into < 4 and over < max(BOX, 0.12 * r.area)):
        return [b], cost0
    (cx, cz), e, hl, hw = b
    best = None
    for ax, half in ((e, hl), ((-e[1], e[0]), hw)):
        if half < 5:
            continue
        # cuts at the outline's own corners and at thirds
        ks = {0.0, half / 3, -half / 3}
        for x, z in g.exterior.coords:
            s = (x - cx) * ax[0] + (z - cz) * ax[1]
            if abs(s) < half - 2.5:
                ks.add(round(s, 1))
        ks = sorted(ks)
        if len(ks) > 24:
            ks = ks[::len(ks) // 24 + 1]
        o = (-ax[1], ax[0]); big = hl + hw + 50
        for s in ks:
            parts, c = [], BOX
            for lo, hi in ((-half - 5, s + 0.9), (s - 0.9, half + 5)):   # (0.9 into each other: no slit between them)
                q = g.intersection(Polygon([(cx + ax[0] * i + o[0] * j, cz + ax[1] * i + o[1] * j) for i, j in ((lo, -big), (hi, -big), (hi, big), (lo, big))]))
                for w in (q.geoms if hasattr(q, 'geoms') else [q]):
                    if w.geom_type == 'Polygon' and w.area > 12:
                        w = w.buffer(0)
                        r2 = poly_of(best_box(w, main))
                        c += 4 * r2.intersection(bad).area + max(0.0, r2.area - w.area)
                        parts.append(w)
            if parts and (best is None or c < best[0]):
                best = (c, parts)
    if best is None or best[0] >= cost0:
        return [b], cost0
    out, c = [], 0.0
    for w in best[1]:
        x, k = cut(w, main, bad, depth - 1)
        out += x; c += k
    return out, c


def pull_in(b, bad, tol=1.5, step=0.5):
    """a box that still reaches into `bad`: its sides come in, the one that frees most first"""
    (cx, cz), e, hl, hw = b
    E = [-hl, hl, -hw, hw]
    def P(t):
        return Polygon([(cx + e[0] * u - e[1] * v, cz + e[1] * u + e[0] * v) for u, v in ((t[0], t[2]), (t[1], t[2]), (t[1], t[3]), (t[0], t[3]))])
    ov = P(E).intersection(bad).area
    for _ in range(300):
        if ov <= tol:
            break
        best = None
        for k, d in ((0, step), (1, -step), (2, step), (3, -step)):
            t = list(E); t[k] += d
            if t[1] - t[0] < 3 or t[3] - t[2] < 3:
                continue
            q = P(t); o = q.intersection(bad).area
            side = (t[3] - t[2]) if k < 2 else (t[1] - t[0])
            gain = (ov - o) / (side * step)          # freed for each stud given up
            if best is None or gain > best[0]:
                best = (gain, o, t)
        if best is None:
            return None
        _, ov, E = best
    u, v = (E[0] + E[1]) / 2, (E[2] + E[3]) / 2
    return (cx + e[0] * u - e[1] * v, cz + e[1] * u + e[0] * v), e, (E[1] - E[0]) / 2, (E[3] - E[2]) / 2


def redo(p, old, nbr):
    """new boxes for the building p; old = its boxes now, nbr = the outlines round it"""
    far = unary_union([q.buffer(0.6) for q in nbr])
    g = p['g'].difference(far)
    if g.geom_type != 'Polygon':
        gs = [q for q in g.geoms if q.geom_type == 'Polygon' and q.area > 12] if hasattr(g, 'geoms') else []
    else:
        gs = [g]
    # not on ground that no box of this building stood on before (a road may be there)
    was = unary_union([b['g'].buffer(1.0) for b in old] + [p['g'].buffer(0.3)])
    env = was.envelope.buffer(60)
    bad = unary_union([far, env.difference(was)])
    main = frame(p['g']) or (1.0, 0.0)
    out = []
    for q in gs:
        for b in cut(q, main, bad, 4)[0]:
            b = pull_in(b, bad)
            if b and b[2] > 1.5 and b[3] > 1.5:
                out.append(b)
    # one that lies inside another is not needed
    out.sort(key=lambda b: -b[2] * b[3])
    keep = []
    for b in out:
        r = poly_of(b)
        if keep and r.difference(unary_union([poly_of(k) for k in keep])).area < 6:
            continue
        keep.append(b)
    return keep


def one(job):
    p, old, nbr = job
    c2 = Counter()
    global BOX
    new, keep = redo(p, old, nbr), BOX
    def own(bs):
        return unary_union([poly_of(b) for b in bs]).intersection(p['g']).area / p['g'].area if bs else 0.0
    s_ = own(new)
    for fine in (60.0, 15.0):          # (a narrow house nicked by a corner lost half of itself: more, smaller boxes there)
        if s_ < 0.87:
            BOX = fine
            alt = redo(p, old, nbr)
            if own(alt) > s_ + 0.04:
                new, s_ = alt, own(alt)
    BOX = keep
    top = max(b['y'] + b['sy'] / 2 for b in old); low = min(b['y'] - b['sy'] / 2 for b in old)
    first = max(old, key=lambda b: b['y'] + b['sy'] / 2)
    rows = []
    for k, ((cx, cz), e, hl, hw) in enumerate(new):
        ins = 0.25 + 0.08 * k
        t = top - 0.08 * k; lo = low - 0.02 * k
        rows.append([round(cx, 3), round((t + lo) / 2, 3), round(cz, 3), round(max(1.0, 2 * (hl - ins)), 3), round(t - lo, 3), round(max(1.0, 2 * (hw - ins)), 3), round(math.atan2(-e[1], e[0]), 5)])
    u = unary_union([rect(r[0], r[2], r[3], r[5], r[6]) for r in rows]) if rows else Polygon()
    was = unary_union([b['g'] for b in old])
    s1, s0 = u.intersection(p['g']).area / p['g'].area, was.intersection(p['g']).area / p['g'].area
    left = max([u.intersection(q).area for q in nbr] or [0])
    c2['left in a neighbour > 25'] += left > DEEP
    c2['left > 5'] += left > 5
    c2['covers under 80% of itself'] += s1 < 0.8
    c2['nothing left'] += not rows
    c2['old boxes'] += len(old); c2['new boxes'] += len(rows)
    return dict(id=p['id'], t=p['t'], arch=p['arch'], s0=round(s0, 2), s1=round(s1, 2), left=round(left, 1), wall=p['wall'],
                old=[[b['x'], b['y'], b['z'], b['sx'], b['sy'], b['sz'], b['yw'], b['tile']] for b in old], new=rows), c2, s1


if __name__ == '__main__':
    t0 = time.time()
    plots, boxes = load()
    tree, lost = owners(plots, boxes)
    print('%d outlines, %d boxes, %d without an owner, %.0f s' % (len(plots), len(boxes), lost, time.time() - t0))
    # outlines against outlines
    pp = Counter(); worst = []
    for i, p in enumerate(plots):
        for j in tree.query(p['g'], predicate='intersects'):
            if j > i:
                a = p['g'].intersection(plots[j]['g']).area
                if a > DEEP:
                    f = a / min(p['g'].area, plots[j]['g'].area)
                    pp[('same ' if p['t'] == plots[j]['t'] else 'two districts ') + ('>60%' if f > .6 else '>30%' if f > .3 else '>10%' if f > .1 else 'less')] += 1
                    worst.append((round(f, 2), round(a), p['t'], plots[j]['t'], p['id'], plots[j]['id'], [round(v) for v in plots[j]['g'].centroid.coords[0]]))
    print('outlines in outlines', dict(pp)); worst.sort(reverse=True)
    for w in worst[:12]: print('  ', w)
    # boxes in somebody else's outline
    c = Counter(); bad = set()
    for k, b in enumerate(boxes):
        for j in tree.query(b['g'], predicate='intersects'):
            if j != b['own']:
                a = b['g'].intersection(plots[j]['g']).area
                if a > DEEP:
                    f = a / plots[j]['g'].area
                    c['>60%' if f > .6 else '>30%' if f > .3 else '>10%' if f > .1 else 'less'] += 1
                    bad.add(k)
    print('boxes in a neighbour: %d; share of the neighbour covered: %s; buildings to redo %d' % (len(bad), dict(c), len({boxes[k]['own'] for k in bad})))
    roofs, rc, badroof = 0, Counter(), []
    for t in TAGS:
        d = os.path.join(ROOT, 'buildings_' + t)
        for f in sorted(os.listdir(d)):
            if f.startswith('Shell_'):
                for l in open(os.path.join(d, f)):
                    a = l.split()
                    if a and a[0] == 'R':
                        sx, x, y, z, yw = map(float, a[2:7]); sz = float(a[9]); roofs += 1
                        g = rect(x, z, max(2, sx * 30 - 3.6), max(2, sz * 18 - 3.6), yw)   # (without its eaves)
                        hit = sorted(((g.intersection(plots[j]['g']).area, j) for j in tree.query(g, predicate='intersects')), reverse=True)
                        own_ = [j for ar, j in hit if plots[j]['t'] == t and plots[j]['wall'] == a[7]]
                        if hit[1:] and hit[1][0] > DEEP and own_:
                            if max(ar / plots[j]['g'].area for ar, j in hit if j != own_[0]) > .1:
                                badroof.append((own_[0], [x, y, z, sx, float(a[8]), sz, yw]))
                        for ar, j in hit[1:]:
                            if ar > DEEP:
                                f_ = ar / plots[j]['g'].area
                                rc['>60%' if f_ > .6 else '>30%' if f_ > .3 else '>10%' if f_ > .1 else 'less'] += 1
    print('%d pitched roofs, over a neighbour: %s' % (roofs, dict(rc)))
    print('%.0f s' % (time.time() - t0))
    by = defaultdict(list)
    for b in boxes:
        by[b['own']].append(b)
    jobs = []
    for i in sorted({boxes[k]['own'] for k in bad if boxes[k]['own'] is not None}):
        p, old = plots[i], by[i]
        reach = unary_union([b['g'] for b in old] + [p['g']])
        jobs.append((p, old, [plots[j]['g'] for j in tree.query(reach.buffer(2), predicate='intersects') if j != i]))
    fix, c2, share = [], Counter(), []
    with ProcessPoolExecutor(5) as ex:
        for f, c, s1 in ex.map(one, jobs, chunksize=40):
            fix.append(f); c2.update(c); share.append(s1)
    share.sort()
    print(dict(c2)); print('own ground covered: worst %.2f, 1 in 100 under %.2f, 1 in 20 under %.2f, half under %.2f' % (share[0], share[len(share) // 100], share[len(share) // 20], share[len(share) // 2]))
    json.dump(fix, open(os.path.join(OUT, 'fix.json'), 'w'))
    # roofs over a neighbour: one smaller roof on each box of the house instead (a bent house has crossing roofs)
    new_of = {(f['t'], f['id']): f['new'] for f in fix}
    lines = []
    for f in fix:
        lines.append('B ' + ';'.join('%.3f,%.3f,%.3f' % tuple(b[:3]) for b in f['old']) + '|' + ';'.join(','.join('%g' % v for v in n) for n in f['new']))
    n = 0
    for i, (x, y, z, sx, sy, sz, yw) in badroof:
        p = plots[i]
        bs = new_of.get((p['t'], p['id'])) or [[b['x'], b['y'], b['z'], b['sx'], b['sy'], b['sz'], b['yw']] for b in by[i]]
        slope, out = sy * 9 / (sz * 9), []
        for k, b in enumerate(sorted(bs, key=lambda q: -q[3] * q[5])):
            L, W, w = b[3] + 2.4, b[5] + 2.4, b[6]
            if min(L, W) < 7:
                continue
            if W > L:
                L, W, w = W, L, w + math.pi / 2
            h = min(sy * 9, slope * W / 2)
            out.append(','.join('%g' % round(v, 3) for v in (b[0], y - 0.08 * k + h / 2, b[2], L, h, W, w)))
        if out:
            lines.append('R %.3f,%.3f|' % (x, z) + ';'.join(out)); n += len(out)
    print('roofs redone: %d -> %d' % (len(badroof), n))
    # for Studio: StringValues of under 190,000 characters in one model file (tools/yangon/ShellFix.luau reads them)
    chunks, cur = [], ''
    for l in lines:
        if len(cur) + len(l) > 190000:
            chunks.append(cur); cur = ''
        cur += l + '\n'
    chunks.append(cur)
    x = ['<roblox version="4"><Item class="Folder" referent="R0"><Properties><string name="Name">ShellFix</string></Properties>']
    for k, c_ in enumerate(chunks):
        x.append('<Item class="StringValue" referent="S%d"><Properties><string name="Name">%d</string><string name="Value">%s</string></Properties></Item>' % (k, k + 1, c_))
    x.append('</Item></roblox>')
    dst = os.path.join(HERE, '..', '..', '..', 'imports', 'sync', 'shellfix_26dec.rbxmx')
    open(dst, 'w', encoding='utf-8', newline='\n').write(''.join(x))
    print('%d lines, %d chunks, %d bytes' % (len(lines), len(chunks), os.path.getsize(dst)))
    print('%.0f s' % (time.time() - t0))
