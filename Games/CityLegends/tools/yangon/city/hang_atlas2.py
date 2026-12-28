"""hang_atlas2.py (28 Dec 2026): second half of the sheet (washing, plants, AC, dish, bars, plain metals) and the writer. Run this one."""
import os, json
from hang_atlas import *
from hang_draw import SHIRT, LONGS, TROUS, CLOTH, Pad
def soft():
    W, L, T, C = SHIRT, LONGS, TROUS, CLOTH
    put('wash1', 1024, 704, *D.washing(320, 512, [(L, 190, 400, (58, 70, 96), None), (C, 150, 520, (96, 44, 54), 'check'), (W, 176, 330, (206, 204, 196), None), (T, 150, 500, (44, 46, 50), None), (C, 120, 300, (176, 118, 128), 'flower'), (W, 170, 340, (150, 52, 48), None)], 201))
    put('wash2', 1536, 704, *D.washing(320, 512, [(C, 170, 540, (52, 84, 78), 'bands'), (W, 150, 290, (196, 172, 168), 'flower'), (T, 146, 480, (66, 74, 92), None), (C, 130, 330, (198, 194, 180), 'hem'), (L, 196, 410, (92, 104, 88), None), (C, 160, 500, (70, 52, 82), 'check')], 233))
    ter, blu, wht, blk = (150, 88, 62), (70, 96, 124), (170, 168, 158), (58, 58, 58)
    put('plantA', 640, 1216, *D.plants(256, 512, [(.11, 130, 110, ter, 'bush', 220, (92, 118, 58)), (.32, 120, 100, blk, 'blade', 320, (104, 126, 66)), (.53, 140, 110, wht, 'bush', 170, (74, 104, 54)), (.74, 120, 96, ter, 'palm', 300, (84, 116, 58)), (.91, 120, 110, blu, 'bush', 200, (110, 124, 62))], 301))
    put('plantB', 1152, 1216, *D.plants(256, 512, [(.1, 140, 120, blk, 'trail', 150, (96, 122, 62)), (.3, 120, 100, wht, 'palm', 320, (88, 112, 60)), (.52, 150, 120, ter, 'trail', 130, (112, 130, 66)), (.72, 120, 100, ter, 'blade', 300, (90, 118, 62)), (.9, 130, 110, blk, 'bush', 200, (78, 106, 56))], 333))
    p = Pad(256, 384); g = rng(351); p.am = np.zeros((p.h, p.w), 'u1'); p.ca = np.ascontiguousarray(p.c)                     # a wild fig growing out of a crack
    for b in range(7):
        a = -np.pi / 2 + (b - 3) * .42; k = np.linspace(0, .85, 9); cv2.polylines(p.ca, [np.int32(np.stack([384 + np.cos(a) * 330 * k, 490 + np.sin(a) * 420 * k + 20 * np.sin(k * 6 + b)], 1))], False, (92.0, 80.0, 62.0), 6, cv2.LINE_AA); cv2.polylines(p.am, [np.int32(np.stack([384 + np.cos(a) * 330 * k, 490 + np.sin(a) * 420 * k + 20 * np.sin(k * 6 + b)], 1))], False, 255, 6, cv2.LINE_AA)
    for i in range(620):
        t = i / 620; b = g.integers(0, 7); a = -np.pi / 2 + (b - 3) * .42; r = g.random() ** .8; q = np.array([384 + np.cos(a) * 330 * r, 470 + np.sin(a) * 400 * r]) + g.normal(0, 26, 2)
        D.leaf(p, q[0], q[1], a + g.uniform(-1.2, 1.2), g.uniform(26, 44), g.uniform(7, 12), np.array((96, 122, 58)) * (.4 + .75 * t) + g.uniform(-8, 8))
    p.c, p.a = np.asarray(p.ca), p.am.astype('f4') / 255; p.z = p.c.mean(2) / 40; put('bush', 1664, 1216, *p.done())
def hard():
    h, w = 240, 352; Y, X = np.mgrid[0:h, 0:w].astype('f4'); c = grime(flat(h, w, (206, 202, 190)), 401, .12); cx, cy, R = 128, 122, 96
    r = np.hypot(X - cx, Y - cy); th = np.arctan2(Y - cy, X - cx); hole = step(R - r, 0, 3); fan = .5 + .5 * np.cos(th * 5 + r * .035)
    c = mix(c, np.stack([30 + 34 * fan] * 3, -1), hole); ring = step(np.cos(r / R * np.pi * 2 * 9), .45, .8) * hole; spoke = step(np.cos(th * 16), .93, .99) * hole; wire = np.clip(ring + spoke, 0, 1)
    c = mix(c, (150, 148, 140), wire * .85); c = mix(c, (176, 172, 160), np.exp(-((r - 26) / 1) ** 2 * .0 - np.maximum(0, r - 20) / 1.5)); c *= (1 - .45 * np.exp(-np.abs(r - R - 2) / 3) * (Y < cy + 60))[..., None]
    for y0 in (52, 74, 96, 118): c = mix(c, (112, 110, 104), ((np.abs(Y - y0) < 3) & (X > 256) & (X < 334)) * .8)
    c = mix(c, (134, 92, 62), step(noise(h, w, 9, 26, 405) + step(Y / h, .6, 1.) * 1.3 - 1.9, 0, .8) * .8); st = step(noise(h, w, 4, 90, 406), .9, 2) * .35; c = mix(c, (92, 88, 78), st)
    b = np.minimum(np.minimum(X, w - 1 - X), np.minimum(Y, h - 1 - Y)); c *= (.72 + .28 * step(b, 0, 9))[..., None]; put('acfront', 1408, 1472, c, None, 4 - hole * 4 + wire * 3, .6)
    h, w = 240, 192; Y, X = np.mgrid[0:h, 0:w].astype('f4'); c = grime(flat(h, w, (196, 192, 180)), 411, .15); c = mix(c, (128, 88, 60), step(noise(h, w, 9, 22, 412) + step(Y / h, .5, 1) * 1.2 - 1.8, 0, .8) * .8)
    for y0 in range(60, 170, 12): c *= (1 - .45 * ((np.abs(Y - y0) < 2) & (X > 30) & (X < 160)))[..., None]
    c *= (.75 + .25 * step(np.minimum(np.minimum(X, w - X), np.minimum(Y, h - Y)), 0, 10))[..., None]; put('acside', 1760, 1472, c, None, None, .6)
    for name, x, base, seed in (('dishblue', 640, (92, 134, 162), 421), ('dishgrey', 896, (168, 168, 160), 431)):
        n = 256; Y, X = np.mgrid[0:n, 0:n].astype('f4'); u, v = X / 127.5 - 1, Y / 127.5 - 1; r = np.hypot(u, v)
        c = grime(flat(n, n, base) * (.86 - .22 * v * r + .1 * u * r)[..., None], seed, .3); c = mix(c, np.array(base) * .4 + 104, step(noise(n, n, 40, 40, seed + 3), .2, 1.6) * .5)
        c = mix(c, (126, 82, 54), step(noise(n, n, 10, 16, seed + 4) + step(r, .7, 1) * 1.1 + step(v, .2, 1) * .5 - 2., 0, .7) * .85); c = mix(c, (84, 84, 78), step(noise(n, n, 4, 60, seed + 5) + v, 1.1, 2.4) * .5)
        c *= (1 - .35 * np.exp(-np.abs(r - .95) / .02))[..., None]; put(name, x, 1472, c, None, None, .65)
    p = Pad(416, 448); g = rng(441); wob = noise(p.h, p.w, 5, 24, 442)                                                      # barred cage front, 1.8 x 1.65 m, a bar every 11 cm
    def bar(q, wd): m = p.line(q, wd); c = mix(flat(p.h, p.w, (176, 176, 168)) * (.92 + .08 * wob)[..., None], (122, 78, 52), step(wob + .5 * noise(p.h, p.w, 30, 30, 443), .75, 1.5) * .85); p.lay(m, c * .8, 5, None); p.lay(p.line(np.array(q) - (wd * .22, wd * .22), max(1, wd * .45)), c * 1.12, 7)
    for k in range(17): xx = 8 + k * (p.w - 16) / 16 + g.uniform(-1.5, 1.5); bar([(xx, 4), (xx + g.uniform(-2, 2), p.h - 4)], 7)
    for v in (.012, .34, .67, .988): bar([(0, p.h * v), (p.w, p.h * v)], 12)
    for u in (.01, .99): bar([(p.w * u, 0), (p.w * u, p.h)], 13)
    put('cage', 0, 1216, *p.done(), .7)
    for i, (name, c, ru) in enumerate((('steel', (134, 134, 128), .5), ('conc', (150, 146, 136), .1), ('pipe', (196, 194, 184), .15), ('black', (40, 40, 41), 0), ('wood', (112, 88, 66), 0), ('green', (84, 120, 100), .4), ('dark', (52, 50, 47), .3), ('box', (150, 152, 146), .35))):
        k = grime(flat(128, 128, c), 501 + i * 9, .2); k = mix(k, (126, 80, 52), step(noise(128, 128, 9, 14, 505 + i * 9) + ru * 1.6 - 1.7, 0, .7) * .85) if ru else k; put('s_' + name, i * 128, 1904, k, None, None, .8)
def write():
    out = 'imports/sync/dress28/'; os.makedirs(out, exist_ok=True); c, a = H.col[..., :3], H.col[..., 3]
    for x, y, w, h in REG.values():                                              # clear pixels take the nearest painted colour: no pale fringe
        A = a[y:y + h, x:x + w]; C = c[y:y + h, x:x + w]
        if A.min() < .5:
            _, lab = cv2.distanceTransformWithLabels((A < .5).astype('u1'), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL); idx = np.zeros(lab.max() + 1, int); m = A >= .5
            if m.any(): idx[lab[m]] = np.flatnonzero(m); near = C.reshape(-1, 3)[idx[lab]]; s = step(A, .5, .02) if False else (A < .5); C[s] = near[s]
    g = cv2.GaussianBlur(H.hgt, (0, 0), .8); dy, dx = np.gradient(g); nx, ny = -dx * .55, dy * .55; l = np.sqrt(nx * nx + ny * ny + 1)     # y up (OpenGL), as Roblox wants
    nrm = np.stack([nx / l, ny / l, 1 / l], -1) * 127.5 + 127.5
    cv2.imwrite(out + 'fronts_c.png', np.dstack([c[..., ::-1], a * 255]).round().astype('u1')); cv2.imwrite(out + 'fronts_n.png', nrm[..., ::-1].round().astype('u1')); cv2.imwrite(out + 'fronts_r.png', (np.clip(H.rgh, 0, 1) * 255).astype('u1'))
    json.dump(REG, open('build/dress28/fronts/fronts_uv.json', 'w')); b = np.full((N, N, 3), (196, 203, 190), 'f4'); cv2.imwrite('build/dress28/fronts/sheet_on_wall.jpg', (b * (1 - a[..., None]) + c * a[..., None])[..., ::-1])
sheets(); moulds(); cables(); soft(); hard(); write()
