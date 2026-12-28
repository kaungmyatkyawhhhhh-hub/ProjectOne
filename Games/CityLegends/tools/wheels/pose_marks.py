"""The wheel photo's camera from points that repeat round the wheel (steadier than photo_face.py's own refine on two-tone wheels).
    python tools/wheels/pose_marks.py marks.json
marks.json: {"shot": .., "out": .., "n": 5, "rim": "x,y x,y ..", "cap": [x,y], "dist": 10, "bowl": "r:depth,..",
             "marks": {"bolts": [[x,y] x n], ...}}   every list goes clockwise in the picture, one point per repeat, null = not seen
A mark's radius, angle and depth are unknown, the same for all n repeats. Then it calls photo_face's own drawing with that camera and
writes photo.jpg, photo_front.jpg, photo_front_plain.jpg, pose.json. Prints each mark's radius, angle, depth: use them for the bowl."""
import sys, os, json, math, cv2, numpy as np
from scipy.optimize import least_squares
HERE = os.path.dirname(os.path.abspath(__file__)); src = open(HERE + '/photo_face.py', encoding='utf8').read(); ns = {'__name__': 'x'}
exec(src[:src.rindex('main()')], ns); basis, project, hit = ns['basis'], ns['project'], ns['hit']
J = json.load(open(sys.argv[1], encoding='utf8')); n = J['n']; im = cv2.imread(J['shot'])
rim = np.array([[float(v) for v in p.split(',')] for p in J['rim'].split()]); cap = np.array([J['cap']], float)
(cx, cy), (w, h), _ = cv2.fitEllipse(rim.astype(np.float32)); M = list(J['marks'].items()); D0 = J.get('dist', 10)
def unpack(p): return basis(p[0], p[1]), p[2] * max(w, h) / 2, cx + p[3] * 20, cy + p[4] * 20, D0 * math.exp(p[5]), p[6]
def res(p, full=False):
    R, s, u, v, D, dc = unpack(p); yz = hit(rim, R, s, u, v, D); e = [(np.hypot(*yz.T) - 1) * 3]
    e.append((project(np.array([[-dc, 0, 0]]), R, s, u, v, D) - cap).ravel() / s * 3)
    for i, (k, L) in enumerate(M):
        r, a, d = p[7 + 3 * i:10 + 3 * i]
        for j, q in enumerate(L):
            if q is None: continue
            t = a - j * math.tau / n; e.append((project(np.array([[-d, r * math.cos(t), r * math.sin(t)]]), R, s, u, v, D) - [q]).ravel() / s * 2)
        e.append([(d - .08) * .02])
    e.append([p[5] * .02, (dc - .1) * .02]); return np.concatenate(e)
best = None
th0 = math.acos(min(.999, min(w, h) / max(w, h)))
for ph in np.arange(0, math.tau, math.pi / 4):
    p = [th0, ph, 1, 0, 0, 0, .1]
    for k, L in M:
        q = next(x for x in L if x); j = L.index(q); p += [math.hypot(q[0] - cx, (q[1] - cy)) / (max(w, h) / 2), math.atan2(cy - q[1], q[0] - cx) + j * math.tau / n, .08]
    f = least_squares(res, p, loss='soft_l1', f_scale=.02)
    if best is None or f.cost < best.cost: best = f
p = best.x; R, s, u, v, D, dc = unpack(p); print('cost %.5f turned %.1f deg dir %.0f distance %.1f cap depth %.3f | worst error %.4f' % (best.cost, math.degrees(p[0]), math.degrees(p[1]), D, dc, abs(res(p)).max()))
for i, (k, L) in enumerate(M):
    r, a, d = p[7 + 3 * i:10 + 3 * i]; print('  %-10s r %.3f angle %.1f depth %.3f' % (k, r, math.degrees(a), d))
# photo_face's own output with this camera: its first fit is replaced by ours
tail = src[src.index('def main():'):src.rindex('main()')]; a, b = tail.index('    def res(q):'), tail.index('    os.makedirs(a.out')
tail = tail[:a] + '    R, s, u0, v0, D, rec = CAM\n' + tail[b:]
ns['CAM'] = (R, s, u, v, D, -dc); exec(tail, ns)
sys.argv = ['x', J['shot'], J['out'], '--rim', J['rim'], '--cap', '%f,%f' % tuple(J['cap']), '--n', str(n)] + (['--bowl', J['bowl']] if J.get('bowl') else []); ns['main']()
