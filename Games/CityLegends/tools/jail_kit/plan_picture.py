"""plan_picture.py <out.jpg>: the plot plan drawn from plan.json (seen from above, the road at the foot)."""
import json, os, sys, math
from PIL import Image, ImageDraw, ImageFont
D = os.path.dirname(os.path.abspath(__file__)); P = json.load(open(os.path.join(D, 'plan.json')))
S = 7; X0, X1, Z0, Z1 = -112, 112, -66, 162
W, H = int((X1 - X0) * S), int((Z1 - Z0) * S); im = Image.new('RGB', (W, H), (120, 146, 96)); d = ImageDraw.Draw(im, 'RGBA')
f = lambda n: ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf', n)
# from the road: +X is on the left
def q(x, z): return ((X1 - x) * S, (Z1 - z) * S)
def box(x0, x1, z0, z1, c, o=None): a, b = q(x1, z1), q(x0, z0); d.rectangle([a, b], fill=c, outline=o)
def word(x, z, s, n=22, c=(20, 26, 34)): d.text(q(x, z), s, fill=c, font=f(n), anchor='mm')
box(-112, 112, -66, -47, (70, 72, 76)); box(-112, 112, -47, -39.5, (176, 174, 166)); word(0, -57, 'No.1 Industrial Road', 26, (240, 240, 236)); word(0, -43, 'pavement', 16)
box(-101, 101, -22, 56, (112, 114, 118)); box(-88, -56, -40, -22, (112, 114, 118)); box(61, 87, -40, -22, (112, 114, 118))
box(-96, -48, 60, 96, (222, 214, 190)); box(-48, 24, 56, 100, (240, 230, 204)); box(-48, -18, 100, 152, (206, 212, 200)); box(-18, 98, 100, 152, (200, 184, 152)); box(24, 98, 62, 100, (200, 184, 152))
box(-18, -8, 114, 126, (96, 132, 150)); box(86, 96, 139, 150, (150, 150, 146))
for b in P['solid']:
    if b.get('clear') or b.get('glass') or b.get('roof') or b.get('ground') or b['n'] in ('Floor', 'Ceil', 'MainRoof', 'PorchRoof', 'PorchFloor', 'Step', 'Tower', 'TowerCabin') or 't' == b['n'][-2:-1]: continue
    (x0, _, z0), (x1, _, z1) = b['lo'], b['hi']; box(x0, x1, z0, z1, (58, 64, 72) if b['n'][:4] in ('Main', 'Gara', 'Cell', 'Yard', 'Part', 'Fron') else (150, 112, 78))
def arrow(pts, c, w=5):
    r = [q(*p) for p in pts]; d.line(r, fill=c, width=w, joint='curve'); (ax, ay), (bx, by) = r[-2], r[-1]; a = math.atan2(by - ay, bx - ax)
    d.polygon([(bx + 12 * math.cos(a), by + 12 * math.sin(a))] + [(bx + 12 * math.cos(a + s), by + 12 * math.sin(a + s)) for s in (2.5, -2.5)], fill=c)
R, G, B = (206, 62, 48, 255), (36, 140, 78, 255), (44, 96, 200, 255)
arrow([(-26, 128), (-26, 92), (12, 92), (12, 78), (-12, 66), (-12, 48)], R); arrow([(-26, 106), (-14, 106), (0, 132), (-10, 143), (-30, 140), (-47, 102), (-50, 94), (-70, 78), (-72, 54)], G); arrow([(-14, 106), (40, 110), (66, 134), (74, 126), (74, -14)], B)
for i, z in enumerate((106.35, 119.05, 131.75, 144.45)): word(-41, z + 2, 'cell %d' % (i + 1), 15)
for x, z, s, n in ((-72, 88, 'garage, 3 patrol cars', 19), (-4, 62, 'front desk', 18), (-10, 96, 'back hall', 16), (-40, 92, 'lockers', 14), (46, 146, 'yard', 24), (74, 104, 'supply truck', 17), (91, 144, 'tower', 15), (0, 30, 'forecourt', 24), (35, 22, '3 patrol cars', 16), (-72, -10, 'drive', 18), (74, 20, 'truck gate drive', 17), (0, -14, 'your car after the jail', 18), (-13, 120, 'shade', 14), (-13, 146, 'crates', 14)): word(x, z, s, n)
for y, c, s in ((-24, R, '1  front door: two gates on a clock, two cameras'), (-28.5, G, '2  roof: crates, two cameras, a jump, the garage roof'), (-33, B, '3  truck: the lamp in the yard, then hide in the box')): d.line([q(108, y), q(100, y)], fill=c, width=6); d.text(q(98, y), s, fill=(20, 26, 34), font=f(16), anchor='lm')
im.resize((W * 3 // 4, H * 3 // 4), Image.LANCZOS).save(sys.argv[1], quality=88); print(sys.argv[1], im.size)
