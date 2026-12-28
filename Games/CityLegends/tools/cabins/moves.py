"""The hinges of the new insides: stalks, pedals, gear lever, hand brake and paddles move in the game (CarMoves).
  python moves.py            measures every finished inside (imports/sync/cabins27/<id>_cabin.glb), says what would touch, writes hinges.json
                             and the control rows of these cars in src/client/CarMovesData.lua (their wiper rows stay)
  python moves.py --check    the same, but writes nothing
place.py reads hinges.json (and measures a changed inside again), CabinPlace27.luau gives the pieces their attributes Move, MovePivot, MoveAxes.
Directions: right, up, back, in metres from the car's root. Pieces are found by their names: StalkTurn, StalkWipe, Pedal_Gas, Pedal_Brake,
Pedal_Clutch, GearLever, Handbrake, PaddleL, PaddleR (any word before them is fine)."""
import glob, hashlib, json, os, re, sys
import numpy as np
from scipy.spatial import cKDTree
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + '/../..')
SYNC = ROOT + '/imports/sync/cabins27/'; OUT = HERE + '/hinges.json'; DATA = ROOT + '/src/client/CarMovesData.lua'
WHAT = {'StalkTurn': 'StalkTurn', 'StalkWipe': 'StalkWipe', 'Pedal_Gas': 'PedalGas', 'Pedal_Brake': 'PedalBrake', 'Pedal_Clutch': 'PedalClutch',
        'GearLever': 'Lever', 'Handbrake': 'Handbrake', 'PaddleL': 'PaddleL', 'PaddleR': 'PaddleR'}
ORDER = ['PaddleL', 'PaddleR', 'StalkTurn', 'StalkWipe', 'PedalGas', 'PedalBrake', 'PedalClutch', 'Lever', 'Handbrake']
PEDAL = {'PedalGas': ('gas', 13), 'PedalBrake': ('brake', 9), 'PedalClutch': ('clutch', 15)}


def what_of(name):
    return next((w for k, w in WHAT.items() if name.endswith(k)), None)


def load(cid):
    """every part's triangles in metres, and the list in the json"""
    import trimesh
    j = json.load(open(SYNC + cid + '.json', encoding='utf-8')); s = trimesh.load(SYNC + cid + '_cabin.glb', process=False); tri = {}
    for node in s.graph.nodes_geometry:
        T, g = s.graph[node]; m = s.geometry[g]; tri[node] = trimesh.transform_points(m.vertices, T)[m.faces]
    k = []
    for q in j['parts']:
        if q['place'] == '' and q['file'] in tri: P = tri[q['file']].reshape(-1, 3); k.append(np.ptp(P, axis=0).max() / max(q['size']))
    k = float(np.median(k)); return j, {n: t / k for n, t in tri.items()}


def rot(axis, deg):
    a = np.asarray(axis, float); a = a / np.linalg.norm(a); t = np.radians(deg); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(t) * K + (1 - np.cos(t)) * K @ K


def U0(P):
    return np.unique(P.round(5), axis=0)


def mid(P):
    return (P.min(0) + P.max(0)) / 2


def hits(P, Q, T):
    """how many corners go through a face of T on their way from P to Q (T = the triangles nearby)"""
    lo, hi = np.minimum(P, Q).min(0) - .002, np.maximum(P, Q).max(0) + .002
    T = T[(T.min(1) <= hi).all(1) & (T.max(1) >= lo).all(1)]
    if not len(T): return 0
    n = 0; a = T[:, 0]; e1, e2 = T[:, 1] - a, T[:, 2] - a
    for p, q in zip(P, Q):
        d = q - p; h = np.cross(d, e2); det = (e1 * h).sum(1); ok = np.abs(det) > 1e-14; f = np.where(ok, 1 / np.where(ok, det, 1), 0)
        s = p - a; u = f * (s * h).sum(1); c = np.cross(s, e1); v = f * (c @ d); t = f * (e2 * c).sum(1)
        n += bool((ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > .02) & (t < 1)).any())
    return n


def measure(cid):
    j, tri = load(cid); parts = [(q, what_of(q['file'])) for q in j['parts'] if q['place'] == '' and q['file'] in tri]
    wheel = next(q for q in j['parts'] if q['name'].startswith('SteeringWheel')); wx = wheel['centre'][0]
    tilt = np.radians(float(re.search(r'_t(\d+(?:\.\d+)?)', wheel['name']).group(1))); s, c = float(np.sin(tilt)), float(np.cos(tilt))
    a, u = np.array([0, -s, -c]), np.array([0, c, -s])  # along the column to the front, and up on the wheel
    still = np.concatenate([tri[q['file']] for q, w in parts if not w and not q['name'].startswith('SteeringWheel') and q['kind'] != 'Needle'])
    hinge, rows, say = {}, {}, []
    for q, w in parts:
        if not w: continue
        P = tri[q['file']].reshape(-1, 3); side = np.sign(mid(P)[0] - wx); old = None
        if w.startswith('Stalk') or w.startswith('Paddle'):
            x = side * (P[:, 0] - wx); piv = mid(P[x <= x.min() + .008])
            if w == 'StalkTurn': rows[w] = dict(drv='stalk', axis=a, axis2=-side * u); poses = [rot(a, 6), rot(a, -6), rot(-side * u, -4)]; want = [(-side * u, 'right indicator'), (side * u, 'left indicator'), (a, 'high beam')]
            elif w == 'StalkWipe': rows[w] = dict(drv='wipestalk', axis=a * side, axis2=-u * side); poses = [rot(a * side, 5)]; want = [(-u, 'wiper on')]
            else: deg = -7 * side; rows[w] = dict(drv='paddle', axis=u, deg=int(deg)); poses = [rot(u, deg)]; want = [(-a, 'pulled')]
        elif w in PEDAL:
            piv = mid(P[P[:, 1] >= P[:, 1].max() - .01]); drv, deg = PEDAL[w]
            U = np.unique(P.round(5), axis=0)  # (pressed right down the lower edge may touch the carpet, as in a real car: an eighth of its corners)
            while deg > 4 and hits(U, (U - piv) @ rot((1, 0, 0), deg).T + piv, still) > len(U) / 8: deg -= 1
            if deg < PEDAL[w][1]: say.append('%s only %d degrees (floor or wall behind it)' % (w, deg))
            rows[w] = dict(drv=drv, deg=deg); poses = [rot((1, 0, 0), deg)]; want = [(np.array([0, 0, -1.]), 'pressed')]
        elif w == 'Lever':
            piv = mid(P[P[:, 1] <= P[:, 1].min() + .012]); piv[1] = P[:, 1].min() - .03; auto = j['id'] in ('nisun_gtr', 'nisun_gtr_nismo') or not any(x == 'PedalClutch' for _, x in parts)
            rows[w] = dict(drv='select' if auto else 'shift'); m = [(-.9, 0)] if auto else [(b, g) for b in (-1, 1) for g in (-1, 0, 1)]
            poses = [rot((1, 0, 0), -8 * b) @ rot((0, 0, 1), -6 * g) for b, g in m]; want = [(np.array([0, 0, -np.sign(b)]), 'gear %d %d' % (b, g)) for b, g in m]
        else:
            piv = mid(P[P[:, 2] >= P[:, 2].max() - .012]); rows[w] = dict(drv='park', deg=20); poses = [rot((1, 0, 0), 20)]; want = [(np.array([0, 1., 0]), 'pulled up')]
        hinge[q['file']] = [w, [round(float(t), 5) for t in piv]]
        U = np.unique(P.round(5), axis=0); far = U[np.argsort(-np.linalg.norm(U - piv, axis=1))[:max(8, len(U) // 12)]].mean(0) - piv
        # pieces of the fixed inside that lie on the far half of this one stay behind when it moves (a picture on a stalk, a cap on a knob)
        A_, B_, C_ = tri[q['file']].transpose(1, 0, 2); D = np.concatenate([A_ * x + B_ * y + C_ * (1 - x - y) for x in (0, .25, .5, .75, 1) for y in (0, .25, .5, .75, 1) if x + y <= 1])
        D = D[np.linalg.norm(D - piv, axis=1) > .55 * np.linalg.norm(U0(P) - piv, axis=1).max()]; near = cKDTree(D).query(still.mean(1), distance_upper_bound=.0045)[0] < .0045
        if near.sum() > 3 and w not in PEDAL:
            by = {}
            for q2, w2 in parts:
                if not w2 and not q2['name'].startswith('SteeringWheel') and q2['kind'] != 'Needle': n2 = int((cKDTree(D).query(tri[q2['file']].mean(1), distance_upper_bound=.0045)[0] < .0045).sum()); by.update({q2['file']: n2} if n2 else {})
            say.append('%s: %d faces of %s lie on it and would stay behind' % (w, near.sum(), ', '.join('%s %d' % x for x in by.items())))
        for R, (d, t) in zip(poses, want):
            go = (R @ far - far) @ d
            if go < .002: say.append('WRONG WAY: %s %s goes %.1f mm' % (w, t, go * 1000))
            # (near the hinge a grip slides in its boot, that is how it should be: only the far half counts)
            V = U[np.linalg.norm(U - piv, axis=1) > .5 * np.linalg.norm(U - piv, axis=1).max()]; n = hits(V, (V - piv) @ R.T + piv, still)
            if n > (len(V) / 8 if w in PEDAL else 3): say.append('%s %s: %d of %d corners go through something' % (w, t, n, len(V)))
    return dict(hinge=hinge, rows=rows, say=say, missing=[w for w in ORDER if w not in rows and not w.startswith('Paddle')])


def stamp(cid):
    return hashlib.md5(open(SYNC + cid + '_cabin.glb', 'rb').read() + open(SYNC + cid + '.json', 'rb').read() + open(__file__, 'rb').read()).hexdigest()


def save(path, text):
    t = path + '.%d.tmp' % os.getpid(); open(t, 'w', encoding='utf-8', newline='').write(text); os.replace(t, path)


def hinges(write=True):
    """{id: {hinge: {file: [what, place]}, rows, say, missing}}, measured again only where the shape changed"""
    had = json.load(open(OUT, encoding='utf-8')) if os.path.exists(OUT) else {}; new = {}
    for p in sorted(glob.glob(SYNC + '*_cabin.glb')):
        cid = os.path.basename(p)[:-len('_cabin.glb')]
        if not os.path.exists(SYNC + cid + '.json'): continue
        m = stamp(cid)
        if had.get(cid, {}).get('stamp') != m: had[cid] = json.loads(json.dumps(dict(measure(cid), stamp=m), default=lambda x: np.round(x, 4).tolist()))
        new[cid] = had[cid]
    if write: save(OUT, json.dumps(new, indent=1, sort_keys=True) + '\n')
    return new


def lua(v):
    if isinstance(v, str): return '"%s"' % v
    if isinstance(v, list): return '{ %s }' % ', '.join('%g' % (x + 0.) for x in v)
    return '%g' % v


def table(all_, write=True):
    """the rows in CarMovesData.lua: the controls of these cars, everything else in the car's block stays"""
    s = open(DATA, encoding='utf-8', newline='').read(); nl = '\r\n' if '\r\n' in s else '\n'; was = s
    for cid, d in all_.items():
        if cid == 'nisun_gtr_nismo': continue      # (a trim on the R35's body: it uses the rows of nisun_gtr)
        k = s.find('\t%s = {%s' % (cid, nl))
        if k < 0: print('NOT YET', cid, 'has no block in CarMovesData.lua (a car not in the game yet)'); continue
        e = s.index(nl + '\t},', k); head, body = s[k:s.index(nl, k)], s[s.index(nl, k):e].split(nl)[1:]
        keep = [l for l in body if not re.match(r'\t\t(%s) = ' % '|'.join(ORDER), l)]
        rows = ['\t\t%s = { %s },' % (w, ', '.join('%s = %s' % (a, lua(d['rows'][w][a])) for a in ('drv', 'axis', 'axis2', 'deg') if a in d['rows'][w])) for w in ORDER if w in d['rows']]
        s = s[:k] + nl.join([head] + keep + rows) + s[e:]
    if write and s != was: save(DATA, s)
    return s != was


if __name__ == '__main__':
    w = '--check' not in sys.argv; h = hinges(w)
    for cid, d in h.items():
        print('%-16s %d moving pieces%s' % (cid, len(d['rows']), ', NOT as a piece of its own: ' + ', '.join(d['missing']) if d['missing'] else ''))
        for l in d['say']: print('    ' + l)
    print('CarMovesData.lua', ('changed' if w else 'would change') if table(h, w) else 'is up to date')
