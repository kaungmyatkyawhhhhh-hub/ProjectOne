"""Padauk: the rifle with the dark red Burmese padauk wood. Our own design; ../ladder's hand, off hand, muzzle and bolt points are kept."""
from geo import *
import geo


def rivets(g, spots, r=3., h=1.4, x=14., mat='blued', n=10):
    for z, y in spots: g.add(turn([(r, x - .3), (r * .84, x + h * .7), (r * .4, x + h)], n, (z, y), 'x'), mat, small=True)
def pins(g, spots, r=2.6, x=14., mat='steel'):
    for z, y in spots: g.add(turn([(r, x - .3), (r, x + .5), (r - .5, x + .8)], 10, (z, y), 'x'), mat, small=True)


def build():
    g = Gun('padauk', 'Rifle')
    # ---- receiver: folded steel, open for the magazine, pressed dimple over it
    rc = slab(rounded([(-152, -101), (46, -101), (46, -60), (40, -52), (-152, -52)], [0, 2, 5, 6, 3], 3), 14)
    rc = cut(rc, slab(rect(-137, -86, -64.6, -40), 11.9)); rc = bevel(rc, 1.5, 2)
    if not geo.FAR: rc = cut(rc, slab(stadium(-122, -98, -76.5, -66.5, 5), 1.5, 14.6), slab(stadium(-122, -98, -76.5, -66.5, 5), 1.5, -14.6))
    g.add(rc, 'blued', mirror='L')
    rivets(g, [(-144, -94), (-144, -60), (-130, -94), (32, -94), (36, -66)]); pins(g, [(-64, -72), (-38, -72), (-22, -61)]); rivets(g, [(-82, -58), (-2, -60)], 2.3, 1.)
    # ---- front block with the rear sight
    g.add(bevel(slab(rounded([(-198, -58), (-198, -112), (-189, -121), (-150, -121), (-145, -114), (-145, -56), (-190, -56)], [3, 3, 4, 3, 3, 2, 4], 3), 13.4), 1.3, 1), 'blued')
    g.add(bevel(strip([(-149, -122), (-160, -123.5), (-197, -128.5)], 5.6, 2.6), .5, 1), 'park', small=True); g.add(bevel(slab(rounded(rect(-184, -175, -132, -122), 1.2, 2), 8.4), .8, 1), 'park', small=True)
    for y in range(4): g.add(slab(rect(-170 + y * 5, -168.6 + y * 5, -126.7 + y * .7, -123 + y * .7), 5.7), 'park', small=True)
    for s in (-1, 1): g.add(bevel(slab(rounded([(-154, -118), (-156, -130), (-150, -131), (-145, -118)], 1.5, 2), 1.3, s * 4.6), .5, 1), 'park', mirror=False, small=True)
    # ---- the cover: thin steel, three low ribs, a port and a slot for the handle on the right
    n = 8 if geo.FAR else 16
    def sec(z, hw, top, bot=-100.7, rib=0):
        q = [(math.copysign(abs(math.cos(math.pi * i / n)) ** (2 / 2.7), math.cos(math.pi * i / n)) * (hw + rib * math.sin(math.pi * i / n)), bot + (top - rib - bot) * abs(math.sin(math.pi * i / n)) ** (2 / 2.5)) for i in range(n + 1)]; return (z, q)
    S = [sec(-146.5, 13.6, -121.6), sec(-145.8, 14.3, -122.4)]
    for c in ((-112, -64, -16) if not geo.FAR else ()): S += [sec(c - 8.5, 14.3, -122.6), sec(c - 6, 14.3, -122.6, rib=1.3), sec(c + 6, 14.3, -122.6, rib=1.3), sec(c + 8.5, 14.3, -122.6)]
    S += [sec(16, 14.3, -122.4), sec(27, 14.2, -120.6), sec(35, 13.9, -116.4), sec(40.5, 13.3, -110.5), sec(43, 12.4, -104)]; cv = loft(S)
    if not geo.FAR: cv = cut(cv, slab(rounded([(-129, -114.5), (-66, -114.5), (-62, -108.5), (-37, -108.5), (-37, -96), (-129, -96)], [3, 3, 1.5, 3, 0, 0], 3), 7.2, 10.2))
    g.add(cv, 'cover', mirror=False)
    g.add(bevel(slab(rect(-143, 38, -102.4, -99.4), 15.0), .6, 1), 'cover', small=True)      # its folded lower edge
    g.add(turn([(4.5, 41), (4.5, 46), (3.4, 48.4)], 14, (0, -108)), 'steel', small=True)      # the catch behind the cover
    # ---- selector lever, right side
    g.add(bevel(slab(rounded([(27, -72), (27, -85), (15, -91), (-60, -96.5), (-67, -94), (-67, -87), (6, -79), (15, -70)], [6, 6, 8, 3, 3, 3, 6, 6], 3), .9, 15.2), .5, 1), 'park', mirror=False)
    g.add(bevel(strip([(6, -85), (-52, -91.6)], .8, 3.4, 16.2), .7, 2), 'park', mirror=False, small=True); g.add(bevel(slab(rounded([(-66, -88), (-66, -94), (-59, -94), (-59, -88)], 1.2, 2), 2.6, 17.4), .8, 1), 'park', mirror=False, small=True); g.add(turn([(5, 15), (5, 17), (4, 17.7)], 12, (20, -78), 'x'), 'steel', mirror=False, small=True)
    # ---- barrel, gas tube, rod, blocks, front sight, muzzle brake
    g.add(turn([(6.3, -190), (6.3, -353)], 20, (0, -88)), 'blued'); g.add(turn([(8, -196), (8, -302), (8.8, -303), (8.8, -309), (7.6, -311)], 18, (0, -110)), 'blued'); g.add(turn([(1.7, -285), (1.7, -334), (2.7, -335), (2.7, -343), (1.5, -345)], 8, (0, -73.5)), 'steel', small=True)
    g.add(turn([(8.4, -299), (9.3, -300), (9.3, -325), (8.4, -326)], 20, (0, -88)), 'park'); g.add(bevel(slab(rounded([(-301, -90), (-301, -119), (-313, -119), (-321, -110), (-325, -96), (-325, -90)], [0, 2, 3, 8, 3, 0], 3), 7.6), 1.1), 'park')
    g.add(turn([(8.4, -330), (9.4, -331), (9.4, -349), (8.4, -350)], 20, (0, -88)), 'park')
    t = slab(rounded([(-349, -92), (-345.5, -120), (-348.5, -134), (-335.5, -134), (-335.5, -120), (-331, -92)], [0, 9, 1.5, 1.5, 9, 0], 3), 5.6); t = cut(t, slab(rect(-360, -320, -150, -121), 3.1)); t = t if geo.FAR else cut(t, slab(oval(-340.5, -108, 3.6, 3.6, 14), 9)); g.add(bevel(t, .9), 'park')
    g.add(turn([(2.4, -118), (2.4, -123.5), (1.1, -127.5), (1.0, -131.5)], 8, (-342, 0), 'y'), 'steel', small=True)
    mz = turn([(4.2, -372), (4.2, -378.6), (5.2, -379), (8.6, -379), (9.8, -377.6), (9.8, -355), (8.8, -353.6), (7.2, -353), (7.2, -351), (.5, -351), (.5, -372)], 18, (0, -88), closed=False)
    if not geo.FAR: mz = cut(mz, *[slab(stadium(-374.5 + k * 6.6, -371.3 + k * 6.6, -93.5, -82.5, 2), 14) for k in range(3)]); pass
    g.add(mz, 'blued'); g.add(turn([(4.4, -353), (4.2, -376)], 14, (0, -88)), 'hole')
    # ---- wood: lower and upper hand guard, grip, stock
    dip = lambda d: (lambda t: 1 - d * math.exp(-((t + .18) / .26) ** 2)); ns = 24; W = []
    for z, hw, top, bot, d in ((-283, 14.2, -92, -56, 0), (-281.6, 15.4, -93, -54.6, 0), (-276, 16.2, -93.4, -53.6, 0), (-268, 17.4, -93.6, -51.8, .02), (-262, 18.2, -93.6, -50.6, .10), (-252, 18.7, -93.6, -50, .14), (-240, 18, -93.6, -50.4, .14), (-226, 16.8, -93.6, -52, .14), (-214, 16.2, -93.6, -53, .10), (-208, 16, -93.6, -53.2, .02), (-200, 15.6, -93.4, -53.6, 0), (-196.5, 14.6, -92.6, -54.8, 0)): W.append((z, se(hw, top, bot, 2.9, ns, dip(d))))
    g.add(loft(W), 'padauk')
    g.add(loft([(z, se(hw, top, bot, 2.5, 20)) for z, hw, top, bot in ((-279, 11, -123.4, -100), (-277.5, 12.2, -124.8, -99), (-268, 13, -126, -98.4), (-240, 13.2, -126.6, -98.4), (-210, 13, -126, -98.4), (-201, 12.4, -125, -99), (-199.6, 11.2, -123.6, -100))]), 'padauk')
    g.add(bevel(loft([(-291, se(15.6, -125, -52.4, 3.4, 24)), (-281, se(16.6, -126.4, -51, 3.4, 24))]), 1.2, 1), 'blued'); g.add(bevel(loft([(-201, se(16.6, -127, -51.6, 3.6, 24)), (-194, se(16.6, -127, -51.6, 3.6, 24))]), 1, 1), 'blued')
    H = []
    for y, c, dz, hw, k in ((-55, -11.5, 17.5, 11.4, 0), (-46, -9.6, 17, 11.9, 0), (-30, -6, 15.6, 12.4, .04), (-12, -.6, 15, 13.1, .1), (8, 6.6, 15.4, 13.6, .18), (26, 13.6, 16.8, 13.9, .28), (37, 17.8, 17.6, 13.8, .34), (43, 20, 17.2, 13, .36), (46.2, 21, 15.2, 11.2, .36), (47.6, 21.4, 11.5, 8, .36)): H.append([B(c + q[1], y - k * q[1], q[0]) for q in se(hw, -dz, dz, 2.35, 22)])
    g.add(rings(H, 'grip'), 'padauk_v'); g.add(turn([(4, 46.6), (4, 48.3), (3.2, 48.8), (0.6, 48.8)], 8, (21.4, 0), 'y'), 'steel', small=True)
    g.add(loft([(z, se(hw, top, bot, e, 26)) for z, hw, top, bot, e in ((43, 11.6, -96.5, -59, 3.2), (52, 12.2, -97.4, -58, 3), (66, 12.5, -97.6, -57.6, 2.7), (84, 12.9, -96.8, -54.4, 2.6), (106, 13.7, -95.4, -46.6, 2.6), (130, 14.6, -93.8, -36.6, 2.7), (156, 15.3, -92.2, -24.6, 2.8), (182, 15.9, -90.6, -12, 2.9), (184.4, 15.8, -90.2, -11.2, 2.9))]), 'padauk')
    g.add(bevel(loft([(183.8, se(16.2, -91.2, -10.4, 2.9, 26)), (190, se(15.9, -90.4, -10.8, 2.9, 26))]), 1.6, 2), 'blued')
    for y in (-78, -24): g.add(turn([(3.6, 189.5), (3.6, 190.6), (2.6, 191.1), (.5, 191.1)], 8, (0, y)), 'steel', small=True)
    g.add(bevel(strip([(38, -99.2), (52, -98.9), (74, -98.2)], 5, 2.2), .7, 2), 'blued'); g.add(turn([(2.9, -98.5), (2.9, -100.1), (2.2, -100.5)], 8, (67, 0), 'y'), 'steel', small=True)
    # ---- a small brass disc with a lotus, let into the stock
    g.add(turn([(8.6, 13), (8.6, 15.2), (7.7, 15.8), (6.9, 15.5), (.5, 15.6)], 20, (131, -64), 'x'), 'brass')
    for d, k in ((0, 1.35), (56, 1.2), (-56, 1.2)):
        a = math.radians(d); g.add((slab([(131 + x * k * math.cos(a) - (y * k) * math.sin(a), -59.6 + x * k * math.sin(a) + (y * k) * math.cos(a)) for x, y in ((0, -7.2), (1.5, -4.6), (1.4, -2), (0, 0), (-1.4, -2), (-1.5, -4.6))], .7, 15.8)), 'brass', small=True)
    g.add(wire([(0, -29, 152), (4.5, -26, 152), (5.5, -18, 152), (3, -15.6, 152), (-3, -15.6, 152), (-5.5, -18, 152), (-4.5, -26, 152)], 1.1, 6, closed=True), 'park', small=True)
    # ---- guard, magazine catch, trigger
    g.add(bevel(strip(rounded([(-84, -51.4), (-76, -51), (-74, -20), (-24, -20), (-19, -44), (-12, -51.4)], [0, 5, 9, 12, 5, 0], 3), 5, 2.4), .6, 1), 'blued'); g.add(bevel(slab(rounded([(-86, -52), (-86, -36), (-88, -27), (-84, -25), (-79, -36), (-79, -52)], [0, 4, 2, 2, 4, 0], 3), 4), .7), 'park')
    g.add(bevel(slab(rounded([(-56, -56), (-44, -56), (-43, -46), (-47.5, -36), (-55, -28), (-58, -29), (-53, -37), (-51.5, -45)], [0, 0, 6, 9, 1.4, 1.4, 9, 6], 3), 3.2), .9, 1), 'steel', 'RifleTrigger')
    # ---- magazine: one curved shell with three pressed ribs a side, floor plate, back spine
    o = (-284, -56); nn = 5 if geo.FAR else 9; full = 46.
    def ms(d, grow=0., rib=1.):
        ro, ri, hw = 197 + grow, 150 - grow, 10.4 + grow; c, s = math.cos(math.radians(d)), math.sin(math.radians(d)); P = []; prof = [(ri + .2, 0), (ri + .2, hw - 3), (ri + 1.2, hw - .9), (ri + 3.4, hw)]
        if not geo.FAR:
            for m in (159.5, 173, 186.5): prof += [(m - 3.6, hw), (m - 1.7, hw + 1.25 * rib), (m + 1.7, hw + 1.25 * rib), (m + 3.6, hw)]
        prof += [(ro - 3, hw), (ro - 1, hw - .9), (ro, hw - 3), (ro, 0)]; prof = [(r, x) for r, x in prof] + [(r, -x) for r, x in prof[1:-1][::-1]]
        return [B(o[0] + r * c, o[1] + r * s, x) for r, x in prof]
    A = [-2.6, 2.2, 4.6] + [4.6 + (full - 7.6) * i / nn for i in range(1, nn + 1)] + [full - 1.2, full]; g.add(rings([ms(a, 0, 0 if a < 3 or a > full - 1.5 else 1) for a in A], 'mag'), 'mag', 'RifleMag')
    g.add(bevel(rings([ms(full - .2, 1.7, 0), ms(full + 1.9, 1.7, 0)], 'floor'), .6, 1), 'mag', 'RifleMag'); f = lambda r, d: (o[0] + r * math.cos(math.radians(d)), o[1] + r * math.sin(math.radians(d)))
    g.add(bevel(slab([f(196, a) for a in A[1:]] + [f(199.4, a) for a in A[1:][::-1]], 2.6), .9, 1), 'mag', 'RifleMag', small=True)
    # ---- the bolt: bare steel carrier in the port and its handle
    g.add(bevel(slab(rounded(rect(-126, -72, -113, -101), 2.5, 3), 4.6, 8), 1., 2), 'steel', 'RifleBolt', False)
    g.add(turn([(3.1, 8), (3.1, 21), (3.6, 23), (4.6, 24.6), (4.9, 28), (4.4, 31), (2.8, 32.6)], 14, (-80, -104.6), 'x'), 'steel', 'RifleBolt', False)
    return g


NAME = 'Rifle'
POINTS = dict(Grip=(0, 0, 0), OffHand=(-232, -54, 0), Muzzle=(-379, -88, 0), Shell=(-94, -106, 14))
MOVES = dict(RifleMag=dict(pivot=(-132, -50, 0), move='hooks in at the front: turn about X, then down'), RifleBolt=dict(pivot=(-97, -99.5, 18), move='slides back along +Z', travel=.227), RifleTrigger=dict(pivot=(-50, -56, 0), move='turns about X, pulled back', turn_deg=14))
