"""board_tex.py: the billboards' one shared steel picture, 512 x 512 (imports/billboards/board_steel.png). Rows (px from the top):
0-223 green paint, 232-295 galvanised steel, 304-367 folded vinyl edge with black lacing, 376-439 walkway grating (these four
repeat sideways), 448-511 patches: concrete 0-119, lamp housing 128-183, white cable 192-211, back of the vinyl 224-511."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, "..", "..", "..", "imports", "billboards", "board_steel.png")
N = 512; rng = np.random.default_rng(7)
def noise(h, w, sx, sy):
    a = gaussian_filter(rng.standard_normal((h, w)), (sy, sx), mode=("reflect", "wrap")); return a / (a.std() + 1e-9)
def lerp(a, b, t): return a + (np.asarray(b, float) - a) * t[..., None]
im = np.zeros((N, N, 3), float)
# green paint: chalky from the sun, rain streaks down, rust where the paint broke
h = 232; g = np.ones((h, N, 3)) * [72, 112, 84]
g *= (1 + 0.035 * noise(h, N, 30, 60) + 0.018 * noise(h, N, 1.2, 1.2))[..., None]
g = lerp(g, [104, 134, 112], np.clip(0.18 * noise(h, N, 26, 18), 0, .35))
st = np.clip(noise(h, N, 1.6, 46) - 0.7, 0, 1.6) * 0.17; g = lerp(g, [46, 58, 46], st)
rust = np.clip(noise(h, N, 2.6, 3.2) * .7 + noise(h, N, 12, 14) * .6 - 1.75, 0, 1); rust = np.clip(rust * 2.4, 0, .85)
run = np.zeros_like(rust)
for y in range(1, h): run[y] = np.maximum(rust[y], run[y - 1] * 0.955)
g = lerp(g, [120, 74, 44], np.clip(gaussian_filter(run, (0, .8)) * .38, 0, .5)); g = lerp(g, [96, 54, 32], rust)
im[0:232] = g
# galvanised
h = 72; g = np.ones((h, N, 3)) * [150, 154, 154]
g *= (1 + 0.05 * noise(h, N, 5, 5) + 0.03 * noise(h, N, 1, 1) + 0.04 * noise(h, N, 40, 10))[..., None]
g = lerp(g, [116, 88, 64], np.clip(noise(h, N, 5, 4) * .5 - .75, 0, .5)); im[232:304] = g
# folded vinyl edge, laced every 512/24 px to the frame
h = 72; g = np.ones((h, N, 3)) * [206, 204, 196]
fold = 0.05 * noise(h, N, 7, 26); g *= (1 + fold)[..., None]; g = lerp(g, [138, 130, 116], np.clip(.25 * noise(h, N, 16, 9), 0, .5))
e = Image.fromarray(np.uint8(np.clip(g, 0, 255))).resize((N * 3, h * 3)); d = ImageDraw.Draw(e)
for i in range(24):
    x = (i + .5) * N * 3 / 24
    for a, b in (((x - 22, 40), (x + 22, 172)),):
        d.line([a, b], fill=(34, 34, 36), width=6)
    for (px, py) in ((x - 22, 40), (x + 22, 172)): d.ellipse([px - 8, py - 8, px + 8, py + 8], fill=(96, 98, 100), outline=(40, 40, 42), width=3)
d.rectangle([0, 0, N * 3, 14], fill=(176, 174, 166)); d.rectangle([0, h * 3 - 14, N * 3, h * 3], fill=(150, 148, 140))
im[304:376] = np.asarray(e.resize((N, h), Image.LANCZOS), float)
# walkway grating: bearing bars and cross bars over dark gaps
h = 72; g = np.ones((h, N, 3)) * [46, 48, 48]; xx, yy = np.meshgrid(np.arange(N), np.arange(h))
g[(yy % 9) < 4] = [132, 136, 134]; g[(xx % 32) < 3] = [150, 152, 150]; g[:6] = g[-6:] = [146, 150, 150]
g *= (1 + 0.07 * noise(h, N, 6, 6))[..., None]; im[376:448] = g
# patches
p = np.ones((64, 124, 3)) * [150, 146, 138]; p *= (1 + .06 * noise(64, 124, 6, 6) + .05 * noise(64, 124, .8, .8))[..., None]; p = lerp(p, [92, 86, 74], np.clip(.3 * noise(64, 124, 10, 8), 0, .5)); im[448:512, 0:124] = p
p = np.ones((64, 64, 3)) * [66, 68, 70]; p *= (1 + .05 * noise(64, 64, 3, 3))[..., None]; p[8:56:8, :] *= .72; im[448:512, 124:188] = p
im[448:512, 188:218] = np.array([198, 198, 192]) * (1 + .05 * noise(64, 30, 3, 9))[..., None]
p = np.ones((64, 294, 3)) * [172, 172, 166]; p *= (1 + .035 * noise(64, 294, 9, 20))[..., None]; p = lerp(p, [120, 114, 100], np.clip(.22 * noise(64, 294, 18, 10), 0, .45)); p[:, 60::74] *= .84; im[448:512, 218:512] = p
Image.fromarray(np.uint8(np.clip(im, 0, 255))).save(OUT); print("saved", os.path.normpath(OUT))
