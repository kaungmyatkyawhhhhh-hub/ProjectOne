# (17 Dec, owner: "coach dex hands are messed up too") the AI forearms carry finger / fist flaps beside the hand (thin lobes
# at the wrist end). Each LowerArm hi is voxelised, opened (thin bits < ~2R go), the main piece kept, smoothed and re-meshed.
import sys, os, shutil, numpy as np, trimesh
from scipy import ndimage
from skimage import measure
D = sys.argv[1]; P = .02; R = float(os.environ.get('OPEN_R', .12))
for side in ('Right', 'Left'):
    p = os.path.join(D, side + 'LowerArm_hi.obj')
    if not os.path.exists(p + '.orig'): shutil.copy(p, p + '.orig')
    m = trimesh.load(p + '.orig', file_type='obj', process=False)
    lo = m.bounds[0] - .1; shape = np.ceil((m.bounds[1] + .1 - lo) / P).astype(int)
    g = np.stack(np.meshgrid(*[lo[i] + (np.arange(shape[i]) + .5) * P for i in range(3)], indexing='ij'), -1).reshape(-1, 3)
    inside = m.contains(g).reshape(shape)
    r = int(round(R / P)); ball = np.linalg.norm(np.mgrid[-r:r + 1, -r:r + 1, -r:r + 1], axis=0) <= r
    op = ndimage.binary_opening(inside, ball)
    lb, n = ndimage.label(op); keep = lb == (np.bincount(lb.ravel())[1:].argmax() + 1) if n else inside
    sd = ndimage.distance_transform_edt(~keep) - ndimage.distance_transform_edt(keep)
    sd = ndimage.gaussian_filter(sd.astype(float), 1.2)
    v, f, _, _ = measure.marching_cubes(sd, 0, spacing=(P, P, P)); v += lo + P / 2
    out = trimesh.Trimesh(v, f); out = max(out.split(only_watertight=False), key=lambda c: len(c.faces))
    out.export(p); print(side, 'vol %.3f -> %.3f' % (inside.sum() * P ** 3, keep.sum() * P ** 3), 'y %.2f..%.2f' % (out.bounds[0][1], out.bounds[1][1]))
