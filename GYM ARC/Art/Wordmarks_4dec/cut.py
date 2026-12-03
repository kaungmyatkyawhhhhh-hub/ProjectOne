# cut.py: cut the 4 Dec wordmark sheets (ChatGPT, one wordmark per ROW on a flat MAGENTA or GREEN key) into
# wide transparent PNGs, 128 px tall. Keying = ../HudIcons/drawn/boost_4dec/cut.py key() (border flood on the measured
# border colour, near-pure pockets, un-mix, despill). Rows are found from the alpha coverage gaps (letters are many blobs).
#   python cut.py
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
os.makedirs(OUT, exist_ok=True)
src = open(os.path.join(HERE, "..", "HudIcons", "drawn", "boost_4dec", "cut.py"), encoding="utf-8").read()
exec(src.split("def finish")[0].split("SHEETS = [")[0] + src[src.index("def key"):src.index("def finish")])
H = 128
PAD = 4

SHEETS = [  # file, key, names top to bottom
    ("sheet_ranks1_raw.png", MAGENTA, ["rank_tiny", "rank_rookie", "rank_gym_rat", "rank_heavy_hitter", "rank_powerhouse"]),
    ("sheet_ranks2_raw.png", GREEN, ["rank_juggernaut", "rank_bar_bender", "rank_goliath", "rank_world_breaker", "rank_gym_god"]),
    ("sheet_rarity1_raw.png", MAGENTA, ["rarity_common", "rarity_uncommon", "rarity_rare", "rarity_legendary"]),
    ("sheet_rarity2_raw.png", GREEN, ["rarity_epic", "rarity_mythic", "rarity_secret", "rarity_celestial"]),
    ("sheet_evo_raw.png", GREEN, ["evo_base", "evo_iron_born", "evo_beast_mode", "evo_colossus", "evo_limitless"]),
]


FORCED_LAST = {}
FORCED = []  # rows where two wordmarks touch: blobs are cut there


def rows(alpha, n):
    cov = (alpha > 100).sum(axis=1)
    on = cov > 3
    lab, k = ndimage.label(on)
    bands = [(sl[0].start, sl[0].stop, cov[sl[0]].sum()) for sl in ndimage.find_objects(lab)]
    # merge bands split by a thin gap until n remain (a wordmark's decoration can leave a gap)
    while len(bands) > n:
        gaps = [bands[i + 1][0] - bands[i][1] for i in range(len(bands) - 1)]
        i = int(np.argmin(gaps))
        a, b = bands[i], bands[i + 1]
        bands[i:i + 2] = [(a[0], b[1], a[2] + b[2])]
    # too few: split the tallest band at its lowest-coverage row (rows that nearly touch)
    while len(bands) < n:
        i = max(range(len(bands)), key=lambda j: bands[j][1] - bands[j][0])
        a, b, _ = bands[i]
        m = a + 20 + int(np.argmin(cov[a + 20:b - 20]))
        FORCED.append(m)
        bands[i:i + 1] = [(a, m, 0), (m, b, 0)]
    return [(a, b) for a, b, _ in bands]


done = []
for sheet, kc, names in SHEETS:
    p = os.path.join(HERE, sheet)
    if not os.path.exists(p):
        continue
    rgba = key(Image.open(p), kc)
    FORCED.clear()
    bands = rows(rgba[..., 3], len(names))
    print(sheet, "forced splits:", FORCED)
    assert len(bands) == len(names), (sheet, len(bands))
    if kc == GREEN:  # no green in the art: pull every green tint (glows mixed with the key) down
        rgba[..., 1] = np.minimum(rgba[..., 1], np.maximum(rgba[..., 0], rgba[..., 2]))
    # each blob (letter, shard, plate) goes to the row whose band centre is nearest its centroid, and keeps its
    # full extent (a decoration that crosses the band line is not cut in half)
    solid = rgba[..., 3] > 40
    for m in FORCED:
        solid[m] = False
    lab, k = ndimage.label(solid)
    # slivers of a neighbour's decoration cut off at a forced line: small blobs touching that line are dropped
    for m in FORCED:
        for y in (m - 1, m + 1):
            for i in np.unique(lab[y][lab[y] > 0]):
                if (lab == i).sum() < 2500:
                    solid[lab == i] = False
    FORCED_LAST[sheet] = max(FORCED) if FORCED else 1e9
    FORCED.clear()
    lab, k = ndimage.label(solid)
    cents = ndimage.center_of_mass(solid, lab, range(1, k + 1))
    sizes = ndimage.sum(solid, lab, range(1, k + 1))
    mids = np.array([(a + b) / 2 for a, b in bands])
    owner = [int(np.argmin(np.abs(mids - c[0]))) for c in cents]
    for r, name in enumerate(names):
        part = rgba.copy()
        keep = np.isin(lab, [i + 1 for i in range(k) if owner[i] == r and sizes[i] > 40])
        part[..., 3] = np.where(ndimage.binary_dilation(keep, iterations=2), part[..., 3], 0)
        if name == "rank_world_breaker":  # the top of GYM GOD's halo touches the B: drop gold pixels (and their dark rim)
            gold = (part[..., 0] > 150) & (part[..., 1] > 120) & (part[..., 2] < 110)
            gold = ndimage.binary_dilation(gold, iterations=4) & (np.arange(part.shape[0])[:, None] > FORCED_LAST.get(sheet, 1e9) - 40)
            part[..., 3] = np.where(gold, 0, part[..., 3])
        ys, xs = np.where(part[..., 3] > 20)
        crop = Image.fromarray(part[ys.min():ys.max() + 1, xs.min():xs.max() + 1], "RGBA")
        crop.putalpha(crop.getchannel("A").filter(ImageFilter.MinFilter(3)))  # defringe 1 px
        w = round(crop.width * (H - 2 * PAD) / crop.height)
        sm = crop.resize((w, H - 2 * PAD), Image.LANCZOS)
        img = Image.new("RGBA", (w + 2 * PAD, H), (0, 0, 0, 0))
        img.paste(sm, (PAD, PAD), sm)
        arr = np.asarray(img).copy()  # drop specks (< 100 px at 128 px tall) left from a neighbour's decoration
        sl, sk = ndimage.label(arr[..., 3] > 40)
        ss = ndimage.sum(arr[..., 3] > 40, sl, range(1, sk + 1))
        tiny = ndimage.binary_dilation(np.isin(sl, [i + 1 for i, v in enumerate(ss) if v < 100]), iterations=2)
        arr[..., 3] = np.where(tiny, 0, arr[..., 3])
        img = Image.fromarray(arr, "RGBA")
        img.save(os.path.join(OUT, name + ".png"))
        done.append((name, img))

# preview: each wordmark at 128 px on dark navy and on light grey, plus a 20 px tall copy on both
rowh = 128 + 40
pv = Image.new("RGB", (1500, len(done) * rowh + 20), (18, 28, 48))
d = ImageDraw.Draw(pv)
for i, (name, img) in enumerate(done):
    y = 10 + i * rowh
    d.rectangle([700, y, 1500, y + rowh - 10], fill=(214, 218, 226))
    big = img if img.width <= 660 else img.resize((660, round(128 * 660 / img.width)), Image.LANCZOS)
    pv.paste(big, (20, y), big)
    sm = img.resize((max(1, round(img.width * 20 / 128)), 20), Image.LANCZOS)
    pv.paste(sm, (720, y + 10), sm)
    pv.paste(sm, (720, y + 50), sm)
    d.rectangle([700, y + 45, 1000, y + 75], fill=(18, 28, 48))
    pv.paste(sm, (720, y + 50), sm)
    big2 = img if img.width <= 460 else img.resize((460, round(128 * 460 / img.width)), Image.LANCZOS)
    pv.paste(big2, (1020, y), big2)
    d.text((720, y + 90), f"{name}  {img.width}x{img.height}", fill=(30, 30, 40))
pv.save(os.path.join(HERE, "preview.png"))
print("ok", [(n, i.size) for n, i in done])
