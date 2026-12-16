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
LEGUP = float(os.environ.get('LEGUP', '0.55'))   # (16 Dec) where the leg pieces start, crotch (0) .. waist (1)
LEG = float(os.environ.get('LEG', '1'))   # (16 Dec, owner: mass monster "looks like his legs are so short") stretch below the hips
if LEG != 1:
    yc = .36 * neck; lo = V[:, 1] < yc
    V[:, 1] = np.where(lo, V[:, 1] * LEG, V[:, 1] + yc * (LEG - 1)); neck += yc * (LEG - 1); print('LEG', LEG, 'neck', round(neck, 3))
m = trimesh.Trimesh(V, m.faces, process=False)
P = .02
def sdf_of(mesh, org=None, shape=None):
    vox = trimesh.voxel.creation.voxelize(mesh, P).fill()
    o = vox.matrix.copy(); og = vox.transform[:3, 3]
    o = ndimage.binary_closing(np.pad(o, 4), iterations=2); og = og - 4 * P
    o = ndimage.binary_fill_holes(o)
    d = (ndimage.distance_transform_edt(~o) - ndimage.distance_transform_edt(o)) * P
    if org is None: return d, og
    # resample onto the given grid
    idx = [np.clip(np.round((org[k] + np.arange(shape[k]) * P - og[k]) / P).astype(int), 0, d.shape[k] - 1) for k in range(3)]
    out_ = d[np.ix_(*idx)]
    for k in range(3):
        g = org[k] + np.arange(shape[k]) * P - og[k]; bad = (g < 0) | (g > (d.shape[k] - 1) * P)
        sl = [slice(None)] * 3; sl[k] = bad; out_[tuple(sl)] = np.maximum(out_[tuple(sl)], .5)
    return out_
D, org = sdf_of(m)
nx, ny, nz = D.shape
X, Y, Z = np.meshgrid(org[0] + np.arange(nx) * P, org[1] + np.arange(ny) * P, org[2] + np.arange(nz) * P, indexing='ij')
src_mesh = m
if len(sys.argv) > 4:
    # (16 Dec) a second AI mesh made from a BACK-view image: its own front is the body's back. Raw Hunyuan axes already put
    # that side at +Z (Roblox back) with the character's right at +X. Same scale rule (feet -> neck), same x/z centring.
    mb = trimesh.load(sys.argv[4], force='mesh'); Vb = mb.vertices.copy()
    hb = width(Vb, Vb[:, 1].max() - .05); ysb = np.linspace(Vb[:, 1].max() - .01, Vb[:, 1].min(), 800)
    nb = next(y for y in ysb if width(Vb, y) > 1.5 * hb)
    Vb = (Vb - [0, Vb[:, 1].min(), 0]) * (4.0 * K / (nb - Vb[:, 1].min()))
    Vb[:, 0] -= (Vb[:, 0].max() + Vb[:, 0].min()) / 2; Vb[:, 2] -= (Vb[:, 2].max() + Vb[:, 2].min()) / 2
    mb = trimesh.Trimesh(Vb, mb.faces, process=False)
    Db = sdf_of(mb, org, D.shape)
    w = 1 / (1 + np.exp(-Z / .08))                         # 0 = front half (front mesh), 1 = back half (back mesh)
    D = (1 - w) * D + w * Db
    cf = m.triangles_center[:, 2] < .06; cb = mb.triangles_center[:, 2] > -.06
    src_mesh = trimesh.util.concatenate([m.submesh([np.where(cf)[0]], append=True), mb.submesh([np.where(cb)[0]], append=True)])
    print('BACK merged', sys.argv[4])
src_mesh.export(os.path.join(out, '_src.ply'))   # bake source: the full-detail AI mesh(es)
occ = D < 0
# (16 Dec, neck ring) the AI neck is as wide as the stock head and showed as a ledge under it: above the traps the neck is
# carved into a cone that ends narrower than the head (head bottom = neck - .2)
zc = (np.where(occ[:, int((neck - .1 - org[1]) / P), :].any(0))[0].mean()) * P + org[2]
# only inside the head's own volume (head bottom = neck - .2, head half-width ~.6): the shoulders below stay untouched
RR = np.sqrt(X ** 2 + (Z - zc) ** 2)
# (16 Dec v4, owner: "the body has a neck model ... the white head thing") the neck is cut FLAT just under the head, inside
# the neck column and the head's whole footprint: nothing of the body rises into (or pokes out in front of) the stock head
D = np.where((Y > neck - .22) & ((RR < .66) | ((np.abs(X) < .62) & (np.abs(Z) < .62))), np.maximum(D, .03), D)
occ = D < 0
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
three = [j for j in range(ny) if len(prof[j]) >= 3 and crotch < yv[j] < neck - .3]   # (not the carved neck ring)
armpit = yv[max(three)]
jg = [j for j in three if yv[j] > armpit - .3]
def widest_gap(j, sgn):   # (16 Dec) the arm/torso gap = the widest empty run on that side (not a small groove in the torso)
    sg = prof[j]; gs = [(sg[i][1], sg[i + 1][0]) for i in range(len(sg) - 1)]
    gs = [g for g in gs if sgn * (g[0] + g[1]) / 2 > .3]
    return (lambda g: (g[0] + g[1]) / 2)(max(gs, key=lambda g: g[1] - g[0])) if gs else None
gapR = np.median([g for g in (widest_gap(j, 1) for j in jg) if g is not None])   # +X side = character right
gapL = np.median([g for g in (widest_gap(j, -1) for j in jg) if g is not None])
def arm_comp(m, sgn):   # the connected piece hanging from the shoulder: seeded just under the armpit, outside the arm/torso gap
    lb, _ = ndimage.label(m); j = int(round((armpit - .15 - org[1]) / P))
    xs, zs = np.where(m[:, j, :])
    k = np.argmin(sgn * (org[0] + xs * P)) if len(xs) else None   # the occupied voxel nearest the gap (inner edge of the arm)
    return lb == lb[xs[k], j, zs[k]]
armR = arm_comp(occ & (X > gapR) & (Y > crotch - .5) & (Y < neck - .1), 1); armL = arm_comp(occ & (X < gapL) & (Y > crotch - .5) & (Y < neck - .1), -1)
def arm_marks(a):
    jj = np.where(a.any((0, 2)))[0]; bot, top = yv[jj.min()], yv[jj.max()]; L = top - bot
    w = {j: a[:, j, :].any(1).sum() for j in jj}
    # (16 Dec) the wrist is always above the crotch on these bodies: below it a hand resting on the thigh merges with the leg
    cand = [j for j in jj if max(bot + .10 * L, crotch) < yv[j] < bot + .35 * L] or [j for j in jj if bot + .10 * L < yv[j] < bot + .35 * L]
    wrist = yv[min(cand, key=lambda j: w[j])]; elbow = wrist + .5 * (top - wrist)
    return top, elbow, wrist
aR = arm_marks(armR); aL = arm_marks(armL)
aR = aL = tuple((a + b) / 2 for a, b in zip(aR, aL))   # (16 Dec) symmetric bodies: one shoulder/elbow/wrist height for both arms
armR &= Y > aR[2] - .5; armL &= Y > aL[2] - .5   # one hand length below the wrist (not the thigh it touches)
armRz = ndimage.distance_transform_edt(~armR) * P < .15; armLz = ndimage.distance_transform_edt(~armL) * P < .15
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
body = (Y < neck + .05) | (RR > .7)   # (16 Dec) the cut above is only the AI head's own column: shoulders above it stay whole
lab[body & (Y >= waist)] = N['UpperTorso']; lab[body & (Y < waist)] = N['LowerTorso']
for side, gx, (top, el, wr), sgn in (('Right', gapR, aR, 1), ('Left', gapL, aL, -1)):
    # (16 Dec, owner: "the shirts are fitted all the way to below the quads"): on big bodies the thighs touch, so the
    # crotch gap starts low and the tops of the quads fell into LowerTorso, where the classic SHIRT draws. The legs now
    # start LEGUP of the way from the crotch to the waist: LowerTorso is a band at the belt, the quads take the Pants.
    leg = (Y < crotch + LEGUP * (waist - crotch)) & (sgn * X > 0)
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
    # (16 Dec v4, owner: flaps showing when the arm / leg bends) each part's end is a DOME that curves inward under its
    # neighbour (shrink .02 + 6 rd^2: .08 at .1, .26 at .2, closed by .3), not a flat .12 disc whose rim swung out as a fin
    Di = np.maximum(D + .02 * np.clip(rd / .03, 0, 1) + 6 * np.clip(rd, 0, None) ** 2, rd - .3)
    Di = ndimage.gaussian_filter(Di, 1.0)
    v, f, _, _ = measure.marching_cubes(Di, 0, spacing=(P, P, P)); v += org
    mi = trimesh.Trimesh(v, f); mi = max(mi.split(only_watertight=False), key=lambda c: len(c.faces))
    mi.export(os.path.join(out, n + '_hi.obj'))
    print('PART', n, len(mi.faces))
json.dump({k: (v if isinstance(v, dict) else list(map(float, v)) if isinstance(v, tuple) else float(v)) for k, v in J.items()}, open(os.path.join(out, 'joints.json'), 'w'), indent=1)
print(J)
