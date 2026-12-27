"""ExitSign (27 Dec 2026): the emergency-exit lamp over the middle stair. Three blind judges saw the hall without any hint and went the right
way, but only 35-40 of 100 sure: the stair and the lit canteen door pulled equally. Origin = middle of the lamp, seen from -Z, both sides
the same; hangs on two tubes of ROD studs. The green face is a SurfaceGui (picture art/exit_sign.png, made by exit_sign.py)."""
from base import *
import base
from build_yard import Sun, TEAL
GROUP = 'PrisonSign'
W, H, T, ROD = 3.6, 1.75, .42, 1.9
DK, FR, FRL, ST = (38, 58, 58), (46, 92, 88), (70, 128, 120), (150, 156, 156)
LOOKS = dict(ExitSign=(.45, .2))


def build():
    m = ME('ExitSign', 'lamp'); m.box((-W + .3, -H + .3, -T + .16), (W - .3, H - .3, T - .16), DK)
    c = .1                                                                   # the case: a frame with its edges taken off, both sides
    for s in (-1, 1):
        y0, y1 = (H - .34, H) if s > 0 else (-H, -H + .34); prof = [(y0, -T), (y1 - c, -T), (y1, -T + c), (y1, T - c), (y1 - c, T), (y0, T)] if s > 0 else [(y1, -T), (y1, T), (y0 + c, T), (y0, T - c), (y0, -T + c), (y0 + c, -T)]
        m.prism(prof, 0, -W + .34, W - .34, FR, '', [FR, FRL, FR, FRL, FR, FR] if s > 0 else [FR, FR, FRL, FR, FRL, FR])
        x0, x1 = (W - .34, W) if s > 0 else (-W, -W + .34); pr = [(x0, -T), (x1 - c, -T), (x1, -T + c), (x1, T - c), (x1 - c, T), (x0, T)] if s > 0 else [(x1, -T), (x1, T), (x0 + c, T), (x0, T - c), (x0, -T + c), (x0 + c, -T)]
        m.prism(pr, 1, -H, H, FR, '-+', [FR, FRL, FR, FRL, FR, FR] if s > 0 else [FR, FR, FRL, FR, FRL, FR])
        x = s * 2.3; m.cyl((x, H - .02, 0), (x, H + ROD, 0), .1, 8, ST)
        m.lathe((x, H, 0), [(.26, 0), (.26, .1), (.1, .2)], 10, [ST, mul(ST, 1.08)]); m.lathe((x, H + ROD, 0), [(.42, 0), (.42, .12), (.1, .2)], 12, [ST, mul(ST, 1.08)], axis=(0, -1, 0))
        for sx in (-1, 1):
            for z in (-1, 1): m.lathe((sx * (W - .17), s * (H - .17), z * T), [(.09, 0), (.07, .05), (0, .06)], 7, [ST, ST], axis=(0, 0, z))
    m.cyl((.5, H - .02, 0), (.5, H + ROD, 0), .055, 6, (60, 66, 68)); m.lathe((.5, H, 0), [(.16, 0), (.16, .16), (.05, .2)], 8, [(60, 66, 68)] * 2)
    mark('Face', (0, 0, -T)); mark('Top', (0, H + ROD, 0))


LIGHTS = Sun() if callable(Sun) else ()
VIEWS = [('front', (0, .6, -11), (0, .6, 0), 50, None, (), (900, 700)), ('threequarter', (6, 3, -8), (0, .4, 0), 50, None, (), (900, 700)), ('back', (-6, -3, 8), (0, .4, 0), 50, None, (), (900, 700))]
