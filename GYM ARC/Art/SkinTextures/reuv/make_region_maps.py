"""GYM ARC re-UV skins, step 3 (8 Dec 2026): build a look's maps for ONE region on the new cylindrical UVs, from the
real geometry of the live mesh:
  peaks   = how much each spot grows (|max - base|): muscle bellies high, tendons / creases low
  creases = concavity from the mesh (vertex normal vs neighbour centroid), smoothed
  veins   = sharp tapered tubes along the limb, made at the island's true aspect (circumference x length), periodic
            around the limb, thicker trunks + thin branches, written into the NORMAL map (relief) + a little colour
Output: maps/<look>/<region>_{color,normal,rough}.png  (1024 atlas, only this region's island filled)
        + preview_<look>_<region>.png (island crop, lit)
"""
import os, sys, json, math
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, distance_transform_edt
import cyl_unwrap as cu

HERE = os.path.dirname(os.path.abspath(__file__))
N = 1024

def live_mesh(region, name):
    d = json.load(open(os.path.join(HERE, "out", "cyl", region, "live_chunks.json")))[name]
    def arr(k): return np.array([float(x) for x in ",".join(d["chunks"][k]).split(",") if x != ""])
    return arr("base").reshape(-1, 3), arr("max").reshape(-1, 3), arr("uv").reshape(-1, 2), arr("tris").astype(int).reshape(-1, 3), arr("nbase").reshape(-1, 3)

def live_multi(region, names):
    """concatenate live pieces (same part space). Growth: |max-base| or, for unified meshes, the summed |disp_*|."""
    d = json.load(open(os.path.join(HERE, "out", "cyl", region, "live_chunks.json")))
    Ps, Gs, UVs, Ts, Ns, Ms = [], [], [], [], [], []; off = 0
    for name in names:
        c = d[name]["chunks"]
        def arr(k): return np.array([float(x) for x in ",".join(c[k]).split(",") if x != ""])
        P = arr("base").reshape(-1, 3); g = np.zeros(len(P)); Dsum = np.zeros_like(P)
        if "max" in c: g = np.linalg.norm(arr("max").reshape(-1, 3) - P, axis=1)
        else:
            for k in c:
                if k.startswith("idx_"):
                    ix = arr(k).astype(int); dv = arr("disp_" + k[4:]).reshape(-1, 3)
                    np.add.at(Dsum, ix, dv)
        if "max" not in c: g = np.linalg.norm(Dsum, axis=1); P = P + Dsum * 0   # growth = full flex displacement
        Ms.append(P + Dsum if "max" not in c else arr("max").reshape(-1, 3))
        Ps.append(P); Gs.append(g); UVs.append(arr("uv").reshape(-1, 2)); Ts.append(arr("tris").astype(int).reshape(-1, 3) + off)
        Ns.append(arr("nbase").reshape(-1, 3)); off += len(P)
    return np.vstack(Ps), np.concatenate(Gs), np.vstack(UVs), np.vstack(Ts), np.vstack(Ns), np.vstack(Ms)

def vnormals(P, T):
    n = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); vn = np.zeros_like(P)
    for i in range(3): np.add.at(vn, T[:, i], n)
    return vn / (np.linalg.norm(vn, axis=1, keepdims=True) + 1e-9)

def raster(UV, T, val, n=N):
    """barycentric rasterise a per-vertex scalar into an n x n image (UV in 0..1, V down); returns img, mask."""
    img = np.zeros((n, n)); msk = np.zeros((n, n), bool)
    P = UV * n
    for t in T:
        a, b, c = P[t]
        x0, x1 = int(max(min(a[0], b[0], c[0]) - 1, 0)), int(min(max(a[0], b[0], c[0]) + 1, n - 1))
        y0, y1 = int(max(min(a[1], b[1], c[1]) - 1, 0)), int(min(max(a[1], b[1], c[1]) + 1, n - 1))
        if x1 < x0 or y1 < y0: continue
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(d) < 1e-12: continue
        l1 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / d
        l2 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / d
        l3 = 1 - l1 - l2
        inside = (l1 >= -0.01) & (l2 >= -0.01) & (l3 >= -0.01)
        v = l1 * val[t[0]] + l2 * val[t[1]] + l3 * val[t[2]]
        sub = img[y0:y1 + 1, x0:x1 + 1]; sm = msk[y0:y1 + 1, x0:x1 + 1]
        sub[inside] = v[inside]; sm[inside] = True
    return img, msk

def dilate(img, msk, it=16):
    """push island values outward (bleed) so mips / seams never sample black."""
    if msk.all(): return img
    idx = distance_transform_edt(~msk, return_distances=False, return_indices=True)
    return img[tuple(idx)]

def concavity(P, Nrm, T):
    """per-vertex: >0 in creases (vertex sits below the average of its neighbours along its normal)."""
    nv = len(P); acc = np.zeros((nv, 3)); cnt = np.zeros(nv)
    for a, b in [(0, 1), (1, 2), (2, 0)]:
        np.add.at(acc, T[:, a], P[T[:, b]]); np.add.at(cnt, T[:, a], 1)
        np.add.at(acc, T[:, b], P[T[:, a]]); np.add.at(cnt, T[:, b], 1)
    cen = acc / np.maximum(cnt, 1)[:, None]
    nn = Nrm / (np.linalg.norm(Nrm, axis=1, keepdims=True) + 1e-9)
    return ((cen - P) * nn).sum(1)

def soft_noise(seed, size_px, shape):
    rng = np.random.default_rng(seed); w = rng.standard_normal(shape)
    fy = np.fft.fftfreq(shape[0])[:, None]; fx = np.fft.fftfreq(shape[1])[None, :]
    s = size_px / 2.5
    r = np.real(np.fft.ifft2(np.fft.fft2(w) * np.exp(-2 * np.pi ** 2 * s ** 2 * (fx ** 2 + fy ** 2))))
    r -= r.mean(); return r / (np.abs(r).max() + 1e-9)

def veins_iso(seed, W, H, trunks, width, length):
    """height field (H x W) of veins on an ISOTROPIC canvas, periodic in X (around the limb). Trunks run along Y,
    meander, fork 25-45 deg, taper; a vein that meets another joins it and stops."""
    rng = np.random.default_rng(seed); Hh = np.zeros((H, W))
    def stamp(x, y, r, h):
        R = int(r * 1.6) + 2
        xs = np.arange(int(x) - R, int(x) + R + 1); ys = np.arange(int(y) - R, int(y) + R + 1)
        ys = ys[(ys >= 0) & (ys < H)]
        if len(ys) == 0: return
        d2 = ((xs[None, :] - x) ** 2 + (ys[:, None] - y) ** 2) / (r * r)
        prof = (0.5 + 0.5 * np.cos(np.pi * np.clip(np.sqrt(d2), 0, 1))) * h   # rounded tube
        sub = Hh[np.ix_(ys, xs % W)]; Hh[np.ix_(ys, xs % W)] = np.maximum(sub, prof)
    def walk(x, y, ang, L, r, depth):
        steps = int(L); stop = None
        for i in range(steps):
            t = i / steps; env = math.sin(math.pi * min(max(t, 0), 1)) ** 0.6
            rr = max(r * (0.4 + 0.6 * env), 1.6)
            if i > rr * 4:
                ax = x + math.cos(ang) * rr * 2.4; ay = y + math.sin(ang) * rr * 2.4
                if stop is None and 0 <= ay < H and Hh[int(ay), int(ax) % W] > 0.3: stop = i + int(rr * 2.6)
            if stop is not None and i >= stop: break
            stamp(x, y, rr, env)
            ang += rng.normal(0, 0.10)
            pull = 0.03 if depth <= 1 else 0.01
            ang = ang * (1 - pull) + (math.pi / 2 if math.sin(ang) >= 0 else -math.pi / 2) * pull
            x += math.cos(ang); y += math.sin(ang)
            if depth < 2 and steps * 0.2 < i < steps * 0.75 and rng.random() < 0.02:
                side = rng.choice([-1, 1])
                walk(x, y, ang + side * rng.uniform(0.45, 0.8), L * rng.uniform(0.35, 0.6), max(rr * 0.5, 1.6), depth + 1)
    for k in range(trunks):
        walk((k + rng.uniform(0.2, 0.8)) * W / trunks, rng.uniform(-0.2, 0.6) * H,
             math.pi / 2 + rng.normal(0, 0.25), length * rng.uniform(0.7, 1.3), width * rng.uniform(0.8, 1.2), 1)
    return gaussian_filter(Hh, 1.0, mode="wrap")

def normal_from_height(h, strength):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5 * strength
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5 * strength
    n = np.stack([-gx, gy, np.ones_like(h)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
    return n

def hexrgb(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)

LOOKS = {
    # Frost Titan: glacier ice. Deep blue creases -> pale icy peaks (contrast >= OLD), dark-navy raised veins with a wet
    # rim, glossy peaks / matte frosty creases. SA tint B8D8FF stays (Config.Alters), so colours are divided by it.
    "frosttitan": dict(tint="B8D8FF", deep="06205E", mid="2F7BD6", high="E4F6FF", vein="8FE6FF", vein_col=0.45, glow="5CC8FF",
                       rough_peak=0.06, rough_crease=0.5, rough_vein=0.04, frost=0.0, vein_relief=7.0, form_relief=2.0,
                       seed=71),
}
REG = {  # per region: live mesh used for the bake, physical circumference/length (part units), vein settings
    "forearm": dict(live="RightLowerArm__Forearms", circ=2.6, length=0.9, trunks=7, width=10.0, vlen=440),
    "calf":    dict(live="RightLowerLeg__Calves", circ=2.6, length=0.9, trunks=6, width=9.0, vlen=440),
    # multi-piece / unified regions (cyl2.py): circ/length measured from the mesh
    "thigh":   dict(pieces=["RightUpperLeg__Quads", "RightUpperLeg__Hamstrings", "RightUpperLeg__Glutes"], trunks=5, width=9.0, vlen=440),
    "waist":   dict(obj="LIVE__Waist.obj", trunks=3, width=7.0, vlen=300, gw=0.0, cw=0.7, blur=20, bias=0.15),
    "torso":   dict(npz=True, trunks=4, width=8.0, vlen=300, gw=0.6, cw=0.6, blur=26, bias=0.2),
    "upperarm": dict(pieces=["RightUpperArm__Unified"], trunks=5, width=10.0, vlen=440, gw=0.6, cw=0.6, blur=30, bias=0.22),
}

def build(look, region):
    L = LOOKS[look]; R = REG[region]
    if R.get("obj"):
        import waist as wz
        rect = wz.RECT
        L_ = open(os.path.join(HERE, "out", "cyl", region, R["obj"])).read().splitlines()
        P = np.array([[float(x) for x in l.split()[1:]] for l in L_ if l.startswith("v ")])
        UV = np.array([[float(x) for x in l.split()[1:]] for l in L_ if l.startswith("vt")]); UV[:, 1] = 1 - UV[:, 1]
        T = np.array([[int(c.split("/")[0]) - 1 for c in l.split()[1:]] for l in L_ if l.startswith("f ")])
        grow = np.zeros(len(P)); PM = P
        a, b = np.ptp(P[:, 0]) / 2, np.ptp(P[:, 2]) / 2
        R = dict(R, circ=math.pi * (3 * (a + b) - math.sqrt((3 * a + b) * (a + 3 * b))), length=np.ptp(P[:, 1]))
    elif R.get("npz"):
        import torso as tz
        rect = tz.RECT
        d = np.load(os.path.join(HERE, "out", "cyl", region, "mesh.npz"))
        P0, T0, D0 = d["P"], d["T"], d["D"]; PM0 = P0 + D0
        # per-corner (the torso keeps seam / wide faces as own-corner faces): every corner is its own raster vertex
        UV = d["UC"].reshape(-1, 2); T = np.arange(len(UV)).reshape(-1, 3)
        P = P0[T0].reshape(-1, 3); PM = PM0[T0].reshape(-1, 3)
        grow = d["G"][T0].reshape(-1)          # each muscle normalised on its own (pecs/abs peak like the lats)
        NB = None
        a, b = np.ptp(PM0[:, 0]) / 2, np.ptp(PM0[:, 2]) / 2
        R = dict(R, circ=math.pi * (3 * (a + b) - math.sqrt((3 * a + b) * (a + 3 * b))), length=np.ptp(PM0[:, 1]))
        conc_v = concavity(PM0, vnormals(PM0, T0), T0)
    elif "pieces" in R:
        import cyl2
        rect = cyl2.REG2[region]["rect"]
        P, grow, UV, T, NB, PM = live_multi(region, R["pieces"])
        c = P - P.mean(0); R = dict(R, circ=2 * math.pi * np.median(np.hypot(c[:, 0], c[:, 2])), length=np.ptp(P[:, 1]))
    else:
        rect = cu.CYL[region]["rect"]
        P, M, UV, T, NB = live_mesh(region, R["live"])
        grow = np.linalg.norm(M - P, axis=1); PM = P
    # creases from the FLEXED shape (that is where the muscle forms are); normals from it too
    conc = conc_v[T0].reshape(-1) if R.get("npz") else concavity(P, vnormals(P, T), T) if R.get("obj") else concavity(PM, vnormals(PM, T) if "pieces" in R else NB, T)
    g_img, msk = raster(UV, T, grow); c_img, _ = raster(UV, T, conc)
    g_img = dilate(g_img, msk); c_img = dilate(c_img, msk)
    # island pixel box
    x0, y0, x1, y1 = int(rect[0] * N), int(rect[1] * N), int(rect[2] * N), int(rect[3] * N)
    pw = int(round((x1 - x0) * cu.PERIOD))         # px for one full turn
    ph = y1 - y0
    # peak field: growth (normalised) minus creases, smoothed a bit (no polygon edges)
    gi = g_img[y0:y1, x0:x1]; ci = c_img[y0:y1, x0:x1]
    gi = (gi - np.percentile(gi, 3)) / (np.percentile(gi, 97) - np.percentile(gi, 3) + 1e-9) if np.ptp(gi) > 0 else gi
    ci = gaussian_filter(ci, 6); ci = ci / (np.percentile(np.abs(ci), 97) + 1e-9)
    gw, cw, bl = R.get("gw", 0.85), R.get("cw", 0.35), R.get("blur", 22)
    peak = np.clip(gaussian_filter(gi, bl) * gw - gaussian_filter(ci, 12) * cw + R.get("bias", 0.1), 0, 1)   # geometry only, smooth
    peak = peak * peak * (3 - 2 * peak)
    # veins: isotropic canvas = circumference x length (in px of the turn), then stretched to the island height
    Hiso = int(pw * R["length"] / R["circ"])
    Vi = veins_iso(L["seed"], pw, Hiso, R["trunks"], R["width"], R["vlen"] * Hiso / 400)
    Vi = np.array(Image.fromarray((Vi * 65535).astype(np.uint16)).resize((pw, ph), Image.BICUBIC)) / 65535.0
    V = np.zeros((ph, x1 - x0))
    for ox in range(0, x1 - x0, pw):                # periodic around the limb (the seam copies spill past one turn)
        w = min(pw, x1 - x0 - ox); V[:, ox:ox + w] = Vi[:, :w]
    V = np.clip(V, 0, 1)
    # veins sit on the muscle, fade on tendons near the ends a little
    V *= np.clip(0.55 + 0.6 * peak, 0, 1)
    # colour
    tint = hexrgb(L["tint"]) / 255
    deep, mid, high, vcol = (hexrgb(L[k]) / tint for k in ("deep", "mid", "high", "vein"))
    t = peak[..., None]
    col = np.where(t < 0.5, deep + (mid - deep) * (t / 0.5), mid + (high - mid) * ((t - 0.5) / 0.5))
    fr = np.zeros_like(peak)   # no noise patches (founder 8 Dec)
    col = col * (1 - fr[..., None]) + (np.array([235, 247, 255]) / tint) * fr[..., None]
    glow = np.clip(gaussian_filter(V, 6) * 1.3, 0, 1)   # faint subsurface glow round each vein
    col = col + (hexrgb(L['glow']) / tint - col) * (0.25 * glow[..., None])
    vm = V * L["vein_col"]; col = col * (1 - vm[..., None]) + vcol * vm[..., None]
    col = np.clip(col, 0, 255)
    rough = L["rough_crease"] * (1 - peak) + L["rough_peak"] * peak
    rough = rough * (1 - V) + L["rough_vein"] * V + fr * 0.35
    rough = np.clip(rough, 0.02, 1)
    # normal: veins (sharp) + soft form from the peak field + faint ice grain
    grain = 0.0
    h = V * L["vein_relief"] + gaussian_filter(peak, 8) * L["form_relief"] * 4 + grain
    nrm = normal_from_height(h, 1.0)
    # write into the 1024 atlas (rest of the atlas left neutral)
    outd = os.path.join(HERE, "maps", look); os.makedirs(outd, exist_ok=True)
    C = np.zeros((N, N, 3)); C[...] = mid; Rg = np.full((N, N), 0.4); Nm = np.zeros((N, N, 3)); Nm[...] = (0, 0, 1)
    C[y0:y1, x0:x1] = col; Rg[y0:y1, x0:x1] = rough; Nm[y0:y1, x0:x1] = nrm
    Image.fromarray(C.round().astype(np.uint8)).save(os.path.join(outd, f"{region}_color.png"))
    Image.fromarray(((Nm * 0.5 + 0.5) * 255).round().astype(np.uint8)).save(os.path.join(outd, f"{region}_normal.png"))
    Image.fromarray((Rg * 255).round().astype(np.uint8), "L").save(os.path.join(outd, f"{region}_rough.png"))
    # preview (fake light) of the island
    Ld = np.array([-0.4, 0.5, 0.77]); Ld /= np.linalg.norm(Ld)
    lam = np.clip((nrm * Ld).sum(-1), 0, 1); spec = np.clip(nrm[..., 2], 0, 1) ** 60 * (1 - rough) * 255
    lit = np.clip(col * tint * (0.3 + 0.7 * lam[..., None]) + 0.6 * spec[..., None], 0, 255)
    Image.fromarray(lit.round().astype(np.uint8)).save(os.path.join(outd, f"preview_{region}.png"))
    print(look, region, "island", (x0, y0, x1, y1), "turn px", pw, "veins canvas", (pw, Hiso))

if __name__ == "__main__":
    build(sys.argv[1] if len(sys.argv) > 1 else "frosttitan", sys.argv[2] if len(sys.argv) > 2 else "forearm")
