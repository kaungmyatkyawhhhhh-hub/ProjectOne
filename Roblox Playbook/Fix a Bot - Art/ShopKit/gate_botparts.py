"""Gate for the bot parts: each part rendered ortho (flat colours from the palette, simple light) next to the
sheet's own assembled view of that part; silhouette IoU with the render scaled by ONE factor (sheet height /
model height, aspect kept, never stretched). Writes gate/<part>_<view>.png = SHEET | RENDER | DIFF and
gate/gate_botparts.json. Views: front = looking at the outer face, side = 90 deg to it."""
import json, os, numpy as np, cv2
HERE = os.path.dirname(os.path.abspath(__file__)); os.chdir(HERE); os.makedirs("gate", exist_ok=True)
sh = cv2.imread("sheet_botparts_v1.png"); H, W = sh.shape[:2]
D = json.load(open("tris_botparts.json"))
b, g, r = [sh[..., i].astype(int) for i in range(3)]
bg = (r > 190) & (b > 190) & (g < 110)
def sheet_part(box):
    x0, y0, x1, y1 = box
    m = (~bg[y0:y1, x0:x1]).astype(np.uint8)
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))       # drop dashed lines / thin text
    n, lab, st, _ = cv2.connectedComponentsWithStats(m, 8)
    keep = np.zeros_like(m)
    big = max(st[1:, 4]) if n > 1 else 0
    for i in range(1, n):
        if st[i, 4] > big * 0.04: keep[lab == i] = 1                          # main body + attached bits
    c, _ = cv2.findContours(keep, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    f = np.zeros_like(keep); cv2.drawContours(f, c, -1, 1, -1)
    return f.astype(bool)
L = np.array([-0.45, 0.75, 0.5]); L /= np.linalg.norm(L)
def render(name, view, shape):
    o = D[name]; V = np.array(o["v"]); T = o["t"]; C = o["c"]
    # screen (u right, v up, depth toward viewer)
    if view == "front_x+":  u, v, d = -V[:, 2], V[:, 1], V[:, 0]        # looking at +X face
    elif view == "front_x-": u, v, d = V[:, 2], V[:, 1], -V[:, 0]       # looking at -X face
    elif view == "side_z":  u, v, d = V[:, 0], V[:, 1], -V[:, 2]        # looking along +Z
    elif view == "top":     u, v, d = V[:, 0], -V[:, 2], V[:, 1]
    hgt = v.max() - v.min()
    s = (shape[0] - 8) / hgt
    img = np.zeros(shape + (3,), np.uint8); img[:] = (255, 0, 255)
    cu, cv_ = (u.max() + u.min()) / 2, (v.max() + v.min()) / 2
    P = np.stack([shape[1] / 2 + (u - cu) * s, shape[0] / 2 - (v - cv_) * s], 1)
    polys = []
    for t, col in zip(T, C):
        p = V[t]; n = np.cross(p[1] - p[0], p[2] - p[0]); ln = np.linalg.norm(n)
        if ln == 0: continue
        n = n / ln
        nv = {"front_x+": n[0], "front_x-": -n[0], "side_z": -n[2], "top": n[1]}[view]
        if nv <= 0: continue
        hx = col.lstrip("#"); c = np.array([int(hx[4:6], 16), int(hx[2:4], 16), int(hx[0:2], 16)], float)
        polys.append((d[t].mean(), P[t], np.clip(c * (0.8 + 0.25 * max(0, n @ L)), 0, 255)))
    polys.sort(key=lambda q: q[0])
    for _, q, c in polys:
        cv2.fillPoly(img, [np.round(q).astype(np.int32)], tuple(int(x) for x in c))
    return img
res = {}
def gate(label, name, view, box, aspect_check=True):
    sm = sheet_part(box)
    ys, xs = np.nonzero(sm); sm = sm[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    sm = np.pad(sm, 6)
    img = render(name, view, sm.shape)
    rm = ~((img[..., 2] > 200) & (img[..., 0] > 200) & (img[..., 1] < 60))
    best = (0, 0, 0)
    for dy in range(-6, 7, 2):
        for dx in range(-10, 11, 2):
            bb = np.roll(np.roll(rm, dy, 0), dx, 1)
            v = (sm & bb).sum() / max(1, (sm | bb).sum())
            if v > best[0]: best = (v, dy, dx)
    rm = np.roll(np.roll(rm, best[1], 0), best[2], 1); img = np.roll(np.roll(img, best[1], 0), best[2], 1)
    ws, wr = sm.any(0).sum(), rm.any(0).sum()
    res[label] = {"iou": round(float(best[0]), 3), "width_ratio_render_over_sheet": round(float(wr / max(1, ws)), 3)}
    x0, y0, x1, y1 = box
    crop = sh[y0:y1, x0:x1]
    ys2, xs2 = np.nonzero(sheet_part(box)); crop = crop[ys2.min():ys2.max() + 1, xs2.min():xs2.max() + 1]
    crop = cv2.copyMakeBorder(crop, 6, 6, 6, 6, cv2.BORDER_CONSTANT, value=(255, 0, 255))
    diff = np.zeros(sm.shape + (3,), np.uint8); diff[sm & ~rm] = (0, 0, 255); diff[rm & ~sm] = (255, 128, 0); diff[sm & rm] = (90, 90, 90)
    out = np.hstack([crop, img, diff]); k = max(1, int(300 / out.shape[0]))
    cv2.imwrite("gate/%s.png" % label, cv2.resize(out, None, fx=k, fy=k, interpolation=cv2.INTER_NEAREST))
# sheet panels (pixel boxes of the assembled views on sheet_botparts_v1.png)
gate("wheel_front", "RightWheel", "front_x+", (1285, 35, 1500, 250))
gate("wheel_side", "RightWheel", "side_z", (1150, 35, 1260, 250))
gate("battery_front", "SpentBattery", "front_x-", (550, 530, 760, 700))
gate("battery_side", "SpentBattery", "side_z", (565, 350, 735, 500))
gate("hatch_front", "ServiceHatch", "front_x-", (1245, 510, 1520, 680))
gate("carriage_side", "Carriage", "side_z", (555, 785, 785, 862))
json.dump(res, open("gate/gate_botparts.json", "w"), indent=1)
print(json.dumps(res))
