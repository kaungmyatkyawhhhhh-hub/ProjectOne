# poke.py : does the stock hand show through the forearm? Measured with the REAL stock hand (stock_Hand.npz, LOD 0), 5000 points on its skin, from .05 above the joint up (below that the hand comes out of the sleeve of skin on purpose). FAIL above .010
import numpy as np, sys, json, trimesh, os; H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); import rig30
z = np.load(f'{H}/stock_Hand.npz'); h = trimesh.sample.sample_surface(trimesh.Trimesh(z['V'] * (.7508, .9878, .7687) - (-.055, .1289, 0), z['F'], process=False), 5000, seed=1)[0] * [1, 1, -1]; bad = 0
for l in (sys.argv[1].split(',') if len(sys.argv) > 1 else 'hy'):
    G = rig30.stage(l); B = np.load(f"{os.environ.get('DIR', H)}/body_{l}.npz"); w = np.array(json.loads(str(B['J']))['Wrist']); w[0] = abs(w[0]); X = h * rig30.hs(G) / 4.264 * 5.3 + w; X = X[X[:, 1] > w[1] + .05]; V, F = B['RightLowerArm_V'].copy(), B['RightLowerArm_F']; s = np.sign(V[:, 0].mean()); V[:, 0] *= s; m = trimesh.Trimesh(V, F, process=True); m = m if m.volume > 0 else trimesh.Trimesh(V, F[:, ::-1], process=True)
    d = -trimesh.proximity.signed_distance(m, X); bad += d.max() >= .010; print('wrist', l, 'worst %.3f' % d.max(), f'out {100 * (d > .002).mean():.1f}%', 'PASS' if d.max() < .010 else 'FAIL')
sys.exit(bad > 0)
