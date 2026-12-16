"""Per-part body meshes. python parts.py  -> out/parts/<Part>_hi.obj (g = top stage, for the normal bake + topology)
and out/parts/D_<Part>_<g>.npy (signed distance per stage, for projecting the low mesh onto each stage)."""
import sys, os, numpy as np
sys.argv = ['gen.py', '1', 'out/x']
from gen import *
STAGES = [0, .2, .4, .6, .8, 1.0, 1.4]     # 1.4 = mass monster
os.makedirs('out/parts', exist_ok=True)
for g in STAGES:
    occs, names, label, H = fields(g)
    # ONE continuous body (owner 16 Dec: "the creases between joints look bad"): union of all parts, gaps at the joints
    # bridged, relief added everywhere, then each part = that surface cut to its own region plus a small hidden overlap.
    CHAINS = {'UpperTorso': ('UpperTorso', 'LowerTorso'), 'LowerTorso': ('UpperTorso', 'LowerTorso')}
    for sd in ('Right', 'Left'):
        for k in ('UpperArm', 'LowerArm', 'Hand'): CHAINS[sd + k] = (sd + 'UpperArm', sd + 'LowerArm', sd + 'Hand')
        for k in ('UpperLeg', 'LowerLeg', 'Foot'): CHAINS[sd + k] = ('LowerTorso', sd + 'UpperLeg', sd + 'LowerLeg', sd + 'Foot')
    cache = {}
    for i, n in enumerate(names):
        ch = CHAINS[n]
        if ch not in cache:   # one continuous surface per chain: joints along it have no crease; other limbs only overlap, never melt in
            u = np.zeros_like(occs[n]); idx = [names.index(c) for c in ch]
            for c in ch: u |= occs[c]
            m = ndimage.gaussian_filter(np.isin(label, idx).astype(np.float32), 1.0)
            cache[ch] = ndimage.gaussian_filter(sdf_of(ndimage.binary_closing(u, iterations=5)), 1.2) - H * m
        reg = ndimage.distance_transform_edt(label != i) * VOX
        # cut .12 studs past the joint; inside that overlap the surface tucks in (up to .025) so the neighbour covers it (no z-fighting bands)
        D = np.maximum(cache[ch] + .025 * np.clip(reg / .05, 0, 1), reg - .12)
        D = ndimage.gaussian_filter(D, .35).astype(np.float32)
        np.save(f'out/parts/D_{n}_{g}.npy', D.astype(np.float16))
        if True:   # every stage: the early ones get their own clean mesh (no cracks from squeezing the top-stage mesh)
            v, f, _, _ = measure.marching_cubes(D, 0, spacing=(VOX,) * 3); v += lo
            with open(f'out/parts/{n}_hi_{g}.obj', 'w') as o:
                o.write(''.join('v %.4f %.4f %.4f\n' % tuple(p) for p in v)); o.write(''.join('f %d %d %d\n' % (a + 1, c + 1, b + 1) for a, b, c in f))
    print('stage', g, flush=True)
np.save('out/parts/grid.npy', np.array([*lo, VOX, NX, NY, NZ]))
