# Source paint for the Leviathan body (numpy): strip colour + height. u = once round the body (0 = belly middle, 0.5 = back), v = along.
# Sheet: overlapping chevron scales, thin gold rims, broad gold belly plates. Wide soft shade under each scale, on ONE side only.
import numpy as np, cv2
W, H = 1024, 4096; ROWS = 30; COLS = 10; BELLY = 0.20  # BELLY = half-width of the gold belly in u
def paint():
    u, v = np.meshgrid((np.arange(W) + .5) / W, (np.arange(H) + .5) / H)
    hgt, col = np.zeros((H, W)), np.zeros((H, W, 3))
    navy, lite, gold, dark = [np.array(c) / 255 for c in ((14, 78, 48), (62, 156, 92), (232, 180, 84), (112, 72, 26))]
    done = np.zeros((H, W), bool)
    # each scale is a rounded point toward the tail (v up = tail). The one nearer the head lies on top: test it first
    base = np.floor(v * ROWS)
    for k in (-1, 0, 1):
        row = base - 1 + (k + 1) - 0  # rows starting at row/ROWS, 2 rows long
        off = (row % 2) * .5
        cx = (np.floor(u * COLS - off) + .5 + off) / COLS
        dx = (u - cx) * COLS * 2             # -1..1 over the scale
        t = (v * ROWS - row) / 1.9            # 0 root .. 1 tip
        edge = 1 - .55 * np.abs(dx) ** 1.9    # the point
        d = edge - t                          # >0 inside, distance to the rim
        hit = (~done) & (t >= 0) & (d > 0)
        ridge = np.clip(1 - np.abs(dx) * 1.1, 0, 1)
        h = .25 + .75 * t + .18 * ridge
        c = navy + (lite - navy) * np.clip(.10 + .60 * t * (.45 + .55 * ridge), 0, 1)[..., None]
        shade = np.clip(t / .42, 0, 1) * .5 + .5   # covered by the scale before it: soft, one side
        c = c * shade[..., None]
 # Christmas: scales along the back are frosted, fewer and fewer down the flanks
        cid = np.floor(u * COLS - off); rnd = np.abs(np.sin(cid * 12.99 + row * 78.23) * 43758.5) % 1; back = np.abs(cx - .5)
        fr = np.clip((.20 - back) / .05 + (rnd - .5) * .5, 0, 1) * np.clip((t - .10 - .25 * rnd) / .22, 0, 1); c = c * (1 - fr[..., None]) + np.array((236, 244, 252)) / 255 * (.80 + .20 * ridge[..., None]) * fr[..., None]
        rim = np.clip(1 - d / .10, 0, 1) ** .8
        c = c * (1 - rim[..., None]) + (gold * .95) * rim[..., None]
        hgt = np.where(hit, h + .15 * rim, hgt); col = np.where(hit[..., None], c, col); done |= hit
    col = np.where(done[..., None], col, navy * .5)
    # belly plates: 30 broad plates, each overlapping the next, edges bowed
    w = np.minimum(u, 1 - u) / BELLY
    p = v * 30 + .35 * w ** 2; f = p - np.floor(p)
    red, dred = np.array((200, 26, 38)) / 255, np.array((104, 10, 22)) / 255; bc = dred + (red - dred) * np.clip(.42 + .75 * f ** .6, 0, 1)[..., None]
    bc = bc * (1 - .22 * np.clip((w - .55) / .45, 0, 1))[..., None] * (1.0 - .35 * np.clip(1 - f / .16, 0, 1))[..., None]
    gl = np.clip(1 - np.abs(f - .93) / .07, 0, 1)[..., None]; bc = bc * (1 - gl) + gold * gl  # a thin gold edge on every plate
    lip = np.clip((w - .90) / .10, 0, 1)
    m = w < 1
    col = np.where(m[..., None], bc * (1 - lip[..., None] * .35), col); hgt = np.where(m, 1.1 + .7 * f, hgt)
    return np.clip(col, 0, 1), hgt / hgt.max()
if __name__ == '__main__':
    c, h = paint()
    cv2.imwrite('mesh/paint_body.png', (c[::-1, :, ::-1] * 255).astype(np.uint8)); cv2.imwrite('mesh/paint_height.png', (cv2.GaussianBlur(h, (0, 0), 1.2)[::-1] * 255).astype(np.uint8))
    cv2.imwrite('gate/_paint_crop.png', (c[:900, :, ::-1] * 255).astype(np.uint8))
