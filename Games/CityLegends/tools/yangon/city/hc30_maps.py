"""hc30_maps.py: where every picture sits in the two High Court atlases (1024 px). ORN rows: (y, height px), 49.2 px a stud along, 20.8 studs wide.
Pictures by hc30_tex.py. PIC cells: x, y, w, h"""
ROWS = {}; _y = 4
for _n, _h in (("stripe", 377), ("dent", 92), ("bal", 122), ("garl", 104), ("cap", 104), ("tym", 122), ("small", 50)): ROWS[_n] = (_y, _h); _y += _h + 6
PIC = dict(clock=(0, 0, 384, 384), side1=(390, 0, 240, 330), court1=(636, 0, 240, 330), side2=(390, 336, 240, 220), court2=(636, 336, 240, 220), side0=(0, 390, 240, 320), porch=(882, 0, 140, 330), tym=(882, 336, 140, 50))
for _i, _n in enumerate(("casA", "casB", "casC", "tall", "tallO", "grd", "louv", "sq", "ver", "twin", "arch", "slim")): PIC[_n] = (246 + 128 * (_i % 6), 564 + 228 * (_i // 6), 122, 222)
PIC["lun"] = (0, 716, 240, 130); PIC["dark"] = (0, 852, 100, 100)


def orn(name, s0, s1):
    y, h = ROWS[name]; a, b = (y + h - 2) / 1024, (y + 2) / 1024
    return [(s0 / 20.8, a), (s1 / 20.8, a), (s1 / 20.8, b), (s0 / 20.8, b)]


def pic(name, fx=(0, 1), fy=(0, 1)):
    x, y, w, h = PIC[name]; X = lambda f: (x + 2 + (w - 4) * f) / 1024; Y = lambda f: (y + h - 2 - (h - 4) * f) / 1024
    return [(X(fx[0]), Y(fy[0])), (X(fx[1]), Y(fy[0])), (X(fx[1]), Y(fy[1])), (X(fx[0]), Y(fy[1]))]
