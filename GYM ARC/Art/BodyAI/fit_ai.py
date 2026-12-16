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
LEGUP = float(os.environ.get('LEGUP', '0.73'))   # (16 Dec, owner's square drawing: the legs start at his line, U .16; was .55)   # (16 Dec) where the leg pieces start, crotch (0) .. waist (1)
LEG = float(os.environ.get('LEG', '1'))   # (16 Dec, owner: mass monster "looks like his legs are so short") stretch below the hips
if LEG != 1:
    yc = .36 * neck; lo = V[:, 1] < yc
    V[:, 1] = np.where(lo, V[:, 1] * LEG, V[:, 1] + yc * (LEG - 1)); neck += yc * (LEG - 1); print('LEG', LEG, 'neck', round(neck, 3))
# (16 Dec, owner 4th note: "just wanted to move the upper outer legs below ... the torso got longer but the muscles didnt
# move with it") the AI quads start beside the lower abs. Whole-body vertical remap, no cut: the band between the old thigh
# tops (line + DLEG*H) and the pec line is stretched down to the owner's line (abs + obliques grow with the longer torso),
# and everything under it moves down with the legs, compressed down to the ankle. Feet stay at 0. CR0/H0 = landmark estimate.
def crotch_scan(Vx):   # first height (going up from above the knees) where the gap between the legs closes at x = 0
    for yq in np.arange(.22 * neck, .6 * neck, .01):
        if (np.abs(Vx[np.abs(Vx[:, 1] - yq) < .015, 0]) < .06).any(): return yq
    return .385 * neck
CR0 = crotch_scan(V); H0 = neck - CR0; print('CR0', round(CR0, 3), 'neck', round(neck, 3))
DLEG = float(os.environ.get('DLEG', '0.19'))
LINEY = CR0 + float(os.environ.get('SQBOT', '0.235')) * H0 if DLEG > 0 else 0   # (owner 5th note: torso 1.1x shorter: line .16 -> .235)
def lower_warp(y):
    if DLEG <= 0: return y
    yL, yP, a = LINEY, CR0 + .45 * H0, .05 * neck; yT = yL + DLEG * H0
    return np.where(y >= yP, y, np.where(y >= yT, yL + (y - yT) * (yP - yL) / (yP - yT),
           np.where(y >= a, a + (y - a) * (yL - a) / (yT - a), y)))
def arm_free(Vx):   # 1 on the torso + legs, 0 on the arms hanging beside them (inner arm edge = the widest empty x-run)
    # per height: the body/arm split = the start of the widest empty |x| run in that slice (arms hang beside the thighs too)
    yy = np.arange(.05 * neck, CR0 + .6 * H0, .05); sp = []
    for yq in yy:
        xs = np.sort(np.abs(Vx[np.abs(Vx[:, 1] - yq) < .03, 0]))
        if len(xs) < 3: sp.append(np.nan); continue
        dg = np.diff(xs); j = int(np.argmax(dg)); sp.append(xs[j] if dg[j] > .08 else np.nan)
    sp = np.array(sp); ok = ~np.isnan(sp)
    sp = np.interp(yy, yy[ok], sp[ok]) if ok.any() else np.full(len(yy), 9.0)
    sp = ndimage.median_filter(sp, 5)
    tw = np.interp(Vx[:, 1], yy, sp)
    # under the hands there are no arms: a gap found there is inside a leg (made a crater in the calf)
    return np.where(Vx[:, 1] < CR0 - .1 * H0, 1.0, np.clip((tw + .12 - np.abs(Vx[:, 0])) / .1, 0, 1))
wf = arm_free(V); V[:, 1] = V[:, 1] + (lower_warp(V[:, 1]) - V[:, 1]) * wf
# (16 Dec, owner: "the arms look like its spreading out ... hold the arms straight like the robloxian 2.0") each arm is
# turned in about its shoulder until the hand hangs straight under it. ARMIN=0 = off.
ARMROT = {}
def arms_in(Vx, wfx, share=None):
    if float(os.environ.get('ARMIN', '1')) <= 0: return Vx
    py = CR0 + .85 * H0
    for sg in (1, -1):
        sel = (wfx < .5) & (sg * Vx[:, 0] > 0) & (Vx[:, 1] < py + .3)
        if sel.sum() < 50: continue
        if share is None or sg not in ARMROT:
            A = Vx[sel]; px = np.percentile(np.abs(A[A[:, 1] > py - .4, 0]), 30) * sg if (A[:, 1] > py - .4).any() else A[:, 0].mean()
            lo = A[A[:, 1] < np.percentile(A[:, 1], 12)]
            th = np.arctan2(lo[:, 0].mean() - px, py - lo[:, 1].mean())     # + = hand further out than the shoulder (right side)
            mx = np.radians(float(os.environ.get('ARMMAX', '9')))   # past ~9 deg the big hands sink into the thighs
            ARMROT[sg] = (px, float(np.clip(th, -mx, mx)))
        px, th = ARMROT[sg]
        wa = np.clip((py + .3 - Vx[:, 1]) / .4, 0, 1) * (1 - wfx) * (sg * Vx[:, 0] > 0)
        a = -th * wa; dx, dy = Vx[:, 0] - px, Vx[:, 1] - py
        Vx[:, 0] = px + dx * np.cos(a) - dy * np.sin(a)
        Vx[:, 1] = py + dx * np.sin(a) + dy * np.cos(a)
        print('ARMIN', sg, 'deg', round(float(np.degrees(th)), 1))
    return Vx
V = arms_in(V, wf)
if DLEG > 0: print('LOWERWARP line', round(LINEY, 3), 'd', round(DLEG * H0, 3))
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
    wb = arm_free(Vb); Vb[:, 1] = Vb[:, 1] + (lower_warp(Vb[:, 1]) - Vb[:, 1]) * wb
    Vb = arms_in(Vb, wb, share=True)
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
# (17 Dec, play test: a bare skin wedge at the crotch) with the legs starting at the owner's line (above the old waist) the
# LowerTorso was only the x = 0 voxel column: it becomes a band just over the line (under the tank) and x = 0 goes to the right leg
if LINEY and waist < LINEY + .3: waist = LINEY + .3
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
    leg = (Y < (LINEY if LINEY else crotch + LEGUP * (waist - crotch))) & ((sgn * X > 0) | ((np.abs(X) < P / 2) & (sgn > 0)))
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
# (16 Dec, owner drew it on the max body: "should be fixed like this") the front torso is carved, not left as AI lumps:
# the stomach is smoothed flat, then grooves are cut into the distance field (+ = into the body) along the front:
# sternum line, lower pec line, a 3-row six-pack between the linea semilunaris, obliques, and the V-lines into the shorts.
# Classic shirts switch the normal map off, so the anatomy has to live in the mesh. CARVE=0 = the old AI front.
if float(os.environ.get('CARVE', '1')) > 0:
    CV = float(os.environ.get('CARVE', '1'))
    crC = CR0 if LINEY else crotch; H = neck - crC; U = (Y - crC) / H
    hw = max(gapR, -gapL) * .92                                  # torso half-width (the arm/torso gap)
    zmid = zc + .0
    front = 1 / (1 + np.exp((Z - (zmid - .05)) / .06))           # 1 on the front half, 0 behind
    def band(d, w): return np.exp(-(d / w) ** 2)
    def seg(px, py, ax, ay, bx, by):                               # distance from (px,py) to the segment a-b, in studs
        dx, dy = bx - ax, by - ay; t = np.clip(((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy), 0, 1)
        return np.hypot(px - ax - t * dx, py - ay - t * dy)
    up, aw = .45, .36 * hw                                         # pec line height (U), abs half-width
    yU = lambda u: crC + u * H
    # (owner, 4th note: "the legs look super weird ... a cutoff of the upper outer legs. i just wanted to move the upper
    # outer legs below") no cut: the outer thigh tops are MOVED down to his line (U SQBOT) and the oblique / side wall above
    # stretches down with them. A warp of the field: the outer band (|x| > .4 hw) samples from higher up by s, s = DLEG*H at
    # the line, fading to 0 at the pec line above and at the knee below. Arms keep their shape.
    DL = float(os.environ.get('FWARP', '0')) * H
    if DL > 0:
        yL = crotch + float(os.environ.get('SQBOT', '0.235')) * H; yP = crotch + up * H
        wx = np.clip((np.abs(X) - .4 * hw) / (.25 * hw), 0, 1); wx = wx * wx * (3 - 2 * wx)
        gy = np.where(Y >= yL, np.clip((yP - Y) / (yP - yL), 0, 1), np.clip((Y - knee) / (yL - knee), 0, 1))
        sY = DL * wx * gy
        src = np.stack([(X - org[0]) / P, (Y + sY - org[1]) / P, (Z - org[2]) / P])
        Dw = ndimage.map_coordinates(D, src, order=1, mode='nearest')
        arm = np.isin(lab, [N[sd + pt] for sd in ('Right', 'Left') for pt in ('UpperArm', 'LowerArm', 'Hand')])
        arm = ndimage.binary_dilation(arm, iterations=2)
        D = np.where(arm, D, Dw)
        print('LEGDOWN', round(float(DL), 3))
    # 1) smooth the stomach: blend in a blurred field over the abs window (bumps sink, the wall stays flat)
    win = front * (1 / (1 + np.exp((np.abs(X) - 1.2 * aw) / .05))) * (1 / (1 + np.exp((U - (up + .03)) / .02))) * (1 / (1 + np.exp(-(U - .02) / .02)))
    D = D + win * (ndimage.gaussian_filter(D, 3.0) - D) * .5
    # (owner 5th note: the stretched lower torso had no definition) the abs / obliques are spread from the pec line to the
    # leg line, so the whole longer torso is carved, not only the old top half
    ub = (LINEY - crC) / H if LINEY else .12; L = up - ub
    # the lower square (under the abs, above the flat bottom): the quad heads that pushed up into it are blurred away
    Usq = float(os.environ.get('SQBOT', '0.235'))
    tlab = (lab == N['UpperTorso']) | (lab == N['LowerTorso']) | (lab == N['RightUpperLeg']) | (lab == N['LeftUpperLeg'])
    win2 = front * tlab * (1 / (1 + np.exp((np.abs(X) - .85 * max(gapR, -gapL)) / .05))) * (1 / (1 + np.exp(-(U - (Usq - .01)) / .015))) * (1 / (1 + np.exp((U - (up - .26)) / .03)))
    SQFLAT = float(os.environ.get('SQFLAT', '0'))   # (owner, 3rd note: the lumps in the square are the obliques: keep them; 0 = off)
    if SQFLAT: D = D + win2 * (ndimage.gaussian_filter(D, 7.0) - D)
    # ... and nothing in the lower square sticks out in front of the lower stomach: a front plane at the abs' depth
    jz = int(round((crotch + .12 * H - org[1]) / P)); ix = np.abs(org[0] + np.arange(nx) * P) < .1
    zcol = np.where((D[ix, jz, :] < 0).any(0))[0]
    if len(zcol) and SQFLAT:
        zp = org[2] + zcol.min() * P + .02                         # (front = -Z) the stomach's front surface, a touch behind
        sq = tlab * (np.abs(X) < .85 * max(gapR, -gapL)) * (U > Usq - .03) * (U < .14)
        pl = zp - Z; kk2 = .05
        D = np.where(sq, (D + pl + np.sqrt((D - pl) ** 2 + kk2 * kk2)) / 2, D)
    g, w = .045 * K * CV, .035 * K                                 # groove depth / half-width
    cut = np.zeros_like(D)
    ax = np.abs(X)
    # sternum + linea alba: x = 0 from the collarbones to the lower abs
    cut += band(ax, w) * ((U > .06) & (U < up + .25)) * (.8 + .2 * (U < up))
    # lower pec line: across the chest at up, rising to the armpits at the sides
    cut += band(Y - (yU(up) + .35 * (ax / hw) ** 3 * (armpit - yU(up))), w * 1.1) * (ax < .95 * hw) * 1.2
    # linea semilunaris: the outer edge of the abs, curving in at the bottom
    xs = aw * (1 - .25 * np.clip((ub + .12 - U) / .15, 0, 1))
    cut += band(ax - xs, w) * ((U > ub + .01) & (U < up - .01))
    # three tendinous lines across the abs (+ a navel line), each a little bowed
    for uu in (up - .27 * L, up - .52 * L, up - .76 * L):
        cut += band(Y - (yU(uu) + .04 * K * (ax / aw) ** 2), w * .85) * (ax < xs) * .9
    # obliques / serratus: short slanted grooves outside the abs
    for uu in (up - .02, up - .3 * L, up - .58 * L, up - .84 * L):
        cut += band(seg(ax, Y, aw * 1.15, yU(uu), .82 * hw, yU(uu + .07)), w * .8) * .55
    # V-lines (Adonis belt): from the outer abs edge down to the pubic line, into the shorts
    cut += band(seg(ax, Y, aw * 1.05, yU(ub + .22 * L), .16 * hw, yU(ub - .2)), w * 1.1) * 1.1
    # abs blocks / pecs pushed out a little between the grooves
    puff = band(ax - aw * .5, aw * .45) * ((U > ub + .02) & (U < up - .02)) * .45 + band(Y - yU(up + .1), .1 * H) * band(ax - .5 * hw, .35 * hw) * .5
    D = D + front * (g * np.clip(cut, 0, 1.4) - g * puff)
    # (owner, green = remove) no love-handle bulge at the sides: between the lower ribs and the belt the torso side is a
    # straight line at WAISTX of the arm gap; under the belt it flares out along the outer thigh line (his red lines).
    # Only torso + upper-leg voxels: the arms hanging beside it keep their shape.
    gap = max(gapR, -gapL); xw0 = float(os.environ.get('WAISTX', '0.78')) * gap
    Ub = LEGUP * (waist - crotch) / H                               # the belt (where the legs start), in U
    # the outer thigh line: a straight diagonal from the belt corner, ~.45 of the gap further out per .1 of U below it
    # (owner, 2nd drawing: "outline of torso ... its like a square") the sides go straight down past the belt to a flat
    # bottom at SQBOT (U, ~ the crotch); the thighs flare out only below that line
    Ub = float(os.environ.get('SQBOT', '0.235'))
    xw = np.where(U >= Ub, xw0, xw0 + (Ub - U) * 30 * gap)       # (owner: "made the torso too long": no taper, the legs start full width under the line)
    tl = (lab == N['UpperTorso']) | (lab == N['LowerTorso']) | (lab == N['RightUpperLeg']) | (lab == N['LeftUpperLeg'])
    trim = tl & (U < up - .06) & (U > Ub - .04)
    kk = .07                                                        # smooth max: no hard crease where the cut meets the body
    cutD = ax - xw
    if float(os.environ.get('TRIM', '0')): D = np.where(trim, (D + cutD + np.sqrt((D - cutD) ** 2 + kk * kk)) / 2, D)
    print('CARVE', CV, 'hw', round(float(hw), 3), 'pec y', round(float(yU(up)), 3))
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
