"""chfront30: small painting helpers for the street kit pictures (own, painted by code; colours measured on photo 21)"""
import numpy as np, cv2
SS = 4                                                  # draw 4 times too big, then shrink: clean edges


def noise(h, w, cells, seed, wrap=True):
    """soft noise 0..1, repeats left to right (and up and down): cells = (rows, columns)"""
    r = np.random.default_rng(seed).random(cells).astype(np.float32)
    r = np.pad(r, ((2, 2), (2, 2)), mode='wrap')
    y = (np.arange(h) + .5) / h * cells[0] + 1.5; x = (np.arange(w) + .5) / w * cells[1] + 1.5
    X, Y = np.meshgrid(x.astype(np.float32), y.astype(np.float32))
    return np.clip(cv2.remap(r, X, Y, cv2.INTER_CUBIC), 0, 1)


def fine(h, w, seed, base=(4, 4), octaves=4):
    o = np.zeros((h, w), np.float32); s = 0
    for k in range(octaves):
        c = (min(h, base[0] * 2 ** k), min(w, base[1] * 2 ** k)); a = .6 ** k; o += a * noise(h, w, c, seed + k); s += a
    return o / s


def flat(h, w, rgb): return np.ones((h, w, 3), np.float32) * np.array(rgb, np.float32)


def shrink(a):
    """premultiplied shrink of an SS-times RGBA picture (0..255 floats)"""
    al = a[..., 3:] / 255; p = np.concatenate([a[..., :3] * al, a[..., 3:]], 2); h, w = a.shape[:2]
    p = cv2.resize(p, (w // SS, h // SS), interpolation=cv2.INTER_AREA)
    p[..., :3] /= np.maximum(p[..., 3:] / 255, 1e-3); return p


def bleed(a, back):
    """the colour of the nearest leaf goes under the clear pixels, so no dark or white rim shows when Roblox shrinks the picture"""
    rgb, al = a[..., :3].copy(), a[..., 3]
    _, lab = cv2.distanceTransformWithLabels((al < 100).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
    ys, xs = np.where(al >= 100); lut = np.zeros((lab.max() + 1, 3), np.float32)
    if len(ys): lut[lab[ys, xs]] = rgb[ys, xs]; near = lut[lab]
    else: near = flat(*al.shape, back)
    near = cv2.GaussianBlur(near, (0, 0), 2); m = (al < 100)[..., None]
    return np.concatenate([np.where(m, near, rgb), al[..., None]], 2)


def save(path, a): cv2.imwrite(path, cv2.cvtColor(np.clip(a, 0, 255).astype(np.uint8), cv2.COLOR_RGBA2BGRA if a.shape[2] == 4 else cv2.COLOR_RGB2BGR))
