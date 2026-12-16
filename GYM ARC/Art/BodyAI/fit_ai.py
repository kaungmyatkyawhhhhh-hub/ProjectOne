"""Owner 16 Dec: AI image -> 3D bodies (Hunyuan3D, C:/Users/kaung/ai3d) cut into R15 parts.
usage: python fit_ai.py IN.glb OUTDIR K   (K = height factor vs stock body, feet->neck 4.0 studs)
Writes OUTDIR/<Part>_hi.obj (studs, Roblox axes: Y up, -Z front, character right = +X) + joints.json.
Same joint method as BodyR15v2: one surface, each part cut .12 past the joint, tucked in .025 inside the overlap."""
import sys, os, json, numpy as np, trimesh
from scipy import ndimage
from skimage import measure
src, out, K = sys.argv[1], sys.argv[2], float(sys.argv[3]); os.makedirs(out, exist_ok=True)
m = trimesh.load(src, force='mesh'); V = m.vertices.copy()
V[:, 0] *= -1; V[:, 2] *= -1   # glTF front +Z -> Roblox front -Z (180 deg about Y): +X = character right
def width(V, y, h=.004):
    s = V[np.abs(V[:, 1] - y) < h]; return (s[:, 0].max() - s[:, 0].min()) if len(s) else 0
ys = np.linspace(V[:, 1].max() - .01, V[:, 1].min(), 800)
hw = width(V, V[:, 1].max() - .05)
neck = next(y for y in ys if width(V, y) > 1.5 * hw)           # first slice (from the top) wider than the head: traps
s = 4.0 * K / (neck - V[:, 1].min())
V = (V - [0, V[:, 1].min(), 0]) * s; neck = (neck - m.vertices[:, 1].min()) * s
V[:, 0] -= (V[:, 0].max() + V[:, 0].min()) / 2; V[:, 2] -= (V[:, 2].max() + V[:, 2].min()) / 2
m = trimesh.Trimesh(V, m.faces, process=False); m.export(os.path.join(out, '_src.ply'))   # bake source: the full-detail AI mesh
P = .02
vox = trimesh.voxel.creation.voxelize(m, P).fill()
occ = vox.matrix.copy(); org = vox.transform[:3, 3]
occ = ndimage.binary_closing(np.pad(occ, 4), iterations=2); org = org - 4 * P
occ = ndimage.binary_fill_holes(occ)
D = (ndimage.distance_transform_edt(~occ) - ndimage.distance_transform_edt(occ)) * P
nx, ny, nz = occ.shape
X, Y, Z = np.meshgrid(org[0] + np.arange(nx) * P, org[1] + np.arange(ny) * P, org[2] + np.arange(nz) * P, indexing='ij')
# landmarks from occupancy slices
def segs(row):
    xs = np.where(row)[0]
    if not len(xs): return []
    sp = np.split(xs, np.where(np.diff(xs) > 1)[0] + 1); return [(org[0] + a[0] * P, org[0] + a[-1] * P) for a in sp if len(a) > 2]
prof = {}
for j in range(ny):
    prof[j] = segs(occ[:, j, :].any(1))
yv = org[1] + np.arange(ny) * P
center_empty = [j for j in range(ny) if not occ[np.abs(org[0] + np.arange(nx) * P) < .04, j, :].any() and yv[j] < neck * .6]
crotch = yv[max(center_empty)]
three = [j for j in range(ny) if len(prof[j]) >= 3 and crotch < yv[j] < neck]
armpit = yv[max(three)]
jg = [j for j in three if yv[j] > armpit - .3]
gapR = np.median([prof[j][-2][1] + (prof[j][-1][0] - prof[j][-2][1]) / 2 for j in jg])   # +X side = character right
gapL = np.median([prof[j][0][1] + (prof[j][1][0] - prof[j][0][1]) / 2 for j in jg])
def arm_comp(m):   # the connected piece hanging from the shoulder (not feet/thighs that also reach past the gap)
    lb, _ = ndimage.label(m); idx = np.argwhere(m); top = idx[idx[:, 1].argmax()]; return lb == lb[tuple(top)]
armR = arm_comp(occ & (X > gapR) & (Y > crotch * .3)); armL = arm_comp(occ & (X < gapL) & (Y > crotch * .3))
armRz = ndimage.distance_transform_edt(~armR) * P < .15; armLz = ndimage.distance_transform_edt(~armL) * P < .15
def arm_marks(a):
    jj = np.where(a.any((0, 2)))[0]; bot, top = yv[jj.min()], yv[jj.max()]; L = top - bot
    w = {j: a[:, j, :].any(1).sum() for j in jj}
    cand = [j for j in jj if bot + .10 * L < yv[j] < bot + .35 * L]
    wrist = yv[min(cand, key=lambda j: w[j])]; elbow = wrist + .5 * (top - wrist)
    return top, elbow, wrist
aR = arm_marks(armR); aL = arm_marks(armL)
# legs: ankle = top of the foot block (where depth drops), knee = halfway crotch..ankle (Roblox upper/lower leg ~ equal)
dep = {j: (lambda zz: (zz.max() - zz.min()) if len(zz) else 0)(np.where(occ[X[:, 0, 0] > 0][:, j, :].any(0))[0]) for j in range(ny) if yv[j] < crotch}
dmax = max(dep.values()); ankle = yv[max(j for j in dep if yv[j] < .35 * crotch and dep[j] > .75 * dmax)] + P
knee = ankle + .5 * (crotch - ankle)
waist = crotch + .22 * (neck - crotch)
# region labels over all space
lab = np.full(occ.shape, -1, np.int8)
names = ['UpperTorso', 'LowerTorso', 'RightUpperArm', 'RightLowerArm', 'RightHand', 'LeftUpperArm', 'LeftLowerArm', 'LeftHand',
         'RightUpperLeg', 'RightLowerLeg', 'RightFoot', 'LeftUpperLeg', 'LeftLowerLeg', 'LeftFoot']
N = {n: i for i, n in enumerate(names)}
body = Y < neck + .05
lab[body & (Y >= waist)] = N['UpperTorso']; lab[body & (Y < waist)] = N['LowerTorso']
for side, gx, (top, el, wr), sgn in (('Right', gapR, aR, 1), ('Left', gapL, aL, -1)):
    leg = (Y < crotch) & (sgn * X > 0)
    lab[leg & (Y >= knee)] = N[side + 'UpperLeg']; lab[leg & (Y < knee) & (Y >= ankle)] = N[side + 'LowerLeg']; lab[leg & (Y < ankle)] = N[side + 'Foot']
    arm = (sgn * X > sgn * gx) & (armRz if side == 'Right' else armLz)
    a_occ = arm & body
    lab[a_occ & (Y >= el)] = N[side + 'UpperArm']; lab[a_occ & (Y < el) & (Y >= wr)] = N[side + 'LowerArm']; lab[a_occ & (Y < wr)] = N[side + 'Hand']
# arms beat legs where they overlap in x (hands hang beside the thighs): use the occupied arm component
for side, a in (('Right', armR), ('Left', armL)):
    pass
# R15 joint points (Roblox frame: feet y=0, front -Z, right +X), same keys as BodyR15Data
def cx_at(m, y):
    j = int(round((y - org[1]) / P)); xs = np.where(m[:, max(j, 0), :].any(1))[0]
    return float(org[0] + xs.mean() * P) if len(xs) else 0.0
R15 = {'Neck': [0, neck - .2, 0], 'Waist': [0, waist, 0]}
for side, a, (top, el, wr) in (('Right', armR, aR), ('Left', armL, aL)):
    R15[side + 'Shoulder'] = [cx_at(a, top - .4), top - .4, 0]
    R15[side + 'Elbow'] = [cx_at(a, el), el, 0]; R15[side + 'Wrist'] = [cx_at(a, wr), wr, 0]
    lg = occ & ((X > 0) if side == 'Right' else (X < 0)) & (Y < crotch)
    hx = cx_at(lg & ~(armRz if side == "Right" else armLz), crotch - .1)   # (hands hanging below the crotch skewed it)
    R15[side + 'Hip'] = [hx, crotch, 0]; R15[side + 'Knee'] = [cx_at(lg, knee), knee, 0]; R15[side + 'Ankle'] = [cx_at(lg, ankle), .2 * K, 0]
J = {'r15': R15, 'height': float(neck - .2 + 1.2), 'neck': neck, 'waist': waist, 'crotch': crotch, 'armpit': armpit, 'gapR': gapR, 'gapL': gapL, 'knee': knee, 'ankle': ankle,
     'armR': aR, 'armL': aL, 'scale': s}
for i, n in enumerate(names):
    reg = lab == i
    if not (reg & occ).any(): print('EMPTY', n); continue
    rd = ndimage.distance_transform_edt(~reg) * P - ndimage.distance_transform_edt(reg) * P
    Di = np.maximum(D + .025 * np.clip(rd / .05, 0, 1), rd - .12)
    Di = ndimage.gaussian_filter(Di, 1.0)
    v, f, _, _ = measure.marching_cubes(Di, 0, spacing=(P, P, P)); v += org
    mi = trimesh.Trimesh(v, f); mi = max(mi.split(only_watertight=False), key=lambda c: len(c.faces))
    mi.export(os.path.join(out, n + '_hi.obj'))
    print('PART', n, len(mi.faces))
json.dump({k: (v if isinstance(v, dict) else list(map(float, v)) if isinstance(v, tuple) else float(v)) for k, v in J.items()}, open(os.path.join(out, 'joints.json'), 'w'), indent=1)
print(J)
