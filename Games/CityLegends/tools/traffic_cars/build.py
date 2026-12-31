"""Traffic taxi, van, pickup and bus for Myanmar City (2026-12-24): our own shapes from real measurements and photos.
Replaces the white boxes of tools/yangon_traffic_cars.py with the same names, axes, pivots and units, so the swap needs
no code: Traffic_<kind>_<id> = Body (paint, corner colours only, tinted per livery) + Detail (glass, lamps, trim; the
shared atlas x corner colours) + FL / FR / RL / RR (wheels, pivot at the hub). Front is -Z, right +X, metres, wheels'
bottom at y 0, the model's origin at half length.

    python tools/traffic_cars/build.py            everything: atlas, meshes, checks, renders, contact sheet
    python tools/traffic_cars/build.py mesh check any of: atlas mesh check render sheet

How a body is made: one skin S(s, v). v goes up the car, s goes round it (front centre, front corner, side, rear corner,
rear centre). `rows` give the half width, the front and the rear outline at each height, read from photos. Windows,
lamps, bumpers, shut lines and arches are polygons cut INTO that skin (constrained Delaunay), never laid on top, so
nothing can flicker; a region can sink or stand proud and gets its edge walls. Normals come from S itself, so the paint
shades smoothly whatever the triangles are.

Outputs: imports/sync/traffic_cars/traffic_cars.glb (all four), Traffic_<name>.glb (one each), traffic_atlas.png;
build/traffic_cars/ (renders, contact sheet, report.json). Note: vault City Legends/2026-12-24 Traffic - realistic taxi,
van, pickup, bus.md
"""
import json
import math
import os
import struct
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "imports", "sync", "traffic_cars")
WORK = os.path.join(ROOT, "build", "traffic_cars")
OLD_GLB = os.path.join(ROOT, "imports", "sync", "yangon_traffic_cars_v2.glb")
BLENDER = "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe"
ATLAS = os.path.join(OUT, "traffic_atlas.png")
ATLAS_JSON = os.path.join(WORK, "atlas.json")
# (24 Dec 2026) IN THE GAME: traffic_atlas.png halved to 512 = image 133757648423751, set on every part's TextureID. The 1024 image
# that came in with the .glb (83133119412406) loaded as an ImageLabel but never on a mesh: vans and taxis drove as grey clay.
# After a new import look at one car close up in a Play.
ATLAS_PX = 1024
STUDS = {"A_probox": 12.7, "C_hiace": 14.5, "H_carry": 10.2, "D_ybs": 33.0}  # TrafficMix len
BUDGET = {"A_probox": 6000, "C_hiace": 6000, "H_carry": 6000, "D_ybs": 9000}


# ================================================================ atlas (PIL)
def make_atlas():
    from PIL import Image, ImageDraw, ImageFilter, ImageChops
    import numpy as np

    SS = 4
    tiles = {}

    def new(w, h, col=(0, 0, 0)):
        return Image.new("RGB", (w * SS, h * SS), col)

    def grad(w, h, stops):
        """vertical gradient: stops = [(0..1 from the top, colour)]"""
        ys = np.linspace(0, 1, h * SS)
        a = np.zeros((h * SS, w * SS, 3), np.float32)
        for c in range(3):
            a[..., c] = np.interp(ys, [s[0] for s in stops], [s[1][c] for s in stops])[:, None]
        return Image.fromarray(a.clip(0, 255).astype("uint8"))

    def soft(im, draw, blur, col, alpha):
        """a blurred shape over the picture"""
        m = Image.new("L", im.size, 0)
        draw(ImageDraw.Draw(m))
        m = m.filter(ImageFilter.GaussianBlur(blur * SS)).point(lambda v: int(v * alpha))
        im.paste(Image.new("RGB", im.size, col), (0, 0), m)

    def rr(d, box, r, **k):
        d.rounded_rectangle([v * SS for v in box], r * SS, **k)

    def ell(d, cx, cy, rx, ry, **k):
        d.ellipse([(cx - rx) * SS, (cy - ry) * SS, (cx + rx) * SS, (cy + ry) * SS], **k)

    def line(d, pts, w, col):
        d.line([(x * SS, y * SS) for x, y in pts], fill=col, width=max(1, int(w * SS)), joint="curve")

    # ---- glass: dark, a paler sky at the top, seats only just visible, a soft slanted reflection
    def glass(w, h, seats=(), frit=0.0, top=(74, 90, 98), streak=0.35, bars=(), band=None, dash=False, half=False, people=()):
        streak *= 0.3  # (31 Dec 2026: the sky itself shines on the glass now, see shine_maps)
        im = grad(w, h, [(0, top), (0.35, (40, 49, 54)), (0.75, (25, 30, 33)), (1, (19, 22, 24))])
        for (cx, sw, sh) in seats:  # seat back + head rest, from the bottom edge
            def seat(d, cx=cx, sw=sw, sh=sh):
                rr(d, (cx - sw / 2, h - sh, cx + sw / 2, h + 20), sw * 0.18, fill=255)
                rr(d, (cx - sw * 0.27, h - sh - sw * 0.34, cx + sw * 0.27, h - sh - sw * 0.05), sw * 0.09, fill=255)
            soft(im, seat, 0.8, (58, 60, 62), 0.85)
            soft(im, lambda d, cx=cx, sw=sw, sh=sh: rr(d, (cx - sw / 2, h - sh * 0.55, cx + sw / 2, h + 20), 2, fill=255), 5, (16, 17, 18), 0.6)
        for i in people:  # (31 Dec 2026, judge: "black windows without a driver") who sits on seat i: hair, face, shirt, dim as behind glass
            cx, sw, sh = seats[i]
            face, shirt = (((104, 80, 65), (128, 130, 130)), ((96, 73, 59), (62, 74, 94)), ((108, 84, 68), (146, 144, 136)))[(i + int(w)) % 3]
            hy, hw, hh = h - sh - sw * 0.10, sw * 0.27, sw * 0.33
            soft(im, lambda d: rr(d, (cx - sw * 0.56, hy + hh * 0.9, cx + sw * 0.56, h + 30), sw * 0.2, fill=255), 0.9, shirt, 0.62)
            soft(im, lambda d: rr(d, (cx - hw, hy - hh, cx + hw, hy + hh), hw * 0.45, fill=255), 0.7, face, 0.95)
            soft(im, lambda d: rr(d, (cx - hw * 1.1, hy - hh * 1.2, cx + hw * 1.1, hy - hh * 0.3), hw * 0.4, fill=255), 0.7, (13, 13, 14), 0.95)
            soft(im, lambda d: d.rectangle([0, h * 0.72 * SS, w * SS, h * SS], fill=255), 9, (12, 13, 14), 0.5)
        for (kind, p, t) in bars:  # hand rails: v(ertical) at x, h(orizontal) at y
            soft(im, lambda d, kind=kind, p=p, t=t: d.rectangle([p * SS, 0, (p + t) * SS, h * SS] if kind == "v" else [0, p * SS, w * SS, (p + t) * SS], fill=255), 0.35, (128, 122, 84), 0.7)
        if dash:
            soft(im, lambda d: d.rectangle([0, h * 0.84 * SS, w * SS, h * SS], fill=255), 1.5, (12, 12, 13), 0.9)
        if streak:
            k = h * 0.55
            for x0, ww in ((w * 0.18, w * 0.16), (w * 0.42, w * 0.05)):
                soft(im, lambda d, x0=x0, ww=ww: d.polygon([(x0 * SS + k * SS, 0), ((x0 + ww) * SS + k * SS, 0), ((x0 + ww) * SS - k * SS * 0.2, h * SS), (x0 * SS - k * SS * 0.2, h * SS)], fill=255), 2.5, (150, 168, 176), streak * 0.5)
        if band:  # the tinted sun strip at the top of a windscreen
            soft(im, lambda d: d.rectangle([0, 0, w * SS, h * band * SS], fill=255), 1.2, (30, 62, 66), 0.75)
        if frit:
            m = Image.new("L", im.size, 255)
            x0 = -20 if half else frit
            ImageDraw.Draw(m).rounded_rectangle([x0 * SS, frit * SS, (w - frit) * SS, (h - frit) * SS], frit * 1.6 * SS, fill=0)
            im.paste(Image.new("RGB", im.size, (13, 13, 14)), (0, 0), m)
        return im

    # (half windscreens: the car's middle is the tile's left edge)
    tiles["ws_probox"] = (224, 150, glass(224, 150, seats=[(118, 62, 66)], frit=5, band=0.13, dash=True, half=True, people=[0]))
    tiles["ws_hiace"] = (224, 176, glass(224, 176, seats=[(122, 60, 74)], frit=5, band=0.11, dash=True, half=True, people=[0]))
    tiles["ws_carry"] = (150, 150, glass(150, 150, seats=[(80, 58, 70)], frit=5, dash=True, half=True, people=[0]))
    tiles["glass_front"] = (184, 96, glass(184, 96, seats=[(136, 40, 44)], frit=3, people=[0]))
    tiles["glass_rear"] = (150, 96, glass(150, 96, seats=[(106, 44, 40)], frit=3, streak=0.25))
    tiles["glass_quarter"] = (112, 88, glass(112, 88, seats=[], frit=4, streak=0.3))
    tiles["glass_tail"] = (150, 100, glass(150, 100, seats=[(70, 44, 34)], frit=6, half=True, streak=0.45))

    def van_band(w, h):
        im = glass(w, h, seats=[(70, 40, 42), (170, 40, 42), (268, 40, 42), (366, 40, 42)], frit=3, streak=0.0, people=[0, 1, 3])
        for x0 in (60, 300):
            soft(im, lambda d, x0=x0: d.polygon([((x0 + 60) * SS, 0), ((x0 + 110) * SS, 0), ((x0 + 40) * SS, h * SS), ((x0 - 10) * SS, h * SS)], fill=255), 4, (150, 168, 176), 0.2)
        d = ImageDraw.Draw(im)
        for x in (w * 0.47,):
            d.rectangle([x * SS, 0, (x + 5) * SS, h * SS], fill=(11, 11, 12))
        for x in (w * 0.2, w * 0.72):
            d.rectangle([x * SS, 0, (x + 1.5) * SS, h * SS], fill=(12, 12, 13))
        return im
    tiles["glass_van"] = (432, 92, van_band(432, 92))

    # ---- bus
    def bus_ws(w, h):
        im = glass(w, h, seats=[(150, 52, 84)], bars=[("v", 60, 2.5)], frit=6, dash=True, half=True, streak=0.3, top=(62, 75, 82), people=[0])
        ImageDraw.Draw(im).rectangle([0, 0, 3 * SS, h * SS], fill=(13, 13, 14))
        return im
    tiles["ws_bus"] = (224, 200, bus_ws(224, 200))

    def bus_bay(w, h):
        im = glass(w, h, seats=[(34, 34, 48), (84, 34, 48), (134, 34, 48), (176, 30, 48)], bars=[("h", h * 0.30, 2.2), ("v", 60, 1.8), ("v", 152, 1.8)], frit=3, streak=0.0, top=(66, 80, 88), people=[0, 2, 3])
        for x0 in (30, 120):
            soft(im, lambda d, x0=x0: d.polygon([((x0 + 34) * SS, 0), ((x0 + 58) * SS, 0), ((x0 + 14) * SS, h * SS), ((x0 - 10) * SS, h * SS)], fill=255), 3, (150, 168, 176), 0.18)
        d = ImageDraw.Draw(im)
        d.rectangle([0, h * 0.27 * SS, w * SS, (h * 0.27 + 3.5) * SS], fill=(14, 14, 15))  # the upper sliding pane
        d.rectangle([w * 0.49 * SS, h * 0.27 * SS, (w * 0.49 + 4) * SS, h * SS], fill=(14, 14, 15))
        d.line([(w * 0.51 * SS, h * 0.31 * SS), (w * 0.51 * SS, h * 0.97 * SS)], fill=(92, 96, 98), width=SS)
        return im
    tiles["bus_bay"] = (196, 136, bus_bay(196, 136))
    tiles["bus_driver"] = (128, 136, glass(128, 136, seats=[(84, 44, 62)], frit=4, streak=0.3, people=[0]))

    def door_leaf(w, h):
        im = new(w, h, (30, 31, 33))
        for y0, y1 in ((0.035, 0.60), (0.635, 0.955)):
            hh = int(h * (y1 - y0))
            im.paste(glass(w - 18, hh, frit=2, streak=0.25, top=(66, 78, 84)), (9 * SS, int(h * y0 * SS)))
        d = ImageDraw.Draw(im)
        line(d, [(w - 15, h * 0.36), (w - 15, h * 0.72)], 3, (176, 150, 40))
        for x in (0, w - 1.5):
            d.rectangle([x * SS, 0, (x + 1.5) * SS, h * SS], fill=(9, 9, 10))
        d.rectangle([4 * SS, 0, 6 * SS, h * SS], fill=(70, 72, 75))
        return im
    tiles["bus_door"] = (72, 236, door_leaf(72, 236))

    def board(w, h):
        im = grad(w, h, [(0, (196, 198, 196)), (0.2, (226, 227, 223)), (1, (212, 213, 208))])
        soft(im, lambda d: d.rectangle([0, 0, w * SS, 5 * SS], fill=255), 3, (90, 92, 92), 0.8)
        return im
    tiles["board"] = (200, 58, board(200, 58))

    # ---- lamps. A lamp reads by its dark housing, bright bowl and lens edge
    def bowl(im, cx, cy, rx, ry, core=(250, 250, 246)):
        d = ImageDraw.Draw(im)
        ell(d, cx, cy, rx, ry, fill=(66, 70, 74))
        ell(d, cx, cy, rx * 0.93, ry * 0.93, fill=(158, 164, 169))
        soft(im, lambda q: ell(q, cx, cy - ry * 0.32, rx * 0.72, ry * 0.42, fill=255), rx * 0.1, (238, 242, 244), 0.95)
        soft(im, lambda q: ell(q, cx, cy + ry * 0.45, rx * 0.62, ry * 0.32, fill=255), rx * 0.1, (92, 98, 103), 0.7)
        ell(d, cx, cy, rx * 0.27, ry * 0.27, fill=(104, 109, 113))
        ell(d, cx, cy, rx * 0.19, ry * 0.19, fill=core)

    def head(w, h, bowls, amber=None, body=(150, 156, 160)):
        im = grad(w, h, [(0, tuple(int(c * 1.22) for c in body)), (0.5, body), (1, tuple(int(c * 0.72) for c in body))])
        for (cx, cy, rx, ry) in bowls:
            bowl(im, cx, cy, rx, ry)
        d = ImageDraw.Draw(im)
        if amber:
            x0, y0, x1, y1, col = amber
            sub = Image.new("RGB", (int((x1 - x0) * SS), int((y1 - y0) * SS)), col)
            sd = ImageDraw.Draw(sub)
            for i in range(0, sub.width, 4 * SS):  # lens flutes
                sd.rectangle([i, 0, i + SS, sub.height], fill=tuple(int(c * 0.86) for c in col))
            im.paste(sub, (int(x0 * SS), int(y0 * SS)))
            soft(im, lambda q: q.rectangle([x0 * SS, y0 * SS, x1 * SS, (y0 + (y1 - y0) * 0.3) * SS], fill=255), 2, (255, 255, 255), 0.3)
            line(d, [(x0, y0), (x0, y1)], 1.6, (60, 63, 66))
        soft(im, lambda q: q.polygon([(w * 0.1 * SS, 0), (w * 0.34 * SS, 0), (w * 0.2 * SS, h * SS), (0, h * SS)], fill=255), 2, (255, 255, 255), 0.16)
        m = Image.new("L", im.size, 255)
        ImageDraw.Draw(m).rounded_rectangle([2.5 * SS, 2.5 * SS, (w - 2.5) * SS, (h - 2.5) * SS], 5 * SS, fill=0)
        im.paste(Image.new("RGB", im.size, (22, 23, 24)), (0, 0), m)
        return im
    tiles["head_probox"] = (208, 84, head(208, 84, [(44, 43, 38, 34), (112, 43, 28, 32)], amber=(146, 5, 203, 79, (196, 200, 200))))
    tiles["head_hiace"] = (176, 104, head(176, 104, [(36, 54, 29, 36), (92, 54, 27, 40)], amber=(122, 5, 171, 99, (205, 204, 198))))
    tiles["head_carry"] = (128, 136, head(128, 136, [(46, 88, 38, 40)], amber=(5, 5, 123, 40, (202, 204, 202)), body=(138, 144, 149)))
    tiles["head_bus"] = (208, 84, head(208, 84, [(40, 43, 30, 31), (102, 43, 30, 31)], amber=(140, 6, 203, 78, (214, 130, 40)), body=(56, 58, 60)))

    def tail(w, h, cells):
        """cells = (y0, y1, colour) fractions from the top"""
        im = new(w, h, (120, 12, 14))
        for y0, y1, col in cells:
            hh = max(2, int(h * (y1 - y0)))
            sub = grad(w, hh, [(0, tuple(min(255, int(c * 1.25) + 12) for c in col)), (0.45, col), (1, tuple(int(c * 0.68) for c in col))])
            sd = ImageDraw.Draw(sub)
            for i in range(0, sub.height, 5 * SS):
                sd.rectangle([0, i, sub.width, i + SS * 0.8], fill=tuple(int(c * 0.82) for c in col))
            im.paste(sub, (0, int(h * y0 * SS)))
            ImageDraw.Draw(im).rectangle([0, (h * y1 - 1) * SS, w * SS, (h * y1 + 1) * SS], fill=(52, 8, 9))
        soft(im, lambda q: q.rectangle([w * 0.18 * SS, 0, w * 0.32 * SS, h * SS], fill=255), 2.5, (255, 255, 255), 0.2)
        m = Image.new("L", im.size, 255)
        ImageDraw.Draw(m).rounded_rectangle([2 * SS, 2 * SS, (w - 2) * SS, (h - 2) * SS], 5 * SS, fill=0)
        im.paste(Image.new("RGB", im.size, (34, 9, 10)), (0, 0), m)
        return im
    R, W_, A_ = (178, 20, 22), (206, 204, 200), (214, 112, 28)
    tiles["tail_probox"] = (72, 176, tail(72, 176, [(0, 0.40, R), (0.40, 0.69, W_), (0.69, 1, R)]))
    tiles["tail_hiace"] = (72, 176, tail(72, 176, [(0, 0.46, R), (0.46, 0.66, (188, 60, 40)), (0.66, 0.86, W_), (0.86, 1, R)]))
    tiles["tail_carry"] = (84, 52, tail(52, 84, [(0, 0.5, R), (0.5, 0.76, A_), (0.76, 1, W_)]).rotate(90, expand=True))
    tiles["tail_bus"] = (72, 144, tail(72, 144, [(0, 0.36, R), (0.36, 0.68, A_), (0.68, 1, W_)]))
    tiles["fog"] = (48, 48, head(48, 48, [(24, 24, 19, 19)], body=(30, 31, 33)))

    # ---- grilles, louvres
    def grille(w, h, n, col=(58, 60, 62), gap=(10, 10, 11), vert=0, chrome=None):
        im = new(w, h, gap)
        d = ImageDraw.Draw(im)
        p = h / n
        for i in range(n):
            y = i * p + p * 0.3
            d.rectangle([0, y * SS, w * SS, (y + p * 0.45) * SS], fill=col)
            d.rectangle([0, y * SS, w * SS, (y + p * 0.13) * SS], fill=tuple(int(c * 1.7) for c in col))
        for i in range(vert):
            x = (i + 0.5) * w / vert
            d.rectangle([x * SS, 0, (x + 1.6) * SS, h * SS], fill=tuple(int(c * 0.8) for c in col))
        for y0, y1 in chrome or ():
            sub = grad(w, max(1, int(h * (y1 - y0))), [(0, (232, 234, 236)), (0.45, (170, 174, 178)), (0.6, (84, 88, 92)), (1, (150, 153, 156))])
            im.paste(sub, (0, int(h * y0 * SS)))
        return im
    tiles["grille_probox"] = (152, 60, grille(152, 60, 6, col=(34, 35, 37), vert=14))
    tiles["grille_hiace"] = (160, 56, grille(160, 56, 4, col=(30, 31, 33), chrome=((0.02, 0.2), (0.44, 0.62))))
    tiles["mesh"] = (128, 40, grille(128, 40, 5, col=(26, 27, 28), vert=16))
    tiles["grid_carry"] = (128, 56, grille(128, 56, 2, col=(196, 198, 198), gap=(12, 12, 13), vert=5))
    tiles["louvre"] = (96, 64, grille(96, 64, 8, col=(74, 76, 78), gap=(16, 16, 17)))
    tiles["ac_side"] = (128, 28, grille(128, 28, 3, col=(150, 151, 148), gap=(34, 34, 35), vert=6))

    # ---- number plate with nothing on it (the game writes the rear one)
    def plate(w, h):
        im = new(w, h, (24, 24, 26))
        rr(ImageDraw.Draw(im), (-20, 3, w - 3, h - 3), 4, outline=(196, 197, 196), width=int(1.6 * SS))
        return im
    tiles["plate"] = (48, 44, plate(48, 44))

    # ---- canvas and the load bed
    def tarp(w, h):
        im = grad(w, h, [(0, (58, 70, 62)), (0.5, (72, 86, 76)), (1, (58, 70, 62))])
        rng = np.random.default_rng(7)
        n = Image.fromarray((rng.random((h // 6, w // 6)) * 255).astype("uint8")).resize(im.size, 3).filter(ImageFilter.GaussianBlur(3 * SS))
        im = ImageChops.multiply(im, Image.merge("RGB", [n.point(lambda v: 222 + int((v - 128) * 0.45))] * 3))
        for x in (w * 0.02, w * 0.33, w * 0.66, w * 0.97):  # over the hoops
            soft(im, lambda d, x=x: d.rectangle([(x - 2) * SS, 0, (x + 2) * SS, h * SS], fill=255), 2.5, (118, 132, 120), 0.6)
            soft(im, lambda d, x=x: d.rectangle([(x + 5) * SS, 0, (x + 9) * SS, h * SS], fill=255), 3, (30, 38, 33), 0.55)
        return im
    tiles["tarp"] = (208, 120, tarp(208, 120))

    def bedfloor(w, h):
        im = new(w, h, (150, 152, 152))
        d = ImageDraw.Draw(im)
        for i in range(8):
            y = i * h / 8
            d.rectangle([0, y * SS, w * SS, (y + 2) * SS], fill=(92, 94, 95))
            d.rectangle([0, (y + 2) * SS, w * SS, (y + 3.2) * SS], fill=(184, 186, 186))
        soft(im, lambda q: q.rectangle([w * 0.2 * SS, h * 0.2 * SS, w * 0.85 * SS, h * 0.8 * SS], fill=255), 12, (104, 98, 88), 0.45)
        return im
    tiles["bed"] = (96, 72, bedfloor(96, 72))

    # ---- wheels, seen square on: no light from one side (they spin)
    def wheel(kind, s=172):
        im = new(s, s, (17, 17, 18))
        d = ImageDraw.Draw(im)
        c, R0 = s / 2, s / 2

        def ring(r, col):
            ell(d, c, c, r * R0, r * R0, fill=col)
        ring(1.0, (24, 24, 25))
        ring(0.93, (33, 33, 34))
        ring(0.86, (27, 27, 28))
        rim = {"probox": 0.645, "carry": 0.63, "hiace": 0.60, "bus": 0.575}[kind]
        ring(rim + 0.035, (13, 13, 14))
        if kind in ("probox", "carry"):
            ring(rim, (196, 199, 202))
            ring(rim - 0.03, (112, 115, 118))
            ring(rim - 0.075, (170, 173, 176))
            ring(rim - 0.10, (150, 153, 156))
            for i in range(16):
                t = 2 * math.pi * i / 16
                ell(d, c + math.cos(t) * R0 * 0.445, c + math.sin(t) * R0 * 0.445, R0 * 0.048, R0 * 0.048, fill=(20, 20, 21))
            ring(0.345, (118, 121, 124))
            ring(0.325, (178, 181, 184))
            for i in range(4):
                t = 2 * math.pi * (i + 0.5) / 4
                ell(d, c + math.cos(t) * R0 * 0.235, c + math.sin(t) * R0 * 0.235, R0 * 0.036, R0 * 0.036, fill=(70, 72, 74))
            ring(0.155, (60, 62, 64))
            ring(0.135, (26, 26, 27))
        elif kind == "hiace":
            ring(rim, (190, 193, 196))
            ring(rim - 0.025, (120, 123, 126))
            ring(rim - 0.05, (182, 185, 188))
            for i in range(6):  # six wide spokes: the gaps are dark wedges
                t = 2 * math.pi * i / 6
                pts = []
                for (r_, dt) in ((0.27, 0.13), (0.50, 0.24), (0.525, 0.0), (0.50, -0.24), (0.27, -0.13)):
                    pts.append(((c + math.cos(t + dt) * R0 * r_) * SS, (c + math.sin(t + dt) * R0 * r_) * SS))
                d.polygon(pts, fill=(38, 39, 41))
            ring(0.19, (130, 133, 136))
            ring(0.165, (188, 191, 194))
        else:
            ring(rim, (122, 118, 110))
            ring(rim - 0.03, (66, 64, 60))
            ring(rim - 0.07, (116, 113, 106))
            for i in range(10):
                t = 2 * math.pi * i / 10
                ell(d, c + math.cos(t) * R0 * 0.405, c + math.sin(t) * R0 * 0.405, R0 * 0.05, R0 * 0.05, fill=(20, 20, 20))
            ring(0.31, (74, 72, 68))
            ring(0.29, (106, 103, 97))
            for i in range(10):
                t = 2 * math.pi * (i + 0.5) / 10
                ell(d, c + math.cos(t) * R0 * 0.245, c + math.sin(t) * R0 * 0.245, R0 * 0.024, R0 * 0.024, fill=(56, 54, 51))
            ring(0.17, (58, 56, 53))
            ring(0.145, (88, 85, 80))
        return im
    for k in ("probox", "hiace", "carry", "bus"):
        tiles["wheel_" + k] = (172, 172, wheel(k))

    def tread(w, h):
        im = new(w, h, (26, 26, 27))
        d = ImageDraw.Draw(im)
        for x in (0.2, 0.4, 0.6, 0.8):
            d.rectangle([(x * w - 1) * SS, 0, (x * w + 1) * SS, h * SS], fill=(12, 12, 13))
        for i in range(6):
            d.rectangle([0, i * h / 6 * SS, w * SS, (i * h / 6 + 1) * SS], fill=(17, 17, 18))
        return im
    tiles["tread"] = (32, 48, tread(32, 48))

    # ---- plain colours
    for name, col in {"rubber": (17, 17, 18), "trim": (38, 39, 41), "chassis": (15, 15, 16), "handle": (28, 29, 30), "housing": (30, 31, 33),
                      "steel": (128, 130, 132), "cream": (214, 212, 203), "greybump": (74, 76, 79), "chrome": (190, 194, 198), "amber": (222, 128, 30),
                      "sign": (240, 176, 22), "signbase": (200, 200, 196), "post": (74, 84, 78), "tarpdark": (34, 41, 37), "red": R}.items():
        tiles[name] = (12, 12, new(12, 12, col))

    # pack: shelves, tallest first, 3 px of each tile's own edge round it (mip levels bleed)
    PAD = 3
    sheet = np.zeros((ATLAS_PX, ATLAS_PX, 3), "uint8")
    sheet[:] = (24, 24, 25)
    rects, x, y, sh = {}, 0, 0, 0
    for name, (w, h, im) in sorted(tiles.items(), key=lambda t: (-t[1][1], -t[1][0])):
        if x + w + 2 * PAD > ATLAS_PX:
            x, y, sh = 0, y + sh, 0
        assert y + h + 2 * PAD <= ATLAS_PX, "atlas full at " + name
        a = np.asarray(im.resize((w, h), Image.LANCZOS))
        sheet[y:y + h + 2 * PAD, x:x + w + 2 * PAD] = np.pad(a, ((PAD, PAD), (PAD, PAD), (0, 0)), mode="edge")
        rects[name] = ((x + PAD) / ATLAS_PX, (y + PAD) / ATLAS_PX, (x + PAD + w) / ATLAS_PX, (y + PAD + h) / ATLAS_PX)
        x += w + 2 * PAD
        sh = max(sh, h + 2 * PAD)
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(WORK, exist_ok=True)
    Image.fromarray(sheet).save(ATLAS, optimize=True)
    json.dump(rects, open(ATLAS_JSON, "w"))
    print("atlas", len(tiles), "tiles, rows used", y + sh, "of", ATLAS_PX, os.path.getsize(ATLAS) // 1024, "KB")

# (31 Dec 2026) how each piece of the atlas shines: before, glass, chrome and rubber all shone like the same dull plastic
def shine_maps():
    """-> traffic_rough.png, traffic_metal.png (512, same places as the atlas)"""
    from PIL import Image
    import numpy as np
    rects = json.load(open(ATLAS_JSON))
    W = ATLAS_PX
    col = np.asarray(Image.open(ATLAS).convert("L")).astype("float32")
    rough, metal = np.full((W, W), 0.6, "float32"), np.zeros((W, W), "float32")
    LOOK = {"glass": (0.05, 0.0), "ws": (0.04, 0.0), "bus_bay": (0.06, 0.0), "bus_driver": (0.05, 0.0), "bus_door": (0.12, 0.0), "head": (0.05, 0.0),
            "fog": (0.05, 0.0), "tail": (0.09, 0.0), "tread": (0.92, 0.0), "rubber": (0.9, 0.0), "chassis": (0.9, 0.0), "tarp": (0.95, 0.0), "chrome": (0.14, 0.9),
            "grille_hiace": (0.3, 0.0), "trim": (0.55, 0.0), "handle": (0.45, 0.0), "plate": (0.4, 0.0), "steel": (0.45, 0.5), "amber": (0.12, 0.0)}
    yy, xx = np.mgrid[0:W, 0:W]
    for name, r in rects.items():
        x0, y0, x1, y1 = [int(round(v * W)) for v in r]
        box = (slice(max(0, y0 - 3), y1 + 3), slice(max(0, x0 - 3), x1 + 3))
        keys = [k for k in LOOK if name.startswith(k)]
        a, m = LOOK[max(keys, key=len)] if keys else (0.6, 0.0)
        rough[box], metal[box] = a, m
        if name.startswith("wheel_"):  # rubber outside, painted steel or alloy inside; the holes stay dull
            rim = {"wheel_probox": 0.645, "wheel_carry": 0.63, "wheel_hiace": 0.60, "wheel_bus": 0.575}[name]
            q = np.hypot(xx[box] - (x0 + x1) / 2, yy[box] - (y0 + y1) / 2) / ((x1 - x0) / 2)
            on = (q < rim) & (col[box] > 80)
            rough[box] = np.where(on, 0.5 if name == "wheel_bus" else 0.32, 0.88)
            metal[box] = np.where(on, 0.15 if name == "wheel_bus" else 0.55, 0.0)
        if name == "grille_hiace":
            on = col[box] > 80
            rough[box], metal[box] = np.where(on, 0.16, 0.5), np.where(on, 0.8, 0.0)
        if name.startswith(("glass", "ws", "bus_bay", "bus_driver")):  # road film at the lower edge of the glass
            v = np.clip((yy[box] - y0) / (y1 - y0), 0, 1)
            rough[box] = a + 0.16 * np.clip((v - 0.7) / 0.3, 0, 1) ** 2
    for name, m in (("traffic_rough", rough), ("traffic_metal", metal)):
        Image.fromarray((m * 255).astype("uint8")).resize((512, 512), Image.LANCZOS).convert("RGB").save(os.path.join(OUT, name + ".png"), optimize=True)
    print("shine maps ok")



# ================================================================ meshes (Blender's Python: CDT and ray casts)
def pchip_slopes(x, y):
    n = len(x)
    if n == 2:
        s = (y[1] - y[0]) / (x[1] - x[0])
        return [s, s]
    h = [x[i + 1] - x[i] for i in range(n - 1)]
    d = [(y[i + 1] - y[i]) / h[i] for i in range(n - 1)]
    m = [0.0] * n
    for i in range(1, n - 1):
        if d[i - 1] * d[i] > 0:
            w1, w2 = 2 * h[i] + h[i - 1], h[i] + 2 * h[i - 1]
            m[i] = (w1 + w2) / (w1 / d[i - 1] + w2 / d[i])

    def end(h0, h1, d0, d1):
        e = ((2 * h0 + h1) * d0 - h0 * d1) / (h0 + h1)
        if e * d0 <= 0:
            return 0.0
        if d0 * d1 <= 0 and abs(e) > 3 * abs(d0):
            return 3 * d0
        return e
    m[0], m[-1] = end(h[0], h[1], d[0], d[1]), end(h[-1], h[-2], d[-1], d[-2])
    return m


class Curve:
    """smooth, never overshooting (PCHIP) through the rows; a crease row lets the slope jump"""

    def __init__(self, x, y, creases):
        self.parts = []
        i0 = 0
        for i in list(creases) + [len(x) - 1]:
            xs, ys = x[i0:i + 1], y[i0:i + 1]
            self.parts.append((xs, ys, pchip_slopes(xs, ys)))
            i0 = i

    def __call__(self, t):
        for xs, ys, m in self.parts:
            if t <= xs[-1]:
                break
        k = 0
        while k < len(xs) - 2 and t > xs[k + 1]:
            k += 1
        h = xs[k + 1] - xs[k]
        q = (t - xs[k]) / h
        q = min(1.0, max(0.0, q))
        q2, q3 = q * q, q * q * q
        return (ys[k] * (2 * q3 - 3 * q2 + 1) + m[k] * h * (q3 - 2 * q2 + q) + ys[k + 1] * (3 * q2 - 2 * q3) + m[k + 1] * h * (q3 - q2))


def smooth(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3 - 2 * t)


def bez(p0, p1, p2, p3, q):
    a, b, c, d = (1 - q) ** 3, 3 * q * (1 - q) ** 2, 3 * q * q * (1 - q), q ** 3
    return (a * p0[0] + b * p1[0] + c * p2[0] + d * p3[0], a * p0[1] + b * p1[1] + c * p2[1] + d * p3[1])


def norm(v):
    L = math.sqrt(sum(x * x for x in v))
    return tuple(x / L for x in v) if L > 1e-12 else (0.0, 1.0, 0.0)


def cross(u, v):
    return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])


def sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def fillet(pts, r, n=3):
    """a polygon with rounded corners; r = one radius or one per corner"""
    if not r:
        return list(pts)
    out = []
    N = len(pts)
    for i in range(N):
        ri = r[i] if isinstance(r, (list, tuple)) else r
        p, a, b = pts[i], pts[i - 1], pts[(i + 1) % N]
        if ri <= 0:
            out.append(p)
            continue
        ua, ub = (a[0] - p[0], a[1] - p[1]), (b[0] - p[0], b[1] - p[1])
        la, lb = math.hypot(*ua), math.hypot(*ub)
        t = min(ri, la * 0.49, lb * 0.49)
        A = (p[0] + ua[0] / la * t, p[1] + ua[1] / la * t)
        B = (p[0] + ub[0] / lb * t, p[1] + ub[1] / lb * t)
        for k in range(n + 1):
            q = k / n
            out.append(((1 - q) ** 2 * A[0] + 2 * q * (1 - q) * p[0] + q * q * B[0], (1 - q) ** 2 * A[1] + 2 * q * (1 - q) * p[1] + q * q * B[1]))
    return out


def inside(p, poly):
    c = False
    j = len(poly) - 1
    for i in range(len(poly)):
        a, b = poly[i], poly[j]
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]:
            c = not c
        j = i
    return c


class Geo:
    """triangles with corner data; `ao` False = leave the corner colours alone"""

    def __init__(self):
        self.P, self.N, self.T, self.C, self.keep = [], [], [], [], []

    def tri(self, P, N, T, C, keep=False):
        if math.sqrt(sum(x * x for x in cross(sub(P[1], P[0]), sub(P[2], P[0])))) < 1e-9:
            return
        for i in range(3):
            self.P.append(tuple(P[i]))
            self.N.append(tuple(N[i]))
            self.T.append(tuple(T[i]))
            self.C.append(tuple(C[i]))
            self.keep.append(keep)

    def count(self):
        return len(self.P) // 3


WHITE3 = (1.0, 1.0, 1.0)
LINE = (0.20, 0.20, 0.20)  # a shut line on the paint (x the livery colour)


class Region:
    """a shape cut into the skin. tile None = paint (Body) in `col`; hole = nothing there (wheel arch)"""

    def __init__(self, poly, tile=None, depth=0.0, col=WHITE3, hole=False, wall=None, side=None, view=None, flat=False):
        self.poly, self.tile, self.depth, self.col, self.hole, self.wall, self.side = poly, tile, depth, col, hole, wall, side
        us, vs = [p[0] for p in poly], [p[1] for p in poly]
        self.bb = self.box = (min(us), min(vs), max(us), max(vs))
        self.view = None
        if view:  # the picture is laid on as seen from the front / side / rear (left = the car's middle, or its front)
            self.view, P = view
            xs = [(-p[0] if self.view == "sd" else p[0]) for p in P]
            self.box = (min(xs), min(p[1] for p in P), max(xs), max(p[1] for p in P))
        self.flat = flat


class Vehicle:
    def __init__(self, name, L, rows, crown=0.03, arch=(0, 0, 1), taper=(0.0, 0.0), creases=(), uv=None):
        """rows: (y, half width, front a - L, rear a, front bow, front corner across, along, rear bow, corner across, along)
        a row may be shorter: the corner numbers of the row under it are kept. arch = (how far the roof drops at the
        ends, the top's place, half length)"""
        self.name, self.L, self.crown, self.arch_, self.taper = name, L, crown, arch, taper
        full, last = [], None
        for r in rows:
            r = list(r)
            if len(r) < 10:
                r += last[len(r):]
            full.append(r)
            last = r
        self.rows = full
        self.y = [r[0] for r in full]
        cr = [self.y.index(c) for c in creases]
        self.crease = [self.y[i] for i in cr]
        self.K = [Curve(self.y, [r[i] for r in full], cr) for i in range(1, 10)]
        self.v0, self.v1 = self.y[0], self.y[-1]
        self.bumps = []  # wheel arch lips: (hub a, hub y, inner radius, outer radius, height)
        self.rects = uv
        self.body, self.detail = Geo(), Geo()
        self.wheels = {}
        self.regs, self.lines = [], []
        self._memo = {}
        # chart widths of the five pieces (near true size, so the triangles come out even)
        mid = self.at(self.y[len(self.y) // 3])
        self.seg = [mid["w"] - mid["cr"], 1.2 * mid["cr"], mid["af"] - mid["ar"], 1.2 * mid["rr"], mid["w"] - mid["rr"]]
        self.cum = [0]
        for q in self.seg:
            self.cum.append(self.cum[-1] + q)

    # ---------------------------------------------------------------- the skin
    def at(self, v):
        o = self._memo.get(v)
        if o:
            return o
        w, f, r, fb, cr, cl, rb, rr, rl = [k(v) for k in self.K]
        f += self.L
        o = self._memo[v] = dict(w=w, f=f, r=r, fb=fb, cr=cr, cl=cl, rb=rb, rr=rr, rl=rl, af=f - fb - cl, ar=r + rb + rl)
        return o

    def side_x(self, o, a):
        t = (a - self.L / 2) / (self.L / 2)
        return o["w"] - (self.taper[0] * t ** 4 if t > 0 else self.taper[1] * t ** 4)

    def flat(self, s, v):
        """(x, y, a) without the arch lips"""
        o = self.at(v)
        s = min(5.0, max(0.0, s))
        if s <= 1:
            x, a = s * (o["w"] - o["cr"]), o["f"] - o["fb"] * s * s
        elif s <= 2 or 3 <= s <= 4:
            front = s <= 2
            q = s - 1 if front else 4 - s
            if front:
                ac, bow, cr, cl, end, sg = o["af"], o["fb"], o["cr"], o["cl"], o["f"] - o["fb"], -1
            else:
                ac, bow, cr, cl, end, sg = o["ar"], o["rb"], o["rr"], o["rl"], o["r"] + o["rb"], 1
            xs = self.side_x(o, ac)
            tx = (self.side_x(o, ac + sg * 1e-3) - xs) / 1e-3
            xi = o["w"] - cr
            t0 = norm((xi, sg * 2 * bow, 0))
            p0, p3 = (xi, end), (xs, ac)
            k0, k1 = 0.552 * (xs - xi) / max(t0[0], 0.3), 0.552 * cl
            x, a = bez(p0, (xi + t0[0] * k0, end + t0[1] * k0), (xs - tx * k1, ac - sg * k1), p3, q)
        elif s < 3:
            a = o["af"] + (o["ar"] - o["af"]) * (s - 2)
            x = self.side_x(o, a)
        else:
            q = 5 - s
            x, a = q * (o["w"] - o["rr"]), o["r"] + o["rb"] * q * q
        d, am, hl = self.arch_
        y = v - d * ((a - am) / hl) ** 2 * smooth((v - self.v1 * 0.62) / (self.v1 * 0.36))
        return x, y, a

    def S(self, s, v):
        """glTF position on the right half"""
        x, y, a = self.flat(s, v)
        for (ha, hy, r0, r1, h) in self.bumps:
            if 1.5 < s < 3.5 and y < hy + r1:
                q = (math.hypot(a - ha, y - hy) - r0) / (r1 - r0)
                x += h * (1 - smooth(q))
        return (x, y, -(a - self.L / 2))

    def Nrm(self, s, v, dv=0):
        """outward normal; dv says on which side of a crease row"""
        h = 2e-4
        v_lo, v_hi = max(self.v0, v - h), min(self.v1, v + h)
        for c in self.crease:
            if abs(v - c) < 1e-6:
                v_lo, v_hi = (c, c + h) if dv > 0 else (c - h, c)
        s0, s1 = s - h, s + h
        p = self.S(max(0, s0), v)
        q = self.S(min(5, s1), v)
        if s0 < 0:
            p = (-q[0], q[1], q[2])
        if s1 > 5:
            q = (-p[0], p[1], p[2])
        return norm(cross(sub(self.S(s, v_hi), self.S(s, v_lo)), sub(q, p)))

    # ---------------------------------------------------------------- places on the skin -> chart (U, V)
    def uv(self, s, v):
        i = min(4, int(s))
        return (self.cum[i] + (s - i) * self.seg[i], v)

    def s_of(self, U):
        for i in range(5):
            if U <= self.cum[i + 1] or i == 4:
                return i + (U - self.cum[i]) / self.seg[i]

    def find(self, y, s0, s1, val, rising, axis):
        """the chart place at height y whose x (axis 0) or a (axis 2) is val, between s0 and s1"""
        def at_s(v):
            lo, hi = s0, s1
            for _ in range(36):
                m = (lo + hi) / 2
                g = self.flat(m, v)[axis]
                if (g < val) == rising:
                    lo = m
                else:
                    hi = m
            return (lo + hi) / 2
        lo, hi = self.v0, self.v1
        for _ in range(30):
            m = (lo + hi) / 2
            if self.flat(at_s(m), m)[1] < y:
                lo = m
            else:
                hi = m
        v = (lo + hi) / 2
        for r in self.y:  # (within 5 mm of a row: on the row, no sliver)
            if abs(r - v) < 0.005:
                v = r
        if axis == 0 and abs(val) < 1e-9:
            return (0.0 if rising else self.cum[5], v)
        return self.uv(at_s(v), v)

    def fr(self, x, y):
        return self.find(y, 0, 2, x, True, 0)

    def sd(self, a, y):
        return self.find(y, 1, 4, a, False, 2)

    def re(self, x, y):
        return self.find(y, 3, 5, x, False, 0)

    def top(self, x, a):
        """a place on the bonnet: x across, a along"""
        lo, hi = self.v0, self.v1

        def s_at(v):
            o = self.at(v)
            return min(1.0, x / (o["w"] - o["cr"]))
        for _ in range(36):
            m = (lo + hi) / 2
            if self.flat(s_at(m), m)[2] > a:
                lo = m
            else:
                hi = m
        return self.uv(s_at(lo), lo)

    # ---------------------------------------------------------------- shapes
    def run(self, f, p, q, tol=0.003, deep=0):
        """chart points from p (included) to q (left out), close enough together that the line is straight on the car"""
        a, b, m = f(*p), f(*q), ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
        d = (b[0] - a[0], b[1] - a[1])
        n = math.hypot(*d)
        for y in self.crease if deep == 0 else ():
            if min(p[1], q[1]) + 0.006 < y < max(p[1], q[1]) - 0.006:
                m = (p[0] + (q[0] - p[0]) * (y - p[1]) / (q[1] - p[1]), y)
                return self.run(f, p, m, tol, 1) + self.run(f, m, q, tol, 1)
        off = 0
        if n > 0.03:
            for t in (0.12, 0.25, 0.4, 0.6, 0.75, 0.88):
                c = f(p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)
                off = max(off, abs((c[0] - a[0]) * d[1] - (c[1] - a[1]) * d[0]) / n)
        if off < tol or deep > 4:
            return [a]
        return self.run(f, p, m, tol, deep + 1) + self.run(f, m, q, tol, deep + 1)

    def shape(self, where, pts, r=0.0, n=3, **k):
        """where: 'fr' / 'sd' / 're' (all points in that view) or a list with one per point"""
        if isinstance(where, str):
            f, P = getattr(self, where), fillet(pts, r, n)
            poly = [c for i in range(len(P)) for c in self.run(f, P[i], P[(i + 1) % len(P)])]
            k.setdefault("view", (where, P))
        else:
            c, rad = [], []
            for i, (w, p) in enumerate(zip(where, pts)):
                w2, p2 = where[(i + 1) % len(pts)], pts[(i + 1) % len(pts)]
                add = self.run(getattr(self, w), p, p2) if w == w2 else [getattr(self, w)(*p)]
                c += add
                rad += [r[i] if isinstance(r, (list, tuple)) else r] + [0] * (len(add) - 1)
            poly = fillet(c, rad, n)
        self.regs.append(Region(poly, **k))
        return self.regs[-1]

    def across(self, c, t, w):
        """the step in the chart that is w metres long on the car and square to the line's way t there"""
        def P(U, v):
            return self.S(self.s_of(min(self.cum[5], max(0, U))), min(self.v1, max(self.v0, v)))
        h = 1e-3
        du = tuple((x - y) / (2 * h) for x, y in zip(P(c[0] + h, c[1]), P(c[0] - h, c[1])))
        dv = tuple((x - y) / (2 * h) for x, y in zip(P(c[0], c[1] + h), P(c[0], c[1] - h)))
        E, F, G = (sum(x * y for x, y in zip(*k)) for k in ((du, du), (du, dv), (dv, dv)))
        # (a, b) with a (E t0 + F t1) + b (F t0 + G t1) = 0
        a, b = -(F * t[0] + G * t[1]), E * t[0] + F * t[1]
        L = math.sqrt(max(1e-12, E * a * a + 2 * F * a * b + G * b * b))
        return (a / L * w, b / L * w)

    def gap(self, where, pts, w=0.011, side=None, col=LINE):
        """a shut line: a thin strip of the paint itself, darker"""
        if isinstance(where, str):
            f = getattr(self, where)
            c = [q for i in range(len(pts) - 1) for q in self.run(f, pts[i], pts[i + 1])] + [f(*pts[-1])]
        else:
            c = [getattr(self, k)(*p) for k, p in zip(where, pts)]
        L, R = [], []
        for i in range(len(c)):
            a, b = c[max(0, i - 1)], c[min(len(c) - 1, i + 1)]
            u, v = norm((c[i][0] - a[0], c[i][1] - a[1], 0)), norm((b[0] - c[i][0], b[1] - c[i][1], 0))
            t = norm((b[0] - a[0], b[1] - a[1], 0)) if 0 < i < len(c) - 1 else (v if i == 0 else u)
            d = self.across(c[i], t, w / 2)
            L.append((c[i][0] + d[0], c[i][1] + d[1]))
            R.append((c[i][0] - d[0], c[i][1] - d[1]))
        self.regs.append(Region(L + R[::-1], col=col, side=side, flat=True))

    def wheel_arch(self, a, r, gap=0.045, lip=0.0, lipw=0.09, n=14, inner=0.30):
        R = r + gap
        pts = [(a + R * 1.0, self.v0 - 0.0)]
        for k in range(n + 1):
            t = math.pi * k / n
            pts.append((a + R * math.cos(t), max(self.v0, r + R * math.sin(t))))
        pts.append((a - R, self.v0))
        if lip:
            self.bumps.append((a, r, R, R + lipw, lip))
        reg = self.shape("sd", pts, hole=True)
        reg.hub, reg.R, reg.inner = (a, r), R, inner
        if lip:
            for rr_ in (R + lipw * 0.5, R + lipw):
                self.lines.append([self.sd(a + rr_ * math.cos(t), r + rr_ * math.sin(t)) for t in [math.pi * k / 10 for k in range(11)]])

    # ---------------------------------------------------------------- build
    def relax(self, tri_r, edges, vs, sv):
        """turn the shared edge of two triangles of one region when the other way lies closer to the real surface (the
        triangles were made on the flat chart: thin ones can fold over on a tight curve)"""
        pos = [self.S(*sv[i]) for i in range(len(vs))]
        mid = {}

        def bad(f):
            """how far the triangle's own normal is off the surface's (0 = none, 2 = back to front)"""
            if f not in mid:
                a, b, c = (vs[i] for i in f)
                if (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]) > -1e-7:
                    mid[f] = 9.0  # (not a proper triangle on the chart)
                else:
                    n = norm(cross(sub(pos[f[1]], pos[f[0]]), sub(pos[f[2]], pos[f[0]])))
                    m = self.Nrm(self.s_of((a[0] + b[0] + c[0]) / 3), (a[1] + b[1] + c[1]) / 3)
                    mid[f] = 1 - sum(n[i] * m[i] for i in range(3))
            return mid[f]
        for _ in range(4):
            turned = 0
            for (i, j) in list(edges):
                k, o = edges.get((i, j)), edges.get((j, i))
                if k is None or o is None or tri_r[k][1] is not tri_r[o][1]:
                    continue
                if any(abs(vs[i][1] - c) < 1e-6 and abs(vs[j][1] - c) < 1e-6 for c in self.crease):
                    continue
                f, g = tri_r[k][0], tri_r[o][0]
                p, q = next(x for x in f if x not in (i, j)), next(x for x in g if x not in (i, j))
                f2, g2 = (i, q, p), (q, j, p)
                if max(bad(f2), bad(g2)) < max(bad(f), bad(g)) - 0.002:
                    r = tri_r[k][1]
                    for h, t in ((k, f), (o, g)):
                        for e in range(3):
                            edges.pop((t[e], t[(e + 1) % 3]), None)
                    for h, t in ((k, f2), (o, g2)):
                        tri_r[h] = (t, r, tuple(sum(vs[x][w] for x in t) / 3 for w in (0, 1)))
                        for e in range(3):
                            edges[(t[e], t[(e + 1) % 3])] = h
                    turned += 1
            if not turned:
                break

    def rect(self, tile, fu, fv):
        """atlas place: fu left to right, fv bottom to top (glTF's v goes down)"""
        x0, y0, x1, y1 = self.rects[tile]
        e = 0.6 / ATLAS_PX
        return (x0 + e + (x1 - x0 - 2 * e) * min(1, max(0, fu)), y1 - e - (y1 - y0 - 2 * e) * min(1, max(0, fv)))

    def skin(self, cols=(), rows=None, limits=None):
        """cols: extra s lines; limits: {row y: [(s from, s to), ..]} where a row is only needed on part of the car"""
        from mathutils import Vector
        from mathutils.geometry import delaunay_2d_cdt
        import mathutils
        U1 = self.cum[5]
        halves = {}
        for sg in (1, -1):
            regs = [r for r in self.regs if r.side in (None, sg)]
            V, E = [], []

            def path(pts, closed=False):
                i0 = len(V)
                V.extend(Vector(p) for p in pts)
                n = len(pts)
                E.extend((i0 + i, i0 + (i + 1) % n) for i in range(n if closed else n - 1))
            path([(0, self.v0), (U1, self.v0), (U1, self.v1), (0, self.v1)], True)
            for y in self.y[1:-1]:
                for s0, s1 in (limits or {}).get(y, [(0, 5)]):
                    path([self.uv(s0, y), self.uv(s1, y)])
            for s in [0.4, 0.72, 1, 1.33, 1.67, 2, 3, 3.33, 3.67, 4, 4.4] + list(cols):
                path([self.uv(s, self.v0), self.uv(s, self.v1)])
            for r in regs:
                path(r.poly, True)
            for ln in self.lines:
                path(ln)
            vs, _, fs, _, _, _ = delaunay_2d_cdt(V, E, [], 0, 1e-5)
            vs = [tuple(lo if q < lo + 2e-5 else hi if q > hi - 2e-5 else q for q, lo, hi in ((p[0], 0, U1), (p[1], self.v0, self.v1))) for p in vs]
            tri_r, edges = [], {}
            for f in fs:
                a, b, c = (vs[i] for i in f)
                if abs((b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])) < 1e-5 * max(math.dist(a, b), math.dist(b, c), math.dist(c, a)):
                    continue
                m = ((a[0] + b[0] + c[0]) / 3, (a[1] + b[1] + c[1]) / 3)
                hit = None
                for r in regs:
                    if r.bb[0] <= m[0] <= r.bb[2] and r.bb[1] <= m[1] <= r.bb[3] and inside(m, r.poly):
                        hit = r
                        break
                k = len(tri_r)
                f = tuple(f)[::-1]  # (counter-clockwise from outside on the right half)
                tri_r.append((f, hit, m))
                for i in range(3):
                    edges[(f[i], f[(i + 1) % 3])] = k
            sv = {i: (self.s_of(p[0]), p[1]) for i, p in enumerate(vs)}
            self.relax(tri_r, edges, vs, sv)
            nc = {}

            def nrm(i, mv):
                s, v = sv[i]
                key = (i, mv > v)
                if key not in nc:
                    nc[key] = self.ring_normal(s) if abs(v - self.v1) < 1e-7 else self.Nrm(s, v, 1 if mv > v else -1)
                return nc[key]

            def place(i, depth, mv):
                s, v = sv[i]
                p = self.S(s, v)
                if depth:
                    n = nrm(i, mv)
                    p = tuple(p[k] + n[k] * depth for k in range(3))
                return p

            def put(geo, P, N, T, C, keep=False):
                if sg < 0:
                    P = [(-p[0], p[1], p[2]) for p in P][::-1]
                    N = [(-p[0], p[1], p[2]) for p in N][::-1]
                    T, C = T[::-1], C[::-1]
                geo.tri(P, N, T, C, keep)

            for f, r, m in tri_r:
                if r and r.hole:
                    continue
                d = r.depth if r else 0
                P = [place(i, d, m[1]) for i in f]
                N = [nrm(i, m[1]) for i in f]
                if r and r.tile:
                    b = r.box
                    T = []
                    for i in f:
                        g = vs[i]
                        if r.view:
                            x, y, a = self.flat(*sv[i])
                            g = (-a if r.view == "sd" else x, y)
                        T.append(self.rect(r.tile, (g[0] - b[0]) / (b[2] - b[0]), (g[1] - b[1]) / (b[3] - b[1])))
                    put(self.detail, P, N, T, [r.col] * 3)
                else:
                    put(self.body, P, N, [(0, 0)] * 3, [r.col if r else WHITE3] * 3, keep=bool(r and r.flat))
            # walls: round everything that sinks or stands proud, and the wheel wells
            for (i, j), k in edges.items():
                f, r, m = tri_r[k]
                o = edges.get((j, i))
                if o is None:
                    continue
                r2, m2 = tri_r[o][1], tri_r[o][2]
                d1, d2 = (r.depth if r else 0), (r2.depth if r2 else 0)
                if r and r.hole:
                    continue
                Ai, Aj = place(i, d1, m[1]), place(j, d1, m[1])
                if r2 and r2.hole:
                    xin = Ai[0] * 0 + self.S(2.5, r2.hub[1] + r2.R)[0] - r2.inner
                    Bi, Bj = (xin, Ai[1], Ai[2]), (xin, Aj[1], Aj[2])
                    tile, col = "chassis", WHITE3
                elif d1 > d2 + 0.001:
                    Bi, Bj = place(i, d2, m[1]), place(j, d2, m[1])
                    own = r2 if d2 < 0 else r
                    tile, col = (own.wall if own else None) or (None if own and own.tile is None else "rubber"), WHITE3
                    if tile == "paint":
                        tile = None
                else:
                    continue
                n = norm(cross(sub(Bi, Ai), sub(Bj, Bi)))
                T = [self.rect(tile, 0.5, 0.5)] * 3 if tile else [(0, 0)] * 3
                g = self.detail if tile else self.body
                put(g, [Ai, Bi, Bj], [n] * 3, T, [col] * 3)
                put(g, [Ai, Bj, Aj], [n] * 3, T, [col] * 3)
            for r in regs:
                if r.hole:  # the well's inner wall
                    xin = self.S(2.5, r.hub[1] + r.R)[0] - r.inner
                    ring = [(xin, y, -(a - self.L / 2)) for a, y in
                            [(r.hub[0] + r.R * math.cos(math.pi * k / 10), r.hub[1] + r.R * math.sin(math.pi * k / 10)) for k in range(11)]]
                    ring = [(xin, self.v0, ring[0][2])] + ring + [(xin, self.v0, ring[-1][2])]
                    c = (xin, r.hub[1], -(r.hub[0] - self.L / 2))
                    t = [self.rect("chassis", 0.5, 0.5)] * 3
                    for q in range(len(ring) - 1):
                        put(self.detail, [c, ring[q], ring[q + 1]], [(1, 0, 0)] * 3, t, [WHITE3] * 3)
            halves[sg] = dict(
                top=sorted((sv[i][0], self.S(*sv[i])) for i in range(len(vs)) if abs(sv[i][1] - self.v1) < 1e-7),
                bot=sorted((sv[i][0], self.S(*sv[i])) for i in range(len(vs)) if abs(sv[i][1] - self.v0) < 1e-7))
        self.cap(halves, delaunay_2d_cdt, Vector)

    def roof_y(self, x, a):
        o = self.at(self.v1)
        d, am, hl = self.arch_
        base = self.v1 - d * ((a - am) / hl) ** 2
        X = min(1, abs(x) / o["w"])
        D = 0.42 if self.L > 3 else 0.3
        fe = o["f"] - o["fb"] * min(1, abs(x) / (o["w"] - o["cr"])) ** 2
        re = o["r"] + o["rb"] * min(1, abs(x) / (o["w"] - o["rr"])) ** 2
        tf, tr = min(1, max(0, (fe - a) / D)), min(1, max(0, (a - re) / D))
        return base + self.crown * (1 - X ** 4) * (1 - (1 - tf) ** 2) * (1 - (1 - tr) ** 2)

    def roof_n(self, x, a):
        h = 0.004
        dx = (self.roof_y(x + h, a) - self.roof_y(x - h, a)) / (2 * h)
        da = (self.roof_y(x, a + h) - self.roof_y(x, a - h)) / (2 * h)
        return norm((-dx, 1.0, da))  # (z = -a)

    def ring_normal(self, s):
        x, y, a = self.flat(s, self.v1)
        n, m = self.Nrm(s, self.v1 - 1e-3), self.roof_n(x * 0.985, a)
        return norm(tuple(n[i] + m[i] for i in range(3)))

    roof_tile = None

    def cap(self, halves, cdt, Vector):
        # roof: the skin's top ring filled with a crowned sheet; floor: the bottom ring, open over the wheels
        for which in ("top", "bot"):
            R = [(p, s) for s, p in halves[1][which]]
            Lh = [((-p[0], p[1], p[2]), s) for s, p in halves[-1][which] if 1e-6 < s < 5 - 1e-6]
            ring = R + Lh[::-1]
            pts = [Vector((p[0], p[2])) for p, _ in ring]
            n = len(pts)
            E = [(i, (i + 1) % n) for i in range(n)]
            zs = [p[2] for p, _ in ring]
            z0, z1 = min(zs), max(zs)

            def ln(a, b):
                pts.extend((Vector(a), Vector(b)))
                E.append((len(pts) - 2, len(pts) - 1))
            wells = []
            if which == "top":
                w = max(p[0] for p, _ in ring)
                for q in ((-0.74, -0.42, 0.42, 0.74) if self.crown > 0.05 else (-0.55, 0.55)):
                    cut = [p[2] + (o[2] - p[2]) * (q * w - p[0]) / (o[0] - p[0]) for (p, _), (o, _) in zip(ring, ring[1:] + ring[:1]) if (p[0] - q * w) * (o[0] - q * w) < 0]
                    ln((q * w, min(cut) + 0.10), (q * w, max(cut) - 0.10))
                D = 0.42 if self.L > 3 else 0.3
                k = max(2, int((z1 - z0 - 2 * D) / 0.75))
                for zz in [z0 + D * q for q in (0.3, 0.62)] + [z0 + D + (z1 - z0 - 2 * D) * i / k for i in range(k + 1)] + [z1 - D * q for q in (0.62, 0.3)]:
                    e = max((p[0] + (q[0] - p[0]) * (zz - p[2]) / (q[2] - p[2]) for (p, _), (q, _) in zip(ring, ring[1:]) if (p[2] - zz) * (q[2] - zz) < 0), default=0)
                    if e > 0.1:
                        ln((-e * 0.88, zz), (e * 0.88, zz))
            else:
                for r in self.regs:
                    if r.hole:
                        xin = self.S(2.5, r.hub[1] + r.R)[0] - r.inner
                        za, zb = -(r.hub[0] + r.R - self.L / 2), -(r.hub[0] - r.R - self.L / 2)
                        for sg in (1, -1):
                            wells.append((min(xin * sg, 9 * sg), max(xin * sg, 9 * sg), za, zb))
                            ln((xin * sg, za), (xin * sg, zb))
                            for z in (za, zb):
                                ln((xin * sg, z), (max(p[0] for p, _ in ring) * sg * 1.2, z))
            vs, _, fs, orig, _, _ = cdt(pts, E, [], 0, 1e-5)
            known = {}
            for i, o in enumerate(orig):
                for q in o:
                    if q < n:
                        known[i] = q
            poly = [(p[0], p[2]) for p, _ in ring]
            for f in fs:
                m = (sum(vs[i][0] for i in f) / 3, sum(vs[i][1] for i in f) / 3)
                if not inside(m, poly) or any(w[0] < m[0] < w[1] and w[2] < m[1] < w[3] for w in wells):
                    continue
                P, N = [], []
                for i in f:
                    x, z = vs[i][0], vs[i][1]
                    a = self.L / 2 - z
                    if i in known:
                        p, s = ring[known[i]]
                        P.append(p)
                        nn = self.ring_normal(s) if which == "top" else (0, -1, 0)
                        N.append((nn[0] * (1 if p[0] >= 0 else -1), nn[1], nn[2]) if which == "top" else nn)
                    elif which == "top":
                        P.append((x, self.roof_y(x, a), z))
                        N.append(self.roof_n(x, a))
                    else:
                        P.append((x, self.v0, z))
                        N.append((0, -1, 0))
                up = cross(sub(P[1], P[0]), sub(P[2], P[0]))[1]
                if (up > 0) != (which == "top"):
                    P, N = P[::-1], N[::-1]
                if which == "bot":
                    self.detail.tri(P, N, [self.rect("chassis", 0.5, 0.5)] * 3, [WHITE3] * 3)
                elif self.roof_tile:
                    self.detail.tri(P, N, [self.rect(self.roof_tile, 0.5, 0.5)] * 3, [WHITE3] * 3)
                else:
                    self.body.tri(P, N, [(0, 0)] * 3, [WHITE3] * 3)

    # ---------------------------------------------------------------- loose pieces
    def pt(self, x, y, a):
        return (x, y, -(a - self.L / 2))

    def poly(self, P, tile=None, uvs=None, col=WHITE3, N=None, out=None):
        """a flat (or given-normal) convex polygon, counter-clockwise from outside; points are (x, y, a)"""
        Q = [self.pt(*p) for p in P]
        n = norm(cross(sub(Q[1], Q[0]), sub(Q[2], Q[0])))
        if out and n[0] * out[0] + n[1] * out[1] - n[2] * out[2] < 0:  # (out = (x, y, a))
            return self.poly(P[::-1], tile, uvs[::-1] if uvs else None, col, N[::-1] if N else None)
        g = self.detail if tile else self.body
        T = [self.rect(tile, *(uvs[i] if uvs else (0.5, 0.5))) for i in range(len(P))] if tile else [(0, 0)] * len(P)
        for i in range(1, len(P) - 1):
            k = (0, i, i + 1)
            g.tri([Q[j] for j in k], [N[j] if N else n for j in k], [T[j] for j in k], [col] * 3)

    def box(self, x0, x1, y0, y1, a0, a1, tile=None, skip="", col=WHITE3, tiles=None, top=None):
        """skip / tiles by face: R L (x), T B (y), F K (front, back). top = (x inset, a inset) narrows the top"""
        ix, ia = top or (0, 0)
        c = {}
        for i, x in enumerate((x0, x1)):
            for j, y in enumerate((y0, y1)):
                for k, a in enumerate((a0, a1)):
                    c[i, j, k] = (x + (ix if i == 0 else -ix) * j, y, a + (ia if k == 0 else -ia) * j)
        F = {"R": [(1, 0, 1), (1, 0, 0), (1, 1, 0), (1, 1, 1)], "L": [(0, 0, 0), (0, 0, 1), (0, 1, 1), (0, 1, 0)],
             "T": [(0, 1, 1), (1, 1, 1), (1, 1, 0), (0, 1, 0)], "B": [(0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1)],
             "F": [(1, 0, 1), (1, 1, 1), (0, 1, 1), (0, 0, 1)], "K": [(0, 0, 0), (0, 1, 0), (1, 1, 0), (1, 0, 0)]}
        U = {"R": [(0, 0), (1, 0), (1, 1), (0, 1)], "L": [(0, 0), (1, 0), (1, 1), (0, 1)], "T": [(0, 0), (0, 1), (1, 1), (1, 0)],
             "B": [(0, 0), (1, 0), (1, 1), (0, 1)], "F": [(0, 0), (0, 1), (1, 1), (1, 0)], "K": [(0, 0), (0, 1), (1, 1), (1, 0)]}
        for f, idx in F.items():
            if f not in skip:
                P = [c[i] for i in idx]
                Q = [self.pt(*p) for p in P]
                n = norm(cross(sub(Q[1], Q[0]), sub(Q[2], Q[0])))
                want = {"R": (1, 0, 0), "L": (-1, 0, 0), "T": (0, 1, 0), "B": (0, -1, 0), "F": (0, 0, -1), "K": (0, 0, 1)}[f]
                u = U[f]
                if sum(n[i] * want[i] for i in range(3)) < 0:
                    P, u = P[::-1], u[::-1]
                self.poly(P, (tiles or {}).get(f, tile), u, col)

    def pair(self, x0, x1, *r, **k):
        """the same box on both sides (x0 < x1 on the right)"""
        self.box(x0, x1, *r, **k)
        k = dict(k)
        k["skip"] = k.get("skip", "").translate(str.maketrans("RL", "LR"))
        if k.get("tiles"):
            k["tiles"] = {{"R": "L", "L": "R"}.get(f, f): t for f, t in k["tiles"].items()}
        self.box(-x1, -x0, *r, **k)

    def soft_box(self, cx, cy, ca, sx, sy, sa, b, tile, both=True):
        """a box with cut edges (mirrors, handles): 6 faces, 12 edges, 8 corners; smooth normals"""
        for sg in ((1, -1) if both else (1,)):
            h = (sx / 2, sy / 2, sa / 2)
            V, F = {}, []
            for i in (1, -1):
                for j in (1, -1):
                    for k in (1, -1):
                        s = (i, j, k)
                        for ax in range(3):
                            V[s, ax] = tuple(s[q] * (h[q] if q == ax else h[q] - b) for q in range(3))
            for ax in range(3):
                o1, o2 = (ax + 1) % 3, (ax + 2) % 3
                for s1 in (1, -1):
                    def key(u, w):
                        t = [0, 0, 0]
                        t[ax], t[o1], t[o2] = s1, u, w
                        return (tuple(t), ax)
                    F.append([key(1, 1), key(-1, 1), key(-1, -1), key(1, -1)])
                for u in (1, -1):
                    for w in (1, -1):
                        def key2(e, q):
                            t = [0, 0, 0]
                            t[ax], t[o1], t[o2] = e, u, w
                            return (tuple(t), q)
                        F.append([key2(1, o1), key2(-1, o1), key2(-1, o2), key2(1, o2)])
            for i in (1, -1):
                for j in (1, -1):
                    for k in (1, -1):
                        F.append([((i, j, k), q) for q in range(3)])
            T = self.rect(tile, 0.5, 0.5)
            for f in F:
                P = [self.pt((cx + V[k][0]) * sg, cy + V[k][1], ca + V[k][2]) for k in f]
                ctr = self.pt(cx * sg, cy, ca)
                N = [norm(tuple((V[k][0] / h[0] * sg * 0.6, V[k][1] / h[1] * 0.6, -V[k][2] / h[2] * 0.6)[q] for q in range(3))) for k in f]
                fn = cross(sub(P[1], P[0]), sub(P[2], P[0]))
                m = tuple(sum(p[q] for p in P) / len(P) - ctr[q] for q in range(3))
                if sum(fn[q] * m[q] for q in range(3)) < 0:
                    P, N = P[::-1], N[::-1]
                fn = norm(cross(sub(P[1], P[0]), sub(P[2], P[0])))
                N = [norm(tuple(fn[q] * 2 + n[q] for q in range(3))) for n in N] if len(f) == 4 else N
                for i in range(1, len(P) - 1):
                    self.detail.tri([P[0], P[i], P[i + 1]], [N[0], N[i], N[i + 1]], [T] * 3, [WHITE3] * 3)

    def handle(self, a, y, la, ly):
        """a door handle on both sides, a little proud of the panel"""
        x = min(self.S(self.s_of(self.sd(q, y)[0]), y)[0] for q in (a - la / 2, a + la / 2))
        self.pair(x - .006, x + .030, y - ly / 2, y + ly / 2, a - la / 2, a + la / 2, "handle", skip="L")

    def bar(self, p, q, t, tile, w=None):
        """a thin 4-sided rod from p to q ((x, y, a)), t thick; no ends"""
        P, Q = self.pt(*p), self.pt(*q)
        d = norm(sub(Q, P))
        up = (0, 1, 0) if abs(d[1]) < 0.9 else (0, 0, 1)
        e1 = norm(cross(d, up))
        e2 = cross(e1, d)
        w = w or t
        c = [tuple(e1[i] * a * w / 2 + e2[i] * b * t / 2 for i in range(3)) for a, b in ((1, 1), (-1, 1), (-1, -1), (1, -1))]
        T = self.rect(tile, 0.5, 0.5)
        for i in range(4):
            a, b = c[i], c[(i + 1) % 4]
            R = [tuple(P[k] + a[k] for k in range(3)), tuple(P[k] + b[k] for k in range(3)), tuple(Q[k] + b[k] for k in range(3)), tuple(Q[k] + a[k] for k in range(3))]
            n = norm(cross(sub(R[1], R[0]), sub(R[2], R[0])))
            out = tuple(a[k] + b[k] for k in range(3))
            if sum(n[k] * out[k] for k in range(3)) < 0:
                R, n = R[::-1], tuple(-x for x in n)
            self.detail.tri([R[0], R[1], R[2]], [n] * 3, [T] * 3, [WHITE3] * 3)
            self.detail.tri([R[0], R[2], R[3]], [n] * 3, [T] * 3, [WHITE3] * 3)

    def wiper(self, x0, y0, x1, y1, lift=0.022, t=0.014):
        """on the windscreen from (x0, y0) to (x1, y1) as seen from the front; x may be negative"""
        P = []
        for x, y in ((x0, y0), ((x0 + x1) / 2, (y0 + y1) / 2), (x1, y1)):
            U, v = self.fr(abs(x), y)
            s = self.s_of(U)
            p, n = self.S(s, v), self.Nrm(s, v, 1)
            p = tuple(p[i] + n[i] * lift for i in range(3))
            P.append((p[0] * (1 if x >= 0 else -1), p[1], self.L / 2 - p[2]))
        for i in range(2):
            self.bar(P[i], P[i + 1], t, "rubber", w=t * 1.4)

    def wheel(self, name, a, side, r, w, x, tile, rim, dish, n=20, hub=0.03, inner=None):
        """turned round the hub: tyre with a rounded shoulder, rim lip, sunk disc, hub cap. x = the outer face"""
        g = Geo()
        o = w / 2
        prof = [  # (radius, across: + is out), colour factor
            (0.0, -o + 0.02, 0.5), (r * 0.955, -o + 0.008, 0.6), (r, -o + 0.035, 0.85), (r, o - 0.035, 0.85), (r * 0.965, o - 0.008, 0.95),
            (r * 0.84, o, 1.0), (r * rim, o - 0.008, 0.85), (r * (rim - 0.035), o - dish, 0.62), (r * 0.30, o - dish * 0.75, 0.95), (0.0, o - dish * 0.75 + hub * 0.5, 1.0)]
        TREAD = 2
        for i in range(len(prof) - 1):
            (r0, x0, c0), (r1, x1, c1) = prof[i], prof[i + 1]
            d = norm((r1 - r0, x1 - x0, 0))
            fn = (d[1], -d[0])  # radial, axial
            for k in range(n):
                t0, t1 = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n

                def P(rad, ax, t):
                    return (side * ax, rad * math.cos(t), rad * math.sin(t))

                def Nn(t, q):
                    f = fn
                    # soft over the shoulder and the sidewall
                    for (e, j) in ((0, i - 1), (1, i + 1)):
                        if q == e and 0 <= j < len(prof) - 1 and (i, j) in SOFT:
                            (ra, xa, _), (rb, xb, _) = prof[j], prof[j + 1]
                            dd = norm((rb - ra, xb - xa, 0))
                            m = norm((fn[0] + dd[1], fn[1] - dd[0], 0))
                            f = (m[0], m[1])
                    return norm((side * f[1], f[0] * math.cos(t), f[0] * math.sin(t)))

                def Tt(rad, ax, t):
                    if i == 0:
                        return self.rect("chassis", 0.5, 0.5)
                    return self.rect(tile, 0.5 + 0.5 * rad / r * math.sin(t), 0.5 + 0.5 * rad / r * math.cos(t))
                q = [(r0, x0, t0, 0, c0), (r1, x1, t0, 1, c1), (r1, x1, t1, 1, c1), (r0, x0, t1, 0, c0)]
                if i == TREAD:
                    f4 = (k % 5) / 5
                    TT = [self.rect("tread", 0.0, f4), self.rect("tread", 1.0, f4), self.rect("tread", 1.0, f4 + 0.2), self.rect("tread", 0.0, f4 + 0.2)]
                else:
                    TT = [Tt(*v[:3]) for v in q]
                PP, NN, CC = [P(*v[:3]) for v in q], [Nn(v[2], v[3]) for v in q], [(v[4],) * 3 for v in q]
                for idx in ((0, 1, 2), (0, 2, 3)):
                    pp = [PP[j] for j in idx]
                    nn = [NN[j] for j in idx]
                    tt = [TT[j] for j in idx]
                    cc = [CC[j] for j in idx]
                    fnn = cross(sub(pp[1], pp[0]), sub(pp[2], pp[0]))
                    if sum(fnn[j] * (nn[0][j] + nn[1][j] + nn[2][j]) for j in range(3)) < 0:
                        pp, nn, tt, cc = pp[::-1], nn[::-1], tt[::-1], cc[::-1]
                    g.tri(pp, nn, tt, cc, keep=True)
        self.wheels[name] = (g, self.pt(side * (x - o), r, a))

    def four(self, af, ar, r, w, x, tile, rim, dish, n=20, xr=None, dish_r=None, wr=None):
        for nm, a, sd in (("FL", af, -1), ("FR", af, 1), ("RL", ar, -1), ("RR", ar, 1)):
            rear = nm[0] == "R"
            self.wheel(nm, a, sd, r, (wr if rear and wr else w), (xr if rear and xr else x), tile, rim, (dish_r if rear and dish_r else dish), n)

    # ---------------------------------------------------------------- soft shadows in the corners
    def shade(self, reach=0.55, rays=64, strength=0.62, floor=0.46, near=0.06):
        from mathutils import Vector
        from mathutils.bvhtree import BVHTree
        P, F = [], []
        for g, off in [(self.body, (0, 0, 0)), (self.detail, (0, 0, 0))] + [(g, h) for g, h in self.wheels.values()]:
            for i in range(0, len(g.P), 3):
                F.append((len(P), len(P) + 1, len(P) + 2))
                P.extend(Vector((p[0] + off[0], p[1] + off[1], p[2] + off[2])) for p in g.P[i:i + 3])
        big = 9.0
        F.append((len(P), len(P) + 1, len(P) + 2))
        F.append((len(P), len(P) + 2, len(P) + 3))
        P.extend(Vector((sx * big, 0, sz * big)) for sx, sz in ((-1, -1), (-1, 1), (1, 1), (1, -1)))
        bvh = BVHTree.FromPolygons(P, F, epsilon=0.0)
        dirs = []
        for i in range(rays):  # cosine weighted
            u, t = 0.95 * (i + 0.5) / rays, math.pi * (1 + 5 ** 0.5) * i
            r = math.sqrt(u)
            dirs.append((r * math.cos(t), r * math.sin(t), math.sqrt(1 - u)))
        memo = {}
        for g in (self.body, self.detail):
            for i in range(len(g.P)):
                if g.keep[i]:
                    continue
                p, n = g.P[i], g.N[i]
                k = tuple(round(v * 500) for v in p) + tuple(round(v * 8) for v in n)
                if k not in memo:
                    nv = Vector(n)
                    e1 = nv.orthogonal().normalized()
                    e2 = nv.cross(e1)
                    # (a corner that lies in a crease: start a little out and toward the face's middle)
                    b = i - i % 3
                    c = Vector([sum(g.P[b + q][j] for q in range(3)) / 3 for j in range(3)])
                    o = Vector(p)
                    dd = c - o
                    o = o + nv * 0.010 + (dd.normalized() * min(0.012, dd.length * 0.4) if dd.length > 1e-6 else dd)
                    occ = 0.0
                    for d in dirs:
                        hit = bvh.ray_cast(o, e1 * d[0] + e2 * d[1] + nv * d[2], reach)
                        if hit[0] is not None and hit[3] > near:
                            occ += (1 - hit[3] / reach) ** 0.7
                    memo[k] = max(floor, 1 - strength * occ / rays * 1.35)
                m = memo[k]
                g.C[i] = tuple(c * m for c in g.C[i])


SOFT = {(1, 2), (2, 1), (2, 3), (3, 2), (3, 4), (4, 3), (4, 5), (5, 4), (7, 8), (8, 7)}  # neighbouring rings of a wheel that shade as one


# ================================================================ the four vehicles
def probox(uv):
    """small wagon taxi. 4195 x 1690 x 1510, wheelbase 2550 (toyota-global.com, 2002 F grade), 175/65R14: r 0.29"""
    L = 4.195
    rows = [
        (0.170, .770, -.110, .080, .10, .26, .30, .05, .18, .18),
        (0.205, .803, -.045, .035),
        (0.300, .826, -.014, .008),
        (0.390, .836, -.001, .000),
        (0.460, .842, .000, .002),
        (0.515, .845, -.012, .086, .10, .25, .30, .04, .17, .17),
        (0.560, .846, -.036, .089),
        (0.735, .844, -.074, .092, .10, .23, .28, .04, .16, .16),
        (0.768, .842, -.118, .093, .10, .20, .27),
        (0.805, .840, -.230, .094, .11, .17, .26),
        (0.860, .835, -.440, .096, .12, .15, .24),
        (0.920, .827, -.700, .099, .12, .13, .20),
        (0.965, .818, -.930, .103, .11, .11, .16),
        (0.985, .813, -1.020, .106, .10, .10, .14, .05, .14, .14),
        (1.150, .770, -1.215, .128, .10, .10, .13),
        (1.300, .727, -1.405, .154, .10, .10, .13),
        (1.420, .686, -1.575, .182, .10, .11, .13, .05, .14, .14),
        (1.455, .660, -1.655, .210, .10, .14, .16, .05, .16, .16),
        (1.476, .620, -1.750, .260, .10, .18, .20, .05, .20, .20),
        (1.484, .565, -1.860, .330, .10, .20, .24, .05, .22, .22)]
    c = Vehicle("A_probox", L, rows, crown=0.028, arch=(0.022, 1.75, 1.45), taper=(0.045, 0.03), creases=(0.985,), uv=uv)
    r, af, ar = 0.29, L - 0.81, 0.835
    c.wheel_arch(af, r, gap=0.045, lip=0.012, lipw=0.07)
    c.wheel_arch(ar, r, gap=0.045, lip=0.012, lipw=0.07)
    # front
    c.shape("fr", [(0, .398), (.18, .398), (.18, .520), (0, .520)], tile="plate", depth=.010)
    c.shape("fr", [(0, .300), (.47, .300), (.47, .372), (0, .372)], tile="mesh", depth=-.014)  # the black strip that joins the corner pads
    c.shape(["fr", "sd", "sd", "fr"], [(.44, .300), (af + .385, .315), (af + .385, .500), (.44, .505)], r=.035, tile="trim", depth=.014, wall="trim")
    c.shape(["fr", "sd", "sd", "fr"], [(.405, .568), (L - .37, .585), (L - .405, .712), (.405, .732)], r=[.012, .03, .03, .012], n=2, tile="head_probox", depth=-.012, wall="housing")
    c.shape("fr", [(0, .580), (.385, .580), (.385, .728), (0, .728)], r=[0, .02, .02, 0], n=2, tile="grille_probox", depth=-.020)
    c.gap(["fr", "fr", "top", "top", "top"], [(0, .752), (.42, .752), (.655, L - .36), (.690, L - .66), (.700, L - 1.00)])
    # glass
    c.shape("fr", [(0, 1.000), (.732, 1.000), (.612, 1.428), (0, 1.428)], r=[0, 0, .06, 0], tile="ws_probox", depth=-.017)
    c.shape("fr", [(0, .966), (.7415, .966), (.7236, 1.030), (0, 1.030)], tile="trim")
    c.shape("sd", [(2.90, .965), (2.44, 1.392), (2.015, 1.405), (2.015, .965)], r=[.03, .06, .03, .03], tile="glass_front", depth=-.020)
    c.shape("sd", [(1.915, .965), (1.915, 1.405), (1.205, 1.402), (1.155, .965)], r=.03, tile="glass_rear", depth=-.020)
    c.shape("sd", [(1.065, .970), (1.115, 1.400), (.560, 1.385), (.455, 1.000), (.485, .970)], r=[.03, .03, .11, .03, .03], tile="glass_quarter", depth=-.020)
    c.shape("re", [(0, 1.020), (.655, 1.025), (.560, 1.405), (0, 1.410)], r=[0, .07, .08, 0], tile="glass_tail", depth=-.014)
    # doors
    c.gap("sd", [(2.925, .955), (2.945, .80), (2.945, .42), (2.905, .285), (1.965, .275)])
    c.gap("sd", [(1.965, .275), (1.965, 1.432)])
    c.gap("sd", [(1.965, .275), (1.40, .285), (1.285, .56), (1.165, .72), (1.105, .955), (1.155, 1.432)])
    c.gap("sd", [(2.40, 1.432), (.50, 1.425)], w=.012)
    c.shape("sd", [(3.075, .775), (3.075, .805), (3.005, .805), (3.005, .775)], tile="amber")
    c.shape("sd", [(2.885, .500), (2.885, .545), (1.345, .545), (1.300, .500)], tile="trim")  # rubbing strip along the doors
    fl = [(.92, .745), (.92, .895), (.79, .895), (.79, .745), (.92, .745)]
    c.gap("sd", fl, w=.010, side=-1)
    # rear
    c.shape(["re", "sd", "sd", "re"], [(.640, .525), (.205, .525), (.235, .985), (.690, .985)], r=[.01, .03, .05, .03], n=2, tile="tail_probox", depth=-.010, wall="housing")
    c.shape(["re", "sd", "sd", "re"], [(0, .300), (ar - .385, .320), (ar - .385, .502), (0, .519)], tile="trim")
    c.shape("re", [(0, .815), (.345, .815), (.345, .850), (0, .850)], tile="trim", depth=.022, wall="trim")
    c.shape("re", [(0, .530), (.27, .530), (.27, .800), (0, .800)], r=[0, .03, .03, 0], n=2, col=(.86, .86, .86), depth=-.016, wall="paint")
    c.gap("re", [(.700, .985), (.655, 1.20), (.590, 1.440), (0, 1.446)], w=.012)
    ends = [(0, 2), (3, 5)]
    lim = {.300: ends, .390: ends, .460: ends, .515: ends, .560: ends, .735: ends, .768: [(0, 2)], .805: [(0, 2)], .860: [(0, 2)], .920: [(0, 2)], .965: [(0, 2)]}
    c.skin(cols=(2.5,), limits=lim)
    # loose pieces
    c.soft_box(.900, 1.035, 2.80, .150, .125, .085, .028, "handle")
    c.pair(.770, .850, .985, 1.015, 2.785, 2.825, "handle", skip="LR")
    for a, y in ((2.115, .860), (1.265, .875)):
        c.handle(a, y, .17, .034)
    c.wiper(-.46, 1.015, .06, 1.055)
    c.wiper(.06, 1.015, .56, 1.055)
    P = c.S(5, 1.03)
    c.bar((.02, 1.040, L / 2 - P[2] - .035), (.33, 1.062, L / 2 - P[2] - .030), .016, "rubber")
    y = c.roof_y(0, 2.02)
    c.box(-.155, .155, y - .012, y + .018, 1.965, 2.075, "signbase", skip="B")
    c.box(-.170, .170, y + .018, y + .145, 1.955, 2.085, "sign", top=(.022, .032), skip="B")
    c.four(af, ar, r, .172, .820, "wheel_probox", .645, .034, n=20)
    return c


def hiace(uv):
    """raised-roof van. 4840 x 1880 x 2105, wheelbase 2570 (toyota-global.com, 2004 long wagon), 195/80R15: r 0.347"""
    L = 4.84
    rows = [
        (0.200, .850, -.130, .090, .11, .27, .27, .03, .15, .15),
        (0.245, .893, -.055, .030),
        (0.330, .914, -.014, .006),
        (0.440, .928, .000, .000),
        (0.520, .934, -.004, .002),
        (0.565, .936, -.016, .050, .10, .25, .25),
        (0.630, .938, -.036, .062),
        (0.800, .940, -.056, .064, .09, .22, .23),
        (0.880, .940, -.080, .066, .09, .20, .21),
        (0.970, .938, -.124, .068, .09, .18, .19),
        (1.070, .934, -.195, .072, .09, .15, .17),
        (1.140, .930, -.262, .076, .09, .13, .15),
        (1.170, .927, -.300, .078, .09, .12, .14),
        (1.350, .905, -.452, .090, .09, .12, .13),
        (1.560, .872, -.630, .112, .09, .12, .13, .03, .14, .14),
        (1.780, .832, -.822, .144, .09, .12, .13),
        (1.845, .815, -.900, .162, .10, .14, .15),
        (1.930, .782, -1.020, .195, .11, .17, .18, .04, .16, .16),
        (1.995, .728, -1.180, .250, .12, .20, .22, .04, .20, .20),
        (2.030, .650, -1.370, .330, .12, .24, .26, .04, .22, .22),
        (2.042, .560, -1.540, .420, .12, .26, .28, .04, .24, .24)]
    c = Vehicle("C_hiace", L, rows, crown=0.063, arch=(0.03, 2.0, 1.9), taper=(0.04, 0.025), creases=(1.170,), uv=uv)
    r, af, ar = 0.347, L - 1.03, 1.24
    c.wheel_arch(af, r, gap=0.05, lip=0.022, lipw=0.12, inner=.32)
    c.wheel_arch(ar, r, gap=0.05, lip=0.022, lipw=0.12, inner=.32)
    # front
    c.shape("fr", [(0, .280), (.18, .280), (.18, .385), (0, .385)], tile="plate", depth=.010)
    c.shape("fr", [(0, .398), (.50, .398), (.52, .512), (0, .512)], r=[0, .03, .02, 0], tile="mesh", depth=-.028)
    c.shape("fr", [(.590, .395), (.735, .395), (.735, .510), (.590, .510)], r=.025, n=2, tile="fog", depth=-.020)
    c.shape(["fr", "sd", "sd", "fr"], [(.505, .642), (L - .345, .665), (L - .385, .880), (.525, .872)], r=[.02, .03, .05, .03], n=2, tile="head_hiace", depth=-.012, wall="housing")
    c.shape("fr", [(0, .655), (.470, .660), (.490, .815), (0, .800)], r=[0, .04, .03, 0], n=2, tile="grille_hiace", depth=-.018)
    c.gap(["fr", "fr", "top", "top"], [(0, .828), (.50, .845), (.700, L - .235), (.745, L - .335)])
    c.gap(["fr", "sd"], [(0, .598), (L - .40, .598)], w=.012)
    # glass
    c.shape("fr", [(0, 1.192), (.780, 1.192), (.690, 1.785), (0, 1.795)], r=[0, 0, .07, 0], tile="ws_hiace", depth=-.018)
    c.shape("fr", [(0, 1.138), (.7882, 1.138), (.7742, 1.230), (0, 1.230)], tile="trim")
    c.shape("sd", [(4.255, 1.245), (3.800, 1.745), (3.370, 1.755), (3.370, 1.245)], r=[.05, .09, .04, .04], tile="glass_front", depth=-.020)
    c.shape("sd", [(3.170, 1.765), (3.060, 1.265), (.390, 1.265), (.430, 1.765)], r=[.05, .09, .06, .09], tile="glass_van", depth=-.018)
    # doors
    c.gap("sd", [(4.385, 1.170), (4.420, .95), (4.420, .62)])
    c.gap("sd", [(3.780, 1.800), (3.265, 1.815), (3.265, .62), (3.230, .300), (1.800, .300), (1.800, 1.815)])
    c.gap("sd", [(1.700, 1.150), (.300, 1.150)], w=.020)
    c.gap(["sd", "sd"], [(3.700, 1.850), (.340, 1.850)], w=.012)
    c.shape("sd", [(3.215, 1.02), (3.215, 1.14), (3.165, 1.14), (3.165, 1.02)], tile="handle")
    c.gap("sd", [(3.46, .80), (3.46, .98), (3.33, .98), (3.33, .80), (3.46, .80)], w=.010, side=-1)
    # rear
    c.shape(["re", "sd", "sd", "re"], [(.760, .600), (.185, .600), (.205, 1.110), (.775, 1.110)], r=[.02, .03, .05, .03], n=2, tile="tail_hiace", depth=-.010, wall="housing")
    c.shape("re", [(0, 1.215), (.720, 1.215), (.650, 1.765), (0, 1.775)], r=[0, .08, .10, 0], tile="glass_tail", depth=-.016)
    c.shape("re", [(0, .925), (.330, .925), (.330, .965), (0, .965)], tile="chrome", depth=.022, wall="trim")
    c.shape("re", [(0, .572), (.270, .572), (.270, .905), (0, .905)], r=[0, .03, .03, 0], n=2, col=(.86, .86, .86), depth=-.016, wall="paint")
    c.shape("re", [(0, .528), (.62, .528), (.62, .560), (0, .560)], tile="trim")
    c.gap("re", [(.790, 1.110), (.770, 1.30), (.690, 1.80), (.640, 1.925), (0, 1.940)])
    c.shape("re", [(0, 1.835), (.14, 1.835), (.14, 1.868), (0, 1.868)], tile="red")
    ends = [(0, 2), (3, 5)]
    lim = {.440: ends, .520: ends, .565: ends, .630: ends, .880: [(0, 2)], .970: [(0, 2)], 1.070: [(0, 2)], 1.140: [(0, 2)]}
    c.skin(cols=(2.3, 2.6), limits=lim)
    c.soft_box(1.000, 1.390, 4.200, .130, .215, .105, .032, "handle")
    c.pair(.870, .965, 1.300, 1.340, 4.180, 4.225, "handle", skip="LR")
    c.handle(3.375, 1.09, .16, .036)
    c.wiper(-.52, 1.215, .06, 1.262)
    c.wiper(.06, 1.215, .62, 1.262)
    P = c.S(5, 1.25)
    c.bar((.02, 1.240, L / 2 - P[2] - .036), (.40, 1.262, L / 2 - P[2] - .030), .018, "rubber")
    c.four(af, ar, r, .195, .905, "wheel_hiace", .60, .030, n=20)
    return c


def carry(uv):
    """kei pickup with a canvas canopy. 3395 x 1475 x 1765 (cab), wheelbase 1905, 145/80R12: r 0.268, bed 1940 long"""
    L = 3.395
    back = 2.000
    rows = [
        (0.235, .680, -.080, back + .02, .06, .20, .19, .004, .05, .05),
        (0.275, .712, -.034, back),
        (0.360, .727, -.008, back),
        (0.460, .734, .000, back),
        (0.575, .7375, -.006, back),
        (0.620, .7375, -.028, back),
        (0.760, .7375, -.050, back, .06, .19, .19),
        (0.900, .7360, -.082, back, .06, .18, .18),
        (0.990, .7320, -.120, back, .06, .15, .16),
        (1.035, .7285, -.158, back, .06, .11, .13),
        (1.200, .710, -.255, back, .06, .09, .11),
        (1.420, .680, -.380, back),
        (1.590, .652, -.478, back, .06, .09, .11),
        (1.650, .635, -.545, back + .006, .06, .11, .13),
        (1.705, .598, -.655, back + .030, .06, .14, .16, .004, .08, .08),
        (1.737, .545, -.790, back + .070, .06, .17, .19, .004, .10, .10),
        (1.745, .485, -.880, back + .100, .06, .16, .16, .004, .10, .10)]
    c = Vehicle("H_carry", L, rows, crown=0.022, arch=(0.0, 2.6, 1.0), taper=(0.03, 0.0), creases=(1.035,), uv=uv)
    r, af, ar = 0.268, L - 0.66, 0.83
    c.wheel_arch(af, r, gap=0.042, lip=0.016, lipw=0.08, inner=.27)
    # front
    c.shape("fr", [(0, .355), (.170, .355), (.170, .478), (0, .478)], tile="plate", depth=.010)
    c.shape("fr", [(.185, .385), (.470, .385), (.480, .545), (.185, .545)], r=[.0, .02, .02, .0], n=2, tile="grid_carry", depth=-.022)
    c.shape(["fr", "sd", "sd", "fr"], [(.455, .640), (L - .235, .665), (L - .265, .960), (.395, .885)], r=[.03, .03, .05, .05], n=2, tile="head_carry", depth=-.012, wall="housing")
    for y in (.722, .800):
        c.shape("fr", [(0, y), (.345, y), (.345, y + .018), (0, y + .018)], tile="rubber")
    c.gap(["fr", "fr", "fr"], [(0, .905), (.385, .905), (.400, .895)], w=.012)
    c.gap(["fr", "sd"], [(0, .606), (3.116, .606)], w=.012)
    c.gap(["fr", "fr"], [(.555, .965), (.625, 1.030)], w=.012)
    # glass
    c.shape("fr", [(0, 1.042), (.650, 1.042), (.560, 1.605), (0, 1.612)], r=[0, 0, .06, 0], tile="ws_carry", depth=-.016)
    c.shape("fr", [(0, 1.018), (.6538, 1.018), (.6455, 1.070), (0, 1.070)], tile="trim")
    c.shape("sd", [(2.985, 1.085), (2.725, 1.585), (2.180, 1.595), (2.180, 1.085)], r=[.04, .07, .04, .04], tile="glass_front", depth=-.018)
    c.shape("re", [(0, 1.190), (.480, 1.190), (.480, 1.500), (0, 1.500)], r=[0, .07, .07, 0], tile="glass_tail", depth=-.017)
    # doors
    c.gap("sd", [(3.080, 1.035), (3.110, .90), (3.110, .60), (2.985, .475)])
    c.gap("sd", [(2.715, 1.640), (2.090, 1.640), (2.090, .345), (2.120, .300), (2.425, .300)])
    c.gap("sd", [(3.110, .860), (2.090, .860)], w=.010, col=(.55, .55, .55))
    lim = {.460: [(0, 2)], .575: [(0, 2)], .620: [(0, 2)], .760: [(0, 2)], .900: [(0, 2)], .990: [(0, 2)]}
    c.skin(cols=(2.5,), limits=lim)
    c.soft_box(.815, 1.215, 2.955, .125, .215, .085, .028, "handle")
    c.pair(.690, .780, 1.130, 1.165, 2.940, 2.975, "handle", skip="LR")
    c.handle(2.205, .965, .13, .038)
    c.wiper(-.40, 1.060, .05, 1.100)
    c.wiper(.05, 1.060, .48, 1.100)
    # the load bed: subframe, floor, three drop sides with a pressed line and a black top rail
    W, y0, y1, a0, a1 = .7375, .682, .965, .045, 1.965
    dk, rib = (.42, .42, .42), (.80, .80, .80)

    bands = ((y0, y0 + .014, dk), (y0 + .014, .772, WHITE3), (.772, .784, rib), (.784, .900, WHITE3), (.900, .912, rib), (.912, y1 - .022, WHITE3))

    def side(xo, xi, sg):
        # outer face in bands (no overlay): gap under the board, the board, a pressed step, the board, the rail
        for ya, yb, col in bands:
            c.poly([(xo * sg, ya, a1), (xo * sg, ya, a0), (xo * sg, yb, a0), (xo * sg, yb, a1)], None, None, col, out=(sg, 0, 0))
        P = [(xi * sg, y0, a0 + .03), (xi * sg, y0, a1 - .03), (xi * sg, y1 - .022, a1 - .03), (xi * sg, y1 - .022, a0 + .03)]
        c.poly(P, None, None, (.9, .9, .9), out=(-sg, 0, 0))
    for sg in (1, -1):
        side(W, W - .035, sg)
    c.pair(W - .040, W + .004, y1 - .022, y1 + .006, a0 - .004, a1, "rubber", skip="")
    for ya, yb, col in bands:
        c.poly([(-W, ya, a0), (-W, yb, a0), (W, yb, a0), (W, ya, a0)], None, None, col, out=(0, 0, -1))
    c.poly([(W - .035, y0, a0 + .03), (W - .035, y1 - .022, a0 + .03), (-W + .035, y1 - .022, a0 + .03), (-W + .035, y0, a0 + .03)], None, None, (.9, .9, .9), out=(0, 0, 1))
    c.box(-W + .040, W - .040, y1 - .022, y1 + .006, a0 - .004, a0 + .036, "rubber", skip="RL")
    c.poly([(-W + .035, y0, a1 - .03), (-W + .035, y1, a1 - .03), (W - .035, y1, a1 - .03), (W - .035, y0, a1 - .03)], None, None, (.85, .85, .85), out=(0, 0, -1))
    c.poly([(-W + .035, y1, a1 - .03), (-W + .035, y1, a1), (W - .035, y1, a1), (W - .035, y1, a1 - .03)], None, None, out=(0, 1, 0))
    c.poly([(-W + .035, y0 + .004, a1 - .03), (W - .035, y0 + .004, a1 - .03), (W - .035, y0 + .004, a0 + .03), (-W + .035, y0 + .004, a0 + .03)], "bed", [(1, 0), (1, 1), (0, 1), (0, 0)], out=(0, 1, 0))
    c.poly([(-W, y0, a0), (W, y0, a0), (W, y0, a1), (-W, y0, a1)], "chassis", out=(0, -1, 0))
    c.poly([(-W, y0, a1), (W, y0, a1), (W, y1 - .022, a1), (-W, y1 - .022, a1)], None, out=(0, 0, 1))
    # subframe rail under the boards, and the rear panel with its lamps
    c.pair(W - .055, W - .020, .585, y0, ar + .36, a1, None, skip="TL")
    c.pair(W - .055, W - .020, .585, y0, a0 + .035, ar - .36, None, skip="TL")
    xs = [-W + .02, -.665, -.500, -.300, .300, .500, .665, W - .02]
    ys = [.490, .520, .628, y0]
    ap = a0 + .012
    for i in range(7):
        for j in range(3):
            lamp, mid = (i in (1, 5) and j == 1), i == 3
            tile = "tail_carry" if lamp else ("chassis" if mid else None)
            P = [(xs[i], ys[j], ap), (xs[i], ys[j + 1], ap), (xs[i + 1], ys[j + 1], ap), (xs[i + 1], ys[j], ap)]
            c.poly(P, tile, [(0, 0), (0, 1), (1, 1), (1, 0)], out=(0, 0, -1))
    c.poly([(-W + .02, .490, ap), (W - .02, .490, ap), (W - .02, .490, ap + .04), (-W + .02, .490, ap + .04)], "chassis", out=(0, -1, 0))
    c.box(-.66, .66, .380, .420, .002, .042, "steel")
    c.pair(.40, .44, .420, .490, .010, .034, "steel", skip="TB")
    # underneath
    c.box(-.36, .36, .330, .655, a0 + .10, 2.02, "chassis", skip="T")
    c.pair(.40, .665, .300, .560, 1.300, 1.780, "chassis", skip="")
    c.box(-.56, .56, .215, .300, ar - .05, ar + .05, "chassis", skip="")
    c.pair(.490, .700, .165, .600, ar - .375, ar - .355, "rubber", skip="")
    # headboard frame behind the cab, the hoops and the canvas
    yt = 1.760
    posts = [a0 + .045, .690, 1.310, a1 - .040]
    for a in posts:
        for sg in (1, -1):
            c.bar((sg * .690, y1, a), (sg * .690, yt, a), .034, "post")
    for sg in (1, -1):
        c.bar((sg * .690, 1.240, posts[0]), (sg * .690, 1.240, posts[-1]), .026, "post")
    for x in (-.24, .24):
        c.bar((x, y1, a1 - .040), (x, yt, a1 - .040), .028, "post")
    c.bar((-.690, 1.240, a1 - .040), (.690, 1.240, a1 - .040), .026, "post")
    prof = [(.752, 1.625), (.752, 1.765), (.725, 1.835), (.640, 1.895), (.480, 1.938), (.250, 1.963), (0, 1.972)]
    out = prof + [(-x, y) for x, y in prof[-2::-1]]
    t = .034
    aa, ab = a0 - .035, a1 + .02
    dn = []
    for i in range(len(out)):
        p, q = out[max(0, i - 1)], out[min(len(out) - 1, i + 1)]
        d = norm((q[0] - p[0], q[1] - p[1], 0))
        dn.append((d[1], -d[0]))
    dn = [(n[0], n[1]) if (n[0] * p[0] + n[1] * (p[1] - 1.5)) > 0 else (-n[0], -n[1]) for n, p in zip(dn, out)]
    dn[0], dn[-1] = (1, 0), (-1, 0)
    inn = [(p[0] - n[0] * t, p[1] - n[1] * t) for p, n in zip(out, dn)]
    cum = [0]
    for i in range(1, len(out)):
        cum.append(cum[-1] + math.hypot(out[i][0] - out[i - 1][0], out[i][1] - out[i - 1][1]))
    for i in range(len(out) - 1):
        n0, n1 = (dn[i][0], dn[i][1], 0), (dn[i + 1][0], dn[i + 1][1], 0)
        f0, f1 = cum[i] / cum[-1], cum[i + 1] / cum[-1]
        c.poly([(*out[i], ab), (*out[i], aa), (*out[i + 1], aa), (*out[i + 1], ab)], "tarp", [(1, f0), (0, f0), (0, f1), (1, f1)], N=[n0, n0, n1, n1], out=n0)
        m0, m1 = tuple(-x for x in n0), tuple(-x for x in n1)
        c.poly([(*inn[i], aa), (*inn[i], ab), (*inn[i + 1], ab), (*inn[i + 1], aa)], "tarpdark", N=[m0, m0, m1, m1], out=m0)
        c.poly([(*out[i], aa), (*inn[i], aa), (*inn[i + 1], aa), (*out[i + 1], aa)], "tarpdark", out=(0, 0, -1))
        c.poly([(*inn[i], ab), (*out[i], ab), (*out[i + 1], ab), (*inn[i + 1], ab)], "tarpdark", out=(0, 0, 1))
    for i in (0, -1):
        P = [(*out[i], aa), (*out[i], ab), (*inn[i], ab), (*inn[i], aa)]
        c.poly(P, "tarpdark", out=(0, -1, 0))
    c.four(af, ar, r, .150, .722, "wheel_carry", .63, .030, n=18)
    return c


def ybs(uv):
    """the Korean city bus that YBS runs most. 10990 x 2490 x 3000 (3200 over the air-con), wheelbase 5400, 11R22.5: r 0.525.
    Doors on the right (Myanmar drives on the right)"""
    L = 10.99
    rows = [
        (0.350, 1.165, -.130, .110, .07, .22, .20, .02, .17, .16),
        (0.395, 1.213, -.045, .035),
        (0.500, 1.235, -.008, .005),
        (0.660, 1.243, .000, .000),
        (0.795, 1.245, -.004, .002),
        (0.832, 1.245, -.034, .024),
        (1.100, 1.245, -.040, .026),
        (1.360, 1.245, -.048, .029, .07, .20, .18),
        (1.420, 1.245, -.052, .030, .07, .19, .17),
        (2.000, 1.237, -.092, .044),
        (2.440, 1.222, -.134, .062, .07, .18, .17),
        (2.690, 1.205, -.172, .086, .07, .18, .17, .02, .17, .17),
        (2.800, 1.180, -.212, .118, .08, .20, .20, .02, .20, .20),
        (2.885, 1.120, -.290, .180, .08, .25, .25, .02, .24, .24),
        (2.935, 1.025, -.400, .275, .08, .30, .30, .02, .30, .30),
        (2.952, .900, -.540, .400, .08, .34, .36, .02, .34, .34)]
    c = Vehicle("D_ybs", L, rows, crown=0.048, arch=(0.0, 5.5, 5.5), taper=(0.02, 0.01), uv=uv)
    c.roof_tile = "cream"
    r, af, ar = 0.525, L - 2.55, 3.04
    c.wheel_arch(af, r, gap=0.075, lip=0.018, lipw=0.09, n=16, inner=.42)
    c.wheel_arch(ar, r, gap=0.075, lip=0.018, lipw=0.09, n=16, inner=.62)
    # front
    c.shape("fr", [(0, .555), (.190, .555), (.190, .705), (0, .705)], tile="plate", depth=.012)
    c.shape("fr", [(.720, .530), (.880, .530), (.880, .625), (.720, .625)], r=.02, n=2, tile="amber", depth=-.012, wall="housing")
    c.shape(["fr", "fr", "sd", "sd", "fr"], [(0, .350), (.9, .350), (L - .330, .350), (L - .330, .832), (0, .832)], tile="greybump", side=1)
    c.shape(["fr", "fr", "sd", "sd", "fr"], [(0, .350), (.9, .350), (L - .600, .350), (L - .600, .832), (0, .832)], tile="greybump", side=-1)
    c.shape(["fr", "sd", "sd", "fr"], [(.640, .880), (L - .235, .880), (L - .240, 1.095), (.640, 1.095)], r=.018, n=2, tile="head_bus", depth=-.014, wall="housing")
    c.gap(["fr", "sd"], [(0, 1.330), (L - .330, 1.330)], w=.016)
    c.shape("fr", [(0, 2.420), (.935, 2.420), (.905, 2.665), (0, 2.675)], r=[0, .03, .06, 0], n=2, tile="board", depth=-.018)
    c.shape("fr", [(0, 1.405), (1.080, 1.405), (1.045, 2.700), (0, 2.715)], r=[0, .09, .13, 0], n=4, tile="ws_bus", depth=-.018)
    # right side: folding front door, middle door, three window bays between and two behind
    for (d0, d1, sg) in ((L - .400, L - 1.430, 1), (4.86, 3.84, 1)):
        m = (d0 + d1) / 2
        c.shape("sd", [(d0, .420), (m + .001, .420), (m + .001, 2.420), (d0, 2.420)], tile="bus_door", depth=-.035, side=sg)
        c.shape("sd", [(m + .001, .420), (d1, .420), (d1, 2.420), (m + .001, 2.420)], tile="bus_door", depth=-.035, side=sg)
        c.shape("sd", [(d0, 2.452), (d1, 2.452), (d1, 2.600), (d0, 2.600)], tile="louvre", side=sg)
    bays_r = [(9.450, 7.990), (7.930, 6.470), (6.410, 4.950), (3.740, 2.120), (2.060, .440)]
    bays_l = [(9.150, 7.720), (7.660, 6.230), (6.170, 4.740), (4.680, 3.250), (3.190, 1.760), (1.700, .440)]
    for sg, bays in ((1, bays_r), (-1, bays_l)):
        for a0, a1 in bays:
            c.shape("sd", [(a0, 1.400), (a1, 1.400), (a1, 2.420), (a0, 2.420)], r=.03, n=1, tile="bus_bay", depth=-.018, side=sg)
        # the black band the bays sit in (the posts between them)
    c.shape("sd", [(9.490, 1.372), (4.910, 1.372), (4.910, 2.448), (9.490, 2.448)], tile="rubber", side=1)
    c.shape("sd", [(3.790, 1.372), (.400, 1.372), (.400, 2.448), (3.790, 2.448)], tile="rubber", side=1)
    c.shape("sd", [(9.190, 1.372), (.400, 1.372), (.400, 2.448), (9.190, 2.448)], tile="rubber", side=-1)
    c.shape("sd", [(L - .440, 1.170), (L - 1.640, 1.300), (L - 1.640, 2.420), (L - .520, 2.420)], r=[.06, .06, .05, .08], n=2, tile="bus_driver", depth=-.018, side=-1)
    # cream roof band, a rub rail, flaps and vents
    c.shape(["sd", "sd", "re", "re", "sd"], [(L - .640, 2.640), (.330, 2.640), (0, 2.640), (0, 2.96), (L - .960, 2.96)], tile="cream")
    c.gap("sd", [(L - 1.47, 1.130), (4.90, 1.130)], w=.022, side=1, col=(.30, .30, .30))
    c.gap("sd", [(3.80, 1.215), (.330, 1.215)], w=.022, side=1, col=(.30, .30, .30))
    c.gap("sd", [(L - .640, 1.215), (.330, 1.215)], w=.022, side=-1, col=(.30, .30, .30))
    for a in (7.75, 6.75, 5.75, 4.75):
        c.gap("sd", [(a, .400), (a, 1.120)], w=.014, side=(-1 if a < 4.9 else None))
    c.shape("sd", [(1.450, .640), (.560, .640), (.560, 1.100), (1.450, 1.100)], r=.02, n=1, tile="louvre", depth=-.018)
    # rear
    c.shape(["re", "sd", "sd", "re"], [(0, .350), (.330, .350), (.330, .832), (0, .832)], tile="greybump")
    c.shape(["re", "sd", "sd", "re"], [(1.000, .900), (.205, .900), (.210, 1.400), (1.000, 1.400)], r=.02, n=2, tile="tail_bus", depth=-.012, wall="housing")
    c.shape("re", [(0, 1.640), (.920, 1.640), (.880, 2.400), (0, 2.400)], r=[0, .09, .10, 0], tile="glass_tail", depth=-.018)
    c.shape("re", [(0, 1.130), (.780, 1.130), (.780, 1.420), (0, 1.420)], r=[0, .02, .02, 0], n=1, tile="louvre", depth=-.018)
    c.shape("re", [(0, .845), (.290, .845), (.290, 1.080), (0, 1.080)], r=[0, .02, .02, 0], n=1, col=(.86, .86, .86), depth=-.016, wall="paint")
    c.gap("re", [(.900, .845), (.900, 1.500), (0, 1.500)], w=.014)
    ends = [(0, 2), (3, 5)]
    lim = {.660: ends, .795: ends, .832: ends, 1.100: ends, 1.360: ends, 1.420: ends}
    c.skin(cols=(2.2, 2.4, 2.6, 2.8), limits=lim)
    # air-con on the roof, a hatch, mirrors on arms, wipers
    y = 2.955
    c.box(-.80, .80, y, 3.105, 5.35, 9.25, "cream", skip="BT", tiles={"R": "ac_side", "L": "ac_side"})
    c.box(-.80, .80, 3.105, 3.200, 5.35, 9.25, "cream", skip="B", top=(.13, .20))
    c.box(-.42, .42, y + .01, 3.075, 2.10, 2.95, "cream", skip="B", top=(.05, .05))
    c.soft_box(1.350, 2.020, L - .185, .180, .370, .115, .035, "handle")
    for sg in (1, -1):
        c.bar((sg * 1.165, 2.360, L - .300), (sg * 1.350, 2.330, L - .185), .030, "handle")
        c.bar((sg * 1.350, 2.330, L - .185), (sg * 1.350, 2.200, L - .185), .030, "handle")
    c.wiper(-.55, 1.440, -.12, 1.850, lift=.026, t=.020)
    c.wiper(.12, 1.440, .55, 1.850, lift=.026, t=.020)
    c.four(af, ar, r, .285, 1.215, "wheel_bus", .575, .050, n=22, dish_r=.165, wr=.56)
    return c


# ================================================================ glb
def weld(g):
    idx, seen, out = [], {}, ([], [], [], [])
    for i in range(len(g.P)):
        k = tuple(round(v, 5) for v in g.P[i]) + tuple(round(v, 3) for v in g.N[i]) + tuple(round(v, 5) for v in g.T[i]) + tuple(round(v, 3) for v in g.C[i])
        if k not in seen:
            seen[k] = len(out[0])
            for q, src in zip(out, (g.P, g.N, g.T, g.C)):
                q.append(src[i])
        idx.append(seen[k])
    return idx, out


def write_glb(path, cars, step=14.0):
    buf = bytearray()
    views, accs, meshes, nodes, roots = [], [], [], [], []

    def view(data, target=None):
        while len(buf) % 4:
            buf.append(0)
        v = {"buffer": 0, "byteOffset": len(buf), "byteLength": len(data)}
        if target:
            v["target"] = target
        views.append(v)
        buf.extend(data)
        return len(views) - 1

    def acc(vals, n, minmax=False):
        a = {"bufferView": view(struct.pack("<%df" % (len(vals) * n), *[x for v in vals for x in v]), 34962), "componentType": 5126,
             "count": len(vals), "type": {2: "VEC2", 3: "VEC3", 4: "VEC4"}[n]}
        if minmax:
            a["min"] = [min(v[i] for v in vals) for i in range(n)]
            a["max"] = [max(v[i] for v in vals) for i in range(n)]
        accs.append(a)
        return len(accs) - 1

    def mesh(name, g, mat):
        idx, (P, N, T, C) = weld(g)
        at = {"POSITION": acc(P, 3, True), "NORMAL": acc(N, 3), "COLOR_0": acc([tuple(c) + (1.0,) for c in C], 4)}
        if mat:
            at["TEXCOORD_0"] = acc(T, 2)
        accs.append({"bufferView": view(struct.pack("<%dH" % len(idx), *idx), 34963), "componentType": 5123, "count": len(idx), "type": "SCALAR"})
        meshes.append({"name": name, "primitives": [{"attributes": at, "indices": len(accs) - 1, "material": mat}]})
        return len(meshes) - 1

    for i, c in enumerate(cars):
        kids = []
        for part, g, mat in (("Body", c.body, 0), ("Detail", c.detail, 1)):
            nodes.append({"name": part, "mesh": mesh(part, g, mat)})
            kids.append(len(nodes) - 1)
        for q, (g, hub) in c.wheels.items():
            nodes.append({"name": q, "mesh": mesh(q, g, 1), "translation": list(hub)})
            kids.append(len(nodes) - 1)
        nodes.append({"name": "Traffic_" + c.name, "children": kids, "translation": [i * step, 0, 0]})
        roots.append(len(nodes) - 1)
    png = open(ATLAS, "rb").read()
    img = view(png)
    while len(buf) % 4:
        buf.append(0)
    out = {"asset": {"version": "2.0", "generator": "CityLegends traffic_cars/build.py"}, "scene": 0, "scenes": [{"nodes": roots}], "nodes": nodes,
           "meshes": meshes, "accessors": accs, "bufferViews": views, "buffers": [{"byteLength": len(buf)}],
           "images": [{"name": "traffic_atlas", "bufferView": img, "mimeType": "image/png"}], "samplers": [{"wrapS": 33071, "wrapT": 33071}],
           "textures": [{"source": 0, "sampler": 0}],
           "materials": [{"name": "Paint", "pbrMetallicRoughness": {"baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0, "roughnessFactor": 0.45}},
                         {"name": "Atlas", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0, "roughnessFactor": 0.45}}]}
    js = json.dumps(out).encode()
    js += b" " * (-len(js) % 4)
    open(path, "wb").write(struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(js) + 8 + len(buf)) + struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(buf), b"BIN\0") + bytes(buf))


def build_meshes(only=None):
    uv = {k: tuple(v) for k, v in json.load(open(ATLAS_JSON)).items()}
    cars = []
    for f in (probox, hiace, carry, ybs):
        c = f(uv)
        c.shade(reach=0.55 if c.L < 6 else 0.8)
        n = c.body.count() + c.detail.count() + sum(g.count() for g, _ in c.wheels.values())
        print("BUILT", c.name, "tris", n, "body", c.body.count(), "detail", c.detail.count(), "wheel", c.wheels["FL"][0].count(), flush=True)
        write_glb(os.path.join(OUT, "Traffic_%s.glb" % c.name), [c])
        cars.append(c)
    write_glb(os.path.join(OUT, "traffic_cars.glb"), cars)


# ================================================================ checks on the exported file (plain Python)
def read_glb(path):
    b = open(path, "rb").read()
    o, J, B = 12, None, None
    while o < len(b):
        n, t = struct.unpack_from("<II", b, o)
        if t == 0x4E4F534A:
            J = json.loads(b[o + 8:o + 8 + n])
        else:
            B = b[o + 8:o + 8 + n]
        o += 8 + n

    def acc(i):
        a = J["accessors"][i]
        v = J["bufferViews"][a["bufferView"]]
        f, s = {5126: ("f", 4), 5123: ("H", 2), 5125: ("I", 4), 5121: ("B", 1)}[a["componentType"]]
        n = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
        d = struct.unpack_from("<%d%s" % (n * a["count"], f), B, v.get("byteOffset", 0) + a.get("byteOffset", 0))
        return d if n == 1 else [d[i:i + n] for i in range(0, len(d), n)]
    cars = {}
    for r in J["scenes"][0]["nodes"]:
        g = J["nodes"][r]
        parts = {}
        for k in g["children"]:
            nd = J["nodes"][k]
            t = nd.get("translation", [0, 0, 0])
            p = J["meshes"][nd["mesh"]]["primitives"][0]
            P = [tuple(q[i] + t[i] for i in range(3)) for q in acc(p["attributes"]["POSITION"])]
            I = acc(p["indices"]) if "indices" in p else range(len(P))
            parts[nd["name"]] = dict(P=P, I=list(I), N=acc(p["attributes"]["NORMAL"]), hub=t, C=acc(p["attributes"]["COLOR_0"]),
                                     T=acc(p["attributes"]["TEXCOORD_0"]) if "TEXCOORD_0" in p["attributes"] else None)
        cars[g["name"]] = parts
    return cars


def box_of(parts):
    A = [p for q in parts.values() for p in q["P"]]
    return [min(p[i] for p in A) for i in range(3)], [max(p[i] for p in A) for i in range(3)]


def check():
    sys.path.insert(0, os.path.join(ROOT, "tools", "yangon", "city"))
    from flicker_check import check as flicker
    new, old = read_glb(os.path.join(OUT, "traffic_cars.glb")), read_glb(OLD_GLB)
    rep = {}
    for name, parts in new.items():
        key = name.replace("Traffic_", "")
        lo, hi = box_of(parts)
        k = STUDS[key] / (hi[2] - lo[2])  # (TrafficBodies: ScaleTo by the box's length)
        items, wrong, where, tris = [], 0, [], {}
        for pn, q in parts.items():
            tris[pn] = len(q["I"]) // 3
            for t in range(0, len(q["I"]), 3):
                i = q["I"][t:t + 3]
                P = [q["P"][j] for j in i]
                items.append((tuple(tuple(v * k for v in p) for p in P), (pn, t)))
                fn = norm(cross(sub(P[1], P[0]), sub(P[2], P[0])))
                # (a face under 0.1 square cm is a sliver on a straight edge: nothing to see)
                if math.sqrt(sum(v * v for v in cross(sub(P[1], P[0]), sub(P[2], P[0])))) > 2e-5 and any(sum(fn[a] * q["N"][j][a] for a in range(3)) < 0.0 for j in i):
                    wrong += 1
                    where.append((pn, [round(sum(p[a] for p in P) / 3, 2) for a in range(3)]))
        bad, tt = flicker(items)
        worst = sorted(((round(a, 4), round(g, 3), tt[i][1], tt[j][1], [round(v / k, 3) for v in tt[i][0][0]]) for i, j, g, a in bad), reverse=True)[:12]
        # the rear plate ray of TrafficBodies.rearPlate: from behind, on the middle, at these parts of the box height
        H, hit = hi[1] - lo[1], None
        plate = []
        for q in (0.3, 0.36, 0.24, 0.42):
            y, best = lo[1] + H * q, None
            for pn, m in parts.items():
                for t in range(0, len(m["I"]), 3):
                    A, B, C = (m["P"][j] for j in m["I"][t:t + 3])
                    n3 = cross(sub(B, A), sub(C, A))
                    if n3[2] <= 1e-9:  # (culled from behind: rear faces look to +Z in the file)
                        continue
                    z = A[2] - (n3[0] * (0 - A[0]) + n3[1] * (y - A[1])) / n3[2]
                    pnt = (1e-5, y, z)
                    if all(cross(sub(b, a), sub(pnt, a))[2] >= -1e-9 for a, b in ((A, B), (B, C), (C, A))) and (best is None or z > best[0]):
                        best = (z, norm(n3)[2], pn)
            ok = best and best[1] > 0.6
            plate.append((q, round(y, 3), best and round(best[1], 2), best and best[2], bool(ok)))
            if ok and hit is None:
                hit = (q, round(y, 3))
        # traffic meshes get box collision (TrafficLOD tidy): then the ray stops at the rearmost box, not at the panel
        want = {"A_probox": .665, "C_hiace": .740, "H_carry": .592, "D_ybs": .9625}[key]  # the real plate's middle, metres
        deep = None
        for pn, m in parts.items():
            for t in range(0, len(m["I"]), 3):
                A, B, C = (m["P"][j] for j in m["I"][t:t + 3])
                n3 = cross(sub(B, A), sub(C, A))
                if n3[2] > 1e-9:
                    z = A[2] - (n3[0] * (0 - A[0]) + n3[1] * (want - A[1])) / n3[2]
                    pnt = (1e-5, want, z)
                    if all(cross(sub(b, a), sub(pnt, a))[2] >= -1e-9 for a, b in ((A, B), (B, C), (C, A))) and (deep is None or z > deep):
                        deep = z
        spot = dict(box=[round(lo[1] + H * .3, 3), round(max(max(p[2] for p in q["P"]) for q in parts.values()) + .06 / k, 3)], PlateK=round((want - lo[1]) / H, 3), PlateIn=round((hi[2] - deep) / (hi[2] - lo[2]), 4), best=[want, round(deep + .06 / k, 3)])
        ol, oh = box_of(old[name])
        rep[key] = dict(tris=sum(tris.values()), parts=tris, budget=BUDGET[key], size=[round(hi[i] - lo[i], 3) for i in range(3)], low=[round(v, 3) for v in lo], old_size=[round(oh[i] - ol[i], 3) for i in range(3)],
                        flicker_pairs=len(bad), flicker=worst, inside_out=wrong, plate_first=hit, plate=spot, plate_rays=plate, verts=sum(len(q["P"]) for q in parts.values()),
                        hubs={w: [round(v, 3) for v in parts[w]["hub"]] for w in ("FL", "FR", "RL", "RR")})
        r = rep[key]
        print("\n%s  tris %d / %d  verts %d  %s" % (key, r["tris"], r["budget"], r["verts"], tris))
        print("  size", r["size"], "old", r["old_size"], " flicker pairs", len(bad), " faces against their normal", wrong)
        print("  plate", spot)
        for w in worst:
            print("   flicker", w)
        if where:
            print("   wrong way:", where[:14])
    json.dump(rep, open(os.path.join(WORK, "report.json"), "w"), indent=1)
    return rep


# ================================================================ renders (Blender, back faces culled as in Roblox)
PAINT = {"A_probox": (236, 237, 238), "C_hiace": (236, 237, 238), "H_carry": (236, 237, 238), "D_ybs": (236, 186, 30)}


def render(views):
    import bpy
    from mathutils import Vector
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.eevee.taa_render_samples = 24
    sc.eevee.use_gtao = False
    sc.eevee.use_soft_shadows = True
    sc.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    nt = w.node_tree
    bg = next(n for n in nt.nodes if n.type == "BACKGROUND")
    tc, mp, rmp = nt.nodes.new("ShaderNodeTexCoord"), nt.nodes.new("ShaderNodeSeparateXYZ"), nt.nodes.new("ShaderNodeValToRGB")
    nt.links.new(tc.outputs["Generated"], mp.inputs[0])
    nt.links.new(mp.outputs[2], rmp.inputs[0])
    nt.links.new(rmp.outputs[0], bg.inputs[0])
    e = rmp.color_ramp.elements
    e[0].position, e[0].color = 0.0, (.20, .20, .20, 1)
    e[1].position, e[1].color = 0.55, (.36, .52, .74, 1)
    m = rmp.color_ramp.elements.new(0.03)
    m.color = (.62, .68, .74, 1)
    bg.inputs[1].default_value = 0.62
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy, sun.data.angle = 2.0, 0.03
    sun.data.shadow_cascade_max_distance = 80
    sun.rotation_euler = (math.radians(42), math.radians(0), math.radians(112))
    sc.collection.objects.link(sun)
    gm = bpy.data.meshes.new("g")
    gm.from_pydata([(-300, -300, 0), (300, -300, 0), (300, 300, 0), (-300, 300, 0)], [], [(0, 1, 2, 3)])
    go = bpy.data.objects.new("ground", gm)
    mt = bpy.data.materials.new("ground")
    mt.use_nodes = True
    b = next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value, b.inputs["Roughness"].default_value = (.12, .12, .125, 1), 0.95
    gm.materials.append(mt)
    sc.collection.objects.link(go)

    def lin(c):
        c /= 255
        return c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4

    def load(path, tag):
        img = None
        data, out = read_glb(path), {}
        for name, parts in data.items():
            key = name.replace("Traffic_", "")
            lo, hi = box_of(parts)
            k = STUDS[key] / (hi[2] - lo[2])
            obs = []
            for pn, q in parts.items():
                me = bpy.data.meshes.new(tag + key + pn)
                me.from_pydata([(p[0] * k, -p[2] * k, p[1] * k) for p in q["P"]], [], [tuple(q["I"][i:i + 3]) for i in range(0, len(q["I"]), 3)])
                me.use_auto_smooth = True
                me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
                loops = [l.vertex_index for l in me.loops]
                me.normals_split_custom_set([(q["N"][i][0], -q["N"][i][2], q["N"][i][1]) for i in loops])
                ca = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
                tint = tuple(lin(v) for v in PAINT[key]) if pn == "Body" else (1, 1, 1)
                for li, i in enumerate(loops):
                    ca.data[li].color = [lin(q["C"][i][c] * 255) * tint[c] for c in range(3)] + [1]
                mat = bpy.data.materials.new(tag + key + pn)
                mat.use_nodes = True
                mat.use_backface_culling = tag == "new"  # (the old set's end faces look inwards: drawn from both sides here, or it would be hollow)
                mat.shadow_method = "OPAQUE"
                nn = mat.node_tree
                bs = next(n for n in nn.nodes if n.type == "BSDF_PRINCIPLED")
                at = nn.nodes.new("ShaderNodeVertexColor")
                at.layer_name = "Col"
                bs.inputs["Roughness"].default_value = 0.30 if pn == "Body" else 0.42
                if q["T"] and tag == "new":
                    uvl = me.uv_layers.new(name="UV")
                    for li, i in enumerate(loops):
                        uvl.data[li].uv = (q["T"][i][0], 1 - q["T"][i][1])
                    img = img or bpy.data.images.load(ATLAS)
                    tx = nn.nodes.new("ShaderNodeTexImage")
                    tx.image = img
                    mx = nn.nodes.new("ShaderNodeMixRGB")
                    mx.blend_type = "MULTIPLY"
                    mx.inputs[0].default_value = 1
                    nn.links.new(tx.outputs[0], mx.inputs[1])
                    nn.links.new(at.outputs[0], mx.inputs[2])
                    nn.links.new(mx.outputs[0], bs.inputs["Base Color"])
                else:
                    nn.links.new(at.outputs[0], bs.inputs["Base Color"])
                me.materials.append(mat)
                o = bpy.data.objects.new(tag + key + pn, me)
                sc.collection.objects.link(o)
                obs.append(o)
            out[key] = (obs, [v * k for v in (hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1])])
        return out
    sets = {"new": load(os.path.join(OUT, "traffic_cars.glb"), "new")}
    if any(v.get("set") == "old" for v in views):
        sets["old"] = load(OLD_GLB, "old")
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.clip_end = 1000
    for v in views:
        for s in sets.values():
            for obs, _ in s.values():
                for o in obs:
                    o.hide_render = True
        for o in [o for o in bpy.data.objects if o.name.startswith("plate")]:
            bpy.data.objects.remove(o)
        if v.get("plate"):  # the plate as the game puts it on (1.07 x 0.49 studs)
            kk, (py, pz) = v["plate"]
            for nm, w, hh, dz, col in (("plate0", .535, .245, 0, (.8, .8, .8)), ("plate1", .50, .21, .004, (.02, .02, .02))):
                pm = bpy.data.meshes.new(nm)
                pm.from_pydata([(-w, -pz * kk - dz, py * kk - hh), (w, -pz * kk - dz, py * kk - hh), (w, -pz * kk - dz, py * kk + hh), (-w, -pz * kk - dz, py * kk + hh)], [], [(0, 1, 2, 3)])
                mm = bpy.data.materials.new(nm)
                mm.diffuse_color = (*col, 1)
                mm.use_nodes = True
                next(n for n in mm.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (*col, 1)
                pm.materials.append(mm)
                sc.collection.objects.link(bpy.data.objects.new(nm, pm))
        for (st, key, x, y, yaw) in v["show"]:
            for o in sets[st][key][0]:
                o.hide_render = False
                o.location = (x, y, 0)
                o.rotation_euler = (0, 0, math.radians(yaw))
        sc.render.resolution_x, sc.render.resolution_y = v["res"]
        cam.data.type = "ORTHO" if "ortho" in v else "PERSP"
        if "ortho" in v:
            cam.data.sensor_fit = "AUTO"
            cam.data.ortho_scale = v["ortho"]
        else:
            cam.data.sensor_fit = "VERTICAL"
            cam.data.angle = math.radians(v.get("fov", 70))
        cam.location = v["cam"]
        cam.rotation_euler = (Vector(v["look"]) - Vector(v["cam"])).to_track_quat("-Z", "Y").to_euler()
        sc.render.image_settings.file_format = "PNG"
        sc.render.filepath = os.path.join(WORK, v["name"] + ".png")
        bpy.ops.render.render(write_still=True)
        print("RENDER", v["name"], flush=True)


def view_list(which=None):
    """Blender axes: car front = +Y, right = +X, up Z; studs"""
    V = []
    dims = {k: STUDS[k] for k in STUDS}
    for key, L in dims.items():
        d = L * (1.0 if L < 20 else 0.92)
        h = 5.2 if L < 20 else 8.5
        z = {"A_probox": 2.2, "C_hiace": 2.9, "H_carry": 2.98, "D_ybs": 4.4}[key]
        for st in ("new", "old"):
            sh = [(st, key, 0, 0, 0)]
            V.append(dict(name=f"{st}_{key}_front34", set=st, show=sh, cam=(d * .72, d * .92, h), look=(0, 0, z * .9), res=(960, 600), fov=40))
            V.append(dict(name=f"{st}_{key}_rear34", set=st, show=sh, cam=(d * .72, -d * .92, h), look=(0, 0, z * .9), res=(960, 600), fov=40))
            V.append(dict(name=f"{st}_{key}_side", set=st, show=sh, cam=(60, 0, z), look=(0, 0, z), res=(960, 480), ortho=max(L * 1.08, z * 4.25)))
        sh = [("new", key, 0, 0, 0)]
        V.append(dict(name=f"new_{key}_left34", set="new", show=sh, cam=(-d * .80, d * .84, h), look=(0, 0, z * .9), res=(960, 600), fov=40))
        V.append(dict(name=f"new_{key}_front", set="new", show=sh, cam=(0, 80, z), look=(0, 0, z), res=(600, 600), ortho=8.2 if L < 20 else 11))
        V.append(dict(name=f"new_{key}_back", set="new", show=sh, cam=(0, -80, z), look=(0, 0, z), res=(600, 600), ortho=8.2 if L < 20 else 11))
        c = L * .42  # close-ups: this is where a cheap edge shows
        for n, a, b in (("closefront", (c * .55, L / 2 + c * .75, 3.6), (0.6, L / 2 - 1.4, 1.9)), ("closerear", (c * .55, -L / 2 - c * .75, 3.6), (0.6, -L / 2 + 1.4, 2.2)),
                        ("closeside", (c * 1.15, 0, 3.2), (0, 0, 2.4)), ("above", (5.5, L * .55, z * 2 + L * .42), (0, 0, z * 1.4))):
            V.append(dict(name=f"new_{key}_{n}", set="new", show=sh, cam=a, look=b, res=(1100, 760), fov=46))
        rep = os.path.join(WORK, "report.json")
        if os.path.exists(rep):
            q = json.load(open(rep))[key]
            for way in ("box", "best"):
                V.append(dict(name=f"new_{key}_plate_{way}", set="new", show=sh, cam=(4.5, -L / 2 - 7, 3.9), look=(0, -L / 2, 2.2), res=(900, 640), fov=44, plate=(L / q["size"][2], q["plate"][way])))
        for dist in (15, 30, 60):  # driver's eye (3.9 studs up), the game camera's 70 degrees
            for st in ("old", "new"):
                V.append(dict(name=f"{st}_{key}_drive{dist}", set=st, show=[(st, key, 0, 0, 0)], cam=(-6, -L / 2 - dist, 3.9), look=(0.5, 0, 2.6), res=(1280, 720), fov=70))
    x = 0
    show = []
    for key, wid in (("H_carry", 0), ("A_probox", 9), ("C_hiace", 9), ("D_ybs", 11)):
        x += wid
        show.append(("new", key, x, -STUDS[key] / 2, 0))
    V.append(dict(name="new_lineup", set="new", show=show, cam=(-9, 20, 7.5), look=(13, -6, 2.4), res=(1600, 800), fov=42))
    if which:
        V = [v for v in V if any(w in v["name"] for w in which)]
    return V


def contact_sheet():
    from PIL import Image, ImageDraw, ImageFont
    font = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 20)
    names = {"A_probox": "taxi wagon", "C_hiace": "van", "H_carry": "pickup", "D_ybs": "bus"}
    rep = json.load(open(os.path.join(WORK, "report.json")))
    W = 480
    S = Image.new("RGB", (W * 4, 40 + 4 * (300 + 30) + 30 + 300 + 30), (28, 29, 31))
    d = ImageDraw.Draw(S)
    y = 6
    d.text((10, y), "today (front) | new: front, rear, side", font=font, fill=(255, 255, 255))
    y = 40
    for key in STUDS:
        for i, n in enumerate(("old_%s_front34", "new_%s_front34", "new_%s_rear34", "new_%s_side")):
            im = Image.open(os.path.join(WORK, n % key + ".png")).convert("RGB")
            im = im.resize((W, int(im.height * W / im.width)), Image.LANCZOS)
            S.paste(im, (i * W, y + (300 - im.height) // 2))
        d.text((10, y + 302), "%s: %s triangles, 6 parts" % (names[key], format(rep[key]["tris"], ",")), font=font, fill=(255, 220, 120))
        y += 330
    d.text((10, y), "from a driver's seat, 15 / 30 / 60 studs (today above, new below), taxi and pickup", font=font, fill=(255, 255, 255))
    y += 30
    x = 0
    for key in ("A_probox", "H_carry"):
        for dist, crop in ((15, .42), (30, .24), (60, .13)):
            for j, st in enumerate(("old", "new")):
                im = Image.open(os.path.join(WORK, f"{st}_{key}_drive{dist}.png")).convert("RGB")
                w, h = im.size
                cw, ch = int(w * crop), int(w * crop * 150 / 320)
                cx, cy = int(w * .5), int(h * .5) + 10
                S.paste(im.crop((cx - cw // 2, cy - ch // 2, cx + cw // 2, cy + ch // 2)).resize((318, 148), Image.LANCZOS), (x, y + j * 150))
            x += 320
    p = os.path.join(WORK, "contact_sheet.jpg")
    S.save(p, quality=88)
    print("sheet", p, S.size, os.path.getsize(p) // 1024, "KB")


def copies_for_gate():
    """small front / side / back / three-quarter pictures beside each glb (the 3D gate looks for them there)"""
    from PIL import Image
    for key in STUDS:
        for a, b in (("front", "front"), ("side", "side"), ("back", "back"), ("front34", "threequarter")):
            im = Image.open(os.path.join(WORK, f"new_{key}_{a}.png")).convert("RGB")
            im.thumbnail((480, 480))
            im.save(os.path.join(OUT, f"{key}_{b}.jpg"), quality=85)


if __name__ == "__main__":
    try:
        import bpy
        IN_BLENDER = True
    except ImportError:
        IN_BLENDER = False
    if IN_BLENDER:
        a = sys.argv[sys.argv.index("--") + 1:]
        if a[0] == "mesh":
            build_meshes()
        else:
            render(view_list(a[1:]))
    else:
        a = sys.argv[1:]
        steps = [s for s in a if s in ("atlas", "mesh", "check", "render", "sheet")] or ["atlas", "mesh", "check", "render", "sheet"]
        only = [s for s in a if s not in steps]

        def blender(*k):
            p = subprocess.run([BLENDER, "-b", "--factory-startup", "--python-exit-code", "3", "--python", os.path.abspath(__file__), "--", *k], capture_output=True, text=True, errors="replace")
            print("\n".join(l for l in p.stdout.splitlines() if l.startswith(("BUILT", "RENDER"))))
            if p.returncode:
                print(p.stdout[-1500:], p.stderr[-3500:])
                sys.exit(1)
        if "atlas" in steps:
            make_atlas()
        if "mesh" in steps:
            blender("mesh")
        if "check" in steps:
            check()
        if "render" in steps:
            blender("render", *only)
        if "sheet" in steps:
            contact_sheet()
            copies_for_gate()
