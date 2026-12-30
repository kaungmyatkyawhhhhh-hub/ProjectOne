"""ch30_maps.py: where every picture sits in the City Hall atlases (1024 px). ORN rows: (y, height px); 49.2 px a stud, 20.8 studs wide"""
ROWS = {}
_y = 4
for _n, _h in (("frieze", 200), ("petal", 148), ("crown", 142), ("slab", 120), ("mould", 96), ("plinth", 130), ("hood", 64), ("lil", 64)):
    ROWS[_n] = (_y, _h); _y += _h + 6
PAN = dict(lat=(0, 0, 440, 850), scr=(450, 0, 110, 715), grl=(450, 725, 110, 110), lot=(570, 0, 240, 250), cof=(820, 0, 200, 200),
           bpa=(570, 260, 440, 190), bpb=(570, 460, 230, 190))
WIN = dict(up0=0, up1=1, up2=2, up3=3, lo0=4, lo1=5, lo2=6, lo3=7, lg0=8, lg1=9, gr0=10, gr1=11, nar=12, nor=13, door=14, hall=15)   # 4 x 4 cells


def orn(name, s0, s1):
    y, h = ROWS[name]; a, b = (y + h - 2) / 1024, (y + 2) / 1024
    return [(s0 / 20.8, a), (s1 / 20.8, a), (s1 / 20.8, b), (s0 / 20.8, b)]


def pan(name, fx=(0, 1), fy=(0, 1)):
    """fx, fy: part of the panel, fy counted from its foot"""
    x, y, w, h = PAN[name]; X = lambda f: (x + 2 + (w - 4) * f) / 1024; Y = lambda f: (y + h - 2 - (h - 4) * f) / 1024
    return [(X(fx[0]), Y(fy[0])), (X(fx[1]), Y(fy[0])), (X(fx[1]), Y(fy[1])), (X(fx[0]), Y(fy[1]))]


def win(name):
    i = WIN[name]; x, y = i % 4, i // 4; e = .004
    return [(x / 4 + e, (y + 1) / 4 - e), ((x + 1) / 4 - e, (y + 1) / 4 - e), ((x + 1) / 4 - e, y / 4 + e), (x / 4 + e, y / 4 + e)]
