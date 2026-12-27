"""The Central, shop corner at night (CB BANK corner + the dark block with two shops). Two versions of one piece, 26 Dec 2026.
  python make.py a|b [--no-render]     textures (this file, PIL) -> Blender (this same file) -> .glb + pictures
  a = real relief: fins, strips, letters, mullions and rooms behind glass are geometry; the texture only holds surfaces and their glow
  b = flat facade with one drawn night picture; relief only on the curved corner and north side, the ledges, canopy, pylons
Reference: City Legends/refs_2026-11-27/IMG_0797_photo.jpg. Sheet: City Legends/2026-12-26 Loop - The Central shop corner at night.md
Local frame (studs, 3 = 1 m): x along the street to the south, y into the building, z up; z 0 = shop floor (game G = 45.3),
x 1.4 / y 0 = front line at the boundary of units 2 and 3 in TheCentralData (game 34999.5, 25096.9).
Glow: SurfaceAppearance shows colour x (light + mask x EmissiveStrength). The painter draws the night picture and split() makes
colour + mask from it for ambient AMB and strength GLOW, so the game needs EmissiveStrength = GLOW * (its ambient / AMB)."""
import sys, os, math, json
HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
OUT = os.path.join(GAME, 'imports', 'sync')
PIC = os.environ.get('CORNER_OUT') or 'C:/Users/kaung/AppData/Local/Temp/claude/s/577480529949/scratchpad/loop_corner'
AMB, GLOW, CAP, TEX = .16, 2.6, .62, 1024

# ---------------------------------------------------------------- measured layout (camera solved from the photo, see the sheet)
CAM = dict(f=1445.05, yaw=.5737, pitch=.1367, roll=-.0173, pos=(-69.64, -79.53, 2.2), w=1500, h=2000)
W, RR, YC = 33.2, 8., 3.5                      # bank: north wall x = -W, corner radius, front plane y
A0 = W - RR; ARC = RR * math.pi / 2
SR = -1.4                                      # s runs along the wall from the south end round the corner to the north side
S_ARC, S_N = A0, A0 + ARC                      # 25.2, 37.77
S_P0, S_P1 = 51.2, 61.4                        # the louvre + stone pier between the two shops of the north side
S_F = S_N + 40.                                # the far corner starts
S_END = S_F + ARC
UP = [45.98, 43.5, 36.36, 34.03, 31.41, 25.88, 18.42, 14.09]
LO = [50.77, 46.16, 39.98, 31.45, 22.84, 15.89, 5.37]
FUP = [77., 74.03, 70.1, 68.07, 65.26]
FLO = [76.5, 69.24, 63.5]
MIR = [40.76, 37.82]                          # two strips seen a second time in the curved glass (path length on the wall)
SEAM = [0., 4.08, 8.26, 12.53, 17.12, 21.4, 25.2, 29.35, 33.5, 37.77, 42., 46.3, 50.5]
FZ = dict(led0=19.3, mid0=20.1, trans=28.2, mid1=29.9, up0=30.7)      # the volume behind the pier has its floors higher
Z = dict(band0=8.6, band1=11.75, can0=12.45, can1=13.3, led0=15.25, mid0=16., trans=24., mid1=25.8, up0=26.3, up1=33.6, top=34.3)
DX0, DX1, DXM, DZ0, DT0, DT1 = 1.4, 56.4, 28.6, 12.75, 28.9, 32.4   # dark block: ends, middle, underside, two roof heights
PIL = [(.3, 3.), (26.1, 28.6), (52.6, 55.1)]   # terracotta piers
WIN = [(5.55, 17.4), (32., 43.9)]
SLAT = [22.9, 20.8, 18.7, 16.6, 14.5]
PYL = [-23.6, 1.8, 28.9, 57.06]
NX1 = (8.1, 2.2, 16.9, 12.2)                     # red T: middle, width; EMPO: middle, width
FAT = 'ariblk.ttf'                             # the big shop letters
NAME1, NAME2 = ('TEMPO', 'ELECTRONICS'), ('MODA', '')   # made-up names from TheCentral.luau

# round 2: light on the bank's wall along the path, photo / round 1 (linear, percent, one number per LSTEP studs from s = -1.2), measured between
# the strips on the plane of the wall; the places a strip or fin hides are filled in from both sides. This is the halo beside each strip.
LSTEP = .5
LIGHT = {
    'up': (-1.2, [84, 84, 84, 84, 84, 94, 92, 89, 81, 80, 83, 107, 101, 103, 104, 101, 99, 83, 68, 84, 93, 93, 95, 116, 124, 191, 152, 47, 52, 57, 62, 76, 103, 95, 126, 68, 103, 122, 98, 77, 89, 100, 82, 69, 42, 34, 88, 89, 101, 124, 167, 201, 171, 71, 29, 63, 80, 62, 53, 43, 32, 48, 87, 103, 105, 38, 46, 74, 94, 66, 130, 25, 25, 25, 25, 35, 97, 93, 87, 102, 119, 141, 166, 194, 224, 103, 113, 260, 208, 260, 260, 152, 217, 29, 259, 260, 260, 260, 260, 260, 260, 260, 260, 260, 260]),
    'mid': (-1.2, [100, 100, 100, 100, 100, 92, 106, 86, 90, 94, 97, 99, 56, 25, 25, 25, 175, 30, 27, 35, 62, 66, 73, 52, 194, 260, 190, 256, 112, 113, 260, 260, 115, 50, 47, 35, 54, 107, 108, 149, 86, 45, 39, 188, 180, 146, 119, 84, 63, 77, 93, 94, 25, 55, 86, 164, 156, 137, 148, 98, 148, 75, 103, 50, 47, 25, 50, 245, 260, 260, 260, 136, 122, 147, 141, 59, 52, 50, 34, 34, 26, 25, 25, 25, 25, 48, 148, 260, 260, 260, 25, 79, 63, 55, 68, 88, 111, 142, 181, 233, 260, 260, 206, 122, 65]),
    'val': (-1.2, [25, 25, 25, 25, 25, 25, 25, 25, 25, 26, 25, 25, 25, 25, 106, 108, 93, 79, 61, 49, 64, 69, 77, 73, 76, 83, 76, 43, 85, 122, 142, 204, 175, 155, 137, 152, 150, 98, 116, 92, 86, 84, 88, 108, 104, 40, 53, 72, 99, 147, 170, 112, 108, 71, 25, 34, 36, 37, 39, 27, 29, 25, 116, 129, 126, 30, 64, 149, 158, 25, 33, 34, 38, 34, 36, 27, 30, 39, 55, 56, 260, 246, 77, 42, 25, 25, 25, 25, 25, 30, 54, 92, 106, 112, 119, 95, 25, 25, 25, 25, 25, 25, 25, 25, 25]),
    'fup': (62.0, [25, 25, 36, 152, 72, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25]),
    'fmid': (62.0, [260, 52, 32, 50, 83, 140, 231, 260, 260, 260, 260, 260, 128, 33, 56, 115, 242, 260, 260, 260, 260, 260, 260, 260, 260, 260, 260, 174, 87, 86, 86, 86, 86, 86, 86, 86, 86]),
}

def P(s, o=0.):
    """plan point at path length s, pushed out by o"""
    if s <= A0: return (-s, YC - o)
    if s <= S_N: t = (s - A0) / RR; return (-A0 - (RR + o) * math.sin(t), YC + RR - (RR + o) * math.cos(t))
    if s <= S_F: return (-W - o, YC + RR + s - S_N)
    t = (s - S_F) / RR; return (-A0 - (RR + o) * math.cos(t), YC + RR + 40. + (RR + o) * math.sin(t))

# ================================================================ 1. the painter (ordinary Python)
def paint(ver):
    import numpy as np
    from PIL import Image, ImageDraw, ImageFont, ImageFilter
    rng = np.random.default_rng(7)
    lin = lambda c: np.where(np.asarray(c, float) / 255 <= .04045, np.asarray(c, float) / 255 / 12.92, ((np.asarray(c, float) / 255 + .055) / 1.055) ** 2.4)
    srgb = lambda x: np.where(x <= .0031308, x * 12.92, 1.055 * np.clip(x, 0, None) ** (1 / 2.4) - .055)
    lib = {}
    def mat(slug):          # a material of our own library (CC0), as brightness around 1
        if slug not in lib:
            im = Image.open(f'{GAME}/build/materials/{slug}/roblox/{slug}_color.jpg').convert('RGB').resize((512, 512), 1)
            a = lin(np.asarray(im)); lib[slug] = a / a.mean((0, 1))
        return lib[slug]
    F = lambda px, b=True: ImageFont.truetype('C:/Windows/Fonts/' + (b if isinstance(b, str) else 'arialbd.ttf' if b else 'arial.ttf'), max(6, int(px)))

    class C:                # a canvas in studs: x to the right as seen from outside, z up; N = the colour seen at night (linear), H = height
        def __init__(c, x0, x1, z0, z1, k):
            c.x0, c.x1, c.z0, c.z1, c.k = x0, x1, z0, z1, k
            c.w, c.h = round((x1 - x0) * k), round((z1 - z0) * k)
            c.N = np.zeros((c.h, c.w, 3)); c.H = np.zeros((c.h, c.w))
            c.X = (np.arange(c.w) + .5) / k + x0; c.Zv = z1 - (np.arange(c.h) + .5) / k
        def box(c, x0, x1, z0, z1):
            f = lambda v, n: int(np.clip(round(v), 0, n))
            return slice(f((c.z1 - z1) * c.k, c.h), f((c.z1 - z0) * c.k, c.h)), slice(f((x0 - c.x0) * c.k, c.w), f((x1 - c.x0) * c.k, c.w))
        def fill(c, x0, x1, z0, z1, col, h=None, a=1.):
            b = c.box(x0, x1, z0, z1); c.N[b] = c.N[b] * (1 - a) + lin(col) * a
            if h is not None: c.H[b] = h
        def grad(c, x0, x1, z0, z1, lo, hi):          # bottom colour -> top colour
            b = c.box(x0, x1, z0, z1); n = c.N[b].shape[0]
            if n: t = np.linspace(1, 0, n)[:, None, None]; c.N[b] = lin(lo) * (1 - t) + lin(hi) * t
        def tex(c, x0, x1, z0, z1, slug, size, amt=1., bump=.3):   # real surface: multiply by the library material, size = studs per tile
            b = c.box(x0, x1, z0, z1); m = mat(slug); n = m.shape[0]
            iy = ((c.Zv[b[0]] / size % 1) * n).astype(int); ix = ((c.X[b[1]] / size % 1) * n).astype(int)
            g = m[iy][:, ix]; c.N[b] *= 1 + (g - 1) * amt; c.H[b] += (g.mean(2) - 1) * bump
        def mul(c, x0, x1, z0, z1, v): c.N[c.box(x0, x1, z0, z1)] *= v
        def shade(c, x0, x1, z0, z1, v0, v1):         # soft shadow, bottom factor -> top factor
            b = c.box(x0, x1, z0, z1); n = c.N[b].shape[0]
            if n: t = np.linspace(1, 0, n)[:, None, None]; c.N[b] *= v0 * (1 - t) + v1 * t
        def vglow(c, xs, z0, z1, col, near, far, joints=(), cross=.45, side=0):   # light of vertical strips on the wall beside them
            b = c.box(c.x0, c.x1, z0, z1); tot = np.zeros(c.w)
            for x in xs:
                d = np.abs(c.X - x); e = near[0] * np.exp(-d / near[1]) + far[0] * np.exp(-d / far[1])
                for j in joints:
                    if abs(j - x) > .5: e = np.where((c.X - j) * (x - j) < 0, e * cross, e)
                tot += e
            zz = c.Zv[b[0]]; v = 1 - .35 * np.clip(1 - np.minimum(zz - z0, z1 - zz) / 1.1, 0, 1)
            c.N[b] += (v[:, None] * tot[None])[..., None] * np.asarray(col)
        def slats(c, x0, x1, z0, z1, step, light, dark, h=.3):
            z = z0
            while z < z1 - .02:
                c.fill(x0, x1, z, min(z + step * .5, z1), light, h); c.fill(x0, x1, min(z + step * .5, z1), min(z + step, z1), dark, 0.); z += step
        def text(c, x, z, h, s, col, bold=True, glow=None, anchor='mm', fit=None, blur=0.):   # h = cap height in studs, x z = centre; col None = only the glow
            S = 4; px = h * c.k * S / .716; f = F(px, bold); b = f.getbbox(s, anchor='ls'); w = b[2] - b[0]
            pad = int(px * .8); im = Image.new('L', (w + 2 * pad, int(px * .716) + 2 * pad)); ImageDraw.Draw(im).text((pad - b[0], im.height - pad), s, 255, f, anchor='ls')
            if fit: im = im.resize((max(1, int(im.width * fit * c.k * S / w)), im.height))
            c.stamp(im.resize((max(1, im.width // S), max(1, im.height // S)), 1), x, z, col, glow)
        def stamp(c, im, x, z, col, glow=None):
            px, py = round((x - c.x0) * c.k - im.width / 2), round((c.z1 - z) * c.k - im.height / 2)
            M = Image.new('L', (c.w, c.h)); M.paste(im, (px, py)); a = np.asarray(M, float)[..., None] / 255
            for q in ([] if not glow else glow if isinstance(glow, list) else [glow]): g = np.asarray(M.filter(ImageFilter.GaussianBlur(q[1] * c.k)), float)[..., None] / 255; c.N += g * lin(q[0]) * q[2]
            if col is not None: c.N = c.N * (1 - a) + lin(col) * a
        def disc(c, x, z, r, col, glow=None):
            n = int(r * c.k * 2 * 4) + 8; im = Image.new('L', (n, n)); ImageDraw.Draw(im).ellipse((4, 4, n - 5, n - 5), fill=255); c.stamp(im.resize((n // 4, n // 4), 1), x, z, col, glow)
    logo = Image.open(f'{GAME}/imports/textures/cbbank/cbbank_logo_white.png').getchannel('A')
    WARM = np.array([1., .53, .085]); STRIP = (255, 242, 158)
    flat = ver == 'b'

    def relight(c, key, z0, z1):            # the measured light curve, laid over a painted wall
        if key in LIGHT: l = LIGHT[key]; q = l[0] + LSTEP * np.arange(len(l[1])); c.N[c.box(c.x0, c.x1, z0, z1)] *= np.interp(-c.X, q, np.array(l[1]) / 100.)[None, :, None]
    def wall(s0, s1, up, lo, k):            # one length of the bank's wall, seen from outside: x = -s
        c = C(-s1, -s0, 0., Z['top'], k); X = lambda l: [-v for v in l]
        # --- top floor: satin panels lit by the strips
        c.fill(-s1, -s0, Z['up0'], Z['top'], (62, 63, 67)); b = c.box(-s1, -s0, Z['up0'], Z['up1'])
        g = np.clip((-c.X - 9) / 9, 0, 1)[None, :, None]; c.N[b] *= 1 + g * np.array([.3, .02, -.42])
        c.tex(-s1, -s0, Z['up0'], Z['up1'], 'render_painted', 11, .5, .1)
        c.vglow(X(up), Z['up0'], Z['up1'], WARM, (.54, 1.5) if flat else (.56, 1.6), (.13, 3.4) if flat else (.16, 3.4), X(SEAM))
        for v in up:
            if 40 < v < 50: d = np.clip((c.X + v) / 4., 0, 1); c.N[b] *= np.where((c.X > -v) & (c.X < -v + 4.), .22 + .78 * d ** 2, 1)[None, :, None]
        if not flat: relight(c, 'fup' if s0 > 60 else 'up', Z['up0'], Z['up1'])
        for j in SEAM:
            if s0 + .1 < j < s1: c.mul(-j - .32, -j + .32, Z['up0'], Z['up1'], .84); c.fill(-j - .07, -j + .07, Z['up0'], Z['up1'], (40, 32, 26), -.4, .8)
        c.shade(-s1, -s0, Z['up1'] - 1., Z['up1'], 1., .62); c.fill(-s1, -s0, Z['up1'], Z['top'], (34, 28, 27), .5); c.tex(-s1, -s0, Z['up1'], Z['top'], 'steel_painted', 6, .5)
        # --- middle floor: dark rooms and curtains behind glass
        z0, z1 = Z['mid0'], Z['trans']
        c.fill(-s1, -s0, Z['up0'] - .5, Z['up0'], (50, 41, 37), .5); c.fill(-s1, -s0, Z['led0'], Z['mid0'], (40, 34, 35), .5)
        rooms = [(-1.4, .6, (46, 46, 58)), (.6, 4.1, (51, 50, 62)), (4.1, 6.2, (45, 43, 52)), (6.2, 8.5, (58, 53, 58)), (8.5, 12.87, (34, 36, 52)), (12.87, 17.1, (72, 65, 60)), (17.1, 21.5, (55, 47, 47)),
                 (21.5, 25.9, (72, 60, 51)), (25.9, 28.4, (47, 40, 41)), (28.4, 29.6, (92, 78, 64)), (29.6, 32.8, (62, 53, 51)), (32.8, 36.3, (57, 48, 47)), (36.3, 41, (62, 50, 43)), (41, 47, (62, 46, 38)), (47, 53, (72, 54, 40)),
                 (61, 66, (60, 46, 42)), (66, 71, (70, 54, 45)), (71, 95, (58, 45, 41))]
        for a, e, col in rooms: c.fill(-min(e, s1), -max(a, s0), z0, z1, col)
        x = c.X; pl = 1 + .10 * np.sin(x * 7.1) * np.sin(x * 2.3 + 1) + .05 * np.sin(x * 17); c.N[c.box(-s1, -s0, z0, z1)] *= pl[None, :, None]    # curtain folds
        if s0 < 10:
            c.fill(-36.2, -33., z0, 21.3, (31, 26, 36)); c.fill(-24.9, -23.6, z0, 17.4, (104, 90, 74)); c.fill(-22., -18., 21.2, z1, (84, 72, 62), a=.6)
            c.fill(-12.2, -9.2, z0, 22.6, (30, 33, 52)); c.fill(-7.9, -6.3, 21.4, z1, (78, 72, 72)); c.fill(-14.6, -13.4, 17.5, 21, (52, 46, 46))
            c.fill(-11.7, -10.7 + .1, 19.25, 19.75, (52, 214, 120))
        c.grad(-s1, -s0, z1, Z['mid1'], (84, 76, 68), (66, 60, 56)); c.shade(-s1, -s0, z1 - 1.2, z1, 1., .8)
        c.fill(-s1, -s0, z0, z0 + .45, (74, 63, 55), .3)
        if s0 < 5: c.slats(-4.1, 1.4, z1 - .2, Z['mid1'], .36, (72, 66, 66), (38, 34, 38))
        c.vglow(X(lo), z0, z1, WARM, (.34, .5) if flat else (.2, .5), (.03, 1.9) if flat else (.018, 1.9)); c.vglow(X(lo), z1, Z['mid1'], WARM, (.36, 1.9), (.13, 3.))
        if not flat: relight(c, 'fmid' if s0 > 60 else 'mid', z0, z1); relight(c, 'fmid' if s0 > 60 else 'val', z1, Z['mid1'])
        # --- band above the canopy
        c.grad(-s1, -s0, Z['can1'] - .9, Z['led0'], (90, 84, 82), (80, 75, 80)); c.N[c.box(-s1, -s0, 12.4, Z['led0'])] *= (.46 + .7 * np.clip((-x - 2) / 26, 0, 1))[None, :, None]
        c.tex(-s1, -s0, 12.4, Z['led0'], 'concrete_bare', 14, .5, .1)
        for j in SEAM[::2]:
            if s0 < j < s1: c.fill(-j - .05, -j + .05, Z['can1'], Z['led0'], (34, 31, 33), -.4)
        c.fill(-s1, -s0, Z['band1'], 12.45, (118, 98, 84)); c.shade(-s1, -s0, Z['band1'], 12.45, .8, 1.1)
        c.fill(-s1, -s0, 0, Z['band1'], (50, 45, 48))
        if s0 < 10: ground(c); sign(c)
        else:
            c.grad(-s1, -s0, 0, 19.2, (46, 36, 44), (52, 40, 42)); c.tex(-s1, -s0, 0, 19.2, 'render_painted', 9, .8); c.fill(-79.5, -65.3, 3.4, 11.4, (4, 34, 214)); c.shade(-79.5, -65.3, 3.4, 11.4, .8, 1.1); w = int(5.6 * c.k); c.stamp(logo.resize((w, int(w * logo.height / logo.width)), 1), -72.4, 8.2, (236, 238, 255)); c.text(-72.4, 4.5, 1., 'The Central Branch', (225, 228, 255), fit=10.5); c.fill(-64.8, -62.2, 0., 8., (38, 34, 52)); c.fill(-79.8, -65., 3.2, 3.4, (34, 28, 34))
        if flat: relief_drawn(c, s0, s1, up, lo)
        return c

    def poster(c, a, e, big):               # our own drawing: a savings pig in stadium light
        c.grad(a, e, .1, 7.6, (120, 200, 224), (106, 164, 240)); m = (a + e) / 2; b = c.box(a, e, .1, 7.6); X_, Z_ = np.meshgrid(c.X[b[1]], c.Zv[b[0]])
        ray = np.clip(np.cos(np.arctan2(Z_ - 2.7, X_ - m) * 14), 0, 1) * np.exp(-np.hypot(X_ - m, Z_ - 2.7) / 2.2); c.N[b] += ray[..., None] * np.array([.17, .17, .14]) + np.exp(-(np.hypot(X_ - m, (Z_ - 2.7) * .8) / 1.7) ** 2)[..., None] * np.array([.2, .15, .08])
        def oval(x, z, rx, rz, col): n = 8; w, h = int(rx * c.k * 2 * n) + 8, int(rz * c.k * 2 * n) + 8; im = Image.new('L', (w, h)); ImageDraw.Draw(im).ellipse((4, 4, w - 5, h - 5), fill=255); c.stamp(im.resize((w // n, h // n), 1), x, z, col)
        q = 1. if big else .8; W_, D_ = (246, 250, 252), (110, 150, 200)
        for x in (-.75, .75): oval(m + x * q, 1.25, .28 * q, .55, W_)
        for x in (-.72, .72): oval(m + x * q, 2.5 + 1.75 * q, .36 * q, .42 * q, W_)
        oval(m, 2.6, 1.32 * q, 1.45 * q, W_); oval(m, 2.35, .5 * q, .36 * q, (190, 214, 236))
        for x in (-1, 1): oval(m + x * .17 * q, 2.35, .07, .12, D_); oval(m + x * .5 * q, 3.1, .11, .14, D_)
        c.fill(m - .42 * q, m + .42 * q, 2.6 + 1.38 * q, 2.6 + 1.52 * q, D_); c.fill(a, e, .1, .75, (96, 196, 196), a=.8)
        c.text(m, 6.95, .3, 'CB BANK', (244, 250, 255)); c.text(m, 6.1, .26, 'The Central', (232, 244, 255), False); c.text(m, 5.4, .36, 'SAVE & WIN', (252, 254, 255), glow=((200, 230, 255), .15, .5))
    def ground(c):                          # bank front at night: a bright zone of lit blinds in the south, a dark zone of clear glass round the corner
        CR = (216, 197, 148); FR = (160, 134, 102); BL = c.X[None, :]; ZV = c.Zv[:, None]
        c.fill(-48.9, 1.4, 0, Z['band0'], CR); c.tex(-48.9, 1.4, 0, Z['band0'], 'banner_vinyl', 5, .3, .05)
        for a, e, v, hot in ((-.7, 1.4, .62, 0), (-4.3, -.7, 1.06, -2.6), (-12.9, -11.2, 1.02, -12.), (-25.9, -21.6, .95, -23.), (-30.4, -25.9, .78, -26.6), (-32.9, -30.4, .98, -32.2)):    # each blind: its own lamp above, dimmer to the frames and the floor
            b = c.box(a, e, 0, Z['band0']); x, z = c.X[b[1]][None, :], c.Zv[b[0]][:, None]
            l = .80 + .30 * np.exp(-((x - hot) / 1.5) ** 2 - ((z - 5.9) / 1.9) ** 2) - .10 * np.exp(-np.minimum(x - a, e - x) / .22) - .32 * np.clip((z - 6.7) / .8, 0, 1) - .12 * np.clip((3.2 - z) / 3.2, 0, 1); c.N[b] *= (v * l)[..., None] ** 1.15
            c.N[b] *= 1 + .035 * np.sign(np.sin(z * 2 * math.pi / .42))[..., None]          # the blind's slats
            q = a + .15
            while q < e - .5: c.fill(q, q + .95, 3.5, 3.78, (64, 60, 74), .2); c.fill(q + .22, q + .7, 3.58, 3.7, (140, 138, 150)); q += 1.2
        # round the corner: dark glass, a framed screen, brick foot, the lit pillar
        c.grad(-46., -36.3, 0, 7.6, (142, 122, 112), (84, 72, 78)); c.fill(-46., -36.3, 0., .9, (178, 146, 122))
        c.fill(-36.3, -32.9, 0, 7.6, (96, 86, 84)); c.grad(-36.3, -32.9, 0, 3.1, (140, 116, 98), (120, 100, 88)); c.tex(-36.3, -32.9, 0, 3.1, 'brick_red', 2.6, .25, .4)
        c.fill(-35.7, -33.1, 4.05, 7.5, (206, 186, 150), .4); c.grad(-35.35, -33.45, 4.4, 7.2, (34, 33, 48), (54, 48, 62), ); c.fill(-36., -32.9, 3.15, 3.9, (40, 38, 52), .2); q = -35.8
        while q < -33.4: c.fill(q, q + .45, 3.4, 3.62, (128, 130, 150)); q += .7
        b = c.box(-48.9, -46., 0, Z['band0']); g = np.exp(-((c.X[b[1]] + 48.1) / .7) ** 2); c.N[b] = (lin((112, 98, 94))[None] + g[:, None] * lin((178, 154, 132)))[None]; c.tex(-48.9, -46., 0, Z['band0'], 'concrete_bare', 8, .5); c.shade(-48.9, -46., 5.6, Z['band0'], 1., .72)
        c.disc(-32.55, 7.2, .2, (255, 252, 232), [((255, 236, 190), .28, 1.6), ((255, 214, 150), .9, .8)])
        poster(c, -21.5, -17.45, 0); poster(c, -17.25, -12.9, 1)
        c.fill(-11.2, -5.9, 0, 7.6, (150, 130, 104)); c.fill(-5.9, -4.3, 0, 7.6, (232, 202, 148)); b = c.box(-5.7, -4.5, 0, 7.6); c.N[b] *= (1 + .16 * np.sign(np.sin(c.X[b[1]] * 2 * math.pi / .4)))[None, :, None]; c.shade(-5.9, -4.3, 6.4, 7.6, 1., .78)
        # the row of small panes under the sign: dark, a lamp behind some of them
        c.grad(-46., 1.4, 7.65, Z['band0'], (110, 96, 88), (62, 54, 58))
        for x, w, col, v in ((-5.1, .9, (255, 210, 180), .22), (-7.4, 1.3, (170, 200, 255), .20), (-1.6, 1.2, (255, 220, 180), .05), (-12., .8, (255, 214, 180), .06), (-23.2, 1.3, (255, 220, 150), .09), (-41.8, 1.4, (255, 226, 210), .07), (-45.2, .8, (255, 226, 200), .06)):
            b = c.box(x - 3, x + 3, 7.68, Z['band0']); c.N[b] += np.exp(-((c.X[b[1]] - x) / w) ** 2)[None, :, None] * lin(col) * v
        for m in (.7, -4.3, -5.9, -11.2, -12.9, -17.35, -21.6, -25.9, -30.4, -32.9, -36.2, -46.): c.fill(m - .12, m + .12, 0, Z['band0'], FR, .5); c.shade(m - .12, m + .12, 4., Z['band0'], 1., .72)
        c.fill(-46., 1.4, 7.5, 7.68, (190, 160, 126), .5); c.fill(-48.9, 1.4, 0, .35, (120, 102, 84), .4)
        c.slats(-52., -48.9, 0, Z['band0'] + 3.8, .42, (182, 164, 152), (122, 106, 102)); c.shade(-52., -48.9, 0, 7., 1.05, .8)
    def roomw(c):                           # behind the dark glass: shelves in half light, one lit cupboard
        c.grad(0, c.x1, 0, c.z1, (112, 100, 104), (74, 62, 70)); x = c.x1
        for a, e, col in ((0, .9, (84, 72, 90)), (.9, 3.5, (110, 98, 104)), (3.5, 5.9, (70, 58, 66)), (5.9, 7.6, (150, 128, 104)), (7.6, x, (88, 74, 74))): c.fill(a, e, 0, c.z1, col); c.shade(a, e, 0, c.z1, 1.12, .82)
        for z in (1.6, 3., 4.4): c.fill(3.7, 5.7, z, z + .1, (104, 90, 92)); c.fill(1.1, 3.3, z + .2, z + .32, (134, 120, 124))
        c.fill(6.1, 7.4, .4, 5.4, (206, 174, 128)); c.fill(6.7, 6.8, .4, 5.4, (110, 90, 74)); c.fill(0, x, 0, 1., (78, 66, 70)); c.fill(0, x, 1., 1.12, (150, 132, 124)); c.shade(0, x, c.z1 - 1.2, c.z1, 1., .7)
    def roomd(c):                           # behind the doors: a warm hall, the counter with its lamp, a dark passage
        x = c.x1; c.grad(0, x, 0, c.z1, (134, 122, 104), (120, 110, 96)); c.tex(0, x, 0, c.z1, 'render_painted', 6, .4); c.fill(.3, 1.5, 0, 5.4, (70, 62, 62)); c.fill(1.5, 1.62, 0, 5.5, (176, 156, 124))
        c.fill(2.2, 4.6, 0, 2.3, (120, 96, 74)); c.fill(2.1, 4.7, 2.3, 2.5, (214, 190, 146)); g = np.exp(-((c.X - 3.5) / .9) ** 2)[None] * np.exp(-((c.Zv - 5.2) / 1.1) ** 2)[:, None]; c.N += g[..., None] * lin((255, 224, 170)) * .1; c.fill(2.7, 4.3, 4.7, 5.4, (158, 148, 128)); c.shade(0, x, c.z1 - 1.4, c.z1, 1., .66)
    def dband(c):                           # dark stripe with small white words across the door glass
        c.fill(0, c.x1, 0, c.z1, (44, 48, 66)); x = .2
        while x < c.x1 - .3: c.fill(x, x + .32, .16, .3, (150, 154, 170)); x += .46
        c.fill(1.2, 1.8, .42, .56, (214, 218, 226))
    def plinth(c): c.grad(0, c.x1, 0, c.z1, (150, 122, 104), (204, 172, 146)); c.tex(0, c.x1, 0, c.z1, 'pavers_forecourt', 8, .7, .4)
    def finb(c):                            # the side of a fin turned from its strip: dark bronze, a thin lit edge
        d = c.X; g = (d ** 7)[:, None]; c.N[:] = (lin((92, 56, 36)) * (1 - g) + lin((226, 176, 96)) * g)[None]; c.tex(0, 1, 0, 1, 'steel_painted', 5, .3)
    def fin(c):                             # side of a fin, wall (0) to front edge (.67), then its front: the strip's light runs out over it
        d = np.clip(c.X / .67, 0, 1); lo, hi = lin((110, 76, 42)), lin((234, 198, 108)); g = (d ** 1.7)[:, None]; row = lo * (1 - g) + hi * g; row[c.X > .67] = lin((236, 206, 116)); c.N[:] = row[None]
    def sign(c):                            # the blue band with CB BANK; geometry letters go on top in version a
        z0, z1 = Z['band0'], Z['band1']; m = (z0 + z1) / 2
        c.fill(-48.2, -.6, z0, z1, (0, 16, 243), .6); b = c.box(-48.2, -.6, z0, z1)
        g = .5 + .5 * np.sin(c.X[b[1]] * .9) * np.sin(c.X[b[1]] * .37 + 1); c.N[b] += (g[None, :, None] ** 3) * np.array([.004, .035, .01]) ; c.shade(-48.2, -.6, z0, z0 + .5, .8, 1.)
        c.fill(-48.35, -48.2, z0, z1, (50, 45, 48)); c.fill(-52., -48.4, 7.1, z1 + .15, (4, 40, 240), .6)
        c.disc(-49.8, 10.1, 1.05, (196, 224, 246)); c.text(-49.8, 7.75, .34, 'CB BANK', (225, 224, 255))
        c.disc(-22.6, m, 1.15, (206, 226, 248)); c.text(-16.7, 9.45, .5, 'The Central Branch', (214, 218, 255), False, fit=4.8); c.text(-45.6, 9.45, .42, 'The Central Branch', (214, 218, 255), False, fit=3.8)
        if flat:
            for x in (-7.1, -35.7): w = int(5. * c.k); c.stamp(logo.resize((w, int(w * logo.height / logo.width)), 1), x, m + .1, (236, 238, 255), ((60, 90, 255), .35, .35))
    def relief_drawn(c, s0, s1, up, lo):    # version b: everything that stands out of the wall, as seen from the road, painted flat
        front = lambda s: s < S_ARC + 2
        for l, z0, z1 in ((up, Z['up0'], Z['up1']), (lo, Z['mid0'], Z['mid1'])):
            if s0 < 10:
                for s in (3.9, 8.5, 12.87, 17.1, 21.5, 28.4, 32.8, 36.3): 
                    if l is lo: c.fill(-s - .1, -s + .1, z0, z1, (112, 96, 80), .4)
            for s in l:
                if front(s): s -= .75 * (69.6 - s) / 83     # drawn on the wall, so moved to where the strip is seen from the road
                if l is lo and s0 < 10 and s == lo[1]:
                    for q in MIR: c.fill(-q - .32, -q + .32, z0 + .3, z1 - .6, (246, 206, 104), .3)
                if front(s):                # the bronze side of the fin, the strip's reflection in the glass, the strip itself
                    c.fill(-s - .62, -s - .15, z0, z1, (108, 74, 58)); c.fill(-s - 1.05, -s - .9, z0 + .2, z1 - .5, (222, 158, 88))
                    if l is lo and 15 < s < 17: c.fill(-s - 1.95, -s - 1.8, z0 + .2, z1 - .5, (196, 140, 88))
                    c.fill(-s - .19, -s + .19, z0, z1, STRIP, .8); c.fill(-s - .1, -s + .1, z0, z1, (255, 255, 214), .8)
        x0, x1 = -s1, -s0
        c.fill(x0, x1, Z['trans'], Z['trans'] + .14, (128, 106, 78)); c.vglow([-s for s in lo], Z['trans'], Z['trans'] + .14, WARM, (.4, 1.2), (.1, 3.))
        for z in (Z['up0'], Z['mid0']): c.shade(x0, x1, z - 1.7, z - .75, 1., .72)
        c.shade(x0, x1, 10.6, Z['band1'], 1., .94)
    def pier(k):                            # stone + louvre pier of the north side
        c = C(-S_P1, -S_P0, 0., Z['top'], k); a, m, e = -S_P1, -55.5, -S_P0
        c.fill(a, e, 0, Z['top'], (190, 138, 78)); b = c.box(a, e, 12.4, Z['top']); c.N[b] *= (.62 + .75 * np.clip((c.X - a) / 6.5, 0, 1))[None, :, None]
        c.tex(a, e, 12.4, Z['top'], 'concrete_bare', 9, .7); 
        for z in (15.6, 20.2, 24.8, 29.4): c.fill(a, e, z, z + .1, (92, 62, 38), -.3)
        for z0, z1 in ((14.2, 19.8), (20.8, 25.4), (26.4, 32.6)): c.fill(m - .1, e - .3, z0 - .1, z1 + .1, (122, 84, 48)); c.slats(m, e - .4, z0, z1, .34, (116, 80, 48), (52, 34, 24))
        c.grad(a, e, 0, 12.4, (96, 86, 98), (130, 124, 160)); c.tex(a, m, 0, 12.4, 'concrete_bare', 9, .6); c.slats(m, e, .3, 12.4, .42, (152, 150, 184), (84, 80, 108)); c.shade(a, e, 0, 2.5, .8, 1.)
        return c

    def dark(k):                            # the dark block over the two shops
        c = C(DX0, DX1, DZ0, DT1, k); D = (57, 57, 85)
        c.fill(DX0, DX1, DZ0, DT1, D); b = c.box(DX0, DX1, DZ0, DT1); c.N[b] *= ((1.02 - .2 * np.clip((c.Zv - DZ0) / 16, 0, 1))[:, None] * (.72 + .28 * np.clip((c.X - 2) / 9, 0, 1))[None])[..., None]
        c.N[b] *= 1 + np.clip((c.Zv - DZ0 - .5) / 16, 0, 1)[:, None, None] ** 1.5 * np.array([-.5, -.33, -.16])
        g = np.clip(1.6 - np.abs(c.X - 24.) / 5.5, 0, 1); c.N[b] += (g[None] * np.clip(1 - (c.Zv - DZ0) / 9, 0, 1)[:, None])[..., None] * np.array([.085, .06, .045])
        c.tex(DX0, DX1, DZ0, DT1, 'steel_painted', 9, .55, .08); x = DX0
        while x < DX1: c.fill(x - .05, x + .05, DZ0, DT1, (38, 37, 58), -.4); x += 2.115
        for z in (16.6, 22.9, 28.9): c.fill(DX0, DX1, z - .05, z + .05, (38, 37, 58), -.4)
        for i, (a, e) in enumerate(WIN):
            t = 24.3 if not i else 25.; c.fill(a, e, DZ0, t, (31, 39, 77), -.8); c.grad(a, e, DZ0, 15, (40, 44, 78), (31, 39, 77)); c.slats(a, e, t, t + (3.2 if not i else 5.), .42, (54, 55, 82), (30, 31, 52))
            if i:                            # the room with the blue light
                bb = c.box(32.1, 43.8, 16.7, 23.4); X_, Z_ = np.meshgrid(c.X[bb[1]], c.Zv[bb[0]])
                m = np.clip((23.6 - Z_) / 3.6, 0, 1) ** 1.3 * np.where(X_ < 37.6, 1, .72) * np.clip((44.2 - X_) / 2.4 - np.clip(Z_ - 20.5, 0, 9) * .3, 0, 1); c.N[bb] = c.N[bb] * (1 - m[..., None]) + lin((10, 6, 240)) * m[..., None]
            if flat:
                for z in SLAT: c.fill(a - .1, e + .1, z - .13, z + .13, (78, 78, 108), .6); c.mul(a, e, z - .5, z - .13, .8)
                c.fill((a + e) / 2 - .1, (a + e) / 2 + .1, DZ0, t, (44, 46, 76), .5)
        c.shade(DX0, DX1, DT1 - 1.2, DT1, 1., .8); c.mul(DX0, DXM, DT0 - .5, DT0, .75)
        return c

    def shops(k):                           # the two shop fronts, y = 3.5, from pier to pier
        c = C(1.4, 55., 0., 12.45, k)
        c.fill(1.4, 55, 0, 12.45, (52, 50, 74))
        for x0, x1, f0, f1, gl in ((3., 26.1, (50, 55, 112), (62, 62, 108), 0), (28.6, 52.6, (92, 96, 152), (104, 106, 164), 1)):
            c.grad(x0, x1, 7.9, 11.75, f0, f1); c.tex(x0, x1, 7.9, 11.75, 'steel_painted', 8, .4); c.fill(x0, x1, 11.75, 12.45, (128, 108, 96)); c.fill(x0, x1, 7.75, 7.95, (30, 28, 40), .5)
            if not gl:
                c.grad(x0, x1, 0, 7.75, (44, 42, 66), (52, 54, 88)); n = 7; ws = (x1 - x0) / n
                for i in range(n):
                    a = x0 + i * ws
                    if i in (1, 3, 4, 6): c.fill(a + .4, a + ws - .4, 0., 6.2, (34, 34, 56)); c.fill(a + .7, a + ws - .9, 2.4, 2.7, (120, 112, 130)); c.fill(a + .7, a + ws - 1.3, 3.8, 4., (96, 88, 110))
                    for z in (2.9, 4.3): c.disc(a + ws * (.35 + .2 * (i % 2)), z, .14, (208, 180, 150))
                for x in (14.7, 16.4): b = c.box(x - .3, x + .3, 0, 7.5); r = rng.random((c.h, c.w)); c.N[b] = np.where(r[b][..., None] > .45, lin((236, 168, 108)), lin((96, 66, 60)))   # the pylons in the glass
            else:
                c.grad(x0, x1, 0, 7.75, (70, 104, 250), (44, 84, 246)); c.fill(48.3, 52.4, 0, 7.6, (158, 148, 244)); c.grad(48.3, 52.4, 0, 3., (128, 118, 220), (158, 148, 244))
                c.fill(x0, x0 + 2., 0, 7.75, (60, 62, 120)); c.fill(44.6, 47.9, 0, 7.6, (224, 234, 255)); c.disc(46.2, 4.2, 1.3, (70, 100, 240)); c.fill(45.2, 47.4, .8, 2.3, (90, 120, 245))
                for x in (33.5, 37.2, 41.2): c.fill(x, x + .3, .4, 7., (30, 60, 190)); c.fill(x + .6, x + 2.6, 1.5, 3.2, (150, 180, 255)); c.fill(x + .8, x + 2.2, 4.6, 5.2, (206, 222, 255))
            n = 7
            for i in range(n + 1): x = x0 + (x1 - x0) * i / n; c.fill(x - .1, x + .1, 0, 7.8, (72, 70, 98) if not gl else (120, 130, 200), .5)
            c.fill(x0, x1, 0, .5, (50, 46, 58), .5)
        under = c.N[c.box(1.4, 55, 0, 7.75)].copy()
        halo = lambda x0, x1, z0, z1, v: c.N.__setitem__(slice(None), c.N + np.exp(-(np.clip(np.maximum(x0 - c.X, c.X - x1), 0, None)[None] ** 2 + np.clip(np.maximum(z0 - c.Zv, c.Zv - z1), 0, None)[:, None] ** 2) / 1.6)[..., None] * lin((120, 140, 255)) * v * ((c.Zv > 7.9) & (c.Zv < 11.8))[:, None, None])
        if flat: halo(11.6, 22.9, 8.2, 11.2, .22); halo(36.6, 47.8, 8.8, 10.8, .3)
        else:                                # the board behind the letters: their own light, close and wide
            for x, z, h, w, s in ((NX1[2], 10.1, 2.15, NX1[3], NAME1[0][1:]), (42.2, 9.85, 1.95, 11., NAME2[0]), (17.2, 8.42, .72, 11.2, NAME1[1])): c.text(x, z, h, s, None, FAT if h > 1 else True, [((150, 176, 255), .26, .8), ((126, 156, 255), .9, .9 if h > 1 else .3)], fit=w)
            c.text(NX1[0], 10.1, 2.1, 'T', None, True, [((255, 40, 60), .3, .3)], fit=NX1[1]); c.N[c.box(1.4, 55, 7.75, 7.95)] = lin((30, 28, 40)); c.N[c.box(1.4, 55, 0, 7.75)] = under
        if flat:
            c.text(NX1[0], 10.1, 2.1, 'T', (238, 34, 54), fit=NX1[1]); c.text(NX1[2], 10.1, 2.1, 'EMPO', (250, 253, 255), fit=NX1[3]); c.text(17.2, 8.35, .72, NAME1[1], (246, 250, 255), fit=11.2); c.text(42.2, 9.85, 1.9, NAME2[0], (250, 253, 255), fit=11.)
        return c
    # small pieces
    def simple(w, h, k, fn): c = C(0, w, 0, h, k); fn(c); return c
    def brick(c): c.grad(0, c.x1, 0, c.z1, (96, 78, 80), (76, 62, 68)); c.grad(0, c.x1, 0, 11.5, (118, 90, 90), (206, 154, 146)); c.tex(0, c.x1, 0, c.z1, 'brick_red', 2.6, .32, .5); c.shade(0, c.x1, 10.8, 12.4, 1., .8)
    def fairy(c):                           # pylon wrapped in warm light strings
        c.fill(0, c.x1, 0, c.z1, (206, 146, 66)); r = rng.random((c.h // 2 + 1, c.w // 2 + 1)).repeat(2, 0).repeat(2, 1)[:c.h, :c.w]; row = ((c.Zv * 3.2) % 1 < .62)[:, None]
        c.N = np.where((r > .28)[..., None] & row[..., None], lin((255, 232, 140)), c.N); c.N = np.where((r > .82)[..., None], lin((255, 248, 206)), c.N); c.fill(0, .12, 0, c.z1, (112, 62, 34)); c.fill(c.x1 - .12, c.x1, 0, c.z1, (112, 62, 34)); c.H = r * .5
    def hedge(c):                           # small leaves, dark gaps between them
        im = Image.new('RGB', (c.w * 2, c.h * 2), (29, 39, 36)); d = ImageDraw.Draw(im); k = c.k * 2
        for i in range(5200):
            x, y, an, L = rng.random() * im.width, rng.random() * im.height, rng.random() * 6.28, k * rng.uniform(.13, .24); g = rng.uniform(.55, 1.25) * (.72 + .5 * (i / 5200)); u, v = math.cos(an), math.sin(an)
            for dx in (-im.width, 0, im.width): d.polygon([(x + dx - u * L, y - v * L), (x + dx - v * L * .42, y + u * L * .42), (x + dx + u * L, y + v * L), (x + dx + v * L * .42, y - u * L * .42)], fill=tuple(int(min(255, q * g)) for q in (65, 83, 74)))
        c.N[:] = lin(np.asarray(im.resize((c.w, c.h), 1))); c.H = c.N[..., 1] / c.N[..., 1].max(); c.shade(0, c.x1, 0, c.z1, .85, 1.35)
    def soffit(c):                          # x along the wall, z = out from the wall (0) to the edge; blue light of the sign on it
        c.grad(0, c.x1, 0, c.z1, (150, 142, 236), (92, 86, 176)); c.fill(0, c.x1, 0, .5, (236, 214, 200)); c.tex(0, c.x1, 0, c.z1, 'steel_painted', 6, .3); x = 1.5
        while x < c.x1: c.fill(x - .04, x + .04, 0, c.z1, (74, 68, 140)); x += 4.2
    def sofs(c):                            # the same along the street: the line sits at the edge (2.66 to 3.3 out), its light spreads over both sides
        d = c.Zv; g = np.exp(-np.abs(d - 3.) / .8); c.N[:] = (lin((104, 88, 104))[None] + g[:, None] * lin((206, 168, 130)))[:, None]; c.tex(0, c.x1, 0, c.z1, 'steel_painted', 6, .3); x = 1.5
        while x < c.x1: c.fill(x - .04, x + .04, 0, c.z1, (96, 78, 78)); x += 4.2
    def sofn(c):                            # and on the north side: the line at the wall, warm light up to a stud and a half, then the sign's blue
        d = c.Zv; g = np.exp(-(np.clip(d - .7, 0, None) / 1.05) ** 2.2); c.N[:] = (lin((106, 116, 226))[None] * (1 - g[:, None]) + g[:, None] * lin((250, 212, 176)))[:, None]; c.tex(0, c.x1, 0, c.z1, 'steel_painted', 6, .3); x = 1.5
        while x < c.x1: c.fill(x - .04, x + .04, 1.2, c.z1, (78, 80, 170)); x += 4.2
    def cove(c): c.fill(0, 4, 0, 1, (255, 226, 192)); c.fill(0, 4, 0, .3, (222, 178, 138)); c.fill(0, 4, .42, .55, (190, 150, 120))
    def fascia(c): c.fill(0, c.x1, 0, 1, (62, 58, 62)); c.slats(0, c.x1, .05, 1., .32, (92, 84, 82), (44, 41, 47)); c.tex(0, c.x1, 0, 1, 'steel_painted', 4, .4)
    def bronze(c): c.fill(0, c.x1, 0, c.z1, (112, 78, 56)); c.tex(0, c.x1, 0, c.z1, 'steel_painted', 5, .5)
    def metal(c): c.fill(0, c.x1, 0, c.z1, (46, 39, 38)); c.tex(0, c.x1, 0, c.z1, 'steel_painted', 6, .7)
    def frame(c): c.fill(0, c.x1, 0, c.z1, (166, 140, 108) if not flat else (126, 108, 86)); c.tex(0, c.x1, 0, c.z1, 'steel_painted', 5, .4)
    def stone(c): c.fill(0, c.x1, 0, c.z1, (92, 82, 76)); c.tex(0, c.x1, 0, c.z1, 'pavers_forecourt', 8, .8, .4)
    def slat(c): c.fill(0, c.x1, 0, c.z1, (80, 80, 110)); c.tex(0, c.x1, 0, c.z1, 'steel_painted', 5, .4)
    def lit(c): c.grad(0, c.x1, 0, c.z1, (238, 196, 140), (120, 86, 66)); c.tex(0, c.x1, 0, c.z1, 'steel_painted', 6, .3)    # soffit in warm light
    def plain(c): c.grad(0, c.x1, 0, c.z1, (104, 96, 106), (150, 138, 148)); c.tex(0, c.x1, 0, c.z1, 'concrete_bare', 7, .5)
    def tread(c): c.fill(0, c.x1, 0, 1, (96, 78, 66)); c.grad(0, c.x1, .6, 1, (170, 148, 130), (212, 188, 166)); c.tex(0, c.x1, 0, 1, 'concrete_bare', 6, .5)
    def ghost(c): c.fill(0, 1, 0, 1, (252, 210, 108)); c.fill(0, 1, 0, .12, (150, 96, 50)); c.fill(0, 1, .9, 1, (170, 112, 60))
    def blade(txt):
        def f(c): c.fill(0, c.x1, 0, c.z1, (38, 34, 170) if txt == NAME1[0] else (206, 204, 220)); c.text(c.x1 / 2, c.z1 / 2, .42, txt, (240, 240, 255) if txt == NAME1[0] else (40, 40, 60), fit=c.x1 * .72)
        return f
    def totem(c):
        c.grad(0, c.x1, 0, c.z1, (118, 108, 110), (182, 172, 176)); c.tex(0, c.x1, 0, c.z1, 'concrete_bare', 7, .5)
        m = c.x1 / 2; c.fill(m - .7, m + .7, 8.4, 10.1, (30, 70, 190)); c.text(m, 9.25, .95, 'P', (225, 236, 255)); c.fill(m - .6, m + .6, 5.9, 7.2, (150, 180, 235)); c.fill(m - .35, m + .35, 6.2, 6.9, (60, 80, 150))
        c.text(m, 4.9, .8, '<', (255, 168, 40)); c.fill(m - .75, m + .75, 3.6, 3.85, (190, 205, 240)); c.fill(m - .75, m + .75, 3.05, 3.3, (190, 205, 240)); c.fill(m - .75, m + .75, 7.6, 7.85, (190, 205, 240))

    q = 2 if flat else 1
    near = wall(SR, S_P0, UP, LO, 32); keep = dict(Z); Z.update(FZ); far = wall(S_P1, S_END, FUP, FLO, 24); Z.update(keep)
    def crop(c, z0, z1): d = C(c.x0, c.x1, z0, z1, c.k); b = c.box(c.x0, c.x1, z0, z1); d.N, d.H = c.N[b].copy(), c.H[b].copy(); d.h, d.w = d.N.shape[:2]; return d
    K = {}   # name -> (canvas, pixels per stud in the sheet, turned?)
    if flat:
        K['near'] = (near, 16.4, 0); K['pier'] = (pier(24), 10.4, 0); K['far'] = (far, 9.4, 0); K['dark'] = (dark(24), 10.6, 0); K['shops'] = (shops(32), 12.6, 0)
    else:
        e = 18.6
        for n, a, b in (('up', Z['up0'], Z['up1']), ('mid', Z['mid0'], Z['mid1']), ('sp', 12.4, Z['led0']), ('band', 7.1, 11.9), ('gnd', 0, Z['band0'])): K[n] = (crop(near, a, b), e, 0)
        for n, a, b in (('fup', FZ['up0'], Z['up1']), ('fmid', FZ['mid0'], FZ['mid1']), ('flow', 0, FZ['led0'])): K[n] = (crop(far, a, b), 7., 0)
        K['pier'] = (pier(24), 8.6, 1); K['dark'] = (dark(24), 9., 0); K['shops'] = (shops(32), 16.4, 0)
    if not flat:
        for n, fn, w, h, k in (('roomw', roomw, 9.5, 6.6, 9), ('roomd', roomd, 5., 7.4, 11), ('dband', dband, 2.1, .7, 18), ('plinth', plinth, 6, 4, 10), ('fin', fin, 1., 1., 18), ('finb', finb, 1., 1., 14)): K[n] = (simple(w, h, 32, fn), k, 0)
    s = 1. if flat else 1.
    K['brick'] = (simple(3.5, 32.4, 24, brick), 8.5 * s, 1); K['fairy'] = (simple(1.3, 10., 48, fairy), 24, 1); K['hedge'] = (simple(9, 3.4, 40, hedge), 17, 0)
    K['soffit'] = (simple(12.6, 4.1, 24, soffit), 10, 0); K['cove'] = (simple(4, 1, 24, cove), 14, 0); K['sofs'] = (simple(12.6, 4.1, 24, sofs), 9, 0); K['sofn'] = (simple(12.6, 4.1, 24, sofn), 9, 0); K['fascia'] = (simple(10, 1, 32, fascia), 18, 0)
    for n, fn, w, h in (('bronze', bronze, 3, 2), ('metal', metal, 5, 2), ('frame', frame, 3, 1.5), ('stone', stone, 7, 4), ('slat', slat, 3, .5), ('lit', lit, 5, 3.2)): K[n] = (simple(w, h, 24, fn), 14, 0)
    K['tread'] = (simple(4, 1, 24, tread), 14, 0); K['ghost'] = (simple(1, 1, 24, ghost), 16, 0); K['totem'] = (simple(2., 12.4, 32, totem), 14, 1); K['post'] = (simple(1.7, 12.4, 24, plain), 9, 1)
    K['bl1'] = (simple(2.6, 1.6, 40, blade(NAME1[0])), 24, 0); K['bl2'] = (simple(2.6, 1.6, 40, blade(NAME2[0])), 24, 0)

    # --- packing into one square sheet (largest free rectangles), 3 px of the edge colour around each piece
    def pack(f, key):
        items = []
        for n, (c, k, turn) in K.items():
            w, h = max(4, round((c.x1 - c.x0) * k * f)), max(4, round((c.z1 - c.z0) * k * f)); items.append((n, h if turn else w, w if turn else h))
        items.sort(key=key); free = [(0, 0, TEX, TEX)]; pos = {}
        for n, w, h in items:
            W2, H2 = w + 6, h + 6; fit = [r for r in free if r[2] >= W2 and r[3] >= H2]
            if not fit: return None
            x, y, _, _ = min(fit, key=lambda r: (min(r[2] - W2, r[3] - H2), r[1])); pos[n] = (x + 3, y + 3, w, h); new = []
            for r in free:
                if x >= r[0] + r[2] or x + W2 <= r[0] or y >= r[1] + r[3] or y + H2 <= r[1]: new.append(r); continue
                if x > r[0]: new.append((r[0], r[1], x - r[0], r[3]))
                if x + W2 < r[0] + r[2]: new.append((x + W2, r[1], r[0] + r[2] - x - W2, r[3]))
                if y > r[1]: new.append((r[0], r[1], r[2], y - r[1]))
                if y + H2 < r[1] + r[3]: new.append((r[0], y + H2, r[2], r[1] + r[3] - y - H2))
            new = list(set(new)); free = [r for r in new if not any(q is not r and q[0] <= r[0] and q[1] <= r[1] and q[0] + q[2] >= r[0] + r[2] and q[1] + q[3] >= r[1] + r[3] for q in new)]
        return pos
    f = 1.15; pos = None
    while pos is None:
        f -= .005
        for key in (lambda t: -t[2], lambda t: -t[1] * t[2], lambda t: -max(t[1:]), lambda t: -t[1]): pos = pos or pack(f, key)
    Nn = np.zeros((TEX, TEX, 3)); Hh = np.zeros((TEX, TEX)); uv = {}
    for n, (x, y, w, h) in pos.items():
        c, k, turn = K[n]; a, g = c.N, c.H
        if turn: a, g = np.rot90(a, -1), np.rot90(g, -1)      # turned: the piece's top points right in the sheet
        a = np.stack([np.asarray(Image.fromarray(a[..., i].astype('float32')).resize((w, h), Image.BOX if w < a.shape[1] else Image.BICUBIC)) for i in range(3)], -1)
        g = np.asarray(Image.fromarray(g.astype('float32')).resize((w, h), Image.BOX)); a = np.pad(a, ((3, 3), (3, 3), (0, 0)), 'edge'); g = np.pad(g, 3, 'edge')
        Nn[y - 3:y + h + 3, x - 3:x + w + 3] = a; Hh[y - 3:y + h + 3, x - 3:x + w + 3] = g
        uv[n] = dict(r=[x / TEX, 1 - (y + h) / TEX, (x + w) / TEX, 1 - y / TEX], x=[c.x0, c.x1], z=[c.z0, c.z1], turn=turn)
    # --- night picture -> colour + glow mask:  N = colour * (AMB + GLOW * mask)
    Nn = np.clip(Nn, .002, 1.); mx = Nn.max(2); m = np.clip((mx / CAP - AMB) / GLOW, 0, 1); col = Nn / (AMB + GLOW * m)[..., None]
    # what is not lit keeps its own day colour (27 Dec: one rule for all made the hedge mint and the dark block violet in the game)
    for n, day in dict(hedge=(46, 68, 38), dark=(62, 62, 70), shops=(84, 84, 96), flow=(92, 78, 74)).items():
        if n not in pos: continue
        x, y, w, h = pos[n]; b = np.s_[y - 3:y + h + 3, x - 3:x + w + 3]; un = np.clip(1 - m[b] / .05, 0, 1)[..., None]
        if n == 'hedge': m[b] = 0; col[b] = Nn[b] / AMB; un = np.ones_like(un)      # leaves never glow
        k = lin(day) / ((col[b] * un).sum((0, 1)) / max(un.sum(), 1)); col[b] *= 1 + un * (k - 1)
    base = f'{OUT}/central_corner_{ver}'
    dither = lambda a: np.clip(a * 255 + rng.random(a.shape[:2] + (1,) * (a.ndim - 2)) - .5, 0, 255).round().astype('uint8')
    Image.fromarray(dither(np.clip(srgb(col), 0, 1))).save(base + '_color.png', optimize=True); Image.fromarray(dither(m)).save(base + '_glow.png', optimize=True)
    if not flat:
        
        for ax in (0, 1): Hh = (np.roll(Hh, 1, ax) + 2 * Hh + np.roll(Hh, -1, ax)) / 4
        gy, gx = np.gradient(Hh); v = np.dstack([-gx * 1.6, gy * 1.6, np.ones_like(Hh)]); v /= np.linalg.norm(v, axis=2, keepdims=True)
        Image.fromarray(((v * .5 + .5) * 255).round().astype('uint8')).save(base + '_normal.png', optimize=True)
    import cv2
    def outline(a):         # picture -> outer rings with their holes, in units of the picture's height, origin in the middle
        a = cv2.resize(a, None, fx=900 / a.shape[1], fy=900 / a.shape[1], interpolation=cv2.INTER_AREA) if a.shape[1] > 900 else a
        a = cv2.copyMakeBorder(a, 4, 4, 4, 4, cv2.BORDER_CONSTANT, value=0); cs, hi = cv2.findContours((a > 127).astype('uint8'), cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE); g = []
        x0, y0, w, h = cv2.boundingRect((a > 127).astype('uint8')); pt = lambda c: [[float((p[0][0] - x0 - w / 2) / h), float((y0 + h / 2 - p[0][1]) / h)] for p in cv2.approxPolyDP(c, .0022 * 900, True)]
        for i, c in enumerate(cs):
            if hi[0][i][3] < 0 and cv2.contourArea(c) > 60:
                k, ho = hi[0][i][2], []
                while k >= 0: ho += [pt(cs[k])] if cv2.contourArea(cs[k]) > 60 else []; k = hi[0][k][0]
                g.append([pt(c)] + ho)
        return g, w / h
    def word(s, b=True): f = F(260, b); b = f.getbbox(s); im = Image.new('L', (b[2] - b[0] + 20, b[3] - b[1] + 20)); ImageDraw.Draw(im).text((10 - b[0], 10 - b[1]), s, 255, f); return outline(np.asarray(im))
    lg = np.asarray(logo).copy(); lg = cv2.morphologyEx(lg, cv2.MORPH_CLOSE, np.ones((5, 5), 'uint8'))
    json.dump(dict(logo=outline(lg), T=word('T'), EMPO=word('EMPO', FAT), sub=word(NAME1[1]), n2=word(NAME2[0], FAT)), open(f'{PIC}/letters.json', 'w'))
    json.dump(uv, open(f'{PIC}/uv_{ver}.json', 'w'))
    print(ver, 'sheet scale %.3f' % f, 'used %.0f%%' % (100 * sum(w * h for _, _, w, h in pos.values()) / TEX ** 2), {n: round(K[n][1] * f, 1) for n in K if K[n][1] > 0})

if __name__ == '__main__':
    import subprocess, time
    ver = sys.argv[1]; assert ver in 'ab'; os.makedirs(PIC, exist_ok=True); paint(ver)
    lock = f'{GAME}/build/swarm/heavy.lock'; t0 = time.time()
    if '--paint-only' in sys.argv: sys.exit()
    while True:
        try: os.mkdir(lock); break
        except FileExistsError:
            if time.time() - t0 > 540: sys.exit('heavy.lock is still taken')
            time.sleep(1.5)
    try: r = subprocess.run(['C:/Program Files/Blender Foundation/Blender 3.6/blender.exe', '-b', '--factory-startup', '-P', os.path.join(HERE, 'build.py'), '--', ver] + sys.argv[2:], capture_output=True, text=True, errors='replace')
    finally: os.rmdir(lock)
    print('\n'.join(l for l in (r.stdout + r.stderr).splitlines() if l.startswith('>>') or 'rror' in l or 'Traceback' in l or ', line ' in l) or (r.stdout + r.stderr)[-1500:])
