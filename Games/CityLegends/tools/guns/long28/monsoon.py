"""Monsoon: the short pump gun (model Shotgun). Walnut with cut diamonds, ribbed wooden pump, four red shells on the left side. ../ladder's points are kept."""
from geo import *
import geo
from padauk import pins

def build():
    g = Gun('monsoon', 'Shotgun')
    # ---- receiver: one milled block, port on the right, loading hole below
    rc = sawn(pillow(rounded([(-160, -113), (-28, -113), (6, -108), (26, -96), (32, -80), (28, -62), (14, -52), (-160, -52)], [2, 14, 22, 14, 12, 12, 8, 2], 3), 15.6, 6, 3), -130, True); rc = bevel(rc, .8, 1, 50)
    if not geo.FAR: rc = cut(rc, slab(stadium(-116, -58, -106, -84, 4), 7, 13)); rc = cut(rc, slab(stadium(-120, -72, -62, -40, 4), 8.4))
    g.add(rc, 'park', mirror=False)
    g.add(bevel(slab(rounded(rect(-118, -76, -64.5, -61), 1.4, 2), 7.4), .5, 1), 'steel', small=True); pins(g, [(-48, -62), (-14, -62)], 2.8, 15.6)
    g.add(turn([(4, 15), (4, 17.2), (3.2, 18)], 14, (4, -68), 'x'), 'steel', small=True)
    # ---- barrel, tube, clamp, cap, bead
    g.add(turn([(11.5, -126), (11.5, -134), (10.2, -137), (9.7, -200), (9.3, -293.6), (8.6, -295), (7.3, -295), (7.1, -270), (.5, -270)], 26, (0, -97)), 'blued')
    g.add(turn([(8.8, -128), (8.8, -252)], 20, (0, -68)), 'steel'); g.add(turn([(9.6, -246), (11.4, -247.5), (11.4, -262), (9.2, -266), (8.6, -266), (8.6, -270), (5.6, -272), (.5, -272)], 22, (0, -68)), 'blued')
    for i in range(3): g.add(turn([(11.9, -250 - i * 4), (11.9, -251.8 - i * 4)], 22, (0, -68)), 'park', small=True)
    g.add(bevel(slab(rounded([(-261, -97), (-250, -97), (-250, -57), (-261, -57)], 1, 2), 5.4), 1, 1), 'park'); g.add(turn([(11.3, -249), (12.3, -250), (12.3, -261), (11.3, -262)], 24, (0, -97)), 'park')
    g.add(turn([(2.9, -105.2), (2.9, -108), (1.7, -108.7), (2.4, -110), (2.5, -111.2), (1.6, -112.6), (.4, -113)], 12, (-286, 0), 'y'), 'brass')
    g.add(wire([(0, -56, -256), (4, -53, -256), (5, -47, -256), (2.6, -44, -256), (-2.6, -44, -256), (-5, -47, -256), (-4, -53, -256)], 1.1, 6, closed=True), 'steel', small=True)
    # ---- stock and grip from one piece of walnut, rubber pad
    wd = lambda z, y: 1 - .13 * math.exp(-((z - 34) / 22) ** 2) * (.4 + .6 * max(0, min(1, (-y - 12) / 36))) + (.10 * max(0, min(1, (z - 60) / 90)))
    st = rounded([(-6, -80), (4, -92), (26, -99), (52, -92), (72, -94), (180, -91), (180, -4), (66, -42), (31, -30), (24, -4), (40, 28), (33, 42), (0, 51), (-12, 42), (-19, 10), (-28, -20), (-24, -76)], [2, 6, 12, 40, 30, 1.5, 1.5, 60, 14, 30, 14, 14, 14, 12, 40, 30, 4], 4)
    g.add(sawn(waisted(pillow(st, 14.2, 9.5, 3), wd, 18, (-48, -30, -12)), 152.5), 'walnut_c')
    sp = lambda z, g0=0.: (z, se(15.6 - g0, -92.5 + g0, -11.5 - g0, 4.6, 28)); g.add(loft([sp(151.6), (155.4, se(15.6, -92.5, -11.5, 4.6, 28))]), 'poly'); P = [sp(155), sp(156.2, .1)]
    if not geo.FAR: P += [sp(157, 1.2), sp(158, 1.2), sp(158.8, .1), sp(160.6, .1), sp(161.4, 1.2), sp(162.4, 1.2), sp(163.2, .1)]
    g.add(loft(P + [sp(166, .5), sp(167.6, 2.2)]), 'rubber'); g.add(turn([(3, -20), (3, -14), (1.4, -12.6), (1.4, -9), (.4, -8.4)], 10, (140, 0), 'y'), 'steel', small=True)
    # ---- guard, trigger
    g.add(bevel(slab(rounded(rect(-72, -4, -54, -48), 2, 2), 8.6), 1.2, 1), 'park'); g.add(bevel(strip(rounded([(-68, -49), (-66, -22), (-52, -15), (-32, -15), (-18, -28), (-14, -49)], [0, 14, 12, 14, 12, 0], 4), 5.4, 3), 1., 1), 'park')
    g.add(bevel(slab(rounded([(-46, -54), (-34, -54), (-33, -43), (-37.5, -33), (-45, -24), (-48, -25), (-43, -34), (-41.5, -42)], [0, 0, 6, 9, 1.4, 1.4, 9, 6], 3), 3.4), 1., 1), 'steel', 'ShotgunTrigger')
    # ---- four shells in a holder on the left side
    g.add(bevel(slab(rounded(rect(-118, -34, -98, -72), 4, 3), 1.6, -17), .7, 1), 'poly', mirror=False)
    for i in range(4):
        z = -107 + i * 20.6; r = 7.8; k = 14
        g.add(turn([(r + .5, -118), (r + .5, -116.6), (r, -116.2), (r, -106)], k, (z, 0), 'y', -26), 'brass', mirror=False); g.add(turn([(2.4, -118.05), (2.2, -118.5), (.4, -118.5)], 8, (z, 0), 'y', -26), 'steel', mirror=False, small=True); g.add(turn([(r - .35, -106.5), (r - .35, -60), (r - 1.2, -58.4), (r - 4, -59.2), (.5, -59.6)], k, (z, 0), 'y', -26), 'hull', mirror=False)
        lp = [(-26 + 9.1 * math.cos(a), -85, z + 9.1 * math.sin(a)) for a in (math.radians(20 + 32 * j) for j in range(11))]; o = strip([(p[2], p[0]) for p in lp], 8.5, 1.3); o.data.transform(Matrix(((0, 1, 0, 0), (1, 0, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1))) @ Matrix.Identity(4)) if False else None
        for v in o.data.vertices: x, y, zz = v.co; v.co = (-zz, y, 85 + x)
        g.add(o, 'poly', mirror=False)
    # ---- pump: ribbed walnut on two steel bars; bolt behind it
    pr = [(9.4, -243), (14.6, -243), (16.2, -241.6), (16.8, -238.6)]; m = 0 if geo.FAR else 8
    for i in range(m): h = -235.4 + i * 8.2; pr += [(16.8, h), (14.7, h + 1.5), (14.7, h + 2.9), (16.8, h + 4.4)]
    pr += [(16.8, -168.4), (16.2, -165.4), (14.6, -164), (9.4, -164)]; g.add(turn(pr, 24, (0, -68)), 'walnut', 'ShotgunPump'); g.add(turn([(11.6, -163.4), (12.6, -164.6), (12.6, -161), (11.6, -160), (9.4, -160)], 20, (0, -68)), 'steel', 'ShotgunPump', small=True)
    for s in (-1, 1): g.add(bevel(slab(rect(-164, -118, -74, -65), 1.1, s * 11), .4, 1), 'steel', 'ShotgunPump', mirror=False)
    g.add(bevel(slab(rounded(rect(-113, -61, -103.6, -86.4), 7, 3), 3.4, 9.6), 1., 2), 'steel', 'ShotgunBolt', False); g.add(bevel(slab(rounded(rect(-108, -98, -98, -90), 1.6, 2), .8, 13.4), .4, 1), 'blued', 'ShotgunBolt', False, small=True)
    return g


NAME = 'Shotgun'
POINTS = dict(Grip=(0, 0, 0), OffHand=(-203, -48, 0), Muzzle=(-295, -98, 0), Shell=(-86, -94, 16))
MOVES = dict(ShotgunPump=dict(pivot=(-203, -61, 0), move='slides back along +Z', travel=.22), ShotgunBolt=dict(pivot=(-87, -95, 10), move='slides back with the pump along +Z', travel=.22), ShotgunTrigger=dict(pivot=(-40, -54, 0), move='turns about X, pulled back', turn_deg=14))
