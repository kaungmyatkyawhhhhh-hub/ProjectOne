"""LIFT FX v4 step 2 (skill roblox-3d-model-from-sheet): trace every piece from its exploded sheet.
sheet/<set>_exploded.png = 1536x1024, 3x2 panels (RING FLOOR SPIKE / BIT AURA EMBLEM), each with a TOP view (left half)
and a SIDE view (right half) on flat magenta. Writes sheet/trace_<set>.json: per piece, per view, the outer contours and
holes as point lists normalised to the view's own box (y up), plus the box size in px, and sheet/trace_<set>.png (check).
usage: python trace_sheets.py frost [inferno ...]"""
import sys, os, json
import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
PIECES = [["Ring", "Floor", "Spike"], ["Bit", "Aura", "Emblem"]]
# shape areas in a 1536x1024 sheet (above the "TOP VIEW / SIDE VIEW" captions, below the panel titles)
ROWS = [(150, 385), (600, 822)]
COLS = [(15, 512), (520, 1018), (1027, 1525)]


def mask_of(img):
    """foreground = clearly not magenta and not the dark-purple info / title boxes"""
    b, g, r = [img[..., i].astype(np.int32) for i in range(3)]
    magenta = (r > 200) & (b > 190) & (g < 70)  # the sheet's flat magenta only (Galaxy's purples have r < 200 or g > 70)
    purple = (r < 110) & (g < 50) & (b < 110) & (b > r + 4)  # very dark purple title chips only (the crop rows skip the boxes)
    fg = (~magenta & ~purple).astype(np.uint8) * 255
    fg = cv2.morphologyEx(fg, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    return fg


def view_shape(fg, x0, y0, x1, y1):
    sub = fg[y0:y1, x0:x1].copy()
    n, lab, stats, _ = cv2.connectedComponentsWithStats(sub, 8)
    if n <= 1:
        return None
    big = max(stats[1:, cv2.CC_STAT_AREA])
    keep = np.zeros_like(sub)
    for i in range(1, n):
        a = stats[i, cv2.CC_STAT_AREA]
        x, y, w, h = stats[i, :4]
        touches = x <= 1 or y <= 1 or x + w >= sub.shape[1] - 1 or y + h >= sub.shape[0] - 1
        if a >= 0.04 * big and not (touches and a < 0.3 * big):
            keep[lab == i] = 255
    # close the pivot dot and thin gaps, keep real holes (ring / aura openings)
    keep = cv2.morphologyEx(keep, cv2.MORPH_CLOSE, np.ones((7, 7), np.uint8))
    ys, xs = np.nonzero(keep)
    bx0, bx1, by0, by1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    crop = keep[by0:by1, bx0:bx1]
    cs, hier = cv2.findContours(crop, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE)
    W, H = bx1 - bx0, by1 - by0
    outers, holes = [], []
    for i, c in enumerate(cs):
        is_hole = hier[0][i][3] >= 0
        if cv2.contourArea(c) < (0.03 if is_hole else 0.002) * W * H:
            continue  # (gate) small holes are glints / pivot dots, not openings: they would tunnel through the hull
        c = cv2.approxPolyDP(c, 0.006 * max(W, H), True)
        pts = [[float(p[0][0]) / W, 1 - float(p[0][1]) / H] for p in c]
        (holes if hier[0][i][3] >= 0 else outers).append(pts)
    return {"w": int(W), "h": int(H), "outers": outers, "holes": holes,
            "box": [int(x0 + bx0), int(y0 + by0), int(W), int(H)]}


NA = 96  # radial samples (Ring, Aura)


def radial(fg, top_box, side_box):
    """(v4 look fix) for round pieces: per angle, the inner / outer radius from the TOP view (its oval counted as a circle)
    and the height from the SIDE view's top edge at x = cos(angle). Values 0..1."""
    bx, by, W, H = top_box
    t = fg[by:by + H, bx:bx + W] > 0
    sx, sy, SW, SH = side_box
    sd = fg[sy:sy + SH, sx:sx + SW] > 0
    col_top = []
    for x in range(SW):
        ys = np.nonzero(sd[:, x])[0]
        col_top.append(1 - ys.min() / SH if len(ys) else 0.0)
    rin, rout, h = [], [], []
    for i in range(NA):
        a = 2 * np.pi * i / NA
        hit = []
        for k in range(200):
            r = k / 199
            x, y = int((0.5 + 0.5 * r * np.cos(a)) * (W - 1)), int((0.5 - 0.5 * r * np.sin(a)) * (H - 1))
            if t[y, x] and r > 0.15:  # skip the pivot dot at the centre
                hit.append(r)
        rin.append(min(hit) if hit else 0.0)
        rout.append(max(hit) if hit else 0.0)
        h.append(col_top[int((0.5 + 0.5 * np.cos(a)) * (SW - 1))])
    return {"rin": rin, "rout": rout, "h": h}


# (v4 look fix 3, read by eye off the gridded side crops, native side-view px): hero crest columns x0..x1, band top row
HERO = {
    ("frost", "Ring"): (40, 66, 53), ("frost", "Aura"): (95, 127, 118), ("inferno", "Ring"): (128, 152, 60), ("inferno", "Aura"): (98, 146, 115),
    ("thunder", "Ring"): (82, 134, 65), ("thunder", "Aura"): (25, 125, 100), ("galaxy", "Ring"): (82, 137, 47),
    ("galaxy", "Aura"): (68, 118, 128), ("gold", "Ring"): (75, 128, 52), ("gold", "Aura"): (85, 163, 65),
}


def hero_crest(fg, side_box, x0, x1, band_y):
    sx, sy, SW, SH = side_box
    sd = (fg[sy:sy + SH, sx:sx + SW] > 0).astype(np.uint8)
    m = np.zeros_like(sd)
    m[:band_y, x0:x1] = sd[:band_y, x0:x1]
    n, lab, stats, _ = cv2.connectedComponentsWithStats(m, 8)
    i = max(range(1, n), key=lambda k: stats[k, cv2.CC_STAT_AREA])
    m = ((lab == i) * 255).astype(np.uint8)
    ys, xs = np.nonzero(m)
    y, x, w = int(ys.min()), int(xs.min()), int(xs.max() - xs.min() + 1)
    m = np.ascontiguousarray(m[y:band_y, x:x + w])
    cs, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    c = cv2.approxPolyDP(max(cs, key=cv2.contourArea), 0.012 * max(w, band_y - y), True)
    H2 = band_y - y
    pts = [[float(p[0][0]) / w, 1 - float(p[0][1]) / H2] for p in c]
    return {"band_h": (SH - band_y) / SH, "crest": {"outers": [pts], "holes": [], "w_rel": w / SW, "h_rel": H2 / SH}}


# front-lip row of the ring's outer wall (the rows above it are the band's top face, drawn in perspective)
WALL = {("frost", "Ring"): 77, ("inferno", "Ring"): 75, ("thunder", "Ring"): 80, ("galaxy", "Ring"): 60, ("gold", "Ring"): 75}


def crown(fg, side_box):
    """(v4 look fix) a round piece seen from the side = a band + crests. Band height = the low level of the top edge;
    crest = the real cut-out of the crest nearest the middle (above the band), its size relative to the side view."""
    sx, sy, SW, SH = side_box
    sd = (fg[sy:sy + SH, sx:sx + SW] > 0).astype(np.uint8)
    tops = []
    for x in range(SW):
        ys = np.nonzero(sd[:, x])[0]
        if len(ys):
            tops.append(ys.min())
    tops = np.array(tops)
    mid = tops[int(len(tops) * 0.15):int(len(tops) * 0.85)]  # front-centre columns (the band's ends slope away)
    band_y = int(np.percentile(mid, 97))  # the deepest gaps between front crests = the band top
    band_h = (SH - band_y) / SH
    # split crests at a HIGHER line (the median top), where neighbours are still apart; take the highest tip
    split_y = int(np.percentile(tops, 50))
    split_y = min(max(split_y, int(tops.min()) + 3), band_y - 2)
    above = sd.copy()
    above[split_y:, :] = 0
    n, lab, stats, cents = cv2.connectedComponentsWithStats(above, 8)
    best, bd = None, 1e9
    for i in range(1, n):
        if stats[i, cv2.CC_STAT_AREA] < 0.001 * SW * SH:
            continue
        d = stats[i, cv2.CC_STAT_TOP] + 0.05 * abs(cents[i][0] - SW / 2)
        if d < bd:
            best, bd = i, d
    if best is None:
        return {"band_h": band_h, "crest": None}
    x, y, w, h = stats[best, :4]
    # the crest's OWN edges, extended straight down to the band (below the split neighbours merge into it)
    comp = (lab == best)
    rows = [r for r in range(y, split_y) if comp[r].any()]
    L = np.array([np.nonzero(comp[r])[0].min() for r in rows], float)
    R = np.array([np.nonzero(comp[r])[0].max() for r in rows], float)
    k = max(3, len(rows) // 3)
    ry = np.array(rows[-k:], float)
    fl, fr = np.polyfit(ry, L[-k:], 1), np.polyfit(ry, R[-k:], 1)
    m = np.zeros((band_y - y, SW), np.uint8)
    for r in range(y, band_y):
        if r < split_y:
            m[r - y] = comp[r] * 255
        else:
            l_, r_ = int(round(np.polyval(fl, r))), int(round(np.polyval(fr, r)))
            l_, r_ = max(0, min(l_, int(L[-1]))), min(SW - 1, max(r_, int(R[-1])))
            m[r - y, l_:r_ + 1] = 255
    xs = np.nonzero(m.any(0))[0]
    x, w = int(xs.min()), int(xs.max() - xs.min() + 1)
    m = np.ascontiguousarray(m[:, x:x + w])
    cs, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    c = max(cs, key=cv2.contourArea)
    c = cv2.approxPolyDP(c, 0.02 * max(w, band_y - y), True)
    H2 = band_y - y
    pts = [[float(p[0][0]) / w, 1 - float(p[0][1]) / H2] for p in c]
    return {"band_h": band_h, "crest": {"outers": [pts], "holes": [], "w_rel": w / SW, "h_rel": H2 / SH}}


def trace(key):
    img = cv2.imread(os.path.join(HERE, "sheet", f"{key}_exploded.png"))
    img = cv2.resize(img, (1536, 1024), interpolation=cv2.INTER_AREA)
    fg = mask_of(img)
    out, dbg = {}, img.copy()
    for r, (y0, y1) in enumerate(ROWS):
        for c, (x0, x1) in enumerate(COLS):
            name = PIECES[r][c]
            mid = (x0 + x1) // 2
            top = view_shape(fg, x0, y0, mid, y1)
            side = view_shape(fg, mid, y0, x1, y1)
            out[name] = {"top": top, "side": side}
            if name in ("Ring", "Aura") and top and side:
                out[name]["radial"] = radial(fg, top["box"], side["box"])
                hk = HERO.get((key, name))
                out[name]["crown"] = hero_crest(fg, side["box"], *hk) if hk else crown(fg, side["box"])
                if (key, name) in WALL:
                    out[name]["crown"]["wall_h"] = (side["box"][3] - WALL[(key, name)]) / side["box"][3]
            for v, col in ((top, (0, 255, 0)), (side, (255, 200, 0))):
                if not v:
                    continue
                bx, by, W, H = v["box"]
                for pts in v["outers"] + v["holes"]:
                    p = np.array([[bx + x * W, by + (1 - y) * H] for x, y in pts], np.int32)
                    cv2.polylines(dbg, [p], True, col, 2)
    json.dump(out, open(os.path.join(HERE, "sheet", f"trace_{key}.json"), "w"), indent=0)
    cv2.imwrite(os.path.join(HERE, "sheet", f"trace_{key}.png"), dbg)
    return out


if __name__ == "__main__":
    for k in sys.argv[1:]:
        o = trace(k)
        print(k, {n: (v["top"] and (v["top"]["w"], v["top"]["h"], len(v["top"]["outers"]), len(v["top"]["holes"])),
                      v["side"] and (v["side"]["w"], v["side"]["h"], len(v["side"]["outers"]))) for n, v in o.items()})
