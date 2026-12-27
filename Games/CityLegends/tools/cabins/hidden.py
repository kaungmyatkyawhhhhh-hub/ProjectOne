"""What nobody can see, and what would flicker (both for build.py).
unseen(): triangles no head on a seat and nobody around the car can see, doors shut or open. They are left out of the file: nothing visible changes.
pairs():  two faces that look the same way, closer than 2.7 mm, and somebody can see the place. Far out on the map a mesh corner snaps to steps of 1/256 stud (1.3 mm of the car), so faces closer than that flicker there."""
import numpy as np
from geo import *
from peek import _cast
NEAR = .0027                                                                                 # 2 x 1.3 mm: each of the two faces may snap one step towards the other
DOOR = dict(DR='Door_R', DL='Door_L', DR2='Door_R2', DL2='Door_L2')
def door_of(name): return DOOR.get(name.split('__')[0], '') if '__' in name else name.split('.')[0] if name.startswith('Door_') else ''
def ball(R, up, n, mid=(0, 0, .1)): return [tuple(np.array([np.sin(z)*np.cos(h), np.sin(h), np.cos(z)*np.cos(h)])*R+mid) for h in np.radians(up) for z in np.radians(np.arange(0, 360, 360/n)+7)]
def heads(eye):
    """Where a head can be: four seats, leaning about, and between the seats."""
    e = np.asarray(eye, float); J = ((0, 0, 0), (-.12, .05, -.18), (.12, .03, -.06), (-.08, -.12, -.12), (0, .06, .12), (-.2, 0, 0), (.05, -.14, .05), (0, -.05, -.30)); K = ((0, 0, .94), (-.12, .04, .82), (.1, .02, .99), (-.2, -.04, .74), (0, -.14, .94))
    return [(s*(e[0]+x), e[1]+y, e[2]+z) for s in (-1, 1) for x, y, z in J+K]+[(0, e[1]+a, e[2]+b) for a, b in ((0, -.45), (.05, -.2), (0, .3), (-.1, .55), (.02, .9))]
def around(): return ball(5, (-10, 2, 12, 26, 45, 70), 18)+ball(2.2, (0, 14, 32, 55, 85), 18)+[(s*x, y, z) for s in (-1, 1) for x in (.98, 1.3) for y in (-.1, .25, .55, .95) for z in np.arange(-1.1, 1.5, .32)]
def body_left(car, info): return {k: car.P[k] for k in car.P if not k.startswith('src/') and k.split('__')[-1] not in info['old'] and k not in (info.get('cover') or [])}
def side_of(P): n = np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]); a = np.linalg.norm(n, axis=1); return n/np.maximum(a, 1e-12)[:, None], a/2
def spots(n): q = np.array([[(a+1/3)/n, (b+1/3)/n] for a in range(n) for b in range(n-a)]+[[(a+2/3)/n, (b+2/3)/n] for a in range(n) for b in range(n-a-1)]); return np.c_[q, 1-q.sum(1)]
def reach(V, p, n, T, tol=.0012):
    """Which of the points p (on faces that look towards n) at least one of the places V can see past the triangles T (one-sided, as in the game)."""
    t = Tree(T); two = np.zeros(len(T), bool); ok = np.zeros(len(p), bool)
    for v in np.asarray(V, float):
        i = np.where(~ok)[0]; i = i[((v-p[i])*n[i]).sum(1) > 1e-5]
        if len(i): d = p[i]-v; l = np.linalg.norm(d, axis=1); ok[i] = _cast(np.repeat(v[None], len(i), 0), d/l[:, None], 9., t.B, t.K, t.S, two, True)[0] > l-tol
    return ok
def unseen(P, part, eye, body, moves):
    door = np.array([door_of(x) for x in part]); n, ar = side_of(P); seen = moves.copy(); H = heads(eye)
    for D in ['']+sorted(set(door)-{''}):                                                    # the body with every door off; each door by itself (open: seen from all around)
        j = np.where(door == D)[0]; T = np.concatenate([P[j][~moves[j]]]+[v for k, v in body.items() if door_of(k) == D and 'Window' not in k]); q = T.reshape(-1, 3); m = (q.min(0)+q.max(0))/2
        V = H+around() if not D else ball(3, (-50, -25, -5, 15, 40, 70), 14, m)+ball(1.1, (-45, -15, 10, 35, 65), 12, m)+H
        for k, big in ((1, 0), (2, 0), (4, .02), (7, .05), (12, .15)):                       # first one spot a triangle, then ever more on those nobody has seen yet
            i = j[~seen[j] & (np.sqrt(ar[j]*2) > big)]; w = spots(k)
            if len(i): seen[i[reach(V, np.einsum('kj,njc->nkc', w, P[i]).reshape(-1, 3), np.repeat(n[i], len(w), 0), T).reshape(-1, len(w)).any(1)]] = True
    return ~seen
def close(P, part, piece, tag, body, eye, near=NEAR):
    """Every spot where two such faces lie too close and somebody can see it: rear triangle, front triangle, the place, metres apart, the front's direction; and the names, numbers and areas of all triangles (P first, then the car's own body)."""
    keys = list(body); T = np.concatenate([P]+[body[k] for k in keys]); no = np.concatenate([piece]+[np.full(len(body[k]), -1-i) for i, k in enumerate(keys)]); nm = np.concatenate([part.astype(object)]+[np.array([k]*len(body[k]), object) for k in keys]); door = np.array([door_of(x) for x in nm]); mine = np.arange(len(T)) < len(P); mine[:len(P)] &= tag != 'old'; rub = np.array(['JambCover' in x or x == 'Cover' for x in nm]); rub[:len(P)] |= (tag == 'seal') | (tag == 'band')
    n, ar = side_of(T); key = np.unique(np.round(T.reshape(-1, 3)/3e-4).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1, 3); w = spots(2); w = np.r_[w, [[.8, .1, .1], [.1, .8, .1], [.1, .1, .8]]]; t = Tree(T)
    O = np.einsum('kj,njc->nkc', w, T).reshape(-1, 3); N = np.repeat(n, len(w), 0); own = np.repeat(np.arange(len(T)), len(w)); d, h = t.hit(O+N*1e-5, N, near); i = np.where((h >= 0) & (h != own))[0]
    i = i[((n[h[i]]*N[i]).sum(1) > .98) & (mine[own[i]] | mine[h[i]]) & ~(rub[own[i]] & rub[h[i]])]; i = i[~(key[own[i]][:, :, None] == key[h[i]][:, None, :]).any((1, 2))]   # (neighbours that share a corner are one surface; black rubber and black backs on each other can't be seen to flicker)
    a, b = own[i], h[i]; p = O[i]+N[i]*(d[i][:, None]+2e-5); solid = np.array(['Window' not in x for x in nm]); see = np.zeros(len(i), bool)
    if len(i):
        see = reach(heads(eye)+around(), p, n[b], T[solid]); same = (door[a] == door[b]) & ~see
        for D in set(door[a[same]]): j = np.where(same & (door[a] == D))[0]; m = p[j].mean(0); see[j] = reach(ball(3, (-25, 15, 45), 12, m)+ball(1., (-25, 10, 40), 12, m), p[j], n[b[j]], T[solid & (door == D)])
    return a[see], b[see], p[see], d[i][see], n[b][see], nm, no, ar/len(w)
def spot_(p, w, r=.03):
    """The biggest single spot: (cm2, where). What lies within 3 cm counts together, whichever pieces it belongs to."""
    if not len(p): return 0., [0, 0, 0]
    from scipy.sparse.csgraph import connected_components; from scipy.spatial import cKDTree; t = cKDTree(p); g = connected_components(t.sparse_distance_matrix(t, r)+__import__('scipy.sparse').sparse.identity(len(p)), False)[1]; s = np.bincount(g, w); k = s.argmax(); return round(float(s[k]), 1), p[g == k].mean(0).round(3).tolist()
def pairs(P, part, piece, tag, body, eye, near=NEAR):
    """[(cm2 seen, mm apart, front part, front piece, rear part, rear piece, middle)], biggest first. A piece number < 0 is the car's own body."""
    a, b, p, d, _, nm, no, ar = close(P, part, piece, tag, body, eye, near); r = {}; pairs.spot = spot_(p, ar[a]*1e4)
    for x in range(len(a)): q = r.setdefault((int(no[a[x]]), int(no[b[x]])), [0., [], [], a[x], b[x]]); q[0] += ar[a[x]]*1e4; q[1].append(d[x]*1000); q[2].append(p[x])
    return sorted([(round(v[0], 1), round(float(np.median(v[1])), 2), nm[v[4]], y, nm[v[3]], x, np.mean(v[2], 0).round(3).tolist()) for (x, y), v in r.items()], key=lambda q: -q[0])
def settle(c, car, gap, moves, rounds=9, small=.05, most=.008):
    """Moves such faces apart by itself: a small loose piece (under 500 cm2) goes forward as a whole, of a big one only the corners behind the other face give way. The car's own body, dials, needles, moving parts and the glass of the living displays stay where they are."""
    from car import comps
    body = body_left(car, c.info); n = [len(l['p']) for l in c.L]; at = np.r_[0, np.cumsum(n)]; P = np.concatenate([l['p'] for l in c.L]).copy(); P0 = P.copy(); part = np.repeat(np.array([c.info.get('merge', {}).get(l['part'], l['part']) for l in c.L], object), n); tag = np.repeat(np.array([l['tag'] for l in c.L], object), n); piece = np.repeat(np.arange(len(n)), n)
    isl = np.zeros(len(P), int); k = 0
    for i, l in enumerate(c.L):
        if n[i]: q = comps(l['p']); isl[at[i]:at[i+1]] = q+k; k += q.max()+1
    area = np.bincount(isl, side_of(P)[1], k); fix = np.array([moves(x) or x.split('.')[-1] in ('Dials', 'Mirror_In', 'Cover') for x in part]); mid = P.mean(1)
    for q in c.screens: f = q['fr']; z = f.inv(mid*[q['m'], 1, 1]); fix |= (np.abs(z[:, 0]) < q['w']/2+.01) & (np.abs(z[:, 1]) < q['h']/2+.01) & (np.abs(z[:, 2]) < .003)
    stiff = np.zeros(k, bool); stiff[isl[fix]] = True; rub = tag == 'seal'
    first = None; ok = lambda x: x < len(P)
    for turn in range(rounds):
        a, b, p, d, nn, nm, no, ar = close(P, part, piece, tag, body, c.eye_(), gap-.0003); s = (ar[a]*1e4).sum()
        first = s if first is None else first
        if s < 1 or turn == rounds-1: break                                                  # (the last turn only measures)
        whole, corner = {}, {}
        for x in np.argsort(d):                                                              # the closest spots first; each piece or corner moves once a round
            need = nn[x]*(gap-d[x]); i, j = a[x], b[x]
            ri, rj = ok(i) and rub[i], ok(j) and rub[j]                                         # (i and j can be faces of the car's own body, which rub doesn't hold)
            cb = isl[j] if ok(j) and not stiff[isl[j]] else -1; ca = isl[i] if ok(i) and not stiff[isl[i]] and not ri and not (tag[i] == 'old' and cb >= 0) else -1          # (the old lining hides paint: what lies on it comes forward, the lining itself doesn't go back)
            if ri and not ok(j) or rj and not ok(i): continue                                   # (the rubber's distance to the body is made in build.seal)
            if rj: g = 'corner', j, need                                           # rubber bends round a frame: never as a whole piece
            elif ca == cb and ca >= 0: g = 'corner', i, -need
            elif cb >= 0 and not rj and area[cb] < small and (ca < 0 or area[cb] <= area[ca]): whole.setdefault(cb, need); continue
            elif ca >= 0 and area[ca] < small: whole.setdefault(ca, -need); continue
            elif ca >= 0: g = 'corner', i, -need
            elif cb >= 0: g = 'corner', j, need
            else: continue
            for v in P[g[1]]: corner.setdefault((piece[g[1]], *np.round(v/2e-4).astype(int)), g[2])
        for q, v in whole.items(): P[isl == q] += v
        if corner:
            K = np.round(P/2e-4).astype(int); hot = np.isin(piece, [q[0] for q in corner])
            for i in np.where(hot)[0]:
                for v in range(3): m = corner.get((piece[i], *K[i, v])); P[i, v] += 0 if m is None or np.linalg.norm(P[i, v]+m-P0[i, v]) > most else m
    for i, l in enumerate(c.L):
        l['p'] = P[at[i]:at[i+1]]
    print('  faces too close: %.0f cm2 before, %.0f after moving them apart (%d triangles, at most %.1f mm)' % (first, s, (np.abs(P-P0).max((1, 2)) > 1e-6).sum(), np.linalg.norm(P-P0, axis=2).max()*1000), flush=True)

def inside_out(L, small=.003):
    """Pieces whose faces look inwards, so that you see through them: [(cm2, part, tag, line of the design), ...], biggest first. A bore or a bowl that is meant to be seen from inside is listed too: judge it."""
    import numpy as np
    out = []
    for q in L:
        p = np.asarray(q['p'], float)
        if q['tag'] in ('old', 'roof', 'seal') or len(p) < 12 or np.ptp(p.reshape(-1, 3), 0).min() < small: continue
        n = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])/2; a = np.linalg.norm(n, axis=1); mid = p.mean(1); d = mid-(mid*a[:, None]).sum(0)/max(a.sum(), 1e-12); w = np.einsum('ij,ij->i', n, d)
        if w.sum() < -.6*np.abs(w).sum() and np.linalg.norm(n.sum(0)) < .5*a.sum(): out.append((round(a.sum()*1e4, 1), q['part'], q['tag'], q.get('src', '')))
    return sorted(out, key=lambda x: -x[0])
