"""Aventador LP700-4: 19 / 20 inch, five straight spokes, each made of two raised bars with a deep channel between them; the
bars open into a Y and frame five big six-sided windows that reach the rim's edge. Gloss black, a thin cut line along every
window. Photo: image.carzy.net .../car_2019062417094856_mMTqdH.jpg (rear wheel, traced); colours: caricos.com LP 700-4 no. 4."""

from wheelkit import disc, ring, sink

INFO = dict(
    name="Enf834",
    cars=["lambrini_lp700"],
    repeats=5,  # the windows
    spokes=5,
    bolts=5,
    machined=True,
    lip="none",
    turn=96.7,  # the middle of a window
    tyre_front=(0.255, 0.661, 0.76),
    tyre_rear=(0.335, 0.709, 0.78),
    deep=0.05,
    paint=((18, 18, 20), 0.15, 0.17),
    bright=((112, 114, 118), 0.7, 0.28),
    cap_rgb=(14, 14, 16),
    bolt_rgb=(30, 30, 32),
    barrel_rgb=(20, 20, 22),
    caliper_rgb=(16, 16, 16),
    photo="Enf834",
    tol=0.002,
    valve=96.7 + 72 + 36,
)


def build(w):
    w.bowl([(0.12, 0.215), (0.14, 0.12), (0.21, 0.098), (0.3, 0.078), (0.5, 0.026), (0.72, 0.0), (1.0, 0.0)])
    mid = w.turn + 36  # the middle of a spoke's channel
    window = w.area([(0.305, 0.05), (0.655, 0.315), (0.932, 0.222), (0.948, 0.11), (0.953, 0.0), (0.948, -0.11), (0.932, -0.222), (0.655, -0.315), (0.305, -0.05)], round=0.012)

    def frame(a, b, c, d):
        """the outline round a window: a half width at the nut, b / c the corner, d half width at the rim"""
        p = [(0.17, a - 0.016), (0.215, a), (b, c), (0.95, d), (1.0, d - 0.004)]
        return w.area(p + [(u, -s) for u, s in p[::-1]], round=0.016)

    nut = w.hole(0.212, 0, 0.064)
    boss = w.hole(0.212, 0, 0.081)
    rim = ring(0.957, 1.0)
    crown = (frame(0.066, 0.632, 0.362, 0.256) | boss | ring(0.963, 1.0) | window)  # (no window or nut holes in it: an edge on the same line as the body's makes 8,000 triangles)
    body = (frame(0.100, 0.624, 0.402, 0.282) | w.hole(0.212, 0, 0.092) | rim).cut(window, 0.0) - nut
    w.layer(body, top=crown, flank=0.055, curve=1.0, edge=0.007, wall=lambda r: 0.17 - 0.08 * r, draft=0.12)
    w.machined((window.grow(0.0095) - window) & disc(0.97))
    # the five-pointed star round the cap, its points lie in the channels
    star = disc(0.128).join(w.area([(0.09, 0.052), (0.30, 0.02), (0.30, -0.02), (0.09, -0.052)], round=0.012, turn=mid), 0.03)
    w.layer(star, bowl=[(0.12, 0.215), (0.3, 0.165)], edge=0.01, wall=0.05, draft=0.2)
    # the channel's floor with its slot, and the nuts' floor
    slot = w.slot(0.36, 0.655, 0.05, 0.062, turn=mid)
    floor = w.area([(0.09, 0.085), (0.60, 0.085), (0.715, 0.06), (0.715, -0.06), (0.60, -0.085), (0.09, -0.085)], round=0.03, turn=mid)
    w.layer((floor | disc(0.29)).cut(slot, 0.004) - window.grow(0.004), bowl=[(0.12, 0.245), (0.3, 0.2), (0.7, 0.115)], edge=0.012, wall=0.07, draft=0.15)
    w.bolts(r=0.212, n=5, turn=w.turn, level=0.125, size=0.034, style="round")
    w.cap(r=0.108, height=0.004, dome=0.008)
