# blender -b -P ao54.py -- <letters> : shade from real shape only, in the rest pose. self = the part's own hollows; chain = the part above it on the same limb; side = arm against chest, leg against leg
import bpy, sys, os, math, numpy as np
from mathutils import Vector; from mathutils.bvhtree import BVHTree
H = os.path.dirname(os.path.abspath(__file__)); N = 80; ga = math.pi * (3 - math.sqrt(5)); DIRS = [Vector((math.sqrt(1 - z * z) * math.cos(i * ga), math.sqrt(1 - z * z) * math.sin(i * ga), z)) for i in range(N) for z in [1 - 2 * (i + .5) / N]]
CH = dict(UpperTorso=['Head'], LowerTorso=['UpperTorso'], RightUpperArm=[], RightLowerArm=['RightUpperArm'], RightUpperLeg=['LowerTorso'], RightLowerLeg=['RightUpperLeg']); SD = dict(UpperTorso=['RightUpperArm', 'LeftUpperArm', 'RightLowerArm', 'LeftLowerArm'], RightUpperArm=['UpperTorso'], RightLowerArm=['UpperTorso', 'LowerTorso'], RightUpperLeg=['LeftUpperLeg'], RightLowerLeg=['LeftLowerLeg'], LowerTorso=[])
for l in sys.argv[sys.argv.index('--') + 1].split(','):
    B = dict(np.load(f'{H}/body_{l}.npz')); T = {n: BVHTree.FromPolygons([tuple(map(float, v)) for v in B[n + '_V']], [tuple(map(int, f)) for f in B[n + '_F']]) for n in {k.rsplit('_', 1)[0] for k in B if k not in ('J', 'YR')}}; o = {}
    for n in CH:
        K = np.round(np.c_[B[n + '_V'], B[n + '_N'] * .5], 2); _, first, inv = np.unique(K, axis=0, return_index=True, return_inverse=True); R = []
        for i in first:
            w = Vector(B[n + '_N'][i]); q = Vector(B[n + '_V'][i]) + w * .015; h = [0, 0, 0, 0]; t = tu = 0
            for d in DIRS:
                c = d.dot(w)
                if c < .06: continue
                u = c * min(1, max(.04, .30 + .70 * d.y)); t += c; tu += u
                r = T[n].ray_cast(q, d, .60); h[0] += c * (1 - r[3] / .60) if r[0] else 0; r = T[n].ray_cast(q, d, .80); h[3] += u * (1 - r[3] / .80) if r[0] else 0
                for k, S in ((1, CH[n]), (2, SD[n])):
                    m = max([(1 - r[3] / 1.2) for r in (T[s].ray_cast(q, d, 1.2) for s in S) if r[0]], default=0); h[k] += c * m
            R.append([x / t for x in h[:3]] + [h[3] / tu] if t else [0, 0, 0, 0])
        o[n] = np.array(R, np.float32)[inv.ravel()]
    X = np.load(f'{H}/exa_{l}.npz')
    for n in ('UpperTorso', 'UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'):
        RL = .55 if n == 'UpperTorso' else .75; va = X[n + '_A']; bt = BVHTree.FromPolygons([tuple(map(float, v)) for v in va], [tuple(map(int, f)) for f in X[n + '_F']]); R = []
        for i, w in zip(X[n + '_i'], X[n + '_N']):
            w = Vector(w); q = Vector(va[i]) + w * .02; h = [0, 0]; t = tu = 1e-6
            for d in DIRS:
                c = d.dot(w)
                if c < .06: continue
                u = c * min(1, max(.04, .30 + .70 * d.y)); t += c; tu += u; r = bt.ray_cast(q, d, RL)
                if r[0]: k = 1 - r[3] / RL; h[0] += c * k; h[1] += u * k
            R.append((h[0] / t, h[1] / tu))
        o['X_' + n] = np.array(R, np.float32); o['P_' + n] = X[n + '_P'].astype(np.float32); o['N_' + n] = X[n + '_N'].astype(np.float32)
    np.savez(f'{H}/ao_{l}.npz', **o); print('AO', l)
