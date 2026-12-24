"""menu_photos.py: seven product photos for the menus (25 Dec 2026), taken in the same studio as the Robux shop's and the jobs' photos: the
lamps, the camera, the render loop, the cut-out and the finish are shop_photos.py's and job_photos.py's; only the seven things are here.
  python tools/ui_pack/menu_photos.py render <picture ...|all> [draft]   Blender, one at a time (takes build/swarm/heavy.lock) -> OUT/raw
  python tools/ui_pack/menu_photos.py finish <picture ...|all>           -> imports/ui_pack/menuphotos/<picture>.png
  python tools/ui_pack/menu_photos.py sheet                              -> imports/ui_pack/menuphotos/_sheet.jpg
Pictures: garage_space blueprints house_keys for_sale trophy speed_camera odometer
Each thing is built with its face to -y and turned to the lens with face() (the camera stands at 33 degrees, as in shop_photos)."""
import ast
import glob
import json
import math
import os
import sys

os.environ.setdefault('SHOPPHOTOS', 'C:/Users/kaung/AppData/Local/Temp/claude/s/577480529949/scratchpad/menuphotos')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shop_photos as SP
import job_photos as JP

HERE = SP.HERE
DEST = HERE + '/imports/ui_pack/menuphotos'
MENU = 'garage_space blueprints house_keys for_sale trophy speed_camera odometer'.split()
NAVY = (27, 34, 52)


# ---------------------------------------------------------------- the printed things
def art(out):
    """the floor plan, the FOR SALE board, the chequered cloth, the gauge's face"""
    from PIL import Image, ImageDraw, ImageFont
    os.makedirs(out, exist_ok=True)
    oswald = sorted(glob.glob(os.path.expandvars('%LOCALAPPDATA%/Roblox/Versions/*/content/fonts/Oswald-Bold.ttf')))
    oswald = oswald[0] if oswald else 'C:/Windows/Fonts/arialbd.ttf'

    def fitted(d, t, box_, fill, font=oswald):
        x0, y0, x1, y1 = box_; s = 1600
        while True:
            q = ImageFont.truetype(font, s); b = q.getbbox(t)
            if b[2] - b[0] <= x1 - x0 and b[3] - b[1] <= y1 - y0:
                break
            s -= 6
        d.text(((x0 + x1 - b[0] - b[2]) / 2, (y0 + y1 - b[1] - b[3]) / 2), t, font=q, fill=fill)

    # the plan: 3000 x 2000, white on blueprint blue; no words, no numbers
    W, H = 3000, 2000
    blue, thin, ink = (18, 74, 158), (40, 98, 182), (244, 249, 255)
    im = Image.new('RGB', (W, H), blue); d = ImageDraw.Draw(im)
    for i in range(0, W, 100):
        d.line((i, 0, i, H), fill=thin, width=3)
    for i in range(0, H, 100):
        d.line((0, i, W, i), fill=thin, width=3)
    d.rectangle((70, 70, W - 71, H - 71), outline=ink, width=12)
    L = lambda *p, w=8: d.line(p, fill=ink, width=w)
    wall_ = lambda x0, y0, x1, y1, t=34: d.rectangle((min(x0, x1) - t / 2, min(y0, y1) - t / 2, max(x0, x1) + t / 2, max(y0, y1) + t / 2), fill=ink)
    X0, X1, X2, X3, Y0, Y1, Y2 = 420, 1180, 1720, 2480, 380, 1010, 1620

    def gap(x0, y0, x1, y1):
        d.rectangle((x0, y0, x1, y1), fill=blue)

    def glass_(x0, y0, x1, y1):  # a window: the wall opened, three thin lines
        up = abs(x1 - x0) < abs(y1 - y0)
        if up:
            gap(x0 - 22, y0, x0 + 22, y1)
            for o in (-16, 0, 16):
                L(x0 + o, y0, x0 + o, y1, w=6)
        else:
            gap(x0, y0 - 22, x1, y0 + 22)
            for o in (-16, 0, 16):
                L(x0, y0 + o, x1, y0 + o, w=6)

    def door_(x, y, r, a0, leaf):  # hinge, width, the arc's first angle, the leaf's angle
        d.arc((x - r, y - r, x + r, y + r), a0, a0 + 90, fill=ink, width=6)
        a = math.radians(leaf); L(x, y, x + r * math.cos(a), y + r * math.sin(a), w=12)
    for q in ((X0, Y0, X3, Y0), (X0, Y0, X0, Y2), (X0, Y2, X3, Y2), (X3, Y0, X3, Y2)):
        wall_(*q)
    for q in ((X1, Y0, X1, Y2), (X0, Y1, X2, Y1), (X2, Y0, X2, Y2)):
        wall_(*q, t=24)
    for q in ((560, Y0, 980, Y0), (1300, Y0, 1600, Y0), (X0, 1180, X0, 1450), (560, Y2, 1000, Y2), (X3, 560, X3, 900)):
        glass_(*q)
    gap(X1 - 14, 1100, X1 + 14, 1280); door_(X1, 1100, 180, 90, 180)
    gap(X1 - 14, 700, X1 + 14, 880); door_(X1, 880, 180, 180, 180)
    gap(1240, Y1 - 14, 1420, Y1 + 14); door_(1240, Y1, 180, 270, 270)
    gap(1350, Y2 - 20, 1560, Y2 + 20); door_(1350, Y2, 210, 270, 270)
    gap(1830, Y2 - 20, 2370, Y2 + 20); L(1830, Y2 - 12, 2370, Y2 - 12, w=6); L(1830, Y2 + 12, 2370, Y2 + 12, w=6)  # the garage door
    # a car in the garage, from above
    d.rounded_rectangle((1950, 800, 2250, 1470), 90, outline=ink, width=9); d.rounded_rectangle((1995, 980, 2205, 1330), 46, outline=ink, width=7)
    L(1995, 1090, 2205, 1090, w=6); L(1995, 1250, 2205, 1250, w=6)
    # the stairs, a bed, a sofa, a table with chairs, the bath
    for i in range(9):
        L(1500 + 22 * i, 420, 1500 + 22 * i, 620, w=6)
    d.rounded_rectangle((560, 480, 900, 800), 24, outline=ink, width=8); d.rounded_rectangle((590, 500, 715, 580), 20, outline=ink, width=6); d.rounded_rectangle((745, 500, 870, 580), 20, outline=ink, width=6); L(560, 620, 900, 620, w=6)
    d.rounded_rectangle((480, 1140, 610, 1500), 30, outline=ink, width=8); d.rounded_rectangle((720, 1230, 860, 1410), 12, outline=ink, width=6)
    d.ellipse((1330, 1190, 1570, 1430), outline=ink, width=8)
    for a in range(0, 360, 90):
        x, y = 1450 + 165 * math.cos(math.radians(a)), 1310 + 165 * math.sin(math.radians(a)); d.ellipse((x - 34, y - 34, x + 34, y + 34), outline=ink, width=6)
    d.rounded_rectangle((1230, 440, 1400, 640), 50, outline=ink, width=7)
    # measure lines outside, the title box
    for y, xs in ((250, (X0, X1, X2, X3)), (1760, (X0, X2, X3))):
        L(xs[0], y, xs[-1], y, w=6)
        for x in xs:
            L(x, y - 45, x, y + 45, w=6); L(x - 26, y + 26, x + 26, y - 26, w=9)
    L(270, Y0, 270, Y2, w=6)
    for y in (Y0, Y1, Y2):
        L(225, y, 315, y, w=6); L(244, y + 26, 296, y - 26, w=9)
    d.rectangle((2600, 1300, W - 77, H - 77), fill=blue, outline=ink, width=9)
    for y, w in ((1390, 250), (1470, 190), (1550, 225)):
        d.rectangle((2650, y, 2650 + w, y + 20), fill=ink)
    L(2600, 1640, W - 71, 1640, w=7); d.ellipse((2690, 1690, 2850, 1850), outline=ink, width=8); d.polygon([(2770, 1700), (2806, 1812), (2770, 1784), (2734, 1812)], fill=ink)  # north
    im.save(out + '/plan.png')

    # the board
    W, H = 2400, 1640
    im = Image.new('RGB', (W, H), (190, 12, 18)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((60, 60, W - 61, H - 61), 70, outline=(250, 250, 248), width=26)
    fitted(d, 'FOR', (200, 170, W - 200, 775), (252, 252, 250)); fitted(d, 'SALE', (200, 865, W - 200, 1470), (252, 252, 250))
    im.save(out + '/for_sale.png')

    # the chequered cloth: 8 x 5
    k = 200
    im = Image.new('RGB', (8 * k, 5 * k), (238, 238, 236)); d = ImageDraw.Draw(im)
    for i in range(8):
        for j in range(5):
            if (i + j) % 2:
                d.rectangle((i * k, j * k, i * k + k - 1, j * k + k - 1), fill=(14, 14, 16))
    im.save(out + '/chequer.png')

    # the gauge: 0 to 160 over 270 degrees, the last twenty in red; a mileage counter
    N = 2400; c = N / 2
    im = Image.new('RGB', (N, N), (4, 4, 5)); d = ImageDraw.Draw(im)
    white, red = (250, 250, 250), (225, 24, 20)
    at = lambda r, s: (c + 0.955 * r * c * math.cos(math.radians(225 - 270 * s / 160)), c - 0.955 * r * c * math.sin(math.radians(225 - 270 * s / 160)))
    d.ellipse((c * 0.02, c * 0.02, N - c * 0.02, N - c * 0.02), fill=(5, 5, 6))
    d.ellipse((c * 0.42, c * 0.42, N - c * 0.42, N - c * 0.42), fill=(3, 3, 4), outline=(44, 45, 50), width=8)
    a = lambda s: -(225 - 270 * s / 160)
    q = c * 0.115; d.arc((q, q, N - q, N - q), a(140), a(160), fill=red, width=64)
    for s in range(0, 161, 5):
        big = s % 20 == 0; mid = s % 10 == 0
        d.line((*at(0.925, s), *at(0.775 if big else 0.825 if mid else 0.865, s)), fill=red if s >= 140 else white, width=40 if big else 24 if mid else 13)
    f = ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', 205)
    for s in range(0, 161, 20):
        t = str(s); b = f.getbbox(t); x, y = at(0.625 if s < 100 else 0.605, s)
        d.text((x - (b[0] + b[2]) / 2, y - (b[1] + b[3]) / 2), t, font=f, fill=white)
    f = ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', 128); b = f.getbbox('km/h')
    d.text((c - (b[0] + b[2]) / 2, c * 1.60 - (b[1] + b[3]) / 2), 'km/h', font=f, fill=(206, 208, 212))
    # the counter: five drums, each round (dark above and below)
    w, h, y0 = 118, 170, c * 1.27; x0 = c - 2.5 * w
    d.rounded_rectangle((x0 - 22, y0 - 22, x0 + 5 * w + 22, y0 + h + 22), 22, fill=(70, 72, 78))
    f = ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', 142)
    for i, t in enumerate('04728'):
        last = i == 4
        for y in range(h):
            v = 0.30 + 0.70 * math.sin(math.pi * (y + 0.5) / h) ** 0.7; g = (232, 232, 228) if last else (30, 31, 34)
            d.line((x0 + i * w + 3, y0 + y, x0 + (i + 1) * w - 4, y0 + y), fill=tuple(int(e * v) for e in g))
        b = f.getbbox(t); d.text((x0 + (i + 0.5) * w - (b[0] + b[2]) / 2, y0 + h / 2 - (b[1] + b[3]) / 2), t, font=f, fill=(20, 20, 22) if last else (240, 240, 240))
    im.save(out + '/speedo.png')


# ---------------------------------------------------------------- Blender
def in_blender(names, draft):
    """job_photos' helpers and shop_photos' Blender half run here as they are; our pictures take the place of their own"""
    g = globals()
    mine = set(g)
    g.update({k: v for k, v in vars(SP).items() if not k.startswith('__') and k not in mine}, names=names, draft=draft)
    half = next(n for n in ast.parse(open(SP.__file__, encoding='utf-8').read()).body if isinstance(n, ast.FunctionDef) and n.name == 'in_blender')
    jobs = [n for n in ast.parse(open(JP.__file__, encoding='utf-8').read()).body if isinstance(n, ast.FunctionDef) and n.name not in mine]
    exec(compile(ast.Module(jobs, []), JP.__file__, 'exec'), g)
    exec(compile(ast.Module(half.body[:-1], []), SP.__file__, 'exec'), g)
    g['pics'] = {n: g[n] for n in MENU}
    exec(compile(ast.Module(half.body[-1:], []), SP.__file__, 'exec'), g)  # its render loop


def face(turn=0, k=1.0):
    """what looks to -y looks into the lens; turn > 0 shows its left side, < 0 its right side"""
    return R('Z', 33 + turn) @ S(k)


def soft_light(c, k=1.0, walls=0.10, front=0, low=True):
    """cash_light with paler studio walls (metal that turns away from the lamps does not go black), one more lamp beside the lens for what is
    printed upright, and without the low strip if it would stand in a glass"""
    old = set(bpy.data.objects)
    cash_light(c)
    for o in [o for o in bpy.data.objects if o not in old and o.type == 'LIGHT']:
        o.data.energy *= k
        if not low and o.location.y < -8:
            bpy.data.objects.remove(o)
    room(walls)
    if front:
        c = V(c); lamp(c + V((1.5, -9.0, 2.6)), c, 4, 3, front)


def shell(vs, nx, ny, material, uv=None, thick=0.012, smooth=60, back=None):
    """a sheet of nx x ny points with a thickness; back = another material behind"""
    fs = [(j * nx + i, j * nx + i + 1, (j + 1) * nx + i + 1, (j + 1) * nx + i) for j in range(ny - 1) for i in range(nx - 1)]
    me = bpy.data.meshes.new('sheet'); me.from_pydata([tuple(v) for v in vs], [], fs)
    if uv:
        l = me.uv_layers.new(name='UVMap'); l.data.foreach_set('uv', [q for f in fs for i in f for q in uv[i]])
    o = P.add('sheet', me, material, smooth)
    if back:
        me.materials.append(P.M(back))
    m = o.modifiers.new('t', 'SOLIDIFY'); m.thickness = thick; m.offset = -1
    if back:
        m.material_offset = 1; m.material_offset_rim = 1
    return o


# ---------------------------------------------------------------- 1: the empty garage (metres)
def tyre(r=0.32, w=0.20):
    """one tyre lying down, its foot at z = 0: shoulders, three grooves round the tread, a bead"""
    rb = plain('tyrerubber', (0.017, 0.017, 0.018), 0.62, spec=0.4)
    g = []
    for i in range(3):
        z = w * (0.28 + 0.22 * i); g += [(r, z - 0.007), (r - 0.012, z - 0.006), (r - 0.012, z + 0.006), (r, z + 0.007)]
    prof = [(r * 0.60, 0.022), (r * 0.64, 0.004), (r * 0.80, 0.0), (r * 0.93, 0.010), (r * 0.985, 0.030)] + g + [(r * 0.985, w - 0.030), (r * 0.93, w - 0.010), (r * 0.80, w), (r * 0.64, w - 0.004), (r * 0.60, w - 0.022), (r * 0.70, w - 0.040), (r * 0.80, w / 2), (r * 0.70, 0.040)]
    out = [lathe(prof, rb, 96, closed=True, smooth=35)]
    for i in range(48):  # the cross cuts of the shoulders
        for z in (w * 0.14, w * 0.86):
            out.append(put(box(0.020, 0.007, w * 0.20, plain('tyrecut', (0.004, 0.004, 0.004), 0.8), 0), R('Z', i * 7.5) @ T(r * 0.985, 0, z)))
    return out


def garage_space():
    before = set(bpy.data.objects)
    W, D, H, t = 4.5, 4.9, 3.10, 0.20
    white = surface('gwall', None, 1, (0.80, 0.80, 0.785), (0.55, 0.75), spec=0.3)
    inner = plain('ginner', (0.80, 0.78, 0.74), 0.75, spec=0.2)
    dark = surface('gtrim', None, 1, (0.050, 0.054, 0.062), (0.40, 0.46), spec=0.4)
    conc = surface('gslab', None, 1, (0.46, 0.46, 0.45), (0.6, 0.8), spec=0.25)
    epoxy = plain('gepoxy', (0.40, 0.405, 0.41), 0.30, spec=0.4)
    yellow = surface('gpaint', None, 1, (0.86, 0.47, 0.010), (0.45, 0.6), spec=0.4)
    steel = plain('gsteel', (0.60, 0.61, 0.63), 0.28, 1.0)
    # the slab runs out in front, the bay with it
    F = -2.35
    P.plate([P.rrect(W + 0.7, D - F + 0.35, 0.12, 0, (D + F) / 2)], 0.22, conc, 0.02, -0.11)
    box(W - 2 * t - 0.004, D - t - 0.02, 0.05, epoxy, 0, (0, (D - t) / 2 + 0.012, -0.021))  # top 4 mm over the slab
    b0, b1, hw, lw = -2.10, 4.02, 1.38, 0.16
    for s in (-1, 1):
        box(lw, b1 - b0, 0.05, yellow, 0, (s * hw, (b0 + b1) / 2, -0.015))  # top 1 cm
    box(2 * hw - lw - 0.002, lw, 0.05, yellow, 0, (0, b1 - lw / 2, -0.015))
    for x in (-0.62, 0.62):  # wheel stops
        put(P.loft([[(q, y, z) for y, z in ((-0.085, 0), (-0.065, 0.10), (0.065, 0.10), (0.085, 0))] for q in (-0.42, -0.40, 0.40, 0.42)], plain('gstop', (0.02, 0.02, 0.022), 0.6)), T(x, 3.55, 0.0045))
        for q in (-0.22, 0.22):
            box(0.12, 0.134, 0.004, yellow, 0, (x + q, 3.55, 0.107))
    # walls: the opening nearly as wide as the box
    ow, oh = 3.76, 2.58
    wall(T(-W / 2, 0, 0), W, 0, H, white, [(W / 2 - ow / 2, W / 2 + ow / 2, -0.2, oh)], t)
    box(t, D - t - 0.002, H, white, 0, (-W / 2 + t / 2, t + (D - t) / 2, H / 2))
    side = box(t, D - t - 0.002, H, white, 0, (W / 2 - t / 2, t + (D - t) / 2, H / 2))
    P.cut(side, [box(3 * t, 2.3, 0.62, white, 0, (W / 2 - t / 2, 2.65, 2.05))])
    box(W - 2 * t - 0.004, t, H, white, 0, (0, D - t / 2, H / 2))
    # its long high window
    fr = plain('gframe', (0.03, 0.032, 0.036), 0.35, 0.5)
    glow_ = lit('gwin', (1.0, 0.74, 0.42), 1.6, (0.8, 0.7, 0.5))
    for z in (1.77, 2.33):
        box(0.10, 2.3, 0.06, fr, 0.008, (W / 2 - 0.06, 2.65, z))
    for y in (1.53, 2.65, 3.77):
        box(0.09, 0.06, 0.50, fr, 0.008, (W / 2 - 0.06, y, 2.05))
    box(0.012, 2.28, 0.56, glow_, 0, (W / 2 - 0.09, 2.65, 2.05))
    box(0.14, 2.42, 0.05, dark, 0.008, (W / 2 + 0.02, 2.65, 1.715))
    # inside skins, a hair in front of the walls, warm white
    for s in (-1, 1):
        if s < 0:
            box(0.02, D - 2 * t - 0.03, H - 0.05, inner, 0, (s * (W / 2 - t - 0.012), D / 2, H / 2 + 0.02))
    box(W - 2 * t - 0.07, 0.02, H - 0.05, inner, 0, (0, D - t - 0.013, H / 2 + 0.02))
    # a grey band along the foot of the walls inside
    band_ = surface('gband', None, 1, (0.16, 0.20, 0.26), (0.4, 0.55))
    box(W - 2 * t - 0.09, 0.012, 0.85, band_, 0, (0, D - t - 0.031, 0.45)); box(0.012, D - 2 * t - 0.09, 0.85, band_, 0, (-W / 2 + t + 0.030, D / 2, 0.45))
    # the roof: a white slab with a dark metal edge
    box(W + 0.36, D + 0.36, 0.20, white, 0.012, (0, D / 2, H + 0.102)); box(W + 0.44, D + 0.44, 0.09, dark, 0.012, (0, D / 2, H + 0.248)); box(W + 0.30, D + 0.30, 0.05, surface('groof', None, 1, (0.27, 0.28, 0.30), (0.55, 0.65), spec=0.3), 0.01, (0, D / 2, H + 0.284))
    # the roller door rolled up: its hood over the opening, the last slats and the foot rail hang out, guides down both sides
    hood = [(0.0, 0.0), (-0.30, 0.0), (-0.36, 0.06), (-0.36, 0.27), (-0.26, 0.38), (0.0, 0.40)]
    n = len(hood)
    put(mesh([(x, y, z) for x in (-ow / 2 - 0.16, ow / 2 + 0.16) for y, z in hood], [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], dark, smooth=20), T(0, -0.004, oh - 0.01))
    slat = surface('gslat', None, 1, (0.33, 0.35, 0.38), (0.30, 0.42), metal=0.6)
    for i in range(3):
        put(cyl(0.052, ow - 0.05, slat, seg=32), T(-ow / 2 + 0.025, -0.13, oh - 0.055 - 0.088 * i) @ R('Y', 90) @ S(1, 0.34, 1))
    box(ow - 0.03, 0.060, 0.085, steel, 0.010, (0, -0.13, oh - 0.325)); box(ow - 0.05, 0.045, 0.03, plain('grub', (0.012, 0.012, 0.013), 0.7), 0.008, (0, -0.13, oh - 0.382))
    for s in (-1, 1):
        box(0.10, 0.12, oh + 0.02, dark, 0.008, (s * (ow / 2 + 0.055), -0.062, oh / 2)); box(0.012, 0.045, oh - 0.02, plain('gslot', (0.008, 0.008, 0.009), 0.7), 0, (s * (ow / 2 + 0.0035), -0.13 + 0.06, oh / 2))
    # a lamp on each side of the door, up and down
    lampg = lit('goutlamp', (1.0, 0.76, 0.46), 9.0, (0.9, 0.8, 0.6))
    for s in (1,):
        box(0.10, 0.10, 0.24, dark, 0.012, (s * (W / 2 - 0.13), -0.055, 1.75)); box(0.07, 0.07, 0.012, lampg, 0, (s * (W / 2 - 0.13), -0.055, 1.625))
    # inside: two light strips, a red tool cabinet, a tyre stack
    tube = lit('gtube', (1.0, 0.86, 0.66), 7.0, (0.9, 0.85, 0.75))
    for y in (1.3, 3.5):
        box(2.2, 0.16, 0.05, steel, 0.008, (0, y, H - 0.03)); box(2.1, 0.10, 0.03, tube, 0.01, (0, y, H - 0.066))
    red = plain('gred', (0.56, 0.010, 0.010), 0.30, 0, 0.6)
    cab = T(-0.55, D - t - 0.31, 0.0045)
    o = [box(1.05, 0.46, 0.86, red, 0.018, (0, 0, 0.55)), box(1.09, 0.50, 0.035, 'black', 0.010, (0, 0, 1.000))]
    for i, h in enumerate((0.12, 0.12, 0.16, 0.18, 0.22)):
        z = 0.965 - sum((0.12, 0.12, 0.16, 0.18, 0.22)[:i]) - h / 2 + 0.0
        o.append(box(0.97, 0.02, h - 0.022, red, 0.006, (0, -0.236, z))); o.append(box(0.86, 0.028, 0.022, 'polish', 0.006, (0, -0.258, z + h / 2 - 0.040)))
    for x in (-0.44, 0.44):
        for y in (-0.16, 0.16):
            o.append(put(cyl(0.055, 0.04, 'rubber', ch=0.008, seg=32), T(x - 0.02, y, 0.057) @ R('Y', 90)))
    o.append(box(0.62, 0.30, 0.42, red, 0.016, (-0.12, 0.02, 1.230))); o.append(box(0.56, 0.02, 0.12, red, 0.006, (-0.12, -0.137, 1.345))); o.append(box(0.56, 0.02, 0.20, red, 0.006, (-0.12, -0.137, 1.165)))
    for z in (1.385, 1.245):
        o.append(box(0.48, 0.028, 0.020, 'polish', 0.005, (-0.12, -0.156, z)))
    put(o, cab)
    for i in range(4):
        put(tyre(), T(-1.66 + (0.012, -0.010, 0.014, 0.0)[i], 4.24 + (0, 0.012, -0.01, 0.01)[i], 0.005 + 0.2005 * i) @ R('Z', 17 * i))
    bpy.context.view_layer.update()
    k = 0.70; A = face(-19, k) @ T(-0.1, -1.2, 0.222)
    put([o for o in bpy.data.objects if o not in before], A)
    for x, y, z, w in ((0, 1.1, 2.55, 26), (0, 3.4, 2.55, 34), (-0.6, 2.2, 1.7, 8)):
        bulb(A @ V((x, y, z)), w, (1.0, 0.70, 0.40), 0.10)
    cash_light((0, 0, 0.9), 1.1); eye(33, 11, (0, 0, 1.1))


# ---------------------------------------------------------------- 2: the plans and the model house
def paper_roll(L, r0, r1, turns, material, back):
    """a rolled sheet along x, its foot at z = 0"""
    n, nx = int(turns * 48), 14
    vs, uv = [], []
    for j in range(n + 1):
        t = j / n; a = 2 * pi * turns * t; r = r0 + (r1 - r0) * t
        for i in range(nx):
            q = i / (nx - 1); x = (q - 0.5) * L
            vs.append((x + 0.030 * (1 - t) * (1 if q > 0.5 else -1), r * cos(a), r * sin(a) + r1)); uv.append((q, t))
    return shell(vs, nx, n + 1, material, uv, 0.0055, 60, back)


def card_tree(m, h, r, wh):
    """an architect's tree: a white ball on a pin"""
    o = [cyl(0.011, h, plain('pin', (0.42, 0.27, 0.14), 0.5), seg=16), lathe([(r * sin(a), h - r * cos(a) + r * 0.6) for a in np.linspace(0, pi, 28)], wh, 48, smooth=60)]
    return put(o, m)


def model_house():
    """white card on a board: a gabled house with a flat garage wing"""
    wh = surface('card', None, 1, (0.86, 0.86, 0.85), (0.6, 0.75), spec=0.2)
    dk = plain('cardin', (0.10, 0.135, 0.19), 0.35, spec=0.6)
    o = [P.plate([P.rrect(2.86, 1.55, 0.03, 0.12, 0)], 0.055, wh, 0.006, 0.0275)]
    z0 = 0.056
    # the gabled part: its gable to -y
    w, d_, eave, ridge = 0.98, 1.16, 0.70, 1.30
    body = put(P.plate([[(-w / 2, 0), (w / 2, 0), (w / 2, eave), (0, ridge), (-w / 2, eave)]], d_, wh, 0.0), T(-0.42, 0, z0) @ R('X', 90))
    holes = [(-0.42 - 0.17, 0.20, 0.36, 0.46), (-0.42 + 0.27, 0.20, 0.17, 0.44), (-0.42, 0.72, 0.30, 0.34)]  # middle x, foot, wide, high
    P.cut(body, [box(b, 0.10, c, dk, 0, (a, -d_ / 2, z0 + f + c / 2)) for a, f, b, c in [(holes[0][0], 0.16, 0.38, 0.40), (holes[1][0], 0.0, 0.22, 0.52), (holes[2][0], 0.70, 0.30, 0.30)]] + [box(0.10, c, 0.30, dk, 0, (-0.42 + w / 2, y, z0 + 0.36)) for y, c in ((0.32, 0.28),)])
    o.append(body)
    bar = lambda x, y, z, a, b, c: o.append(box(a, b, c, wh, 0, (x, y, z)))
    y = -d_ / 2 + 0.024
    bar(holes[0][0], y, z0 + 0.36, 0.020, 0.020, 0.396); bar(holes[0][0], y + 0.001, z0 + 0.36, 0.376, 0.016, 0.018)
    bar(holes[2][0], y, z0 + 0.85, 0.018, 0.020, 0.296); bar(holes[2][0], y + 0.001, z0 + 0.85, 0.296, 0.016, 0.018)
    o.append(box(0.19, 0.022, 0.485, wh, 0.003, (holes[1][0], y, z0 + 0.245)))
    # the roof: two boards
    a = math.degrees(math.atan2(ridge - eave, w / 2)); L = math.hypot(ridge - eave, w / 2) + 0.13; th = 0.045
    for s in (-1, 1):
        o.append(put(box(L, d_ + 0.20, th, wh, 0.004), T(-0.42, 0, z0 + ridge + 0.004) @ R('Y', s * a) @ T(s * (L / 2 - (0.002 if s > 0 else 0.030)), 0, th / 2 + 0.002)))
    o.append(box(0.17, 0.17, 0.42, wh, 0.004, (-0.66, 0.26, z0 + 1.26)))
    o.append(box(0.21, 0.21, 0.035, wh, 0.004, (-0.66, 0.26, z0 + 1.488)))
    # the wing
    wx, ww, wd, wh_ = 0.62, 1.08, 0.92, 0.60
    wing = box(ww, wd, wh_, wh, 0, (wx + 0.012, 0.06, z0 + wh_ / 2))
    P.cut(wing, [box(0.74, 0.10, 0.44, dk, 0, (wx + 0.05, 0.06 - wd / 2, z0 + 0.22))])
    o.append(wing)
    for i in range(4):
        o.append(box(0.72, 0.022, 0.098, wh, 0.004, (wx + 0.05, 0.06 - wd / 2 + 0.030, z0 + 0.056 + 0.108 * i)))
    o.append(box(ww + 0.10, wd + 0.16, 0.05, wh, 0.004, (wx + 0.062, 0.06, z0 + wh_ + 0.026)))
    card_tree(T(-1.13, -0.40, z0), 0.34, 0.15, wh); card_tree(T(1.37, -0.42, z0), 0.26, 0.12, wh); card_tree(T(1.36, 0.22, z0), 0.36, 0.14, wh)


def blueprints():
    printed('plan', ART + '/plan.png', 0.55, spec=0.3)
    back = plain('planback', (0.50, 0.62, 0.80), 0.7, spec=0.2)
    M0 = face(12, 1.0)
    # the plan: flat in the middle, its short sides roll up a little
    Lx, Ly, nx, ny = 4.3, 2.87, 90, 40
    vs, uv = [], []

    def curl(s, start, r):
        """how far along and how high a point s from the middle lies when the sheet bends up from `start` on a circle"""
        if s <= start:
            return s, 0.0
        a = (s - start) / r
        return start + r * sin(a), r * (1 - cos(a))
    for j in range(ny):
        v = j / (ny - 1)
        for i in range(nx):
            u = i / (nx - 1); s = (u - 0.5) * Lx
            if s < 0:
                x, z = curl(-s, 1.55 + 0.12 * v, 0.62); x = -x
            else:
                x, z = curl(s, 1.72 - 0.10 * v, 0.80)
            c = max(0, abs(v - 0.5) * 2 - 0.72) ** 2 * max(0, abs(u - 0.5) * 2 - 0.4)
            vs.append((x, (v - 0.5) * Ly, z + 0.9 * c + 0.014)); uv.append((u, v))
    sheet_ = shell(vs, nx, ny, 'plan', uv, 0.010, 60, back)
    put(sheet_, M0)
    old = set(bpy.data.objects)
    model_house()
    house = [q for q in bpy.data.objects if q not in old]
    bpy.context.view_layer.update()
    put(house, M0 @ T(0.42, 0.50, 0.016) @ R('Z', 10) @ S(0.86))
    # two rolled plans: one in front, one behind, a paper band and a rubber band round them
    whiteback = plain('rollout', (0.74, 0.79, 0.86), 0.65, spec=0.2)
    a = paper_roll(3.1, 0.10, 0.165, 3.2, whiteback, 'plan')
    put(a, M0 @ T(-0.35, -1.86, 0) @ R('Z', -7))
    rub = plain('rubberband', (0.62, 0.020, 0.018), 0.45)
    for x in (-0.9, 0.95):
        put(sweep([(0, 0.178 * cos(q), 0.178 * sin(q) + 0.165) for q in np.linspace(0, 2 * pi, 60, endpoint=False)], 0.014, rub, seg=12, closed=True), M0 @ T(-0.35, -1.86, 0) @ R('Z', -7) @ T(x, 0, 0) @ R('Z', 5))
    soft_light((0, 0, 0.6), 0.85); eye(33, 33, (0.0, 0.0, 0.42), d=20)


# ---------------------------------------------------------------- 3: the keys
def key(kind, material, teeth):
    """a house key along +x, its bow round the origin, 0.075 thick, its middle at z = 0; the slot the ring goes through lies at x = -0.25"""
    if kind == 0:
        bow = [(0.47 * cos(a), 0.47 * sin(a)) for a in np.linspace(0, 2 * pi, 96, endpoint=False)]
    elif kind == 1:
        bow = P.rrect(0.84, 0.98, 0.27, 0, 0, 14)
    else:  # three soft lobes
        bow = [((0.44 + 0.055 * cos(3 * (a - pi))) * cos(a), (0.47 + 0.045 * cos(3 * (a - pi))) * sin(a)) for a in np.linspace(0, 2 * pi, 120, endpoint=False)]
    ang = lambda p: math.degrees(math.atan2(p[1], p[0])) % 360
    ring_ = sorted((p for p in bow if 26 < ang(p) < 334), key=ang)
    x0, xe = 0.66, 2.16
    low = [(x0 - 0.12, -0.185), (x0 - 0.02, -0.185), (x0, -0.235), (x0 + 0.075, -0.235), (x0 + 0.09, -0.165)]
    x = x0 + 0.20
    for dep in teeth:  # the cuts: a flat floor, sloping sides
        low += [(x, -0.165), (x + 0.055, -0.165 + dep), (x + 0.105, -0.165 + dep), (x + 0.160, -0.165)]; x += 0.200
    low = [p for i, p in enumerate(low) if i == 0 or p != low[i - 1]]
    out = ring_ + low + [(xe - 0.13, -0.165), (xe, -0.03), (xe, 0.04), (xe - 0.10, 0.150), (x0 + 0.09, 0.150), (x0 + 0.075, 0.235), (x0, 0.235), (x0 - 0.02, 0.185), (x0 - 0.12, 0.185)]
    slot = P.rrect(0.17, 0.40, 0.084, -0.25, 0, 8)
    o = P.plate([out, slot[::-1]], 0.075, material, 0.010)
    c = []
    c.append(box(1.32, 0.050, 0.05, material, 0, (x0 + 0.86, 0.055, 0.0425))); c.append(box(1.32, 0.022, 0.05, material, 0, (x0 + 0.86, -0.030, 0.0475)))
    if kind != 1:
        inn = [(p[0] * 0.80, p[1] * 0.80) for p in bow]; hole = P.rrect(0.27, 0.50, 0.13, -0.25, 0, 8)
        inn = [p for p in inn if p[0] > -0.085]
        c.append(P.plate([inn], 0.05, material, 0, 0.0525))
    else:
        c.append(P.plate([P.rrect(0.40, 0.66, 0.12, 0.10, 0, 8)], 0.05, material, 0, 0.0525))
    return P.cut(o, c)


def house_keys():
    M0 = face(0, 1.12)
    nickel, brass = 'keynickel', 'keybrass'
    for n, col in ((nickel, (0.74, 0.75, 0.77)), (brass, (0.90, 0.62, 0.23))):
        def brushed(node, link, b, col=col):  # fine lines along the key
            mp = node('ShaderNodeMapping'); link(node('ShaderNodeTexCoord').outputs['Object'], mp.inputs[0]); mp.inputs['Scale'].default_value = (1.5, 60, 60)
            t = node('ShaderNodeTexNoise'); t.inputs['Scale'].default_value = 1.6; t.inputs['Detail'].default_value = 2; link(mp.outputs[0], t.inputs['Vector'])
            q = node('ShaderNodeBump'); q.inputs['Strength'].default_value = 0.10; q.inputs['Distance'].default_value = 0.01; link(t.outputs['Fac'], q.inputs['Height'])
            bv = node('ShaderNodeBevel', samples=6); bv.inputs['Radius'].default_value = 0.010; link(bv.outputs[0], q.inputs['Normal']); link(q.outputs[0], b.inputs['Normal'])
            b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Metallic'].default_value = 1; b.inputs['Roughness'].default_value = 0.23
        mat(n, brushed)
    C0, R0, w = (-0.35, 0.80), 0.80, 0.030
    mean = -30.0
    zed = lambda deg: 0.105 + 0.085 * cos(math.radians(deg - mean))  # the ring leans on the keys, its far side on the ground
    # the split ring: two turns of flat steel wire
    N_ = 240; path = []
    for i in range(N_ + 1):
        a = 2 * pi * 1.94 * i / N_ + 1.9; lift = 0.052 * (i / N_ - 0.5) * 2
        path.append((C0[0] + R0 * cos(a), C0[1] + R0 * sin(a), zed(math.degrees(a)) + lift * 0.5 + 0.012))
    put(sweep(path, w, 'polish', seg=20, shape=[(x * 1.0, y * 0.85) for x, y in P.circle(1, 20)]), M0)
    # three keys through it, each lying a little on its edge
    for deg, kind, m_, teeth in ((-62, 0, nickel, (0.10, 0.05, 0.13, 0.08, 0.11)), (-31, 1, brass, (0.05, 0.12, 0.08, 0.14, 0.06)), (0, 2, nickel, (0.12, 0.07, 0.05, 0.12, 0.09))):
        a = math.radians(deg)
        at = T(C0[0] + R0 * cos(a), C0[1] + R0 * sin(a), zed(deg) + 0.015)
        put(key(kind, m_, teeth), M0 @ at @ R('Z', deg) @ R('Y', 4.2) @ R('X', -22) @ T(0.25, 0, 0))
    # the tag: a little house of pale wood on its own small ring
    wd = wood('tagwood', (0.42, 0.205, 0.075), (0.80, 0.52, 0.26), 0.35, (0.35, 0.5), along='x', fine=1.5)
    hw, ev = 0.66, 0.0
    out = [(-hw, -0.92), (hw, -0.92), (hw, ev), (hw + 0.17, ev - 0.02), (hw + 0.20, ev + 0.07)]
    out += [(0.52, 0.335), (0.52, 0.62), (0.32, 0.62), (0.32, 0.505), (0.075, 0.715), (0.0, 0.735), (-0.075, 0.715), (-hw - 0.20, ev + 0.07), (-hw - 0.17, ev - 0.02), (-hw, ev)]
    hole = P.circle(0.075, 32, 0, 0.545)
    door_ = P.rrect(0.30, 0.52, 0.02, 0.0, -0.62, 3)
    win = [P.rrect(0.20, 0.20, 0.02, x, -0.36, 3) for x in (-0.40, 0.40)]
    tag = P.plate([out, hole[::-1], door_[::-1]] + [q[::-1] for q in win], 0.13, wd, 0.018, 0.065)
    deg = -118
    a = math.radians(deg); rr = R0 + 0.30
    at = T(C0[0] + rr * cos(a), C0[1] + rr * sin(a), 0.0)
    put(tag, M0 @ at @ R('Z', deg + 90 + 6) @ R('X', 3.5) @ T(0, -0.545, 0))
    put(lathe([(0.075, 0.131), (0.080, 0.137), (0.105, 0.137), (0.110, 0.131), (0.105, 0.128), (0.080, 0.128)], 'polish', 48, closed=True), M0 @ at @ R('Z', deg + 96) @ R('X', 3.5))  # an eyelet
    c = R0 + 0.155
    small = [(c + 0.185 * cos(q), 0.0, 0.165 + 0.185 * sin(q)) for q in np.linspace(0, 2 * pi, 72, endpoint=False)]
    put(sweep(small, 0.022, 'polish', seg=16, closed=True), M0 @ T(*C0, 0) @ R('Z', deg))
    soft_light((0, 0, 0.3), 1.0, 0.32); eye(33, 58, (0.15, 0.0, 0.0), d=17)


# ---------------------------------------------------------------- 4: the yard sign
def for_sale():
    M0 = face(-20, 1.0)
    before = set(bpy.data.objects)
    paint = surface('postpaint', None, 1, (0.84, 0.84, 0.82), (0.32, 0.48), 0.25, spec=0.45)
    w = 0.235
    px, top = -1.47, 3.10
    box(w, w, top + 0.04, paint, 0.022, (px, 0, top / 2 - 0.02))
    # its cap: a board and a low pyramid
    box(w + 0.13, w + 0.13, 0.055, paint, 0.012, (px, 0, top + 0.0275))
    q = (w + 0.07) / 2
    mesh([(px - q, -q, top + 0.056), (px + q, -q, top + 0.056), (px + q, q, top + 0.056), (px - q, q, top + 0.056), (px, 0, top + 0.215)], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (3, 2, 1, 0)], paint, smooth=0)
    # the arm goes through the post
    ax0, ax1, az = px - 0.36, 1.52, 2.74
    t = 0.17
    put(P.plate([[(ax0 + 0.05, -t / 2), (ax1 - 0.09, -t / 2), (ax1, -t / 2 + 0.10), (ax1, t / 2), (ax0, t / 2), (ax0, -t / 2 + 0.05)]], 0.15, paint, 0.014), T(0, 0, az) @ R('X', 90))
    # its bolts
    for s in (-1, 1):
        put(cyl(0.026, 0.02, 'steel', ch=0.006, seg=6), T(px + s * 0.055, -w / 2 - 0.001, az + s * 0.03) @ R('X', 90))
    # the board on two short chains
    bw, bh = 2.52, 1.722
    bz = az - t / 2 - 0.25 - bh / 2; bx = 0.075
    printed('forsale', ART + '/for_sale.png', 0.45, spec=0.15)
    edge = plain('boardedge', (0.46, 0.006, 0.008), 0.30, 0, 0.5)
    board = [P.plate([P.rrect(bw, bh, 0.075)], 0.055, edge, 0.010)]
    pr = P.rrect(bw - 0.026, bh - 0.026, 0.064, n=10)
    board.append(mesh([(x, y, 0.0290) for x, y in pr], [tuple(range(len(pr)))], 'forsale', [(x / bw + 0.5, y / bh + 0.5) for x, y in pr], weld=False))
    put(board, T(bx, 0, bz) @ R('X', 90))
    for s in (-1, 1):
        x = bx + s * (bw / 2 - 0.27)
        link_ = lambda z, turn: put(sweep([(0.030 * cos(q), 0, 0.052 * sin(q)) for q in np.linspace(0, 2 * pi, 32, endpoint=False)], 0.0105, 'steel', seg=12, closed=True), T(x, 0, z) @ R('Z', turn))
        up, low = az - t / 2, bz + bh / 2
        n = 4
        for i in range(n):
            link_(up - 0.035 - (up - low - 0.02) * i / (n - 1), 0 if i % 2 else 90)
        cyl(0.030, 0.012, 'steel', seg=24).location = (x, 0, up - 0.0125)
        put(box(0.050, 0.075, 0.075, 'steel', 0.010), T(x, 0, low + 0.004))
    # tufts of grass at its foot: (where, how wide, how tall, blades), short blades between them
    rng = np.random.default_rng(4)
    V_, F_, h_ = [], [], []
    for cx, cy, wide, high, n_ in ((-0.27, -0.10, 0.13, 0.56, 210), (0.25, -0.13, 0.15, 0.48, 230), (0.02, -0.25, 0.12, 0.34, 170), (-0.02, 0.24, 0.16, 0.62, 200), (0.56, 0.02, 0.09, 0.30, 90), (-0.60, 0.05, 0.08, 0.27, 80), (0.40, 0.20, 0.10, 0.42, 110), (-0.38, 0.20, 0.10, 0.44, 110), (0, 0, 0.36, 0.17, 420)):
        for _ in range(n_):
            u = np.clip(rng.normal(0, 0.55, 2), -1.3, 1.3); x, y = cx + u[0] * wide, cy + u[1] * wide * 0.8
            if abs(x) < w / 2 + 0.012 and abs(y) < w / 2 + 0.012:
                continue
            tall = high * rng.uniform(0.45, 1.10); d = rng.uniform(0, 2 * pi)
            lean = np.array((u[0], u[1], 0)) * tall * rng.uniform(0.20, 0.75) + np.array((*rng.normal(0, 0.16, 2) * tall, 0))
            wv = np.array((cos(d), sin(d), 0)) * rng.uniform(0.008, 0.016); p0 = np.array((px + x, y, -0.004)); i0 = len(V_); n = 6
            for k in range(n + 1):
                q = k / n; c = p0 + lean * q ** 1.8 + np.array((0, 0, tall * (q - 0.20 * q * q * min(1.5, np.linalg.norm(lean) / tall * 2)))); e = wv * (1 - q ** 1.7)
                V_ += [c - e, c + e] if k < n else [c]
            F_ += [(i0 + 2 * k, i0 + 2 * k + 1, i0 + 2 * k + 3, i0 + 2 * k + 2) for k in range(n - 1)] + [(i0 + 2 * n - 2, i0 + 2 * n - 1, i0 + 2 * n)]
            h_ += [rng.random()] * (2 * n + 1)
    greens(V_, F_, h_, 'tuft', (0.030, 0.100, 0.012), (0.170, 0.340, 0.045))
    bpy.context.view_layer.update()
    put([o for o in bpy.data.objects if o not in before], M0 @ T(-0.05, 0, 0))
    soft_light((0, 0, 1.6), 1.0, 0.30, 420); eye(33, 9, (0, 0, 1.62), d=16.5)


# ---------------------------------------------------------------- 5: the cup
def trophy():
    M0 = face(-6, 1.0)
    g = plain('cupgold', (0.95, 0.54, 0.125), 0.11, 1.0, 0.4)
    bk = plain('cupblack', (0.010, 0.010, 0.012), 0.16, 0, 1.0)
    o = []
    # the base: two steps, a blank gold plate
    o += [box(1.50, 1.50, 0.13, bk, 0.022, (0, 0, 0.066)), box(1.24, 1.24, 0.46, bk, 0.022, (0, 0, 0.352))]
    o += [box(0.78, 0.018, 0.24, g, 0.007, (0, -0.628, 0.352))]
    o += [put(cyl(0.020, 0.012, g, ch=0.004, seg=20), T(x, -0.636, 0.352) @ R('X', 90)) for x in (-0.34, 0.34)]
    z0 = 0.583
    foot = [(0, 0), (0.50, 0), (0.515, 0.012), (0.515, 0.050), (0.49, 0.066)] + smooth_prof([(0.47, 0.075), (0.30, 0.150), (0.150, 0.270), (0.095, 0.400)], 0.02) + [(0.125, 0.420), (0.125, 0.445)] + smooth_prof([(0.110, 0.450), (0.175, 0.500), (0.185, 0.545), (0.110, 0.600)], 0.012) + [(0.125, 0.612), (0.125, 0.638), (0.095, 0.655)]
    cup = smooth_prof([(0.105, 0.665), (0.26, 0.715), (0.52, 0.900), (0.655, 1.180), (0.690, 1.480), (0.715, 1.780), (0.775, 1.960)], 0.02)
    lip = [(0.800, 1.985), (0.808, 2.005), (0.800, 2.022), (0.780, 2.028), (0.760, 2.018)]
    inn = [(r - 0.030, z) for r, z in reversed(cup) if z > 0.86] + [(0.30, 0.82), (0, 0.80)]
    o.append(put(lathe(foot + cup + lip + inn, g, 200, smooth=50), T(0, 0, z0)))
    # raised petals round the foot of the cup, two bands
    n = 22
    for i in range(n):
        a = 360 / n * i
        path = [((r + 0.004), 0, z) for r, z in cup if 0.72 < z < 1.24]
        w = lambda t: 0.058 * (sin(pi * min(1, 0.16 + t * 0.94))) ** 0.8 + 0.010
        o.append(put(sweep(path, w, g, seg=18, shape=[(x * 0.42, y * 1.05) for x, y in P.circle(1, 18)], up=(1, 0, 0)), T(0, 0, z0) @ R('Z', a)))
    for z, r, b in ((1.330, 0.677, 0.017), (1.385, 0.683, 0.010), (1.830, 0.728, 0.014)):
        o.append(put(sweep([(r * cos(q), r * sin(q), z) for q in np.linspace(0, 2 * pi, 160, endpoint=False)], b, g, seg=14, closed=True), T(0, 0, z0)))
    # the handles: a big S, a leaf where they meet the cup
    for s in (0, 180):
        p = P.spline([(0.690, 0, 1.70), (0.86, 0, 1.86), (1.08, 0, 1.88), (1.205, 0, 1.68), (1.14, 0, 1.40), (0.93, 0, 1.16), (0.80, 0, 1.00), (0.665, 0, 0.98), (0.575, 0, 1.05)], 14)
        o.append(put(sweep(p, lambda t: 0.060 - 0.024 * abs(2 * t - 1) ** 2, g, seg=24, shape=[(x * 0.80, y * 1.15) for x, y in P.circle(1, 24)]), T(0, 0, z0) @ R('Z', s)))
        curl_ = P.spline([(1.165, 0, 1.50), (1.27, 0, 1.40), (1.255, 0, 1.28), (1.165, 0, 1.275), (1.150, 0, 1.345)], 10)
        o.append(put(sweep(curl_, lambda t: 0.040 - 0.018 * t, g, seg=18), T(0, 0, z0) @ R('Z', s)))
    put(o, M0)
    # the flag behind: a black pole in a round foot, the cloth flying to the right
    printed('chequer', ART + '/chequer.png', 0.75, spec=0.2, bump=0.05)
    F = M0 @ T(-1.18, 0.98, 0)
    pole = plain('flagpole', (0.70, 0.71, 0.73), 0.16, 1.0)
    put([lathe([(0, 0), (0.36, 0), (0.37, 0.012), (0.36, 0.045), (0.10, 0.080), (0.055, 0.11), (0.05, 0.16), (0, 0.16)], pole, 96), cyl(0.034, 3.52, pole, seg=32, z=0.05), lathe([(0, 3.56), (0.040, 3.56), (0.040, 3.60)] + [(0.062 * sin(a), 3.655 - 0.062 * cos(a)) for a in np.linspace(0.75, pi, 18)], g, 40, smooth=40)], F)
    nx, ny, Lx, Ly = 120, 60, 2.72, 1.70
    vs, uv = [], []
    for j in range(ny):
        v = j / (ny - 1)
        for i in range(nx):
            u = i / (nx - 1)
            amp = 0.17 * min(1, u * 2.2)
            y = amp * sin(2 * pi * (u * 1.55 + 0.10 * v) + 0.4) + 0.05 * u * sin(2 * pi * (u * 3.1 - 0.35 * v))
            x = 0.040 + u * Lx * 0.93
            z = 3.42 - (1 - v) * Ly * (1 - 0.03 * u) - 0.24 * u ** 1.4 + 0.05 * sin(2 * pi * u * 1.55 + 1.2) * u
            vs.append((x, y, z)); uv.append((u, v))
    cloth_ = shell(vs, nx, ny, 'chequer', uv, 0.012, 80)
    put(cloth_, F)
    put([sweep([(0.041 * cos(q), 0.041 * sin(q), z) for q in np.linspace(0, 2 * pi, 32, endpoint=False)], 0.012, pole, seg=10, closed=True) for z in (1.78, 2.56, 3.36)], F)
    cash_light((0, 0, 1.4)); eye(33, 10, (0.0, 0.0, 1.80), d=17.5)


# ---------------------------------------------------------------- 6: the speed camera
def speed_camera():
    M0 = face(-24, 1.0)
    before = set(bpy.data.objects)
    yel = surface('camyellow', None, 1, (0.92, 0.47, 0.004), (0.30, 0.38), 0.4, spec=0.4)
    gry = surface('camgrey', None, 1, (0.30, 0.315, 0.335), (0.34, 0.48), 0.2, spec=0.5)
    blk = plain('camblack', (0.012, 0.012, 0.014), 0.42, spec=0.5)
    st = plain('camsteel', (0.58, 0.59, 0.61), 0.30, 1.0)
    # the post on its bolted foot
    P.plate([P.rrect(0.92, 0.92, 0.09)], 0.06, gry, 0.012, 0.031)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.055, 0.014, st, z=0.0615, ch=0.004, seg=32).location = (sx * 0.34, sy * 0.34, 0); cyl(0.040, 0.045, st, z=0.0755, ch=0.006, seg=6).location = (sx * 0.34, sy * 0.34, 0); cyl(0.020, 0.10, st, z=0.0755, ch=0.004, seg=20).location = (sx * 0.34, sy * 0.34, 0)
    lathe([(0.30, 0.058), (0.29, 0.075), (0.225, 0.10), (0.205, 0.14), (0.205, 1.12), (0.23, 1.16), (0.36, 1.20), (0.36, 1.262)], gry, 96, smooth=40)
    for a in range(0, 360, 90):  # ribs between foot and post
        put(P.plate([[(0.19, 0), (0.33, 0), (0.205, 0.24), (0.19, 0.24)]], 0.03, gry, 0.004), R('Z', a + 45) @ T(0, 0, 0.059) @ R('X', 90))
    # the box
    z0, w, d_, h = 1.262, 1.50, 1.30, 1.86
    yb = 0.10  # it hangs a little to the back of the post
    body = put(P.plate([P.rrect(w, d_, 0.13, n=12)], h, yel, 0.035), T(0, yb, z0 + h / 2 + 0.004))
    f = yb - d_ / 2
    P.cut(body, [put(P.plate([P.rrect(w - 0.26, h - 0.30, 0.09)], 0.24, blk, 0), T(0, f, z0 + h / 2 - 0.005) @ R('X', 90))])
    # a grey lid with a rain hood over the front
    P.plate([P.rrect(w + 0.07, d_ + 0.24, 0.15, 0, yb - 0.10, 12)], 0.12, gry, 0.030, z0 + h + 0.062)
    P.plate([P.rrect(w * 0.62, d_ * 0.62, 0.12, 0, yb, 10)], 0.07, gry, 0.022, z0 + h + 0.150)
    # the front panel, deep in the frame; a thin gasket round it
    zc = z0 + h / 2 - 0.005
    fr_ = P.rrect(w - 0.262, h - 0.302, 0.088)
    put(P.plate([fr_, [(x * 0.955, y * 0.965) for x, y in fr_][::-1]], 0.055, 'plastic', 0.012), T(0, f + 0.004, zc) @ R('X', 90))
    B = T(0, f + 0.118, zc) @ R('X', 90)  # the panel's own plane: x right, y up, z to the viewer
    # the flash: a wide bright window with ribs
    fw, fh, fy = 0.98, 0.42, 0.455
    lamp_ = lit('camflash', (0.80, 0.90, 1.0), 0.42, (0.62, 0.66, 0.70))
    o = [P.plate([P.rrect(fw + 0.12, fh + 0.12, 0.06, 0, fy), P.rrect(fw, fh, 0.035, 0, fy)[::-1]], 0.10, 'plastic', 0.014, 0.052)]
    o.append(P.plate([P.rrect(fw + 0.004, fh + 0.004, 0.035, 0, fy)], 0.02, lamp_, 0, 0.016))
    clr = lens('camclear', (0.90, 0.95, 1.0), 0.28)
    for i in range(18):
        o.append(put(cyl(0.0245, fh - 0.01, clr, seg=16), T(-fw / 2 + fw * (i + 0.5) / 18, fy + fh / 2 - 0.005, 0.040) @ R('X', 90)))
    # the lens: a big barrel, rings, a dark coated glass that bulges
    ly, r = -0.28, 0.42
    lx = 0.0
    ring_ = [(r + 0.055, 0.0), (r + 0.055, 0.10), (r + 0.040, 0.118), (r + 0.010, 0.118), (r, 0.105), (r, 0.0)]
    q = [lathe(ring_, st, 120, closed=True, smooth=35)]
    q.append(lathe([(r - 0.002, 0.0), (r - 0.002, 0.150), (r - 0.018, 0.165), (r - 0.050, 0.165), (r - 0.062, 0.150), (r - 0.085, 0.080), (r - 0.110, 0.078), (r - 0.118, 0.050), (r - 0.140, 0.048), (r - 0.140, 0.0)], blk, 120, closed=True, smooth=25))

    def coated(node, link, b):
        lw = node('ShaderNodeLayerWeight'); lw.inputs[0].default_value = 0.42
        rr = node('ShaderNodeValToRGB'); e = rr.color_ramp.elements; e[0].position, e[1].position = 0.0, 1.0
        e[0].color, e[1].color = (0.004, 0.006, 0.030, 1), (0.10, 0.02, 0.20, 1); e.new(0.35).color = (0.012, 0.030, 0.14, 1); e.new(0.65).color = (0.02, 0.10, 0.20, 1)
        link(lw.outputs['Facing'], rr.inputs[0]); link(rr.outputs[0], b.inputs['Base Color'])
        b.inputs['Roughness'].default_value = 0.03; b.inputs['Specular'].default_value = 1.0; b.inputs['Clearcoat'].default_value = 1.0; b.inputs['Clearcoat Roughness'].default_value = 0.0
    rg = r - 0.138; bul = 0.085
    inn = [(rg, 0.030)]
    for k in range(5):  # steps down to the iris
        a, b = rg * (1 - 0.13 * k), rg * (1 - 0.13 * (k + 1)); inn += [(a - 0.004, 0.028 - 0.004 * k), (b, 0.020 - 0.004 * k)]
    q.append(lathe(inn + [(0, 0.0)], plain('caminner', (0.030, 0.032, 0.038), 0.22, 0.7), 120, smooth=12))
    q.append(lathe([(0, 0.0285)] + [(rg * 0.40 * sin(a), 0.0085 + 0.020 * cos(a)) for a in np.linspace(0.1, pi / 2, 14)], mat('camlens', coated), 96, smooth=60))

    def front_(node, link, b):  # clear in the middle, violet-blue toward its rim
        lw = node('ShaderNodeLayerWeight'); lw.inputs[0].default_value = 0.45
        rr = node('ShaderNodeMapRange'); link(lw.outputs['Facing'], rr.inputs['Value']); rr.inputs['To Min'].default_value, rr.inputs['To Max'].default_value = 0.16, 0.95; link(rr.outputs[0], b.inputs['Alpha'])
        for k, v in (('Base Color', (0.030, 0.045, 0.30, 1)), ('Roughness', 0.02), ('Specular', 1.0), ('Clearcoat', 1.0), ('Clearcoat Roughness', 0.0)):
            b.inputs[k].default_value = v
    q.append(lathe([(0, 0.032 + bul)] + [(rg * sin(a), 0.032 + bul * cos(a)) for a in np.linspace(0.08, pi / 2, 24)], mat('camfront', front_), 120, smooth=60))
    o += put(q, T(lx, ly, 0.0))
    # little things beside the lens: a sensor eye, a green lamp, screws
    o += put([lathe([(0.060, 0), (0.060, 0.030), (0.050, 0.038), (0.040, 0.030), (0.040, 0.0)], st, 48, closed=True), cyl(0.040, 0.018, plain('camir', (0.10, 0.004, 0.006), 0.08, 0, 1.0), seg=48)], T(-0.50, -0.70, 0))
    o += put([lathe([(0.036, 0), (0.036, 0.022), (0.028, 0.028), (0.024, 0.0)], st, 40, closed=True), cyl(0.024, 0.020, plain('camled', (0.010, 0.010, 0.012), 0.08, 0, 1.0), seg=32)], T(0.50, -0.70, 0))
    put(o, B)
    put(box(w - 0.27, 0.02, h - 0.31, blk, 0), T(0, f + 0.1305, zc))
    # the side door: its joint, two hinges, a lock, air slots
    sx = w / 2
    joint = P.rrect(d_ - 0.34, h - 0.34, 0.05)
    side_ = T(sx, yb + 0.02, z0 + h / 2) @ R('Z', 90) @ R('X', 90)
    put(P.plate([joint], 0.026, yel, 0.007, 0.0105), side_)
    out = [put(P.plate([P.rrect(d_ - 0.318, h - 0.318, 0.056)], 0.006, plain('camgap', (0.03, 0.018, 0.004), 0.7), 0, 0.0015), side_)]
    for y in (-0.52, 0.52):
        out.append(put(cyl(0.026, 0.20, st, ch=0.005, seg=24), side_ @ T(0.497, y - 0.10, 0.018) @ R('X', -90)))
    out.append(put([cyl(0.050, 0.020, st, ch=0.005, seg=40), put(box(0.012, 0.050, 0.006, blk, 0), T(0, 0, 0.0215))], side_ @ T(-0.36, 0.02, 0.0225)))
    for i in range(6):
        out.append(put(box(0.44, 0.030, 0.030, yel, 0.010), side_ @ T(0.0, -0.46 - 0.062 * i + 0.10, 0.026) @ R('X', 28))); out.append(put(box(0.42, 0.018, 0.006, blk, 0), side_ @ T(0.0, -0.488 - 0.062 * i + 0.10, 0.0245)))
    # the cable's pipe behind the post
    sweep(P.spline([(0.0, 0.26, 0.06), (0.0, 0.26, 0.6), (0.0, 0.26, 1.20)], 8), 0.035, 'plastic', seg=16)
    bpy.context.view_layer.update()
    put([o for o in bpy.data.objects if o not in before], M0)
    soft_light((0, 0, 1.5), 1.0, 0.16, 200, low=False); lamp((-5.0, -6.0, 5.6), (0, 0, 2.0), 2.6, 1.8, 170); eye(33, 8, (0, 0, 1.72), d=17)


# ---------------------------------------------------------------- 7: the gauge
def odometer():
    def dialf(node, link, b):
        t = node('ShaderNodeTexImage', image=bpy.data.images.load(ART + '/speedo.png'), extension='EXTEND', interpolation='Cubic')
        link(node('ShaderNodeUVMap', uv_map='UVMap').outputs[0], t.inputs[0]); link(t.outputs[0], b.inputs['Base Color'])
        link(t.outputs[0], b.inputs['Emission']); b.inputs['Emission Strength'].default_value = 1.0  # (lit from behind, as at night)
        b.inputs['Roughness'].default_value = 0.6; b.inputs['Specular'].default_value = 0.2
    mat('speedo', dialf)
    chrome = plain('gchrome', (0.88, 0.89, 0.91), 0.10, 1.0)
    case = plain('gcase', (0.030, 0.032, 0.036), 0.30, 0.6, 0.6)
    bk = plain('ghub', (0.014, 0.014, 0.016), 0.30, 0, 0.6)

    def redf(node, link, b):
        b.inputs['Base Color'].default_value = (0.85, 0.018, 0.008, 1); b.inputs['Emission'].default_value = (1.0, 0.03, 0.012, 1); b.inputs['Emission Strength'].default_value = 0.55; b.inputs['Roughness'].default_value = 0.35
    rd = mat('gneedle', redf)
    o = [lathe([(0, -0.62), (0.70, -0.62), (0.80, -0.58), (0.86, -0.48), (0.90, -0.10), (0.96, 0.02)], case, 160, smooth=40),
         lathe([(0.94, -0.05), (1.04, -0.045), (1.095, -0.01), (1.118, 0.045), (1.112, 0.105), (1.075, 0.155), (1.02, 0.172), (0.975, 0.155), (0.950, 0.115), (0.935, 0.045), (0.925, -0.01)], chrome, 240, closed=True, smooth=55)]
    n = 180
    vs = [(0, 0, 0.012)] + [(0.945 * cos(a), 0.945 * sin(a), 0.012) for a in np.linspace(0, 2 * pi, n, endpoint=False)]
    o.append(mesh(vs, [(0, i + 1, (i + 1) % n + 1) for i in range(n)], 'speedo', [(0.5 + x / 1.89, 0.5 + y / 1.89) for x, y, _ in vs], weld=False))
    deg = 225 - 270 * 90 / 160
    o.append(put(P.plate([[(-0.20, -0.040), (0.10, -0.043), (0.775, -0.013), (0.80, 0.0), (0.775, 0.013), (0.10, 0.043), (-0.20, 0.040)]], 0.026, rd, 0.006, 0.062), R('Z', deg)))
    o += [lathe([(0, 0.014), (0.150, 0.014), (0.150, 0.075), (0.140, 0.095), (0.115, 0.106), (0, 0.110)], bk, 80, smooth=35), lathe([(0.108, 0.104), (0.112, 0.112), (0.100, 0.118), (0.090, 0.112), (0.092, 0.104)], chrome, 80, closed=True, smooth=50)]

    def glass(node, link, b):
        for k, v in (('Base Color', (1, 1, 1, 1)), ('Roughness', 0.0), ('Alpha', 0.030), ('Specular', 0.6)):
            b.inputs[k].default_value = v
    o.append(lathe([(0, 0.165)] + [(0.950 * sin(a), 0.165 - 0.045 * (1 - cos(a))) for a in np.linspace(0.1, pi / 2, 14)], mat('gcrystal', glass), 120, smooth=60))
    o = put(o, R('X', 90))
    # its foot: a clamp round the case on a low black block
    foot = [put(P.plate([[(-0.60, -1.29), (0.60, -1.29), (0.55, -1.13), (0.44, -0.99), (0.30, -0.93), (-0.30, -0.93), (-0.44, -0.99), (-0.55, -1.13)]], 0.52, plain('gfoot', (0.022, 0.023, 0.026), 0.42, 0, 0.3), 0.03), T(0, 0.30, 0) @ R('X', 90))]
    put(o + foot, face(-19, 1.55) @ T(0, 0, 1.29) @ T(0, 0.30, 0))
    soft_light((0, 0, 1.6), 0.9, 0.24); eye(33, 7, (0, -0.1, 2.02), d=18)


# ---------------------------------------------------------------- plain Python
def finish(names):
    """job_photos' finish (2 % of clear margin, the longer side 1000) into our own folder"""
    JP.DEST = DEST
    JP.finish(names)


def sheet():
    """all seven on the dark card, large, then at 300 and 150 px as on a phone"""
    from PIL import Image, ImageDraw
    ims = [(n, Image.open(DEST + '/%s.png' % n).convert('RGBA')) for n in MENU if os.path.exists(DEST + '/%s.png' % n)]
    W = 2080
    im = Image.new('RGB', (W, 2600), NAVY); d = ImageDraw.Draw(im)
    y = 20
    for w, h, cols, name in ((500, 470, 4, True), (280, 260, 7, False), (150, 150, 7, False)):
        for i, (n, q) in enumerate(ims):
            x0, y0 = 20 + i % cols * (w + 13), y + i // cols * (h + 20)
            s = min(w / q.width, (h - (30 if name else 0)) / q.height)
            t = q.resize((round(q.width * s), round(q.height * s)), Image.LANCZOS)
            im.paste(t, (x0 + (w - t.width) // 2, y0 + (h - (30 if name else 0) - t.height) // 2), t)
            if name:
                d.text((x0 + 8, y0 + h - 20), '%s  %d x %d' % (n, *q.size), fill=(176, 184, 202))
        y += -(-len(ims) // cols) * (h + 20) + 16
    im.crop((0, 0, W, y)).save(DEST + '/_sheet.jpg', quality=93)


def render(names, draft):
    """shop_photos' render with our own Blender file"""
    if not os.path.exists(SP.ART + '/speedo.png') or os.path.getmtime(SP.ART + '/speedo.png') < os.path.getmtime(os.path.abspath(__file__)):
        art(SP.ART)
    SP.__file__ = os.path.abspath(__file__)
    SP.render(names, draft)


if __name__ == '__main__':
    try:
        import bpy  # noqa: F401
    except ImportError:
        a = sys.argv[2:]
        names = [n for n in a if n in MENU] or (MENU if 'all' in a else [])
        if sys.argv[1] == 'render':
            render(names, 'draft' in a)
        elif sys.argv[1] == 'finish':
            os.makedirs(DEST, exist_ok=True)
            finish(names)
        elif sys.argv[1] == 'sheet':
            sheet()
    else:
        in_blender(*json.loads(sys.argv[sys.argv.index('--') + 1]))
