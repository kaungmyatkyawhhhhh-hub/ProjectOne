"""station30_back.py: what stands behind the front: hipped wings, west wing with its canopy, long platform roofs, platform and a train"""
from station30_tower import *


def bays(f, a, b, rows, step=13.0, cellname="back", w=5.2, col=(238, 235, 228), y1=43.0, lit=.3, piers=True):
    """a plain rhythm wall: flat piers, two windows between them on every floor; rows = [(foot, head)]"""
    n = max(1, round((b - a) / step)); s = (b - a) / n; f.face("WAL", a, b, 0, -1, y1, None, col)
    for i in range(n):
        x = a + s * (i + .5); [art(f, cellname, x - w, x + w, .06, y0, yh, lit) for y0, yh in rows]
        if piers: f.box("WAL", a + s * i - .8, a + s * i + .8, 0, .6, 0, y1, "fse")
    if piers: f.box("WAL", b - .8, b + .8, 0, .6, 0, y1, "fse")


def wing(u0, u1, v0, v1, faces, y=43.0, r=51.0):
    top(y + 6); R3 = [(3, 10.5), (18, 25.5), (31, 38.5)]
    for s in faces: f = {"w": front(u0, "w"), "e": front(u1, "e"), "s": front(v1, "s")}[s]; a, b = dict(w=(v0, v1), e=(-v1, -v0), s=(u0, u1))[s]; bays(f, a, b, R3)
    "n" in faces or front(v0 + .1).face("WAL", -u1, -u0, 0, 0, y, None, (206, 202, 194))
    hip("ROF", u0 - 1.4, u1 + 1.4, v0 - (0 if "n" not in faces else 1.4), v1 + 1.4, y + .9, r); solid("Wing", u0, u1, -2, y, v0, v1)


def west():
    u0, u1, v0, v1 = -379.6, -236.9, 3.6, 60.0; e = front(v0); top(35); a, b = -u1, -u0; n = 11; s = (b - a) / n; P = [(a + s * (i + .5)) for i in range(n)]
    e.wall("WAL", a, b, 0, 13.6, 27.6, [(x - 2.5, x + 2.5, 17.6, 23.0, False) for x in P], .8); e.wall("WAL", a, b, 0, -1, 13.6, [(x - 3.0, x + 3.0, .3, 9.6, False) for x in P], .8, f="stb")
    for i, x in enumerate(P):
        art(e, "bar", x - 2.5, x + 2.5, -.8, 17.6, 23, .4); art(e, "backd" if i % 3 else "hall", x - 3, x + 3, -.8, .3, 9.6, .7, part=(0, 0, 1, 1) if i % 3 else (0, 0, .4, 1)); e.face("CUT", x - .8, x + .8, .1, 24.2, 26.0, cell("CUT", "knob"))
        [e.box("WAL", x + k - .3, x + k + .3, 0, .25, 14.4, 23.6, "fse", (255, 255, 255)) for k in (-3.1, 3.1)]
    for f, q in ((front(u0, "w"), (v0, v1)), (front(u1, "e"), (-v1, -v0))): bays(f, *q, [(3, 9.5), (17.6, 23)], 14, "back", 4.2, y1=27.6, piers=False)
    front(v1, "s").face("WAL", u0, u1, 0, -1, 27.6); hip("ROF", u0 - 1.6, u1 + 1.6, v0 - 1.8, v1 + 1.6, 28.5, 40.5); solid("West", u0, u1, -2, 28, v0, v1)
    top(20); front(18).face("WAL", 218.3, 236.9, 0, -1, 19); quad("ROF", (-236.9, 19, 17), (-218.3, 19, 17), (-218.3, 23, 60), (-236.9, 23, 60), (0, 1, -.1)); solid("Link", -236.9, -218.3, -2, 19, 18, 60)
    c0, c1, w0 = -290.0, -237.6, -22.0; top(16)                             # flat canopy on round posts before the way in
    g = front(w0); g.box("WAL", -c1, -c0, w0 - v0, 0, 11.4, 13.4, "fbtse", (236, 232, 224), None, (120, 124, 108)); solid("Canopy", c0, c1, 11.4, 13.4, w0, v0)
    for u in (c0 + 3, (c0 + c1) / 2, c1 - 3): lathe("WAL", (u, w0 + 3), [(1.5, -1), (1.5, .8), (1.15, .9), (1.05, 10.6), (1.5, 11.4)], 10, (228, 214, 176)); solid("Post", u - 1.2, u + 1.2, -1, 11.4, w0 + 1.8, w0 + 4.2)
    p0, p1 = -371.0, -311.0; quad("ART", (p0, 11.5, -17), (p1, 11.5, -17), (p1, 14.4, v0), (p0, 14.4, v0), (0, 1, -.1), cell("ART", "blue")); quad("ART", (p0, 11.4, -17), (p1, 11.4, -17), (p1, 14.3, v0), (p0, 14.3, v0), (0, -1, .1), cell("ART", "iron"))
    for u in np.linspace(p0 + 1.5, p1 - 1.5, 5): prism("ART", ngon((u, -15.6), .45, 6), -1, 11.4, tk="ART"); solid("Post", u - .5, u + .5, -1, 11.4, -16.1, -15.1)


def shed(u0, u1, v0, v1, y0, y1, vent=2.6, col=W_):
    """long sheet roof with a raised ridge"""
    m = (v0 + v1) / 2; h = 2.4; ym = y1 - (y1 - y0) * h / ((v1 - v0) / 2)
    for a, sg in ((v0, -1), (v1, 1)):
        quad("ROF", (u0, y0, a), (u1, y0, a), (u1, ym, m + sg * h), (u0, ym, m + sg * h), (0, 1, sg * .3), None, col); quad("ART", (u0, y0 - .12, a), (u1, y0 - .12, a), (u1, ym - .12, m + sg * h), (u0, ym - .12, m + sg * h), (0, -1, 0), cell("ART", "iron"), (150, 150, 150))
        quad("ROF", (u0, ym + 1.6, m + sg * (h + 1)), (u1, ym + 1.6, m + sg * (h + 1)), (u1, y1 + vent, m), (u0, y1 + vent, m), (0, 1, sg * .4), None, (222, 226, 214)); front(m + sg * h, "s" if sg > 0 else "n").face("ART", *sorted((sg * u0, sg * u1)), 0, ym, ym + 1.7, cell("ART", "louv", 0, .1, .1, .5))
        front(a, "s" if sg > 0 else "n").face("ART", *sorted((sg * u0, sg * u1)), .03, y0 - .9, y0, cell("ART", "iron"))
    for u, f in ((u0, "w"), (u1, "e")): g = front(u, f); q = sorted((v0, v1)) if f == "w" else (-v1, -v0); mm = m if f == "w" else -m; g.poly("ART", [(q[0], y0 - .9), (q[1], y0 - .9), (q[1], y0), (mm, y1 + vent - .3), (q[0], y0)], 0, (170, 176, 160))


def platforms():
    u0, u1 = -379.6, 210.4; quad("ART", (-184.6, 19.0, 23), (u1, 19.0, 23), (u1, 16.6, 45), (-184.6, 16.6, 45), (0, 1, .1), cell("ART", "iron"), (255, 255, 255))
    shed(-184.4, u1 + .5, 42, 73, 15.4, 21.5); shed(u0 - .5, u1 + 1.0, 71 - 9.5, 99.4, 14.4, 21.0, col=(232, 230, 220)); top(16)
    f = front(61.0, "s"); n = 36; s = (u1 - u0) / n; f.face("WAL", u0, u1, 0, 0, 14.6, None, (214, 208, 196)); [art(f, "backd" if i % 3 else "back", u0 + s * (i + .5) - 4.4, u0 + s * (i + .5) + 4.4, .06, 1.3 if i % 3 else 4.0, 10.4, .8) for i in range(n)]
    e = front(u1, "e"); e.face("WAL", -61, -24.3, 0, -1, 16); front(45, "w")
    quad("YRD", (u0, 1.2, 61), (u1, 1.2, 61), (u1, 1.2, 98.4), (u0, 1.2, 98.4), (0, 1, 0), None, (226, 222, 214)); front(98.4, "s").face("ART", u0, u1, 0, -4, 1.2, cell("ART", "conc"), (180, 176, 168)); quad("ART", (u0, 1.27, 96.6), (u1, 1.27, 96.6), (u1, 1.27, 97.1), (u0, 1.27, 97.1), (0, 1, 0), cell("ART", "white"))
    solid("Platform", u0, u1, -4, 1.2, 61, 98.4); solid("Hall", -184.6, u1, -2, 16, 24, 61); solid("Hall", u0, -184.6, -2, 14, 60, 61); m = 20; [front(u0, "w").face("ART", 61, 98.4, 0, -4, 1.2, cell("ART", "conc"))]; e.face("ART", -98.4, -61, 0, -4, 1.2, cell("ART", "conc"))
    for i in range(m + 1): u = u0 + 4 + (u1 - u0 - 8) * i / m; prism("ART", [(u - .5, 91.5), (u + .5, 91.5), (u + .5, 92.5), (u - .5, 92.5)], 1.2, 17.2, top=False); solid("Post", u - .5, u + .5, 1, 15, 91.5, 92.5); rng.random() < .5 and i < m and front(80, "s").box("ART", u + 5, u + 14, -1.2, .8, 2.6, 3.0, "ftse", W_, cell("ART", "bark"))
    quad("YRD", (u0, -2.2, 98.4), (u1, -2.2, 98.4), (u1, -2.2, 113.6), (u0, -2.2, 113.6), (0, 1, 0), None, (176, 158, 136)); [front(v, "s").box("ART", u0, u1, -.35, 0, -2.2, -1.5, "ft", W_, cell("ART", "iron")) for v in (103.7, 108.5)]; solid("Track", u0, u1, -4, -2.2, 98.4, 113.6)


def train(n=5, u=-150.0, L=58.0):
    """a cream and red train of the circle line at platform 1; its windows shine at night"""
    for i in range(n):
        a, b, v0, v1 = u + (L + 1.6) * i, u + (L + 1.6) * i + L, 101.6, 110.6; [art(f, "train", p, q, 0, -1.0, 10.4, 1) for f, p, q in ((front(v1, "s"), a, b), (front(v0), -b, -a))]; [art(f, "nose", p, q, 0, -1.0, 10.4, 1 if i in (0, n - 1) else 0) for f, p, q in ((front(b, "e"), -v1, -v0), (front(a, "w"), v0, v1))]
        m = (v0 + v1) / 2; [quad("ART", (a, 10.4, p), (b, 10.4, p), (b, 12.0, q), (a, 12.0, q), (0, 1, .4 * (1 if p > m else -1)), cell("ART", "iron")) for p, q in ((v0, m - 1.8), (v1, m + 1.8))]; quad("ART", (a, 12, m - 1.8), (b, 12, m - 1.8), (b, 12, m + 1.8), (a, 12, m + 1.8), (0, 1, 0), cell("ART", "iron")); [front(g, d).poly("ART", [(k * v0, 10.4), (k * v1, 10.4), (k * (m + 1.8), 12), (k * (m - 1.8), 12)], 0) for g, d, k in ((b, "e", -1), (a, "w", 1))]
        for c in (a + 9, b - 9): front(m + 3.2, "s").box("ART", c - 4.5, c + 4.5, -6.4, 0, -2.2, -1.0, "fse", W_, cell("ART", "black")); front(m - 3.2).face("ART", -c - 4.5, -c + 4.5, 0, -2.2, -1.0, cell("ART", "black"))
    solid("Train", u, u + (L + 1.6) * n - 1.6, -2, 12, 101.6, 110.6)
