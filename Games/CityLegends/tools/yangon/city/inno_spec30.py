"""inno_spec30.py: every wall of Inno City as floor strips (see tower_panel30.py). Studs; places read off the 2022 road photos
through solved cameras (build/famous30/towers/inno_city/work/solve.py). Used by the painter (tex.py) and by the model."""
F, PX = 9.78, 9.4
WHITE, GREY, CHAR, PALE = (226, 228, 223), (176, 181, 180), (64, 68, 69), (229, 231, 227)
two = lambda u, w=4.4, y=2.9, h=4.3: ("two", u, w, y, h)
four = lambda u, w=7.2, y=1.3, h=6.9: ("four", u, w, y, h)
wide = lambda u, w=9.4, y=1.6, h=6.0: ("wide", u, w, y, h)
rect = lambda a, b, y0, y1, c: ("rect", a, b, y0, y1, c)
S = {}
# towers 104 and 105, the side to Parami Road: charcoal balcony column, glass and charcoal bands, grey balcony column, charcoal end
front = [rect(16, 27.6, 0, F, CHAR), rect(42.2, 63, 1.7, 7.7, CHAR), rect(71.4, 82.6, 1.7, 7.7, CHAR), rect(82.6, 94.6, 0, F, GREY), rect(94.6, 108.8, 0, F, CHAR),
         two(8), two(20.5, 4.6), two(30.2), four(37.8), two(46.8), two(57.2), four(67.2), two(76.8), two(87.6, 4.6), two(102.4)]
for i in range(3): S["FS%d" % i] = (i, 0, 108.8, WHITE, front)
# their short side: small, small, balcony, big window | joint | small, balcony
short = [two(7.2), two(16.2), two(23.4, 4.6, 2.9, 4.6), four(31.2, 6.6)]
frame = [rect(19.2, 35.6, 0, F, CHAR)] + short
mid = [two(6.6, 4.2), two(14.4, 4.2, 2.9, 4.6)]
for i in range(2):
    S["FW%d" % i] = (3 + i, 0, 35.6, WHITE, short); S["FM%d" % i] = (3 + i, 36, 17.8, WHITE, mid); S["FD%d" % i] = (3 + i, 54.2, 35.6, WHITE, frame)
# towers 101 to 103, long side: small, big, wide charcoal column with two balconies and two windows, big, small
rear = [rect(28.6, 69.4, 0, F, CHAR), rect(37.2, 60.8, 0, 1.3, PALE), two(9), wide(20), two(33.2, 4.6), two(42.6, 4.8), two(55.4, 4.8), two(64.8, 4.6), wide(78), two(89)]
for i in range(2): S["RS%d" % i] = (5 + i, 0, 98, WHITE, rear)
S["RT"] = (7, 0, 98, WHITE, [rect(1, 8, 0, 8.2, (52, 56, 58)), rect(90, 97, 0, 8.2, (52, 56, 58)), two(13), wide(22, 7.4), two(33), two(42), two(49, 2.4), two(56), two(65), wide(76, 7.4), two(85)])
end = [rect(13.6, 25.6, 0, F, WHITE), two(6.6, 5.2, 2.6, 4.6), wide(19.6, 10.4)]
S["RE0"] = (8, 0, 27, CHAR, end); S["RE1"] = (9, 0, 27, CHAR, end)
S["RET"] = (8, 28, 27, WHITE, [two(6.6), rect(13.6, 25.6, 1.2, 7.6, (70, 84, 86)), wide(19.6, 10.4)]); S["RB"] = (8, 56, 30.5, WHITE, [two(20.5)])
