"""Cut ChatGPT rank wordmark sheets (one word per row on a flat key colour) into transparent PNGs.
usage: python cut.py <sheet.png> <key: magenta|green> <name1,name2,...> [outdir]
Key = flood fill from the border on colour distance (so key-ish colour inside the letters survives), a soft
edge band with the key un-mixed, a global soft pass for enclosed pockets (inside O, A, R ...), then rows are
found by alpha coverage and each word is trimmed and scaled to at most 1024 px wide.
"""
import sys, os
import numpy as np
from PIL import Image
from scipy import ndimage

def key_alpha(rgb, key):
    k = np.array(key, dtype=np.float32)
    d = np.sqrt(((rgb - k) ** 2).sum(-1))
    # the key colour may drift a little: use the median border colour
    border = np.concatenate([rgb[0], rgb[-1], rgb[:, 0], rgb[:, -1]])
    bk = np.median(border, axis=0)
    d = np.sqrt(((rgb - bk) ** 2).sum(-1))
    bg_seed = d < 90
    lab, _ = ndimage.label(bg_seed)
    edge_labels = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(edge_labels))
    alpha = np.ones(d.shape, np.float32)
    alpha[bg] = 0
    # soft band near the background
    near = ndimage.binary_dilation(bg, iterations=3) & ~bg
    alpha[near] = np.clip((d[near] - 45) / 110, 0, 1)
    # enclosed pockets of key colour (letter counters)
    pocket = (d < 150) & ~bg
    alpha[pocket] = np.minimum(alpha[pocket], np.clip((d[pocket] - 40) / 110, 0, 1))
    # un-mix the key from partly transparent pixels
    a = alpha[..., None]
    out = np.where(a > 0.02, (rgb - (1 - a) * bk) / np.maximum(a, 0.02), 0)
    return np.clip(out, 0, 255), alpha

def runs(cov, thresh, mingap):
    on = cov > thresh
    res, start = [], None
    for i, v in enumerate(on):
        if v and start is None: start = i
        if not v and start is not None:
            res.append([start, i]); start = None
    if start is not None: res.append([start, len(on)])
    merged = []
    for r in res:
        if merged and r[0] - merged[-1][1] < mingap: merged[-1][1] = r[1]
        else: merged.append(r)
    return merged

def main():
    path, keyname, names = sys.argv[1], sys.argv[2], sys.argv[3].split(',')
    outdir = sys.argv[4] if len(sys.argv) > 4 else os.path.join(os.path.dirname(path), '..', 'out')
    os.makedirs(outdir, exist_ok=True)
    key = (255, 0, 255) if keyname == 'magenta' else (0, 255, 0)
    rgb = np.asarray(Image.open(path).convert('RGB')).astype(np.float32)
    col, alpha = key_alpha(rgb, key)
    rows = runs((alpha > 0.5).sum(1), 3, int(os.environ.get('MINGAP', 12)))
    rows = [r for r in rows if r[1] - r[0] > 40]
    # biggest rows first if there are extra specks, then back in order
    rows = sorted(sorted(rows, key=lambda r: -(alpha[r[0]:r[1]] > 0.5).sum())[:len(names)])
    # touching words merged into one row: split the tallest row at its thinnest line (middle 25-75% of it)
    cov = (alpha > 0.5).sum(1)
    while len(rows) < len(names):
        i = max(range(len(rows)), key=lambda k: rows[k][1] - rows[k][0])
        y0, y1 = rows[i]
        lo, hi = y0 + (y1 - y0) // 4, y0 + 3 * (y1 - y0) // 4
        cut = lo + int(np.argmin(cov[lo:hi]))
        rows[i:i + 1] = [[y0, cut], [cut, y1]]
    print('rows', rows)
    assert len(rows) == len(names), f'found {len(rows)} rows for {len(names)} names'
    for (y0, y1), name in zip(rows, names):
        a = alpha[y0:y1]
        cols = np.where((a > 0.5).sum(0) > 0)[0]
        x0, x1 = max(cols[0] - 4, 0), min(cols[-1] + 5, rgb.shape[1])
        y0b, y1b = max(y0 - 4, 0), min(y1 + 4, rgb.shape[0])
        al = alpha[y0b:y1b, x0:x1].copy()
        # a neighbour's ornament tip poking in from the top / bottom edge: drop small pieces touching those edges
        lab, n = ndimage.label(al > 0.05)
        if n > 1:
            sizes = ndimage.sum(np.ones_like(al), lab, range(1, n + 1))
            big = sizes.max()
            edge = set(np.unique(np.concatenate([lab[:6].ravel(), lab[-6:].ravel()]))) - {0}
            for k in edge:
                if sizes[k - 1] < big * 0.03:
                    al[lab == k] = 0
        rgba = np.dstack([col[y0b:y1b, x0:x1], al * 255]).astype(np.uint8)
        im = Image.fromarray(rgba, 'RGBA')
        if im.width > 1024:
            im = im.resize((1024, round(im.height * 1024 / im.width)), Image.LANCZOS)
        im.save(os.path.join(outdir, name + '.png'))
        print(name, im.size)

if __name__ == '__main__':
    main()
