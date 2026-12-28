"""Exhaust pipe points for shared/ExhaustTips.lua, measured from the offline car models. No Studio.
   python tools/exhaust/tips_offline.py look <id> ...      the rear of each car from behind with numbered round loose pieces (candidates), one picture per car + the list
   python tools/exhaust/tips_offline.py check              new_tips.lua and the old rows as crosses on the cars -> build/exhaust/*.jpg (contact sheets)
Car space: x right, y up, z back, in car studs (3 = 1 m). A point = { across, up, in } / length of the box the game reads (Driving.exhaustTips): every visible part of the
model with its doors and wheels; middle of its width, its lowest and its rear-most side."""
import json, os, re, sys
import numpy as np
from numba import njit
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE+"/../..")
sys.path[:0] = [ROOT+"/tools/cars"]
NEW4 = ("bentz_cls63s", "bentz_g63", "lexis_lx570")
OUT = ROOT+"/build/exhaust"; WORK = os.environ.get("TIPS_WORK", OUT)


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
