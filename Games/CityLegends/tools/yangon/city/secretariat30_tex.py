"""secretariat30_tex.py: our own painted pictures of the Secretariat -> build/famous30/secretariat/tex (tools of station30_tex.py). Colours from f022, f416, f405"""
import station30_tex as T
from station30_tex import *
from station30_cut import green, bleed
from secretariat30_maps import ART, CUT
OUT2 = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../build/famous30/secretariat/tex"); os.makedirs(OUT2, exist_ok=True); T.OUT = OUT2; save = T.save
RED, CR, CRD, GL, FR = (170, 72, 48), (208, 180, 114), (162, 130, 76), (38, 44, 48), (54, 50, 48)


def tiles(n=512):
    """brick 16 studs wide, painted dull red; sheet roof 169 137 144 a little darker"""
    y, x = np.mgrid[0:n, 0:n]; h, w = 16, 32; row = y // h; k = ((x + (row % 2) * w // 2) % n) // w; r = np.random.RandomState(2).rand(n // h, n // w); tone = r[row, k]; j = ((y % h) < 2) | (((x + (row % 2) * w // 2) % w) < 2)
    c = np.array(RED, float) * (1 + .20 * (tone - .5) + .022 * noise((n, n), ((60, 1), (14, .7)), 3) + .03 * noise((n, n), ((1, 1),), 4))[..., None]; c = np.where(j[..., None], c * .80 + 9, c); d = np.clip(noise((n, n), (((50, 12), 1),), 6) - .9, 0, 1.6)[..., None] * .05; save("brk", c * (1 - d) + np.array((70, 48, 40.)) * d)
    y, x = y / n, x / n; w = np.cos(2 * np.pi * x * 16) ** 9; c = np.array((158, 124, 126.)) * (1 + .10 * w - .16 * np.exp(-((y * 2) % 1) * 60) + .035 * noise((n, n), (((60, 10), 1), ((2, 2), .4)), 8))[..., None]; save("rof", c)


def bricks(s, n):
    s.cell(n).rect(0, 0, 1, 1, RED); H = s.h // 7
    for i in range(H):
        s.rect(0, i / H, 1, i / H + .12 / H, (144, 62, 43)); [s.rect((k + .5 * (i % 2)) * 14 / s.w, i / H, (k + .5 * (i % 2)) * 14 / s.w + 1 / s.w, (i + 1) / H, (144, 62, 43)) for k in range(int(s.w / 14) + 1)]


def arch(s, cx, w, spr, foot, c, glow=0, asp=1.0):
    """an arch shape: half width w (0..1 of the cell), spring height spr, foot"""
    rh = w * s.w / s.h * asp; s.ell(cx, spr, w, rh, c, glow); s.rect(cx - w, spr, cx + w, foot, c, glow)


def windows(s):
    bricks(s, "tw"); arch(s, .5, .42, .40, .93, CR); arch(s, .5, .33, .40, .90, CRD); arch(s, .5, .31, .40, .90, CR); s.rect(.08, .92, .92, .985, CR)                      # two slim lights and a ring under one arch
    for x in (.345, .655): arch(s, x, .125, .45, .88, GL, 230); [s.line([(x, .36), (x, .88)], (94, 96, 92), 1)] + [s.line([(x - .12, .48 + .06 * i), (x + .12, .52 + .06 * i)], (80, 84, 82), 1) for i in range(6)] + [s.line([(x + .12, .48 + .06 * i), (x - .12, .52 + .06 * i)], (80, 84, 82), 1) for i in range(6)]
    s.ell(.5, .235, .10, .068, GL, 230); s.rect(.485, .40, .515, .88, CR); s.poly([(.44, .05), (.56, .05), (.53, .17), (.47, .17)], CR)
    bricks(s, "sg"); s.rect(.14, .20, .86, .95, CR); s.rect(.24, .27, .76, .90, CRD); s.rect(.26, .29, .74, .90, GL, 230); s.poly([(.08, .20), (.5, .04), (.92, .20)], CR); s.poly([(.26, .175), (.5, .085), (.74, .175)], RED); s.rect(.06, .93, .94, .985, CR); s.rect(.485, .29, .515, .9, FR); [s.rect(.26, y, .74, y + .012, FR) for y in (.45, .62, .78)]
    bricks(s, "sp"); [(arch(s, x, .20, .36, .90, CR), arch(s, x, .135, .36, .88, GL, 230), s.rect(x - .008, .22, x + .008, .88, (120, 118, 108)), s.rect(x - .13, .55, x + .13, .565, (120, 118, 108))) for x in (.29, .71)]; s.rect(.04, .88, .96, .97, CR)
    bricks(s, "ga"); arch(s, .5, .46, .47, 1, CR); arch(s, .5, .34, .47, 1, CRD); arch(s, .5, .32, .47, 1, GL, 230); s.rect(.485, .1, .515, 1, CR); [s.rect(.18, y, .82, y + .02, CR) for y in (.46, .74)]; s.ell(.5, .30, .11, .083, CR); s.ell(.5, .30, .075, .056, GL, 230); [s.line([(.5 - .32 * math.cos(math.pi * i / 6), .47 - .24 * math.sin(math.pi * i / 6)), (.5, .47)], CR, 2) for i in (1, 5)]
    bricks(s, "bq"); s.rect(.08, .06, .92, .94, CR); s.rect(.20, .15, .80, .86, INK, 180); [s.line([(.2, .15 + .118 * i), (.8, .15 + .118 * (i + 1))], (96, 90, 80), 1.6) for i in range(6)]; [s.line([(.8, .15 + .118 * i), (.2, .15 + .118 * (i + 1))], (96, 90, 80), 1.6) for i in range(6)]
    bricks(s, "tri"); arch(s, .5, .40, .32, .93, CR); arch(s, .5, .30, .32, .55, GL, 230); s.rect(.20, .37, .80, .93, CRD); s.rect(.22, .39, .78, .91, (92, 44, 40)); s.rect(.485, .39, .515, .91, (60, 32, 30)); [s.rect(x, .42 + .045 * i, x + .22, .44 + .045 * i, (66, 34, 32)) for x in (.25, .53) for i in range(10)]; s.rect(.08, .92, .92, .985, CR)
    bricks(s, "rnd"); s.ell(.5, .5, .42, .42, CR); s.ell(.5, .5, .30, .30, CRD); s.ell(.5, .5, .28, .28, INK, 120)
    s.cell("pair").rect(0, 0, 1, 1, RED); s.rect(0, 0, 1, .06, CR); s.rect(0, .47, 1, .55, CR)                                     # north range: windows over arches
    [(s.rect(x - .14, .10, x + .14, .44, CR), s.rect(x - .09, .14, x + .09, .42, GL, 230), arch(s, x, .16, .74, 1, CR), arch(s, x, .115, .74, 1, INK, 120)) for x in (.27, .75)]; [s.rect(x, .06, x + .05, 1, CR) for x in (0, .485, .95)]


def arcades(s):
    for n, y0, up in (("arcG", 1.0, 0), ("arcU", .84, 1)):                              # three arches between wide piers
        bricks(s, n); s.rect(0, 0, 1, .06, CR)
        for x in (.21, .5, .79):
            arch(s, x, .125, .42 if not up else .40, 1, CR); arch(s, x, .098, .42 if not up else .40, 1, (52, 44, 40), 150); arch(s, x - .012, .078, .45, 1, (108, 102, 92), 170); s.rect(x - .055, .52, x + .02, 1, (46, 34, 28), 120)
        for x in (.0, .325, .62, .915): w = .085 if x in (.0, .915) else .055; s.rect(x, .40, x + w, .46, CR); [s.rect(x, .48 + .13 * i, x + w, .59 + .13 * i, CR) for i in range(4)] if not up else s.rect(x + .01, .46, x + w - .01, 1, CR)
        if up: s.rect(.08, .74, .92, .77, CR); s.rect(.08, .95, .92, 1, CR); [s.rect(.085 + .0165 * i, .77, .094 + .0165 * i, .95, CR) for i in range(51)]
    for n, d in (("walk", 0), ("walkU", 1)):                                         # the back wall of the walk, in shade, with dark doors
        s.cell(n).rect(0, 0, 1, 1, (120, 114, 102), 60); s.rect(0, 0, 1, .10, (70, 62, 54), 60); [(s.rect(x, .28, x + .15, 1, (74, 62, 50)), s.rect(x + .015, .30, x + .135, 1, (40, 30, 26), 60), s.rect(x + .015, .30, x + .135, .42, GL, 255)) for x in (.10, .42, .74)]; [s.ell(x, .16, .012, .016, (210, 200, 160), 255) for x in (.33, .66)]


def small(s):
    s.cell("clock").ell(.5, .5, .5, .5, CRD); s.ell(.5, .5, .485, .485, CR); s.ell(.5, .5, .40, .40, (92, 72, 48)); s.ell(.5, .5, .385, .385, (190, 188, 176), 255)
    for i in range(12): a = math.pi * i / 6; s.line([(.5 + .30 * math.sin(a), .5 - .30 * math.cos(a)), (.5 + .355 * math.sin(a), .5 - .355 * math.cos(a))], INK, 6)
    s.line([(.5, .5), (.38, .36)], INK, 8); s.line([(.5, .5), (.60, .20)], INK, 5); s.ell(.5, .5, .03, .03, INK)
    s.cell("quo").rect(0, 0, 1, 1, RED); [(s.rect(0 if i % 2 else .16, i / 12 + .008, 1 if i % 2 else .84, (i + 1) / 12 - .008, CR), s.rect(0 if i % 2 else .16, (i + 1) / 12 - .016, 1 if i % 2 else .84, (i + 1) / 12 - .008, CRD)) for i in range(12)]
    s.cell("cap").rect(0, 0, 1, 1, CRD); s.rect(0, 0, 1, .16, CR); [s.poly([(x - .10, 1), (x + .10, 1), (x + .13, .35), (x, .2), (x - .13, .35)], CR) for x in (.12, .37, .63, .88)]; [s.ell(x, .3, .09, .14, (214, 182, 122)) for x in (.1, .9)]
    s.cell("dent").rect(0, 0, 1, 1, CRD); s.rect(0, 0, 1, .28, CR); s.rect(0, .84, 1, 1, CR); [s.rect((i + .2) / 22, .28, (i + .75) / 22, .72, CR) for i in range(22)]
    s.cell("stone").rect(0, 0, 1, 1, (176, 160, 130)); [s.rect(i / 6, 0, i / 6 + .006, 1, (130, 114, 88)) for i in range(6)]; s.rect(0, .5, 1, .53, (130, 114, 88))
    s.cell("carve").rect(0, 0, 1, 1, CRD); r = random.Random(4)                         # own leaf scrolls round a disc
    for k in (-1, 1):
        for i, (x, y, q) in enumerate(((.13, .66, .20), (.27, .55, .17), (.38, .78, .13))): [s.line([(.5 + k * (x + q * (1 - t / 40) * math.cos(t / 5 + i)), y + 1.8 * q * (1 - t / 40) * math.sin(t / 5 + i)) for t in range(36)], CR, 5)]
    s.ell(.5, .52, .10, .19, CR); s.ell(.5, .52, .07, .133, CRD); s.ell(.5, .52, .045, .085, CR); s.rect(0, .94, 1, 1, CR)
    s.cell("scale").rect(0, 0, 1, 1, (88, 96, 92))
    for j in range(8, -1, -1): [s.ell((i + .5 * (j % 2)) / 14, j / 8, .042, .13, tuple(int(c * q) for q in [r.uniform(.85, 1.1)] for c in (116, 124, 120))) for i in range(15)]
    s.cell("rusty").rect(0, 0, 1, 1, CR)
    for j in range(8): [(s.rect(max(0, (i + .5 * (j % 2)) / 5 + .012), j / 8 + .012, (i + 1 + .5 * (j % 2)) / 5 - .012, (j + 1) / 8 - .012, (204, 170, 108)), s.rect(max(0, (i + .5 * (j % 2)) / 5 + .012), (j + 1) / 8 - .03, (i + 1 + .5 * (j % 2)) / 5 - .012, (j + 1) / 8 - .012, CRD)) for i in range(-1, 5) if (i + .5 * (j % 2)) / 5 > -.15]
    s.cell("hallw").rect(0, 0, 1, 1, (190, 172, 116)); [(s.rect(x, .24, x + .12, .74, (84, 66, 48)), s.rect(x + .01, .27, x + .11, .71, GL, 230), s.rect(x + .055, .27, x + .065, .71, (150, 140, 120))) for x in (.06, .24, .42, .60, .78)]; s.rect(0, .92, 1, 1, (120, 104, 76))
    s.cell("pave").rect(0, 0, 1, 1, (122, 112, 100)); [s.rect(0, i / 4, 1, i / 4 + .012, (92, 84, 76)) for i in range(4)]; [s.rect((i + .5 * (j % 2)) / 3, j / 4, (i + .5 * (j % 2)) / 3 + .012, (j + 1) / 4, (92, 84, 76)) for i in range(4) for j in range(4)]
    for n, c in dict(bark=(96, 86, 72), plain=CR, red=RED, black=INK, iron=(82, 86, 88), white=(188, 186, 178), green=(48, 72, 56), brown=(84, 64, 46), grey=(122, 126, 124)).items(): s.cell(n).rect(0, 0, 1, 1, c)
    s.cell("glow").rect(0, 0, 1, 1, (210, 190, 140), 255)


def cuts(s):
    W = (*CR, 255); s.cell("bal"); s.rect(0, 0, 1, .14, W); s.rect(0, .84, 1, 1, W)                  # yellow bottle balustrade
    for i in range(17): x = (i + .5) / 17; s.rect(x - .010, .1, x + .010, .9, W); s.ell(x, .56, .021, .16, W); s.ell(x, .30, .013, .07, W)
    s.cell("fence"); D, C = (44, 66, 54, 255), (150, 146, 134, 255); s.rect(0, .90, 1, 1, (96, 98, 90, 255)); s.rect(0, .84, 1, .88, D)          # bars bent outward in an S
    for i in range(15): x = .04 + i / 15.6; s.line([(x + .05, .0), (x + .055, .08), (x + .03, .20), (x - .004, .34), (x, .52), (x, .92)], D, 3.4)
    s.rect(.012, .50, .99, .53, D); s.rect(0, .1, .03, 1, C)


if __name__ == "__main__":
    tiles(); s = Sheet(ART, 1024, 1024, "RGB", CR); windows(s); arcades(s); small(s); a = np.asarray(s.im.resize((1024, 1024), Image.LANCZOS), float); m = np.asarray(s.g.resize((1024, 1024), Image.LANCZOS), float)[..., None] / 255
    a *= (1 + .03 * noise((1024, 1024), ((24, 1), (3, .5)), 31))[..., None]; save("art", a); warm = np.clip((a * .5 + 84) * np.array((1.22, 1.0, .66)), 0, 235); save("lit", a * .3 * (1 - m) + warm * m); save("litE", 255 * np.repeat(m, 3, 2))
    s = Sheet(CUT, 1024, 512, "RGBA", (0, 0, 0, 0)); cuts(s); green(s); save("cut", bleed(np.asarray(s.im.resize((1024, 512), Image.LANCZOS)).astype(float)))
