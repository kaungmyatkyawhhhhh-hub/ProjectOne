"""Exhaust pipe points for shared/ExhaustTips.lua, measured from the offline car models. No Studio.
   python tools/exhaust/tips_offline.py look <id> ...      the rear of each car from behind with numbered round loose pieces (candidates), one picture per car + the list
   python tools/exhaust/tips_offline.py measure            the middle and outer end of every pipe in SEEDS / SIDE -> tools/exhaust/new_tips.lua
   python tools/exhaust/tips_offline.py fixed              the same for FIXED (old rows that missed, CLA 45) -> tools/exhaust/fixed_tips.lua; then: check fixed
   python tools/exhaust/tips_offline.py check              new_tips.lua and the old rows as crosses on the cars -> build/exhaust/*.jpg (contact sheets)
Car space: x right, y up, z back, in car studs (3 = 1 m). A point = { across, up, in } / length of the box the game reads (Driving.exhaustTips): every visible part of the
model with its doors and wheels; middle of its width, its lowest and its rear-most side."""
import json, os, re, sys
import numpy as np
from numba import njit
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE+"/../..")
sys.path[:0] = [ROOT+"/tools/cars"]
NEW4 = ("bentz_cla45", "bentz_cls63s", "bentz_g63", "lexis_lx570", "bnw_m3_f80")
OUT = ROOT+"/build/exhaust"; WORK = os.environ.get("TIPS_WORK", OUT)


# where the pipes are, picked by eye from the "look" pictures: { across, up }; refine() finds the middle and the outer end of each
SEEDS = {
    "astin_dbx": [(-0.1553, 0.0994), (-0.1321, 0.0994), (0.1317, 0.0994), (0.1557, 0.0994)],
    "bentlee_contgt": [(-0.1155, 0.0804), (0.1155, 0.0804)],
    "bentz_cls63s": [(-0.1361, 0.0703), (-0.11, 0.0695), (0.1088, 0.0695), (0.1357, 0.0703)],
    "bentz_sl65bs": [(-0.1247, 0.0539), (-0.1026, 0.0539), (0.1026, 0.0539), (0.1247, 0.0539)],
    "bnw_330i_g20": [(-0.1157, 0.0664), (0.1182, 0.0664)],
    "bnw_m3_e92": [(-0.0697, 0.0731), (-0.0515, 0.0731), (0.0515, 0.0731), (0.0697, 0.0731)],
    "bnw_m4_f82": [(-0.0776, 0.066), (-0.0563, 0.066), (0.0563, 0.066), (0.0776, 0.066)],
    "bnw_m5_e60": [(-0.1126, 0.0546), (-0.094, 0.0541), (0.094, 0.0538), (0.1126, 0.0545)],
    "bnw_m5_f90": [(-0.117, 0.0676), (-0.0978, 0.0676), (0.0978, 0.0676), (0.117, 0.0676)],
    "bugotti_chiron": [(-0.0345, 0.067), (-0.0146, 0.067), (0.0144, 0.067), (0.0347, 0.067)],
    "bugotti_chiron_pursport": [(-0.034, 0.0615), (-0.0132, 0.0615), (0.0144, 0.0615), (0.034, 0.0615)],
    "bugotti_chiron_supersport": [(-0.0911, 0.0853), (-0.0911, 0.0629), (0.0911, 0.0629), (0.0912, 0.0853)],
    "dearb_focus_rs": [(-0.0913, 0.0691), (0.0912, 0.0691)],
    "lambrini_urusp": [(-0.1592, 0.0616), (-0.1361, 0.0616), (0.1369, 0.0616), (0.1604, 0.0616)],
    "lexis_lfa": [(-0.0151, 0.0722), (0.0151, 0.0722), (-0.0, 0.0531)],
    "lexis_lfa_circuit": [(-0.015, 0.0733), (0.015, 0.0733), (-0.0, 0.0542)],
    "lexis_lx570": [(-0.0919, 0.0721)],
    "nisun_350z": [(-0.092, 0.062), (0.092, 0.062)],
    "nisun_gtr": [(-0.1516, 0.0772), (-0.1212, 0.0749), (0.1212, 0.0749), (0.1516, 0.0772)],
    "nisun_r34": [(-0.0985, 0.0765), (-0.0754, 0.0765)],
    "pleiad_gc8": [(-0.0797, 0.058)],
    "pleiad_gdb": [(-0.0806, 0.0689)],
    "pleiad_zc6": [(-0.1048, 0.0673), (0.1048, 0.0673)],
    "ronin_cp9a": [(-0.1078, 0.0834)],
    "ronin_cp9a_champ": [(-0.1135, 0.0803)],
    "ronin_ct9a": [(0.109, 0.0609)],
    "ronin_cz4a": [(-0.0923, 0.0706), (0.0923, 0.0706)],
    "toyoka_ae86": [(-0.1029, 0.0705)],
    "toyoka_chaser": [(-0.0876, 0.0439)],
    "toyoka_supra_mk4": [(-0.1171, 0.0701)],
}
# (28 Dec, second round) the old rows that missed their pipes, and the CLA 45 -> fixed_tips.lua
FIXED = {
    "audy_r8": [(-.1568, .0786), (-.1404, .0796), (.1441, .0794), (.1601, .0786)],
    "audy_r8_4s": [(-.162, .0654), (-.1378, .065), (.1403, .065), (.1648, .0654)],
    "audy_r8_lw": [(-.152, .0769), (.152, .0769)],
    "bentz_cla45": [(-.1318, .0626), (-.1152, .0645), (.1152, .0645), (.1318, .0626)],
    "lambrini_huracan": [(-.0788, .1254), (.0788, .1254)],
    "lambrini_lp560": [(-.1509, .0842), (-.1255, .0864), (.1255, .0864), (.151, .0845)],
    "lambrini_lp700": [(-.0259, .0683), (-.0101, .0683), (.0099, .0683), (.0259, .0683)],
    "lambrini_performante": [(-.0784, .1291), (.0784, .1291)],
    "lambrini_revuelto": [(-.0424, .1594), (-.0242, .1594), (.024, .1594), (.042, .1594)],
    "lambrini_sterrato": [(-.0783, .1389), (.0783, .1389)],
    "lambrini_sto": [(-.0779, .129), (.0779, .129)],
    "lambrini_svj": [(-.0568, .118), (.0568, .118)],
    "lambrini_svj63": [(-.055, .1173), (.055, .1173)],
}
BY_EYE = ("audy_r8_4s", "lambrini_lp560")  # refine() finds a step inside these: the seed itself is the middle
SIDE = {"bentz_g63": [(.387, .0625, -1), (.417, .0625, -1), (.387, .0625, 1), (.417, .0625, 1)]}  # pipes out of the side: { in, up, side }


END = {"nisun_gtr": (.0275, .0192, .0192, .0275), "audy_r8": (.0249,)*4, "audy_r8_4s": (.0212, .0121, .0121, .0212), "audy_r8_lw": (.0284,)*2, "lambrini_lp560": (.0144, .0095, .0095, .0144)}  # the wide outer tip ends before the narrow pipe that refine() finds in it
NOTE = {"bentz_cla45": "from build/new4, not in the game yet", "bentz_g63": "pipes out of the SIDE in front of the rear wheels: 4th value -1 = left, 1 = right", "nisun_gtr": "also the R35 Zenith (same body)", "bentz_cls63s": "from build/new4, not in the game yet",
        "lexis_lx570": "from build/new4, not in the game yet", "bugotti_chiron": "the four in the middle; two small ones under them left out", "bugotti_chiron_pursport": "the four in the middle; two small ones beside them left out"}


def write(M, name="new"):
    L = ["-- Exhaust pipe points for ExhaustTips.CARS: { across, up, in } as a share of the skin's length (the same box as Driving.exhaustTips: with doors and wheels).",
         "-- Made by tools/exhaust/tips_offline.py from the offline models, every point looked at: build/exhaust/%s_rear_*.jpg and %s_close_*.jpg" % (name, name), "return {"]
    for c, R in M.items():
        for i, z in enumerate(END.get(c, ())): R[i][2] = z
        L.append("\t%s = { %s },%s" % (c, ", ".join("{ "+", ".join([("%.4f" % (x+0.)).replace("-0.0000", "0.0000") for x in r[:3]]+[str(x) for x in r[3:]])+" }" for r in R), " -- "+NOTE[c] if c in NOTE else ""))
    open(HERE+"/%s_tips.lua" % name, "w", encoding="utf-8", newline="\n").write("\n".join(L+["}"])+"\n")


def heights(place=ROOT+"/build/rescue/rescue_27dec_1954.rbxl"):
    """the height of every car model in the place, in metres, WITH its wheels (the lists in build/repair/parts have none, and the game measures from the tyres up); kept in build/exhaust/heights.json"""
    f = OUT+"/heights.json"
    if not os.path.exists(f):
        sys.path[:0] = [ROOT+"/tools"]; import rbxl_read; B = {}; J = {}
        def turn(t):
            if not isinstance(t, int): return np.array(t).reshape(3, 3)
            e = lambda k: np.eye(3)[k % 3]*(1 if k < 3 else -1); x, y = e((t-1)//6), e((t-1) % 6); return np.stack([x, y, np.cross(x, y)], 1)
        for r in rbxl_read.read(place, "MeshPart", {"size", "CFrame", "Transparency"}):
            if "/CarModels/" not in r["path"] or r.get("Transparency", 0) >= .98 or r["path"].split("/")[-1].startswith(("LampFx", "Mark")): continue
            k = r["path"].split("/CarModels/")[1].split("/")[0]; h = np.abs(turn(r["CFrame"][1]))@(np.array(r["size"])/2); p = np.array(r["CFrame"][0]); b = B.setdefault(k, [p-h, p+h]); b[0] = np.minimum(b[0], p-h); b[1] = np.maximum(b[1], p+h)
        for k, (a, b) in B.items(): J[k] = [round(float(x), 5) for x in b-a]
        os.makedirs(OUT, exist_ok=True); json.dump(J, open(f, "w"))
    return json.load(open(f))


def car(cid):
    """-> triangles (n,3,3), colour per triangle, part number, part names, box lo, hi"""
    if cid in NEW4:
        Z = np.load(ROOT+"/build/new4/%s/car.npz" % cid); names = sorted({k.rsplit("/", 1)[0] for k in Z.files})
        base = lambda n: re.sub(r"\.\d+$", "", n.split("__")[-1]); game = [n for n in names if n.startswith("game/")]; have = {base(n[5:]) for n in game}
        use = game+[n for n in names if n.startswith("src/") and base(n[4:].split(":")[0]) not in have]
        P = [np.stack([-Z[n+"/p"][..., 0], Z[n+"/p"][..., 2], Z[n+"/p"][..., 1]], -1)*3. for n in use]; q = np.concatenate([p.reshape(-1, 3) for n, p in zip(use, P) if "LampFx" not in n])
        lo, hi = q.min(0), q.max(0); lo[1] = 0  # (its wheels are not in the file: z = 0 is the road)
        tone = lambda n: (150, 60, 50) if "Red" in n else (205, 205, 210) if "Chrome" in n or "Exhaust" in n else (120, 150, 190) if "Paint" in n else (70, 70, 74)
        col = np.concatenate([np.full((len(p), 3), tone(n), float) for n, p in zip(use, P)])
        return np.concatenate(P).astype("f8"), col, np.repeat(np.arange(len(P)), [len(p) for p in P]), use, lo, hi
    import carfix_geo as geo
    c = geo.load(cid, lambda *a: None); lo, hi = np.full(3, 9e9), np.full(3, -9e9); T, C, W, N = [], [], [], []
    for q in c["parts"]:
        if q["transparency"] >= 1 or q["name"].startswith(("LampFx", "Mark")) or q["name"] == "Hinge": continue
        a, h = np.array(q["at"]), np.array(q["size"])/2; lo, hi = np.minimum(lo, a-h), np.maximum(hi, a+h)
        if q["n"]: T.append(c["P"][q["first"]:q["first"]+q["n"]]); f = np.array(q["flat"])*255; C.append(np.tile(f, (q["n"], 1))); W.append(np.full(q["n"], len(N)))
        N.append(q["name"])
    H = heights(); d = H.get(cid+"@doors") or H[cid]; k = (hi[2]-lo[2])/max(d[0], d[2]); lo[1] = min(lo[1], hi[1]-d[1]*k)  # down to the tyres
    if abs(k-3) > .02: print("  length differs from the place:", cid, round(k, 3))
    return np.concatenate(T).astype("f8"), np.concatenate(C), np.concatenate(W), N, lo, hi


@njit(cache=True)
def _fill(P, C, X0, Y1, s, w, h, Z, I):
    """straight from behind: the nearest (largest z) triangle wins"""
    for t in range(len(P)):
        x = (P[t, :, 0]-X0)*s; y = (Y1-P[t, :, 1])*s; z = P[t, :, 2]
        a = max(0, int(np.floor(x.min()))); b = min(w-1, int(np.ceil(x.max()))); c = max(0, int(np.floor(y.min()))); d = min(h-1, int(np.ceil(y.max())))
        if a > b or c > d: continue
        D = (x[1]-x[0])*(y[2]-y[0])-(x[2]-x[0])*(y[1]-y[0])
        if abs(D) < 1e-9: continue
        for j in range(c, d+1):
            for i in range(a, b+1):
                u = ((x[1]-i-.5)*(y[2]-j-.5)-(x[2]-i-.5)*(y[1]-j-.5))/D; v = ((x[2]-i-.5)*(y[0]-j-.5)-(x[0]-i-.5)*(y[2]-j-.5))/D; k = 1-u-v
                if u < -1e-6 or v < -1e-6 or k < -1e-6: continue
                q = u*z[0]+v*z[1]+k*z[2]
                if q > Z[j, i]: Z[j, i] = q; I[j, i] = C[t]


def picture(T, col, x0, x1, y0, y1, px, zmax, side=0):
    """rear view (side = -1 / 1: from the left / right); light from above behind, darker the deeper it lies"""
    if side: T = np.stack([-side*T[..., 2], T[..., 1], side*T[..., 0]], -1)
    s = px/(x1-x0); h = int((y1-y0)*s); n = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12); n *= np.where(n[:, 2:] < 0, -1, 1)
    l = .35+.65*np.clip(n@np.array([.35, .6, .72]), 0, 1); c = (45+col*.8)*l[:, None]; Z = np.full((h, px), -9e9); I = np.full((h, px, 3), 235.)
    k = (T[..., 0].max(1) > x0) & (T[..., 0].min(1) < x1) & (T[..., 1].max(1) > y0) & (T[..., 1].min(1) < y1); _fill(T[k], c[k], x0, y1, s, px, h, Z, I)
    I = np.where((Z > -9e8)[..., None], I*np.clip(1-(zmax-Z)[..., None]/4.5, .12, 1), I)
    return Image.fromarray(I.clip(0, 255).astype("u1")), s, Z


def round_pieces(T, W, N, lo, hi):
    """loose pieces low at the rear that look like the end of a pipe: rows of x, y, rear end, width, height, depth, faces, part"""
    import carfix_geo as geo
    L = hi[2]-lo[2]; k = (T[..., 2].max(1) > hi[2]-.16*L) & (T[..., 1].min(1) < lo[1]+.2*L); T, W = T[k], W[k]; out = []
    for w in np.unique(W):
        t = T[W == w]
        if N[w].startswith(("SeeThrough", "Wheel")): continue
        i = geo.islands(t); m = i.max()+1; a, b = np.full((m, 3), 9e9), np.full((m, 3), -9e9); np.minimum.at(a, i, t.min(1)); np.maximum.at(b, i, t.max(1)); n = np.bincount(i); d = (b-a)/3; c = (a+b)/2
        ok = (d[:, 0] > .035) & (d[:, 0] < .26) & (d[:, 1] > .035) & (d[:, 1] < .2) & (d[:, 0] < 3*d[:, 1]) & (d[:, 1] < 1.8*d[:, 0]) & (n >= 16) & (d[:, 2] > .008)
        for j in np.where(ok)[0]:
            q = t[i == j].reshape(-1, 3); e = np.hypot((q[:, 0]-c[j, 0])/(d[j, 0]*1.5), (q[:, 1]-c[j, 1])/(d[j, 1]*1.5)); inner = np.quantile(e, .02)
            if e.max() > 1.25: continue  # (corners outside the oval: a box, not a pipe)
            out.append((c[j, 0], c[j, 1], b[j, 2], *d[j], int(n[j]), N[w], round(float(inner), 2)))
    return sorted(out)


def frame(cid, extra=()):
    T, col, W, N, lo, hi = car(cid); L = hi[2]-lo[2]; return T, col, W, N, lo, hi, L


def refine(T, mid, lo, hi, L, a, u, side=0, reach=.11):
    """the rim round a point inside a pipe: on 72 rays the first place where the surface stops coming towards the viewer -> middle across (side pipes: along), middle up, outer end; sizes in metres"""
    if side: T = np.stack([-side*T[..., 2], T[..., 1], side*T[..., 0]], -1)
    x, y = a, u; R = reach*3
    im, s, Z = picture(T, np.zeros((len(T), 3)), x-1.6*R, x+1.6*R, y-1.6*R, y+1.6*R, 640, 0); c0 = 320.
    for _ in range(4):
        cx, cy = 320+(x-a)*s, 320-(y-u)*s; P = []
        for t in np.linspace(0, 2*np.pi, 72, endpoint=False):
            r = np.arange(0, R*s); i = np.clip((cx+r*np.cos(t)).astype(int), 0, 639); j = np.clip((cy-r*np.sin(t)).astype(int), 0, 639); z = Z[j, i]; low = np.minimum.accumulate(z); w = int(.012*3*s)
            for k in range(3, len(r)-w):
                if z[k]-low[k] > .03 and z[k+1:k+w].max() < z[k]+.004: P.append((r[k]*np.cos(t)/s, r[k]*np.sin(t)/s, z[k])); break
        if len(P) < 12: return x, y, None, 0, 0, len(P)
        P = np.array(P); d = np.hypot(P[:, 0], P[:, 1]); P = P[d < 1.8*np.median(d)]; q = np.percentile(P, [4, 96], 0); x += (q[0, 0]+q[1, 0])/2; y += (q[0, 1]+q[1, 1])/2
    return x, y, float(np.median(P[:, 2])), (q[1, 0]-q[0, 0])/3, (q[1, 1]-q[0, 1])/3, len(P)


def measure(cid):
    T, col, W, N, lo, hi, L = frame(cid); mid = (lo[0]+hi[0])/2; out = []
    for a, u in {**SEEDS, **FIXED}.get(cid, []):
        x, y, z, w, h, n = refine(T, mid, lo, hi, L, mid+a*L, lo[1]+u*L)
        if cid in BY_EYE: x, y = mid+a*L, lo[1]+u*L
        out.append([(x-mid)/L, (y-lo[1])/L, (hi[2]-z)/L if z is not None else None])
        print("  %-26s seed %.4f %.4f -> %.4f %.4f %s  %.3f x %.3f m, %d rays" % (cid, a, u, *out[-1][:2], z and round(out[-1][2], 4), w, h, n))
    for i, u, side in SIDE.get(cid, []):
        x, y, z, w, h, n = refine(T, mid, lo, hi, L, -side*(hi[2]-i*L), lo[1]+u*L, side); out.append([(side*z-mid)/L, (y-lo[1])/L, (hi[2]+side*x)/L, side])
        print("  %-26s side %d in %.4f up %.4f -> across %.4f up %.4f in %.4f  %.3f x %.3f m, %d rays" % (cid, side, i, u, *out[-1][:3], w, h, n))
    return out


def tiles(cid, rows, px=300, r=.13):
    """each point close up (0.26 m wide), a cross at the point; side pipes from the side"""
    T, col, W, N, lo, hi, L = frame(cid); mid = (lo[0]+hi[0])/2; S = Image.new("RGB", (px*4+12, px+18), "white"); D = ImageDraw.Draw(S)
    for n, p in enumerate(rows[:4]):
        side = p[3] if len(p) > 3 else 0; x, y = (-side*(hi[2]-p[2]*L) if side else mid+p[0]*L), lo[1]+p[1]*L; z = side*(mid+p[0]*L) if side else hi[2]-p[2]*L
        im, s, Z = picture(T, col, x-r*3, x+r*3, y-r*3, y+r*3, px, z+.1, side); d = ImageDraw.Draw(im); c = px//2; d.line((c-14, c, c+14, c), fill=(0, 255, 60), width=2); d.line((c, c-14, c, c+14), fill=(255, 0, 200), width=2); S.paste(im, (n*(px+4), 18))
        near = Z[max(0, c-60):c+60, c-60:c+60].max(); D.text((n*(px+4)+130, 3), "%.4f %.4f %.4f" % tuple(p[:3])+"  rim %+.0f mm" % ((near-z)/3*1000), fill=(0, 0, 0))
    D.text((3, 3), cid, fill=(200, 0, 0)); return S


def rows_of(path):
    s = open(path, encoding="utf-8").read(); return {k: [[float(x) for x in q.split(",")] for q in re.findall(r"\{ ([-\d., ]+?) \}", v)] for k, v in re.findall(r"^\s*(\w+) = \{ (\{.*\}) \}", s, re.M)}


def rear(cid, rows, px=960):
    """the whole rear from behind (side pipes: from both sides) with a cross at every point"""
    T, col, W, N, lo, hi, L = frame(cid); mid = (lo[0]+hi[0])/2; w = (hi[0]-lo[0])/2*.92; ims = []
    for side in sorted({p[3] if len(p) > 3 else 0 for p in rows}):
        x0, x1 = (mid-w, mid+w) if not side else (-hi[2], -hi[2]+2.6*w) if side == 1 else (hi[2]-2.6*w, hi[2])
        im, s, Z = picture(T, col, x0, x1, lo[1], lo[1]+.17*L, px, max(hi[2], 0) if not side else max(side*lo[0], side*hi[0]), side); d = ImageDraw.Draw(im)
        for p in rows:
            if (p[3] if len(p) > 3 else 0) != side: continue
            x = ((-side*(hi[2]-p[2]*L) if side else mid+p[0]*L)-x0)*s; y = (.17-p[1])*L*s; d.line((x-9, y, x+9, y), fill=(0, 255, 60), width=2); d.line((x, y-9, x, y+9), fill=(255, 0, 200), width=2)
        d.text((5, 5), cid+{0: "", 1: "  from the right", -1: "  from the left"}[side], fill=(255, 0, 0)); ims.append(im)
    return ims


def sheets(ims, name, cols, most):
    for k in range(0, len(ims), cols*most):
        q = ims[k:k+cols*most]; h = [max(i.height for i in q[r:r+cols])+6 for r in range(0, len(q), cols)]; w = max(i.width for i in q)+6; S = Image.new("RGB", (w*cols, sum(h)), "white")
        for i, im in enumerate(q): S.paste(im, (i % cols*w, sum(h[:i//cols])))
        S.save(OUT+"/%s_%d.jpg" % (name, k//(cols*most)+1), quality=88)


def look(cid):
    T, col, W, N, lo, hi, L = frame(cid); mid = (lo[0]+hi[0])/2; w = (hi[0]-lo[0])/2*.92; im, s, Z = picture(T, col, mid-w, mid+w, lo[1], lo[1]+.23*L, 1500, hi[2]); d = ImageDraw.Draw(im); R = round_pieces(T, W, N, lo, hi)
    print("%s  length %.3f  box %s %s" % (cid, L, lo.round(3), hi.round(3)))
    bare = im.copy()
    for i, r in enumerate(R):
        x, y = (r[0]-mid+w)*s, (lo[1]+.23*L-r[1])*s; a, b = r[3]*1.5*s, r[4]*1.5*s; d.ellipse((x-a, y-b, x+a, y+b), outline=(0, 230, 255)); d.text((x-4, y-5), str(i), fill=(255, 255, 0))
        print("  %2d  {%.4f, %.4f, %.4f}  %.3f x %.3f x %.3f m  faces %d  inner %.2f  %s" % (i, (r[0]-mid)/L, (r[1]-lo[1])/L, (hi[2]-r[2])/L, r[3], r[4], r[5], r[6], r[8], r[7]))
    o = Image.new("RGB", (im.width, im.height*2+24), "white"); o.paste(bare, (0, 24)); o.paste(im, (0, 24+im.height)); ImageDraw.Draw(o).text((5, 5), cid, fill=(0, 0, 0)); o.save(WORK+"/look_%s.png" % cid)


if __name__ == "__main__":
    os.makedirs(WORK, exist_ok=True); os.makedirs(OUT, exist_ok=True)
    if sys.argv[1] == "look":
        for c in sys.argv[2:]: look(c)
    if sys.argv[1] == "measure": write({c: measure(c) for c in sorted({*SEEDS, *SIDE})})
    if sys.argv[1] == "fixed": write({c: measure(c) for c in FIXED}, "fixed")
    if sys.argv[1] == "check":
        for name, R in (("new", rows_of(HERE+"/new_tips.lua")), ("fixed", rows_of(HERE+"/fixed_tips.lua")), ("old", rows_of(ROOT+"/src/shared/ExhaustTips.lua"))):
            if len(sys.argv) > 2 and sys.argv[2] != name: continue
            sheets([i for c in R for i in rear(c, R[c])], name+"_rear", 2, 4); sheets([tiles(c, R[c]) for c in R], name+"_close", 2, 5)
