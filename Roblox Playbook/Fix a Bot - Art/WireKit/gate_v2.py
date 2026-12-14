"""Gate for wire kit v2: each part's triangles drawn ortho at the sheet's pixel scale, centred on the
traced part, vs the sheet's own silhouette of that part (IoU >= 0.90). Jack: top view vs the TOP VIEW
panel, plus the red collar region. Writes gate/<part>.png = SHEET | RENDER | DIFF and gate/gate_v2.json."""
import json, numpy as np, cv2
sh = cv2.imread("sheet_exploded_v1.png"); H, W = sh.shape[:2]
T = json.load(open("trace.json")); D = json.load(open("tris_v2.json")); S = json.load(open("build_spec.json"))
b, g, r = [sh[..., i].astype(int) for i in range(3)]
bgm = (r > 200) & (b > 200) & (g < 90)
n, lab, st, _ = cv2.connectedComponentsWithStats((~bgm).astype(np.uint8), 8)
def sheet_mask(name):
    x, y, w, h = T[name]["bbox"]
    i = np.bincount(lab[y:y + h, x:x + w].ravel()[lab[y:y + h, x:x + w].ravel() > 0]).argmax()
    m = (lab == i).astype(np.uint8)
    c, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    f = np.zeros_like(m); cv2.drawContours(f, c, -1, 1, -1)
    if name in RINGS:   # rings keep their see-through hole
        f &= (~bgm).astype(np.uint8)
    f = cv2.morphologyEx(f, cv2.MORPH_OPEN, np.ones((7, 7), np.uint8))  # drop the dashed alignment lines
    return f.astype(bool), (x, y, w, h)
RINGS = ("Grommet",)
L = np.array([0.35, -0.75, 0.55]); L /= np.linalg.norm(L)
def draw(names, proj, depth):
    img = np.zeros((H, W, 3), np.uint8); img[:] = (255, 0, 255); polys = []
    for nm in names:
        o = D[nm]; v = np.array(o["v"]); hx = o["hex"].lstrip("#")
        col = np.array([int(hx[4:6], 16), int(hx[2:4], 16), int(hx[0:2], 16)], float)
        for t in o["t"]:
            p = v[t]; nn = np.cross(p[1] - p[0], p[2] - p[0]); l = np.linalg.norm(nn)
            if l == 0: continue
            polys.append((depth(p).mean(), proj(p), np.clip(col * (0.72 + 0.28 * (nn / l) @ L), 0, 255)))
    polys.sort(key=lambda q: -q[0])
    for _, q, c in polys:
        cv2.fillPoly(img, [np.round(q).astype(np.int32)], tuple(int(x) for x in c), lineType=cv2.LINE_AA)
    return img
def rmask(im):
    b, g, r = [im[..., i].astype(int) for i in range(3)]
    return ~((r > 200) & (b > 200) & (g < 90))
res = {}
def gate(label, sheet_name, names, scale, view):
    sm, (x, y, w, h) = sheet_mask(sheet_name)
    cx, cy = x + w / 2, y + h / 2
    V = np.vstack([np.array(D[nm]["v"]) for nm in names])
    if view == "side":   # looking along +Y: screen x = X, screen up = Z
        mx, mz = (V[:, 0].max() + V[:, 0].min()) / 2, (V[:, 2].max() + V[:, 2].min()) / 2
        img = draw(names, lambda p: np.stack([cx + (p[:, 0] - mx) / scale, cy - (p[:, 2] - mz) / scale], 1), lambda p: p[:, 1])
    else:                # top: looking down -Z, screen x = X, screen up = Y
        mx, my = (V[:, 0].max() + V[:, 0].min()) / 2, (V[:, 1].max() + V[:, 1].min()) / 2
        img = draw(names, lambda p: np.stack([cx + (p[:, 0] - mx) / scale, cy - (p[:, 1] - my) / scale], 1), lambda p: -p[:, 2])
    pad = 12; x0, y0, x1, y1 = x - pad, y - pad, x + w + pad, y + h + pad
    a = sm[y0:y1, x0:x1]; full = rmask(img); best = None
    for dy in range(-14, 15, 2):
        for dx in range(-6, 7, 2):
            bb = np.roll(np.roll(full, dy, 0), dx, 1)[y0:y1, x0:x1]
            v = (a & bb).sum() / max(1, (a | bb).sum())
            if best is None or v > best[0]: best = (v, dy, dx)
    img = np.roll(np.roll(img, best[1], 0), best[2], 1); bb = rmask(img)[y0:y1, x0:x1]
    iou = (a & bb).sum() / max(1, (a | bb).sum())
    res[label] = {"iou": round(float(iou), 3)}
    diff = np.zeros((y1 - y0, x1 - x0, 3), np.uint8); diff[a & ~bb] = (0, 0, 255); diff[bb & ~a] = (255, 128, 0); diff[a & bb] = (90, 90, 90)
    out = np.hstack([sh[y0:y1, x0:x1], img[y0:y1, x0:x1], diff])
    if label == "jack_top":   # colour region: red collar ring
        def red(im):  # by hue (shaded and highlighted red both count), magenta excluded
            hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV); h, s_, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
            return ((h <= 8) | (h >= 172)) & (s_ > 110) & (v > 90)
        ra, rb = red(sh[y0:y1, x0:x1]), red(img[y0:y1, x0:x1])
        res[label]["red_iou"] = round(float((ra & rb).sum() / max(1, (ra | rb).sum())), 3)
    cv2.imwrite("gate/%s.png" % label, cv2.resize(out, None, fx=2, fy=2, interpolation=cv2.INTER_NEAREST) if w < 120 else out)
sp = S["plug"]["stud_per_px"]; sj = S["jack"]["stud_per_px_topview"]
gate("boot", "PlugBoot", ["PlugBoot"], sp, "side")
gate("relief", "StrainRelief", ["PlugRelief"], sp, "side")
gate("pin", "PlugPin", ["PlugPin"], sp, "side")
gate("jack_top", "JackTop", ["JackMetal", "JackCollar", "JackHole"], sj, "top")
gscale = S["grommet"]["od"] / T["Grommet"]["bbox"][2]
gate("grommet", "Grommet", ["Grommet"], gscale, "top")
json.dump(res, open("gate/gate_v2.json", "w"), indent=1)
print(res)
