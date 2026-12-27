"""layout.py: where everything sits on the plate (mm from its middle, x right, y up) and on the shared pictures (pixels). Measured on the
real plates, 27 Dec 2026: vault note "2026-12-27 Number plate - real one against ours.md"."""
W, H, R = 358., 162., 10.                          # the sheet and its corner
EMBOSS, SLOPE = 1.2, 2.7                           # how far the press lifts the metal, how wide the soft slope is
LEAN = (.05, .55)                                  # how much the slope's foot and top lean outwards (sine)
BAND = (2.0, 8.0, 10.4)                            # white band: from here to here inside the sheet's edge, then its slope's foot
BIG_X, BIG_Y, DASH_X = (-133.5, -86., -11., 35.5, 82., 129.5), -4.5, -48.5
REGION, REGION_Y = (('Y', -72.), ('G', -40.), ('N', -8.5), ('-', 13.)), 54.5
SMALL_X = (36., 65.)
NAME_Y, NAME_STEP, NAME_MAX = -58., 12.8, 318.     # third line: middle, from letter to letter, longest line
RTA = (-48.5, -17., 22., 11.)                      # its own patch in the sheet: middle x, y, width, height
SEALS = ((-151., 53.5, 20.), (148., 52.5, 26.))    # middle x, y, diameter
SLOTS = ((-97., 54.5), (94., 54.5)); SLOT = (21.5, 7.)
QR = (-129., 45.8, 12.5)
BOLTS = ((-101.5, 54.5), (101., 55.))
# the picture all pieces share, 1024 x 1024
N = 1024
K = N / W                                          # pixels for 1 mm on the sheet and on the white
FIELD = (0, 0)                                     # the whole sheet, 1024 x 464
WHITE = (0, 472, 700, 264)                         # white reflective sheet for the letters' tops
BOLT = ((712, 472), (872, 472), (712, 632)); BOLT_PX, BOLT_MM = 152, 27.     # three heads: cross screw on a washer, flat cap, small old screw
RTAP = (872, 632, 144, 72)
RAMP = (0, 792, 1024, 64)                          # the slopes: bottom row = foot, top row = the white's edge
DARK = (0, 864, 512, 64)                           # black plastic behind the sheet
# the letters of the third line, 1024 x 512, 12 in a row
CHARS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-.&()/'
CELL, CELL_K = (84, 128), 128 / 26.
