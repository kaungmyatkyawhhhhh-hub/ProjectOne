"""art/exit_sign.png: white figure running up a stair, arrow up, on emergency green. Our own drawing. 1024 x 474 (the lamp's face 6.52 x 2.82)."""
import math, os
from PIL import Image, ImageDraw, ImageFilter
D = os.path.dirname(os.path.abspath(__file__)); k = 4; W, H = 1024, 444
g = Image.new('RGB', (W * k, H * k), (8, 150, 84)); d = ImageDraw.Draw(g)
for y in range(H * k):                                   # the lamp behind the face: a little brighter in the middle
    t = 1 - abs(y / (H * k) - .5) * 1.1
    d.line([(0, y), (W * k, y)], fill=(int(4 + 14 * t), int(128 + 44 * t), int(70 + 34 * t)))
w = (250, 255, 250)
def limb(pts, r):
    p = [(x * k, y * k) for x, y in pts]; d.line(p, fill=w, width=int(2 * r * k), joint='curve')
    for x, y in p: d.ellipse([x - r * k, y - r * k, x + r * k, y + r * k], fill=w)
# the stair, from bottom left up to the right
x, y, sx, sy = 96, 404, 88, 50; st = [(x, y)]
for i in range(5): st += [(x + sx * i, y - sy * i), (x + sx * (i + 1), y - sy * i)]; st += [(x + sx * (i + 1), y - sy * (i + 1))]
st = st[1:-1]; limb(st, 9)
# the runner: leans forward, front knee high
hip = (300, 214); neck = (342, 118)
limb([hip, neck], 27); d.ellipse([(372 - 31) * k, (66 - 31) * k, (372 + 31) * k, (66 + 31) * k], fill=w)
limb([hip, (366, 200), (372, 262)], 18); limb([(372, 262), (398, 258)], 11)          # front leg up on the step
limb([hip, (262, 276), (196, 296)], 18); limb([(196, 296), (184, 322)], 11)          # back leg pushes off
limb([(338, 128), (400, 158), (440, 116)], 13); limb([(334, 126), (268, 142), (252, 196)], 13)
# the arrow up
ax = 800; d.polygon([((ax) * k, 52 * k), ((ax + 122) * k, 196 * k), ((ax + 46) * k, 196 * k), ((ax + 46) * k, 392 * k), ((ax - 46) * k, 392 * k), ((ax - 46) * k, 196 * k), ((ax - 122) * k, 196 * k)], fill=w)
g = g.resize((W, H), Image.LANCZOS); g.save(os.path.join(D, 'art', 'exit_sign.png')); print('ok')
