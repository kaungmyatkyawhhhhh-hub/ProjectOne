"""footway_mesh.py (28 Dec 2026): the eight ready groups that stand on Yangon's pavements, each one mesh, at most 700 triangles.
    sh tools/swarm/slot.sh python tools/yangon/city/footway_mesh.py     (after footway_sheet.py)
-> imports/sync/dress28/footway.glb (studs; pivot = the ground, middle of the back edge; front -Z) and build/dress28/footway/size.json"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from footway_mesh_a import *

R = np.random.default_rng(5)
G = .018                                    # the least gap between faces that lie on each other (0.05 studs)


def legs(k, x0, x1, z0, z1, h, r=.02, cell='leg'):
    for x in (x0, x1):
        for z in (z0, z1):
            k.box((x - r, 0, z - r), (x + r, h, z + r), cell, 'tb', r=(0, 0, .3, 1))


def tea():
    k = Kit()
    k.box((-.48, .50, -.92), (.48, .535, -.42), 'plank', top='plank'); legs(k, -.42, .42, -.86, -.48, .50, .022)
    k.box((-.44, .42, -.885), (.44, .48, -.865), 'leg', 'tb'); k.box((-.44, .42, -.475), (.44, .48, -.455), 'leg', 'tb')
    for x, z, a, c, h in ((-.26, -.19, .2, 'r', .42), (.30, -.18, -.3, 'r', .42), (-.24, -1.11, .1, 'b', .40), (.36, -1.10, .5, 'g', .42), (.76, -.62, .25, 'r', .42)):
        k.stool(x, z, a, h, c)
    k.stool(-.84, -.70, .15, .34, 'g')
    k.lathe([(.036, .335), (.040, .29), (.066, .245), (.070, .03), (.062, 0)], 9, 'therm', (.10, .535, -.60)); k.cap(.036, .335, 6, 'steel', (.10, .535, -.60))
    k.tube((.168, .60, -.60), (.168, .75, -.60), .008, 'black', 3)
    for x, z in ((-.30, -.55), (-.18, -.80), (.26, -.80), (.37, -.62)):              # cups on saucers, tea inside
        k.cap(.058, .012, 6, 'white', (x, .535, z)); k.lathe([(.036, .062), (.024, .014)], 6, 'white', (x, .535, z)); k.cap(.033, .05, 6, 'therm', (x, .535, z), z=.1)
    k.lathe([(.115, .03), (.07, .004)], 9, 'white', (-.02, .535, -.77)); k.cap(.112, .028, 9, 'fried', (-.02, .535, -.77), .045)
    k.lathe([(.034, .10), (.034, 0)], 6, 'tubr', (-.38, .535, -.72)); k.cap(.034, .10, 6, 'card', (-.38, .535, -.72))
    return k


def snack():
    k = Kit()
    k.box((-.85, .70, -1.02), (.85, .735, -.34), 'plank'); legs(k, -.80, .80, -.97, -.39, .70, .025)
    k.quad((.87, .69, -1.04), (-.87, .69, -1.04), (-.87, .30, -1.055), (.87, .30, -1.055), 'cloth', two=G)
    k.quad((.87, .69, -.34), (.87, .69, -1.04), (.88, .32, -1.04), (.88, .32, -.34), 'cloth', (0, 0, .4, 1), two=G)
    k.quad((-.87, .69, -1.04), (-.87, .69, -.34), (-.88, .32, -.34), (-.88, .32, -1.04), 'cloth', (.6, 0, 1, 1), two=G)
    a, b, c, d = (.82, .96, -.36), (-.82, .96, -.36), (-.82, .80, -1.0), (.82, .80, -1.0)         # cartons, tilted to the buyer
    k.quad(a, b, c, d, 'tray'); k.quad(d, c, (-.82, .737, -1.0), (.82, .737, -1.0), 'card', two=0)
    k.quad(a, d, (.82, .737, -1.0), (.82, .737, -.36), 'card'); k.quad(c, b, (-.82, .737, -.36), (-.82, .737, -1.0), 'card')
    k.quad((.84, 2.20, -.30), (-.84, 2.20, -.30), (-.84, 1.19, -.27), (.84, 1.19, -.27), 'hang', two=G)
    k.quad((.90, 2.06, -.34), (.93, 2.02, -1.12), (.93, 1.26, -1.10), (.90, 1.24, -.34), 'hang', (0, 0, .52, .88), two=G)
    k.quad((.10, 2.02, -.62), (-.80, 2.00, -.70), (-.80, 1.42, -.70), (.10, 1.42, -.62), 'hang', (.46, 0, 1, .66), two=G)
    n, m = 7, 5                                                                        # the tarp sags between wall and poles
    P = lambda i, j: (1.12 - 2.24 * i / n, 2.62 - .42 * j / m - .16 * math.sin(math.pi * i / n) * (.35 + .65 * j / m) - .10 * math.sin(math.pi * j / m) + .012 * math.sin(i * 2.3 + j), -.02 - 1.27 * j / m)
    def nr(i, j):
        e = .01; f = lambda i, j: np.array(P(i, j)); q = np.cross(f(i, j + e) - f(i, j - e), f(i + e, j) - f(i - e, j)); return q / np.linalg.norm(q)
    for i in range(n):
        for j in range(m):
            q = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]; N4 = [nr(*q[t]) for t in (0, 3, 2, 1)]
            k.quad(*(P(*t) for t in q), 'tarp', (i / n, j / m, (i + 1) / n, (j + 1) / m), nm=N4)
            k.face([np.subtract(P(*q[t]), (0, G, 0)) for t in (1, 2, 3, 0)], [(q[t][0] / n, q[t][1] / m) for t in (1, 2, 3, 0)], 'tarp', [-nr(*q[t]) for t in (1, 2, 3, 0)])
    for s in (1, -1):
        e = P(0 if s > 0 else n, m)
        k.tube((s * .99, .02, -1.12), (e[0] - s * .02, e[1] + .05, e[2] + .03), .021, 'pipe', 5)
        k.lathe([(.088, .17), (.078, 0)], 7, 'white', (s * .985, 0, -1.12)); k.cap(.085, .165, 7, 'conc', (s * .985, 0, -1.12))
        k.tube((s * 1.10, 2.60, -.03), (e[0], e[1] + .02, e[2]), .008, 'rope', 3)
    k.box((-.62, 0, -.80), (-.14, .30, -.46), 'card', 'bk'); k.box((-.02, 0, -.78), (.40, .24, -.44), 'card', 'bk')
    k.stool(.58, -.17, .2, .42, 'g')
    return k


def cart():
    k = Kit(); z0, z1 = -.88, -.32
    k.box((-.60, .36, z0), (.60, .86, z1), 'cartb', 'b', top='steel')
    k.box((-.64, .86 + G, z0 - .05), (.64, .90, z1 + .02), 'steel', '')
    k.box((-.58, .90 + G, z0 + .02), (.58, 1.50, z1 - .02), 'glass', 'btlr')
    for x, a, b in ((.58, z1 - .02, z0 + .02), (-.58, z0 + .02, z1 - .02)):
        k.quad((x, 1.50, a), (x, 1.50, b), (x, .918, b), (x, .918, a), 'glass', (0, 0, .5, 1) if x > 0 else (.5, 0, 1, 1))
    k.box((-.63, 1.50 + G, z0 - .03), (.63, 1.555, z1 + .03), 'steel')
    for x in (-.655, .655):                                                            # wheels
        k.quad((x, .60, -.30), (x, .60, -.90), (x, 0, -.90), (x, 0, -.30), 'wheel') if x > 0 else k.quad((x, .60, -.90), (x, .60, -.30), (x, 0, -.30), (x, 0, -.90), 'wheel')
        x2 = x - .03 * np.sign(x)
        k.quad((x2, .60, -.90), (x2, .60, -.30), (x2, 0, -.30), (x2, 0, -.90), 'wheel') if x > 0 else k.quad((x2, .60, -.30), (x2, .60, -.90), (x2, 0, -.90), (x2, 0, -.30), 'wheel')
    k.tube((-.66, .30, -.60), (.66, .30, -.60), .018, 'pipe', 4)
    for x in (-.52, .52):
        k.tube((x, .37, -.84), (x, 0, -.86), .018, 'pipe', 4)
    for z in (-.82, -.38):
        k.tube((-.60, .78, z), (-.92, .84, z), .016, 'pipe', 4)
    k.tube((-.92, .84, -.86), (-.92, .84, -.34), .016, 'pipe', 5)
    # the umbrella: its pole stands in a tin beside the cart; it reaches further out than the cart, above everybody's head
    c, y, r = (.36, 0, -.97), 2.52, .93
    k.tube((.36, .03, -.975), (.36, y, -.97), .017, 'pipe', 5); k.lathe([(.11, .14), (.12, 0)], 8, 'conc', (.36, 0, -1.02 + .05)); k.cap(.11, .14, 8, 'conc', (.36, 0, -.97))
    n = 8; pt = lambda i, f, h: (c[0] + math.cos(2 * math.pi * i / n) * r * f, y + h, c[2] + math.sin(2 * math.pi * i / n) * r * f)
    uv = lambda i, f: (.5 + math.cos(2 * math.pi * i / n) * f * .48, .5 + math.sin(2 * math.pi * i / n) * f * .48)
    for i in range(n):
        for f0, f1, h0, h1 in ((0, .55, 0, -.13), (.55, 1, -.13, -.34)):
            Q, T = [pt(i + 1, f0, h0), pt(i + 1, f1, h1), pt(i, f1, h1), pt(i, f0, h0)], [uv(i + 1, f0), uv(i + 1, f1), uv(i, f1), uv(i, f0)]
            if f0 == 0: Q, T = Q[:3], T[:3]
            k.face(Q, T, 'umb'); k.face([np.subtract(q, (0, G, 0)) for q in Q[::-1]], T[::-1], 'umb')
        for sd in (0, 1):                                                                # the hanging rim, in its panel's own colour
            Q, T = [pt(i + 1, 1, -.34), pt(i + 1, 1.01, -.46), pt(i, 1.01, -.46), pt(i, 1, -.34)], [uv(i + .97, .84), uv(i + .97, .97), uv(i + .03, .97), uv(i + .03, .84)]
            if sd: Q, T = [(c[0] + (q[0] - c[0]) * .98, q[1], c[2] + (q[2] - c[2]) * .98) for q in Q[::-1]], T[::-1]
            k.face(Q, T, 'umb')
    k.lathe([(.16, .27), (.125, 0)], 9, 'tubb', (-.86, 0, -.62)); k.cap(.15, .22, 9, 'greens', (-.86, 0, -.62), .05)
    k.stool(.88, -.22, .3, .42, 'r'); k.stool(.86, -1.05, .1, .42, 'b')
    for x, col in ((-.42, 'tubr'), (-.30, 'white'), (.10, 'tubb')):
        k.lathe([(.034, .17), (.045, 0)], 6, col, (x, 1.556, -.62)); k.cap(.034, .17, 6, 'steel', (x, 1.556, -.62))
    return k
