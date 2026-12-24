"""mc_int2026.py (2026-12-24): the Myanmar Plaza atrium and the Melia Yangon lobby as they look in 2025-2026 clips (owner,
28 Nov 2026: "the myanmar plaza , melia , sedona interiors are inaccurate rn" + "also dont mess up with outdated pics").
Called by mc3d.py when INT26 is on (1:1 only). Dated sources, counts and heights: vault note
"City Legends/2026-12-24 Myanmar Plaza and Melia interiors.md".

Everything here is in TRUE studs (3 a metre). The mall is laid round the void's centre, the lobby round the Melia's
street door (KEEP frames): world X = OX1 + 1.875 * anchor x + (x - anchor x), Z the same with the sign turned.
Material groups are this file's own (GROUPS26, with the MaterialVariant to wear); UVTRI holds the triangles that carry
picture coordinates (sign bands, void ribbons); TEXTS the plain-text plates made as SurfaceGuis in Studio.
"""
import math
import random

from shapely.geometry import LineString, Point, Polygon, box as sbox

from geom3d import _keep_spans, ccw, ellipse, offset_poly, outward

M = None          # the running mc3d module (set by mc3d.py: works for `python mc3d.py` and for an import)
G, W_, O = "YgnGranitePolished", "YgnMarbleVein", "YgnOakVeneer"

# code: (Material, rgb, transparency, reflectance, cast shadow, MaterialVariant). Variant maps are light grey: the colour
# here is the wanted colour divided by the map's mean (granite 0.59, marble 0.94, oak 0.85).
GROUPS26 = {
    # the mall
    "GRC": ("Granite", (214, 210, 203), 0.0, 0.0, True, G),          # square columns, grey speckled granite
    "OKM": ("Wood", (204, 140, 80), 0.0, 0.0, False, O),             # void edges, GF-1F escalator sides: wood veneer
    "WDS": ("Wood", (232, 164, 100), 0.0, 0.0, False, O),            # the ceiling's wood band (corner colours = lamp pools)
    "HRL": ("Wood", (124, 60, 38), 0.0, 0.0, False, O),              # red-brown timber handrail
    "SPS": ("Metal", (150, 152, 156), 0.0, 0.0, False, None),        # flat steel posts
    "GLC": ("Glass", (214, 228, 226), 0.78, 0.0, False, None),       # clear glass
    "GLF": ("Glass", (196, 212, 220), 0.4, 0.0, False, None),        # frosted lower part of the balustrade
    "GYG": ("Glass", (186, 212, 60), 0.4, 0.0, False, None),         # GF-1F escalators: yellow-green glass sides
    "NVY": ("SmoothPlastic", (30, 34, 104), 0.0, 0.0, False, None),  # 1F-2F escalators: navy wrap
    "LGW": ("SmoothPlastic", (206, 208, 210), 0.0, 0.0, False, None),  # 2F-3F escalators: light grey
    "YLN": ("SmoothPlastic", (226, 190, 40), 0.0, 0.0, False, None),  # yellow step edges, the line inside the balustrade
    "CGR": ("SmoothPlastic", (204, 206, 206), 0.0, 0.0, False, None),  # open-grid metal ceiling
    "CGL": ("SmoothPlastic", (146, 150, 152), 0.0, 0.0, False, None),  # its bars' shadows
    "LT2": ("Neon", (224, 220, 208), 0.0, 0.0, False, None),         # lamps
    "ACG": ("SmoothPlastic", (212, 212, 208), 0.0, 0.0, False, None),  # air-con diffusers
    "ACD": ("SmoothPlastic", (84, 84, 84), 0.0, 0.0, False, None),   # their slots, ceiling slots
    "EXS": ("Neon", (28, 150, 74), 0.0, 0.0, False, None),           # green exit signs
    "TNT": ("Fabric", (232, 234, 238), 0.0, 0.0, False, None),       # the fair's wavy canopies
    "STW": ("SmoothPlastic", (236, 236, 234), 0.0, 0.0, False, None),  # the fair's white frames
    "BCL": ("Fabric", (32, 32, 36), 0.0, 0.0, False, None),          # black table cloth
    "SG1": ("SmoothPlastic", (255, 255, 255), 0.0, 0.0, False, None),  # shop bands GF + 1F (picture)
    "SG2": ("SmoothPlastic", (255, 255, 255), 0.0, 0.0, False, None),  # shop bands 2F + 3F, hanging floor signs
    "RB1": ("SmoothPlastic", (255, 255, 255), 0.0, 0.0, False, None),  # 1F: the LED ribbon (picture)
    "RB3": ("SmoothPlastic", (255, 255, 255), 0.0, 0.0, False, None),  # 3F: the magenta ribbon (picture)
    # goods and small colours (both places)
    "C1A": ("Fabric", (176, 60, 62), 0.0, 0.0, False, None),
    "C2B": ("Fabric", (62, 92, 148), 0.0, 0.0, False, None),
    "C3C": ("Fabric", (222, 208, 180), 0.0, 0.0, False, None),
    "C4D": ("Fabric", (48, 50, 56), 0.0, 0.0, False, None),
    "C5E": ("Fabric", (92, 136, 108), 0.0, 0.0, False, None),
    "C6F": ("Fabric", (222, 168, 62), 0.0, 0.0, False, None),
    # the Melia lobby
    "OKW": ("Wood", (214, 158, 94), 0.0, 0.0, False, O),             # smooth oak veneer walls, slats, gallery band
    "OKB": ("Wood", (232, 174, 104), 0.0, 0.0, False, O),            # the round gallery's band, panel by panel
    "OKC": ("Wood", (212, 156, 86), 0.0, 0.0, False, O),             # the timber ceiling strip along the east wall
    "TKR": ("Wood", (194, 128, 68), 0.0, 0.0, True, O),              # round and square teak columns
    "FOK": ("Wood", (208, 152, 92), 0.0, 0.0, False, O),             # oak furniture
    "FTK": ("Wood", (222, 150, 82), 0.0, 0.0, False, O),              # the folding screens by the bar
    "FTP": ("Wood", (212, 142, 77), 0.0, 0.0, False, O),              # their panels (even light: no corner shadow bleeding in)
    "MWV": ("Marble", (252, 251, 248), 0.0, 0.0, False, W_),         # white veined marble: walls, desks
    "MFC": ("Marble", (244, 234, 214), 0.0, 0.0, False, W_),         # the cream polished marble floor
    "SKS": ("SmoothPlastic", (104, 102, 98), 0.0, 0.0, False, None),  # grey stone skirting, stone faces of the round columns
    "GBR": ("Granite", (178, 160, 142), 0.0, 0.0, False, G),         # grey-brown granite faces of the square columns
    "WPL": ("SmoothPlastic", (240, 238, 232), 0.0, 0.0, False, None),  # white plaster ceilings
    "GBK": ("SmoothPlastic", (17, 17, 20), 0.0, 0.05, False, None),  # the glossy black reception wall
    "WLN": ("Neon", (136, 136, 134), 0.0, 0.0, False, None),         # its fine white curving lines
    "CHM": ("SmoothPlastic", (196, 200, 204), 0.0, 0.08, False, None),  # chrome frames
    "BPN": ("SmoothPlastic", (26, 26, 30), 0.0, 0.04, False, None),  # black panels, TV frames, black stone
    "MIR": ("SmoothPlastic", (150, 160, 160), 0.0, 0.12, False, None),  # mirror panels
    "CRG": ("Glass", (250, 248, 240), 0.12, 0.0, False, None),       # clear glass rods of the spiral chandelier
    "AMR": ("Neon", (208, 156, 62), 0.0, 0.0, False, None),          # amber rods in the lift lobby
    "LWM": ("Neon", (230, 190, 118), 0.0, 0.0, False, None),         # warm light strips
    "TVL": ("Neon", (70, 120, 140), 0.0, 0.0, False, None),          # screens switched on
    "SFB": ("Fabric", (150, 110, 82), 0.0, 0.0, True, None),         # sofa seats: brown
    "SFE": ("Fabric", (198, 66, 52), 0.0, 0.0, True, None),          # sofa backs: red
    "CSG": ("Fabric", (140, 134, 128), 0.0, 0.0, False, None),       # grey cushions
    "DGS": ("Fabric", (88, 82, 80), 0.0, 0.0, True, None),           # dark grey lounge sofas, tub chairs
    "OTT": ("Fabric", (176, 92, 58), 0.0, 0.0, False, None),         # orange-brown ottomans
    "WNG": ("SmoothPlastic", (44, 36, 33), 0.0, 0.0, True, None),    # wenge chairs, dark steel frames, vases
    "RGB": ("Fabric", (178, 170, 158), 0.0, 0.0, False, None),       # the round rug
    "GRL": ("SmoothPlastic", (64, 122, 56), 0.0, 0.0, False, None),  # leaves
    "GRD2": ("SmoothPlastic", (42, 88, 42), 0.0, 0.0, False, None),  # darker leaves
    "SOI": ("Ground", (74, 58, 46), 0.0, 0.0, False, None),          # planting beds
    "ORW": ("SmoothPlastic", (246, 244, 232), 0.0, 0.0, False, None),  # cream-white orchids
    "SDC": ("Metal", (176, 178, 180), 0.0, 0.0, False, None),        # steel lift doors
    "FLM": ("SmoothPlastic", (204, 216, 224), 0.0, 0.0, False, None),  # window film
    "PLG": ("SmoothPlastic", (168, 196, 60), 0.0, 0.0, False, None),  # the green level plate
    "PR1": ("SmoothPlastic", (208, 66, 40), 0.0, 0.0, False, None),  # parasols: red-orange
    "PR2": ("SmoothPlastic", (222, 104, 44), 0.0, 0.0, False, None),  # orange
    "PR3": ("SmoothPlastic", (124, 38, 36), 0.0, 0.0, False, None),  # dark red
    "PR4": ("SmoothPlastic", (226, 216, 190), 0.0, 0.0, False, None),  # cream
    "PR5": ("SmoothPlastic", (224, 168, 46), 0.0, 0.0, False, None),  # yellow
    "PR6": ("SmoothPlastic", (106, 26, 38), 0.0, 0.0, False, None),  # burgundy
    "PRK": ("SmoothPlastic", (30, 24, 22), 0.0, 0.0, False, None),   # their black ribs, hubs and rims
    "LZB": ("SmoothPlastic", (40, 100, 190), 0.0, 0.0, False, None),  # the lozenge pictures: blue
    "LZP": ("SmoothPlastic", (78, 40, 140), 0.0, 0.0, False, None),  # purple
}
UVTRI = {}        # group -> [(model triangle after the 1:1 transform, 3 uvs)]
VCOL = {}         # group -> [(model triangle, 3 rgb)]
TEXTS = []        # {"p": model point, "n": plan normal, "w", "h", "text", "rgb", "font"}
S4 = ("+x", "-x", "+y", "-y")
SIDES = S4 + ("top",)
ALL = SIDES + ("bottom",)


# ---- helpers (all through mc3d's g, so the KEEP frame applies) ------------------------------------------------------
def quad(grp, a, b, c, d, n=None):
    """A quad facing n (3D); with no n, as wound."""
    pts = [a, b, c, d]
    if n is not None:
        u = [b[i] - a[i] for i in range(3)]
        v = [c[i] - a[i] for i in range(3)]
        cr = (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
        if cr[0] * n[0] + cr[1] * n[1] + cr[2] * n[2] < 0:
            pts = pts[::-1]
    M.g.quad(grp, *pts)


def two(grp, a, b, c, d):
    M.g.quad(grp, a, b, c, d)
    M.g.quad(grp, d, c, b, a)


def box(grp, x, y, z, sx, sy, sz, yaw=0.0, faces=ALL):
    M.g.box(grp, x, y, z, sx, sy, sz, yaw, faces=faces)


def coll(x, y, z, sx, sy, sz, yaw=0.0):
    M.COLL.append((x, y, z, sx, sy, sz, yaw))


def uvquad(grp, pts, uvs, n):
    """A quad with picture coordinates facing n."""
    a, b, c = pts[:3]
    u = [b[i] - a[i] for i in range(3)]
    v = [c[i] - a[i] for i in range(3)]
    cr = (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
    if sum(cr[i] * n[i] for i in range(3)) < 0:
        pts, uvs = pts[::-1], uvs[::-1]
    P = [M.g.X(p) for p in pts]
    L = UVTRI.setdefault(grp, [])
    L.append(((P[0], P[1], P[2]), (uvs[0], uvs[1], uvs[2])))
    L.append(((P[0], P[2], P[3]), (uvs[0], uvs[2], uvs[3])))


def vcquad(grp, pts, cols):
    P = [M.g.X(p) for p in pts]
    L = VCOL.setdefault(grp, [])
    L.append(((P[0], P[1], P[2]), (cols[0], cols[1], cols[2])))
    L.append(((P[0], P[2], P[3]), (cols[0], cols[2], cols[3])))


def text(p, n, w, h, s, rgb, font="GothamMedium"):
    TEXTS.append({"p": M.g.X(p), "n": n, "w": w, "h": h, "text": s, "rgb": rgb, "font": font})


def fine(grp, shape, z, step, down=False):
    """A flat cap cut into an even net of about `step` studs, so the baked shadows have corners to sit on. All triangles
    share whole edges (Delaunay over the outline's points and a grid inside)."""
    import shapely
    for G in ([shape] if shape.geom_type == "Polygon" else shape.geoms):
        if G.area < 0.01:
            continue
        pts = []
        for r in [G.exterior] + list(G.interiors):
            c = list(r.coords)
            for (ax, ay), (bx, by) in zip(c, c[1:]):
                k = max(1, int(math.ceil(math.hypot(bx - ax, by - ay) / step)))
                pts += [(ax + (bx - ax) * i / k, ay + (by - ay) * i / k) for i in range(k)]
        x0, y0, x1, y1 = G.bounds
        inner = G.buffer(-step * 0.45)
        j = 0
        y = y0 + step / 2
        while y < y1:
            x = x0 + step * (0.5 if j % 2 else 0.25)
            while x < x1:
                if inner.contains(Point(x, y)):
                    pts.append((x, y))
                x += step
            y += step * 0.9
            j += 1
        tris = [t for t in shapely.delaunay_triangles(shapely.MultiPoint(pts)).geoms if G.contains(t.representative_point())]
        if abs(sum(t.area for t in tris) - G.area) > 0.002 * G.area or any(t.difference(G).area > 0.6 for t in tris):
            print("fine(): plain cap for", grp, round(z, 2), round(G.area), round(sum(t.area for t in tris)))
            M.g.capshape(grp, G, z, down=down)                            # an odd outline: the plain cap
            continue
        for t in tris:
            c = [(p[0], p[1], z) for p in list(t.exterior.coords)[:3]]
            a = (c[1][0] - c[0][0]) * (c[2][1] - c[0][1]) - (c[1][1] - c[0][1]) * (c[2][0] - c[0][0])
            M.g.tri(grp, *(c if (a > 0) != down else c[::-1]))


def ngon(cx, cy, r, n, a0=0.0):
    return [(cx + r * math.cos(a0 + 2 * math.pi * k / n), cy + r * math.sin(a0 + 2 * math.pi * k / n)) for k in range(n)]


def disc(grp, x, y, z, r, n=8, down=True):
    M.g.cap(grp, ngon(x, y, r, n), z, down=down)


def lathe(grp, cx, cy, prof, n=12):
    """Rings of (z, r) from bottom to top, side faces only."""
    for (z0, r0), (z1, r1) in zip(prof, prof[1:]):
        for k in range(n):
            a0, a1 = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n
            P = lambda r, a, z: (cx + r * math.cos(a), cy + r * math.sin(a), z)
            M.g.quad(grp, P(r0, a0, z0), P(r0, a1, z0), P(r1, a1, z1), P(r1, a0, z1))


def frond(grp, x, y, z, ang, L, H, w, droop=0.35):
    """One arching leaf, both faces: rises H, reaches L out, tip hanging by droop * H."""
    dx, dy = math.cos(ang), math.sin(ang)
    prev = None
    for k in range(4):
        t = k / 3
        r = L * t
        zz = z + H * (1.0 - (1.0 - t) ** 2) - droop * H * t ** 3
        hw = w / 2 * (math.sin(math.pi * min(0.97, 0.12 + 0.88 * t)) + 0.05)
        cur = ((x + dx * r - dy * hw, y + dy * r + dx * hw, zz), (x + dx * r + dy * hw, y + dy * r - dx * hw, zz))
        if prev:
            two(grp, prev[0], prev[1], cur[1], cur[0])
        prev = cur


def plant(x, y, z, h, spread, n, rng, w=0.55):
    """A leafy palm-like plant: n arching leaves from one crown."""
    for k in range(n):
        a = 2 * math.pi * (k + rng.random() * 0.7) / n
        frond("GRL" if k % 3 else "GRD2", x, y, z, a, spread * rng.uniform(0.7, 1.0), h * rng.uniform(0.7, 1.05), w,
              rng.uniform(0.2, 0.5))


def orchids(x, y, z, r, h, rng, n=14):
    """A bunch of cream-white orchids: a low leaf base and n small octahedron blooms on a dome."""
    for k in range(6):
        frond("GRL", x, y, z, math.pi * k / 3 + 0.3, r * 1.15, h * 0.45, 0.3, 0.6)
    for k in range(n):
        a = 2.4 * k
        t = (k + 0.5) / n
        rr = r * math.sqrt(t)
        px, py, pz = x + rr * math.cos(a), y + rr * math.sin(a), z + h * (1.0 - 0.55 * t) + rng.uniform(-0.05, 0.05)
        s = 0.2
        ring = [(px + s, py, pz), (px, py + s, pz), (px - s, py, pz), (px, py - s, pz)]
        for q in range(4):
            M.g.tri("ORW", ring[q], ring[(q + 1) % 4], (px, py, pz + s * 0.8))
            M.g.tri("ORW", ring[(q + 1) % 4], ring[q], (px, py, pz - s * 0.8))


# ---------------------------------------------------------------------------------------------------------------------
# MYANMAR PLAZA
FASCIA = 3.4          # the void's edge: 1.15 m of ribbon / veneer below the floor line
CURB = 0.3
RAIL_IN = 0.25        # the glass stands this far back from the edge
GLASS_H, LOW_H, RAIL_H = 3.15, 1.65, 3.4   # 1.13 m to the top of the handrail (ours was 0.85 m)
# the shop bands: (floor, unit) -> (text, band rgb, text rgb). Names readable in the 2026 clips, put on a unit whose fit-out
# is of that kind; the order MANGO, UNDER ARMOUR, Timberland, LACOSTE is the clips' own, every other place on the ring is
# not known. Bands with no name = nothing readable for that kind of shop.
DK = (28, 28, 31)
SHOPS = {
    (0, 0): ("GIORDANO", (236, 236, 234), (24, 40, 92)), (0, 1): ("crocs", (240, 240, 238), (74, 150, 50)),
    (0, 2): ("CLINIQUE", (238, 240, 240), (70, 78, 82)), (0, 3): ("MANGO", (20, 20, 22), (246, 244, 238)),
    (0, 4): ("UNDER ARMOUR", (22, 24, 34), (246, 246, 248)), (0, 5): ("FOREVER GEMS", (36, 30, 22), (224, 178, 74)),
    (0, 6): ("Timberland", (26, 24, 23), (244, 240, 232)), (0, 7): ("SHISEIDO", (142, 18, 34), (250, 246, 244)),
    (0, 8): ("LACOSTE", (22, 26, 26), (246, 246, 244)), (0, 9): ("L'OCCITANE EN PROVENCE", (232, 176, 44), (40, 34, 30)),
    (0, 10): ("The Coffee Bean & Tea Leaf", (66, 40, 70), (244, 238, 230)), (0, 11): ("SAMSUNG", (18, 22, 30), (248, 248, 250)),
    (1, 0): ("marketplace by City Mart", (18, 22, 20), (92, 190, 70)), (1, 1): ("bossini", (240, 240, 238), (54, 140, 70)),
    (1, 2): ("GENERATION", (236, 236, 232), (40, 40, 44)), (1, 3): (None, DK, None),
    (1, 4): ("Fragrance Gallery", (30, 28, 30), (226, 200, 150)), (1, 5): ("VKK", (24, 124, 66), (250, 250, 248)),
    (1, 6): ("MGOU", (240, 196, 34), (30, 28, 26)), (1, 7): ("SKECHERS", (26, 44, 108), (250, 250, 250)),
    (1, 8): ("iora", (238, 236, 230), (56, 50, 48)), (1, 9): (None, DK, None),
    (1, 10): ("ITALINA", (40, 34, 60), (240, 230, 214)), (1, 11): ("CASIO", (24, 52, 130), (250, 250, 250)),
    (2, 0): ("hoco.", (26, 26, 28), (246, 246, 246)), (2, 1): ("vivo", (62, 92, 214), (250, 250, 252)),
    (2, 2): ("LG", (150, 22, 52), (250, 248, 248)), (2, 3): ("mytel", (238, 116, 30), (250, 250, 248)),
    (2, 4): ("ATOM", (32, 60, 170), (250, 250, 252)), (2, 5): ("Super Mobile", (34, 34, 38), (248, 206, 60)),
    (2, 6): ("SAMSUNG", (18, 22, 30), (248, 248, 250)), (2, 7): ("Anycall", (30, 40, 84), (250, 250, 250)),
    (3, 0): ("The Spicy House", (34, 28, 28), (232, 72, 48)), (3, 1): ("The Manhattan FISH MARKET", (20, 20, 20), (206, 220, 50)),
    (3, 2): ("BLACK CANYON COFFEE", (62, 60, 58), (240, 234, 224)), (3, 3): ("JanJanJan", (176, 32, 34), (250, 246, 240)),
    (3, 4): ("Gong cha", (128, 20, 40), (248, 242, 236)), (3, 5): ("Ko Ko Fu", (240, 238, 232), (232, 108, 32)),
    (3, 6): ("KFC", (172, 20, 36), (252, 250, 248)), (3, 7): (None, (20, 34, 26), None),
    (3, 8): ("The Pizza Company", (18, 66, 44), (250, 248, 242)), (3, 9): ("THAI EXPRESS", (92, 40, 116), (250, 246, 250)),
    (3, 10): ("Yoogane", (40, 34, 32), (240, 176, 60)), (3, 11): ("YKKO", (190, 40, 34), (252, 248, 240)),
}
FLOOR_SIGNS = ("FLOOR GF", "FLOOR 1F", "FLOOR 2F", "FLOOR 3F")


def slot_uv(k, u):
    """The picture box of a shop band: group, (u0, v0, u1, v1). Two pictures of 2 x 13 slots (12 shops a floor + the
    floor signs in the last row)."""
    grp = "SG1" if k < 2 else "SG2"
    col = k % 2
    e = 1.5 / 1024
    return grp, (col * 0.5 + e, u / 13 + e, col * 0.5 + 0.5 - e, (u + 1) / 13 - e)


def shop_band(k, u, pts, z0, z1, cx, cy):
    """The coloured band over one shop front (4 stretches): the name on the middle two, plain band on the outer two."""
    grp, (u0, v0, u1, v1) = slot_uv(k, u)
    um = (u0 + u1) / 2
    for s in range(4):
        p, q = pts[s], pts[s + 1]
        n = M.unit((cx - (p[0] + q[0]) / 2, cy - (p[1] + q[1]) / 2))
        # seen from the gallery (looking outward) the angle grows to the left: p (lower angle) is on the right
        if s == 1:
            ua, ub = u1, um
        elif s == 2:
            ua, ub = um, u0
        else:
            ua = ub = u0 + 2.0 / 1024
        uvquad(grp, [(p[0], p[1], z0), (q[0], q[1], z0), (q[0], q[1], z1), (p[0], p[1], z1)],
               [(ua, v1), (ub, v1), (ub, v0), (ua, v0)], (n[0], n[1], 0.0))


def rail(p, q, F, inside, post_step=4.2, ends=True, mitre=(0.0, 0.0)):
    """A balustrade stretch along p-q on floor height F: frosted lower glass, clear upper glass, twin flat steel posts,
    the timber handrail. `inside`: unit plan vector toward the gallery (the glass stands RAIL_IN back from the edge).
    `mitre`: tangent of the half angle to the next stretch at each end: the pieces run on so the corner closes."""
    a = (p[0] + inside[0] * RAIL_IN, p[1] + inside[1] * RAIL_IN)
    b = (q[0] + inside[0] * RAIL_IN, q[1] + inside[1] * RAIL_IN)
    L = math.dist(a, b)
    if L < 0.2:
        return
    e = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
    yaw = math.atan2(e[1], e[0])
    z0 = F + CURB
    a = (a[0] - e[0] * RAIL_IN * mitre[0], a[1] - e[1] * RAIL_IN * mitre[0])
    b = (b[0] + e[0] * RAIL_IN * mitre[1], b[1] + e[1] * RAIL_IN * mitre[1])
    L = math.dist(a, b)
    ha = (a[0] - e[0] * 0.2 * mitre[0], a[1] - e[1] * 0.2 * mitre[0])
    hb = (b[0] + e[0] * 0.2 * mitre[1], b[1] + e[1] * 0.2 * mitre[1])
    two("GLF", (a[0], a[1], z0), (b[0], b[1], z0), (b[0], b[1], F + LOW_H), (a[0], a[1], F + LOW_H))
    two("GLC", (a[0], a[1], F + LOW_H), (b[0], b[1], F + LOW_H), (b[0], b[1], F + GLASS_H), (a[0], a[1], F + GLASS_H))
    M.g.tube("HRL", (*ha, F + RAIL_H - 0.2), (*hb, F + RAIL_H - 0.2), 0.42)
    n = max(1, int(round(L / post_step)))
    for k in range(n):
        t = (k + 0.5) / n * L
        for d in (-0.16, 0.16):
            box("SPS", a[0] + e[0] * (t + d), a[1] + e[1] * (t + d), z0, 0.09, 0.42, RAIL_H - 0.38 - CURB, yaw, faces=S4)


def void_edge(k, F, hole, spans_w, cx, cy):
    """One floor's edge round the void: the ribbon (1F LED, 2F wood veneer, 3F magenta), its back, the curb, balustrade."""
    n = len(hole)
    back = offset_poly(hole, 0.5)
    zc = F - 1.875                                                        # the ceiling of the floor below
    for i in range(n):
        p, q, bp, bq = hole[i], hole[(i + 1) % n], back[i], back[(i + 1) % n]
        m = ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
        inn = M.unit((cx - m[0], cy - m[1]))
        P = lambda c, z: (c[0], c[1], z)
        if k == 2:
            quad("OKM", P(p, F - FASCIA), P(q, F - FASCIA), P(q, F), P(p, F), (inn[0], inn[1], 0))
        else:
            r = i // 5
            ua, ub = 1 - (i % 5) / 5, 1 - (i % 5 + 1) / 5
            e = 1.5 / 1024
            uvquad("RB1" if k == 1 else "RB3", [P(p, F - FASCIA), P(q, F - FASCIA), P(q, F), P(p, F)],
                   [(ua, (r + 1) / 8 - e), (ub, (r + 1) / 8 - e), (ub, r / 8 + e), (ua, r / 8 + e)], (inn[0], inn[1], 0))
        quad("LGW", P(bp, F - FASCIA), P(bq, F - FASCIA), P(bq, zc), P(bp, zc), (-inn[0], -inn[1], 0))
        quad("LGW", P(p, F - FASCIA), P(q, F - FASCIA), P(bq, F - FASCIA), P(bp, F - FASCIA), (0, 0, -1))
        # the curb and the balustrade, open where an escalator's landing leaves the gallery
        def half(j):                                                      # tangent of half the turn at corner j
            u, v = hole[(j - 1) % n], hole[(j + 1) % n]
            c = hole[j % n]
            t = math.atan2(v[1] - c[1], v[0] - c[0]) - math.atan2(c[1] - u[1], c[0] - u[0])
            return math.tan(abs((t + math.pi) % (2 * math.pi) - math.pi) / 2)
        for ta, tb in _keep_spans(spans_w[i]):
            L = lambda c, d, t: (c[0] + (d[0] - c[0]) * t, c[1] + (d[1] - c[1]) * t)
            pa, pb, ba, bb = L(p, q, ta), L(p, q, tb), L(bp, bq, ta), L(bp, bq, tb)
            quad("SPS", P(pa, F), P(pb, F), P(pb, F + CURB), P(pa, F + CURB), (inn[0], inn[1], 0))
            quad("SPS", P(ba, F), P(bb, F), P(bb, F + CURB), P(ba, F + CURB), (-inn[0], -inn[1], 0))
            quad("SPS", P(pa, F + CURB), P(pb, F + CURB), P(bb, F + CURB), P(ba, F + CURB), (0, 0, 1))
            rail(pa, pb, F, (-inn[0], -inn[1]), mitre=(half(i) if ta < 1e-6 else 0.0, half(i + 1) if tb > 1 - 1e-6 else 0.0))
    # the thin yellow line on the floor inside the balustrade
    M.g.annulus("YLN", offset_poly(hole, 1.75), offset_poly(hole, 1.52), F + 0.07)


# escalators by the floor they start on: (side cladding, balustrade)
ESC_LOOK = {"GF": ("OKM", "GYG"), "1F": ("NVY", "NVY"), "2F": ("LGW", "GLC")}


def tongue(T, z, coll_):
    """An escalator's landing (mc3d.landing_tongues) with the 2026 edge: floor and ceiling as before, veneer or grey
    sides, the same curb, glass, posts and timber rail as the void's edge. Called in mc3d's old frame."""
    g = M.g
    g.capshape("MAR", T["poly"], z)
    g.capshape("CEL", T["poly"], z - 1.5, down=True)
    coll_(T, z)
    cx, cy = M.DOME
    F, k = g.f(z), M.POD_Z.index(z)
    side = "OKM" if k == 2 else "LGW"
    with g.keep(cx, cy, 0.0):
        pts = [g.local(p) for p in ccw(list(T["poly"].exterior.coords)[:-1])]
        o, u, n = g.local(T["o"]), T["u"], T["n"]
        S_ = M.X1.S
        s0, s1, g0 = T["s"][0] * S_, T["s"][1] * S_, T["g0"] * S_
        at = lambda p: ((p[0] - o[0]) * u[0] + (p[1] - o[1]) * u[1], (p[0] - o[0]) * n[0] + (p[1] - o[1]) * n[1])
        for p, q in zip(pts, pts[1:] + pts[:1]):
            (tp, sp), (tq, sq) = at(p), at(q)
            end = abs(tp - g0) < 1e-3 and abs(tq - g0) < 1e-3
            sm = (sp + sq) / 2
            if not end and min(abs(sm - s0), abs(sm - s1)) > 1e-3:
                continue                                                  # the root on the gallery's edge
            g.wall(side, p, q, F - 1.875, F)
            if end:
                continue
            sg = 1 if abs(sm - s0) < 1e-3 else -1                         # toward the landing's middle
            ta, tb = g0 + M.TONGUE_RAIL_CLEAR, max(tp, tq) + 0.75
            P = lambda t, d: (o[0] + u[0] * t + n[0] * (sm + sg * d), o[1] + u[1] * t + n[1] * (sm + sg * d))
            c = P((ta + tb) / 2, 0.25)
            box("SPS", c[0], c[1], F, tb - ta, 0.5, CURB, math.atan2(u[1], u[0]), faces=SIDES)
            rail(P(ta, 0), P(tb - 0.4, 0), F, (n[0] * sg, n[1] * sg))


def ceiling(hole, zc, cx, cy):
    """The ceiling over the void: a wood veneer band rising from the gallery ceiling, lit in pools by small downlights,
    and a light-grey open-grid metal ceiling with large round lamps inside it."""
    H = 5.0
    zt = zc + H
    n = len(hole)
    NX, NZ = 6, 5
    zs = [0.0, 0.7, 1.7, 3.0, 4.2, H]                                     # down from the top
    for i in range(n):
        p, q = hole[i], hole[(i + 1) % n]
        L = math.dist(p, q)
        for a in range(NX):
            for b in range(NZ):
                pts, cols = [], []
                for (ta, d) in ((a, zs[b + 1]), (a + 1, zs[b + 1]), (a + 1, zs[b]), (a, zs[b])):
                    t = ta / NX
                    pts.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t, zt - d))
                    dx = abs(t - 0.5) * L
                    v = 0.42 + 0.62 * math.exp(-(dx / (0.75 + 0.55 * d)) ** 2) * math.exp(-d / 3.6)
                    c = int(max(0, min(1, v)) * 255)
                    cols.append((c, c, c))
                # the band faces the void: hole runs counter-clockwise, so p -> q as seen from inside goes to the left
                vcquad("WDS", pts[::-1], cols[::-1])
        m = ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
        inn = M.unit((cx - m[0], cy - m[1]))
        disc("LT2", m[0] + inn[0] * 0.75, m[1] + inn[1] * 0.75, zt - 0.08, 0.34, 8)
    M.g.cap("CGR", hole, zt, down=True)
    # the grid's bars: 1.5 studs apart both ways, 0.06 under the ceiling plane / 0.12 the second way
    H_ = Polygon(hole).buffer(-0.05)
    x0, y0, x1, y1 = H_.bounds
    for axis, lo, hi, dz in ((0, x0, x1, 0.06), (1, y0, y1, 0.12)):
        c = math.ceil(lo / 1.5) * 1.5
        while c < hi:
            ln = LineString([(c, y0 - 1), (c, y1 + 1)] if axis == 0 else [(x0 - 1, c), (x1 + 1, c)]).intersection(H_)
            if not ln.is_empty and ln.length > 0.5:
                (ax, ay), (bx, by) = list(ln.coords)[0], list(ln.coords)[-1]
                w = 0.09
                z = zt - dz
                if axis == 0:
                    quad("CGL", (ax - w, ay, z), (ax + w, ay, z), (bx + w, by, z), (bx - w, by, z), (0, 0, -1))
                else:
                    quad("CGL", (ax, ay - w, z), (ax, ay + w, z), (bx, by + w, z), (bx, by - w, z), (0, 0, -1))
            c += 1.5
    for dx, dy in ((0, 0), (-18, -21), (18, -21), (-18, 21), (18, 21), (0, -36), (0, 36)):
        disc("ACD", cx + dx, cy + dy, zt - 0.18, 2.9, 20)
        disc("LT2", cx + dx, cy + dy, zt - 0.26, 2.6, 20)


def gallery_extras(k, F, zc, cx, cy, A, B):
    """The gallery ceilings: air-con diffusers, a recessed slot along the void, green exit signs, black floor signs."""
    P = lambda a, d: (cx + (A + d) * math.cos(a), cy + (B + d) * math.sin(a))
    n = 24
    for i in range(n):                                                    # square diffusers, one every 15 degrees
        a = 2 * math.pi * (i + 0.5) / n
        x, y = P(a, 11.2)
        quad("ACG", *[(x + dx, y + dy, zc - 0.07) for dx, dy in ((-1, -1), (1, -1), (1, 1), (-1, 1))], n=(0, 0, -1))
        for r in (0.72, 0.4):
            quad("ACD" if r > 0.5 else "ACG", *[(x + dx * r, y + dy * r, zc - (0.13 if r > 0.5 else 0.19))
                                                for dx, dy in ((-1, -1), (1, -1), (1, 1), (-1, 1))], n=(0, 0, -1))
    ring = lambda d: [P(2 * math.pi * i / 60, d) for i in range(60)]
    M.g.annulus("ACD", ring(4.0), ring(3.3), zc - 0.06, down=True)        # the slot, spots in it
    for i in range(30):
        x, y = P(2 * math.pi * (i + 0.5) / 30, 3.65)
        disc("LT2", x, y, zc - 0.12, 0.2, 6)
    for a in (math.radians(75), math.radians(255)):                       # hanging signs, read from both ways round
        x, y = P(a, 7.5)
        er = (math.cos(a), math.sin(a))
        yaw = math.atan2(er[1], er[0])
        box("BPN", x, y, zc - 3.2, 7.0, 0.3, 1.9, yaw)
        for d in (-2.8, 2.8):
            box("SPS", x + er[0] * d, y + er[1] * d, zc - 1.3, 0.1, 0.1, 1.3, yaw, faces=S4)
        u0, u1 = (k % 4) * 0.25 + 0.003, (k % 4) * 0.25 + 0.247
        v0, v1 = 12 / 13 + 0.002, 1 - 0.002
        for sg in (-1, 1):
            nn = (-er[1] * sg, er[0] * sg)
            r = (-nn[1], nn[0])                                           # the reader's right is -r ... see below
            off = 0.15 + 0.06
            c = (x + nn[0] * off, y + nn[1] * off)
            lft = (c[0] + r[0] * -3.4, c[1] + r[1] * -3.4)
            rgt = (c[0] + r[0] * 3.4, c[1] + r[1] * 3.4)
            # looking against nn, right = (-nn.y, nn.x) turned: right_hand = (nn[1]*-1, nn[0]) for a reader facing -nn
            uvquad("SG2", [(lft[0], lft[1], zc - 3.1), (rgt[0], rgt[1], zc - 3.1), (rgt[0], rgt[1], zc - 1.4), (lft[0], lft[1], zc - 1.4)],
                   [(u0, v1), (u1, v1), (u1, v0), (u0, v0)], (nn[0], nn[1], 0))
    for a in (math.radians(30), math.radians(120), math.radians(210), math.radians(300)):   # at a column, clear of the names
        x, y = P(a, 11.6)
        yaw = a
        box("EXS", x, y, zc - 1.35, 2.2, 0.25, 0.85, yaw)
        for d in (-0.8, 0.8):
            box("SPS", x + math.cos(a) * d, y + math.sin(a) * d, zc - 0.5, 0.08, 0.08, 0.5, yaw, faces=S4)


def garment(grp, x, y, z, cut, rng):
    """One piece of clothing on the rail, seen flat across the row: a shirt, a dress or trousers over a hanger."""
    L = rng.uniform(2.3, 2.7)
    if cut == 0:
        half = [(0.16, 0.0), (0.62, -0.22), (0.92, -0.95), (0.68, -1.1), (0.54, -0.72), (0.56, -L)]
    elif cut == 1:
        half = [(0.18, 0.0), (0.5, -0.2), (0.44, -0.95), (0.86, -L - 0.7), (0.0, -L - 0.78)]
    else:
        half = [(0.42, 0.0), (0.46, -0.3), (0.5, -L - 0.5), (0.12, -L - 0.5), (0.05, -0.85)]
    lean = rng.uniform(-0.12, 0.12)
    P = lambda a, b: (x + lean * a - 0.02 * b, y + a, z + b)
    for sg in (-1, 1):
        ring = [(0.0, half[0][1])] + half + [(0.0, half[-1][1] if cut != 2 else -0.85)]
        for k in range(1, len(ring) - 1):
            t = [P(sg * ring[0][0], ring[0][1]), P(sg * ring[k][0], ring[k][1]), P(sg * ring[k + 1][0], ring[k + 1][1])]
            M.g.tri(grp, *t)
            M.g.tri(grp, *t[::-1])


def ware(kind, x, y, z, rng, goods):
    """Something for sale on a table: folded clothes, a stack of toy boxes, plush toys, or jars."""
    y += rng.uniform(-0.25, 0.25)
    if kind == 0:                                                         # folded clothes, three high
        for k in range(3):
            box(goods[rng.randrange(6)], x + rng.uniform(-0.04, 0.04), y, z + k * 0.17, 0.95, 1.2, 0.16, rng.uniform(-0.06, 0.06), faces=SIDES)
    elif kind == 1:                                                       # toy boxes: two rows, the back row higher
        for dx, dy, h in ((-0.3, 0.3, 1.0), (0.3, 0.3, 0.95), (-0.28, -0.4, 0.55), (0.3, -0.4, 0.6)):
            box(goods[rng.randrange(6)], x + dx, y + dy, z, 0.5, 0.5, h, rng.uniform(-0.1, 0.1), faces=SIDES)
    elif kind == 2:                                                       # plush: a body and a head with ears
        g_ = goods[rng.randrange(6)]
        lathe(g_, x, y, [(z, 0.36), (z + 0.5, 0.3), (z + 0.75, 0.38), (z + 1.08, 0.0)], 6)
        for s_ in (-1, 1):
            lathe(g_, x + s_ * 0.24, y, [(z + 0.9, 0.13), (z + 1.2, 0.0)], 4)
    else:                                                                 # jars and bottles
        for dx, dy in ((-0.35, 0.25), (0.1, 0.3), (-0.15, -0.35), (0.35, -0.3)):
            h = rng.uniform(0.45, 0.8)
            lathe(goods[rng.randrange(6)], x + dx, y + dy, [(z, 0.16), (z + h * 0.75, 0.16), (z + h, 0.0)], 6)


def fair(cx, cy):
    """The "Promotion Area" fair on the atrium floor (there in the Jan, Mar and Jun 2026 clips): rows of white-framed
    stalls under wavy white canopies, black-clothed tables, clothes rails, string bulbs."""
    rng = random.Random(6)
    goods = ("C1A", "C2B", "C3C", "C4D", "C5E", "C6F")
    BAY, DEP = 8.0, 7.5
    for y0, bays in ((-20.0, 5), (-6.0, 6), (8.0, 6), (22.0, 4)):
        y = cy + y0
        L = bays * BAY
        for i in range(bays + 1):                                         # posts and the top frame
            x = cx - L / 2 + i * BAY
            for d in (-DEP / 2, DEP / 2):
                box("STW", x, y + d, 0.06, 0.22, 0.22, 8.4, faces=S4)
            box("STW", x, y, 8.46, 0.2, DEP, 0.2)
        for d in (-DEP / 2, DEP / 2):
            box("STW", cx, y + d, 8.2, L, 0.2, 0.2)
        # the wavy canopy: a sheet folded up and down along the row, two folds a bay
        n = bays * 2
        zs = [9.3 + (1.35 if j % 2 else 0.0) for j in range(n + 1)]
        for j in range(n):
            xa, xb = cx - L / 2 + L * j / n, cx - L / 2 + L * (j + 1) / n
            pts = [(xa, y - 3.3, zs[j]), (xb, y - 3.3, zs[j + 1]), (xb, y + 3.3, zs[j + 1]), (xa, y + 3.3, zs[j])]
            two("TNT", *pts)
        for i in range(bays):
            x = cx - L / 2 + (i + 0.5) * BAY
            for sd in (-1, 1):                                            # one stall each side of the row
                ty = y + sd * (DEP / 2 - 1.5)
                box("STW" if rng.random() < 0.3 else "BCL", x, ty, 0.06, BAY - 1.2, 2.4, 2.5, faces=SIDES)
                coll(x, ty, 0.0, BAY - 1.2, 2.4, 2.6)
                kind = rng.randrange(4)
                for j in range(4):
                    ware((kind, rng.randrange(4))[j % 2], x - 2.5 + j * 1.66, ty, 2.56, rng, goods)
            M.g.tube("SPS", (x - BAY / 2 + 0.5, y, 6.0), (x + BAY / 2 - 0.5, y, 6.0), 0.12)   # the clothes rail between
            cut = rng.randrange(3)
            for j in range(11):
                garment(goods[rng.randrange(6)], x - 3.2 + j * 0.64, y, 5.92, cut if j % 4 else rng.randrange(3), rng)
            for sd in (-1, 1):
                for j in range(2):                                        # string bulbs along the frame
                    bx, by = x - BAY / 4 + j * BAY / 2, y + sd * DEP / 2
                    box("LT2", bx, by, 7.78, 0.22, 0.22, 0.3)


# ---------------------------------------------------------------------------------------------------------------------
# MELIA YANGON
VX, VY, VR = -66.0, -183.0, 21.0      # the round double-height lounge: 14 m across
ZH, ZT, ZB, ZG, ZV = 14.4, 12.0, 13.6, 19.0, 31.3   # hall ceiling, timber strip, the oak band's foot / top, void ceiling
EX = -10.0                            # the east wall (reception, lifts, parasols)
TX = -24.0                            # the timber ceiling strip's west edge
YS = -218.0                           # the south wall
RX1 = 14.0                            # the lift lobby's depth
LY0, LY1 = -218.0, -111.5             # the see-through street glass (garden windows)


def slats(x, y0, y1, z0, z1, axis="y", face=-1, grp="OKW", step=0.52):
    """Vertical oak battens on a wall: along y at plan x (or along x at plan y with axis "x"), proud on side `face`."""
    n = int((y1 - y0) / step)
    for k in range(n):
        c = y0 + (y1 - y0) * (k + 0.5) / n
        if axis == "y":
            box(grp, x + face * 0.11, c, z0, 0.22, 0.27, z1 - z0, faces=(("-x",) if face < 0 else ("+x",)) + ("+y", "-y", "top", "bottom"))
        else:
            box(grp, c, x + face * 0.11, z0, 0.27, 0.22, z1 - z0, faces=(("-y",) if face < 0 else ("+y",)) + ("+x", "-x", "top", "bottom"))


def wall_e(grp, y0, y1, z0, z1, x=EX):
    quad(grp, (x, y0, z0), (x, y1, z0), (x, y1, z1), (x, y0, z1), (-1, 0, 0))


def oak_door(y, x=EX, w=3.4, h=7.4, slit=False, hand=-1):
    """A flush oak door in the east wall: frame, leaf, steel handle (hand = its side along y); slit = the tall vision panel."""
    box("FOK", x - 0.1, y - w / 2 - 0.12, 0.06, 0.2, 0.24, h + 0.24, faces=("-x", "+y", "-y"))
    box("FOK", x - 0.1, y + w / 2 + 0.12, 0.06, 0.2, 0.24, h + 0.24, faces=("-x", "+y", "-y"))
    box("FOK", x - 0.1, y, h + 0.06, 0.2, w, 0.24, faces=("-x", "bottom", "top"))
    quad("OKC", (x - 0.07, y - w / 2, 0.06), (x - 0.07, y + w / 2, 0.06), (x - 0.07, y + w / 2, h + 0.06), (x - 0.07, y - w / 2, h + 0.06), (-1, 0, 0))
    box("SPS", x - 0.24, y + hand * (w / 2 - 0.45), 3.0, 0.12, 0.12, 1.5)
    if slit:
        quad("BPN", (x - 0.13, y + 0.5, 3.0), (x - 0.13, y + 0.95, 3.0), (x - 0.13, y + 0.95, 6.4), (x - 0.13, y + 0.5, 6.4), (-1, 0, 0))


def tv(x, y, z, w, h, n, menu=False):
    """A wall screen facing the plan direction n; menu = the restaurant card the lobby screens show (dish left, text right)."""
    yaw = math.atan2(n[1], n[0]) - math.pi / 2
    box("BPN", x + n[0] * 0.12, y + n[1] * 0.12, z, w, 0.24, h, yaw)
    t = (-n[1], n[0])
    f = 0.3
    c = (x + n[0] * f, y + n[1] * f)
    quad("TVL", *[(c[0] + t[0] * a, c[1] + t[1] * a, z + b) for a, b in
                  ((-w / 2 + 0.12, 0.12), (w / 2 - 0.12, 0.12), (w / 2 - 0.12, h - 0.12), (-w / 2 + 0.12, h - 0.12))], n=(n[0], n[1], 0))
    if menu:
        at = lambda a, b, d: (x + n[0] * d + t[0] * a, y + n[1] * d + t[1] * a, z + b)
        rect = lambda grp, a0, a1, b0, b1, d: quad(grp, at(a0, b0, d), at(a1, b0, d), at(a1, b1, d), at(a0, b1, d), n=(n[0], n[1], 0))
        L, R, B, T = -w / 2 + 0.12, w / 2 - 0.12, 0.12, h - 0.12          # t runs to the reader's left
        m = 0.05 * w
        rect("PR2", m, R, B, T, f + 0.06)
        rect("WPL", L, m, B, T, f + 0.06)
        for k, (u, v, r) in enumerate(((0.28, 0.32, 0.2), (0.62, 0.6, 0.24), (0.75, 0.24, 0.15))):      # the dishes
            c0, c1 = m + (R - m) * u, B + (T - B) * v
            for grp, q, d in (("PR4", 1.0, 0.12), ("PR1", 0.66, 0.18)):
                P8 = [at(c0 + r * q * h * math.cos(j * math.pi / 4), c1 + r * q * h * math.sin(j * math.pi / 4), f + d) for j in range(8)]
                for j in range(1, 7):
                    A, C = P8[j], P8[j + 1]
                    nx = (A[1] - P8[0][1]) * (C[2] - P8[0][2]) - (A[2] - P8[0][2]) * (C[1] - P8[0][1])
                    ny_ = (A[2] - P8[0][2]) * (C[0] - P8[0][0]) - (A[0] - P8[0][0]) * (C[2] - P8[0][2])
                    M.g.tri(grp, *((P8[0], A, C) if nx * n[0] + ny_ * n[1] > 0 else (P8[0], C, A)))
        for k in range(5):
            b = T - (T - B) * (0.2 + 0.15 * k)
            rect("ACD", L + (m - L) * (0.3 if k % 2 else 0.15), L + (m - L) * 0.85, b, b + 0.045 * h, f + 0.12)


def parasol(y, z, d, col, seed, x=EX):
    """A Pathein parasol on the marble (seen from the hall): a shallow cone, darker pattern rings, black ribs, hub, rim."""
    n = 24
    R = d / 2
    dep = 0.09 * d + 0.12
    ring = lambda r, xx: [(xx, y + r * math.cos(2 * math.pi * k / n), z + r * math.sin(2 * math.pi * k / n)) for k in range(n)]
    X = lambda r: x - 0.12 - dep * (1 - r / R)
    stops = [(1.0, 0.94, "PRK"), (0.94, 0.66, col), (0.66, 0.58, "PRK"), (0.58, 0.40, col), (0.40, 0.35, "PRK"), (0.35, 0.13, col), (0.13, 0.0, "PRK")]
    for a, b, grp in stops:
        A, B = ring(R * a, X(R * a)), ring(R * b, X(R * b))
        for k in range(n):
            if b == 0.0:
                M.g.tri(grp, A[(k + 1) % n], A[k], (X(0), y, z))
            else:
                M.g.quad(grp, A[(k + 1) % n], A[k], B[k], B[(k + 1) % n])
    for k in range(24):                                                   # the zigzag painted round the paper
        r0, r1 = (0.67, 0.9) if k % 2 else (0.9, 0.67)
        a0, a1 = 2 * math.pi * k / 24, 2 * math.pi * (k + 1) / 24
        w = 0.022
        Q = lambda r, a: (X(R * r) - 0.07, y + R * r * math.cos(a), z + R * r * math.sin(a))
        quad("PRK", Q(r0 - w, a0), Q(r0 + w, a0), Q(r1 + w, a1), Q(r1 - w, a1), (-1, 0, 0))
    for k in range(16):                                                   # ribs 0.06 proud of the paper
        a = 2 * math.pi * (k + 0.25) / 16
        ca, sa = math.cos(a), math.sin(a)
        w = 0.012 * d
        P = lambda r, s: (X(r) - 0.13, y + r * ca - s * sa, z + r * sa + s * ca)
        quad("PRK", P(R * 0.93, -w), P(R * 0.93, w), P(R * 0.14, w), P(R * 0.14, -w), (-1, 0, 0))
    # the rim's edge back to the wall
    A, B = ring(R, X(R)), ring(R, x)
    for k in range(n):
        M.g.quad("PRK", A[k], A[(k + 1) % n], B[(k + 1) % n], B[k])


def lozenge(y, z, s, base, x=EX):
    """One of the three bright diamond pictures: a figure in festival dress on a zigzag ground (our own simple drawing;
    the clips show the real ones only as colours and a costumed figure)."""
    P = lambda a, b, d: (x - d, y - a * s, z + b * s)          # a = the reader's right (south), b up
    def poly(grp, pts, d):
        pp = [P(a, b, d) for a, b in pts]
        for k in range(1, len(pp) - 1):
            a_, b_, c_ = pp[0], pp[k], pp[k + 1]
            cr = (b_[1] - a_[1]) * (c_[2] - a_[2]) - (b_[2] - a_[2]) * (c_[1] - a_[1])
            M.g.tri(grp, *((a_, b_, c_) if cr < 0 else (a_, c_, b_)))
    edge = [(0, -1), (1, 0), (0, 1), (-1, 0)]
    for (a, b), (c, d) in zip(edge, edge[1:] + edge[:1]):
        quad("PRK", P(a, b, 0.0), P(c, d, 0.0), P(c, d, 0.16), P(a, b, 0.16))
        quad("PRK", P(a, b, 0.16), P(c, d, 0.16), P(c, d, 0.0), P(a, b, 0.0))
    poly(base, edge, 0.16)
    alt = "PR5" if base == "LZP" else "PR1"
    for q in (-1, 1):                                                     # zigzag bands across the ground
        for j in range(4):
            a0 = -0.42 + j * 0.21
            b0 = q * 0.36
            poly(alt, [(a0, b0), (a0 + 0.105, b0 + 0.12), (a0 + 0.21, b0), (a0 + 0.21, b0 - 0.07), (a0 + 0.105, b0 + 0.05), (a0, b0 - 0.07)], 0.22)
    poly("PR5", [(-0.2, -0.6), (0.2, -0.6), (0.13, 0.02), (-0.13, 0.02)], 0.28)      # the longyi
    poly("PR1", [(-0.17, 0.02), (0.17, 0.02), (0.13, 0.3), (-0.13, 0.3)], 0.28)      # the jacket
    poly("PR4", [(-0.08, 0.3), (0.08, 0.3), (0.09, 0.47), (-0.09, 0.47)], 0.28)      # the face
    poly("PR2", [(-0.13, 0.47), (0.13, 0.47), (0.0, 0.76)], 0.28)                    # the crown
    poly("PR4", [(0.17, 0.02), (0.4, 0.2), (0.36, 0.26), (0.14, 0.16)], 0.28)        # the raised arms
    poly("PR4", [(-0.17, 0.02), (-0.4, 0.2), (-0.36, 0.26), (-0.14, 0.16)][::-1], 0.28)


def frame(y, z, w, h, inner, x=EX, shirt=None, depth=0.14):
    """A framed picture on the east wall: black frame, `inner` ground; shirt = the group of a folded T-shirt in it."""
    box("PRK", x - depth / 2, y, z, depth, w, h, faces=("-x", "+y", "-y", "top", "bottom"))
    m = 0.1 if w < 1.5 else 0.16
    d = depth + 0.06
    quad(inner, (x - d, y - w / 2 + m, z + m), (x - d, y + w / 2 - m, z + m), (x - d, y + w / 2 - m, z + h - m), (x - d, y - w / 2 + m, z + h - m), (-1, 0, 0))
    if shirt:
        d2 = d + 0.07
        P = lambda a, b: (x - d2, y + a * w, z + h * b)
        quad(shirt, P(-0.2, 0.14), P(0.2, 0.14), P(0.2, 0.84), P(-0.2, 0.84), (-1, 0, 0))
        for sg in (-1, 1):
            quad(shirt, P(sg * 0.2, 0.84), P(sg * 0.38, 0.68), P(sg * 0.32, 0.55), P(sg * 0.2, 0.62), (-1, 0, 0))


def vase(x, y, rng):
    """A tall dark-grey ribbed vase (1.75 m) of cream orchids."""
    prof = [(0.06, 0.44), (0.8, 0.53), (1.8, 0.65), (2.9, 0.75), (3.9, 0.78), (4.7, 0.73), (5.25, 0.68)]
    out = []
    for (z0, r0), (z1, r1) in zip(prof, prof[1:]):                        # each stretch in ribs
        for k in range(2):
            t = k / 2
            out.append((z0 + (z1 - z0) * t, r0 + (r1 - r0) * t + (0.035 if k % 2 else 0.0)))
    out.append(prof[-1])
    lathe("WNG", x, y, out, 12)
    M.g.cap("SOI", ngon(x, y, 0.67, 12), 5.2)
    orchids(x, y, 5.2, 1.0, 1.3, rng, 18)
    coll(x, y, 0.0, 1.4, 1.4, 5.2)


def round_table(x, y, d, h=1.75, top="FOK"):
    pts = ngon(x, y, d / 2, 14)
    M.g.ring(top, pts, h - 0.14, h)
    M.g.cap(top, pts, h)
    M.g.cap(top, pts, h - 0.14, down=True)
    for k in range(3):
        a = 2 * math.pi * k / 3 + 0.4
        M.g.tube(top, (x + d * 0.36 * math.cos(a), y + d * 0.36 * math.sin(a), 0.06), (x + d * 0.24 * math.cos(a), y + d * 0.24 * math.sin(a), h - 0.14), 0.16)
    coll(x, y, 0.0, d * 0.75, d * 0.75, h)


def tub(x, y, face, body="DGS"):
    """A round-backed armchair on an oak frame (lounge and bar terrace)."""
    yaw = face - math.pi / 2
    L = lambda dx, dy: (x + dx * math.cos(yaw) - dy * math.sin(yaw), y + dx * math.sin(yaw) + dy * math.cos(yaw))
    for dx, dy in ((-0.85, -0.8), (0.85, -0.8), (0.85, 0.8), (-0.85, 0.8)):
        p = L(dx, dy)
        box("FOK", p[0], p[1], 0.06, 0.18, 0.18, 0.9, yaw, faces=S4)
    p = L(0, 0.05)
    box(body, p[0], p[1], 0.9, 1.9, 1.9, 0.42, yaw)
    for k in range(5):
        a0, a1 = math.pi + 0.05 + k * (math.pi - 0.1) / 5, math.pi + 0.05 + (k + 1) * (math.pi - 0.1) / 5
        o0, o1 = L(1.2 * math.cos(a0), 0.25 + 1.3 * math.sin(a0)), L(1.2 * math.cos(a1), 0.25 + 1.3 * math.sin(a1))
        i0, i1 = L(1.02 * math.cos(a0), 0.25 + 1.12 * math.sin(a0)), L(1.02 * math.cos(a1), 0.25 + 1.12 * math.sin(a1))
        mid = L(0, 0.25)
        no = ((o0[0] + o1[0]) / 2 - mid[0], (o0[1] + o1[1]) / 2 - mid[1], 0)
        zb, zt = 1.36, 2.55
        quad("FOK", (o0[0], o0[1], zb), (o1[0], o1[1], zb), (o1[0], o1[1], zt), (o0[0], o0[1], zt), no)
        quad(body, (i0[0], i0[1], zb), (i1[0], i1[1], zb), (i1[0], i1[1], zt), (i0[0], i0[1], zt), (-no[0], -no[1], 0))
        quad("FOK", (o0[0], o0[1], zt), (o1[0], o1[1], zt), (i1[0], i1[1], zt), (i0[0], i0[1], zt), (0, 0, 1))
    coll(x, y, 0.0, 2.2, 2.2, 1.4, yaw)


def block_sofa(x, y, face, L, body="DGS", cush="PLG"):
    """A straight dark-grey lounge sofa with two cushions (garden-window lounge)."""
    yaw = face - math.pi / 2
    P = lambda dx, dy: (x + dx * math.cos(yaw) - dy * math.sin(yaw), y + dx * math.sin(yaw) + dy * math.cos(yaw))
    box(body, x, y, 0.3, L, 2.7, 0.95, yaw)
    p = P(0, -1.05)
    box(body, p[0], p[1], 1.25, L, 0.6, 1.15, yaw, faces=SIDES)
    for s in (-1, 1):
        p = P(s * (L / 2 - 0.28), 0.3)
        box(body, p[0], p[1], 1.25, 0.56, 2.1, 0.65, yaw, faces=SIDES)
        p = P(s * (L / 2 - 1.35), -0.52)
        box(cush, p[0], p[1], 1.27, 1.2, 0.4, 1.0, yaw + 0.12 * s, faces=SIDES)
    coll(x, y, 0.0, L, 2.7, 2.4, yaw)


def wenge_chair(x, y, face):
    """A dark timber armchair with a grey seat and back panel (at the marble desks)."""
    yaw = face - math.pi / 2
    P = lambda dx, dy: (x + dx * math.cos(yaw) - dy * math.sin(yaw), y + dx * math.sin(yaw) + dy * math.cos(yaw))
    for dx, dy, h in ((-0.85, -0.8, 3.0), (0.85, -0.8, 3.0), (0.85, 0.8, 1.95), (-0.85, 0.8, 1.95)):
        p = P(dx, dy)
        box("WNG", p[0], p[1], 0.06, 0.17, 0.17, h - 0.06, yaw, faces=SIDES)
    box("CSG", x, y, 1.25, 1.5, 1.4, 0.3, yaw)
    p = P(0, -0.8)
    box("CSG", p[0], p[1], 1.6, 1.5, 0.14, 1.3, yaw)
    for s in (-1, 1):
        p = P(s * 0.85, 0)
        box("WNG", p[0], p[1], 1.95, 0.2, 1.8, 0.12, yaw)
    coll(x, y, 0.0, 1.9, 1.9, 1.6, yaw)


def chrome_screen(ang, r, rng):
    """One of the four tall screens round the lounge: chrome posts and rails, a net of offset chrome frames, some filled
    with black or mirror panels. Three flat leaves following the circle, 3.4 m high."""
    W, H, Z0 = 4.1, 10.2, 0.06
    half = math.asin(W / 2 / r) * 2
    for j in (-1, 0, 1):
        a = ang + j * half
        c = (VX + r * math.cos(a), VY + r * math.sin(a))
        t = (-math.sin(a), math.cos(a))
        nn = (math.cos(a), math.sin(a))
        yaw = math.atan2(t[1], t[0])
        P = lambda s, d, z: (c[0] + t[0] * s + nn[0] * d, c[1] + t[1] * s + nn[1] * d, z)
        for s in ((-W / 2 + 0.16, W / 2 - 0.16)):
            p = P(s, 0, 0)
            box("CHM", p[0], p[1], Z0, 0.3, 0.3, H, yaw, faces=SIDES)
        for z in (Z0 + 0.25, Z0 + H - 0.3):
            p = P(0, 0, 0)
            box("CHM", p[0], p[1], z, W - 0.62, 0.14, 0.14, yaw)
        nx, nz = 4, 6
        cw, ch = (W - 0.7) / nx, (H - 0.75) / nz
        for ix in range(nx):
            shift = (0.42 if ix % 2 else 0.0)
            for iz in range(nz):
                w, h = cw * rng.uniform(0.74, 0.88), ch * rng.uniform(0.62, 0.8)
                s0 = -W / 2 + 0.35 + (ix + 0.5) * cw
                z0 = Z0 + 0.5 + iz * ch + shift * ch * 0.6
                if z0 + h > Z0 + H - 0.4:
                    h = Z0 + H - 0.4 - z0
                if h < 0.5:
                    continue
                d = 0.05 if (ix + iz) % 2 else -0.05
                b = 0.09
                o = [(s0 - w / 2, z0), (s0 + w / 2, z0), (s0 + w / 2, z0 + h), (s0 - w / 2, z0 + h)]
                i_ = [(s0 - w / 2 + b, z0 + b), (s0 + w / 2 - b, z0 + b), (s0 + w / 2 - b, z0 + h - b), (s0 - w / 2 + b, z0 + h - b)]
                for k in range(4):
                    k2 = (k + 1) % 4
                    for sg in (-1, 1):
                        dd = d + sg * 0.05
                        quad("CHM", P(o[k][0], dd, o[k][1]), P(o[k2][0], dd, o[k2][1]), P(i_[k2][0], dd, i_[k2][1]), P(i_[k][0], dd, i_[k][1]),
                             (nn[0] * sg, nn[1] * sg, 0))
                    mz = (0, 0, -1) if k == 0 else (0, 0, 1) if k == 2 else (t[0], t[1], 0) if k == 1 else (-t[0], -t[1], 0)
                    quad("CHM", P(o[k][0], d - 0.05, o[k][1]), P(o[k2][0], d - 0.05, o[k2][1]), P(o[k2][0], d + 0.05, o[k2][1]), P(o[k][0], d + 0.05, o[k][1]), mz)
                kind = rng.random()
                if kind < 0.48:
                    two("BPN" if kind < 0.36 else "MIR", *[P(s, d, z) for s, z in i_])
                if iz < nz - 1:                                           # the short stem to the frame above
                    p = P(s0 + rng.uniform(-0.2, 0.2), d, 0)
                    a_, b_ = (p[0] - t[0] * 0.05, p[1] - t[1] * 0.05), (p[0] + t[0] * 0.05, p[1] + t[1] * 0.05)
                    two("CHM", (*a_, z0 + h), (*b_, z0 + h), (*b_, z0 + max(ch, h + 0.08)), (*a_, z0 + max(ch, h + 0.08)))
        coll(c[0], c[1], 0.0, W, 0.4, H, yaw)


def arc_sofa(ang, r, span, n=5):
    """A curved sofa in front of a screen: brown seat, red back, grey cushions; its open side faces the lounge."""
    a0 = ang - span / 2
    P = lambda rr, a, z: (VX + rr * math.cos(a), VY + rr * math.sin(a), z)
    ri, rm, ro = r - 2.6, r - 0.75, r
    for k in range(n):
        a, b = a0 + span * k / n, a0 + span * (k + 1) / n
        m = (a + b) / 2
        out = (math.cos(m), math.sin(m), 0)
        inn = (-out[0], -out[1], 0)
        quad("SFB", P(ri, a, 0.06), P(ri, b, 0.06), P(ri, b, 1.32), P(ri, a, 1.32), inn)
        quad("SFB", P(ri, a, 1.32), P(ri, b, 1.32), P(rm, b, 1.32), P(rm, a, 1.32), (0, 0, 1))
        g = 0.012
        quad("SFE", P(rm, a + g, 1.32), P(rm, b - g, 1.32), P(rm + 0.2, b - g, 2.75), P(rm + 0.2, a + g, 2.75), inn)
        quad("SFE", P(rm + 0.2, a + g, 2.75), P(rm + 0.2, b - g, 2.75), P(ro, b - g, 2.75), P(ro, a + g, 2.75), (0, 0, 1))
        for e, sg in ((a + g, 1), (b - g, -1)):
            t = (math.sin(e) * sg, -math.cos(e) * sg, 0)
            quad("SFE", P(rm, e, 1.32), P(ro, e, 1.32), P(ro, e, 2.75), P(rm + 0.2, e, 2.75), t)
        quad("SFB", P(ro, a, 0.06), P(ro, b, 0.06), P(ro, b, 2.75), P(ro, a, 2.75), out)
        c = P((ri + ro) / 2, m, 0)
        coll(c[0], c[1], 0.0, (ro + ri) / 2 * span / n + 0.2, 2.6, 2.6, m + math.pi / 2)
        if k in (0, 2, 4):
            c = P(rm - 0.35, m, 0)
            box("CSG", c[0], c[1], 1.34, 1.3, 0.42, 1.0, m + math.pi / 2 + 0.1, faces=SIDES)
    for e, sg in ((a0, 1), (a0 + span, -1)):                              # the ends
        t = (math.sin(e) * sg, -math.cos(e) * sg, 0)
        quad("SFB", P(ri, e, 0.06), P(ro, e, 0.06), P(ro, e, 1.32), P(ri, e, 1.32), t)


def chandelier():
    """The spiral of clear glass rods over the lounge: one long sheet of thin rods winding 3.2 turns down a cone, 4.8 m
    across at the ceiling, its lower edge flaring out."""
    N = 420
    for k in range(N):
        s = k / (N - 1)
        a = 2 * math.pi * 3.2 * s
        r = 7.2 * (1 - s) ** 0.85 + 1.0
        zt = ZV - 0.9 - 11.4 * s
        ca, sa = math.cos(a), math.sin(a)
        M.g.tube("CRG", (VX + (r - 0.25) * ca, VY + (r - 0.25) * sa, zt), (VX + (r + 0.95) * ca, VY + (r + 0.95) * sa, zt - 4.7), 0.15)
        if k % 11 == 3:
            box("LWM", VX + (r - 0.6) * ca, VY + (r - 0.6) * sa, zt - 1.6, 0.2, 0.2, 0.2)
    M.g.cap("CHM", ngon(VX, VY, 8.6, 32), ZV - 0.75, down=True)
    M.g.ring("CHM", ngon(VX, VY, 8.6, 32), ZV - 0.75, ZV - 0.02)
    M.g.tube("CHM", (VX, VY, ZV - 0.8), (VX, VY, ZV - 5.0), 0.24)


def lobby(base, fs):
    """The Melia's ground-floor hall. base = the podium outline in this frame, fs = the street front's inner glass line
    (north point, south point)."""
    rng = random.Random(19)
    g = M.g
    BT = Polygon(base)
    IN = BT.buffer(-5.05, join_style=2)
    HALL = IN.intersection(sbox(-200, YS, EX, 0))
    if HALL.geom_type != "Polygon":
        HALL = max(HALL.geoms, key=lambda p: p.area)
    gN, gS = fs
    xw = lambda y: gN[0] + (gS[0] - gN[0]) * (y - gN[1]) / (gS[1] - gN[1])      # the street glass at plan y
    dy0, dy1 = M.DOOR_Y - M.DOOR_W / 2, M.DOOR_Y + M.DOOR_W / 2
    # the slanted north wall: the hall outline's edge that faces north
    pts = ccw(list(HALL.exterior.coords)[:-1])
    nb = max(((p, q) for p, q in zip(pts, pts[1:] + pts[:1]) if outward([p, q, HALL.representative_point().coords[0]], 0)[1] > 0.5
              or abs(p[1] - q[1]) > 0), key=lambda e: (min(e[0][1], e[1][1]) > -115, math.dist(*e)))
    NA, NB = sorted(nb)                                                    # west end, east end
    ny = lambda x: NA[1] + (NB[1] - NA[1]) * (x - NA[0]) / (NB[0] - NA[0])
    ne = M.unit((NB[0] - NA[0], NB[1] - NA[1]))
    nn = (ne[1], -ne[0])                                                   # its normal into the hall
    # ---- floor, ceilings ----
    REC = sbox(EX, -132, RX1, -118)                                        # the lift lobby
    ELY = Polygon([(EX, -84), (1.5, -84), (1.5, ny(1.5)), (EX, ny(EX))]).intersection(IN)
    DOORP = BT.intersection(sbox(-140, dy0 - 2.2, xw(M.DOOR_Y) + 1.0, dy1 + 2.2))
    HW = HALL.union(BT.intersection(sbox(-140, YS, -80, gN[1])).difference(Polygon(
        [(-140, YS), (xw(YS), YS), (xw(gN[1]), gN[1]), (-140, gN[1])])))
    if HW.geom_type != "Polygon":
        HW = max(HW.geoms, key=lambda p: p.area)
    FLOOR = HW.union(REC).union(DOORP).buffer(0.01).buffer(-0.01)
    for part in ([FLOOR] if FLOOR.geom_type == "Polygon" else FLOOR.geoms):
        fine("MFC", part, 0.06, 3.6)
        for b in M.raster_boxes(part, -1.0, 0.06, 4.0):
            M.COLL.append(b)
    void = Polygon(ngon(VX, VY, VR + 1.0, 48))
    fine("WPL", HW.intersection(sbox(-200, -400, TX, 0)).difference(void), ZH, 5.0, down=True)
    TS = HW.intersection(sbox(TX, -400, EX, 0))
    fine("OKC", TS, ZT, 4.7, down=True)
    yn = ny(TX)
    quad("WPL", (TX, YS, ZT), (TX, yn, ZT), (TX, yn, ZH), (TX, YS, ZH), (-1, 0, 0))              # the white bulkhead
    quad("ACD", (TX - 0.07, YS + 1, 13.35), (TX - 0.07, yn - 1.5, 13.35), (TX - 0.07, yn - 1.5, 13.75), (TX - 0.07, YS + 1, 13.75), (-1, 0, 0))
    y = YS + 4
    while y < ny(EX) - 3:                                                  # pairs of small square lamps in the timber
        for dx in (-0.45, 0.45):
            quad("LT2", *[(-17 + dx + a, y + b, ZT - 0.06) for a, b in ((-0.3, -0.3), (0.3, -0.3), (0.3, 0.3), (-0.3, 0.3))], n=(0, 0, -1))
        y += 7.5
    hallw = HW.intersection(sbox(-200, -400, TX - 1, 0)).difference(Polygon(ngon(VX, VY, VR + 2.5, 32))).buffer(-1.5)
    for ix in range(-13, -2):
        for iy in range(-27, -9):
            x, y = ix * 8.0 + (4 if iy % 2 else 0), iy * 8.0
            if hallw.contains(Point(x, y)):
                disc("LT2", x, y, ZH - 0.06, 0.36, 8)
    # ---- the round void: oak band, five timber rails, white upper walls, spiral plaster ceiling ----
    N = 48
    rin, rout = ngon(VX, VY, VR, N), ngon(VX, VY, VR + 1.0, N)
    for k in range(N):                                                    # veneer panels 5.5 wide, each its own tone
        p, q = rin[k], rin[(k + 1) % N]
        c = (255, 232, 246, 222, 250, 236, 228)[(k // 2) * 3 % 7]
        vcquad("OKB", [(q[0], q[1], ZB), (p[0], p[1], ZB), (p[0], p[1], ZG), (q[0], q[1], ZG)], [(c,) * 3] * 4)
    g.ring("OKW", rout, ZB, ZH)
    g.annulus("WNG", rout, rin, ZB, down=True)
    g.annulus("OKW", rout, rin, ZG)
    g.ring("LWM", ngon(VX, VY, VR + 0.45, N), ZG, ZG + 0.16, inward=True)
    for j in range(5):
        z = ZG + 0.75 + j * 0.62
        rp = ngon(VX, VY, VR + 0.55, 24)
        for k in range(24):
            g.tube("OKC", (*rp[k], z), (*rp[(k + 1) % 24], z), 0.26 if j < 4 else 0.36)
    for k in range(0, N, 3):
        a = 2 * math.pi * k / N
        box("OKC", VX + (VR + 0.72) * math.cos(a), VY + (VR + 0.72) * math.sin(a), ZG, 0.16, 0.36, 3.4, a, faces=SIDES)
    RU = 32.0
    up = ngon(VX, VY, RU, N)
    for k in range(N):
        a = (k + 0.5) * 360 / N
        p, q = up[k], up[(k + 1) % N]
        inn = (VX - (p[0] + q[0]) / 2, VY - (p[1] + q[1]) / 2, 0)
        Z = lambda c, z: (c[0], c[1], z)
        if 128 < a < 232:                                                 # the west: windows behind a patterned film
            quad("OKW", Z(p, ZG - 2.5), Z(q, ZG - 2.5), Z(q, 20.0), Z(p, 20.0), inn)
            quad("FLM", Z(p, 20.0), Z(q, 20.0), Z(q, 27.5), Z(p, 27.5), inn)
            quad("WPL", Z(p, 27.5), Z(q, 27.5), Z(q, ZV), Z(p, ZV), inn)
            u = M.unit(inn[:2])
            box("WNG", p[0] + u[0] * 0.2, p[1] + u[1] * 0.2, 20.0, 0.3, 0.3, 7.5, math.radians(a), faces=S4)
            for z in (20.0, 25.4, 27.3):
                g.tube("WNG", (p[0] + u[0] * 0.2, p[1] + u[1] * 0.2, z), (q[0] + u[0] * 0.2, q[1] + u[1] * 0.2, z), 0.2)
        else:
            quad("OKW", Z(p, ZG - 2.5), Z(q, ZG - 2.5), Z(q, 25.0), Z(p, 25.0), inn)
            quad("WPL", Z(p, 25.0), Z(q, 25.0), Z(q, ZV), Z(p, ZV), inn)
    # the stepped spiral: each ring's centre wanders, each step 0.4 higher toward the middle
    prev, zp = up, ZV - 2.2
    rad = (28.6, 24.6, 20.8, 17.2, 13.8, 10.6)
    for j, R in enumerate(rad):
        a = math.radians(40 + 62 * j)
        c = ngon(VX + 1.5 * math.cos(a), VY + 1.5 * math.sin(a), R, N)
        g.annulus("WPL", prev, c, zp, down=True)
        z2 = zp + 2.2 / len(rad)
        g.ring("WPL", c, zp, z2, inward=True)
        prev, zp = c, z2
        for q in range(8):
            if j in (1, 3):
                b = 2 * math.pi * (q + 0.5 * (j == 3)) / 8
                disc("LT2", VX + (R - 1.6) * math.cos(b), VY + (R - 1.6) * math.sin(b), zp - 0.06, 0.3, 8)
    g.cap("WPL", prev, zp, down=True)
    for k in range(N):                                                    # the dark air slot round the ceiling's edge
        if k % 8 != 7:
            a, b = ngon(VX, VY, RU - 0.9, N), ngon(VX, VY, RU - 1.35, N)
            quad("ACD", (*a[k], ZV - 2.26), (*a[(k + 1) % N], ZV - 2.26), (*b[(k + 1) % N], ZV - 2.26), (*b[k], ZV - 2.26), (0, 0, -1))
    chandelier()
    # three round teak columns with a grey stone face at the void's N, W and S edge
    for ang in (90, 180, 270):
        a = math.radians(ang)
        x, y = VX + (VR - 2.2) * math.cos(a), VY + (VR - 2.2) * math.sin(a)
        g.ring("TKR", ngon(x, y, 1.75, 20), 0.06, ZV - 0.4)
        g.ring("SKS", ngon(x, y, 1.82, 20), 0.06, 0.5)
        b = 0.0 if ang != 180 else math.radians(-25)
        box("SKS", x + 1.72 * math.cos(b), y + 1.72 * math.sin(b), 0.5, 0.36, 1.5, ZV - 0.9, b, faces=S4)
        coll(x, y, 0.0, 3.4, 3.4, ZV)
    # ---- the lounge in the void ----
    g.cap("RGB", ngon(VX, VY, 9.0, 32), 0.13)
    g.ring("RGB", ngon(VX, VY, 9.0, 32), 0.06, 0.13)
    for i, (dx, dy, h) in enumerate(((0, 0, 3.3), (2.2, 1.0, 2.7), (-2.1, 1.1, 2.9), (0.9, -2.2, 2.6), (-1.3, -2.0, 3.0))):
        x, y, s = VX + dx, VY + dy, 1.7                                    # five dark steel-frame tables of flowers
        for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            box("WNG", x + a * (s / 2 - 0.06), y + b * (s / 2 - 0.06), 0.13, 0.12, 0.12, h - 0.13, faces=S4)
        for a in (-1, 1):
            box("WNG", x, y + a * (s / 2 - 0.06), 0.2, s - 0.24, 0.12, 0.12)
            box("WNG", x + a * (s / 2 - 0.06), y, 0.2, 0.12, s - 0.24, 0.12)
        box("WNG", x, y, h, s, s, 0.12)
        lathe("GLC", x, y, [(h + 0.12, 0.32), (h + 1.3, 0.36)], 8)
        if i % 2:
            orchids(x, y, h + 1.1, 0.8, 1.2, rng, 12)
        for k in range(5):
            frond("GRL" if k % 2 else "GRD2", x, y, h + 1.0, 2 * math.pi * (k + rng.random()) / 5, rng.uniform(1.4, 2.1), rng.uniform(2.0, 3.0), 0.75, 0.3)
    coll(VX, VY, 0.0, 6.0, 6.0, 3.4)
    for ang in (50, 125, 235, 310):
        a = math.radians(ang)
        chrome_screen(a, 18.2, rng)
        arc_sofa(a, 16.4, math.radians(44))
        for s in (-1, 1):
            b = a + s * math.radians(12)
            round_table(VX + 11.9 * math.cos(b), VY + 11.9 * math.sin(b), 2.7)
        for s in (-1, 1):
            b = a + s * math.radians(29)
            tub(VX + 11.6 * math.cos(b), VY + 11.6 * math.sin(b), a + math.pi / 2 * -s + 0.4 * s, "SFB" if s > 0 else "DGS")
    # ---- the east wall, south to north ----
    SK = 0.55
    wall_e("SKS", YS, -209, 0.06, SK, EX - 0.07)
    wall_e("OKW", YS, -209, 0.06, ZT)
    frame(-213.5, 7.4, 2.5, 2.9, "PRK", shirt="PR4")                      # the framed shirts: one white, two red
    for y in (-215.0, -212.0):
        frame(y, 4.0, 2.6, 2.9, "LZB", shirt="PR1")
    for y in (-208.0, -177.0):                                            # the dark columns at the black wall's ends
        box("BPN", EX - 0.9, y, 0.06, 1.8, 2.0, ZT - 0.06, faces=S4)
        coll(EX - 0.9, y, 0.0, 1.8, 2.0, ZT)
    wall_e("GBK", -207, -178, 0.06, ZT)
    for j in range(13):                                                   # fine white lines sweeping up to the right
        prev = None
        ph, am, z0, rise = rng.uniform(0, 6.28), rng.uniform(0.5, 1.4), rng.uniform(-3.5, 9.5), rng.uniform(1.0, 7.5)
        for k in range(37):
            u = k / 36
            yy = -178.4 - 28.2 * u                                        # north (the reader's left) to south
            zz = z0 + rise * u ** 1.5 + am * math.sin(ph + u * 5.2) + 0.5 * am * math.sin(2 * ph + u * 11)
            cur = (yy, zz)
            if prev and all(0.7 < z_ < ZT - 0.2 for z_ in (prev[1], zz)):
                w = 0.05
                quad("WLN", (EX - 0.07, prev[0], prev[1] - w), (EX - 0.07, yy, zz - w), (EX - 0.07, yy, zz + w), (EX - 0.07, prev[0], prev[1] + w), (-1, 0, 0))
            prev = cur
    tv(EX - 1.8, -177.0, 5.2, 1.7, 1.1, (-1, 0), menu=True)
    # the long white marble desk, black foot, three screens, a flower at its end
    box("BPN", -19.0, -192.5, 0.06, 2.2, 25.4, 0.34, faces=S4)
    box("MWV", -19.0, -192.5, 0.4, 2.7, 26.0, 3.1, faces=ALL)
    coll(-19.0, -192.5, 0.0, 2.7, 26.0, 3.5)
    for y in (-184.5, -190.0, -195.5, -201.0):
        box("BPN", -18.4, y, 3.55, 0.5, 0.7, 0.08)
        box("BPN", -18.4, y, 3.6, 0.12, 1.7, 1.15)
    lathe("GLC", -19.0, -180.6, [(3.5, 0.25), (4.5, 0.3)], 8)
    orchids(-19.0, -180.6, 4.3, 0.75, 1.1, rng, 12)
    # rope stanchions in front of the desk
    posts = [(-24.5, y) for y in (-183.0, -188.0, -193.0, -198.0)]
    for x, y in posts:
        M._cyl("CHM", x, y, 0.06, 0.2, 0.5, 10)
        M._cyl("CHM", x, y, 0.2, 3.1, 0.09, 6)
    for (x0, y0), (x1, y1) in zip(posts, posts[1:]):
        prev = None
        for k in range(9):
            t = k / 8
            cur = (x0, y0 + (y1 - y0) * t, 2.95 - 3.0 * t * (1 - t))
            if prev:
                g.tube("PRK", prev, cur, 0.13)
            prev = cur
    # the oak niche: small frames, two dark shirts, a grid of plaques, the orange painting
    wall_e("OKW", -176, -164, 0.06, ZT)
    wall_e("SKS", -176, -164, 0.06, SK, EX - 0.07)
    for k in range(5):
        frame(-165.6 - k * 1.3, 9.6, 0.95, 0.75, "PR4")
    for y in (-166.4, -169.2):
        frame(y, 6.5, 2.4, 2.6, "MWV", shirt="WNG")
    for r in range(3):
        for c in range(4):
            frame(-165.7 - c * 1.35, 5.2 - r * 1.15, 1.0, 0.9, "PR4")
    frame(-174.3, 3.4, 1.7, 5.6, "PR2")
    # the folded white marble wall with an oak band and four tall vases
    n = 8
    for k in range(n):
        ya, yb = -164 + 16.0 * k / n, -164 + 16.0 * (k + 1) / n
        da, db = (0.05, 0.45) if k % 2 else (0.45, 0.05)
        cuts = [(0.06, 3.6, "MWV"), (3.6, 6.8, "OKW"), (6.8, ZT, "MWV")] if k % 2 else [(0.06, ZT, "MWV")]
        for z0, z1, grp in cuts:
            quad(grp, (EX - da, ya, z0), (EX - db, yb, z0), (EX - db, yb, z1), (EX - da, ya, z1), (-1, 0, 0))
    wall_e("SKS", -164, -148, 0.06, SK, EX - 0.52)
    for y, s_ in ((-148, 1), (-164, -1)):                                 # the fold stands proud of the oak: close its two ends
        quad("SKS", (EX - 0.52, y, 0.06), (EX, y, 0.06), (EX, y, SK), (EX - 0.52, y, SK), (0, s_, 0))
        quad("MWV", (EX - 0.45, y, SK), (EX, y, SK), (EX, y, ZT), (EX - 0.45, y, ZT), (0, s_, 0))
    for k in range(4):
        vase(EX - 2.3, -161.4 + 3.6 * k, rng)
    # the oak wall, read left to right off the clips (-1pLVzY4nZM, 2lNMZKxLO98): the screen, a blue diamond, the door with the
    # glass slit, a slatted strip with the red alarm over it, the second door, the purple diamond high, a blue one lower
    wall_e("OKW", -148, -132, 0.06, ZT)
    slats(EX, -148, -132.4, 8.9, ZT - 0.02)
    for a, b in ((-148, -143.65), (-140.65, -139.65), (-136.65, -132.4)):
        slats(EX, a, b, SK, 2.9)
        wall_e("SKS", a, -132 if b == -132.4 else b, 0.06, SK, EX - 0.24)
    oak_door(-138.15, w=2.4, slit=True)
    oak_door(-142.15, w=2.4, hand=1)
    tv(EX, -133.3, 4.4, 1.7, 1.05, (-1, 0))
    lozenge(-135.45, 6.0, 1.1, "LZB")
    lozenge(-144.75, 7.2, 1.1, "LZP")
    lozenge(-146.85, 5.4, 1.1, "LZB")
    for z in (7.85, 8.35):
        box("PR1", EX - 0.1, -140.15, z, 0.2, 0.32, 0.32)
    # the lift lobby: three steel doors in oak frames on its south side, white marble piers with light strips
    zl = 13.2
    ys = -132.0
    P = lambda x, z, d=0.0: (x, ys + d, z)
    spots = [(-8.0, -4.2), (-1.6, 2.2), (4.8, 8.6)]
    edges = [EX] + [v for s in spots for v in s] + [RX1]
    for k in range(0, len(edges), 2):
        x0, x1 = edges[k], edges[k + 1]
        box("MWV", (x0 + x1) / 2, ys + 0.2, 0.06, x1 - x0, 0.4, zl - 0.06, faces=("+y", "+x", "-x"))
        quad("SKS", P(x0, 0.06, 0.47), P(x1, 0.06, 0.47), P(x1, SK, 0.47), P(x0, SK, 0.47), (0, 1, 0))
        if k:
            xm = x0 + 1.3 if k == len(edges) - 2 else (x0 + x1) / 2
            quad("LT2", P(xm - 0.13, SK, 0.47), P(xm + 0.13, SK, 0.47), P(xm + 0.13, zl - 0.1, 0.47), P(xm - 0.13, zl - 0.1, 0.47), (0, 1, 0))
    for i, (x0, x1) in enumerate(spots):
        quad("OKW", P(x0, 7.6), P(x1, 7.6), P(x1, zl), P(x0, zl), (0, 1, 0))
        slats(ys, x0, x1, 9.4, zl - 0.02, axis="x", face=1)
        for x in (x0 + 0.2, x1 - 0.2):
            box("FOK", x, ys + 0.15, 0.06, 0.4, 0.3, 7.54, faces=("+y", "+x", "-x"))
        box("FOK", (x0 + x1) / 2, ys + 0.15, 7.2, x1 - x0 - 0.8, 0.3, 0.4, faces=("+y", "bottom"))
        for sg in (-1, 1):
            xa = (x0 + x1) / 2
            quad("SDC", P(xa, 0.06, 0.04), P(xa + sg * 1.5, 0.06, 0.04), P(xa + sg * 1.5, 7.2, 0.04), P(xa, 7.2, 0.04), (0, 1, 0))
        quad("PRK", P((x0 + x1) / 2 - 0.025, 0.06, 0.1), P((x0 + x1) / 2 + 0.025, 0.06, 0.1), P((x0 + x1) / 2 + 0.025, 7.2, 0.1), P((x0 + x1) / 2 - 0.025, 7.2, 0.1), (0, 1, 0))
        box("WPL", (x0 + x1) / 2, ys + 0.1, 8.0, 1.1, 0.2, 0.35, faces=("+y", "top", "bottom", "+x", "-x"))
        box("SPS", x1 + 0.75, ys + 0.47, 3.6, 0.3, 0.1, 0.9)
    quad("MWV", (EX, -118, 0.06), (RX1, -118, 0.06), (RX1, -118, zl), (EX, -118, zl), (0, -1, 0))
    quad("OKW", (RX1, -132, 0.06), (RX1, -118, 0.06), (RX1, -118, zl), (RX1, -132, zl), (-1, 0, 0))
    g.capshape("WPL", REC, zl, down=True)
    quad("WPL", (EX, -132, ZT), (EX, -118, ZT), (EX, -118, zl), (EX, -132, zl), (1, 0, 0))
    # the white rounded tray hanging under it, open in the middle for the amber rods
    rr = lambda m, zz: ccw([(p[0], p[1]) for p in sbox(-7.5 + m, -130.0 + m, 9.5 - m, -120.0 - m).buffer(0).buffer(-1.6).buffer(1.6, quad_segs=5).exterior.coords[:-1]])
    o_, i_ = rr(0.0, 0), rr(1.4, 0)
    if len(o_) == len(i_):
        g.annulus("WPL", o_, i_, 12.3, down=True)
    g.ring("WPL", o_, 12.3, zl)
    g.ring("LWM", i_, 12.3, zl, inward=True)
    for ix in range(17):
        for iy in range(9):
            x, y = -5.4 + ix * 0.8 + rng.uniform(-0.15, 0.15), -128.0 + iy * 0.75 + rng.uniform(-0.15, 0.15)
            L = rng.uniform(1.3, 3.6)
            g.tube("AMR", (x, y, zl - 0.05), (x, y, 12.7 - L), 0.15)
    for a, b, c, d in ((EX, -132, RX1, -132), (RX1, -132, RX1, -118), (RX1, -118, EX, -118)):
        M.coll_wall((a, b), (c, d), 0.0, ZT, 0.8, inward=(0, -1) if b == d == -132 else (1, 0) if a == c else (0, 1))
    # the oak pier with the floor directory
    box("OKW", EX - 0.35, -116, 0.06, 0.7, 4.0, ZT - 0.06, faces=("-x", "+y", "-y"))
    slats(EX - 0.7, -118, -114, 9.0, ZT - 0.02)
    slats(EX - 0.7, -118, -114, SK, 3.0)
    wall_e("SKS", -118, -114, 0.06, SK, EX - 0.94)
    box("PLG", EX - 0.78, -116, 7.5, 0.16, 1.7, 1.1, faces=("-x", "+y", "-y", "top", "bottom"))
    text((EX - 0.92, -116, 8.05), (-1, 0), 1.6, 1.0, "Laguna\nWellness\nLevel 6", (40, 60, 20))
    box("WPL", EX - 0.78, -116, 3.4, 0.16, 1.7, 3.9, faces=("-x", "+y", "-y", "top", "bottom"))
    for k in range(13):                                                   # its small print
        z = 6.95 - k * 0.26
        w = (0.55, 0.9, 0.7, 1.0)[k % 4]
        quad("ACD", (EX - 0.92, -115.4, z), (EX - 0.92, -115.4 - w, z), (EX - 0.92, -115.4 - w, z + 0.09), (EX - 0.92, -115.4, z + 0.09), (-1, 0, 0))
    # the parasol walls, white marble either side of an oak bay with a door
    for a, b in ((-114, -98), (-92, -84)):
        ny_, nz_ = int((b - a) / 1.8), 7
        for i in range(ny_):
            for j in range(nz_):
                wall_e("MWV", a + (b - a) * i / ny_, a + (b - a) * (i + 1) / ny_, 0.06 + (ZT - 0.06) * j / nz_, 0.06 + (ZT - 0.06) * (j + 1) / nz_)
        wall_e("SKS", a, b, 0.06, SK, EX - 0.07)
    for y, z, d, c in ((-98.9 - 0.4, 6.2, 2.4, "PR1"), (-101.3, 9.3, 2.9, "PR2"), (-101.5, 4.2, 2.1, "PR4"), (-104.9, 8.5, 4.1, "PR3"),
                       (-106.2, 4.9, 2.9, "PR4"), (-108.6, 7.4, 2.8, "PR2"), (-111.0, 5.6, 1.6, "PR5"), (-112.3, 8.7, 2.6, "PR6")):
        parasol(y, z, d, c, 0)
    text((EX - 0.1, -111.9, 3.9), (-1, 0), 3.4, 0.62, "#Meli\u00e1 Yangon", (40, 40, 42), "Gotham")
    for y, z, d, c in ((-91.2, 9.0, 1.3, "PR4"), (-88.9, 8.6, 2.8, "PR3"), (-90.7, 6.3, 1.6, "PR1"), (-86.7, 7.4, 1.2, "PR5"),
                       (-87.5, 5.6, 2.3, "PR6"), (-85.4, 5.2, 1.9, "PR5")):
        parasol(y, z, d, c, 0)
    wall_e("OKW", -98, -92, 0.06, ZT)
    slats(EX, -98, -92, 8.9, ZT - 0.02)
    for a, b in ((-98, -97.2), (-92.9, -92)):
        slats(EX, a, b, SK, 2.9)
    oak_door(-95.0, w=3.3)
    # Elyxr: a glass front under a slatted oak head, a small bright shop behind it (cakes and bread counter)
    ye = ny(EX)
    zf = 9.0
    quad("OKW", (EX, -84, zf), (EX, ye, zf), (EX, ye, ZT), (EX, -84, ZT), (-1, 0, 0))
    slats(EX, -84, ye - 0.1, zf + 0.1, ZT - 0.02)
    two("GLC", (EX, -84, 0.3), (EX, ye, 0.3), (EX, ye, zf), (EX, -84, zf))
    box("SPS", EX, (-84 + ye) / 2, 0.06, 0.3, ye + 84, 0.24)
    for y in (-83.8, -79.7, -75.6):
        box("SPS", EX, y, 0.3, 0.2, 0.2, zf - 0.3, faces=S4)
    text((EX - 0.3, (-84 + ye) / 2, 7.6), (-1, 0), 4.2, 1.3, "elyxr", (196, 150, 70), "Garamond")
    g.capshape("MFC", ELY, 0.06)
    g.capshape("WPL", ELY, zf, down=True)
    ex, ey = 1.5, min(ny(1.5), -66.0)
    quad("OKW", (ex, -84, 0.06), (ex, ey, 0.06), (ex, ey, zf), (ex, -84, zf), (-1, 0, 0))
    quad("MWV", (EX, -84, 0.06), (ex, -84, 0.06), (ex, -84, zf), (EX, -84, zf), (0, 1, 0))
    quad("OKW", (EX, ye, 0.06), (ex, ny(ex), 0.06), (ex, ny(ex), zf), (EX, ye, zf), (nn[0], nn[1], 0))
    box("MWV", -3.6, -77.6, 0.06, 2.4, 9.0, 2.6, faces=SIDES)
    two("GLC", (-4.8, -82.1, 2.66), (-4.8, -73.1, 2.66), (-4.8, -73.1, 4.1), (-4.8, -82.1, 4.1))
    for k in range(9):
        box(("C3C", "C6F", "C1A", "FOK")[k % 4], -3.9, -81.5 + k * 0.95, 2.66, 0.9, 0.6, 0.3 + 0.12 * (k % 3), faces=SIDES)
    for z in (3.2, 4.8, 6.4):
        box("FOK", 1.0, -76.5, z, 1.0, 13.0, 0.12)
        for k in range(12):
            box(("C3C", "C4D", "C5E", "C6F", "ORW", "C1A")[(k * 5 + int(z)) % 6], 1.0, -82.4 + k * 1.05, z + 0.12, 0.6, 0.55, 0.55 + 0.14 * (k % 4), faces=SIDES)
    for y in (-81, -77, -73):
        disc("LT2", -4.5, y, zf - 0.06, 0.5, 10)
    M.coll_wall((EX, -84), (EX, ye), 0.0, ZT, 0.8, inward=(1, 0))
    M.coll_wall((EX, YS), (EX, -132), 0.0, ZT, 0.8, inward=(1, 0))
    M.coll_wall((EX, -118), (EX, -84), 0.0, ZT, 0.8, inward=(1, 0))
    # ---- the south wall: oak, glass doors to Garbo, tall slits of light ----
    x0s = xw(YS)
    quad("OKW", (x0s, YS, 0.06), (TX, YS, 0.06), (TX, YS, ZH), (x0s, YS, ZH), (0, 1, 0))
    quad("OKW", (TX, YS, 0.06), (EX, YS, 0.06), (EX, YS, ZT), (TX, YS, ZT), (0, 1, 0))
    for a, b in ((x0s, -21.4), (-14.6, EX)):
        quad("SKS", (a, YS + 0.07, 0.06), (b, YS + 0.07, 0.06), (b, YS + 0.07, SK), (a, YS + 0.07, SK), (0, 1, 0))
    for x in (-21.0, -18.0, -15.0):
        box("WNG", x, YS + 0.2, 0.06, 0.4, 0.4, 8.4, faces=("+y", "+x", "-x"))
    box("WNG", -18.0, YS + 0.2, 8.46, 6.4, 0.4, 0.5, faces=("+y", "top", "bottom", "+x", "-x"))
    for x in (-19.5, -16.5):
        quad("FLM", (x - 1.3, YS + 0.12, 0.1), (x + 1.3, YS + 0.12, 0.1), (x + 1.3, YS + 0.12, 8.4), (x - 1.3, YS + 0.12, 8.4), (0, 1, 0))
        box("SPS", x + (1.0 if x < -18 else -1.0), YS + 0.3, 2.8, 0.1, 0.16, 2.0)
    for x in (-36.5, -42.5, -48.5, -54.5):
        quad("LT2", (x - 0.45, YS + 0.07, 1.6), (x + 0.45, YS + 0.07, 1.6), (x + 0.45, YS + 0.07, 10.4), (x - 0.45, YS + 0.07, 10.4), (0, 1, 0))
        for sg in (-1, 1):
            box("FOK", x + sg * 0.55, YS + 0.12, 1.5, 0.2, 0.24, 9.0, faces=("+y", "+x", "-x", "top", "bottom"))
    text((-29.0, YS + 0.12, 8.0), (0, 1), 6.0, 2.0, "garbo", (50, 40, 34), "GothamBold")
    M.coll_wall((x0s, YS), (EX, YS), 0.0, ZT, 0.8, inward=(0, -1))
    # ---- the slanted north wall: oak, grey stone piers, bright windows behind the bar ----
    at = lambda x, d=0.0: (x + nn[0] * d, ny(x) + nn[1] * d)
    wx0, wx1 = -78.0, -46.0
    for a, b in ((NA[0], wx0), (wx1, TX), (TX, EX)):
        zt = ZT if a >= TX else ZH
        p, q = at(a), at(b)
        quad("OKW", (*p, 0.06), (*q, 0.06), (*q, zt), (*p, zt), (nn[0], nn[1], 0))
        p, q = at(a, 0.07), at(b, 0.07)
        quad("SKS", (*p, 0.06), (*q, 0.06), (*q, SK), (*p, SK), (nn[0], nn[1], 0))
    p, q = at(wx0), at(wx1)
    quad("SKS", (*p, 0.06), (*q, 0.06), (*q, 3.2), (*p, 3.2), (nn[0], nn[1], 0))
    quad("FLM", (*p, 3.2), (*q, 3.2), (*q, 12.4), (*p, 12.4), (nn[0], nn[1], 0))
    quad("OKW", (*p, 12.4), (*q, 12.4), (*q, ZH), (*p, ZH), (nn[0], nn[1], 0))
    yaw = math.atan2(ne[1], ne[0])
    for k in range(5):
        x = wx0 + (wx1 - wx0) * k / 4
        c = at(x, 0.5)
        box("SKS" if k in (0, 4) else "WNG", c[0], c[1], 0.06, 1.6 if k in (0, 4) else 0.4, 1.0, ZH - 0.06, yaw, faces=("-y", "+x", "-x"))
    r2 = random.Random(77)
    for k in range(7):                                                    # a second, taller set between them
        c = at(wx0 + 4.9 + k * 3.8, 1.6)
        plant(c[0], c[1], 2.2, r2.uniform(6.0, 8.5), 2.0, 8, r2, 0.75)
    for k in range(8):                                                    # planting against the windows
        x = wx0 + 3 + k * 3.8
        c = at(x, 1.6)
        plant(c[0], c[1], 2.2, rng.uniform(3.5, 6.0), 1.9, 7, rng)
    a, b = at(wx0 + 1.5, 1.6), at(wx1 - 1.5, 1.6)
    box("SKS", (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0.06, math.dist(a, b), 1.4, 2.2, yaw, faces=SIDES)
    M.coll_wall(NA, NB, 0.0, ZT, 0.8, inward=(-nn[0], -nn[1]))
    M.coll_wall(at(wx0, 1.2), at(wx1, 1.2), 0.0, 4.0, 2.0)
    # ---- the bar (north-west): black stone counter, wooden stools, hanging rack with plants, folding oak screens ----
    by, bx0, bx1 = -117.5, -72.0, -49.0
    bc, bl = (bx0 + bx1) / 2, bx1 - bx0
    box("GBR", bc, by, 0.06, bl, 1.9, 3.2, faces=S4)
    box("BPN", bc, by - 0.35, 3.26, bl + 0.8, 3.0, 0.26)
    coll(bc, by, 0.0, bl + 0.8, 2.8, 3.5)
    box("WNG", bc, by + 5.6, 0.06, bl - 4, 1.8, 2.9, faces=SIDES)          # the back counter
    coll(bc, by + 5.6, 0.0, bl - 4, 1.8, 3.0)
    for k in range(14):
        x = bx0 + 3.2 + k * 1.25
        M._cyl(("GLC", "PR5", "LZB", "GRL", "GLF")[k % 5], x, by + 5.5, 2.96, 3.9 + 0.2 * (k % 3), 0.17, 6)
    for x, w in ((-52.5, 1.6), (-57.5, 2.2), (-68.0, 1.4)):
        box("SPS", x, by + 0.3, 3.52, w, 1.0, 1.2, faces=SIDES)
    for k in range(6):
        x = bx0 + 2.2 + k * (bl - 4.4) / 5
        y = by - 3.4
        for a in range(4):
            t = math.pi / 4 + a * math.pi / 2
            g.tube("FTK", (x + 0.65 * math.cos(t), y + 0.65 * math.sin(t), 0.06), (x + 0.48 * math.cos(t), y + 0.48 * math.sin(t), 2.2), 0.16)
        for a in range(4):
            t, t2 = math.pi / 4 + a * math.pi / 2, math.pi / 4 + (a + 1) * math.pi / 2
            g.tube("FTK", (x + 0.58 * math.cos(t), y + 0.58 * math.sin(t), 0.9), (x + 0.58 * math.cos(t2), y + 0.58 * math.sin(t2), 0.9), 0.12)
        M._cyl("FTK", x, y, 2.2, 2.42, 0.72, 12)
        frm = [(x + 0.7 * math.cos(t), y + 0.7 * math.sin(t)) for t in (math.radians(200), math.radians(235), math.radians(270), math.radians(305), math.radians(340))]
        for p, q in zip(frm, frm[1:]):
            two("FTK", (*p, 2.7), (*q, 2.7), (*q, 3.15), (*p, 3.15))
        coll(x, y, 0.0, 1.3, 1.3, 2.4)
    # the rack: a chrome frame hung from the ceiling, two shelves, plants on top, glasses under it
    rx0, rx1, ry0, ry1 = bc - 6.5, bc + 6.5, by - 0.9, by + 1.3
    for x in (rx0, bc, rx1):
        for y in (ry0, ry1):
            box("CHM", x, y, 7.6, 0.12, 0.12, ZH - 7.6, faces=S4)
    for z in (7.6, 9.4, 11.0):
        for y in (ry0, ry1):
            box("CHM", bc, y, z, 13.0, 0.1, 0.1)
        for x in (rx0, rx1):
            box("CHM", x, (ry0 + ry1) / 2, z, 0.1, ry1 - ry0, 0.1)
        if z < 11:
            two("GLC", (rx0, ry0, z + 0.15), (rx1, ry0, z + 0.15), (rx1, ry1, z + 0.15), (rx0, ry1, z + 0.15))
    for k in range(9):
        x = rx0 + 0.9 + k * 1.4
        plant(x, by + 0.2, (9.55 if k % 2 else 7.75), 0.9, 1.0, 6, rng, 0.32)
    for k in range(20):
        x = rx0 + 0.5 + k * 0.63
        M._cyl("GLC", x, by + (0.5 if k % 2 else -0.3), 6.95, 7.5, 0.16, 6)
    # square columns: teak with a grey-brown granite face; TVs on two of them
    for x, y, faces_, tvn in ((-44.0, -116.0, (0, -1), (0, -1)), (-77.0, -116.0, (0, -1), None), (-36.0, -149.0, (-1, 0), (0, 1)), (-70.0, -148.0, (0, 1), None)):
        s = 3.6
        box("TKR", x, y, 0.06, s, s, ZH - 0.06, faces=S4)
        g.ring("SKS", ccw([(x - s / 2 - 0.07, y - s / 2 - 0.07), (x + s / 2 + 0.07, y - s / 2 - 0.07), (x + s / 2 + 0.07, y + s / 2 + 0.07), (x - s / 2 - 0.07, y + s / 2 + 0.07)]), 0.06, 0.5)
        for sg in ((1, -1) if tvn != faces_ else (-1,)):
            fx, fy = faces_[0] * sg, faces_[1] * sg
            t = (-fy, fx)
            c = (x + fx * (s / 2 + 0.07), y + fy * (s / 2 + 0.07))
            quad("GBR", *[(c[0] + t[0] * a, c[1] + t[1] * a, z) for a, z in ((-1.25, 0.5), (1.25, 0.5), (1.25, ZH), (-1.25, ZH))], n=(fx, fy, 0))
        if tvn:
            tv(x + tvn[0] * s / 2, y + tvn[1] * s / 2, 6.0, 2.9, 1.7, tvn, menu=True)
        coll(x, y, 0.0, s, s, ZH)
    # the folding screens: waist-high framed oak leaves in a zigzag, between the bar and the hall
    x, y = -45.0, -127.0
    ang = [20, -20]
    prev = (x, y)
    for k in range(18):
        a = math.radians(180 + ang[k % 2])
        cur = (prev[0] + 1.75 * math.cos(a), prev[1] + 1.75 * math.sin(a))
        m = ((prev[0] + cur[0]) / 2, (prev[1] + cur[1]) / 2)
        h = 3.8 + (0.0, 0.32, 0.12, 0.42)[k % 4]
        box("FTP", m[0], m[1], 0.25, 1.62, 0.14, h - 0.25, a)
        nn2 = (-math.sin(a), math.cos(a))
        for sg in (-1, 1):                                                # the raised frame round each panel
            for s in (-1, 1):
                c = (m[0] + math.cos(a) * s * 0.72 + nn2[0] * sg * 0.1, m[1] + math.sin(a) * s * 0.72 + nn2[1] * sg * 0.1)
                box("FTK", c[0], c[1], 0.25, 0.14, 0.06, h - 0.27, a, faces=ALL)
        coll(m[0], m[1], 0.0, 1.7, 0.3, 3.9, a)
        prev = cur
    # terrace chairs and tables between the screens and the counter
    for x in (-54.0, -63.0, -71.0):
        round_table(x, -123.6 + (0.4 if x < -60 else 0), 2.2, 1.9)
        for s in (-1, 1):
            tub(x + s * 2.6, -123.6, math.pi if s > 0 else 0.0)
    # ---- lounge seats along the garden windows ----
    for y, f in ((-131.0, -math.pi / 2), (-139.5, math.pi / 2)):
        block_sofa(xw(-135) + 9.0, y, f, 7.5)
    box("OTT", xw(-135) + 9.0, -135.2, 0.06, 3.4, 3.4, 1.25, faces=SIDES)
    coll(xw(-135) + 9.0, -135.2, 0.0, 3.4, 3.4, 1.3)
    block_sofa(xw(-152) + 4.4, -152.0, 0.0, 7.0)
    round_table(xw(-152) + 9.4, -152.0, 2.4)
    for y, f in ((-148.8, -math.pi / 2), (-155.4, math.pi / 2)):
        tub(xw(-152) + 9.6, y, f, "OTT")
    for x, y, f in ((-33.0, -145.4, math.pi / 2), (-39.0, -145.4, math.pi / 2), (-67.0, -144.4, math.pi / 2)):
        tub(x, y, f, "OTT")
    round_table(-36.0, -144.6, 1.8)
    # ---- the two small desks on the east side: white marble top on black, dark chairs ----
    for y, x in ((-151.6 + 11.5, -18.5), (-170.0, -18.0)):
        box("BPN", x, y, 0.06, 1.8, 4.6, 2.1, faces=S4)
        box("MWV", x, y, 2.16, 2.6, 6.2, 0.3)
        box("MWV", x, y - 2.95, 0.06, 2.6, 0.3, 2.1, faces=S4)
        coll(x, y, 0.0, 2.6, 6.2, 2.5)
        for s in (-1, 1):
            wenge_chair(x - 2.7, y + s * 1.4, 0.0)
        wenge_chair(x + 2.6, y, math.pi)
    # tall black planters of palms along the hall's south-west
    for x, y in ((-30.5, -214.5), (-58.5, -214.5), (-88.0, -211.0), (-99.0, -205.0)):
        box("BPN", x, y, 0.06, 1.7, 1.7, 3.0, faces=S4)
        box("SOI", x, y, 2.9, 1.7, 1.7, 0.1, faces=("top",))
        plant(x, y, 3.0, 4.6, 2.3, 11, rng, 0.6)
        coll(x, y, 0.0, 1.7, 1.7, 3.0)
    # ---- the street glass: collision, and the garden in the covered strip behind the facade line ----
    dN, dS = (xw(dy1 - 0.6), dy1 - 0.6), (xw(dy0 + 0.6), dy0 + 0.6)
    M.coll_wall((xw(gN[1]), gN[1]), dN, 0.0, 14.0, 0.6)
    M.coll_wall(dS, (xw(gS[1]), gS[1]), 0.0, 14.0, 0.6)
    e = M.unit((gS[0] - gN[0], gS[1] - gN[1]))
    out = (e[1], -e[0]) if e[1] * -1 < 0 else (-e[1], e[0])
    if out[0] > 0:
        out = (-out[0], -out[1])
    yaw = math.atan2(e[1], e[0])
    for ya, yb in ((gN[1] - 1.0, dy1 + 4.0), (dy0 - 4.0, gS[1] + 1.0)):
        pa, pb = (xw(ya) + out[0] * 3.6, ya + out[1] * 3.6), (xw(yb) + out[0] * 3.6, yb + out[1] * 3.6)
        L = math.dist(pa, pb)
        box("SKS", (pa[0] + pb[0]) / 2, (pa[1] + pb[1]) / 2, -0.4, L, 1.7, 1.3, yaw, faces=S4)
        box("SOI", (pa[0] + pb[0]) / 2, (pa[1] + pb[1]) / 2, 0.8, L, 1.7, 0.1, yaw, faces=("top",))
        k = max(2, int(L / 1.75))
        for j in range(k):
            t = (j + 0.5) / k
            x, y = pa[0] + (pb[0] - pa[0]) * t, pa[1] + (pb[1] - pa[1]) * t
            tall = j % 2 == 0
            plant(x, y, 0.9, rng.uniform(7.5, 11.5) if tall else rng.uniform(3.0, 5.6), 3.0 if tall else 2.1, 10 if tall else 9, rng, 0.85)
    # ---- lights ----
    for p in ((-17, -210, 10.5), (-20, -193, 10.5), (-17, -170, 10.5), (-17, -154, 10.5), (-17, -138, 10.5), (-17, -106, 10.5), (-17, -88, 10.5),
              (1.5, -125, 10.0), (-4.5, -77.5, 7.5), (-45, -212, 12.5), (-85, -212, 12.5), (-94, -188, 12.5), (-94, -158, 12.5),
              (-40, -155, 12.5), (-66, -152, 12.5), (-82, -136, 12.5), (-48, -134, 12.5), (-60, -112, 11.0), (VX, VY, 26.0), (VX, VY - 11, 11.0), (VX, VY + 11, 11.0)):
        M.LIGHTS.append({"p": p, "kind": "lobby"})
