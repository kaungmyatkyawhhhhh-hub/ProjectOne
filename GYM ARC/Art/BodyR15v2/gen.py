"""GYM ARC R15 body v2 (16 Dec): the Robloxian 2.0 body volume + anatomical muscle bellies, smooth-unioned like a sculpt
blockout. Roblox axes: +X = character's right, +Y up, -Z front. Coordinates are the robloxian2.obj export (Z centre -250.05).
usage: python gen.py G out_prefix   (G = muscle look 0..1, >1 = mass monster)"""
import sys, json, numpy as np
from scipy import ndimage
from skimage import measure
from loadrb import load_groups
G_ = float(sys.argv[1]) if len(sys.argv) > 1 else 1.0; OUTP = sys.argv[2] if len(sys.argv) > 2 else 'out/body'
NAMES = {1: 'RightUpperLeg', 2: 'RightLowerLeg', 3: 'RightFoot', 4: 'LeftUpperLeg', 5: 'LeftLowerLeg', 6: 'LeftFoot',
         7: 'LeftHand', 8: 'LeftLowerArm', 9: 'LeftUpperArm', 10: 'RightHand', 11: 'RightLowerArm', 12: 'RightUpperArm',
         13: 'LowerTorso', 14: 'UpperTorso', 15: 'Head'}
RAW = load_groups(r"C:/Users/kaung/Downloads/robloxian2.obj")
PARTS = {NAMES[int(k.replace('Robloxian2export', ''))]: (V - np.array([0, 0, -250.05]), F) for k, (V, F) in RAW.items()}
VOX = .02
AMP = 2.3
lo = np.array([-2.5, 32.25, -1.3]); hi = np.array([2.5, 37.0, 1.2])
ax = [np.arange(lo[i], hi[i] + VOX, VOX) for i in range(3)]
NX, NY, NZ = [len(a) for a in ax]

def parity(V, F, lo3, n3):
    """inside test by ray parity along the 3rd axis of (V, lo3, n3)."""
    NX, NY, NZ = n3; T = V[F]; cnt = np.zeros((NX, NY, NZ + 1), np.int32)
    Xs = (T[:, :, 0] - lo3[0]) / VOX; Ys = (T[:, :, 1] - lo3[1]) / VOX
    for t in range(len(T)):
        x, y, z = Xs[t], Ys[t], T[t, :, 2]
        ix0, ix1 = int(np.ceil(x.min())), int(np.floor(x.max())); iy0, iy1 = int(np.ceil(y.min())), int(np.floor(y.max()))
        if ix1 < ix0 or iy1 < iy0: continue
        gx, gy = np.meshgrid(np.arange(ix0, ix1 + 1), np.arange(iy0, iy1 + 1), indexing='ij'); gx = gx.ravel() + 1.3e-4; gy = gy.ravel() + 2.7e-4
        d = (y[1] - y[2]) * (x[0] - x[2]) + (x[2] - x[1]) * (y[0] - y[2])
        if abs(d) < 1e-12: continue
        a = ((y[1] - y[2]) * (gx - x[2]) + (x[2] - x[1]) * (gy - y[2])) / d; b = ((y[2] - y[0]) * (gx - x[2]) + (x[0] - x[2]) * (gy - y[2])) / d; c = 1 - a - b
        ok = (a >= 0) & (b >= 0) & (c >= 0) & (gx >= 0) & (gx < NX) & (gy >= 0) & (gy < NY)
        zh = a * z[0] + b * z[1] + c * z[2]
        kz = np.clip(np.ceil((zh - lo3[2]) / VOX).astype(int), 0, NZ)
        np.add.at(cnt, (gx[ok].astype(int), gy[ok].astype(int), kz[ok]), 1)
    return (np.cumsum(cnt, 2)[:, :, :NZ] % 2) == 1

def occupancy(V, F):
    """majority of parity tests along X, Y and Z (each axis alone leaves stripes where the mesh is not watertight)."""
    n = np.array([NX, NY, NZ]); votes = np.zeros((NX, NY, NZ), np.int8)
    for perm in ((0, 1, 2), (1, 2, 0), (2, 0, 1)):
        p = list(perm); o = parity(V[:, p], F, lo[p], n[p])
        votes += np.transpose(o, np.argsort(p)).astype(np.int8)
    return votes >= 2

def sdf_of(occ):
    return (ndimage.distance_transform_edt(~occ) - ndimage.distance_transform_edt(occ)) * VOX

X, Y, Z = np.meshgrid(*ax, indexing='ij')
def ell(c, r, rot=(0, 0, 0)):
    """oriented ellipsoid, approximate distance (studs). rot = degrees about x, y, z (applied z, y, x)."""
    rx, ry, rz = np.radians(rot)
    Rx = np.array([[1, 0, 0], [0, np.cos(rx), -np.sin(rx)], [0, np.sin(rx), np.cos(rx)]])
    Ry = np.array([[np.cos(ry), 0, np.sin(ry)], [0, 1, 0], [-np.sin(ry), 0, np.cos(ry)]])
    Rz = np.array([[np.cos(rz), -np.sin(rz), 0], [np.sin(rz), np.cos(rz), 0], [0, 0, 1]])
    R = Rz @ Ry @ Rx
    P = np.stack([X - c[0], Y - c[1], Z - c[2]], -1) @ R
    r = np.array(r, float)
    k0 = np.sqrt(((P / r) ** 2).sum(-1)); k1 = np.sqrt(((P / r ** 2) ** 2).sum(-1))
    return k0 * (k0 - 1) / np.maximum(k1, 1e-9)
def smin(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b * (1 - h) + a * h - k * h * (1 - h)

# ---- muscles: (name, stat, centre, radii, rotation deg, smooth k). RIGHT side (+X); mirrored to the left.
# Flaps: the smallest radius is the thickness (out of the skin); bellies sit half inside the body so only a low,
# broad swell shows (owner: Silver's new muscles = rough low-relief flaps laid on the body, never round bumps).
FZ, BZ = -.56, .55                   # torso front / back skin (z)
M = [
 # chest: a broad fan from the sternum to the armpit, upper (clavicular) slab above
 # serratus: three fingers under the pec on the ribcage side
 # abs: 3 rows on the upper torso, one on the lower; linea alba + tendinous lines stay as grooves (small k)
 # obliques: the flank between ribs and hip, a flat diagonal slab
 # lats: a WIDE FLAT sheet from under the armpit down to the waist (V-taper), thin out of the body: never a wing
 ('lat', 'Lats', (.78, 35.35, .18), (.10, .62, .34), (0, 0, 14), .07),
 # traps: neck-to-shoulder slope + the mid-back diamond
 ('trapU', 'Traps', (.30, 36.30, .10), (.32, .10, .22), (0, 0, -18), .06),
 # shoulder blade: infraspinatus + teres major, rhomboid under the trap
 # spinal erectors: two columns down the low back
 # ---- right arm (arm axis x 1.29, z -.03) ----
 # ---- right leg (axis x .44, z -.03) ----
 ('glute', 'Glutes', (.40, 34.45, .30), (.30, .25, .16), (0, 0, 0), .06),
]
def flap(c, r, rot, thick):
    """low-relief flap: a flat-topped plateau over the ellipse outline on the skin, height = thick, edge falls to 0."""
    r = np.array(r, float); th = int(np.argmin(r)); r[th] = .45
    rx, ry, rz = np.radians(rot)
    Rx = np.array([[1, 0, 0], [0, np.cos(rx), -np.sin(rx)], [0, np.sin(rx), np.cos(rx)]])
    Ry = np.array([[np.cos(ry), 0, np.sin(ry)], [0, 1, 0], [-np.sin(ry), 0, np.cos(ry)]])
    Rz = np.array([[np.cos(rz), -np.sin(rz), 0], [np.sin(rz), np.cos(rz), 0], [0, 0, 1]])
    P = np.stack([X - c[0], Y - c[1], Z - c[2]], -1) @ (Rz @ Ry @ Rx)
    q = np.sqrt(((P / r) ** 2).sum(-1))
    t = np.clip((1 - q) / .55, 0, 1); return thick * (t * t * (3 - 2 * t)) ** .8

def fields(g, keep=None):
    """per-part occupancy, nearest-part labels and the relief field H (studs, + = out) for muscle look g."""
    occs = {}
    for n in PARTS:
        if n == 'Head': continue
        o = occupancy(*PARTS[n]); o = ndimage.median_filter(o.astype(np.uint8), 3).astype(bool)
        occs[n] = ndimage.binary_fill_holes(ndimage.binary_closing(o, iterations=3))
        for j in range(NY): occs[n][:, j, :] = ndimage.binary_fill_holes(occs[n][:, j, :])   # pits open at the top (neck sockets) -> filled per slice
        for k in range(NZ): occs[n][:, :, k] = ndimage.binary_fill_holes(occs[n][:, :, k])   # front-to-back tunnels (beside the neck) -> filled per z slice
    names = list(occs); stack = np.stack([ndimage.distance_transform_edt(~occs[n]) for n in names])
    label = np.argmin(stack, 0)
    base = np.zeros((NX, NY, NZ), bool)
    for o in occs.values(): base |= o
    D = ndimage.gaussian_filter(sdf_of(base), 1.8)
    H = np.zeros_like(D)
    if g > 0:
        H = np.zeros_like(D)
        W1 = np.zeros_like(D); W2 = np.zeros_like(D)
        for nm, stat, c, r, rot, k in M:
            thick = min(r) * min(g, 1) * (1 + .5 * max(g - 1, 0)) * 2.8
            rr = np.array(r) * (.85 + .3 * min(g, 1))
            for side in (1, -1):
                h = flap((side * c[0], c[1], c[2]), rr, (rot[0], side * rot[1], side * rot[2]), thick)
                H = np.maximum(H, h); w = h / max(thick, 1e-6)
                W2 = np.maximum(W2, np.minimum(W1, w)); W1 = np.maximum(W1, w)
        # owner 16 Dec: "the muscles look melted together and no definition": a crisp groove wherever two muscles meet
        H = H - .045 * min(g, 1.2) * np.clip(W2 / (W1 + 1e-6), 0, 1) ** 2 * (W2 > .08)
        # torso front + back: relief baked from the CC0 statue scan (real anatomy), mapped over x -1..1, y 34.35..36.35
        gz = np.gradient(D, axis=2) / VOX
        gc = min(g, 1) ** 1.2 * (1 + .3 * max(g - 1, 0))
        for nmap, sgn in (('AF', -1), ('AB', 1)):   # aesthetic relief (design_relief.py); the statue scan is dropped (owner 16 Dec)
            USE_IMG = False   # 16 Dec: shading-from-image relief tore the torso (v19/v20); kept off, v18 look is the base
            if nmap == 'AF' and USE_IMG:   # owner 16 Dec: front = shading of the ChatGPT target bodies (img_relief.py), lean -> mid -> mass monster
                # owner 16 Dec: ref_4 + ref_2 'good for a mid stage' -> .6 lean (ref_1), .8 ref_4, 1.0 ref_2, 1.4 mass monster (ref_5)
                KS = [(.6, 1), (.8, 4), (1.0, 2), (1.4, 5)]; A = {k: np.load('out/AF_ref%d.npy' % k) for _, k in KS}
                gg = min(max(g, .6), 1.4); i = max(j for j in range(len(KS)) if KS[j][0] <= gg); i = min(i, len(KS) - 2)
                f = (gg - KS[i][0]) / (KS[i + 1][0] - KS[i][0]); bk = A[KS[i][1]] * (1 - f) + A[KS[i + 1][1]] * f
            else:
                bk = np.nan_to_num(np.load('out/%s.npy' % nmap))
            bk = bk * 2.6   # owner 16 Dec: exaggerate a lot more, like Silver's Gym
            col = (X + 1) / 2 * (bk.shape[1] - 1); row = (36.35 - Y) / 2 * (bk.shape[0] - 1)
            h = ndimage.map_coordinates(bk, [row, col], order=1, mode='nearest')
            inside = (np.abs(X) < 1.0) & (Y > 34.35) & (Y < 36.35)
            w = np.clip(sgn * gz, 0, 1) ** 2 * inside
            H = H + w * np.maximum(h, -.06) * gc
        # arms + legs: relief maps drawn around each limb (limb_relief.py), crisp grooves where muscles meet
        from limb_relief import MAPS
        HL = np.zeros_like(H)
        for i, n in enumerate(names):
            key = next((k for k in MAPS if n.endswith(k)), None)
            if not key: continue
            sel = label == i; o = occs[n]; xs, ys, zs = np.where(o)
            xc = lo[0] + xs.mean() * VOX; zc = lo[2] + zs.mean() * VOX; y0 = lo[1] + ys.min() * VOX; y1 = lo[1] + ys.max() * VOX
            side = 1 if n.startswith('Right') else -1
            ang = np.degrees(np.arctan2(side * (X[sel] - xc), -(Z[sel] - zc)))        # 0 front, +90 outer side
            t = np.clip((Y[sel] - y0) / (y1 - y0), 0, 1)
            m = MAPS[key]
            # owner 16 Dec: front half = the ChatGPT target's limb shading (img_limbs.py) over the drawn map's broad volume
            KS = [(.6, 1), (.8, 4), (1.0, 2), (1.4, 5)]; gg = min(max(g, .6), 1.4)
            ii = min(max(j for j in range(len(KS)) if KS[j][0] <= gg), len(KS) - 2); f = (gg - KS[ii][0]) / (KS[ii + 1][0] - KS[ii][0])
            im = np.load('out/LM_ref%d_%s.npy' % (KS[ii][1], key)) * (1 - f) + np.load('out/LM_ref%d_%s.npy' % (KS[ii + 1][1], key)) * f
            wf = np.load('out/LM_w.npy')[None, :] * 0   # off, see USE_IMG
            m = m * (1 - wf) + (ndimage.gaussian_filter(m, (6, 8), mode=('nearest', 'wrap')) + im) * wf
            rows = t * (m.shape[0] - 1); cols = (ang + 180) / 360 * (m.shape[1] - 1)
            HL[sel] = ndimage.map_coordinates(m, [rows, cols], order=1, mode='nearest') * gc * 1.7
        H = H + ndimage.gaussian_filter(HL, 2.0)   # smooth limb relief: big steep offsets in a distance field turn into spikes
        # V-taper: the chest/upper back and shoulders widen with size, the waist doesn't
        vt = np.clip((Y - 34.9) / .9, 0, 1) * (np.abs(X) < 1.05) * .05 * gc
        H = H + vt
        # lat flare under the armpits, pinched waist (V-taper)
        ax_ = np.abs(X)
        flare = np.exp(-((Y - 35.55) / .32) ** 2) * np.clip((ax_ - .55) / .4, 0, 1) * (np.abs(Z) < .5) * (X ** 2 < 1.2)
        waist = np.exp(-((Y - 34.62) / .22) ** 2) * np.clip((ax_ - .5) / .4, 0, 1) * (X ** 2 < 1.2)
        H = H + .48 * gc * flare - .22 * min(g, 1) * waist
        # round the torso's square top corners and slope the traps from the neck: the delts become the shoulder line
        corner = np.exp(-((Y - 36.38) / .16) ** 2) * np.clip((ax_ - .62) / .33, 0, 1) * (ax_ < 1.1)
        H = H - .12 * corner
        slope = np.exp(-((Y - 36.33) / .10) ** 2) * np.clip((ax_ - .18) / .2, 0, 1) * np.clip((.75 - ax_) / .3, 0, 1)
        H = H + .10 * (.4 + .6 * gc) * slope
        # every part gets bigger with size (owner: big NOT wide; width + depth grow with size), arms most
        INF = {'UpperTorso': .04, 'LowerTorso': .01, 'RightUpperArm': .12, 'LeftUpperArm': .12, 'RightLowerArm': .09, 'LeftLowerArm': .09,
               'RightUpperLeg': .13, 'LeftUpperLeg': .13, 'RightLowerLeg': .08, 'LeftLowerLeg': .08}
        inf = np.array([INF.get(n, 0) for n in names], np.float32)[label]
        H = H + gc * ndimage.gaussian_filter(inf, 3)
        # FULL MUSCLE (g > 1, mass monster) = Nick Walker (owner 16 Dec): an open-division mass monster on top of the
        # aesthetic stages: everything thicker and denser, huge traps and quads, round full delts, waist thickens a little
        mm = max(g - 1, 0) / .4
        if mm > 0:
            MW = {'UpperTorso': .06, 'LowerTorso': .03, 'RightUpperArm': .05, 'LeftUpperArm': .05, 'RightLowerArm': .04, 'LeftLowerArm': .04,
                  'RightUpperLeg': .06, 'LeftUpperLeg': .06, 'RightLowerLeg': .10, 'LeftLowerLeg': .10}
            H = H + mm * ndimage.gaussian_filter(np.array([MW.get(n, 0) for n in names], np.float32)[label], 3)
            traps = np.exp(-((Y - 36.30) / .14) ** 2) * np.clip((np.abs(X) - .15) / .25, 0, 1) * np.clip(1 - (np.abs(X) - .55) / .35, 0, 1) * np.exp(-(Z / .35) ** 2)   # on top of the shoulders, not the chest / back faces
            H = H + mm * .28 * traps + mm * .03 * min(g, 1) * waist   # traps up the neck; Nick Walker 2026 (Olympia winner, improved symmetry, weight kept down): waist stays tight
        # owner 16 Dec: "it looks bad when the torso looks attached to the arm and 2 legs looking attached together": keep clear
        # gaps. No growth into the inner-thigh gap (|x| < .17), on the arms' inner side facing the torso, or on the torso side under the arms.
        def ss(a, b, t): x = np.clip((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x)
        ax_ = np.abs(X); isleg = np.isin(label, [names.index(n) for n in names if 'Leg' in n or 'Foot' in n])
        isarm = np.isin(label, [names.index(n) for n in names if 'Arm' in n or 'Hand' in n])
        istor = np.isin(label, [names.index(n) for n in names if 'Torso' in n])
        clear = np.where(isleg & (Y < 34.4), ss(.10, .22, ax_), 1.0)
        clear = np.where(isarm, ss(1.00, 1.16, ax_), clear)
        clear = np.where(istor & (Y < 36.0), 1 - ss(.92, 1.02, ax_) * .85, clear)
        H = H * ndimage.gaussian_filter(clear.astype(np.float32), 1.5)
    return occs, names, label, ndimage.gaussian_filter(H, .45)

if __name__ == '__main__':
    import time; t0 = time.time()
    base = None
    for n in PARTS:
        if n == 'Head': continue
        o = occupancy(*PARTS[n]); base = o if base is None else (base | o)
    base = ndimage.median_filter(base.astype(np.uint8), 3).astype(bool)
    base = ndimage.binary_fill_holes(ndimage.binary_closing(base, iterations=2))
    D = ndimage.gaussian_filter(sdf_of(base), 1.3)
    print('base', round(time.time() - t0, 1), 's', flush=True)
    g = G_
    if g > 0:
        H = np.zeros_like(D)
        for nm, stat, c, r, rot, k in M:
            thick = min(r) * min(g, 1) * (1 + .4 * max(g - 1, 0)) * .9
            rr = np.array(r) * (.8 + .2 * min(g, 1))
            for side in (1, -1):
                H = np.maximum(H, flap((side * c[0], c[1], c[2]), rr, (rot[0], side * rot[1], side * rot[2]), thick))
        # torso front + back: relief baked from the CC0 statue scan (real anatomy), mapped over x -1..1, y 34.35..36.35
        gz = np.gradient(D, axis=2) / VOX
        gc = min(g, 1) ** 1.2 * (1 + .3 * max(g - 1, 0))
        for nmap, sgn in (('AF', -1), ('AB', 1)):   # aesthetic relief (design_relief.py); the statue scan is dropped (owner 16 Dec)
            bk = np.nan_to_num(np.load('out/%s.npy' % nmap)); bk = bk * 1.25
            col = (X + 1) / 2 * (bk.shape[1] - 1); row = (36.35 - Y) / 2 * (bk.shape[0] - 1)
            h = ndimage.map_coordinates(bk, [row, col], order=1, mode='nearest')
            inside = (np.abs(X) < 1.0) & (Y > 34.35) & (Y < 36.35)
            w = np.clip(sgn * gz, 0, 1) ** 2 * inside
            H = H + w * np.maximum(h, -.06) * gc
        # V-taper: the chest/upper back and shoulders widen with size, the waist doesn't
        vt = np.clip((Y - 34.9) / .9, 0, 1) * (np.abs(X) < 1.05) * .05 * gc
        H = H + vt
        # lat flare under the armpits, pinched waist (V-taper)
        ax_ = np.abs(X)
        flare = np.exp(-((Y - 35.55) / .32) ** 2) * np.clip((ax_ - .55) / .4, 0, 1) * (np.abs(Z) < .5) * (X ** 2 < 1.2)
        waist = np.exp(-((Y - 34.62) / .22) ** 2) * np.clip((ax_ - .5) / .4, 0, 1) * (X ** 2 < 1.2)
        H = H + .09 * gc * flare - .10 * min(g, 1) * waist
        D = D - ndimage.gaussian_filter(H, .8)
    D = ndimage.gaussian_filter(D, .6)
    v, f, _, _ = measure.marching_cubes(D, 0, spacing=(VOX,) * 3); v += lo
    with open(OUTP + '.obj', 'w') as o:
        o.write(''.join('v %.4f %.4f %.4f\n' % tuple(p) for p in v)); o.write(''.join('f %d %d %d\n' % (a + 1, c + 1, b + 1) for a, b, c in f))
    Vh, Fh = PARTS['Head']
    with open(OUTP + '_head.obj', 'w') as o:
        o.write(''.join('v %.4f %.4f %.4f\n' % tuple(p) for p in Vh)); o.write(''.join('f %d %d %d\n' % (a + 1, b + 1, c + 1) for a, b, c in Fh))
    print('done', len(f), 'tris', round(time.time() - t0, 1), 's')
