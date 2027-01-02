"""through.py: which small streets are worth driving THROUGH (bake_streets.py calls it): the client's search looks at the others only near you and near
the goal. From every place where a traffic lane can turn into a small street: the fastest ways (the client's own costs, turns too); every street on a
fastest way that leaves the big road there and comes back to one is kept. So no cut through the city is lost, only work."""
import heapq, math, pickle, sys
from concurrent.futures import ProcessPoolExecutor
ENTER, SLOW, TURN, ROUND = 8, 1.25, 3, 15  # as in client/RouteFinder
TURNS = [0 if k <= 6 else ROUND if k > 37 else TURN * (1 - math.cos(math.radians(k * 4))) for k in range(46)]
S = {}
def setup(arcs, outs): S["a"], S["o"] = arcs, outs
def one(sources):
    arcs, outs = S["a"], S["o"]; keep = set(); pops = 0
    for a in sources:
        best = {a: 0.}; frm = {}; into = set(); exits = set(); heap = [(0., a, False)]; done = set(); live = 0  # the third, and `into` = in the first small stretch after a
        while heap:
            g, d, inside = heapq.heappop(heap); live -= inside
            if d not in done:
                done.add(d); pops += 1; end, _, h1, _, small = arcs[d]
                if inside: into.add(d)
                for e in outs[end]:
                    if e in done: continue
                    _, h0, _, t, sm = arcs[e]; k = abs(h1 - h0); w = g + TURNS[90 - k if k > 45 else k] + t + (ENTER if sm and not small else 0)
                    if w < best.get(e, 1e9):
                        ins = sm and (inside or d == a); best[e] = w; frm[e] = d; live += ins; heapq.heappush(heap, (w, e, ins))
                        if inside and not sm: exits.add(e)
            if not live and d != a: break
        for e in exits:  # back on a big road, and nothing quicker came there
            # (turning round in a side street to go back where you came from: nobody needs that in the middle of a way)
            d = frm[e]; path = []; long = 0; turned = False; h = arcs[e][1]; u = h - arcs[a][2]; u = min(abs(u), 90 - abs(u))
            while d in into: path.append(d); long += arcs[d][3]; k = abs(arcs[d][2] - h); turned |= (90 - k if k > 45 else k) > 37; h = arcs[d][1]; d = frm[d]
            if not turned and not (u > 35 and long < 6): keep.update(path)
    return keep, pops
def through(arcs, outs, procs=4):
    """arcs[d] = (end, heading at start, heading at end, seconds with SLOW, small); outs[node] = [d]; d = piece * 2 + way"""
    src = [d for d, a in arcs.items() if not a[4] and any(arcs[e][4] for e in outs[a[0]])]
    lots = [src[i::64] for i in range(64)]; keep = set(); pops = 0
    with ProcessPoolExecutor(procs, initializer=setup, initargs=(arcs, outs)) as ex:
        for k, n in ex.map(one, lots): keep |= k; pops += n
    return keep, len(src), pops
if __name__ == "__main__":
    pickle.dump(through(*pickle.load(open(sys.argv[1], "rb"))), open(sys.argv[2], "wb"))
