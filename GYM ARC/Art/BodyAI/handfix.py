# (17 Dec, owner: "what happen to his hands? it looks messed up") on stages whose hands rest against the thighs (0.8, 1.4)
# fit_ai cut the hand off half-way (a .45-.5 blob); the game stretched it to hand size. Those stages get the hand of the
# nearest good stage, scaled by the forearm width and hung from their own wrist (top = old hand top, centred under the forearm).
import sys, os, shutil, numpy as np, trimesh
dst, src = sys.argv[1], sys.argv[2]
for side in ('Right', 'Left'):
    p = os.path.join(dst, side + 'Hand_hi.obj')
    if not os.path.exists(p + '.bak'): shutil.copy(p, p + '.bak')
    old = trimesh.load(p + '.bak', file_type='obj', process=False); hs = trimesh.load(os.path.join(src, side + 'Hand_hi.obj'), process=False)
    la_d = trimesh.load(os.path.join(dst, side + 'LowerArm_hi.obj'), process=False).vertices
    la_s = trimesh.load(os.path.join(src, side + 'LowerArm_hi.obj'), process=False).vertices
    import json
    sh = lambda d: json.load(open(os.path.join(d, 'joints.json')))['r15'][side + 'Shoulder'][1]
    k = sh(dst) / sh(src)   # hands follow body size, not muscle
    def bottom_c(V): b = V[V[:, 1] < V[:, 1].min() + .15]; return b.mean(0)
    V = hs.vertices * k
    top = old.bounds[1][1]; c = bottom_c(la_d)
    V = V + np.array([c[0] - V[:, 0].mean(), top - V[:, 1].max(), c[2] - V[:, 2].mean()])
    trimesh.Trimesh(V, hs.faces, process=False).export(p)
    print(side, 'k %.3f' % k, 'hand y %.2f..%.2f' % (V[:, 1].min(), V[:, 1].max()))
