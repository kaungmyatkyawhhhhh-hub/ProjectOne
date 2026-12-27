"""Builds a cabin.  python build.py <design, e.g. chaser> [--side left] [--fast] [--peek view,view] [--look view,view] [--export]
designs/<design>.py must have: ID = the car's id and build(car, side) -> Cabin with c.info (see designs/chaser.py and README.md).
Steps: put the shapes together, throw away what nobody can see, bake the shade, check, write scene.npz for look.py; --export writes imports/sync/cabins27/<id>_cabin.glb, the pictures and <id>.json."""
import sys, os, json, struct, importlib, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, HERE+'/designs']
from car import *; from kit import *
import hidden
SYNC = ROOT+'/imports/sync/cabins27/'; TEX = ROOT+'/imports/sync/cabin/'
# part kind -> (variant in Studio, name of our material pictures, metres per tile, metal)
KINDS = dict(Hard=('CL_CabinHard', 'hard', .2), Suede=('CL_CabinSuede', 'suede', .4), Leather=('CL_CabinLeather', 'leather', .3), Carpet=('CL_CabinCarpet', 'carpet', .2), Gloss=('CL_CabinCarbon', 'carbon', .128), Metal=('CL_CabinMetal', 'metal', .2), Piano=('CL_CabinPiano', 'piano', .2),
    Detail=('', None, 0), Dials=('', None, 0), Cover=('', None, 0), Mirror_In=('', None, 0), Wheel=('CL_CabinLeather', 'leather', .3), Pad=('CL_CabinHard', 'hard', .2), GearLever=('CL_CabinLeather', 'leather', .3), Pedal=('CL_CabinHard', 'hard', .2), Needle=('', None, 0))
FLICKER, SPOT, SIZE = 25, 5, 45000                                                           # cm2 of flicker that may stay in the whole car and in one spot (5 = a postage stamp, all within 3 cm counts together: what is left are places where two pieces cross, they must come close there), triangles of the whole file
def say(ok, text): print('CHECK', 'PASS' if ok else 'FAIL', text)
def kind(part): k = part.split('.')[-1]; return 'Pedal' if k.startswith('Pedal_') else 'Needle' if k.startswith('Needle_') else k
lit = lambda s: np.sqrt(np.clip(s, 0, 1)**(2/2.2)+.35**2)/np.sqrt(1+.35**2)
boxuv = lambda p, tile: (lambda k: np.stack([p[np.arange(len(p))[:, None], np.arange(3), np.where(k == 0, 2, 0)[:, None]], p[np.arange(len(p))[:, None], np.arange(3), np.where(k == 1, 2, 1)[:, None]]], -1)/tile)(abs(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])).argmax(1))

def cover(c, car):
    """The body's black backs copy the old cabin too: what copied a piece that goes away goes with it (one new part for all of them). info['room'] = two corners of the space that must be empty (and how far to the side, .70 if left out), for a car with a lower floor."""
    from scipy.spatial import cKDTree as KD
    old = [k for k in car.P if k in c.info['old'] or k.endswith('Part1Mtl')]; out = np.concatenate([car.P[k][~c.taken[k]] if k in c.taken else car.P[k] for k in old]); stay = np.concatenate([car.P[k][c.taken[k]] for k in old if k in c.taken]+[car.P[k] for k in car.P if 'Paint' in k or k.startswith('Body_Trim')]); a, b = KD(out.reshape(-1, 3)), KD(stay.reshape(-1, 3))
    for k in c.info['cover']:
        p = car.P[k]; da, db = (t.query(p.reshape(-1, 3))[0].reshape(-1, 3).max(1) for t in (a, b)); m = (da < .006) & (db > da*.8); lo, hi = p.min(1), p.max(1); box_ = (lo > A(*c.info.get('room', ((-.80, -.41, -1.02), 0))[0])).all(1) & (hi < A(*c.info.get('room', (0, (.80, .58, 1.12)))[1])).all(1) & ((np.abs(p[..., 0]).max(1) < (c.info['room'][2] if len(c.info.get('room', ())) > 2 else .70)) | ((hi[:, 1] < .30) & (hi[:, 2] < -.74) & (np.abs(p[..., 0]).max(1) < .752))); print('  backs in', k, len(p), 'cut', (m | box_ & (db > .004)).sum()); m |= box_ & (db > .004); m |= (hi[:, 1] > .21) & (hi[:, 2] > -1.10) & (hi[:, 2] < -.74) & (hi[:, 1] < .32) & (np.abs(p[..., 0]).max(1) < .80) & (lo[:, 1] > .10); c.raw('Cover', p[~m], (5, 5, 5), tag='old', n=car.N[k][~m])

def lift(ix, F, v0, off):
    """How far each corner of a skin moves so that it stands `off` in front of every face that meets there (ix = corner number, F = its face's direction). Where faces look away from each other (a thin flange) each side is lifted by itself."""
    v = v0*off
    for _ in range(80):
        need = off-(v[ix]*F).sum(1); k = np.argsort(need); worst = np.zeros(len(v), int); worst[ix[k]] = k; s = np.maximum(need[worst], 0)
        if s.max() < 1e-5: break
        v = v+F[worst]*s[:, None]
    bad = (np.linalg.norm(v, axis=1) > 2.6*off) | (s > 1e-4); return np.where(bad[ix][:, None], F*off, v[ix])
def past_glass(up, ix, q, own, B, fn, glass, off, most=.0105):
    """Where the skin would lie closer than `off` to a window pane, in front of it or behind, it laps over the pane like a real rubber."""
    w = np.array([[1/3, 1/3, 1/3], [.8, .1, .1], [.1, .8, .1], [.1, .1, .8], [.45, .45, .1], [.1, .45, .45], [.45, .1, .45]])
    for _ in range(3):
        g = np.einsum('nkj,njc->nkc', B, (q+up.reshape(-1, 3, 3))[own]); O = np.einsum('kj,njc->nkc', w, g).reshape(-1, 3); N = np.repeat(fn[own], len(w), 0); (df, hf), (db, hb) = glass.hit(O, N, off), glass.hit(O, -N, off); r = np.maximum(np.where(hf >= 0, df+off, 0), np.where(hb >= 0, off-db, 0)).reshape(-1, len(w)).max(1)
        if r.max() < 2e-4: break
        tri = np.zeros(len(q)); np.maximum.at(tri, own, r); c = np.repeat(tri, 3); d = unit(up); need = c/np.clip((d*np.repeat(fn, 3, 0)).sum(1), .5, 1); l = np.linalg.norm(up, axis=1); v = np.zeros((ix.max()+1)); np.maximum.at(v, ix, need); up = up+d*np.minimum(v[ix], np.maximum(most-l, 0))[:, None]
    return up
def strips(p, fn, ln, own, B, q, see, sight, outside, share=.08, most=.3):
    """One flat strip of a window frame is all rubber or keeps its paint: decided piece by piece it gets teeth, black and paint in turn. What the outside really sees (without glass, from 12 of the 72 places round the car) keeps its paint."""
    j = np.unique(own)
    if not len(j) or not see.any(): return see
    key = np.unique(np.round(p[j].reshape(-1, 3)/2e-4).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1, 3); e = np.sort(np.stack([key, np.roll(key, -1, 1)], 2).reshape(-1, 2), 1); f = np.repeat(np.arange(len(j)), 3); o = np.lexsort((e[:, 1], e[:, 0])); same = np.where((e[o[1:]] == e[o[:-1]]).all(1))[0]; a, b = f[o[same]], f[o[same+1]]; k = (fn[j][a]*fn[j][b]).sum(1) > .94
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    g = connected_components(coo_matrix((np.ones(k.sum()), (a[k], b[k])), (len(j), len(j))), False)[1]; at = np.full(len(p), -1); at[j] = g; at = at[own]; i = np.where(at >= 0)[0]
    i = i[np.isin(at[i], np.unique(at[i][see[i]]))]
    if not len(i): return see
    i = i[sight(i) | see[i]]; w = np.linalg.norm(np.cross(q[i, 1]-q[i, 0], q[i, 2]-q[i, 0]), axis=1); n = g.max()+1; part = np.bincount(at[i], w*see[i], n)/np.maximum(np.bincount(at[i], w, n), 1e-12); i, w = i[part[at[i]] >= share], w[part[at[i]] >= share]
    if not len(i): return see
    o = outside(i); out = np.bincount(at[i], w*o, n)/np.maximum(np.bincount(at[i], w, n), 1e-12); see = see.copy(); see[i] |= ~o & (out[at[i]] <= most); return see
def edges(c, skins, T0, G, eyes, ray, col):
    """Closes the skin's open edges down to the paint, but only where somebody looks in underneath."""
    from peek import _cast
    Q, who, face = [], [], []
    for k, (part, g, base, f) in enumerate(skins):
        key = np.unique(np.round(g.reshape(-1, 3)/2e-4).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1, 3); e = np.stack([key, np.roll(key, -1, 1)], 2).reshape(-1, 2); e.sort(1); _, inv, cnt = np.unique(e, axis=0, return_inverse=True, return_counts=True); i, j = np.where((cnt[inv.ravel()] == 1).reshape(-1, 3)); a, b, a0, b0 = g[i, j], g[i, (j+1) % 3], base[i, j], base[i, (j+1) % 3]
        t = np.concatenate([np.stack([a, a0, b0], 1), np.stack([a, b0, b], 1)]); out = np.tile(np.cross(b-a, f[i]), (2, 1)); w = (np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])*out).sum(1) < 0; t[w] = t[w][:, ::-1]; Q.append(t); who.append(np.full(len(t), k)); face.append(np.tile(f[i], (2, 1)))
    if not Q: return 0
    Q, who = np.concatenate(Q), np.concatenate(who); F = np.concatenate(face); R = np.concatenate([s[1] for s in skins]); X = np.concatenate([T0, R, Q, G]); two = np.zeros(len(X), bool); two[-len(G):] = True; t = Tree(X); two = two[t.i]; o = len(T0)+len(R); hit = np.zeros(len(Q), int); back = hit.copy()
    for e in eyes: h = _cast(np.repeat(e[None], len(ray), 0), ray, 3., t.B, t.K, t.S, two, True)[1]; w = np.where(h >= 0)[0]; h = t.i[h[w]]-o; m = (h >= 0) & (h < len(Q)); w, h = w[m], h[m]; m = (ray[w]*F[h]).sum(1) < 0; np.add.at(hit, h[m], 1); np.add.at(back, h[~m], 1)
    hit[back*2 >= hit] = 0                                                                   # looked at from behind the skin such an edge is a thin line in the air
    for k, s in enumerate(skins):
        i = (who == k) & (hit > 0)
        if not i.any(): continue
        hard = s[0].endswith('Hard'); c.raw(s[0], Q[i], col if hard else (255, 255, 255), 40, 'seal')
        if not hard: c.L[-1]['uv'][:] = c.sheet.sw('rubber')
    print('  rubber edges closed where one looks in underneath: %d triangles' % (hit > 0).sum()); return int((hit > 0).sum())
def seal(c, car, col=(17, 17, 19), off=GAP):
    """The car's painted window frames, pillar edges and flanges as the seats see them: each painted face that a head inside can see before the glass gets a black rubber skin 3.6 mm in front of it (one-sided).
    So does a painted flange that stands inside the car and is seen from outside through the glass. What the outside shows without glass in between stays paint."""
    from peek import _cast
    ps = lambda k: not k.startswith('src/') and k.split('__')[-1].startswith('Body_Paint'); keys = [k for k in car.P if ps(k)]; G = car.tris(lambda k: 'Window' in k and not k.startswith('src/')); O = [np.concatenate([l['p'] for l in c.L])]+[car.P[k] for k in car.P if not k.startswith('src/') and ('Trim' in k or 'JambCover' in k) and k not in c.info.get('cover', []) and k not in c.info['old']]
    if not len(G) or not keys: return 0
    glass = Tree(G)
    lo, hi = G.reshape(-1, 3).min(0)-A(.02, .75, .12), G.reshape(-1, 3).max(0)+A(.02, .06, .12); T = np.concatenate(O+[car.P[k] for k in keys]+[G]); two = np.zeros(len(T), bool); two[-len(G):] = True; t = Tree(T); two = two[t.i]; T0 = T[:-len(G)]; t0 = Tree(T0); none = np.zeros(len(T0), bool); far = np.array([.33, .33, .34]); W = np.array([[.34, .33, .33], [.8, .1, .1], [.1, .8, .1], [.1, .1, .8], [.45, .45, .1], [.1, .45, .45], [.45, .1, .45]]); e0 = A(*c.info['eye']); eyes = [A(s*(e0[0]+dx), e0[1]+dy, z) for s in (-1, 1) for dx, dy, z in ((0, 0, e0[2]), (-.10, .05, e0[2]-.16), (.10, .03, e0[2]-.05), (-.05, -.10, e0[2]-.10), (0, .04, e0[2]+.12), (-.02, -.04, min(e0[2]+.90, hi[2]-.55)), (-.05, .02, min(e0[2]+.98, hi[2]-.5)))]+[A(x, e0[1]+.02, e0[2]-.40) for x in (-.2, .2)]; n = 0
    ring = [A(np.sin(z)*np.cos(h), np.sin(h), np.cos(z)*np.cos(h))*5+A(0, 0, .1) for h in np.radians((4, 22, 50, 78)) for z in np.radians(np.arange(0, 360, 20))]
    def seen(q, nq, E_, need=1, through=False):                                              # which of the pieces q can be seen from at least `need` of the points E_: not through glass, or only what one sees through glass
        r = np.zeros(len(q), int); m = q.mean(1); w = W if len(E_) < 30 else W[[0, 4, 5]]; pts = np.einsum('kj,njc->nkc', w, q); E_ = np.asarray(E_)
        for o in range(0, len(E_), 12):                                                      # twelve points at a time in one go: thousands of tiny calls crawl on a busy PC
            e = E_[o:o+12]; i, j = np.where((r < need)[:, None] & (((e[None]-m[:, None])*nq[:, None]).sum(2) > 1e-4))
            if not len(i): continue
            O_ = np.repeat(e[j], len(w), 0); d = pts[i].reshape(-1, 3)-O_; L = np.linalg.norm(d, axis=1); d = d/L[:, None]; ok = _cast(O_, d, 9., t.B, t.K, t.S, two, True)[0] > L-.0012
            if through: x = np.where(~ok)[0]; y = np.zeros(len(ok), bool); y[x] = _cast(O_[x], d[x], 9., t0.B, t0.K, t0.S, none, True)[0] > L[x]-.0012; ok = y
            np.add.at(r, i, ok.reshape(-1, len(w)).any(1))
        return r >= need
    i = np.arange(60000)+.5; y = 1-2*i/60000; a = np.pi*(1+5**.5)*i; ray = np.c_[np.cos(a)*np.sqrt(1-y*y), y, np.sin(a)*np.sqrt(1-y*y)]; ray = ray[np.abs(y) < .85]; hit_, at_ = [], []      # a dense look round from every head too: thin slivers beside the trim fall between the few spots of seen()
    for e in eyes: _, h, uv = _cast(np.repeat(e[None], len(ray), 0), ray, 3., t.B, t.K, t.S, two, True); m = h >= 0; hit_.append(t.i[h[m]]); at_.append(np.c_[1-uv[m].sum(1), uv[m]])
    hit_, at_ = np.concatenate(hit_), np.concatenate(at_); skins = []; first = dict(zip(keys, sum(len(o) for o in O)+np.r_[0, np.cumsum([len(car.P[k]) for k in keys])][:-1]))
    def slivers(k, own, B):
        r = np.zeros(len(own), bool); m = (hit_ >= first[k]) & (hit_ < first[k]+len(car.P[k])); tri, b = hit_[m]-first[k], at_[m]; o = np.argsort(own, kind='stable'); lo_, hi_ = np.searchsorted(own[o], tri), np.searchsorted(own[o], tri, 'right')
        for x in np.where(hi_ > lo_)[0]:
            s_ = o[lo_[x]:hi_[x]]
            if len(s_) == 1: r[s_] = True
            elif not r[s_].all(): r[s_] |= (np.einsum('j,njk->nk', b[x], np.linalg.inv(B[s_])) > -1e-6).all(1)
        return r
    for k in keys:
        p = car.P[k]; fn = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); ln = np.linalg.norm(fn, axis=1); fn = fn/np.maximum(ln, 1e-12)[:, None]; j = np.where((p.max(1) > lo).all(1) & (p.min(1) < hi).all(1) & (ln > 1e-9))[0]
        own, B = j, np.repeat(np.eye(3)[None], len(j), 0)
        for _ in range(14):                                                                  # big faces in pieces of at most 7 cm: only what shows gets the skin
            q = np.einsum('nkj,njc->nkc', B, p[own]); l = np.linalg.norm(q-np.roll(q, -1, 1), axis=2); i = np.where(l.max(1) > .07)[0]
            if not len(i): break
            c0 = l[i].argmax(1); a_, b_, d_ = (B[i, (c0+x) % 3] for x in (0, 1, 2)); h = (a_+b_)/2; B = np.concatenate([np.delete(B, i, 0), np.stack([a_, h, d_], 1), np.stack([h, b_, d_], 1)]); own = np.concatenate([np.delete(own, i), own[i], own[i]])
        if not len(own): continue
        q = np.einsum('nkj,njc->nkc', B, p[own]); see = seen(q, fn[own], eyes) | slivers(k, own, B) | seen(q, fn[own], ring, 3, True); see[see] = ~seen(q[see], fn[own][see], ring, 4); see = strips(p, fn, ln, own, B, q, see, lambda i: seen(q[i], fn[own][i], ring+eyes) | seen(q[i], fn[own][i], ring, 1, True), lambda i: seen(q[i], fn[own][i], ring, 12)); own_, B_ = own[see], B[see]
        if not len(own_): continue
        full = np.bincount(own_, minlength=len(p)) == np.maximum(np.bincount(own, minlength=len(p)), 1); f = full[own_]; one = np.unique(own_[f]); own_ = np.concatenate([own_[~f], one]); B_ = np.concatenate([B_[~f], np.repeat(np.eye(3)[None], len(one), 0)])
        j = np.unique(own_); q = p[j]; _, ix = np.unique(np.round(q.reshape(-1, 3)/2e-4).astype(np.int64), axis=0, return_inverse=True); ix = ix.ravel(); vn = np.zeros((ix.max()+1, 3)); np.add.at(vn, ix, np.repeat(fn[j]*ln[j][:, None], 3, 0)); up = lift(ix, np.repeat(fn[j], 3, 0), unit(vn), off); full_ = np.zeros_like(p); full_[j] = q+past_glass(up, ix, q, np.searchsorted(j, own_), B_, fn[j], glass, off).reshape(-1, 3, 3); g = np.einsum('nkj,njc->nkc', B_, full_[own_])
        D = k.split('__')[0]+'.' if '__' in k else ''; D = {'DR.': 'Door_R.', 'DL.': 'Door_L.', 'DR2.': 'Door_R2.', 'DL2.': 'Door_L2.'}.get(D, D); hard = not D or any(l['part'] == D+'Hard' for l in c.L); c.raw(D+('Hard' if hard else 'Detail'), g, col if hard else (255, 255, 255), 40, 'seal'); n += len(g); skins.append((D+('Hard' if hard else 'Detail'), g, np.einsum('nkj,njc->nkc', B_, p[own_]), fn[own_]))
        if not hard: c.L[-1]['uv'][:] = c.sheet.sw('rubber')
    n += edges(c, skins, T0, G, eyes, ray, col)
    near = [A(s*np.sin(z)*np.cos(h), np.sin(h), -np.cos(z)*np.cos(h))*2.6+A(0, 0, -.2) for s in (-1, 1) for h in np.radians((6, 16, 28)) for z in np.radians((35, 55, 75, 95, 115, 135))]; dark = 0
    for l in c.L:                                                                            # trim that peeps out through a door gap is black there, not beige
        if l['tag'] in ('seal', 'band') or l['part'].split('.')[-1] not in ('Hard', 'Suede', 'Carpet'): continue
        q = l['p']; f = np.cross(q[:, 1]-q[:, 0], q[:, 2]-q[:, 0]); a = np.linalg.norm(f, axis=1); f = f/np.maximum(a, 1e-12)[:, None]; i = np.where((a > 1e-9) & (np.abs(q[..., 0]).max(1) > .5))[0]
        if len(i): i = i[seen(q[i], f[i], ring+near)]
        if len(i): i = i[~seen(q[i], f[i], eyes)]
        if len(i): l['c'] = np.array(l['c'], float); l['c'][i, :, :3] = np.array(col, float)*(1 if l['c'].max() > 1.01 else 1/255); dark += len(i)
    print('  trim made black where it shows through a door gap: %d triangles' % dark); return n
def wheel_before(car):
    """The middle of the car's old steering wheel (every piece of it), metres from the root: the living screens were measured from there."""
    q = [(c, z) for n, c, z in car.studio if n.startswith('SteeringWheel')]; return None if not q else (np.min([c-z/2 for c, z in q], 0)+np.max([c+z/2 for c, z in q], 0))/2
def living(c, car, hub):
    """The rows for client/CarScreens: displays, the inside mirror, and how far the new wheel stands from the old one (the door mirrors follow, tools/cabins/screens.py)."""
    r4 = lambda q: [round(float(x), 4) for x in q]; P = []
    for q in c.screens:
        m = A(q['m'], 1, 1); f = q['fr']; n, y = unit(f.z*m), f.y*m; up = unit(A(0, 1, 0)-n*n[1]); P.append(dict(id=q['id'], kind=q['kind'], look=q['look'], at=r4(f.o*m-hub), f=r4(n), w=round(q['w'], 4), h=round(q['h'], 4), roll=round(float(np.degrees(np.arctan2(np.cross(up, y)@n, up@y))), 2), x=q['x']))
    I = None
    if c.glass:
        g = c.glass; m = A(g['m'], 1, 1); o = np.asarray(g['o'])*[g['m'], 1]; a, b = o.min(0), o.max(0); s = LineString(np.r_[o, o[:1]]); t = ''
        for i in range(12): y = b[1]-(.5-.5*np.cos(pi*(i+.5)/12))*(b[1]-a[1]); xs = np.array([c_ for h in getattr(s.intersection(LineString([(a[0]-1, y), (b[0]+1, y)])), 'geoms', []) for c_ in h.coords])[:, 0]; t += '%02d%02d' % tuple(np.round((np.array([xs.min(), xs.max()])-a[0])/(b[0]-a[0])*99).astype(int))
        mid = (a+b)/2; I = dict(at=r4(g['fr']([mid[0]*g['m'], mid[1], 0])*m-hub), f=r4(unit(g['fr'].z*m)), w=round(float(b[0]-a[0]), 4), h=round(float(b[1]-a[1]), 4), push=.002, o=t)
    lamp = None
    if c.warn:                                                                               # a clear plate over the dial face, for client/OwnDials (tools/cabins/rhd_hooks.py hands it on)
        q = c.warn; m = A(q['m'], 1, 1); f = q['fr']; n, y = unit(f.z*m), f.y*m; up = unit(A(0, 1, 0)-n*n[1]); W, H = q['w']*1000, q['h']*1000
        lamp = dict(at=r4(f.o*m-hub), face=r4(n), roll=round(float(np.degrees(np.arctan2(np.cross(up, y)@n, up@y))), 2), w=round(q['w'], 4), h=round(q['h'], 4), gap=q['gap'], size=[round(W*2), round(H*2)], screen=True, lamps={k: [round(x/W*1000), round(v/H*1000), round(z/H*1000)] for k, (x, v, z) in q['at'].items()})
    elif c.info.get('needles'): print('CHECK no warning lamps: the car has its own needles but no c.lamps(...) in its design (tools/cabins/README.md)')
    old = c.info.get('old_wheel'); old = A(*old) if old is not None else wheel_before(car); return dict(panels=P, lamps=lamp, inside=I, looks=c.looks, hub=r4(hub), old_wheel=None if old is None else r4(old), eye=r4(A(*c.info['eye'])*A(c.side, 1, 1)-hub))

def assemble(c, car, fast=False):
    """Every part as one set of triangles, unseen ones out, shade in the corner colours."""
    for l in c.L: l['part'] = c.info.get('merge', {}).get(l['part'], l['part'])
    n = [len(l['p']) for l in c.L]; P = np.concatenate([l['p'] for l in c.L]); N = np.concatenate([l['n'] for l in c.L]); U = np.concatenate([l['uv'] for l in c.L]); C = np.concatenate([l['c'] for l in c.L]); part = np.repeat([l['part'] for l in c.L], n); tag = np.repeat([l['tag'] for l in c.L], n); piece = np.repeat(np.arange(len(n)), n)
    ar = np.linalg.norm(np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]), axis=1); ok = ar > 1e-10; P, N, U, C, part, tag, piece = [x[ok] for x in (P, N, U, C, part, tag, piece)]
    moves = np.array([kind(x) in ('Wheel', 'Pad', 'Pedal', 'GearLever', 'Needle') for x in part]); notc = part != 'Cover'; still = Tree(np.concatenate([P[~moves & notc], car.tris(lambda k: k.startswith('Body_Paint'))])); every = Tree(np.concatenate([P[notc], car.tris(lambda k: k.startswith('Body_Paint'))]))
    m = P.mean(1, keepdims=True); Q = P+(m-P)*.06; S = shade(Q.reshape(-1, 3), N.reshape(-1, 3), still, .30, 48 if fast else 96).reshape(-1, 3); fn = unit(np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]))
    w = np.array([[1, 1, 1], [4, 1, 1], [1, 4, 1], [1, 1, 4], [3, 3, .6], [.6, 3, 3], [3, .6, 3]], float); w /= w.sum(1, keepdims=True); R = np.einsum('kj,njc->nkc', w, P); open_ = shade(R.reshape(-1, 3), np.repeat(fn, 7, 0), every, .10, 24, 2e-4).reshape(-1, 7)
    gone = (open_.max(1) < .045) & ~moves & np.array([kind(x) != 'Cover' for x in part])
    if not fast: k = np.where(~gone)[0]; u = hidden.unseen(P[k], part[k], c.eye_(), hidden.body_left(car, c.info), moves[k]); gone[k[u]] = True; print('  nobody can ever see: %d more triangles left out' % u.sum())
    return dict(P=P, N=N, U=U, C=C, S=S, part=part, tag=tag, piece=piece, open=open_, gone=gone, tree=every)
def checks(c, car, M):
    """What must never happen: poking through the body, a covered window, two faces in one place."""
    out = {}; k = ~M['gone']; P = M['P'][k]; part = M['part'][k]; fn = unit(np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0])); mid = P.mean(1)
    # 1. every corner of a new face must be reachable by a straight line from at least one of 14 points inside the empty car, without crossing the body or the glass; if none sees it, it lies behind the body: it pokes out
    B = Tree(car.tris(lambda k: ('Paint' in k or 'Trim_' in k or 'Window' in k) and not k.startswith('src/'))); new = M['tag'][k] != 'old'; V = P[new].reshape(-1, 3); own1 = np.repeat(M['piece'][k][new], 3); best = np.full(len(V), 9.)
    for e in [A(x*q, y, z) for x, y, z in ((.36, .35, -.1), (.40, .05, -.65), (.40, -.20, -.70), (.45, .0, -.2), (.36, .35, .85), (.40, -.15, .55), (.12, .15, -.70)) for q in (-1, 1)]:
        j = np.where(best > 0)[0]; d = V[j]-e; l = np.maximum(np.linalg.norm(d, axis=1), 1e-6); t, _ = B.hit(np.repeat(e[None], len(j), 0), d/l[:, None], 9); best[j] = np.minimum(best[j], np.where(l-t > .0015, l-t, 0))
    out['poke'] = sorted([(int((best[own1 == i] > 0).sum()), c.L[i]['part'], 'piece %d' % i, 'up to %.3f' % best[own1 == i].max(), 'around', np.median(V[(own1 == i) & (best > 0)], 0).round(3).tolist(), 'size', np.ptp(V[(own1 == i) & (best > 0)], axis=0).round(2).tolist()) for i in np.unique(own1[best > 0])], key=lambda x: -x[0])
    # 2. windows: a line from the driver's eye to every bit of glass must be free of new things (belt, mirror and visor excepted by the design's list)
    W = car.tris(lambda k: k in ('SeeThrough_Window', 'DR__SeeThrough_Window', 'DL__SeeThrough_Window')); eye = A(*c.info['eye'])*A(c.side, 1, 1); wm = np.concatenate([np.einsum('j,njc->nc', q, W) for q in ([.33, .33, .34], [.6, .2, .2], [.2, .6, .2], [.2, .2, .6])]); d = wm-eye; L = np.linalg.norm(d, axis=1); T2 = Tree(P); Tb = car.tree(lambda k: 'Paint' in k and not k.startswith('src/')); t, h = T2.hit(np.repeat(eye[None], len(d), 0), d/L[:, None], 9); tb, _ = Tb.hit(np.repeat(eye[None], len(d), 0), d/L[:, None], 9); b = (t < L-.012) & (tb > L-.02) & (M['tag'][k][h] != 'band'); out['glass'] = '%d of %d sight lines to glass covered' % (b.sum(), len(d)); who = {}
    for i in np.where(b)[0]: q = M['piece'][k][h[i]]; who[c.L[q]['part']+' '+str(mid[h[i]].round(2).tolist())] = who.get(c.L[q]['part']+' '+str(mid[h[i]].round(2).tolist()), 0)+1
    out['glass_by'] = sorted(who.items(), key=lambda x: -x[1])[:12]
    # 3. two faces that look the same way, closer than 2.7 mm, and somebody can see the place: they flicker far out on the map
    src = lambda i: '' if i < 0 else ' '.join(x for x in (c.L[i].get('src', ''), c.L[i]['tag'], 'piece %d' % i) if x); f = hidden.pairs(P, part, M['piece'][k], M['tag'][k], hidden.body_left(car, c.info), c.eye_()); out['flicker_cm2'] = sum(q[0] for q in f); out['flicker_raw'] = f; out['spot'] = hidden.pairs.spot
    out['flicker_by'] = ['%.1f cm2, %.2f mm apart: %s (%s) over %s (%s) at %s' % (q[0], q[1], q[2], src(q[3]), q[4], src(q[5]), q[6]) for q in f]
    # 4. from the four seats, all round: the bare body or its black backs must not show
    sk = {'new': P}; sk['glass'] = W; sk['body'] = car.tris(lambda k: ('Paint' in k or 'JambCover' in k) and not k.startswith('src/') and not (k in c.info.get('cover', []))); nm = list(sk); T4 = Tree(np.concatenate([sk[k2] for k2 in nm])); edge = np.cumsum([len(sk[k2]) for k2 in nm]); cv = part == 'Cover'; g = np.radians(np.arange(-60, 45, 1.5)); w = np.radians(np.arange(0, 360, 1.5)); GX, WX = np.meshgrid(g, w); d = np.stack([np.cos(GX)*np.sin(WX), np.sin(GX), -np.cos(GX)*np.cos(WX)], -1).reshape(-1, 3); leak = {}
    for nme, e in dict(driver=eye, other=eye*A(-1, 1, 1), back=A(.36, .40, .86), back2=A(-.36, .40, .86)).items():
        t, h = T4.hit(np.repeat(e[None], len(d), 0), d, 9); q = (h >= edge[1]) | ((h >= 0) & (h < edge[0]) & cv[np.clip(h, 0, len(cv)-1)])
        for i in np.where(q)[0]: x = tuple(((e+d[i]*t[i])/.08).round().astype(int)); leak.setdefault((nme, x), []).append(e+d[i]*t[i])
    out['leak'] = sorted([(len(v), n2, np.mean(v, 0).round(3).tolist()) for (n2, _), v in leak.items()], key=lambda q: -q[0]); return out

def part_color(C): m = C.reshape(-1, 3); return np.clip(np.percentile(m, 99.5, axis=0), 1, 255).round()
def finish(c, M):
    """Per part: triangles, normals, uv, corner colours (shade x colour / part colour) and the part's colour."""
    R = {}
    for name in dict.fromkeys(M['part'][~M['gone']]):
        q = (M['part'] == name) & ~M['gone']; k = kind(name); s = lit(M['S'][q]); C = M['C'][q]
        if k in ('Mirror_In', 'Dials', 'Needle'): s = np.ones_like(s)
        if k == 'Cover': R[name] = dict(p=M['P'][q], n=M['N'][q], uv=M['U'][q], c=np.ones_like(C), color=A(5, 5, 5)); continue
        pc = part_color(C) if k not in ('Detail', 'Dials', 'Mirror_In', 'Needle') else A(255, 255, 255); R[name] = dict(p=M['P'][q], n=M['N'][q], uv=M['U'][q], c=np.clip(C/pc*s[..., None], 0, 1), color=pc)
    return R
def scene(c, car, R, path, pics):
    names = []; o = {}; import shutil
    def add(n, p, nn, uv, col, kd): names.append(n); o.update({n+'/p': p, n+'/n': nn, n+'/uv': uv, n+'/c': np.broadcast_to(np.asarray(col, float), p.shape).copy(), n+'/kind': kd})
    for k in car.P:
        if k.startswith('src/'): continue
        b = k.split('__')[-1]
        if b.startswith('Body_Paint'): add(k, car.P[k], car.N[k], car.UV[k], A(150, 30, 34)/255, 'flat|r=.3')
        elif b.startswith('Body_Trim'): add(k, car.P[k], car.N[k], car.UV[k], A(26, 26, 28)/255, 'flat|r=.5')
        elif 'JambCover' in b and k[0] == 'D': add(k, car.P[k], car.N[k], car.UV[k], A(200, 0, 200)/255, 'flat|r=.9')   # (the black backs that stay: pink here, so a bit that shows is noticed)
    f = lambda p: p.replace('\\', '/')
    for n, q in R.items():
        k = kind(n); v, tex, tile = KINDS[k]; col = q['c']*q['color']/255
        if tex: add(n, q['p'], q['n'], boxuv(q['p'], tile), col, 'var|c=%s_c.png|n=%s_n.png|r=%s_r.png' % ((f(TEX+tex),)*3)+('|m=.9' if tex == 'metal' else ''))
        elif k in ('Detail', 'Dials', 'Needle'): add(n, q['p'], q['n'], q['uv'], col, 'pic|c=%s|r=%s|mm=%s' % tuple(f(x) for x in pics)+('|e=.9' if k != 'Detail' else ''))
        elif k == 'Mirror_In': add(n, q['p'], q['n'], q['uv'], A(120, 132, 142)/255, 'flat|r=.05|m=1')
        elif k == 'Cover': add(n, q['p'], q['n'], q['uv'], A(200, 0, 200)/255, 'flat|r=.9')
        else: add(n, q['p'], q['n'], q['uv'], col, 'flat|r=.9')
    np.savez(path+'scene.npz', names=np.array(names), **o); V = dict(c.info.get('views', {})); json.dump(V, open(path+'views.json', 'w'))

GAME = dict(Wheel='SteeringWheel_t%d_Leather', Pad='SteeringWheel_t%d_Pad', Mirror_In='Body_Mirror', Cover='Body_JambCover')
def game_name(part, tilt):
    k = part.split('.')[-1]; return GAME[k] % tilt if k in ('Wheel', 'Pad') else GAME[k] if k in GAME else k if kind(k) in ('Pedal', 'Needle', 'GearLever') else 'Body_Cabin_'+k
def file_name(part): return 'Cabin_'+part.replace('.', '_') if '.' not in part and kind(part) not in ('Pedal', 'Needle', 'GearLever', 'Mirror_In', 'Cover') else part.replace('.', '_')
def write_glb(path, parts):
    """The import file: ten times the game's size, two marker cubes 100 units apart (CabinPlace27 finds the scale and the turn from them)."""
    PX = 30.; buf = bytearray(); views, accs, meshes, nodes, info = [], [], [], [], {}
    def put(data, ct, n, ty, target, **k):
        while len(buf) % 4: buf.append(0)
        views.append(dict(buffer=0, byteOffset=len(buf), byteLength=len(data), target=target)); buf.extend(data); accs.append(dict(bufferView=len(views)-1, componentType=ct, count=n, type=ty, **k)); return len(accs)-1
    def node(name, p, n, c, uv, scale):
        p = p.reshape(-1, 3)*scale; n = unit(n.reshape(-1, 3)); lo, hi = p.min(0), p.max(0); mid = (lo+hi)/2; rows = np.concatenate([np.round(p-mid, 5), np.round(n, 4), np.round(c.reshape(-1, 3)*255), np.round(uv.reshape(-1, 2), 6)], 1); u, inv = np.unique(rows, axis=0, return_inverse=True); inv = inv.ravel(); ty, ct = (np.uint16, 5123) if len(u) < 65535 else (np.uint32, 5125); v = u[:, :3].astype('<f4'); q = u[:, 9:].copy(); q[:, 1] = 1-q[:, 1]
        at = dict(POSITION=put(v.tobytes(), 5126, len(u), 'VEC3', 34962, min=v.min(0).tolist(), max=v.max(0).tolist()), NORMAL=put(u[:, 3:6].astype('<f4').tobytes(), 5126, len(u), 'VEC3', 34962), TEXCOORD_0=put(q.astype('<f4').tobytes(), 5126, len(u), 'VEC2', 34962), COLOR_0=put(np.concatenate([u[:, 6:9], np.full((len(u), 1), 255)], 1).astype(np.uint8).tobytes(), 5121, len(u), 'VEC4', 34962, normalized=True))
        meshes.append(dict(name=name, primitives=[dict(attributes=at, indices=put(inv.astype(ty).tobytes(), ct, len(inv), 'SCALAR', 34963), material=0)])); nodes.append(dict(name=name, mesh=len(meshes)-1, translation=mid.tolist())); info[name] = dict(triangles=len(inv)//3, corners=len(u), centre=(mid/scale).round(5).tolist(), size=((hi-lo)/scale).round(5).tolist())
    for name, q in parts: node(name, q['p'], q['n'], q['c'], q['uv'], PX)
    import trimesh
    for name, x0 in (('KitRef', 0), ('KitRefX', 100)): b = trimesh.creation.box(bounds=[[x0-.5, -30.5, -.5], [x0+.5, -29.5, .5]]); t = b.triangles; node(name, t, np.repeat(b.face_normals[:, None], 3, 1), np.full(t.shape, .35), np.zeros(t.shape[:2]+(2,)), 1.); del info[name]
    g = dict(asset=dict(version='2.0', generator='cabins27'), scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=meshes, materials=[dict(name='cabin', doubleSided=False, pbrMetallicRoughness=dict(baseColorFactor=[1, 1, 1, 1], metallicFactor=0, roughnessFactor=.8))], accessors=accs, bufferViews=views, buffers=[dict(byteLength=len(buf))]); js = json.dumps(g, separators=(',', ':')).encode(); js += b' '*(-len(js) % 4); buf += b'\0'*(-len(buf) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28+len(js)+len(buf))+struct.pack('<I4s', len(js), b'JSON')+js+struct.pack('<I4s', len(buf), b'BIN\0')+bytes(buf)); return info

if __name__ == '__main__':
    from numba import set_num_threads; set_num_threads(max(2, min(6, os.cpu_count()//3)))   # (the PC is shared)
    a = sys.argv[1:]; design = importlib.import_module(a[0]); cid = design.ID; t0 = time.time(); side = -1 if '--side' in a and a[a.index('--side')+1] == 'left' else 1; car = Car(cid); c = design.build(car, side); out = WORK+cid+'/'
    if c.info.get('cover'): cover(c, car)
    if c.info.get('seal', True) and '--fast' not in a: print('  rubber over painted frames: %d triangles' % seal(c, car))
    if '--fast' not in a: hidden.settle(c, car, GAP, lambda x: kind(x) in ('Wheel', 'Pad', 'Pedal', 'GearLever', 'Needle'))
    M = assemble(c, car, '--fast' in a); R = finish(c, M); pics = c.sheet.save(out+cid+'_cabin'); n = {k: len(v['p']) for k, v in R.items()}
    print('%d triangles in %d parts, %d unseen ones left out, picture %.0f%% used, %.0f s' % (sum(v for k, v in n.items() if k != 'Cover'), len([k for k in n if k != 'Cover']), M['gone'].sum(), c.sheet.used*100, time.time()-t0)); print('  '+', '.join('%s %d' % x for x in n.items()))
    by = {}
    for l, x in zip(np.bincount(M['piece'][~M['gone']], minlength=len(c.L)), c.L): by[x['tag'] or x['part']] = by.get(x['tag'] or x['part'], 0)+l
    if '--pieces' in a: print('  by piece:', ', '.join('%s %d' % x for x in sorted(by.items(), key=lambda x: -x[1])))
    scene(c, car, R, out, pics)
    if '--check' in a or '--export' in a:
        for x in hidden.inside_out(c.L): print('    looks inwards (right for vents, cups and hollows, wrong for anything solid): %s cm2 %s %s %s' % x)
        K = checks(c, car, M); print('CHECK pokes out:', sum(x[0] for x in K['poke'])); [print('   ', *x) for x in K['poke'][:25]]; print('CHECK', K['glass'], K['glass_by']); [print('   ', x) for x in K['flicker_by'][:40]]; one, at1 = K['spot']; say(K['flicker_cm2'] <= FLICKER and one <= SPOT, 'flicker: %.1f cm2 of faces closer than 2.7 mm that somebody can see, limit %d; biggest single spot %.1f cm2 at %s, limit %d' % (K['flicker_cm2'], FLICKER, one, at1, SPOT)); full = sum(n.values()); say(full <= SIZE, 'size: %d triangles with the Cover, limit %d' % (full, SIZE)); print('CHECK bare body seen from the seats:', sum(x[0] for x in K['leak'])); [print('   ', *x) for x in K['leak'][:30]]
    if '--peek' in a: import peek; peek.run(cid, a[a.index('--peek')+1].split(','), *(map(int, a[a.index('--size')+1].split('x')) if '--size' in a else (1100, 660)))
    if '--look' in a: import blender; blender.run(HERE+'/look.py', [out+'scene.npz', out+'new', a[a.index('--look')+1], *(a[a.index('--size')+1].split('x') if '--size' in a else ())])
    if '--export' in a:
        import subprocess
        if subprocess.run([sys.executable, HERE+'/../upload_check.py', *pics]).returncode: raise SystemExit('NOT EXPORTED: a picture says FAIL. Repair it first (python tools/upload_check.py --help)')
        os.makedirs(SYNC, exist_ok=True); tilt = c.info['tilt']; order = [k for k in R]; info = write_glb(SYNC+cid+'_cabin.glb', [(file_name(k), R[k]) for k in order]); c.sheet.save(SYNC+cid+'_cabin')
        ref = [(q, ctr.round(5).tolist(), z.round(5).tolist()) for q, ctr, z in car.studio if q in c.info['ref']]; hw = [info[file_name(k)] for k in order if kind(k) in ('Wheel', 'Pad')]; hub = ((np.min([A(*q['centre'])-A(*q['size'])/2 for q in hw], 0)+np.max([A(*q['centre'])+A(*q['size'])/2 for q in hw], 0))/2).round(5).tolist(); D = c.info.get('dial'); needles = []
        for n_, (x, y, L, rest, _) in c.info.get('needles', {}).items():                     # for CarSkin.OWN_NEEDLES: the needle's middle from the middle of the wheel's box
            q = D.inv(np.concatenate([l['p'] for l in c.L if l['part'] == 'Needle_'+n_]).reshape(-1, 3)*A(c.side, 1, 1))[:, 2]; at = (D([x, y, (q.min()+q.max())/2])*A(c.side, 1, 1)-A(*hub)).round(4).tolist(); unit_, scale_ = c.info['scales'][n_]; needles.append(dict(kind=n_, unit=unit_, at=at, face=(D.z*A(c.side, 1, 1)).round(4).tolist(), length=L, scale=scale_, rest=rest))
        json.dump(dict(id=cid, side='right' if side > 0 else 'left', ref=ref, old=c.info['old'], cover=c.info.get('cover', []), mirror=(A(*c.glass['fr'].o)*A(c.glass['m'], 1, 1)).round(5).tolist() if c.glass else [0, .5, -.4], needles=needles, living=living(c, car, A(*hub)), parts=[dict(file=file_name(k), name=game_name(k, tilt), place=k.split('.')[0] if '.' in k else '', kind=kind(k), color=R[k]['color'].astype(int).tolist(), variant=KINDS[kind(k)][0], **info[file_name(k)]) for k in order]), open(SYNC+cid+'.json', 'w'), indent=1); print('WROTE', SYNC+cid+'_cabin.glb'); import place; place.run()
