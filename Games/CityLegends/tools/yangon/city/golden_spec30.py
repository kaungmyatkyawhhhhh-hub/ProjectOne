"""golden_spec30.py: every wall of Golden City as floor strips (tower_panel30.py). Read off day_yankin_road (2020) and day_gc1 (2022)."""
F, PX = 9.6, 9.4
WALL, BAND, DARK, GLASS = (181, 163, 149), (219, 202, 190), (62, 60, 60), (120, 134, 144)
two = lambda u, w=4.6, y=2.8, h=4.4: ("two", u, w, y, h)
bay = lambda u, w=9: ("wide", u, w, 1.5, 7.4)
deep = lambda a, b: ("rect", a, b, 0, 8.6, DARK)
S = {}
front = [deep(23.5, 34), deep(36, 46.5), bay(8.7), two(18.8, 5.2), ("wide", 28.8, 8.6, 1.2, 6.6), ("wide", 41.2, 8.6, 1.2, 6.6), two(51.2, 5.2), bay(61.3)]
for i in range(3): S["F%d" % i] = (i, 0, 70, WALL, front)
slit = lambda u: ("two", u, 1.9, 2.4, 4.6)
for i in range(3): S["SS%d" % i] = (i, 70.5, 33, WALL, [bay(3.2, 5.2), slit(20.5), two(28, 4.4)])      # side wall of the south and east towers
nside = [deep(.6, 19), ("wide", 5.4, 8, 1.2, 6.6), two(12.2, 2.6), ("two", 17, 4.4, 1.2, 6.6), bay(26, 8.4), two(33.4, 4.4), slit(42)]
for i in range(2):
    S["NW%d" % i] = (3 + i, 0, 51, WALL, nside)                                                        # side of the two north towers
    S["BK%d" % i] = (3 + i, 51.5, 49, WALL, [two(5), bay(13.5, 8), deep(20, 30), ("wide", 25, 8.4, 1.2, 6.6), two(35), two(43.5)])
    S["RC%d" % i] = (5 + i, 0, 8, DARK, [("wide", 4, 7.2, .8, 7.2)]); S["SL%d" % i] = (5 + i, 8.5, 15.8, WALL, [two(4.4, 4), two(11.6, 4)])
    S["WE%d" % i] = (5 + i, 25, 34, WALL, [slit(17)]); S["LK%d" % i] = (5 + i, 59.5, 31, WALL, [two(5, 3.6), two(14, 3.6), bay(24, 8)]); S["WF%d" % i] = (5 + i, 91, 10, WALL, [two(5, 4.2)])
S["CR"] = (7, 0, 26, WALL, [("wide", 7, 9, 1, 6.6), ("wide", 19, 9, 1, 6.6)])
