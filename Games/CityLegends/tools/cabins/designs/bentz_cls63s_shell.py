"""bentz_cls63s: black suede roof and pillars, sun roof, belts, visors, lamp unit, mirror, parcel shelf, carpets."""
from bentz_cls63s_doors import *
ROOF, CARPET, BELT = (36, 36, 39), (24, 24, 26), (38, 38, 41)
RZ_ = A(-.330, -.30, -.20, -.10, 0, .10, .30, .50, .70, .80, .90, 1.0, 1.08, 1.14); RH = A(.588, .600, .624, .644, .660, .672, .676, .676, .674, .664, .648, .630, .612, .600)
RX = A(0, .20, .38, .50, .57, .610, .632, .645); RD = A(0, -.003, -.012, -.024, -.038, -.052, -.070, -.095)
def strip(c, s, rows, col, part, out, crease=50): c.add(part, facing(grid(np.array([[[s*x, y, z] for x, z in r] for y, r in rows])), out), col, crease=crease)
def shell(c, car):
    add = c.add; X = np.r_[-RX[:0:-1], RX]; dy = np.r_[RD[:0:-1], RD]; hole = (-.38, .38, -.10, .30); G = np.array([[[x, y+d, z] for x, d in zip(X, dy)] for z, y in zip(RZ_, RH)]); g = facing(skin(G, [inside(x=(-.38, .38), z=(-.10, .30))]), (0, -1, 0)); add('Suede', g, tone(g[0], ROOF, .10, .2, 3), crease=60)
    # the sun roof: soft frame, its blind pulled shut, the grip in the blind
    zz = [z for z in RZ_ if -.11 < z < .31]; h = lambda z: float(np.interp(z, RZ_, RH)); e = lambda x: np.interp(abs(x), RX, RD); rim_ = [(x, h(-.10)+e(x), -.10) for x in (-.38, -.20, 0, .20, .38)]+[(.38, h(z)+e(.38), z) for z in (0, .10)]+[(x, h(.30)+e(x), .30) for x in (.38, .20, 0, -.20, -.38)]+[(-.38, h(z)+e(.38), z) for z in (.10, 0)]
    add('Leather', tube(np.array(rim_)+A(0, .001, 0), .0062, 6, (0, 1, 0), True, caps=False), (26, 26, 28)); G = np.array([[[x, h(z)+e(x)+.018, z] for x in (-.385, -.2, 0, .2, .385)] for z in (-.106, 0, .10, .306)]); g = facing(grid(G), (0, -1, 0)); add('Suede', g, tone(g[0], (30, 30, 32), .10, .2, 5)); lay(c, 'Hard', rect(.110, .026, .010, 3), Fr.look((0, h(-.05)+.017, -.055), (0, -1, 0), (0, 0, -1)), .0040, .008, .0024, LOW)
    for s in (-1, 1):
        # front pillar, in suede, down to the dash's end
        a = A((.200, -1.000, .728), (.25, -.938, .728), (.30, -.851, .722), (.35, -.766, .706), (.40, -.678, .688), (.45, -.587, .668), (.50, -.486, .648), (.55, -.374, .626), (.578, -.300, .612)); strip(c, s, [(y, ((x-.030, z+.004), (x-.034, z+.022), (x-.024, z+.046), (x-.004, z+.064), (x+.014, z+.074))) for y, z, x in a], ROOF, 'Suede', (-s, 0, .6))
        # rail over the doors
        q = [(-.32, .585, .626), (-.18, .588, .634), (0, .592, .640), (.20, .594, .642), (.45, .592, .642), (.70, .578, .640), (.88, .552, .642), (1.02, .520, .646), (1.14, .490, .650)]; add('Suede', facing(grid(np.array([[[s*(x-.012), y+.024, z], [s*(x-.014), y+.006, z], [s*(x-.004), y-.012, z], [s*(x+.018), y-.018, z]] for z, y, x in q])), (-s, -.4, 0)), ROOF, crease=60)
        # middle pillar: leather-like foot, suede above, belt loop
        strip(c, s, [(y, ((x+.030, z+.050-w), (x+.004, z+.054-w), (x-.004, z+.064-w), (x-.004, z+.128+w), (x+.004, z+.138+w), (x+.030, z+.142+w))) for y, x, z, w in ((-.480, .775, .070, .02), (-.20, .775, .070, .01), (.20, .770, .075, 0), (.30, .764, .082, 0))], SOFT, 'Leather', (-s, 0, 0)); strip(c, s, [(y, ((x+.020, z+.050), (x+.004, z+.054), (x-.004, z+.064), (x-.004, z+.128), (x+.004, z+.138), (x+.020, z+.142))) for y, x, z in ((.30, .764, .082), (.40, .738, .105), (.50, .690, .140), (.585, .636, .170))], ROOF, 'Suede', (-s, 0, 0))
        f = Fr.look((s*.708, .455, .222), (-s, -.42, 0)); lay(c, 'Hard', rect(.040, .110, .010, 3), f, .0060, .008, .0030, LOW); add('Hard', rbox(.062, .024, .018, .006), (18, 18, 20), f.at(0, .010, .018)); belt(c, [(s*.678, .455, .222), (s*.690, .32, .232), (s*.704, .14, .240), (s*.716, -.10, .240), (s*.722, -.40, .236)], .046, BELT, nrm=(-s, 0, 0)); add('Detail', plate(rect(.026, .050, .005, 2), .003, .0008), fr=Fr.look((s*.6900, .060, .240), (-s, 0, 0)), sw='satin'); add('Hard', rbox(.054, .024, .022, .004), (18, 18, 20), Fr.look((s*.6960, .098, .240), (-s, 0, 0)))
        rearside(c, s)
        for z in (-.030, .560): e_ = np.array([(s*.634, .585, z-.105), (s*.612, .578, z-.088), (s*.604, .574, z-.060), (s*.604, .574, z+.060), (s*.612, .578, z+.088), (s*.634, .585, z+.105)]); add('Hard', sweep(spline(e_, 11), circle(1, 8)*[.0080, .0110], (0, 1, 0)), (30, 30, 32), None, 60)
        visor(c, Fr((s*.335, .5890, -.2750), (1, 0, 0), (0, -.30, -.95)), .420, .150, (40, 40, 43), t=.016)
    f = Fr.look((0, .6060, -.2150), (0, -1, .20), (0, 0, -1)); add('Hard', plate(rect(.146, .196, .016, 4), .024, .006), SOFT, f.at(0, 0, .004)); picture(c, 'over', f.at(0, 0, .0080), .128, .176, .010, .004, .001)
    mirror_in(c, Fr.look((0, .505, -.395), (-.34, -.10, 1)), w=.250, h=.064, stem=(0, .575, -.415), part='Detail'); add('Hard', rbox(.080, .060, .034, .012), LOW, Fr.look((0, .572, -.425), (0, -.45, 1))); roomlamp(c, Fr.look((0, .6720, .720), (0, -1, 0), (0, 0, -1)))
    floor(c)
def rearside(c, s):
    """Between door and rear seat: the slanted side pad with its thread, the sail panel, shelf end, belt."""
    add = c.add; Y = A(-.42, -.340, -.30, -.22, -.10, .02, .17, .262); strip(c, s, [(float(y), ((.800, float(zend(y))+.004), (.752, float(zend(y))+.008), (.736, float(zend(y))+.022), (.700, float(zend(y))+.080), (.640, max(1.02+.40*(y+.2), float(zend(y))+.16)), (.600, max(1.12+.40*(y+.2), float(zend(y))+.24)))) for y in Y], BLK, 'Leather', (-s, .1, -.5), 60)
    strip(c, s, [(y, ((x+.020, z), (x-.006, z+.006), (x-.018, z+.030), (x2, z2), (x2-.02, z2+.02))) for y, x, z, x2, z2 in ((.262, .790, 1.020, .690, 1.770), (.330, .776, 1.050, .674, 1.745), (.40, .748, .990, .668, 1.552), (.48, .706, .930, .650, 1.345), (.535, .672, .880, .636, 1.180))], ROOF, 'Suede', (-s, 0, -.2), 60)
    f = Fr.look((s*.640, .370, 1.330), (-s, .5, -.2)); add('Hard', rbox(.062, .024, .018, .006), (18, 18, 20), f); belt(c, [(s*.628, .368, 1.325), (s*.602, .262, 1.235), (s*.590, .120, 1.120), (s*.586, -.030, 1.035), (s*.590, -.150, .975)], .046, BELT, nrm=(-s*.45, .35, -1)); add('Hard', rbox(.054, .024, .022, .004), (18, 18, 20), Fr.look((s*.5880, .040, 1.062), (-s*.45, .35, -1)))
def floor(c):
    add = c.add
    G = np.array([[[x, y+d, z] for x, d in zip((-.690, -.660, -.60, -.40, 0, .40, .60, .660, .690), (.0, .0, -.004, -.006, -.006, -.006, -.004, 0, 0))] for z, y in ((.300, .272), (1.262, .2520), (1.292, .268), (1.33, .272), (1.55, .302), (1.765, .334))][1:]); g = facing(grid(G), (0, 1, 0)); add('Suede', g, tone(g[0], (30, 30, 32), .10, .2, 9), crease=40)
    [meshed(c, 'Detail', 'mesh', rect(.240, .120, .05, 4), Fr.look((x, .2960, 1.53), (0, .99, -.145), (0, 0, -1)), .0060, .010, .0030, .055) for x in (-.36, .36)]
    FL = [(-1.080, -.120), (-1.040, -.240), (-.985, -.360), (-.900, -.452), (-.800, -.520), (-.700, -.532), (-.20, -.532), (.40, -.532), (.560, -.520), (.700, -.500), (.900, -.440), (1.060, -.430)]
    for s in (-1, 1):
        g = facing(grid(np.array([[[s*x, y, z] for x in (0, .10, .30, .50, .690, .760)] for z, y in FL])), (0, 1, .2)); add('Carpet', g, tone(g[0], CARPET, .25, .06, 9), crease=50)
        for z0, z1 in ((-.760, -.200), (.300, .620)): f = Fr.look((s*.425, float(np.interp((z0+z1)/2, *zip(*FL)))+.0005, (z0+z1)/2), (0, 1, .03 if z0 > 0 else 0), (0, 0, -1)); o = rect(.480, z1-z0, .05, 3); g = plate(o, .012, .005); add('Carpet', g, tone(g[0], (31, 31, 33), .2, .05, 4), f.at(0, 0, .009)); add('Leather', tube(f(np.c_[inset(o, .004), np.full(len(o), .0110)]), .0030, 4, f.z, True, caps=False), (40, 40, 43))
        # sill: soft plastic with a plain steel plate (no word on it), side wall of the foot well, kick panel
        for z0, z1 in ((-.900, .080), (.230, .440)): add('Hard', facing(grid(np.array([[[s*.745, -.535, z], [s*.760, -.470, z], [s*.775, -.440, z], [s*.800, -.428, z], [s*.845, -.430, z]] for z in np.linspace(z0, z1, 4)])), (-s, 1, 0)), (28, 28, 30), crease=50)
        add('Detail', bar(.024, .420, .003, .001), fr=Fr.look((s*.8130, -.4275, -.420), (0, 1, 0), (0, 0, -1)), sw='satin'); add('Carpet', facing(grid(np.array([[[s*.752, y, z] for z in (-1.08, -.96, -.890)] for y in (-.52, -.30, -.10, .06)])), (-s, 0, 0)), CARPET)
    # bulkhead above the feet, dark: nothing shines through under the dash
    add('Carpet', facing(grid(np.array([[[x, y, z] for x in (-.752, -.4, 0, .4, .752)] for y, z in ((-.125, -1.080), (.03, -1.085), (.190, -1.060))])), (0, 0, 1)), (15, 15, 16)); add('Carpet', facing(grid(np.array([[[x, y, z] for x in (-.68, -.3, 0, .3, .68)] for y, z in ((-.445, .985), (-.30, .985), (-.255, 1.02))])), (0, 0, -1)), CARPET)
