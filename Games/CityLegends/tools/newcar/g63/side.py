"""Wings, doors, pillars, rear quarters, windows, arches, trims, hinges, handles, steps, side pipes. Left side built, right side mirrored."""
from dims import *
from shapely.geometry import LineString
from shapely.ops import unary_union

def openings():                                  # what the arches take out of the sheet metal (wider than the opening: the flare covers the edge)
    out = []
    for a in (ARCH1, ARCH2): out.append(Polygon(np.vstack([a, [(a[-1][0], .1), (a[0][0], .1)]])).buffer(.050, quad_segs=8))
    return out
def innx(S, d): return lambda q: (S(q)[0]-np.array([d, 0, 0]), S(q)[1])      # straight in: layers one behind the other never cross at the body's creases
def on(S, y, z, off=0): P, n = S(np.array([y, z], float)); return P+n*off, n
def build(B, B2):
    """B: mirrored parts are laid for both sides. B2 is the same bag."""
    D1, D2 = Polygon(DOOR1), Polygon(DOOR2); A1, A2 = openings(); K = dict(mirror=True)
    # wing: from the lamp housing to the door
    w = Polygon([(-1.950, .56), (-1.950, 1.33), (-.815, 1.33), (-.815, 1.13), (-.763, 1.10), (-.763, .43), (-1.0, .43)]).difference(A1).difference(box(-3, 0, -1.95, 2))
    slot = rounded([(-1.185, 1.017, .012), (-.965, 1.017, .012), (-.925, 1.088, .012), (-1.150, 1.088, .012)], n=4)
    for o, h in pieces(w, .01): panel(B, 'Body_Paint_Wing', WING, o, h+[slot] if Polygon(o).contains(Polygon(slot)) else h, r=.004, depth=.035, hdepth=.03, gu=[-1.8, -1.65, -1.5, -1.35, -1.2, -1.05, -.9], gv=around(.753, .758)+[1.0]+[1.1+.03*i/4 for i in range(5)]+[1.2, 1.27], **K)
    # the grille in the wing's slot: five slanted black blades
    panel(B, 'Body_Trim', inn(WING, .028), grow(slot, .003), r=.001, depth=.002, **K)
    for i in range(5):
        z = 1.026+.0135*i; k = (z-1.017)/.071; p = [on(WING, y, z, -.012)[0] for y in np.linspace(-1.183+.034*k, -.967+.040*k, 6)]
        sweep(B, 'Body_TrimGloss', p, rounded([(-.012, -.010), (.004, .002), (.004, .007), (-.012, -.004)], .002, 2), **K)
    ring(B, 'Body_TrimGloss', WING, slot, .006, .0052, **K)
    # doors: skin with a rolled edge, a closed back, window with its rubber
    for tag, d, win in (('L|', DOOR1, WIN1), ('L2|', DOOR2, WIN2)):
        panel(B, tag+'Body_Paint_Door', SIDE, d, [win], r=.006, depth=.041, hr=.004, hdepth=.024, gu=np.arange(-.7, 1.1, .15), gv=GZ+[1.4, 1.6], steps=4, dirn=(-1, 0, 0), **K)
        panel(B, tag+'Body_JambCover', flip(innx(SIDE, .041)), grow(d, -.004), [grow(win, -.006)], r=0.0005, depth=-.0, hdepth=-.017, gu=np.arange(-.7, 1.1, .15), gv=GZ+[1.4, 1.6], **K)
        glass(B, tag, SIDE, win, .010, **K)
    # quarter
    q0 = [(1.111, .985), (1.113, 1.155), (1.082, 1.80), (1.080, 1.858), (UB+.186, 1.858), (UB+.186, .597), (1.60, .597), (.860, .500), (.868, .497)]
    q = Polygon(rounded([(.834, .505, .02), (1.108, .962, .09), (1.109, 1.155, .3), (1.077, 1.858, 0), (UB+.222, 1.858, 0), (UB+.222, .597, 0), (1.95, .597, 0), (1.95, .4, 0), (.86, .4, 0)], n=6)).difference(A2)
    lamp = rect(UB+.003, .655, UB+.222+.05, .775, .001)                 # the tail lamp stands in the lower corner: sheet stays behind it
    for right in (0, 1):
        T = Bag(); flap = rounded([(1.885, .800), (2.010, .800), (2.010, .905), (1.885, .905)], .018, 4)
        for o, h in pieces(q, .01): panel(T, 'Body_Paint_Quarter', QUART, o, h+[WIN3]+([flap] if right else []), r=.004, depth=.035, hdepth=.020, gu=GU_Q, gv=GZ+[1.4, 1.6], seg=.08)
        if right: panel(T, 'Body_Paint_Quarter', QUART, grow(flap, -.003), r=.003, depth=.012); panel(T, 'Body_JambCover', inn(QUART, .012), grow(flap, .003), r=.0005, depth=.001)
        glass(T, '', QUART, WIN3, .017)
        for k, v in T.d.items():
            for P, N in v: m = np.array([-1, 1, 1.]) if right else 1; B.d.setdefault(k, []).append((P[:, ::-1]*m, N[:, ::-1]*m) if right else (P, N))
    # the frame round the doors: screen pillar, rail under the gutter, pillar between the doors, sill
    f = Polygon([(-.80, .43), (.90, .43), (1.12, .97), (1.12, 1.857), (YW(1.857)+.006, 1.857), (YW(1.19)+.006, 1.19), (-.80, 1.17)])
    f = f.difference(unary_union([D1.buffer(.005), D2.buffer(.005), Polygon([(-3, 0), (-.759, 0), (-.759, 1.186), (-3, 1.186)]), q.buffer(.005)])).buffer(-.004).buffer(.004).simplify(.0003)
    for o, h in pieces(f, 2e-4): panel(B, 'Body_Paint_Frame', SIDE, o, h, r=.0025, depth=.050, gv=GZ+[1.4, 1.6], steps=2, dirn=(-1, 0, 0), **K)
    for d, win in ((DOOR1, WIN1), (DOOR2, WIN2)):                                  # the shut face behind each door: no light through the gap
        panel(B, 'Body_Paint_Frame', innx(SIDE, .0495), grow(d, .014), [grow(d, -.026)], r=.0005, depth=.060, hr=.004, hdepth=.060, gu=np.arange(-.7, 1.1, .15), gv=GZ+[1.4, 1.6], steps=2, dirn=(-1, 0, 0), **K)
        rub = grow(d, -.014); P, n = innx(SIDE, .0495)(densify(rub, .1)); tube(B, 'Body_Seal', P, .0035, 6, closed=True, up=(1, 0, 0), **K)

def ring(B, part, S, loop, w, h, mirror=True, lift=0):                              # a flat frame round an opening
    panel(B, part, inn(S, -h-lift), grow(loop, w), [grow(loop, -.0005)], r=min(h*.8, .003), depth=h+.001, hdepth=h+.004, steps=2, mirror=mirror)
def glass(B, tag, S, win, w, mirror=False):
    T = Bag(); inner = grow(win, -w)
    panel(T, 'Body_Rubber', inn(S, .003), grow(win, -.0015), [inner], r=.003, depth=.02, hr=.003, hdepth=.014, steps=3, seg=.2)
    panel(T, 'SeeThrough_Window', inn(S, .011), grow(win, -w+.004), r=.0004, depth=.0008, gv=[1.4, 1.6], steps=1, seg=.2)
    for k, v in T.d.items():
        for P, N in v: B.add(tag+k, P, N, mirror)
