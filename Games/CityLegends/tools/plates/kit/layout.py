"""layout.py: where everything sits on the plate (mm from its middle, x right, y up) and on the pictures (pixels). Measured on the real
plates, 27 Dec 2026: vault note "2026-12-27 Number plate - real one against ours.md".
Version 5: far from the middle of the map Roblox can only place a corner on a grid of 1/256 stud (1.3 mm), so every curve made of corners
gets chewed. Whatever is fine or round lives in a picture now; the mesh is a few big flat pieces."""
W, H, R = 358., 162., 10.                          # the sheet and its corner
EMBOSS, SLOPE = 1.2, 2.7                           # how far the press lifts the metal, how wide the soft slope is
SMALL_EMBOSS, SMALL_SLOPE = 1.0, 2.0               # the same for line one
BAND = (2.0, 8.0, 10.4)                            # white band: from here to here inside the sheet's edge, then its slope's foot
BIG_X, BIG_Y, DASH_X = (-133.5, -86.5, -11., 36., 83., 130.), -4.5, -48.75
REGION, REGION_Y = (('Y', -72.), ('G', -40.), ('N', -8.5), ('-', 13.)), 54.5
SMALL_X = (36., 65.)
NAME_Y, NAME_STEP, NAME_MAX = -58., 12.8, 318.     # third line: middle, from letter to letter, longest line
RTA = (-48.75, -17., 22., 11.)                     # middle x, y, width, height
SEALS = ((-151., 53.5, 20.), (148., 52.5, 26.))    # middle x, y, diameter
SLOTS = ((-97., 54.5), (94., 54.5)); SLOT = (21.5, 7.)
QR = (-129., 45.8, 12.5)
BOLTS = ((-101.5, 54.5), (101., 55.))

# ---- the pieces: tiles lie flush in the sheet's face, one beside the other; under them, and under every seam, lies a floor of plain paint
TILE = (47., 81.)                                  # a big letter, as wide as the step from letter to letter
SMALL_TILE, SMALL_DOWN = (29., 33.), 2.            # a digit of line one; its tile's middle is 2 mm under the digit's
ROW = (BIG_Y - TILE[1] / 2, BIG_Y + TILE[1] / 2)   # -45 .. 36
ROW_W = 314.                                       # the open row of an event's plate (Blank)
FLOOR, THICK, FRONT = -3.6, 2.2, 2.4               # depth of the floor (0.011 stud), of the sheet's edge; FRONT = where the third line is drawn
F = 12.                                            # the frame's pieces are this wide: band, slope and the round corner fit in
TOP = H / 2 - F                                    # 69
SIDE = W / 2 - F                                   # 167

# ---- the pictures: three sets of 1024 x 1024
N, K, BLEED = 1024, 4.11, 4                        # K = pixels for 1 mm: a big letter is 308 pixels high
CW, CH, SW, SH = 204, 341, 128, 144                # a big letter's and a small digit's cell
SET1, SET2, SET3 = '0123456789ABCDE', 'KLMNPQRSTUVWXYZ', 'FGHJ'       # (a taxi, AA to HH, needs sets 1 and 3 only)
CELLS = {**{'Big_' + c: (s, i % 5 * CW, i // 5 * CH, CW, CH) for s, t in enumerate((SET1, SET2, SET3)) for i, c in enumerate(t)},
         **{f'Small_{i}': (2, i % 8 * SW, CH + i // 8 * SH, SW, SH) for i in range(10)}}
B0, C0, D0 = CH + SH, CH + 2 * SH, CH + 3 * SH
# the sheet cut into patches: name -> (pixels x, y, w, h; mm x0, y0, x1, y1; turned a quarter?)
PATCH = {
    'dash': (4 * CW, 0, 125, CH, -63., ROW[0], -34.5, ROW[1], 0),
    'TL': (941, 0, 58, 58, -W / 2, TOP, -SIDE, H / 2, 0), 'TR': (941, 58, 58, 58, SIDE, TOP, W / 2, H / 2, 0),
    'BL': (941, 116, 58, 58, -W / 2, -H / 2, -SIDE, -TOP, 0), 'BR': (941, 174, 58, 58, SIDE, -H / 2, W / 2, -TOP, 0),
    'L0': (256, B0, 226, SH, -SIDE, ROW[1], -114., TOP, 0), 'R0': (482, B0, 226, SH, 114., ROW[1], SIDE, TOP, 0),
    'RB1': (708, B0, 150, SH, 79.5, ROW[1], 114., TOP, 0), 'RB2': (858, B0, 150, SH, 79.5, ROW[1], 114., TOP, 0),
    'words': (0, C0, 449, SH, -85.75, ROW[1], 21.5, TOP, 0), 'LB1': (449, C0, 125, SH, -114., ROW[1], -85.75, TOP, 0), 'LB2': (574, C0, 125, SH, -114., ROW[1], -85.75, TOP, 0),
    'left': (699, C0, 325, 58, -W / 2, -TOP, -SIDE, TOP, 1), 'right': (699, C0 + 58, 325, 58, SIDE, -TOP, W / 2, TOP, 1),
    'top': (0, D0, 1024, 58, -SIDE, TOP, SIDE, H / 2, 0), 'bottom': (0, D0 + 58, 1024, 58, -SIDE, -H / 2, SIDE, -TOP, 0),
    'low': (0, D0 + 116, 1024, 107, -SIDE, -TOP, SIDE, ROW[0], 0)}
PAINTED, DARK = (941, 236, 60, 46), (941, 286, 60, 46)          # plain paint (Fill, the floor, the edge); black plastic behind the sheet

# the letters of the third line, 1024 x 512, 12 in a row
CHARS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-.&()/'
CELL, CELL_K = (84, 128), 128 / 26.
