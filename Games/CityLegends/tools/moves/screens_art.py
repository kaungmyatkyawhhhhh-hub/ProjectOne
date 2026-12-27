"""screens_art.py: the pictures of client/CarScreens.lua, all drawn here (nothing copied from a real car's screen).
  python tools/moves/screens_art.py   -> imports/sync/moves/screens_icons.png, screens_dials.png
icons: 8 x 8 cells of 128 px, white on clear (the module tints them). dials: 4 x 4 cells of 256 px, faces without hands.
The third picture (screens_cars.png: our own cars from above and from the side) was drawn once from our car models."""
import glob, math, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', '..', 'imports', 'sync', 'moves')
FONTS = sorted(glob.glob(os.path.expanduser('~/AppData/Local/Roblox/Versions/*/content/fonts')))[0]
def font(n, s): return ImageFont.truetype(os.path.join(FONTS, n), int(s))
Q = 4  # drawn four times bigger, then made small

# ---------------------------------------------------------------- icons (a 100 x 100 pen on a cell)
class Pen:
    def __init__(s, px):
        s.n = px * Q; s.k = s.n / 100; s.im = Image.new('L', (s.n, s.n), 0); s.d = ImageDraw.Draw(s.im)
    def p(s, pts): return [(x * s.k, y * s.k) for x, y in pts]
    def poly(s, pts, v=255): s.d.polygon(s.p(pts), fill=v)
    def line(s, pts, w=7, v=255, cap=True):
        q = s.p(pts); s.d.line(q, fill=v, width=int(w * s.k), joint='curve')
        if cap:
            for x, y in (q[0], q[-1]): r = w * s.k / 2; s.d.ellipse((x - r, y - r, x + r, y + r), fill=v)
    def dot(s, x, y, r, v=255): s.d.ellipse(((x - r) * s.k, (y - r) * s.k, (x + r) * s.k, (y + r) * s.k), fill=v)
    def ring(s, x, y, r, w=7, v=255): s.d.ellipse(((x - r) * s.k, (y - r) * s.k, (x + r) * s.k, (y + r) * s.k), outline=v, width=int(w * s.k))
    def arc(s, x, y, r, a, b, w=7, v=255): s.d.arc(((x - r) * s.k, (y - r) * s.k, (x + r) * s.k, (y + r) * s.k), a, b, fill=v, width=int(w * s.k))
    def box(s, a, b, c, d, r=4, v=255): s.d.rounded_rectangle((a * s.k, b * s.k, c * s.k, d * s.k), r * s.k, fill=v)
    def frame(s, a, b, c, d, r=4, w=7, v=255): s.d.rounded_rectangle((a * s.k, b * s.k, c * s.k, d * s.k), r * s.k, outline=v, width=int(w * s.k))
    def text(s, t, x, y, size, f='BuilderSans-Bold.otf', v=255): s.d.text((x * s.k, y * s.k), t, font=font(f, size * s.k), fill=v, anchor='mm')
def pol(x, y, r, a): return x + r * math.sin(math.radians(a)), y - r * math.cos(math.radians(a))
def hexa(r, a0=30, x=50, y=50): return [pol(x, y, r, a0 + 60 * i) for i in range(6)]
I = {}
def icon(f): I[f.__name__] = f; return f
@icon
def note(p): p.dot(34, 76, 13); p.dot(74, 68, 13); p.line([(44, 74), (44, 24), (84, 16), (84, 66)], 6); p.poly([(41, 24), (87, 14), (87, 30), (41, 40)])
@icon
def phone(p): p.line([(26, 26), (24, 40), (36, 62), (58, 78), (74, 76)], 13); p.poly([(18, 22), (34, 16), (42, 34), (28, 42)]); p.poly([(62, 64), (82, 70), (80, 86), (64, 84)])
@icon
def nav(p): p.poly([(50, 8), (82, 90), (50, 72), (18, 90)])
@icon
def pin(p): p.dot(50, 38, 26); p.poly([(27, 50), (73, 50), (50, 92)]); p.dot(50, 38, 11, 0)
@icon
def cog(p):
    for i in range(8): a = i * 45; p.poly([pol(50, 50, 40, a - 9), pol(50, 50, 40, a + 9), pol(50, 50, 24, a + 16), pol(50, 50, 24, a - 16)])
    p.dot(50, 50, 29); p.dot(50, 50, 13, 0)
@icon
def seat(p): p.line([(36, 18), (44, 60), (74, 62)], 16); p.line([(46, 82), (78, 82)], 7); p.dot(34, 12, 8)
@icon
def fan(p):
    for i in range(4):
        a = i * 90; p.poly([(50, 50), pol(50, 50, 24, a - 6), pol(50, 50, 40, a + 6), pol(50, 50, 41, a + 34), pol(50, 50, 28, a + 52)])
    p.dot(50, 50, 9, 0); p.dot(50, 50, 6)
@icon
def tower(p):
    p.line([(50, 46), (34, 90)], 6); p.line([(50, 46), (66, 90)], 6); p.line([(40, 74), (60, 74)], 5); p.dot(50, 36, 8)
    for r in (20, 34): p.arc(50, 36, r, -45, 45, 6); p.arc(50, 36, r, 135, 225, 6)
@icon
def speaker(p): p.poly([(12, 38), (30, 38), (52, 18), (52, 82), (30, 62), (12, 62)]); p.arc(50, 50, 22, -45, 45, 7); p.arc(50, 50, 36, -45, 45, 7)
@icon
def thermo(p): p.frame(40, 10, 60, 66, 10, 6); p.dot(50, 76, 17); p.box(46, 34, 54, 72, 3); p.line([(68, 22), (80, 22)], 5); p.line([(68, 38), (80, 38)], 5)
@icon
def star(p): p.poly([pol(50, 53, 42 if i % 2 == 0 else 17, i * 36) for i in range(10)])
@icon
def sun(p):
    p.dot(50, 50, 18)
    for i in range(8): p.line([pol(50, 50, 28, i * 45), pol(50, 50, 40, i * 45)], 7)
@icon
def moon(p): p.dot(48, 50, 34); p.dot(64, 40, 30, 0)
@icon
def drop(p): p.poly([(50, 8), (74, 52), (26, 52)]); p.dot(50, 62, 26)
@icon
def rows(p):
    for y in (26, 50, 74): p.dot(18, y, 6); p.box(32, y - 5, 88, y + 5, 3)
@icon
def back(p): p.line([(62, 16), (30, 50), (62, 84)], 10)
@icon
def more(p): p.line([(38, 16), (70, 50), (38, 84)], 10)
@icon
def home(p): p.poly([(50, 12), (92, 50), (8, 50)]); p.box(22, 46, 78, 86, 3); p.box(42, 60, 58, 88, 1, 0)
@icon
def bars(p):
    for i in range(4): p.box(14 + i * 20, 74 - i * 18, 28 + i * 20, 86, 2)
@icon
def wave(p):
    for i, h in enumerate((16, 44, 70, 36, 60, 26, 12)): p.box(10 + i * 12, 50 - h / 2, 17 + i * 12, 50 + h / 2, 3)
@icon
def hexfill(p): p.poly(hexa(50))
@icon
def hexline(p): p.poly(hexa(50)); p.poly(hexa(46.4), 0)
@icon
def glow(p):
    n = p.n; g = Image.radial_gradient('L').resize((n, n)); p.im = g.point(lambda v: int(255 * max(0, 1 - v / 181) ** 1.7))
@icon
def needle(p): p.poly([(48.2, 6), (51.8, 6), (53.2, 62), (46.8, 62)]); p.dot(50, 50, 7)
@icon
def hour(p): p.poly([(47.5, 24), (52.5, 24), (54, 58), (46, 58)]); p.dot(50, 50, 6)
@icon
def minute(p): p.poly([(48.2, 8), (51.8, 8), (53, 60), (47, 60)]); p.dot(50, 50, 4.5)
@icon
def ring(p): p.ring(50, 50, 49, 6)
@icon
def corner(p):  # a quarter ring for the corner tabs, its middle in the top left corner of the cell
    p.dot(0, 0, 96); p.dot(0, 0, 58, 0)
@icon
def ticks(p):
    for i in range(41): a = -120 + 6 * i; m = i % 5 == 0; p.line([pol(50, 50, 48, a), pol(50, 50, 40 if m else 44, a)], 1.7 if m else 1, 255, False)
@icon
def arc(p): p.arc(50, 50, 48, 150, 390, 5)
@icon
def park(p): p.frame(8, 8, 92, 92, 14, 7); p.text('P', 50, 51, 70)
@icon
def defrost(p):
    p.line([(12, 30), (30, 22), (50, 20), (70, 22), (88, 30), (80, 68), (20, 68), (12, 30)], 6)
    for x in (32, 50, 68): p.line([(x, 88), (x - 6, 76), (x + 4, 62), (x - 4, 48), (x, 38)], 5)
@icon
def snow(p):
    for i in range(3): a = i * 60; p.line([pol(50, 50, 42, a), pol(50, 50, 42, a + 180)], 6)
    for i in range(6):
        a = i * 60; x, y = pol(50, 50, 27, a)
        for s in (-1, 1): p.line([(x, y), pol(x, y, 15, a + s * 50)], 5)
@icon
def rose(p): p.poly([(50, 6), (60, 50), (40, 50)]); p.poly([(50, 94), (60, 50), (40, 50)], 110); p.ring(50, 50, 48, 4, 150)
@icon
def person(p): p.dot(50, 28, 17); p.dot(50, 84, 34); p.box(0, 88, 100, 100, 0, 0)
@icon
def oil(p): p.poly([(8, 44), (22, 40), (30, 56), (72, 48), (92, 34), (94, 42), (72, 76), (30, 76)]); p.line([(42, 48), (42, 38)], 6); p.line([(34, 36), (52, 36)], 6); p.dot(92, 60, 5)
@icon
def pump(p): p.box(18, 12, 60, 88, 5); p.box(27, 22, 51, 42, 2, 0); p.line([(60, 48), (72, 52), (72, 76), (84, 76), (84, 36), (70, 22)], 6)
@icon
def turbo(p): p.ring(46, 54, 32, 9); p.poly([(46, 18), (92, 18), (92, 38), (60, 38)]); p.dot(46, 54, 11)
@icon
def play(p): p.poly([(26, 14), (84, 50), (26, 86)])
@icon
def nextup(p): p.poly([(12, 18), (48, 50), (12, 82)]); p.poly([(46, 18), (82, 50), (46, 82)]); p.box(82, 18, 91, 82, 1)
@icon
def suv(p): pass  # (kept free)
@icon
def fade(p):  # soft bar: full in the middle, gone at both ends (lane light, line glow)
    p.im = Image.linear_gradient('L').resize((p.n, p.n)).point(lambda v: int(255 * math.sin(math.pi * v / 255) ** 1.5))
def front():
    """cell 43: a car seen from the front, for the inside mirror: 92 of the 100 units wide = 6 studs, lamps at y 55, ground at y 86"""
    n = 128 * Q; k = n / 100; im = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    def layer(col, pts=None, box=None, r=0, soft=0):
        m = Image.new('L', (n, n), 0); d = ImageDraw.Draw(m)
        if pts: d.polygon([(x * k, y * k) for x, y in pts], fill=col[3] if len(col) > 3 else 255)
        else: d.rounded_rectangle([v * k for v in box], r * k, fill=col[3] if len(col) > 3 else 255)
        im.alpha_composite(Image.merge('RGBA', [Image.new('L', (n, n), c) for c in col[:3]] + [m.filter(ImageFilter.GaussianBlur((soft or .7) * k))]))
    layer((8, 9, 10, 190), box=(5, 82, 95, 91), r=4, soft=2.4)                                       # shadow on the road
    for x in (8, 78): layer((18, 18, 20), box=(x, 66, x + 14, 88), r=3)                              # wheels
    layer((170, 170, 172), pts=[(24, 22), (76, 22), (87, 47), (13, 47)])                             # roof and pillars
    layer((48, 54, 62), pts=[(28, 26), (72, 26), (81, 45), (19, 45)]); layer((96, 106, 118, 150), pts=[(30, 27), (52, 27), (40, 44), (22, 44)])
    layer((226, 226, 228), box=(5, 43, 95, 80), r=9); layer((250, 250, 252), box=(12, 44, 88, 52), r=4, soft=1.6)
    layer((40, 41, 44), box=(30, 56, 70, 66), r=3); layer((58, 59, 62), box=(14, 71, 86, 78), r=3)     # grille, lower bumper
    for x in (9, 75): layer((110, 114, 120), box=(x, 51, x + 16, 59), r=3)                           # lamps, unlit
    return im.resize((128, 128), Image.LANCZOS)
def icons():
    im = Image.new('L', (1024, 1024), 0); idx = {}
    for i, (n, f) in enumerate(I.items()):
        p = Pen(120 if n not in ('corner', 'hexfill', 'hexline', 'glow', 'fade', 'ring') else 124); f(p); c = p.im.resize((p.n // Q,) * 2, Image.LANCZOS); o = (128 - c.width) // 2
        im.paste(c, (i % 8 * 128 + o, i // 8 * 128 + o)); idx[n] = i
    a = Image.new('RGBA', im.size, (255, 255, 255, 0)); a.putalpha(im); a.paste(front(), (3 * 128, 5 * 128)); a.save(OUT + '/screens_icons.png'); return idx

# ---------------------------------------------------------------- dial faces (256 px cells)
N = 256 * Q
def base(c0, c1=None, sun=False):
    im = Image.new('RGBA', (N, N), (0, 0, 0, 0)); d = ImageDraw.Draw(im); d.ellipse((4, 4, N - 4, N - 4), fill=c0 + (255,))
    if c1:
        g = Image.radial_gradient('L').resize((N, N)); col = Image.composite(Image.new('RGB', (N, N), c0), Image.new('RGB', (N, N), c1), g); im = Image.merge('RGBA', (*col.split(), im.split()[3]))
    if sun:  # brushed from the middle outward
        import random; rnd = random.Random(4); s = Image.new('L', (N, N), 128); e = ImageDraw.Draw(s)
        for i in range(720): a = i / 2; e.line([(N / 2, N / 2), pol(N / 2, N / 2, N, a)], fill=int(128 + 34 * math.sin(math.radians(a * 2)) + rnd.uniform(-12, 12)), width=7)
        al = im.split()[3]; rgb = ImageChops.overlay(im.convert('RGB'), Image.merge('RGB', (s.filter(ImageFilter.GaussianBlur(3)),) * 3)); im = Image.merge('RGBA', (*rgb.split(), al))
    return im, ImageDraw.Draw(im)
def tx(d, t, x, y, s, col, f='BuilderSans-Bold.otf'): d.text((x * N, y * N), t, font=font(f, s * N), fill=col, anchor='mm')
def tick(d, a, r0, r1, w, col, c=(.5, .5)): d.line([tuple(N * v for v in pol(c[0], c[1], r0, a)), tuple(N * v for v in pol(c[0], c[1], r1, a))], fill=col, width=int(w * N))
WH = (236, 236, 230); OR = (240, 128, 34); RD = (214, 32, 40)
def clock(face, f, size, r, minute='tick', col=WH, step=1, c1=None, sun=False, batons=False):
    im, d = base(face, c1, sun)
    for i in range(60):
        a = i * 6
        if minute == 'tick': tick(d, a, .475, .445 if i % 5 == 0 else .46, .010 if i % 5 == 0 else .005, col)
        elif minute == 'dot': x, y = pol(.5, .5, .465, a); q = .007 if i % 5 else .012; d.ellipse(((x - q) * N, (y - q) * N, (x + q) * N, (y + q) * N), fill=col)
    for h in range(1, 13):
        if batons and h % 3: tick(d, h * 30, .425, .335, .020, col); continue
        x, y = pol(.5, .5, r, h * 30); tx(d, str(h), x, y, size, col, f)
    return im
def dials():
    F = []
    F.append(clock((17, 17, 18), 'BuilderSans-ExtraBold.otf', .125, .36, 'tick', c1=(34, 34, 36)))                      # 0 Continental: black, bold white numbers
    F.append(clock((24, 19, 16), 'Montserrat-Medium.ttf', .115, .36, 'tick', (238, 230, 212), c1=(52, 42, 34), sun=True, batons=True))  # 1 Bentayga: brown sunburst, batons
    im, d = base((13, 13, 14), (24, 24, 26))                                                                            # 2 GT3: stopwatch, the time in its small dial
    for i in range(60): tick(d, i * 6, .475, .44 if i % 5 == 0 else .458, .009 if i % 5 == 0 else .004, WH)
    for i in (1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12): x, y = pol(.5, .5, .375, i * 30); tx(d, str(i * 5), x, y, .075, WH, 'Arimo-Bold.ttf')
    d.ellipse([v * N for v in (.375, .60 - .0, .625, .85)], fill=(20, 20, 22), outline=(150, 150, 150), width=int(.005 * N))
    for i in range(12): tick(d, i * 30, .115, .092 if i % 3 else .082, .008, WH, (.5, .725))
    F.append(im)
    F.append(clock((12, 14, 30), 'Montserrat-Medium.ttf', .072, .385, 'tick', (222, 226, 236), c1=(26, 30, 56)))         # 3 Veyron: midnight blue, small numbers
    F.append(clock((52, 52, 54), 'Montserrat-Bold.ttf', .10, .36, 'dot', (240, 240, 240), c1=(92, 92, 96), sun=True))    # 4 Veyron Sport / Top: brushed grey
    def lp(title, nums, unit, hot):  # white face, the pivot low, the scale over the top
        im, d = base((238, 236, 228), (250, 249, 244)); c = (.5, .60); br = (120, 62, 30)
        d.arc([v * N for v in (c[0] - .37, c[1] - .37, c[0] + .37, c[1] + .37)], 270 - 62, 270 + 62, fill=br, width=int(.010 * N))
        a0, a1 = hot; d.arc([v * N for v in (c[0] - .37, c[1] - .37, c[0] + .37, c[1] + .37)], 270 + a0, 270 + a1, fill=RD, width=int(.030 * N))
        for i in range(9): a = -62 + 15.5 * i; tick(d, a, .37, .32 if i % 2 == 0 else .345, .011, RD if a0 - 1 <= a <= a1 + 1 else br, c)
        for i, t in enumerate(nums): a = -62 + 124 * i / (len(nums) - 1); x, y = pol(*c, .262, a); tx(d, t, x, y, .078, br)
        tx(d, title, .5, .125, .064, br); tx(d, unit, .5, .80, .075, br); return im
    F.append(lp('OIL PRESSURE', ('0', '4', '8'), 'bar', (-62, -46)))                # 5
    F.append(lp('OIL TEMP', ('50', '100', '150'), '\u00b0C', (31, 62)))             # 6
    F.append(lp('BATTERY', ('8', '12', '16'), 'V', (-62, -31)))                     # 7
    def fo(title, nums, unit, hot):  # Focus pods: a blue band over black, only the top shows
        im, d = base((10, 10, 13)); c = (.5, .5); bb = [v * N for v in (.09, .09, .91, .91)]
        d.arc(bb, 270 - 78, 270 + 78, fill=(44, 92, 200), width=int(.075 * N)); d.arc(bb, 270 + hot, 270 + 78, fill=RD, width=int(.075 * N)); d.arc(bb, 270 - 78, 270 + 78, fill=WH, width=int(.014 * N))
        for i in range(9): a = -78 + 19.5 * i; tick(d, a, .41, .31 if i % 2 == 0 else .345, .014, WH, c)
        for i, t in enumerate(nums): a = -78 + 156 * i / (len(nums) - 1); x, y = pol(*c, .235, a); tx(d, t, x, y + (.02 if i in (0, len(nums) - 1) else 0), .092, WH)
        tx(d, title, .5, .45, .066, (180, 196, 230)); return im
    F.append(fo('OIL \u00b0C', ('50', '100', '150'), '', 52)); F.append(fo('BOOST', ('0', '1', '2'), '', 60)); F.append(fo('OIL bar', ('0', '4', '8'), '', 60))  # 8 9 10
    def zc(title, nums, unit):  # 350Z: orange on black, the pivot on the line in the middle
        im, d = base((14, 14, 15), (28, 28, 29)); c = (.5, .56)
        for i in range(9): a = -60 + 15 * i; tick(d, a, .40, .29 if i % 4 == 0 else .345, .020 if i % 4 == 0 else .010, OR, c)
        for i, t in enumerate(nums): x, y = pol(*c, .215, -60 + 60 * i); tx(d, t, x + (-.02, 0, .02)[i], y + (.02, .02, .02)[i], .105, OR, 'Arimo-Bold.ttf')
        d.line([(.10 * N, .585 * N), (.90 * N, .585 * N)], fill=(120, 116, 110), width=int(.008 * N)); tx(d, title, .5, .72, .105, OR, 'Arimo-Bold.ttf'); tx(d, unit, .5, .83, .07, OR, 'Arimo-Bold.ttf'); return im
    F.append(zc('OIL', ('0', '4', '8'), 'bar')); F.append(zc('VOLTS', ('8', '12', '16'), ''))    # 11 12
    im = Image.new('RGBA', (N, N), (0, 0, 0, 0)); d = ImageDraw.Draw(im)                            # 13 plain scale 0..8 for the gauge pages (white, tinted)
    for i in range(41): a = -120 + 6 * i; m = i % 5 == 0; tick(d, a, .49, .425 if m else .455, .011 if m else .005, (255, 255, 255))
    d.arc([v * N for v in (.01, .01, .99, .99)], 150, 390, fill=(255, 255, 255), width=int(.006 * N)); F.append(im)
    im = Image.new('RGBA', (N, N), (0, 0, 0, 0)); d = ImageDraw.Draw(im)                            # 14 engine-turned metal behind the Veyron displays' glass: none, a dark glass round
    im, d = base((9, 9, 11), (20, 21, 25)); d.ellipse([v * N for v in (.012, .012, .988, .988)], outline=(70, 72, 78), width=int(.012 * N)); F.append(im)
    s = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    for i, f in enumerate(F): s.paste(f.resize((248, 248), Image.LANCZOS), (i % 4 * 256 + 4, i // 4 * 256 + 4))
    # colour of the clear pixels = colour of the nearest face (no dark rim when Roblox makes it small)
    s.save(OUT + '/screens_dials.png')
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True); idx = icons(); dials(); print(idx)
