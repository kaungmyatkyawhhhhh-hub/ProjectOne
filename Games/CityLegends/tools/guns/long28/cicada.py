"""Cicada: the sub-machine gun (model Smg). Pressed steel box, round barrel jacket with holes, wire stock, ribbed walnut grip. ../ladder's points are kept."""
from geo import *
import geo
from padauk import pins, rivets

def build():
    g = Gun('cicada', 'Smg')
    # ---- the box: pressed steel, long ribs, port on the right, groove for the knob on top
    b = bevel(slab(rect(-151, 44, -117, -56), 14.6), 3.2, 3)
    if not geo.FAR: b = cut(b, slab(stadium(-132, -72, -106.5, -86, 3), 6.5, 13)); b = cut(b, slab(rect(-134, -46, -130, -110.5), 3.4)); b = cut(b, slab(rect(-129, -87, -66, -40), 11.4))
    g.add(b, 'blued', mirror=False)
    for y in (-101, -91, -81): g.add(bevel(slab(stadium(-46, 24, y - 2.6, y + 2.6, 3), 15.7), .9, 1), 'rib')
    g.add(bevel(slab(stadium(-134, -70, -79.5, -74.5, 3), 15.7), .9, 1), 'rib', small=True); rivets(g, [(-142, -108), (-142, -64), (34, -108)], 2.6, 1.2, 14.6); pins(g, [(-62, -66), (-30, -66), (-4, -66)], 2.7, 14.6)
    g.add(bevel(loft([(40, se(15.8, -118.4, -55, 9, 28)), (47, se(15.8, -118.4, -55, 9, 28)), (50, se(13.6, -116, -57, 9, 28))]), .8, 1), 'park')      # the end cap
    # ---- selector on the left side
    g.add(turn([(4.6, -14.4), (4.6, -16.6), (3.8, -17.2)], 14, (12, -66), 'x'), 'steel', mirror=False); g.add(bevel(slab(rounded([(8, -68.4), (8, -63.6), (-8, -64.6), (-8, -68)], 1.4, 2), .9, -17), .5, 1), 'steel', mirror=False)
    # ---- sights with ears
    for z0, z1 in ((-146, -134), (28, 40)):
        s = slab(rounded([(z0 - 3, -115), (z0, -133), (z0 + 2, -136), (z1 - 2, -136), (z1, -133), (z1 + 3, -115)], [0, 4, 3, 3, 4, 0], 3), 9); s = cut(s, slab(rect(z0 - 9, z1 + 9, -150, -121.5), 6.2)); g.add(bevel(s, .9, 1), 'park')
    g.add(turn([(1.8, -119), (1.8, -124), (1, -125), (1, -131)], 10, (-140, 0), 'y'), 'steel', small=True); p = slab(rounded(rect(32.5, 34.5, -131, -119), .3, 1), 6.4); p = p if geo.FAR else cut(p, slab(rect(30, 37, -140, -127.5), 1.3)); g.add(p, 'steel', small=True)
    # ---- barrel jacket with holes, barrel, nut
    j = turn([(13.4, -148), (13.4, -207.5), (12, -209.5), (8.6, -209.5), (8.6, -206), (10.8, -206), (10.8, -148)], 28, (0, -86), closed=True)
    if not geo.FAR:
        for i, z in enumerate((-162, -174, -186, -198)):
            for a in range(6):
                t = turn([(3.6, 5), (3.6, 20)], 10, (0, 0), 'y'); t.data.transform(Matrix.Translation(B(z, -86)) @ Matrix.Rotation(math.radians(a * 60 + (30 if i % 2 else 0)), 4, 'Y')); j = cut(j, t)
    g.add(j, 'park', mirror=False); g.add(turn([(14.4, -148), (15.4, -149), (15.4, -152.6), (14.4, -153.6), (13, -153.6)], 28, (0, -86)), 'blued')
    g.add(turn([(6.6, -149), (6.6, -214), (8.4, -215.4), (8.4, -229.4), (7.4, -231), (4.7, -231), (4.6, -212), (.5, -212)], 20, (0, -86)), 'steel'); g.add(turn([(9.4, -217.6), (9.4, -219.4)], 20, (0, -86)), 'blued', small=True); g.add(turn([(9.4, -223.6), (9.4, -225.4)], 20, (0, -86)), 'blued', small=True)
    # ---- magazine well, guard, catch, trigger
    w = slab(rounded(rect(-132.5, -83.5, -58, -36), [0, 0, 3, 3], 3), 13.8); w = cut(w, slab(rect(-129, -87, -70, -30), 11.4)); g.add(bevel(w, 1., 2), 'mag', mirror=False)
    g.add(bevel(strip(rounded([(-85, -52), (-80, -24), (-66, -15), (-40, -15), (-24, -22), (-16, -40)], [0, 20, 22, 24, 16, 0], 6), 5, 2.6), .7, 1), 'blued'); g.add(bevel(slab(rounded([(-84, -50), (-84, -34), (-80, -28), (-77, -30), (-78, -50)], [0, 3, 2, 2, 0], 2), 4.4), .8, 1), 'steel', small=True)
    g.add(bevel(slab(rounded([(-56, -59), (-44, -59), (-43, -47), (-47.5, -36), (-55, -27), (-58, -28), (-53, -37), (-51.5, -46)], [0, 0, 6, 9, 1.4, 1.4, 9, 6], 3), 3.2), .9, 1), 'steel', 'SmgTrigger')
    # ---- grip: walnut with cut ribs, on a steel frame
    H = []; ys = [(-57, -8.5, 16, 11.4, 0), (-48, -7, 16, 11.8, 0), (-36, -4.4, 15.4, 12.2, .05)]
    def at(y): t = (y + 36) / 78; return (-4.4 + 24 * t, 15.4 + 1.6 * t, 12.2 + 1.8 * math.sin(math.pi * min(1, t * .9)), .05 + .3 * t)
    H += [(y, *v) for y, *v in ys]; y = -30
    while y < 30:
        c, dz, hw, k = at(y); H += [(y, c, dz, hw, k), (y + .9, c + .3, dz - .75, hw - .75, k), (y + 1.9, c + .6, dz - .75, hw - .75, k), (y + 2.8, c + .85, dz, hw, k)] if not geo.FAR else [(y, c, dz, hw, k)]; y += 7.4 if not geo.FAR else 20
    H += [(36, *at(36)), (42, *at(42)), (45.4, 20.6, 15.2, 11.4, .35), (47, 21, 11.4, 8, .35)]
    g.add(rings([[B(c + q[1], yy - k * q[1], q[0]) for q in se(hw, -dz, dz, 2.5, 18)] for yy, c, dz, hw, k in H], 'grip'), 'walnut_v'); g.add(turn([(4, 46), (4, 47.7), (3.2, 48.2), (.6, 48.2)], 10, (21, 0), 'y'), 'steel', small=True)
    # ---- folding wire stock: hinge, two rods, bow, shoulder plate
    g.add(bevel(slab(rounded(rect(46, 64, -104, -82), 4, 3), 11), 1.2, 2), 'park'); g.add(turn([(6.4, 10), (6.4, 13.2), (5.4, 14), (.5, 14)], 16, (56, -93), 'x'), 'steel')
    g.add(wire([(9, -96, 52), (9, -99, 70), (9, -103, 112), (9, -105, 140), (9, -103, 147), (8.4, -97, 150), (8, -80, 150.6), (8, -60, 151.4), (8.4, -46, 152), (7, -41, 152), (3.5, -39.6, 152), (0, -39.6, 152), (-.4, -39.6, 152)], 3.1, 12), 'rib')
    g.add(wire([(.5, -88, 60), (4, -86, 64), (8.2, -80, 76), (8.2, -67, 108), (8.2, -54, 140), (8, -48, 151)], 2.4, 10), 'rib')
    g.add(bevel(slab(rounded([(147, -100), (153.5, -100), (156, -44), (149.5, -44)], 2.4, 3), 13.6), 1.2, 2), 'rubber')
    for q in (-88, -72, -56): g.add(bevel(slab(rect(152.6 + (q + 100) * .04, 154.6 + (q + 100) * .04, q - 2, q + 2), 12.8), .5, 1), 'rubber', small=True)
    # ---- magazine: a straight box, leaning a little, with look-in holes and pressed lines
    k = lambda y: -(y + 50) * .07; o = lambda z, y: (z + k(y), y); m = slab([o(-127.4, -68), o(-88.6, -68), o(-88.6, 50), o(-127.4, 50)], 10.4); m = bevel(m, 2.2, 2)
    if not geo.FAR: m = cut(m, *[slab([(z + k(y), yy) for z, yy in oval(-117.5, y, 2.5, 2.5, 10)], 30) for y in (-18, 2, 22, 40)])
    g.add(m, 'mag', 'SmgMag'); g.add(bevel(slab([o(-108, -30), o(-104, -30), o(-104, 44), o(-108, 44)], 11.2), .8, 1), 'mag', 'SmgMag', small=True); g.add(bevel(slab([o(-97, -30), o(-93, -30), o(-93, 44), o(-97, 44)], 11.2), .8, 1), 'mag', 'SmgMag', small=True)
    for y in (-18, 2, 22, 40): g.add(turn([(3.3, -7.2), (3.3, 7.2)], 8, (-117.5 + k(y), y), 'x'), 'brass', 'SmgMag', small=True)
    g.add(bevel(slab(rounded([o(-130, 49), o(-86, 49), o(-86, 54), o(-130, 54)], 1, 2), 12), .8, 1), 'mag', 'SmgMag')
    # ---- bolt in the port and its knob in the groove
    g.add(bevel(slab(rounded(rect(-130, -96, -104.5, -88), 2, 3), 2.6, 9.4), .7, 1), 'steel', 'SmgBolt', False); g.add(turn([(2.7, -109), (2.7, -121), (5.2, -122.4), (5.8, -126), (5.8, -129), (4.6, -130.8), (.5, -131)], 16, (-120, 0), 'y'), 'steel', 'SmgBolt'); g.add(bevel(slab(rect(-128, -112, -118.6, -117.2), 4.8), .4, 1), 'steel', 'SmgBolt', small=True)
    return g


NAME = 'Smg'
POINTS = dict(Grip=(0, 0, 0), OffHand=(-108, -30, 0), Muzzle=(-231, -86, 0), Shell=(-105, -95, 15))
MOVES = dict(SmgMag=dict(pivot=(-108, -50, 0), move='straight down out of the well'), SmgBolt=dict(pivot=(-114, -95, 0), move='slides back along +Z', travel=.133), SmgTrigger=dict(pivot=(-50, -59, 0), move='turns about X, pulled back', turn_deg=14))
