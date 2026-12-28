"""The face: grille shell with two chrome bars, lamp housings, round lamps with projectors, the day strip under them."""
from flank import *
LX, LZ, LR = .636, .902, .088                     # headlamp: middle and radius
def zp(z): return I(z, [.70, .745, .80, .985, 1.02, 1.05], [.024, .008, 0, 0, .005, .017])
def yh(x, z):                                     # lamp housing: leaning back to the side, a soft square hollow round the lamp
    x = np.abs(x); r = ((np.abs(x-.637)/.140)**4+(np.abs(z-.879)/.150)**4)**.25; t = np.clip((1.02-r)/.24, 0, 1); q = np.hypot(x-LX, z-LZ); c = np.clip((.135-q)/.04, 0, 1)
    return -2.074+.050*(np.clip(x-.48, 0, None)/.32)**2+zp(z)+.024*t*t*(3-2*t)+.007*c*c*(3-2*c)
HOUSE = surf(lambda x, z: (x, yh(x, z), z))
def yg(x, z): return -2.092+.016*(x/.47)**2+zp(z)
SHELL = surf(lambda x, z: (x, yg(x, z), z))
GRILLE = rounded([(-.432, .772, .016), (.432, .772, .016), (.436, 1.013, .016), (-.436, 1.013, .016)], n=4)
def net(B, part, S, hole, du, slope, off=(0, .0042), w=.0022, h=.0035, seg=.05, mirror=False):
    """Expanded-metal net: two families of slanting ribbons, one 4 mm behind the other, cut to the opening."""
    P = Polygon(hole); x0, y0, x1, y1 = P.bounds; H = y1-y0
    for sgn, o in ((1, off[0]), (-1, off[1])):
        for c in np.arange(x0-H/slope, x1+H/slope, du):
            a, b = ((c, y0), (c+H/slope, y1)) if sgn > 0 else ((c, y1), (c+H/slope, y0)); g = P.intersection(LineString([a, b]))
            for l in getattr(g, 'geoms', [g]):
                if l.geom_type != 'LineString' or l.length < .004: continue
                q = np.array(l.coords); k = max(1, int(l.length/seg)); q = np.stack([q[0]+(q[-1]-q[0])*i/k for i in range(k+1)]); p, n = S(q); t = p[-1]-p[0]; t /= np.linalg.norm(t); s = np.cross(n, t)
                A, C, D = p-n*(o+h)-s*w, p-n*o, p-n*(o+h)+s*w; na, nb = n*.75-s*.66, n*.75+s*.66
                strip(B, part, [(A, na), (C, na)], mirror, closed=False); strip(B, part, [(C, nb), (D, nb)], mirror, closed=False)
def back(B, part, S, hole, d, mirror=False): T = fill(hole if hasattr(hole, 'exterior') else Polygon(hole), [], []); p, n = S(T); B.add(part, p-n*d, n, mirror)

def grille(B):
    panel(B, 'Body_Paint_Front', SHELL, rect(-.4765, .716, .4765, 1.0465, .010, 3), [GRILLE], r=.007, depth=.10, hr=.005, hdepth=.030, gu=np.linspace(-.4, .4, 9), gv=[.745, .765, .80, .985, 1.02], dirn=(0, 1, 0))
    panel(B, 'Body_Chrome', inn(SHELL, -.0035), grow(GRILLE, .0045), [grow(GRILLE, -.0095)], r=.0045, depth=.012, hr=.0045, hdepth=.022, steps=4)
    g = grow(GRILLE, -.0045); net(B, 'Body_Grille', inn(SHELL, .0180), g, .0190, .62); back(B, 'Body_JambCover', SHELL, g, .034)
    prof = rounded([(-.0122, -.012), (.0122, -.012), (.0122, .0065), (.0078, .0140), (-.0078, .0140), (-.0122, .0065)], .003, 3)
    for z in (.9215, .8650):
        for s in (1, -1): x = np.linspace(.070, .4245, 8)*s; P, n = SHELL(np.stack([x, np.full(8, z)], 1)); sweep(B, 'Body_Chrome', P-n*.006, prof, n, sharp=50)
        for s in (1, -1): x = np.linspace(.070, .424, 6)*s; P, n = SHELL(np.stack([x, np.full(6, z)], 1)); sweep(B, 'Body_TrimGloss', P-n*.0165, rounded([(-.0155, -.004), (.0155, -.004), (.0155, .007), (-.0155, .007)], .002, 2), n)
    o = (0, yg(0, .893)-.012, .893); ax = (0, -1, 0)       # the plain round piece in the middle: chrome ring, black dome, no sign
    lathe(B, 'Body_Chrome', o, ax, [(.0905, -.022), (.0905, .004), (.0890, .0085), (.0855, .0112), (.0815, .0112), (.0785, .0085), (.0770, .004), (.0770, .000)], 64)
    lathe(B, 'Body_TrimGloss', o, ax, [(.0775, .0015), (.0640, .0045), (.0400, .0078), (.0180, .0095), (0, .0098)], 48); lathe(B, 'Body_Chrome', o, ax, [(.0345, .0070), (.0338, .0102), (.0315, .0108), (.0300, .0100), (.0296, .0076)], 40)

def lamps(B):
    K = dict(mirror=True); hole = circle(LX, LZ, .0935, 56); strip_ = rounded([(.5230, .7435), (.7520, .7435), (.7520, .7765), (.5230, .7765)], .005, 3); aim = circle(.523, .905, .0098, 18)
    out = rounded([(.4835, .7165, .017), (.7950, .7165, .050), (.7955, 1.0440, .050), (.4835, 1.0505, .017)], n=8)
    panel(B, 'Body_Paint_Front', HOUSE, out, [hole, strip_, aim], r=lambda x, z: .007+.026*np.clip((x-.70)/.075, 0, 1)+.004*np.clip((z-1.0)/.03, 0, 1), depth=.135, hr=.0035, hdepth=.028, gu=np.linspace(.49, .79, 26), gv=np.linspace(.725, 1.035, 27), steps=5, seg=.03, dirn=(0, 1, 0), **K)
    lathe(B, 'Body_Rubber', on2(.523, .905, .010), (0, -1, 0), [(.0098, -.004), (.0098, .001), (.006, .004), (0, .0045)], 18, True)
    y = float(yh(LX, LZ)); o = (LX, y, LZ); ax = (0, -1, 0); n = 56
    lathe(B, 'Body_TrimGloss', o, ax, [(.0932, -.030), (.0932, -.0020), (.0918, .0010), (.0890, .0018), (.0872, .0005), (.0868, -.004)], n, True)
    # chrome bowl: 24 upright facets, then a black ring with the projector in it
    for i in range(24):
        a0, a1 = 2*np.pi*(i+.04)/24, 2*np.pi*(i+.96)/24; rows = []
        for r, d in ((.0862, -.006), (.0800, -.022), (.0690, -.034), (.0560, -.040)):
            th = np.linspace(a0, a1, 4); bow = .0025*np.sin(np.linspace(0, np.pi, 4)); P = np.stack([o[0]+np.cos(th)*r, np.full(4, y)-d-bow, o[2]+np.sin(th)*r], 1); rows.append((P, np.stack([-np.cos(th)*.7+np.sin((a0+a1)/2)*np.linspace(.35, -.35, 4), np.full(4, -.75), -np.sin(th)*.7-np.cos((a0+a1)/2)*np.linspace(.35, -.35, 4)], 1)))
        strip(B, 'Body_LampBowl', rows, True, closed=False)
    lathe(B, 'Body_LampDark', o, ax, [(.0880, -.012), (.0800, -.0310), (.0690, -.0430), (.0560, -.0490), (.0500, -.0490)], n, True)
    p = (LX, y, LZ+.006)
    lathe(B, 'Body_LampBowl', p, ax, [(.0570, -.0405), (.0540, -.0290), (.0520, -.0265), (.0490, -.0265), (.0470, -.0300)], n, True); lathe(B, 'Body_LampDark', p, ax, [(.0475, -.0290), (.0425, -.0385), (.0400, -.0385)], 40, True)
    lathe(B, 'LampFx_Head', p, ax, [(.0405, -.0400)]+[(.0400*math.cos(t), -.0385+.0235*math.sin(t)) for t in np.linspace(.15, np.pi/2, 8)], 40, True, sharp=60)
    # small high-beam reflector under the projector, thin bright ring round everything
    lathe(B, 'Body_LampBowl', (LX, y, LZ), ax, [(.0868, -.0040), (.0858, -.0062), (.0838, -.0062)], n, True)
    lathe(B, 'SeeThrough_Lens', o, ax, [(.0866*math.cos(t), -.0030+.0150*math.sin(t)) for t in np.linspace(0, np.pi/2, 7)], n, True, sharp=60)
    # the day strip: chrome tray, five round LEDs each in its own cup, clear cover
    S = inn(HOUSE, 0); tray = grow(strip_, -.0030)
    panel(B, 'Body_Chrome', inn(HOUSE, -.0008), grow(strip_, .0012), [grow(strip_, -.0034)], r=.0012, depth=.006, hr=.0012, hdepth=.0035, steps=2, **K)
    panel(B, 'Body_LampDark', inn(HOUSE, .0022), grow(strip_, -.0030), [grow(strip_, -.0044)], r=.0004, depth=.002, hr=.0006, hdepth=.0150, steps=1, **K)      # dark walls: nothing but the five lights shines
    ys = lambda x: float(yh(x, .760)); q = np.linspace(.527, .748, 8); sweep(B, 'Body_LampDark', [(x, ys(x)+.0165, .760) for x in q], rounded([(-.0142, -.002), (.0142, -.002), (.0142, .0012), (-.0142, .0012)], .001, 2), (0, -1, 0), **K)
    for i in range(5):                                # five even round LEDs, each in a thin bright ring, on a dark floor
        x = .5475+.0450*i; c = (x, ys(x)+.0135, .760); lathe(B, 'Body_LampBowl', c, ax, [(.0122, -.0010), (.0122, .0040), (.0116, .0046), (.0108, .0046), (.0104, .0036)], 24, True)
        lathe(B, 'LampFx_Drl', c, ax, [(.0106, .0036), (.0098, .0052), (.0072, .0066), (0, .0074)], 24, True, sharp=60)
    panel(B, 'SeeThrough_Lens', inn(HOUSE, .0030), grow(strip_, -.0032), r=.0005, depth=.001, gu=np.linspace(.53, .745, 6), steps=1, **K)
def closers(B): block(B, 'Body_Under', (.459, -2.004, .885), (.10, .010, .31), .002, mirror=True); block(B, 'Body_Under', (0, -.790, 1.05), (1.52, .010, .24), .002)
def on2(x, z, d): return (x, float(yh(x, z))+d, z)
def build(B, _): grille(B); lamps(B); closers(B)
