"""kit_night.py (26 Dec 2026, judge: "shops that look dead at night"): lit rooms and lit shops on the ordinary buildings for
0 more triangles and 0 more meshes. Every panel already has its window glass as a mesh of its own (KGG). Here each window
gets a cell of ONE picture (dark glass, or a lit room), and the inside of an open shop, its goods and the sign boards' faces
move from the panel's paint mesh (KGR) into the same KGG. At night client/WorldFx switches the glow on (tag FacadeNight,
attribute Glow), by day the cells are dark glass and a dim shop.

    YANGON_SCALE=1to1 python tools/yangon/city/kit_night.py          pictures + meshes -> imports/sync/night26/
    the same with `pictures` behind it                                only the pictures
Studio: tools/yangon/KitNightApply.luau.
"""
import glob
import json
import os
import random
import sys
import zlib

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
os.environ.setdefault("YANGON_SCALE", "1to1")
import kit_panels as KP  # noqa: E402
from kit_panels import K, Kit, GROUPS, GLASS_G  # noqa: E402
from glb import Mesh, write_glb, check_glb, code  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
OUT = os.path.join(ROOT, "imports", "sync", "night26")
SWAP = {(118, 222, 94): (62, 124, 78), (83, 158, 255): (58, 120, 205)}  # kit_tone.py's calmer nets and awnings
FILE_MESHES = 90
NW, N, C = 1024, 512, 64  # the picture: left half 8 x 8 cells (shops take 2 x 2), right half 16 shop signs of 4 x 1 cells
LIT = 0.27      # share of the windows with light
# (26 Dec, vault "Colour that guides the eye": flats shone 2.4 times as strong as shops, so the eye went to the flats) the glow of
# the rooms and of the shops, times this. 1 and 1 = the picture before, kit_night_glow.png (rbxassetid://82659348575109)
ROOMS_GLOW, SHOPS_GLOW = 0.5, 1.8
GLOW_FILE = "kit_night_glow3.png"
DARK = [(k, 0) for k in range(8)]
ROOMS = [(k, r) for r in (1, 2) for k in range(8)]           # 10 warm, 6 cold white
SHOPS = [(0, 4), (2, 4), (4, 4), (6, 4), (0, 6), (2, 6)]     # 2 x 2 cells: a lit shop seen from the street
PLAIN = (0, 3)    # a lit wall: ceiling and sides of a shop
PATCH = [(40, 42, 48), (226, 210, 180), (252, 255, 248), (130, 148, 168), (186, 62, 64), (146, 104, 68), (236, 178, 58), None,
         (252, 255, 245), (220, 172, 18), (200, 54, 47), (35, 86, 182), (219, 97, 65)]  # half cells from (2, 3) and (5, 3): plain colours, goods on the shelves
TUBE = (4, 3)     # a white tube
BOARDS = [(8 + 4 * (k % 2), k // 2) for k in range(16)]  # shop signs (shop_sign_atlas.py), 9 of them lit boxes
OFF = (4, 6)      # 2 x 2: a shop window after closing time

SHIRTS = [(52, 68, 98), (150, 146, 138), (112, 44, 40), (58, 92, 66), (138, 104, 48), (74, 70, 78), (60, 60, 64)]


# ---------------------------------------------------------------------------------------------- which faces are what
_shop, _sign = KP.shop_bay, K.sign


def _take(before, kind, keep=None):
    """the triangles drawn since `before` go into groups ("L", kind, old group)"""
    g = K.g.g
    for grp in list(g):
        if isinstance(grp, tuple):
            continue
        n = before.get(grp, 0)
        new = list(g[grp][n:])
        if not new:
            continue
        stay, move = [], []
        for t in new:
            (move if keep(grp, t) else stay).append(t)
        if move:
            g[grp][n:] = stay
            k = kind(grp) if callable(kind) else kind
            g.setdefault(("L", k, grp), []).extend(move)


def shop_bay(x, w, h, y, wall, holes, state=None, spill=0.4):
    before = {k: len(v) for k, v in K.g.g.items()}
    st = _shop(x, w, h, y, wall, holes, state=state, spill=spill)
    if st == "open":
        def inside(grp, t):
            return sum(p[1] for p in t) / 3 > K.m(y) + 0.05
        def kind(grp):
            return {"KSI": "room", "KSW": "tube"}.get(grp, "goods")
        _take(before, kind, inside)
    elif st == "glass":
        _take(before, "shopglass", lambda grp, t: grp in GLASS_G)
    return st


_signs = [0]


def sign(x, z, w, h, y, ground=None, stripe=None):
    before = {k: len(v) for k, v in K.g.g.items()}
    _sign(x, z, w, h, y, ground=ground, stripe=stripe)
    _signs[0] += 1
    n = _signs[0]
    def at(d):
        def test(grp, t):
            return all(abs(p[1] - K.m(y - d)) < 0.006 for p in t)
        return test
    if w / h > 2:
        _take(before, "stripe", at(0.165))      # the plain coloured band: a real sign picture replaces it
        _take(before, "board%d" % n, at(0.14))
    else:                                   # the narrow standing signs stay plain coloured boards
        _take(before, "goods", at(0.165))
        _take(before, "goods", at(0.14))


# ---------------------------------------------------------------------------------------------- the meshes
def cell_uv(cell, u, v, span=1):
    """u, v 0..1 from the top left of a cell (2 px inside it, so mip maps don't bleed)"""
    pad = 3.0
    s = C * span
    return ((cell[0] * C + pad + u * (s - 2 * pad)) / NW, (cell[1] * C + pad + v * (s - 2 * pad)) / N)


def patch(k):
    """the top left pixel of a plain colour's patch"""
    return (2 if k < 8 else 5) * C + k % 4 * C // 2, 3 * C + k % 8 // 4 * C // 2


def islands(tris):
    """triangles that share a corner (a window: one quad, or an arch's quad and fan)"""
    par = {}
    def find(a):
        while par[a] != a:
            par[a] = par[par[a]]
            a = par[a]
        return a
    keys = []
    for t in tris:
        k = [tuple(round(c, 2) for c in p) for p in t]
        keys.append(k)
        for q in k:
            par.setdefault(q, q)
        par[find(k[0])] = find(k[1])
        par[find(k[1])] = find(k[2])
    out = {}
    for t, k in zip(tris, keys):
        out.setdefault(find(k[0]), []).append(t)
    return list(out.values())


class NightKit(Kit):
    def _collect(self, g, w, h, key):
        lit = {k: v for k, v in g.g.items() if isinstance(k, tuple)}
        for k in lit:
            del g.g[k]
        glass = []
        for grp in GLASS_G:
            glass += [[self.tx(p) for p in t] for t in g.g.pop(grp, [])]
        out = super()._collect(g, w, h, key)
        G = out["G"] = Mesh()
        rng = random.Random(zlib.crc32(repr(key).encode()))
        self.count = getattr(self, "count", {})
        used = set()

        def put(tris, cell, span=1, rgb=(255, 255, 255), box=None):
            pts = np.array([p for t in tris for p in t])
            lo, hi = (pts.min(0), pts.max(0)) if box is None else box
            size = np.maximum(hi - lo, 1e-3)
            for t in tris:
                uv = [cell_uv(cell, (p[0] - lo[0]) / size[0], 1 - (p[1] - lo[1]) / size[1], span) for p in t]
                G.tri(t[0], t[1], t[2], uv[0], uv[1], uv[2], rgb)

        for win in sorted(islands(glass), key=lambda ts: (round(ts[0][0][1], 1), round(ts[0][0][0], 1))):
            on = rng.random() < LIT
            put(win, rng.choice(ROOMS if on else DARK))
            self.count["lit" if on else "dark"] = self.count.get("lit" if on else "dark", 0) + 1
        for (_, kind, grp), tris in sorted(lit.items(), key=lambda kv: str(kv[0])):
            tris = [[self.tx(p) for p in t] for t in tris]
            rgb = GROUPS[grp][1]
            if kind == "shopglass":
                for win in islands(tris):
                    on = rng.random() < 0.7
                    put(win, rng.choice(SHOPS) if on else OFF, 2)
            elif kind == "room":   # KSI: the back wall gets a shop picture, ceiling, floor and sides the plain lit wall
                for t in tris:
                    pass
                flat = [t for t in tris if max(p[2] for p in t) - min(p[2] for p in t) < 0.05]
                side = [t for t in tris if t not in flat]
                for win in islands(flat):
                    put(win, rng.choice(SHOPS), 2)
                if side:
                    pts = np.array([p for t in side for p in t])
                    lo, hi = pts.min(0), pts.max(0)
                    for t in side:
                        uv = [cell_uv(PLAIN, (p[2] - lo[2]) / max(hi[2] - lo[2], 1e-3), 1 - (p[1] - lo[1]) / max(hi[1] - lo[1], 1e-3), 1) for p in t]
                        G.tri(t[0], t[1], t[2], uv[0], uv[1], uv[2], (255, 255, 255))
            else:
                if kind == "stripe":
                    self.gone = getattr(self, "gone", 0) + len(tris)
                    continue
                if kind.startswith("board"):
                    kind = "board"
                    pts = np.array([p for t in tris for p in t])
                    lo, hi = pts.min(0), pts.max(0)
                    self.shape = getattr(self, "shape", []) + [round((hi[0] - lo[0]) / (hi[1] - lo[1]), 1)]
                    c = rng.choice([b for b in BOARDS if b not in used] or BOARDS)
                    used.add(c)
                    for t in tris:
                        G.tri(t[0], t[1], t[2], *[((c[0] * C + 1.5 + (p[0] - lo[0]) / (hi[0] - lo[0]) * (4 * C - 3)) / NW,
                              (c[1] * C + 1.5 + (1 - (p[1] - lo[1]) / (hi[1] - lo[1])) * (C - 3)) / N) for p in t], (255, 255, 255))
                elif kind == "goods":
                    x, y = patch(PATCH.index(rgb))
                    at = ((x + C / 4) / NW, (y + C / 4) / N)
                    for t in tris:
                        G.tri(t[0], t[1], t[2], at, at, at, (255, 255, 255))
                else:
                    for win in islands(tris):
                        put(win, TUBE)
            self.count[kind] = self.count.get(kind, 0) + len(tris)
        return out


# ---------------------------------------------------------------------------------------------- the picture
def lin(c):
    c = np.asarray(c, float) / 255
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def pictures():
    """colour (what you see by day; the glow takes its tint), glow (how much of the colour shines), roughness"""
    rng = np.random.default_rng(2612)
    col = np.zeros((N, NW, 3), np.float32)
    glow = np.zeros((N, NW), np.float32)
    rough = np.full((N, NW), 0.14, np.float32)

    def cell(c, span=1):
        s = C * span
        return slice(c[1] * C, c[1] * C + s), slice(c[0] * C, c[0] * C + s), s
    for i, c in enumerate(DARK):
        a, b, s = cell(c)
        base = np.array([58, 65, 70.]) + rng.uniform(-9, 7)
        y = np.linspace(1.08, 0.9, s)[:, None, None]
        im = np.tile(base, (s, s, 1)) * y
        if i % 3 == 1:   # a curtain behind the glass
            w = int(s * rng.uniform(0.3, 0.55))
            fold = 1 + 0.12 * np.sin(np.arange(w) * 1.1)[None, :, None]
            im[:, :w] = im[:, :w] * 0.55 + np.array([98, 92, 84.]) * 0.45 * fold
        col[a, b] = im
    for i, c in enumerate(ROOMS):
        a, b, s = cell(c)
        warm = i < 10
        tint = np.array([86, 66, 42.]) if warm else np.array([72, 80, 84.])
        if i in (3, 7):
            tint = np.array([88, 76, 58.])   # neutral
        yy, xx = np.mgrid[0:s, 0:s] / (s - 1)
        lamp = rng.uniform(0.3, 0.7)
        g_ = 0.55 + 0.45 * np.exp(-((xx - lamp) ** 2 * 3 + (yy - 0.05) ** 2 * 2.2))   # brightest under the ceiling lamp
        g_ *= 1 - 0.35 * (yy > 0.72)                                                 # furniture, the dark lower part
        im = np.tile(tint, (s, s, 1))
        if i % 2 == 0:   # curtains at one or both sides, light through them
            for left in ((True, False) if i % 4 == 0 else (True,)):
                w = int(s * rng.uniform(0.2, 0.42))
                fold = 0.62 + 0.16 * np.sin(np.arange(w) * 0.9)
                if left:
                    g_[:, :w] *= fold[None, :]
                    im[:, :w] *= np.array([1.08, 0.94, 0.82])
                else:
                    g_[:, -w:] *= fold[None, :]
                    im[:, -w:] *= np.array([1.08, 0.94, 0.82])
        if i % 5 == 1:   # a cupboard, a picture
            x0 = int(s * rng.uniform(0.1, 0.6))
            g_[int(s * 0.35):, x0:x0 + int(s * 0.25)] *= 0.45
        col[a, b] = im
        glow[a, b] = np.clip(g_, 0, 1) * ROOMS_GLOW
    # shops: the back wall with shelves, goods in many colours, a counter, a bright ceiling edge
    for i, c in enumerate(SHOPS + [OFF]):
        a, b, s = cell(c, 2)
        off = c == OFF
        ss = 4
        im = Image.new("RGB", (s * ss, s * ss), (92, 94, 92) if i % 3 != 1 else (98, 86, 66))
        d = ImageDraw.Draw(im)
        r = random.Random(77 + i)
        S_ = s * ss
        rows = [0.24, 0.42, 0.60]
        for z in rows:
            x = 0.03
            while x < 0.95:
                w = r.uniform(0.025, 0.07)
                hh = r.uniform(0.07, 0.13)
                colr = r.choice([(150, 38, 34), (34, 62, 118), (164, 128, 30), (150, 150, 146), (40, 104, 62), (150, 82, 34), (120, 118, 112), (90, 40, 84)])
                if r.random() < 0.88:
                    d.rectangle((x * S_, (z - hh) * S_, (x + w) * S_, z * S_), fill=colr)
                x += w + r.uniform(0.004, 0.02)
            d.rectangle((0.02 * S_, z * S_, 0.98 * S_, (z + 0.018) * S_), fill=(120, 118, 110))
        x0 = r.uniform(0.05, 0.4)
        d.rectangle((x0 * S_, 0.70 * S_, (x0 + 0.5) * S_, S_), fill=(70, 50, 34) if i % 2 else (112, 112, 108))
        d.rectangle((x0 * S_, 0.69 * S_, (x0 + 0.5) * S_, 0.71 * S_), fill=(140, 134, 124))
        px = x0 + 0.6 if x0 < 0.3 else 0.12   # somebody standing in the shop
        d.ellipse(((px - 0.03) * S_, 0.50 * S_, (px + 0.03) * S_, 0.57 * S_), fill=(60, 42, 32))
        d.rectangle(((px - 0.055) * S_, 0.57 * S_, (px + 0.055) * S_, 0.80 * S_), fill=SHIRTS[i % len(SHIRTS)])
        d.rectangle(((px - 0.045) * S_, 0.80 * S_, (px + 0.045) * S_, S_), fill=(34, 32, 34))
        d.rectangle((0, 0.965 * S_, S_, S_), fill=(60, 58, 54))
        im = np.asarray(im.resize((s, s), Image.LANCZOS)).astype(np.float32)
        im = im * 0.72 + im.mean(2, keepdims=True) * 0.28   # packets and tins, not toy blocks
        yy, xx = np.mgrid[0:s, 0:s] / (s - 1)
        g_ = 0.27 + 0.24 * np.exp(-(yy / 0.33) ** 2) + 0.05 * np.cos((xx - 0.5) * 9)
        if off:
            im, g_ = im * 0.55, g_ * 0.0
        col[a, b] = im * (0.72 if not off else 1)
        glow[a, b] = np.clip(g_ * SHOPS_GLOW, 0, 1)
        rough[a, b] = 0.5 if not off else 0.2
    # the shop's side walls (seen from an angle they are all you see): shelves there too, darker towards the street
    a, b, s = cell(PLAIN)
    ss = 6
    im = Image.new("RGB", (s * ss, s * ss), (84, 82, 76))
    d, r, S_ = ImageDraw.Draw(im), random.Random(5), s * ss
    for z in (0.26, 0.44, 0.62, 0.80):
        x = 0.02
        while x < 0.92:
            w, hh = r.uniform(0.05, 0.11), r.uniform(0.07, 0.13)
            if r.random() < 0.88:
                d.rectangle((x * S_, (z - hh) * S_, (x + w) * S_, z * S_), fill=r.choice([(132, 44, 40), (44, 66, 108), (140, 114, 44), (128, 128, 122), (48, 92, 62), (104, 78, 52), (70, 66, 62)]))
            x += w + r.uniform(0.008, 0.03)
        d.rectangle((0, z * S_, S_, (z + 0.02) * S_), fill=(112, 110, 102))
    im = np.asarray(im.resize((s, s), Image.LANCZOS)).astype(np.float32)
    col[a, b] = (im * 0.72 + im.mean(2, keepdims=True) * 0.28) * 0.8
    yy, xx = np.mgrid[0:s, 0:s] / (s - 1)
    glow[a, b] = (0.36 - 0.18 * yy) * (1 - 0.45 * xx)
    rough[a, b] = 0.8
    for k, rgb in enumerate(PATCH):
        if not rgb:
            continue
        (x, y), h = patch(k), C // 2
        col[y:y + h, x:x + h] = np.array(rgb) * 0.9
        glow[y:y + h, x:x + h] = 0.05
        rough[y:y + h, x:x + h] = 0.6
    a, b, s = cell(TUBE)
    col[a, b] = 250
    glow[a, b] = 0.32
    import shop_sign_atlas as A
    signs = []
    for atlas in (1, 2):
        im = Image.open(os.path.join(ROOT, "imports", "sync", "signs", "shop_signs_%d.png" % atlas)).convert("RGB")
        signs += [im.crop(box) for sg, box in A.cells(atlas) if not sg.get("blade")]
    random.Random(8).shuffle(signs)
    for k, c in enumerate(BOARDS):
        im = np.asarray(signs[k].resize((4 * C, C), Image.LANCZOS)).astype(np.float32)
        a, b = slice(c[1] * C, c[1] * C + C), slice(c[0] * C, (c[0] + 4) * C)
        yy, xx = np.mgrid[-1:1:C * 1j, -1:1:4 * C * 1j]
        col[a, b] = im
        glow[a, b] = 0.075 * (1 - .3 * yy * yy) * (1 - .18 * xx * xx) if k % 16 in (0, 1, 3, 4, 6, 9, 10, 13, 15) else 0
        rough[a, b] = 0.45
    for c in (PLAIN,):   # the empty cell beside a small one repeats it: far away the pictures blend
        for m in (col, glow, rough):
            m[c[1] * C:c[1] * C + C, (c[0] + 1) * C:(c[0] + 2) * C] = m[c[1] * C:c[1] * C + C, c[0] * C:c[0] * C + C]
    for m in (col, glow, rough):
        m[6 * C:, 6 * C:8 * C] = m[6 * C:, 4 * C:6 * C]
        m[3 * C:4 * C, 7 * C:8 * C] = m[3 * C:4 * C, 4 * C:5 * C]
    Image.fromarray(np.clip(col, 0, 255).astype(np.uint8)).save(os.path.join(OUT, "kit_night_color.png"))
    Image.fromarray(np.clip(glow * 255, 0, 255).astype(np.uint8)).save(os.path.join(OUT, GLOW_FILE))
    Image.fromarray(np.clip(rough * 255, 0, 255).astype(np.uint8)).resize((512, 256), Image.BOX).save(os.path.join(OUT, "kit_night_rough.png"))
    Image.fromarray(np.zeros((8, 8), np.uint8)).save(os.path.join(OUT, "kit_night_metal.png"))
    # what it will look like at night (strength 10): a preview for the eye
    e = lin(col) * glow[..., None] * 10 + lin(col) * 0.12
    prev = np.where(e <= 0.0031308, e * 12.92, 1.055 * np.clip(e, 0, 1) ** (1 / 2.4) - 0.055)
    both = np.concatenate([np.clip(col, 0, 255), np.clip(prev * 255, 0, 255)], 0).astype(np.uint8)
    Image.fromarray(both).save(os.path.join(OUT, "preview3.png"))


def old_meshes():
    """KGR / KGG as Studio has them: triangles and box, from the newest .glb of each"""
    import struct
    old = {}
    for f in sorted(glob.glob(os.path.join(ROOT, "imports/sync/kit_glass/*.glb"))) + sorted(glob.glob(os.path.join(ROOT, "imports/sync/kit_tone/*.glb"))):
        raw = open(f, "rb").read()
        n = struct.unpack("<I", raw[12:16])[0]
        j = json.loads(raw[20:20 + n])
        for m in j["meshes"]:
            kind, pid = m["name"].split("_")[:2]
            old[kind + "_" + pid] = j["accessors"][m["primitives"][0]["indices"]]["count"] // 3
    return old


def main():
    os.makedirs(OUT, exist_ok=True)
    pictures()
    if "pictures" in sys.argv:
        return
    K.shop_bay = KP.shop_bay = shop_bay
    K.sign = KP.sign = sign
    want = open(os.path.join(ROOT, "build", "kit_glass", "studio_kgr_pids.txt")).read().split()
    meta = {}
    for f in sorted(glob.glob(os.path.join(ROOT, "build", "city_1to1", "buildings_*", "kit_meta.json")), key=lambda f: ("before" in f, f)):
        if "OLD" not in f:
            for pid, m in json.load(open(f)).items():
                meta.setdefault(pid, m)
    kit, named, old = NightKit(), [], old_meshes()
    t_old = t_new = 0
    bad = []
    for pid in want:
        m = meta.get(pid)
        if not m or m["key"][0] == "prop":
            continue
        key = tuple(m["key"])
        kit.gone, was_gone = 0, getattr(kit, "gone", 0)
        q = kit.panel(*key[:5], shop=key[5], stripe=key[6])
        gone = kit.gone
        kit.gone += was_gone
        assert q == pid, (pid, q)
        d = kit.data[q]
        M, G = d["M"], d["G"]
        o_m, o_g = old.get("KGR_" + pid, 0), old.get("KGG_" + pid, 0)
        if o_m + o_g != M.tris + G.tris + gone:
            bad.append((pid, key, o_m, o_g, M.tris, G.tris))
            continue
        if not G.T or not o_g:
            continue
        t_old += o_m + o_g
        t_new += M.tris + G.tris
        for i, c in enumerate(M.C):
            new = SWAP.get(tuple(int(v) for v in c[:3]))
            if new:
                M.C[i] = new
        for kind, mesh, was in (("KGR", M, o_m), ("KGG", G, o_g)):
            if kind == "KGR" and mesh.tris == was:
                continue  # nothing moved out of it: Studio's own stays
            lo, hi = mesh.box()
            named.append((code(kind, pid, [(lo[i] + hi[i]) / 2 for i in range(3)], [max(0.05, hi[i] - lo[i]) for i in range(3)]), mesh))
    files = []
    for i in range(0, len(named), FILE_MESHES):
        path = os.path.join(OUT, "kit_night_%d.glb" % (i // FILE_MESHES + 1))
        info = write_glb(path, named[i:i + FILE_MESHES], generator="kit_night.py")
        n, b = check_glb(path, info)
        assert not b, b
        files.append(path)
        print(os.path.basename(path), n, os.path.getsize(path) // 1024, "KB")
    print("meshes %d (KGR %d, KGG %d), triangles %d -> %d, skipped %d" % (len(named), sum(n.startswith("KGR") for n, _ in named),
          sum(n.startswith("KGG") for n, _ in named), t_old, t_new, len(bad)))
    print(kit.count)
    print("coloured bands replaced by pictures: %d triangles" % kit.gone, "sign shapes", sorted(kit.shape)[::12])
    for b in bad[:8]:
        print("SKIPPED", b)


if __name__ == "__main__":
    main()
