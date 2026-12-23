# wristmap.py <letters> : height by height above the wrist joint, how far the REAL stock hand sticks out of the forearm (body units, + = out), and its outline per height
import numpy as np, sys, json, trimesh, os; H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); import rig30
for l in sys.argv[1].split(','):
    G = rig30.stage(l); B = np.load(f'{H}/body_{l}.npz'); w = np.array(json.loads(str(B['J']))['Wrist']); q = rig30.hs(G) / 4.264 * 5.3; z, j = map(np.array, rig30.STOCK['Hand']); hv, hf = rig30.standin('RightHand')[:2]; h = np.array(hv) * z - j; m = trimesh.Trimesh(h, np.array(hf), process=False); h = trimesh.sample.sample_surface(m, 6000, seed=1)[0]
    X = np.c_[np.abs(w[0]) + h[:, 0] * q, w[1] + h[:, 1] * q, w[2] - h[:, 2] * q]; V = B['RightLowerArm_V'].copy(); s = np.sign(V[:, 0].mean()); V[:, 0] *= s; F = B['RightLowerArm_F']; F = F if s > 0 else F[:, ::-1]; y0 = V[:, 1].min(); print(l, 'forearm bottom %.3f below joint' % (w[1] - y0), 'hand top %.3f above' % (h[:, 1].max() * q), 'scale %.3f' % q)
    top = X[:, 1] > y0 + .004; X, h = X[top], h[top]; d = -trimesh.proximity.signed_distance(trimesh.Trimesh(V, F, process=True), X)
    for a in np.arange(-.06, .72, .06):
        k = (X[:, 1] - w[1] >= a) & (X[:, 1] - w[1] < a + .06)
        if k.sum() > 3: i = np.argmax(np.where(k, d, -9)); print('  y %+.2f worst %+.3f at x %+.2f z %+.2f  hand x %.2f..%.2f z %.2f..%.2f  share out %.0f%%' % (a, d[i], h[i, 0], -h[i, 2], h[k, 0].min(), h[k, 0].max(), (-h[k, 2]).min(), (-h[k, 2]).max(), 100 * (d[k] > .004).mean()))
