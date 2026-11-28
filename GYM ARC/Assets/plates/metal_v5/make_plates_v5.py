import sys
# GYM ARC plates v5 (owner 29 Nov: "plates too, theyre ugly rn"; rule: the rarer / pricier, the better it looks).
# v4 was a 12-sided disc with a flat 512px paint job (jagged edge, blurry, every tier the same shape).
# v5 makes, into this folder:
#   maps/plate_<look>_color.png      1024 x 512 colour (left square = the face, both faces share it; right half = the rim)
#   maps/plate_<look>_normal.png     normal map from a height map: raised rim band, recessed face, raised inner ring, hub collar,
#                                    bolt heads, engraved rings / knurl / crystal facets per tier
#   maps/plate_<look>_rough.png, maps/plate_<look>_metal.png
#   plate_inner.obj   20 sides, plain disc (inner plates only show their rim)            80 triangles
#   plate_outer.obj   24 sides, chamfered rim + a hub collar standing out of the face   ~240 triangles
# Axis X, 1 x 1 x 1 (scaled by Size like v4). Run: python make_plates_v5.py
import math, os
import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "maps")
os.makedirs(OUT, exist_ok=True)
W, H = 1024, 512
S = 512                       # face square
R = 250                       # face radius in px (centre 256, 256)
rng = np.random.default_rng(7)

yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
dx, dy = xx - 256, yy - 256
rr = np.hypot(dx, dy) / R     # 0 centre .. 1 edge
ang = np.arctan2(dy, dx)

# zones (by r)
HOLE, HUB, RING_IN, RING_OUT, FACE_OUT, RIM_IN = 0.085, 0.20, 0.215, 0.27, 0.80, 0.845


def hexc(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32)


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def band(a, b, soft=0.004):
    return smooth(a - soft, a + soft, rr) * (1 - smooth(b - soft, b + soft, rr))


def brushed(scale=1.0):
    # concentric lathe lines (fine, like turned metal)
    n = rng.normal(0, 1, 4096).astype(np.float32)
    n = np.convolve(n, np.ones(3) / 3, mode="same")
    idx = np.clip((rr * 1800).astype(int), 0, 4095)
    return n[idx] * scale


def guilloche(k=18, waves=12):
    # engine-turned rings: a fine wave pattern (gold / platinum faces)
    return 0.5 + 0.5 * np.sin(rr * k * math.pi * 2 + 0.6 * np.sin(ang * waves))


def facets(cells=26, seed=3):
    # crystal facets: Voronoi cells in polar-ish space, each a flat tilt -> height planes
    r2 = np.random.default_rng(seed)
    pts = r2.uniform(-1, 1, (cells, 2)).astype(np.float32) * 0.82
    nx, ny = xx / R - 256 / R, yy / R - 256 / R
    d = np.stack([(nx - p[0]) ** 2 + (ny - p[1]) ** 2 for p in pts], 0)
    cid = np.argmin(d, 0)
    srt = np.sort(d, 0)
    edge = np.sqrt(srt[1]) - np.sqrt(srt[0])             # distance to the cell border
    tilt = r2.uniform(-1, 1, (cells, 2)).astype(np.float32)
    shade = r2.uniform(0.0, 1.0, cells).astype(np.float32)
    h = tilt[cid, 0] * nx + tilt[cid, 1] * ny
    return h, shade[cid], edge


def knurl(freq=46):
    # diamond knurl for a rim band (top tiers' rim)
    a = np.abs(np.sin(ang * freq + rr * 90)) + np.abs(np.sin(ang * freq - rr * 90))
    return np.clip(a / 2, 0, 1)


def bolts(n=6, rad=0.145, size=0.022):
    m = np.zeros_like(rr)
    for i in range(n):
        a = 2 * math.pi * (i + 0.5) / n
        bx, by = 256 + math.cos(a) * rad * R, 256 + math.sin(a) * rad * R
        d = np.hypot(xx - bx, yy - by) / R
        m = np.maximum(m, 1 - smooth(size * 0.6, size, d))
    return m


# base height profile (shared by every plate): 0 = face level
def base_height():
    h = np.zeros_like(rr)
    h += 0.55 * band(RIM_IN, 1.0, 0.006)                 # raised rim band
    h += 0.25 * band(FACE_OUT, RIM_IN, 0.01) * smooth(FACE_OUT, RIM_IN, rr)   # the ramp up to it
    h -= 0.04 * band(RING_OUT, FACE_OUT, 0.01)            # face slightly recessed
    h += 0.35 * band(RING_IN, RING_OUT, 0.005)            # raised inner ring
    h += 0.75 * band(HOLE, HUB, 0.005)                    # hub collar
    h -= 0.9 * (1 - smooth(HOLE - 0.006, HOLE + 0.006, rr))   # the hole
    h -= 0.25 * smooth(0.985, 1.0, rr)                    # edge round-over
    return h


def normal_from(h, strength=6.0):
    gy, gx = np.gradient(h)
    nx_, ny_ = -gx * strength, -gy * strength
    nz = np.ones_like(h)
    l = np.sqrt(nx_ ** 2 + ny_ ** 2 + nz ** 2)
    n = np.stack([nx_ / l, ny_ / l, nz / l], -1)
    return ((n * 0.5 + 0.5) * 255).astype(np.uint8)


def ao_from(h):
    # cheap cavity: darken where the height is below its blurred neighbourhood
    img = Image.fromarray(((h - h.min()) / (np.ptp(h) + 1e-6) * 255).astype(np.uint8))
    blur = np.asarray(img.filter(ImageFilter.GaussianBlur(6))).astype(np.float32) / 255
    hh = np.asarray(img).astype(np.float32) / 255
    return np.clip(1 - 2.2 * np.maximum(0, blur - hh), 0.55, 1)


LOOKS = {
    # look: face, rim(band), hub, face rough, face metal, rim rough, rim metal, pattern
    "std_5":   dict(face="#C9CED6", rim="#C9CDD3", hub="#E8EBEF", fr=0.34, fm=1, rr_=0.30, rm=1, pat="std"),
    "std_10":  dict(face="#2E9E4F", rim="#D5DAE1", hub="#E8EBEF", fr=0.38, fm=0, rr_=0.2, rm=1, pat="std", edge="#2E9E4F"),
    "std_25":  dict(face="#E8C21C", rim="#D5DAE1", hub="#E8EBEF", fr=0.38, fm=0, rr_=0.2, rm=1, pat="std", edge="#E8C21C"),
    "std_35":  dict(face="#F07C1A", rim="#D5DAE1", hub="#E8EBEF", fr=0.38, fm=0, rr_=0.2, rm=1, pat="std", edge="#F07C1A"),
    "std_45":  dict(face="#1F5FBF", rim="#D5DAE1", hub="#E8EBEF", fr=0.38, fm=0, rr_=0.2, rm=1, pat="std", edge="#1F5FBF"),
    "std_55":  dict(face="#D7262E", rim="#D5DAE1", hub="#E8EBEF", fr=0.38, fm=0, rr_=0.2, rm=1, pat="std", edge="#D7262E"),
    "std_65":  dict(face="#2A2A30", rim="#D5DAE1", hub="#E8EBEF", fr=0.38, fm=0, rr_=0.2, rm=1, pat="std", edge="#2A2A30"),
    "std_75":  dict(face="#19B3A6", rim="#D5DAE1", hub="#E8EBEF", fr=0.38, fm=0, rr_=0.2, rm=1, pat="std", edge="#19B3A6"),
    "bronze":  dict(face="#C47A45", rim="#9C5A2C", hub="#E2B07E", fr=0.30, fm=1, rr_=0.26, rm=1, pat="bronze"),
    "silver":  dict(face="#E9EEF5", rim="#F7FAFF", hub="#FFFFFF", fr=0.14, fm=1, rr_=0.10, rm=1, pat="silver"),
    "gold":    dict(face="#F1C232", rim="#E0A91C", hub="#FFF1B0", fr=0.16, fm=1, rr_=0.12, rm=1, pat="gold"),
    "platinum": dict(face="#A9BEDD", rim="#7E93B8", hub="#E8F0FF", fr=0.13, fm=1, rr_=0.10, rm=1, pat="platinum", inlay="#5FE3FF"),
    "ruby":    dict(face="#D0122E", rim="#2B2E35", hub="#E7B84A", fr=0.06, fm=0, rr_=0.18, rm=1, pat="ruby"),
    "diamond": dict(face="#4FBDF2", rim="#2E3A52", hub="#E8F6FF", fr=0.04, fm=0, rr_=0.08, rm=1, pat="diamond"),
}


def make(look, L):
    face, rim, hub = hexc(L["face"]), hexc(L["rim"]), hexc(L["hub"])
    h = base_height()
    col = np.zeros((S, S, 3), np.float32)
    rough = np.zeros_like(rr)
    metal = np.zeros_like(rr)
    fmask = band(RING_OUT, RIM_IN, 0.004)
    rmask = smooth(RIM_IN - 0.004, RIM_IN + 0.004, rr)
    hmask = band(HOLE, RING_OUT, 0.004)
    pat = L["pat"]
    # ---- the face
    fcol = np.broadcast_to(face, (S, S, 3)).copy()
    sheen = 0.10 * np.cos(ang - 0.9) * (1 - rr)             # a soft painted highlight (reads on every device)
    if pat == "std" and L["fm"] == 0:
        peel = np.asarray(Image.fromarray((rng.random((S, S)) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))).astype(np.float32) / 255 - 0.5
        fcol *= (1 + 0.05 * peel + sheen)[..., None]
        h += peel * 0.05
        ring = band(0.775, 0.79, 0.003)               # a fine steel-coloured pinstripe near the rim
        fcol = fcol * (1 - 0.6 * ring[..., None]) + 235 * 0.6 * ring[..., None]
    elif pat in ("std", "bronze", "silver"):
        b = brushed(0.035 if pat != "silver" else 0.02)
        fcol *= (1 + b + sheen)[..., None]
        h += b * 0.15
        if pat == "bronze":
            ring = band(0.52, 0.535, 0.003) + band(0.70, 0.715, 0.003)   # two engraved rings
            h -= ring * 0.2
            fcol *= (1 - 0.35 * ring)[..., None]
        if pat == "silver":
            ring = band(0.56, 0.57, 0.002)
            h -= ring * 0.15
            fcol = fcol * (1 - 0.25 * ring)[..., None]
    elif pat in ("gold", "platinum"):
        g = guilloche(16 if pat == "gold" else 22, 10 if pat == "gold" else 14)
        fcol *= (0.90 + 0.16 * g + sheen)[..., None]
        h += (g - 0.5) * 0.12
        if pat == "platinum":
            inl = band(0.74, 0.765, 0.003)                       # glowing cyan inlay ring
            fcol = fcol * (1 - inl[..., None]) + hexc(L["inlay"]) * inl[..., None]
            h -= inl * 0.2
    else:  # crystal faces
        fh, fs, edge = facets(30 if pat == "diamond" else 24, 5 if pat == "diamond" else 3)
        lift = (0.55 + 0.85 * fs if pat == "diamond" else 0.75 + 0.45 * fs) + 0.25 * (1 - rr)   # each facet its own brightness; diamond = high contrast so it reads as a gem, not milk
        fcol *= lift[..., None]
        edgeLine = 1 - smooth(0.0, 0.012, edge)                  # thin light facet edges
        fcol = fcol * (1 - 0.55 * edgeLine[..., None]) + 255 * 0.55 * edgeLine[..., None]
        h += fh * 0.25 + edgeLine * 0.1
    col += fcol * fmask[..., None]
    rough += L["fr"] * fmask
    metal += L["fm"] * fmask
    # ---- the rim band
    rcol = np.broadcast_to(rim, (S, S, 3)).copy()
    if pat in ("gold", "platinum", "diamond", "ruby"):
        k = knurl(40)
        rcol *= (0.86 + 0.2 * k)[..., None]
        h += (k - 0.5) * 0.08 * rmask
    elif pat == "std":
        rcol *= (1 + brushed(0.03))[..., None]
    rcol *= (1 + 0.08 * np.cos(ang - 0.9))[..., None]
    col += rcol * rmask[..., None]
    rough += L["rr_"] * rmask
    metal += L["rm"] * rmask
    # ---- hub (collar + inner ring) with 6 bolt heads
    bo = bolts()
    hcol = np.broadcast_to(hub, (S, S, 3)).copy() * (1 + brushed(0.02) + 0.12 * np.cos(ang - 0.9))[..., None]
    hcol = hcol * (1 - 0.25 * bo[..., None])
    h += bo * 0.25 * hmask
    col += hcol * hmask[..., None]
    rough += 0.18 * hmask
    metal += 1.0 * hmask
    # hole
    hole = 1 - smooth(HOLE - 0.004, HOLE + 0.004, rr)
    col = col * (1 - hole[..., None]) + np.array([30, 32, 38], np.float32) * hole[..., None]
    rough = rough * (1 - hole) + 0.8 * hole
    # baked cavity shading so the relief reads even on low graphics
    col *= ao_from(h)[..., None]
    # ---- assemble 1024 x 512: face square + rim strip (the plate's edge: the rim colour, a bright chamfer each side)
    C = np.zeros((H, W, 3), np.float32)
    C[:, :S] = col
    v = np.linspace(0, 1, H, dtype=np.float32)[:, None]
    edgeT = 1 - smooth(0.0, 0.12, np.minimum(v, 1 - v))      # chamfers near both faces
    strip = np.broadcast_to(rim, (H, S, 3)).copy() * (0.92 + 0.12 * np.sin(v * math.pi))[..., None]
    strip = strip * (1 - 0.35 * edgeT[..., None]) + 255 * 0.35 * edgeT[..., None]
    if pat == "std":
        ec = hexc(L.get("edge", L["rim"]))
        strip = np.broadcast_to(ec, (H, S, 3)).copy() * (0.95 + 0.08 * np.sin(v * math.pi))[..., None]
        strip = strip * (1 - 0.5 * edgeT[..., None]) + hexc("#D5DAE1") * 0.5 * edgeT[..., None]
    C[:, S:] = strip
    Image.fromarray(np.clip(C, 0, 255).astype(np.uint8)).save(os.path.join(OUT, f"plate_{look}_color.png"))
    N = np.zeros((H, W, 3), np.uint8)
    N[:, :S] = normal_from(h)
    N[:, S:] = (128, 128, 255)
    Image.fromarray(N).save(os.path.join(OUT, f"plate_{look}_normal.png"))
    RO = np.zeros((H, W), np.float32); RO[:, :S] = rough; RO[:, S:] = L["rr_"]
    ME = np.zeros((H, W), np.float32); ME[:, :S] = metal; ME[:, S:] = L["rm"]
    Image.fromarray((np.clip(RO, 0, 1) * 255).astype(np.uint8)).save(os.path.join(OUT, f"plate_{look}_rough.png"))
    Image.fromarray((np.clip(ME, 0, 1) * 255).astype(np.uint8)).save(os.path.join(OUT, f"plate_{look}_metal.png"))


for look, L in LOOKS.items():
    if len(sys.argv) > 1 and look not in sys.argv[1:]: continue
    make(look, L)
    print("maps", look)

# ---------------- meshes (OBJ, axis X, 1 x 1 x 1; UV: face square u 0..0.5, rim strip u 0.5..1)
def write_obj(path, name, sides, prof):
    """prof: list of (r, x) from the edge of the +X face inward to the centre (r=0 last); mirrored for -X.
    The side wall joins the first point of each face."""
    v, vt, f = [], [], []

    def V(p):
        v.append(p); return len(v)

    def T(u, w):
        vt.append((u, w)); return len(vt)

    def tri(a, b, c, want):
        pa, pb, pc = (np.array(v[i[0] - 1]) for i in (a, b, c))
        n = np.cross(pb - pa, pc - pa)
        if np.dot(n, want) < 0:
            b, c = c, b
        f.append((a, b, c))

    for sgn in (1, -1):
        rings = []
        for (r, x) in prof:
            ring = []
            for i in range(sides):
                a = 2 * math.pi * i / sides
                y, z = r * math.cos(a), r * math.sin(a)
                ring.append((V((sgn * x, y, z)), T(0.25 + (R / W) * (2 * r) * math.cos(a), 0.5 + (R / H) * (2 * r) * math.sin(a) * 1.0)))
            rings.append(ring)
        for k in range(len(rings) - 1):
            A, B = rings[k], rings[k + 1]
            rk = prof[k][0]; rk1 = prof[k + 1][0]
            for i in range(sides):
                j = (i + 1) % sides
                am = 2 * math.pi * (i + 0.5) / sides
                # outward-facing guess: mostly +-X, tilted by the radial step
                want = np.array([sgn * 1.0, 0, 0]) + 0.0
                if abs(prof[k][1] - prof[k + 1][1]) > 1e-6 and abs(rk - rk1) < 1e-6:
                    want = np.array([0, math.cos(am), math.sin(am)]) * (1 if prof[k][1] < prof[k + 1][1] else -1)
                if rk1 < 1e-6:
                    tri(A[i], A[j], B[i], want)
                else:
                    tri(A[i], A[j], B[j], want)
                    tri(A[i], B[j], B[i], want)
        if sgn == 1:
            top = rings[0]
        else:
            bot = rings[0]
    # side wall between the two faces' outer rings
    r0 = prof[0][0]
    cols = []
    for i in range(sides + 1):
        a = 2 * math.pi * i / sides
        y, z = r0 * math.cos(a), r0 * math.sin(a)
        u = 0.5 + 0.5 * i / sides
        cols.append((V((prof[0][1], y, z)), V((-prof[0][1], y, z)), T(u, 0.0), T(u, 1.0)))
    for i in range(sides):
        a, b = cols[i], cols[i + 1]
        am = 2 * math.pi * (i + 0.5) / sides
        want = np.array([0, math.cos(am), math.sin(am)])
        tri((a[0], a[2]), (a[1], a[3]), (b[1], b[3]), want)
        tri((a[0], a[2]), (b[1], b[3]), (b[0], b[2]), want)
    with open(path, "w") as o:
        o.write(f"# GYM ARC plate v5 {name}: {sides} sides, {len(f)} triangles, axis X, 1 x 1 x 1\n")
        for p in v: o.write("v %.5f %.5f %.5f\n" % tuple(p))
        for t in vt: o.write("vt %.5f %.5f\n" % t)
        o.write(f"o {name}\n")
        for tr in f: o.write("f " + " ".join("%d/%d" % c for c in tr) + "\n")
    return len(f)


# inner: a plain disc (the side wall + flat faces)
n_in = write_obj(os.path.join(HERE, "plate_inner.obj"), "PlateDiscV5", 20, [(0.5, 0.5), (0.0, 0.5)])
# outer: chamfered edge (r 0.5 at x .32 -> r .485 at x .5), flat to the hub, hub collar standing out (x .5 -> .95), hole
n_out = write_obj(os.path.join(HERE, "plate_outer.obj"), "PlateOuterV5", 20,
                  [(0.5, 0.30), (0.48, 0.5), (0.10, 0.5), (0.10, 0.95), (0.0, 0.95)])
print("triangles inner", n_in, "outer", n_out)
