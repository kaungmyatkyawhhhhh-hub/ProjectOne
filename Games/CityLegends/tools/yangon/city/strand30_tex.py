"""strand30_tex.py: our own painted pictures of the Strand -> build/famous30/strand/tex. Colours from the Dusit front picture 2026, kept under 200-ish for our sun"""
import station30_tex as T
from station30_tex import *
from station30_cut import green, bleed
from strand30_maps import ART, CUT
from PIL import ImageFont
OUT2 = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../build/famous30/strand/tex"); os.makedirs(OUT2, exist_ok=True); T.OUT = OUT2; save = T.save
CREAM, LINE, FR, GL, CUR = (207, 195, 164), (170, 156, 124), (26, 32, 40), (34, 44, 52), (104, 108, 104)


def tiles(n=512):
    """smooth painted render; only a faint grey under the ledges (v 0 = cornice)"""
    y = np.arange(n)[:, None] / n; r = np.random.RandomState(3); c = np.array(CREAM, float) * (1 + .009 * noise((n, n), ((70, 1), (18, .6)), 1) + .012 * noise((n, n), ((1, 1), (2.5, 1)), 2))[..., None]
    a = G1(r.randn(n), 5, mode="wrap"); a /= a.std(); k = np.clip(1 - y / np.clip(.07 + .04 * a, .01, .2)[None], 0, 1) * .16; k = G(k, (2, 1), mode="wrap")[..., None]; save("wal", c * (1 - k) + np.array((96, 90, 78.)) * k)
    y, x = np.mgrid[0:n, 0:n] / n; w = np.cos(2 * np.pi * x * 20) ** 7; save("rof", np.array((142, 140, 138.)) * (1 + .12 * w - .16 * np.exp(-((y * 2) % 1) * 60) + .04 * noise((n, n), (((60, 9), 1), ((2, 2), .4)), 8))[..., None])


def sash(s, n, cols, rows, trans=.24, arch=False, curtain=True, seed=0):
    r = random.Random(seed + len(n)); s.cell(n).rect(0, 0, 1, 1, CREAM)
    if arch: q = s.w / s.h * .5; s.ell(.5, q, .5, q, FR); s.rect(0, q, 1, 1, FR); s.ell(.5, q + .01, .44, q - .025, GL, 230); s.rect(.06, q, .94, .985, GL, 230)
    else: s.rect(0, 0, 1, 1, FR); s.rect(.07, .025, .93, .985, GL, 230)
    top = q if arch else .02
    if curtain: [s.rect(a, top + .06, b, .97, CUR, 235) for a, b in ((.10, .24), (.76, .90))]; [s.rect(a, top + .06, a + .02, .97, (74, 80, 80), 235) for a in (.14, .19, .80, .85)]
    for i in range(1, cols): s.rect(i / cols - .03, .02 if not arch else .05, i / cols + .03, .99, FR)
    for y in [trans + (1 - trans) * j / rows for j in range(rows)]: s.rect(.03, y - .012, .97, y + .012, FR)
    s.line([(.62, .30), (.80, .14)], (62, 74, 82), 3); s.line([(.24, .82), (.40, .66)], (56, 68, 76), 3)


def rest(s):
    s.cell("door").rect(0, 0, 1, 1, (150, 136, 108)); s.rect(.10, .05, .90, 1, (46, 30, 22)); [s.rect(a, .09, a + .36, .30, GL, 255) for a in (.13, .51)]; [(s.rect(a, .34, a + .36, .98, (62, 40, 28)), s.rect(a + .05, .40, a + .31, .72, (96, 84, 62), 255), s.rect(a + .05, .77, a + .31, .93, (50, 32, 23))) for a in (.13, .51)]; s.rect(.47, .55, .53, .66, (170, 140, 80))
    s.cell("louv").rect(0, 0, 1, 1, (46, 44, 42)); [s.rect(.06, i / 14 + .02, .94, i / 14 + .045, (84, 80, 74)) for i in range(14)]
    s.cell("block").rect(0, 0, 1, 1, CREAM); [(s.rect(0, i / 9 - .008, 1, i / 9, (140, 122, 90)), s.rect(0, i / 9, 1, i / 9 + .006, (222, 208, 176))) for i in range(1, 9)]
    s.cell("pave").rect(0, 0, 1, 1, (70, 68, 64)); r = random.Random(6)
    for j in range(22):
        for i in range(-1, 12): x = (i + .5 * (j % 2)) / 11; k = r.uniform(.82, 1.12); (x + .08 > 0 and x < 1) and s.rect(max(0, x + .006), j / 22 + .006, min(1, x + .084), (j + 1) / 22 - .004, tuple(int(c * k) for c in (112, 108, 100)))
    s.cell("dent").rect(0, 0, 1, 1, (150, 134, 104)); s.rect(0, 0, 1, .24, (222, 216, 198)); s.rect(0, .86, 1, 1, (222, 216, 198)); [s.rect((i + .22) / 28, .24, (i + .78) / 28, .80, (222, 216, 198)) for i in range(28)]
    s.cell("panel").rect(0, 0, 1, 1, (222, 216, 198)); s.rect(.18, .18, .82, .82, LINE); s.rect(.26, .26, .82, .82, CREAM)
    s.cell("pot").rect(0, 0, 1, 1, (52, 54, 60)); [s.rect(.1 + .2 * i, .06, .12 + .2 * i, 1, (44, 46, 52)) for i in range(5)]; s.rect(0, 0, 1, .06, (74, 76, 82))
    s.cell("lant").rect(0, 0, 1, 1, (28, 26, 24)); [s.rect(.08 + .31 * i, .12, .31 + .31 * i, .88, (196, 170, 112), 255) for i in range(3)]
    s.cell("annw").rect(0, 0, 1, 1, CREAM); [(s.rect(x - .15, y, x + .15, y + .27, LINE), s.rect(x - .12, y + .02, x + .12, y + .25, FR), s.rect(x - .105, y + .035, x + .105, y + .24, GL, 200), s.rect(x - .01, y + .02, x + .01, y + .25, FR), s.rect(x - .12, y + .09, x + .12, y + .105, FR), s.rect(x - .18, y + .27, x + .18, y + .29, (222, 216, 198))) for x in (.25, .75) for y in (.03, .365, .70)]
    for n, c in dict(plain=(222, 217, 202), black=(24, 24, 25), bark=(96, 86, 72), shade=(150, 140, 118), white=(216, 215, 211)).items(): s.cell(n).rect(0, 0, 1, 1, c)
    s.cell("glow").rect(0, 0, 1, 1, (214, 196, 150), 255); s.cell("stone").rect(0, 0, 1, 1, (150, 142, 124)); [s.rect(i / 4, 0, i / 4 + .008, 1, (118, 110, 94)) for i in range(4)]


def cuts(s):
    f = ImageFont.truetype("C:/Windows/Fonts/georgiab.ttf", 58 * S)
    for n, c in (("sign", (24, 24, 25, 255)), ("signB", (150, 134, 104, 255))):
        x, y, w, h = [v * S for v in CUT[n]]; L = "STRAND HOTEL"; d = ImageDraw.Draw(s.im); W = [d.textlength(q, font=f) for q in L]; gap = (w - 12 - sum(W)) / (len(L) - 1); p = x + 6
        for q, k in zip(L, W): d.text((p, y + 1), q, font=f, fill=c); p += k + gap
    s.cell("grille"); D = (30, 31, 33, 255); s.rect(0, 0, 1, .09, D); s.rect(0, .91, 1, 1, D); [s.rect(x, 0, x + .018, 1, D) for x in (0, .10, .30, .49, .68, .88, .982)]; [s.line([(a, .5), ((a + b) / 2, .12), (b, .5), ((a + b) / 2, .88), (a, .5)], D, 4) for a, b in ((.12, .30), (.32, .49), (.51, .68), (.70, .88))]; s.rect(0, .47, 1, .53, D)
    s.cell("lamp"); s.rect(.47, 0, .53, .22, D); s.poly([(.5, .10), (.82, .30), (.18, .30)], D); s.poly([(.20, .30), (.80, .30), (.68, .86), (.32, .86)], D); [s.poly([(a, .34), (b, .34), (c, .82), (e, .82)], (206, 176, 112, 255)) for a, b, c, e in ((.25, .42, .44, .355), (.45, .55, .545, .455), (.58, .75, .645, .56))]; s.rect(.42, .86, .58, .95, D)


if __name__ == "__main__":
    tiles(); s = Sheet(ART, 1024, 1024, "RGB", (214, 206, 184)); [sash(s, *q) for q in (("winN", 1, 1), ("winM", 2, 1), ("winS", 2, 1), ("winG", 4, 2, .3), ("winP", 2, 2, .22))]; sash(s, "winA", 2, 1, .34, True); sash(s, "arched", 2, 2, .34, True); rest(s)
    a = np.asarray(s.im.resize((1024, 1024), Image.LANCZOS), float); m = np.asarray(s.g.resize((1024, 1024), Image.LANCZOS), float)[..., None] / 255; a *= (1 + .014 * noise((1024, 1024), ((24, 1), (3, .5)), 31))[..., None]; save("art", a)
    warm = np.clip((a * .5 + 84) * np.array((1.22, 1.0, .66)), 0, 235); save("lit", a * .3 * (1 - m) + warm * m); save("litE", 255 * np.repeat(m, 3, 2)); s = Sheet(CUT, 1024, 512, "RGBA", (0, 0, 0, 0)); cuts(s); green(s); save("cut", bleed(np.asarray(s.im.resize((1024, 512), Image.LANCZOS)).astype(float)))
