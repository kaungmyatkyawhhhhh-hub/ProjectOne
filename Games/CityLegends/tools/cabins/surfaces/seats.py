"""Where a passenger's eyes are, per seat, measured in each car's own inside. -> src/shared/CabinSeats.lua   python seats.py [id ...]   (no id: all)
From a point between the seats a ray goes back to the rear seat: the eyes come 0.16 m in front of the headrest, under the roof by 0.1 m."""
import sys, os, re, json
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H+'/../../..')+'/'; sys.path[:0] = [R+'build/swarm31/cabins', R+'tools/cabins', R+'tools/cars']
import numpy as np, scene, geo as G
def rear(cid, say=False):
    s = scene.load(cid); eye = np.array(s['eye'], float); T = np.concatenate([l['P'] for l in s['L'] if l['src'] != 'live' and not l['glass'] and len(l['P'])]); tr = G.Tree(T); ex = abs(eye[0]); out = []
    def hit(o, d, far=30): t, h = tr.hit(np.array([o], float), np.array([d], float), far); return float(t[0]) if np.isfinite(t[0]) and h[0] >= 0 else None
    for x in (-ex*.95, ex*.95):
        best = None
        for dy in (-.15, -.45, -.8, -1.2):                                            # headrest first, then the seat's back
            o = [x, eye[1]+dy, eye[2]+1.3]; t = hit(o, [0, 0, 1]); up = None
            f = hit([x, eye[1]-.3, eye[2]+.9], [0, 0, 1])
            if t is None or not .5 < t < 4.6: continue
            z = o[2]+t-.5; down = hit([x, eye[1]-.3, z-.35], [0, -1, 0]); up = hit([x, eye[1]-.6, z], [0, 1, 0]); roof = eye[1]-.6+(up if up else 9)
            if down is None or down > 3.2 or not 1.6 < z-eye[2] < 4.3: continue
            cushion = eye[1]-.3-down; y = min(cushion+2.15, eye[1]+.15, roof-.32); 
            if roof-cushion > 2.05: best = [x, y, z, roof-cushion, z-eye[2]]; break
        out.append(best)
    return eye, out
if __name__ == '__main__':
    import io, contextlib
    t = open(R+'src/shared/Config.lua', encoding='utf8').read(); two = set(re.findall(r'(\w+) = true', t[t.index('TwoSeaters = {'):][:400])); cars = open(R+'src/shared/Cars.lua', encoding='utf8').read(); cls = {}
    for m in re.finditer(r'Id = "(\w+)"', cars): q = re.search(r'Class = "(\w+)"', cars[m.start():m.start()+900]); cls[m[1]] = q and q[1]
    ids = sys.argv[1:] or [c for c in scene.ALL]; rows = {}
    for c in ids:
        k = cls.get(c)
        try:
            with contextlib.redirect_stdout(io.StringIO()): eye, o = rear(c)
        except Exception as e: print(c, k, 'NOT MEASURED', repr(e)[:80]); continue
        rows[c] = dict(cls=k, two=c in two, eye=eye.round(2).tolist(), rear=[None if b is None else np.round(b, 2).tolist() for b in o]); print(c, k, 'two-seater' if c in two else '', eye.round(2), rows[c]['rear'])
    json.dump(rows, open(R+'build/swarm33/cabins/out/seats.json', 'w'), indent=0)
