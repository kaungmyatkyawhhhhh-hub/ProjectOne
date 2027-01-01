"""Gives a car's existing inside real surfaces. No shape is changed: every triangle is sorted by its colour in the car's picture and by
its place, and goes to a part with one of the shared surfaces (library.py). What is drawn (wood, keys, vents, stitching) stays on the picture.
    python resurface.py <id> <out folder> [--export]   scene.npz + views.json for look.py; --export: imports/sync/cabins33/<id>_cabin.glb + .json"""
import sys, os, json, importlib
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H+'/../../..')+'/'; sys.path[:0] = [H, R+'tools/cars', R+'tools/cabins', R+'tools']
import numpy as np, before, squares
from PIL import Image
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
OUT = R+'imports/sync/cabins33/'; OLD = R+'imports/sync/cabin/'
# kind: MaterialVariant, files, tile in metres
KINDS = dict(Nappa=('CL_LuxNappa', OUT+'lux_nappa', .20), Holes=('CL_LuxHoles', OUT+'lux_holes', .12), Lining=('CL_LuxLining', OUT+'lux_lining', .20), Pile=('CL_LuxPile', OUT+'lux_pile', .16), Satin=('CL_LuxSatin', OUT+'lux_satin', .20), Twill=('CL_LuxTwill', OUT+'lux_twill', .128),
    Oak=('CL_LuxOak', OUT+'lux_oak', .24), DarkNappa=('CL_LuxNappa', OUT+'lux_nappa', .20), Piano=('CL_CabinPiano', OLD+'piano', .2), Hard=('CL_CabinHard', OLD+'hard', .2), Detail=('', None, 0), Seat=('', None, 0), Ambient=('', None, 0))

def triangles(car):
    L = [l for l in before.parts(car.ID) if l['name'] in car.PARTS]; p0 = np.concatenate([l['p'] for l in L]); f = R+'build/swarm31/cabins/lifts/'+car.ID+'.npz'
    if os.path.exists(f):                                                     # the few-millimetre lifts against flicker (FlickerLift31) are built in
        Z = np.load(f); a = np.array([str(x).split('|')[2] for x in Z['names']])[Z['layer']]; from scipy.spatial import cKDTree; n = 0
        for l in L:
            k = a == l['name']
            if k.any(): d, i = cKDTree(Z['at'][k]).query(l['p'].reshape(-1, 3)); q = (d < 1e-4).reshape(-1, 3); l['p'] = l['p']+np.where(q[..., None], Z['move'][k][i].reshape(-1, 3, 3), 0); n += q.sum()
        print('lifted corners', n)
    J = lambda k: np.concatenate([l[k] for l in L])
    if getattr(car, 'BYNAME', False):                                         # a car made of plain parts: the part says what it is
        p, n, uv = J('p'), J('n'), J('uv'); nm = np.concatenate([['%s|%d' % (l['name'], l['col'][0])]*len(l['p']) for l in L])
        for q, t in car.PATCH: m = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); m /= np.linalg.norm(m, axis=1, keepdims=True); p, n, uv, nm = np.concatenate([p, t]), np.concatenate([n, np.repeat(m[:, None], 3, 1)]), np.concatenate([uv, np.zeros((len(t), 3, 2))]), np.concatenate([nm, np.full(len(t), q)])
        return L, p, n, uv, nm
    p, n, uv = J('p'), J('n'), J('uv'); nm = np.concatenate([[l['name'] if l.get('pic') else 'plain']*len(l['p']) for l in L]); I, tp, tn, tc = squares.tears(p0, p, n); print('torn edges closed: %d triangles, widest %.1f mm' % (len(I), np.linalg.norm(p-p0, axis=2).max()/3*1000)); return L, np.concatenate([p, tp]), np.concatenate([n, tn]), np.concatenate([uv, np.take_along_axis(uv[I], tc[..., None], 1)]), np.concatenate([nm, nm[I]])
def texel(A, uv):
    h, w = A.shape[:2]; return A[np.clip(((1-uv[..., 1]) % 1*h).astype(int), 0, h-1), np.clip((uv[..., 0] % 1*w).astype(int), 0, w-1)].astype(int)
def sort(A, uv):
    """b(lack) d(eep black) g(rey) l(ight leather) or x = something is drawn there"""
    m = uv.mean(1); s = np.stack([texel(A, m)]+[texel(A, uv[:, i]*.9+m*.1) for i in range(3)], 1); c = s[:, 0]; y = c.mean(1); k = np.where(y < 60, np.where(y < 23, 'd', 'b'), np.where(np.ptp(c, 1) < 12, 'g', 'l')); k[np.ptp(s, 1).max(1) >= 14] = 'x'; return k
def flat(A, uv):
    c = texel(A, uv.mean(1)); y = c.mean(1); return np.where(y < 60, np.where(y < 23, 'd', 'b'), np.where(np.ptp(c, 1) < 12, 'g', 'l'))
def pieces(p, mask):
    """number of the connected piece (same kind, touching) per triangle"""
    i = np.where(mask)[0]; _, w = np.unique(np.round(p[i].reshape(-1, 3)/.004).astype(int), axis=0, return_inverse=True); w = w.reshape(-1, 3); g = coo_matrix((np.ones(2*len(i)), (np.r_[w[:, 0], w[:, 1]], np.r_[w[:, 1], w[:, 2]])), shape=(w.max()+1,)*2); out = np.full(len(p), -1); out[i] = connected_components(g, False)[1][w[:, 0]]; return out
def boxuv(p, tile):
    n = np.abs(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])).argmax(1); uv = np.zeros(p.shape[:2]+(2,))
    for k, (a, b) in enumerate(((2, 1), (0, 2), (0, 1))): uv[n == k] = p[n == k][..., [a, b]]/tile
    return uv
def ribbon(pts, out, w, lift):
    """a narrow strip along points (m), lying on the surface whose outward direction is out (one per point)"""
    pts = np.asarray(pts, float); out = np.asarray(out, float); out /= np.linalg.norm(out, axis=1, keepdims=True); t = np.gradient(pts, axis=0); t /= np.linalg.norm(t, axis=1, keepdims=True); s = np.cross(t, out); s /= np.linalg.norm(s, axis=1, keepdims=True); a, b = pts+s*w/2+out*lift, pts-s*w/2+out*lift; T = []; N = []
    for i in range(len(pts)-1):
        for q, r in (((a[i], b[i], b[i+1]), (out[i], out[i], out[i+1])), ((a[i], b[i+1], a[i+1]), (out[i], out[i+1], out[i+1]))):
            q = np.array(q)
            if np.cross(q[1]-q[0], q[2]-q[0])@out[i] < 0: q = q[::-1]; r = r[::-1]
            T.append(q); N.append(np.array(r))
    return np.array(T), np.array(N)

def build(cid, out, export=False):
    car = importlib.import_module('cars.'+cid); A = car.picture(); L, p, n, uv, name = triangles(car); R_ = {}
    if getattr(car, 'BYNAME', False): k, p, n, uv, kind, group = car.surfaces(p, n, uv, name)
    else:
        k = sort(A, uv); strip = car.swatches(uv); k[strip] = flat(A, uv[strip]); k, j = squares.spread(p, uv, k); print('triangles that joined their square:', j); q = car.plain(uv); k[q] = 'x'; p, n, uv, name, k = squares.cut(p, n, uv, name, k, abs(A.astype(int)-np.array(car.BEHIND)).max(2) < 9, car.wood(uv)); kind, group = car.surfaces(p, n, uv, name, k, lambda m: pieces(p, m)); W = ('Lining', 'Nappa'); g2, j = squares.thin(p, uv, k, group, lambda m: pieces(p, m), W, car.THIN, car.shell(p, name)); print('dark splinters closed:', j); kind = np.where(g2 != group, g2, kind); group = g2
        if hasattr(car, 'extra'): k, p, n, uv, kind, group = car.extra(k, p, n, uv, kind, group)
    import build as kit, geo
    # k 'T' = thin thread strips: they get shade but give none
    solid = np.concatenate([p[k != 'T']]+[l['p'] for l in before.parts(cid) if l['name'].startswith(('Body_Paint', 'Body_Trim'))])/3
    S = kit.shade((p/3+(p.mean(1, keepdims=True)-p)/3*.06).reshape(-1, 3), n.reshape(-1, 3), geo.Tree(solid), .30, 64).reshape(-1, 3); S = np.clip(.42+.66*S, 0, 1); S[group == 'Holes'] = .55+.45*S[group == 'Holes']                       # (few big triangles there: full shade makes spots)
    bi, bp = squares.backing(p, n, group, getattr(car, 'BACKED', ('Lining', 'Nappa', 'Holes', 'Pile')), .012); print('backing behind borders:', len(bi), 'triangles'); bi = np.array(bi, int); bi = bi.astype(int); p = np.concatenate([p, bp.reshape(-1, 3, 3)]); n, uv, S = (np.concatenate([x, x[bi]]) for x in (n, uv, S)); group, kind = (np.concatenate([x, x[bi]]) for x in (group, kind)); k = np.concatenate([k, np.full(len(bi), '-')])
    for g in dict.fromkeys(group):
        i = group == g; K = kind[i][0]; R_[g] = dict(kind=K, p=p[i]/3, n=n[i], uv=uv[i], c=np.repeat(S[i][..., None], 3, 2), color=np.array(car.COLOURS.get(g, car.COLOURS.get(K, (255, 255, 255))), float))
    for g, (q, m) in car.ambient(p[:len(p)-len(bi)]/3, n, k, kind).items(): R_[g] = dict(kind='Ambient', p=q, n=m, uv=np.zeros(q.shape[:2]+(2,)), c=np.ones_like(q), color=np.array(car.COLOURS['Ambient'], float))
    pics = [f.replace('\\', '/') for f in car.pictures(A, p, uv, group)]; os.makedirs(out, exist_ok=True); rows = []
    for g, q in R_.items():
        v, f, tile = KINDS[q['kind']]; d = dict(key=g, name=g, p=q['p']*3, n=q['n'], uv=q['uv'], col=q['c']*q['color']/255)
        if f: d['uv'] = boxuv(q['p'], tile); d['kind'] = 'tex|c=%s_c.png|n=%s_n.png|r=%s_r.png%s|two' % (f, f, f, '|m=1' if q['kind'] == 'Satin' else '')
        elif q['kind'] == 'Detail': d['kind'] = 'tex|c=%s|r=%s|mm=%s|n=%s|two' % tuple(pics[:4])
        elif q['kind'] == 'Seat': d['kind'] = 'tex|c=%s|r=%s|mm=%s|n=%s|two' % tuple(pics[4:8])                                # a second picture (GLS: backs, headrests, panel)
        else: d['kind'] = 'tex|c=%s|e=%s|two' % (glowpic(out, car.COLOURS['Ambient']), os.environ.get('GLOW', '0'))
        rows.append(d)
    for j, l in enumerate(before.parts(cid)):
        if l['name'] in car.PARTS: continue
        l['key'] = '%02d_%s' % (j, l['name']); l['kind'] = before.glasskind(l) if l['glass'] else ('tex|c=%s|r=%.2f|m=%.2f|two' % (before.png(l['pic'], out), l['r'], l['m']) if l.get('pic') else 'flat|r=%.2f|m=%.2f|two' % (l['r'], l['m'])); rows.append(l)
    before.write(rows, out+'/scene.npz'); print('%d triangles before, %d after, %d parts before, %d after' % (len(p), sum(len(q['p']) for q in R_.values()), len(car.PARTS), len(R_))); print(', '.join('%s %d' % (g, len(q['p'])) for g, q in R_.items()))
    if export:
        info = kit.write_glb(OUT+cid+'_cabin'+car.VERSION+'.glb', [(g, q) for g, q in R_.items()]); ref = []
        for l in open(R+'build/moves/parts_in_studio.txt').read().split('#'+cid+'\n')[1].split('\n#')[0].split('\n'):
            x = l.split('|')
            if len(x) == 3 and x[0] in car.REF: ref.append([x[0]]+[[round(float(t)/3, 5) for t in y.split()] for y in x[1:]])
        json.dump(dict(id=cid, two=True, ref=ref, old=car.PARTS, cover=[], mirror=[0, 99, 0], parts=[dict(file=g, name=car.NAMES.get(g, 'Body_Cabin_'+g), place='', kind=q['kind'], color=[int(x) for x in q['color']], variant=KINDS[q['kind']][0], **info[g]) for g, q in R_.items()]), open(OUT+cid+'.json' if not os.path.exists(OUT+cid+'_cabin.glb') or not car.VERSION else R+'build/swarm33/cabins/'+cid+car.VERSION+'.json', 'w'), indent=1); print('WROTE', OUT+cid+'_cabin'+car.VERSION+'.glb')
def glowpic(out, col): f = os.path.abspath(out+'/tex/glow.png'); os.makedirs(os.path.dirname(f), exist_ok=True); Image.new('RGB', (4, 4), tuple(col)).save(f); return f.replace('\\', '/')
if __name__ == '__main__': build(sys.argv[1], sys.argv[2], '--export' in sys.argv)
