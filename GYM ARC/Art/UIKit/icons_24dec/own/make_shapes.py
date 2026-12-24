# python make_shapes.py : the plain white / black see-through patterns of the menus (Config/IconArt Shape). Patterns only, no picture of anything.
# steel look (24 Dec, numbers from Art/UIKit/gym_steel_24dec): slab, tread, rubber, relief, rim. plate stays for round things.
import numpy as np, os
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); S = 4
def save(rgba, name): Image.fromarray(np.clip(rgba * 255 + .5, 0, 255).astype(np.uint8)).save(os.path.join(H, name))
def white(a, name): save(np.dstack([np.ones(a.shape)] * 3 + [a]), name)
def small(a, n=S): h, w = a.shape; return a.reshape(h // n, n, w // n, n).mean((1, 3))
def rounded(n, box, r):
    im = Image.new('L', (n * S,) * 2); ImageDraw.Draw(im).rounded_rectangle([box[0] * S, box[1] * S, box[2] * S - 1, box[3] * S - 1], r * S, fill=255); return small(np.asarray(im) / 255)
def layers(list_): # [(cover 0-1, light 0 / 1)] painted one over the other -> grey + alpha
    c = np.zeros(list_[0][0].shape); a = np.zeros_like(c)
    for cover, light in list_:
        c = c * a * (1 - cover) + light * cover; a = a + cover - a * cover; c = np.where(a > 1e-4, c / np.maximum(a, 1e-4), .5)
    return np.dstack([c, c, c, a])
# plate: 256 px, corner 64; slab: 256 px, corner 16. Both have 16 px of nothing round them (so a tilted edge stays smooth)
white(rounded(256, (16, 16, 240, 240), 64), 'shape_plate.png')
white(rounded(256, (16, 16, 240, 240), 16), 'shape_slab.png')
# tread: one 44 x 44 tile of tread plate, four lozenges: shadow, body, light line on top
N = 256 * S; v, u = (np.mgrid[0:N, 0:N] + .5) * 44 / N
def lozenge(cx, cy, turn, x, y, w, h, r):
    t = np.radians(turn); dx, dy = (u - cx + 22) % 44 - 22, (v - cy + 22) % 44 - 22
    px, py = dx * np.cos(t) + dy * np.sin(t), -dx * np.sin(t) + dy * np.cos(t)
    qx, qy = np.abs(px - x - w / 2) - w / 2 + r, np.abs(py - y - h / 2) - h / 2 + r
    return small((np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r < 0).astype(float))
parts = []
for cx, cy, turn in ((11, 11, 45), (33, 11, -45), (11, 33, -45), (33, 33, 45)):
    parts += [(lozenge(cx, cy, turn, -8, -1.6, 16, 5, 2.5) * .30, 0), (lozenge(cx, cy, turn, -8, -2.5, 16, 4.6, 2.3) * .26, 1), (lozenge(cx, cy, turn, -6.5, -2.2, 12, 1.5, .7) * .40, 1)]
save(layers(parts), 'shape_tread.png')
# rubber: grain and flecks of a gym floor (the same picture as in the drawings)
Image.open(os.path.join(H, '../../gym_steel_24dec/how it was made/rubber.png')).convert('RGBA').save(os.path.join(H, 'shape_rubber.png'))
# relief: a round weight plate pressed into steel, only light and shadow
v, u = ((np.mgrid[0:N, 0:N] + .5) / N - .5) * 100; d = np.hypot(u, v); ang = np.degrees(np.arctan2(v, u))
disc = lambda r: small((d < r).astype(float)); ring = lambda r, w: small((np.abs(d - r) < w / 2).astype(float))
def arc(r, w, up, wide): # a light line along the upper (or lower) edge, softer at its ends
    a = np.abs(((ang + 90 if up else ang - 90) + 180) % 360 - 180); return small((np.abs(d - r) < w / 2) * np.clip((wide - a) / 14, 0, 1))
# (three grip slots, so nobody and no picture check can take plain rings for anything else than a gym plate: a fresh viewer's remark, 24 Dec)
def slots(grow, lower=0):
    o = np.zeros_like(d)
    for g in (-90, 30, 150):
        a = np.clip(((ang - g + 180) % 360 - 180), -30, 30); q = np.radians(g + a); o = np.maximum(o, np.hypot(u - 26 * np.cos(q), v - lower - 26 * np.sin(q)) < 4.2 + grow)
    return o
cut = small(slots(0).astype(float)); lip = small(np.clip(slots(1.3, .6).astype(float) - slots(0), 0, 1))
save(layers([(disc(48) * .20, 0), (ring(48, 2.4) * .40, 0), (arc(46.5, 2, True, 84) * .55, 1), (disc(37) * .10, 1), (ring(37, 1.8) * .32, 0), (arc(36, 1.6, False, 78) * .40, 1), (lip * .34, 1), (cut * .42, 0), (disc(13) * .28, 0), (arc(13, 1.6, True, 78) * .5, 1)]), 'shape_relief.png')
# rim (9-slice 176 px, 4 px = 1 px of the drawing, 16 empty px round it): a 2 px line of light, then a glow of 14 px inwards
y, x = np.mgrid[0:176 * S, 0:176 * S] / S + .5 / S; qx, qy = np.abs(x - 88) - 72 + 6, np.abs(y - 88) - 72 + 6
inn = -(np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - 6)
white(small(np.where(inn < 0, 0, np.where(inn < 8, .94, .42 * np.clip(1 - (inn - 8) / 56, 0, 1) ** 2))), 'shape_rim.png')
