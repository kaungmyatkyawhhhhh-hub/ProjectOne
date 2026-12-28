"""How deep a wheel's front lies at each radius, camera fixed (pose.json): the depth where all repeats look most alike.
    python tools/wheels/depth_scan.py marks.json"""
import sys, json, math, cv2, numpy as np
J = json.load(open(sys.argv[1], encoding='utf8')); P = json.load(open(J['out'] + '/pose.json')); n = J['n']
import os; HERE = os.path.dirname(os.path.abspath(__file__)); src = open(HERE + '/photo_face.py', encoding='utf8').read(); ns = {'__name__': 'x'}; exec(src[:src.rindex('main()')], ns)
ph = cv2.imread(J['out'] + '/photo.jpg'); g = cv2.cvtColor(ph, cv2.COLOR_BGR2LAB)[:, :, 0].astype(np.float32) / 255; g = cv2.GaussianBlur(g, (0, 0), 2)
g = np.arcsinh((g - cv2.GaussianBlur(g, (0, 0), 40)) * 10) / 3
R, D = np.array(P['R']), P['D']; s = 400 / 1.5; na = 120 * n; an = np.arange(na) / na * math.tau; ds = np.linspace(-.02, .24, 53)
for r0 in np.arange(.15, .97, .05):
    c = []
    for d in ds:
        e = 0
        for r in (r0 - .015, r0, r0 + .015):
            uv = ns['project'](np.stack([np.full(na, -d), r * np.cos(an), r * np.sin(an)], 1), R, s, 400, 400, D).astype(np.float32)
            v = cv2.remap(g, uv[None, :, 0], uv[None, :, 1], 1)[0].reshape(n, -1); e += np.abs(v - np.median(v, 0)).mean()
        c.append(e / 3)
    c = np.array(c); i = int(c.argmin()); print('r %.2f depth %.3f  cost %.3f (range %.3f) near-best %s' % (r0, ds[i], c[i], c.max(), ['%.3f' % x for x in (ds[c < c[i] * 1.06].min(), ds[c < c[i] * 1.06].max())]))
