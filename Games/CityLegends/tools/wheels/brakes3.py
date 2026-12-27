"""Brakes for wheel kit v3 (27 Dec 2026): what sits behind the spokes. Same frame as the other rim pieces: radius 1 = the
rim's outer edge, x -0.48..0.48, +x = the outer face; every piece fills that box, so in Studio it takes the rim's CFrame
and Size (Y and Z times discSize / 0.74, see RimSwap3).
  python tools/wheels/brakes3.py            build, bake (waits for build/swarm/heavy.lock), look, 3D gate files
  python tools/wheels/brakes3.py files      the same files for the game, only three small looks: light, takes no lock
  python tools/wheels/brakes3.py cal1       only the sliding caliper anew (brakes3_cal1.glb), the pictures stay as uploaded
  python tools/wheels/brakes3.py quick      build and one quick look, no lock, nothing written for the game
  python tools/wheels/brakes3.py fit        every finished design against barrel, disc and calipers (no Blender needed)

R2_Disc3P plain vented (one-piece steel), R2_Disc3D drilled steel, R2_Disc3C carbon-ceramic: one picture set disc3_*
R2_Cal6A / B six pistons, R2_Cal4A / B four, R2_Cal1A / B sliding: one picture set cal3_* (A = towards +Y in Blender = +Z
in Studio, B its mirror image). cal3_col is see-through where the paint is: with AlphaMode Overlay the part's own Color is
the caliper's colour, shade, bolts, pads and rubber stay. Never a maker's name.
From photos: BMW M4 (sliding, blue), M5 CS and Lamborghini (ceramic with bolts round a dark bell), Gallardo (six pistons,
three-lobed inner edge)."""
import json
import math
import os
import re
import struct
import subprocess
import sys
import time

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "build", "wheels3", "brakes")
SYNC = os.path.join(ROOT, "imports", "sync", "wheels3")
RX = 0.48
DISC_R = 0.74
BARREL = [(0.452, 0.968), (0.43, 0.953), (0.37, 0.936), (0.27, 0.925), (0.235, 0.91), (0.2, 0.875), (0.17, 0.868), (-0.08, 0.868), (-0.15, 0.84), (-0.2, 0.772)]
SEG = 45  # segments of a disc; its picture goes round three times
# where each band lies in the disc picture (v from, v to)
RING = {"P": (0.012, 0.212), "D": (0.232, 0.432), "C": (0.452, 0.652)}
BELL = {"P": (0.672, 0.772), "D": (0.672, 0.772), "C": (0.792, 0.892)}
EDGE, SWATCH = (0.908, 0.958), (0.972, 0.998)
RI, RO = 0.392, 0.74  # the ring's inner and outer radius
# the calipers' picture: one long strip each, then a row of plain colours
STRIP = {"6": (0.01, 0.30), "4": (0.32, 0.61), "1": (0.63, 0.88)}
SW = ["steel", "black", "back", "friction", "iron", "rubber", "paint", "paintdark"]


def swatch(name):
    i = SW.index(name)
    return (i + 0.5) / len(SW), 0.945


# ---------------------------------------------------------------------- shapes (plain lists, so fit needs no Blender)
class Mesh:
    def __init__(self):
        self.v, self.f, self.uv = [], [], []

    def quad(self, pts, uvs):
        k = len(self.v)
        self.v += pts
        self.f.append(tuple(range(k, k + len(pts))))
        self.uv.append(uvs)


def polar(x, r, a):
    return (x, r * math.cos(a), r * math.sin(a))


def bolt(m, x0, x1, r, a, size, uv, sides=6):
    """a bolt head looking forward at (r, a)"""
    y, z = r * math.cos(a), r * math.sin(a)
    q = [(size * math.cos(i / sides * math.tau), size * math.sin(i / sides * math.tau)) for i in range(sides)]
    for i in range(sides):
        b, c = q[i], q[(i + 1) % sides]
        m.quad([(x0, y + b[0], z + b[1]), (x0, y + c[0], z + c[1]), (x1, y + c[0] * 0.9, z + c[1] * 0.9), (x1, y + b[0] * 0.9, z + b[1] * 0.9)], [uv] * 4)
    m.quad([(x1, y + b[0] * 0.9, z + b[1] * 0.9) for b in q], [uv] * sides)


def disc(kind):
    m = Mesh()
    a, b = BELL[kind]
    c, d = RING[kind]
    e, g = EDGE
    sw = SWATCH[0] + 0.012
    ring = lambda r: c + (d - c) * (r - RI) / (RO - RI)
    # (x, r, v where the band starts, v where it ends)
    prof = [
        ((0.1, 0.10), (0.1, 0.30), a, a + (b - a) * 0.45),
        ((0.1, 0.30), (0.086, 0.318), a + (b - a) * 0.45, a + (b - a) * 0.5),
        ((0.086, 0.318), (-0.012, 0.332), a + (b - a) * 0.5, a + (b - a) * 0.8),
        ((-0.012, 0.332), (-0.03, RI), a + (b - a) * 0.8, b),
        ((-0.03, RI), (-0.03, 0.728), ring(RI), ring(0.728)),
        ((-0.03, 0.728), (-0.037, RO), ring(0.728), ring(RO)),
        ((-0.037, RO), (-0.078, RO), ring(0.737), ring(0.734)),
        ((-0.078, RO), (-0.078, 0.712), e, e + (g - e) * 0.15),
        ((-0.078, 0.712), (-0.122, 0.712), e + (g - e) * 0.15, e + (g - e) * 0.85),
        ((-0.122, 0.712), (-0.122, RO), e + (g - e) * 0.85, g),
        ((-0.122, RO), (-0.164, RO), ring(0.734), ring(0.737)),
    ]
    per = SEG // 3
    for (x0, r0), (x1, r1), v0, v1 in prof:
        for i in range(SEG):
            t0, t1 = i / SEG * math.tau, (i + 1) / SEG * math.tau
            u0, u1 = (i % per) / per, (i % per + 1) / per
            m.quad([polar(x0, r0, t0), polar(x1, r1, t0), polar(x1, r1, t1), polar(x0, r0, t1)], [(u0, v0), (u0, v1), (u1, v1), (u1, v0)])
    if kind != "P":
        for i in range(10):
            bolt(m, -0.022, 0.004, 0.36, (i + 0.5) / 10 * math.tau, 0.0155, (0.25, sw))
    return m


def smooth(a, b, x):
    t = min(1.0, max(0.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


KINDS = {  # half its length in degrees, how far up its middle sits, piston lobes, half of the raised field, bridge blocks, rings (all along the caliper, 0 = its middle, 1 = its end)
    "6": dict(half=38, up=8, lobes=(-0.58, 0.0, 0.58), wide=0.27, flat=0.50, bridge=((-0.97, -0.74), (-0.11, 0.11), (0.74, 0.97)), cols=(0, 0.13, 0.22, 0.29, 0.36, 0.44, 0.50, 0.58, 0.66, 0.74, 0.84, 0.92, 1)),
    "4": dict(half=28, up=8, lobes=(-0.38, 0.38), wide=0.35, flat=0.46, bridge=((-0.96, -0.70), (-0.11, 0.11), (0.70, 0.96)), cols=(0, 0.06, 0.18, 0.38, 0.46, 0.54, 0.62, 0.70, 0.84, 0.92, 1)),
}


def arc(m, sec, a0, a1, n, uv, ends=True):
    """a block along the wheel: the closed outline sec [(x, r)] from angle a0 to a1"""
    k = len(sec)
    for j in range(n):
        p, q = a0 + (a1 - a0) * j / n, a0 + (a1 - a0) * (j + 1) / n
        for i in range(k):
            s, t = sec[i], sec[(i + 1) % k]
            m.quad([polar(*s, p), polar(*t, p), polar(*t, q), polar(*s, q)], [uv] * 4)
    if ends:
        m.quad([polar(*s, a0) for s in sec][::-1], [uv] * k)
        m.quad([polar(*s, a1) for s in sec], [uv] * k)


def front_strip(m, kind, columns, section, up, half):
    """the painted outer half: section(e) -> [(x, r)] closed, the picture runs along it"""
    v0, v1 = STRIP[kind]
    rings = [section(e) for e in columns]
    mid = section(0.35)
    ln = [0.0]
    for a, b in zip(mid, mid[1:] + mid[:1]):
        ln.append(ln[-1] + math.hypot((a[0] - b[0]) * 0.85, a[1] - b[1]))
    vs = [v0 + (v1 - v0) * q / ln[-1] for q in ln]
    # (28 Dec 2026: the sliding caliper lost its spring wire: no photo we have shows one across the gap; the picture that is already
    # uploaded has the wire's shadow at 0.15 to 0.21 of the strip: the edge ends below it, the front starts above it)
    first, last = ({2: v0 + (v1 - v0) * 0.225}, {1: v0 + (v1 - v0) * 0.13}) if kind == "1" else ({}, {})
    ang = [math.radians(up + half * e) for e in columns]
    us = [0.02 + 0.96 * (e + 1) / 2 for e in columns]
    k = len(mid)
    for j in range(len(columns) - 1):
        for i in range(k):
            h = (i + 1) % k
            m.quad([polar(*rings[j][i], ang[j]), polar(*rings[j][h], ang[j]), polar(*rings[j + 1][h], ang[j + 1]), polar(*rings[j + 1][i], ang[j + 1])], [(us[j], first.get(i, vs[i])), (us[j], last.get(i, vs[i + 1])), (us[j + 1], last.get(i, vs[i + 1])), (us[j + 1], first.get(i, vs[i]))])
    m.quad([polar(*p, ang[0]) for p in rings[0]][::-1], [swatch("paintdark")] * k)
    m.quad([polar(*p, ang[-1]) for p in rings[-1]], [swatch("paintdark")] * k)


def fixed_section(c):
    def sec(e):
        lobe = max(math.sqrt(max(0.0, 1 - ((e - q) / c["wide"]) ** 2)) for q in c["lobes"])
        end = smooth(0.84, 1.0, abs(e))
        ri = 0.568 - 0.046 * lobe + 0.040 * end
        ro = 0.788 - 0.017 * smooth(0.52, 0.66, abs(e)) - 0.03 * end
        flat = 1 - smooth(c["flat"], c["flat"] + 0.08, abs(e))  # the plain raised field in the middle
        x = 0.086 - 0.03 * end
        at = lambda f: ri + (ro - ri) * f
        return [(-0.018, at(0)), (x - 0.03, at(0)), (x, at(0.08)), (x + 0.010 * lobe, at(0.31)), (x + 0.034 * flat + 0.004, at(0.38)), (x + 0.034 * flat + 0.004, at(0.74)), (x, at(0.82)), (x - 0.008, at(0.95)), (x - 0.036, at(1)), (-0.018, at(1))]

    return sec


def fixed_caliper(kind):
    c = KINDS[kind]
    m = Mesh()
    up, half = c["up"], c["half"]
    ang = lambda e: math.radians(up + half * e)
    sec = fixed_section(c)
    cols = c["cols"]
    front_strip(m, kind, [-q for q in cols[:0:-1]] + list(cols), sec, up, half)
    # the inner half behind the disc, the blocks that bridge it, the pad between them
    arc(m, [(-0.172, 0.60), (-0.203, 0.60), (-0.203, 0.752), (-0.172, 0.772)], ang(-0.95), ang(0.95), 6, swatch("paintdark"))
    for a, b in c["bridge"]:
        arc(m, [(-0.02, 0.752), (-0.172, 0.752), (-0.172, 0.772), (-0.02, 0.776)], ang(a), ang(b), 2, swatch("paint"), ends=True)
    pad = 0.80 if kind == "6" else 0.74
    arc(m, [(-0.004, 0.494), (-0.014, 0.494), (-0.014, 0.745), (-0.004, 0.745)], ang(-pad), ang(pad), 6, swatch("back"))
    arc(m, [(-0.014, 0.505), (-0.027, 0.505), (-0.027, 0.725), (-0.014, 0.725)], ang(-pad + 0.04), ang(pad - 0.04), 4, swatch("friction"))
    # bolts that hold the halves together, pad pins through the windows, the bleed screw at the upper end
    x = 0.06
    for e, r in ((-0.86, 0.728), (0.86, 0.728), (-0.83, 0.625), (0.83, 0.625)):
        bolt(m, x, x + 0.036, r, ang(e), 0.0185, swatch("steel"))
    for e in (-0.42, 0.42):
        y, a = 0.006, ang(e)
        arc(m, [(-0.018, 0.757), (-0.172, 0.757), (-0.172, 0.769), (-0.018, 0.769)], a - y, a + y, 1, swatch("steel"), ends=False)
    arc(m, [(0.02, 0.70), (0.036, 0.70), (0.036, 0.714), (0.02, 0.714)], ang(0.985), ang(0.985) + 0.045, 1, swatch("steel"))
    arc(m, [(0.016, 0.697), (0.04, 0.697), (0.04, 0.717), (0.016, 0.717)], ang(0.985) + 0.045, ang(0.985) + 0.075, 1, swatch("rubber"))
    return m


def sliding_caliper():
    m = Mesh()
    up, half = 6, 15.5
    ang = lambda e: math.radians(up + half * e)

    def sec(e):
        notch = 1 - smooth(0.20, 0.34, abs(e))  # two fingers press on the pad, the pad's back shows between them
        end = smooth(0.80, 1.0, abs(e))
        ri = 0.552 + 0.095 * notch + 0.05 * end
        ro = 0.792 - 0.02 * end
        x = 0.088 - 0.025 * end
        at = lambda f: ri + (ro - ri) * f
        return [(0.0, at(0)), (x - 0.028, at(0)), (x, at(0.12)), (x + 0.006, at(0.5)), (x - 0.004, at(0.80)), (x - 0.045, at(1)), (0.0, at(1))]

    front_strip(m, "1", [-1, -0.9, -0.8, -0.58, -0.36, -0.27, -0.18, 0, 0.18, 0.27, 0.36, 0.58, 0.8, 0.9, 1], sec, up, half)
    arc(m, [(0.002, 0.752), (-0.172, 0.752), (-0.172, 0.784), (0.002, 0.79)], ang(-0.94), ang(0.94), 5, swatch("paint"))
    arc(m, [(-0.172, 0.58), (-0.204, 0.58), (-0.204, 0.752), (-0.172, 0.784)], ang(-0.9), ang(0.9), 4, swatch("paintdark"))
    # the black carrier: two arms with the sliding pins, a rail under the fingers
    for s in (-1, 1):
        a, b = sorted((ang(s * 1.04), ang(s * 1.55)))
        arc(m, [(-0.02, 0.565), (0.03, 0.575), (0.036, 0.73), (0.02, 0.765), (-0.172, 0.765), (-0.172, 0.752), (-0.02, 0.752)], a, b, 2, swatch("iron"))
        bolt(m, 0.03, 0.062, 0.692, ang(s * 1.28), 0.019, swatch("rubber"))
        bolt(m, 0.062, 0.078, 0.692, ang(s * 1.28), 0.0125, swatch("steel"))
    arc(m, [(-0.004, 0.532), (0.02, 0.532), (0.02, 0.566), (-0.004, 0.566)], ang(-1.5), ang(1.5), 6, swatch("iron"))
    arc(m, [(-0.006, 0.545), (-0.015, 0.545), (-0.015, 0.745), (-0.006, 0.745)], ang(-1.0), ang(1.0), 4, swatch("back"))
    arc(m, [(-0.015, 0.52), (-0.027, 0.52), (-0.027, 0.725), (-0.015, 0.725)], ang(-0.98), ang(0.98), 4, swatch("friction"))
    return m


def mirrored(m):
    q = Mesh()
    q.v = [(x, -y, z) for x, y, z in m.v]
    q.f = [f[::-1] for f in m.f]
    q.uv = [u[::-1] for u in m.uv]
    return q


def pieces():
    out = {"R2_Disc3" + k: disc(k) for k in "PDC"}
    for k in "64":
        out["R2_Cal%sA" % k] = fixed_caliper(k)
    out["R2_Cal1A"] = sliding_caliper()
    for k in "641":
        out["R2_Cal%sB" % k] = mirrored(out["R2_Cal%sA" % k])
    return out


# ---------------------------------------------------------------------- does it fit behind the finished faces?
def read_glb(p):
    b = open(p, "rb").read()
    n = struct.unpack("<I", b[12:16])[0]
    j, bin_ = json.loads(b[20 : 20 + n]), b[28 + n :]

    def acc(i):
        a = j["accessors"][i]
        v = j["bufferViews"][a["bufferView"]]
        t = {5126: "f4", 5125: "u4", 5123: "u2", 5121: "u1"}[a["componentType"]]
        c = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
        return np.frombuffer(bin_, t, a["count"] * c, v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, c)

    out = {}
    for nd in j["nodes"]:
        if "mesh" in nd:
            out[nd["name"]] = np.vstack([acc(q["attributes"]["POSITION"]).astype(float)[acc(q["indices"]).reshape(-1).astype(int)].reshape(-1, 3, 3) for q in j["meshes"][nd["mesh"]]["primitives"]])
    return out


def by_radius(tri, bins, pick):
    """the smallest (or biggest) x of the triangles in every radius bin, sampled inside them"""
    rng = np.random.default_rng(1)
    tri = tri[np.hypot(tri[:, :, 1], tri[:, :, 2]).max(1) < 1.03]  # (without the slivers in the box's corners)
    w = np.vstack([np.eye(3), rng.dirichlet((0.7, 0.7, 0.7), 24)])
    s = np.einsum("kj,tjc->tkc", w, tri).reshape(-1, 3)
    i = np.digitize(np.hypot(s[:, 1], s[:, 2]), bins) - 1
    return [pick(s[i == k, 0]) if (i == k).any() else None for k in range(len(bins) - 1)]


def triangles(m, scale):
    t = []
    for f in m.f:
        for i in range(1, len(f) - 1):
            t.append([m.v[f[0]], m.v[f[i]], m.v[f[i + 1]]])
    return np.array(t) * np.array([1, scale, scale])


def fit():
    """the wheel turns, the caliper stands still: at every radius the caliper's front must stay behind the deepest metal"""
    rows = open(os.path.join(HERE, "rims3.luau"), encoding="utf8").read()
    P = pieces()
    bins = np.linspace(0.2, 0.96, 39)
    bad = 0
    for f in sorted(os.listdir(SYNC)):
        if not f.endswith(".json"):
            continue
        d = json.load(open(os.path.join(SYNC, f), encoding="utf8"))
        if "face" not in d:
            continue
        g = read_glb(os.path.join(SYNC, d["name"] + ".glb"))
        for car in d["cars"]:
            m = re.search(r"\t%s = \{(.*)\}," % car, rows)
            row = m.group(1) if m else ""
            size = re.search(r"discSize = \{ ([\d.]+), ([\d.]+) \}", row)
            cal = re.search(r'cal = \{ "(\d)", "(\d)" \}', row)
            put = re.search(r"brakeIn = \{ (-?[\d.]+), (-?[\d.]+) \}", row)
            wide = d["tyre_rear"][0] > d["tyre_front"][0] * 1.05
            for i, axle in enumerate(("front", "rear")):
                suf = "D" if i and wide else ""
                metal = np.vstack([g["R2_%s_%s%s" % (d["name"], k, suf)] for k in ("Face", "Nuts")])
                back = by_radius(metal, bins, np.min)
                scale = (float(size.group(i + 1)) if size else 0.7) / DISC_R
                shift = float(put.group(i + 1)) * 2 * RX if put else 0
                out = []
                for what, tri in (("caliper " + (cal.group(i + 1) if cal else "6"), triangles(P["R2_Cal%sA" % (cal.group(i + 1) if cal else "6")], scale)), ("disc", triangles(P["R2_Disc3C"], scale))):
                    front = by_radius(tri, bins, np.max)
                    gaps = [(b - (q - shift), r) for b, q, r in zip(back, front, bins) if b is not None and q is not None and (what != "disc" or r > 0.36)]
                    gap, r = min(gaps)
                    out.append("%s %+.3f at %.2f%s" % (what, gap, r, "" if gap > 0 else "  TOUCHES: brakeIn %.3f" % ((0.008 - gap) / (2 * RX) + shift / (2 * RX))))
                    bad += gap <= 0
                print("%-14s %-22s %-5s %s" % (d["name"] + suf, car, axle, " | ".join(out)))
    print("everything clears" if not bad else "%d places touch" % bad)


# ---------------------------------------------------------------------- pictures
def noise(h, w, sy, sx, seed):
    """soft noise that goes on over every edge, 0 in the middle, spread 1"""
    a = np.random.default_rng(seed).standard_normal((h, w))
    fy, fx = np.fft.fftfreq(h)[:, None], np.fft.fftfreq(w)[None, :]
    a = np.real(np.fft.ifft2(np.fft.fft2(a) * np.exp(-2 * math.pi**2 * ((fy * sy) ** 2 + (fx * sx) ** 2))))
    return (a - a.mean()) / a.std()


def flakes(n):
    """chopped fibres: each spot shows the bundle that happens to lie on top there, in its own direction and grey"""
    a = [noise(n, n, 1.1, 1.1, 60 + i) for i in range(1)][0]
    top = np.stack([noise(n, n, 7, 7, 70 + i) for i in range(6)])
    pick = top.argmax(0)
    out = np.zeros((n, n))
    for i in range(6):
        t = math.pi * i / 6
        # a stripe pattern along the bundle (whole numbers of waves, so the picture goes on over its edge)
        kx, ky = round(95 * math.cos(t)), round(95 * math.sin(t))
        y, x = np.mgrid[0:n, 0:n] / n
        g = np.sin(math.tau * (kx * x + ky * y) + 1.3 * noise(n, n, 5, 5, 80 + i))
        out += (pick == i) * (0.55 * g + (-1.1, 0.7, -0.4, 1.2, 0.1, -0.6)[i])
    out = out + 0.45 * a
    return (out - out.mean()) / out.std()


def disc_pictures(n=1024):
    """col, nrm, rgh, mtl, glow; row 0 = the bottom (v = 0), one turn = three times the picture"""
    col = np.full((n, n, 3), 60.0)
    rgh, mtl, glow, hgt = np.full((n, n), 0.5), np.full((n, n), 0.6), np.zeros((n, n)), np.zeros((n, n))
    row = lambda v: int(round(v * n))
    U = (np.arange(n) + 0.5) / n
    for kind, (v0, v1) in RING.items():
        a, b = row(v0) - 8, row(v1) + 8
        h = b - a
        r = RI + (RO - RI) * ((np.arange(a, b) + 0.5) / n - v0) / (v1 - v0)
        R = np.repeat(r[:, None], n, 1)
        lines = noise(n, 1, 0.8, 0, 3 + ord(kind))[a:b] * 0.6 + noise(n, 1, 5, 0, 5 + ord(kind))[a:b] * 0.5
        cloud = noise(n, n, 14, 60, 7 + ord(kind))[a:b]
        if kind == "C":  # carbon-ceramic: dark grey, short fibres in all directions, hardly a mirror
            flake = flakes(n)[a:b]
            base = 82 + 9 * flake + 3 * cloud + 1.5 * lines
            c = np.stack([base, base * 1.0, base * 1.02], 2)
            ro, me = 0.42 + 0.05 * flake, np.full((h, n), 0.25)
        else:
            base = 150 + 7 * lines + 5 * cloud
            c = np.stack([base, base * 0.985, base * 0.965], 2)
            ro, me = 0.33 + 0.035 * lines + 0.02 * cloud, np.full((h, n), 0.85)
        # the pads never reach the ring's two edges: a dull band
        edge = np.clip((RI + 0.026 - R) / 0.004, 0, 1) + np.clip((R - (RO - 0.013)) / 0.003, 0, 1)
        c = c * (1 - 0.42 * edge[:, :, None])
        ro, me = ro + 0.25 * edge, me * (1 - 0.35 * edge)
        gl = np.clip((R - 0.42) / 0.07, 0, 1) * np.clip((0.735 - R) / 0.05, 0, 1)
        he = lines * 0.05
        holes = []
        if kind == "D":
            for k in range(8):
                for j, q in enumerate((0.45, 0.545, 0.64) if k % 2 else (0.495, 0.595, 0.69)):
                    holes.append(((k + 0.5) / 8 + 0.020 * (q - 0.55) / 0.1, q, 0.0125))
        elif kind == "C":
            for k in range(7):
                for j, q in enumerate((0.445, 0.52, 0.595, 0.67) if k % 2 else (0.48, 0.557, 0.634, 0.705)):
                    holes.append(((k + 0.5) / 7 + 0.030 * (q - 0.55) / 0.1, q, 0.0165))
        for u, q, size in holes:
            du = (U[None, :] - u + 0.5) % 1.0 - 0.5
            d = np.hypot(du * math.tau / 3 * q, R - q) / size
            inn, rim = np.clip((1.0 - d) / 0.12, 0, 1), np.clip((1.32 - d) / 0.12, 0, 1)
            c = c * (1 - 0.18 * (rim - inn))[:, :, None] * (1 - inn[:, :, None]) + 13 * inn[:, :, None]
            ro, me, gl = ro * (1 - inn) + 0.95 * inn, me * (1 - inn), gl * (1 - 0.9 * inn)
            he = he - 1.6 * np.clip((1.32 - d) / 0.4, 0, 1)
        # shade under the bell's edge
        c = c * (1 - 0.35 * np.clip((RI + 0.045 - R) / 0.045, 0, 1))[:, :, None]
        col[a:b], rgh[a:b], mtl[a:b], glow[a:b], hgt[a:b] = c, ro, me, gl, he
    for kind, base, metal, ro in (("D", 74, 0.55, 0.5), ("C", 46, 0.35, 0.42)):
        v0, v1 = BELL[kind]
        a, b = row(v0) - 8, row(v1) + 8
        t = np.clip(((np.arange(a, b) + 0.5) / n - v0) / (v1 - v0), 0, 1)[:, None]
        shade = np.interp(t, [0, 0.44, 0.47, 0.52, 0.62, 0.8, 0.84, 1.0], [0.8, 1.0, 1.35, 1.25, 0.95, 0.6, 0.85, 0.7])
        g = base * shade + noise(n, n, 1.2, 1.2, 21)[a:b] * 3 + noise(n, n, 1, 40, 22)[a:b] * 2
        # soft pockets round the bell between the bolts (ten round the wheel would not repeat in a third: the picture has none)
        col[a:b] = np.stack([g, g, g * 1.03], 2)
        rgh[a:b], mtl[a:b] = ro + noise(n, n, 2, 2, 23)[a:b] * 0.03, metal
    a, b = row(EDGE[0]) - 6, row(EDGE[1]) + 6
    # the vents: 24 dark openings in a third of the turn
    vane = np.clip((np.abs((U * 24) % 1 - 0.5) - 0.32) / 0.05, 0, 1)[None, :]
    t = np.clip(((np.arange(a, b) + 0.5) / n - EDGE[0]) / (EDGE[1] - EDGE[0]), 0, 1)[:, None]
    lip = np.clip((np.abs(t - 0.5) - 0.33) / 0.03, 0, 1)
    g = 12 + 62 * np.maximum(vane, lip) + noise(n, n, 2, 2, 31)[a:b] * 2
    col[a:b] = np.stack([g * 1.03, g, g * 0.97], 2)
    rgh[a:b], mtl[a:b] = 0.7, 0.3
    a = row(SWATCH[0]) - 4
    col[a:], rgh[a:], mtl[a:], hgt[a:] = 172, 0.32, 0.9, 0
    gy = (np.roll(hgt, -1, 0) - np.roll(hgt, 1, 0)) * 0.9
    gx = (np.roll(hgt, -1, 1) - np.roll(hgt, 1, 1)) * 0.9
    k = np.sqrt(gx**2 + gy**2 + 1)
    nrm = np.stack([-gx / k, -gy / k, 1 / k], 2) * 0.5 + 0.5
    return dict(col=np.clip(col / 255, 0, 1), nrm=nrm, rgh=np.clip(rgh, 0.05, 1), mtl=np.clip(mtl, 0, 1), glow=np.clip(glow, 0, 1))


COLOURS = {  # colour, how much of the part's own colour it covers, metal, roughness
    "steel": ((168, 168, 170), 1, 0.9, 0.35),
    "black": ((24, 24, 26), 1, 0.3, 0.5),
    "back": ((52, 50, 48), 1, 0.5, 0.6),
    "friction": ((74, 68, 62), 1, 0.0, 0.95),
    "iron": ((40, 38, 37), 1, 0.3, 0.7),
    "rubber": ((20, 20, 21), 1, 0.0, 0.8),
    "paint": ((0, 0, 0), 0.22, 0.05, 0.38),
    "paintdark": ((0, 0, 0), 0.50, 0.05, 0.45),
}


def caliper_pictures(ao, n=1024):
    """ao: the baked shade (n, n). col = RGBA"""
    col, mtl, rgh = np.zeros((n, n, 4)), np.full((n, n), 0.05), np.full((n, n), 0.34)
    dark = 1 - np.clip(0.10 + 0.93 * np.clip(ao, 0, 1) ** 2.0, 0, 1)
    top = int(0.895 * n)
    col[:top, :, 3] = dark[:top]
    rgh[:top] += noise(n, n, 1.5, 1.5, 41)[:top] * 0.025 + noise(n, n, 9, 9, 42)[:top] * 0.02
    for i, name in enumerate(SW):
        a, b = int(i / len(SW) * n), int((i + 1) / len(SW) * n)
        c, cover, me, ro = COLOURS[name]
        col[top:, a:b, :3] = np.array(c) / 255
        col[top:, a:b, 3], mtl[top:, a:b], rgh[top:, a:b] = cover, me, ro
    return dict(col=np.clip(col, 0, 1), mtl=mtl, rgh=np.clip(rgh, 0.05, 1))


# ---------------------------------------------------------------------- Blender
def inside():
    import bpy
    from mathutils import Matrix, Vector

    quick, one = "quick" in sys.argv, "cal1" in sys.argv
    light = one or "files" in sys.argv
    T0 = time.time()
    say = lambda *a: print("[%5.1fs]" % (time.time() - T0), *a, flush=True)
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    sc = bpy.context.scene
    os.makedirs(OUT, exist_ok=True)

    def obj(name, m, split=34):
        me = bpy.data.meshes.new(name)
        me.from_pydata(m.v, [], m.f)
        lay = me.uv_layers.new(name="UVMap")
        lay.data.foreach_set("uv", [c for q in m.uv for p in q for c in p])
        me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
        o = bpy.data.objects.new(name, me)
        sc.collection.objects.link(o)
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.remove_doubles(threshold=1e-6)
        if "Cal" in name:
            bpy.ops.mesh.normals_make_consistent(inside=False)
        bpy.ops.mesh.quads_convert_to_tris()
        bpy.ops.object.mode_set(mode="OBJECT")
        o.select_set(False)
        me.use_auto_smooth = True
        me.auto_smooth_angle = math.radians(split)
        return o

    objs = {k: obj(k, m) for k, m in pieces().items()}
    count = {k: len(o.data.polygons) for k, o in objs.items()}
    say(count)
    for k, c in count.items():
        assert c + 5 <= (1200 if "Disc" in k else 900), "%s has %d triangles" % (k, c)
    # the discs' faces must look outwards (a lathe can be inside out)
    for k in "PDC":
        o = objs["R2_Disc3" + k]
        f = max(o.data.polygons, key=lambda p: p.area)
        assert f.normal.x > 0.9, "disc inside out"

    sc.render.engine = "CYCLES"
    try:
        pr = bpy.context.preferences.addons["cycles"].preferences
        pr.compute_device_type = "OPTIX"
        pr.get_devices()
        for d in pr.devices:
            d.use = d.type == "OPTIX"
        sc.cycles.device = "GPU"
    except Exception as e:  # noqa: BLE001
        say("no graphics card for Cycles:", e)

    def png(name, a, folder=OUT):
        h, w = a.shape[:2]
        px = np.ones((h, w, 4), np.float32)
        if a.ndim == 2:
            px[:, :, :3] = a[:, :, None]
        else:
            px[:, :, : a.shape[2]] = a
        img = bpy.data.images.new(name, w, h, alpha=a.ndim == 3 and a.shape[2] == 4)
        img.alpha_mode = "CHANNEL_PACKED"
        img.pixels.foreach_set(px.ravel())
        img.filepath_raw = os.path.join(folder, name + ".png")
        img.file_format = "PNG"
        img.save()
        return img

    half = lambda a: (a[::2, ::2] + a[1::2, ::2] + a[::2, 1::2] + a[1::2, 1::2]) / 4
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True

    # ---- shade of the calipers: baked with a disc in place
    size = 512
    ao = np.zeros((size, size), np.float32)
    for k in "" if one else "641":
        t = objs["R2_Cal%sA" % k]
        for o in objs.values():
            o.hide_render = o is not t and o.name != "R2_Disc3P"
        img = bpy.data.images.new("bake", size, size, float_buffer=True)
        m = bpy.data.materials.new("bake")
        m.use_nodes = True
        nd = m.node_tree.nodes.new("ShaderNodeTexImage")
        nd.image = img
        m.node_tree.nodes.active = nd
        t.data.materials.clear()
        t.data.materials.append(m)
        bpy.ops.object.select_all(action="DESELECT")
        t.select_set(True)
        bpy.context.view_layer.objects.active = t
        w.light_settings.distance = 0.10
        sc.cycles.samples = 16 if quick else 64 if light else 128
        sc.render.bake.margin = 6
        bpy.ops.object.bake(type="AO")
        a = np.empty(size * size * 4, np.float32)
        img.pixels.foreach_get(a)
        a = a.reshape(size, size, 4)[:, :, 0]
        v0, v1 = int((STRIP[k][0] - 0.009) * size), int((STRIP[k][1] + 0.009) * size)
        ao[v0:v1] = a[v0:v1]
        t.data.materials.clear()
    if one:
        names = ["disc3_" + q for q in ("col", "nrm", "rgh", "mtl", "glow")] + ["cal3_" + q for q in ("col", "rgh", "mtl")]
        img = {q: bpy.data.images.load(os.path.join(SYNC, q + ".png")) for q in names}
        img["cal3_col"].alpha_mode = "CHANNEL_PACKED"
    else:
        ao = np.repeat(np.repeat(ao, 2, 0), 2, 1)
        for _ in range(3):
            ao = (ao + np.roll(ao, 1, 0) + np.roll(ao, -1, 0) + np.roll(ao, 1, 1) + np.roll(ao, -1, 1)) / 5
        say("shade baked, %.2f to %.2f" % (np.percentile(ao[: int(0.88 * 1024)], 5), ao.max()))
        D, C = disc_pictures(), caliper_pictures(ao)
        img = {
            "disc3_col": png("disc3_col", D["col"]),
            "disc3_nrm": png("disc3_nrm", D["nrm"]),
            "disc3_rgh": png("disc3_rgh", half(D["rgh"])),
            "disc3_mtl": png("disc3_mtl", half(D["mtl"])),
            "disc3_glow": png("disc3_glow", half(half(D["glow"]))),
            "cal3_col": png("cal3_col", C["col"]),
            "cal3_rgh": png("cal3_rgh", half(C["rgh"])),
            "cal3_mtl": png("cal3_mtl", half(C["mtl"])),
        }
        say("pictures written")

    # ---- materials to look at it
    def material(name, col, nrm=None, rgh=None, mtl=None, tint=None, flat=None):
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        nt = m.node_tree
        b = next(q for q in nt.nodes if q.type == "BSDF_PRINCIPLED")
        lin = lambda c: tuple(((q / 255 + 0.055) / 1.055) ** 2.4 for q in c) + (1,)

        def tex(i, data):
            t = nt.nodes.new("ShaderNodeTexImage")
            t.image = i
            if data:
                i.colorspace_settings.name = "Non-Color"
            return t

        if flat:
            b.inputs["Base Color"].default_value = lin(flat[0])
            b.inputs["Metallic"].default_value, b.inputs["Roughness"].default_value = flat[1:]
            return m
        t = tex(col, False)
        if tint:
            mix = nt.nodes.new("ShaderNodeMixRGB")
            mix.inputs[1].default_value = lin(tint)
            nt.links.new(t.outputs[1], mix.inputs[0])
            nt.links.new(t.outputs[0], mix.inputs[2])
            nt.links.new(mix.outputs[0], b.inputs["Base Color"])
        else:
            nt.links.new(t.outputs[0], b.inputs["Base Color"])
        nt.links.new(tex(rgh, True).outputs[0], b.inputs["Roughness"])
        nt.links.new(tex(mtl, True).outputs[0], b.inputs["Metallic"])
        if nrm:
            q = nt.nodes.new("ShaderNodeNormalMap")
            nt.links.new(tex(nrm, True).outputs[0], q.inputs[1])
            nt.links.new(q.outputs[0], b.inputs["Normal"])
        return m

    md = material("disc3", img["disc3_col"], img["disc3_nrm"], img["disc3_rgh"], img["disc3_mtl"])
    mc = {c: material("cal3_%d" % i, img["cal3_col"], None, img["cal3_rgh"], img["cal3_mtl"], tint=c) for i, c in enumerate(((190, 25, 30), (26, 46, 130), (120, 120, 123), (235, 180, 10)))}
    for k, o in objs.items():
        o.data.materials.clear()
        o.data.materials.append(md if "Disc" in k else list(mc.values())[0])

    # ---- the light of the v3 wheel pictures: overcast sky over darker ground
    nt = w.node_tree
    bg = next(q for q in nt.nodes if q.type == "BACKGROUND")
    tc, sep, ramp, mp = (nt.nodes.new("ShaderNode" + q) for q in ("TexCoord", "SeparateXYZ", "ValToRGB", "MapRange"))
    mp.inputs[1].default_value, mp.inputs[2].default_value = -1, 1
    nt.links.new(tc.outputs["Generated"], sep.inputs[0])
    nt.links.new(sep.outputs[2], mp.inputs[0])
    nt.links.new(mp.outputs[0], ramp.inputs[0])
    nt.links.new(ramp.outputs[0], bg.inputs[0])
    e = ramp.color_ramp.elements
    e[0].position, e[0].color = 0.40, (0.16, 0.15, 0.14, 1)
    e[1].position, e[1].color = 0.58, (0.62, 0.66, 0.72, 1)
    e.new(0.5).color = (0.3, 0.3, 0.3, 1)
    e.new(1.0).color = (1.0, 1.02, 1.05, 1)
    sun = bpy.data.lights.new("s", "SUN")
    sun.energy, sun.angle = 1.6, 0.5
    so = bpy.data.objects.new("s", sun)
    sc.collection.objects.link(so)
    so.rotation_euler = (math.radians(40), math.radians(38), 0)
    cam = bpy.data.cameras.new("c")
    CAM = bpy.data.objects.new("c", cam)
    sc.collection.objects.link(CAM)
    sc.camera = CAM
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.exposure = 0.1
    sc.render.image_settings.file_format = "JPEG"
    sc.render.image_settings.quality = 93
    sc.cycles.use_denoising = True

    def shoot(name, px, loc, view, show, look=(0, 0, 0)):
        for o in bpy.data.objects:
            o.hide_render = o not in show and o is not so and o is not CAM
        sc.cycles.samples = 24 if quick or light else 64
        sc.render.resolution_x = sc.render.resolution_y = px
        d, at = Vector(loc), Vector(look)
        z = d.normalized()
        x = Vector((0, 0, 1)).cross(z).normalized()
        CAM.matrix_world = Matrix.Translation(d + at) @ Matrix((x, z.cross(x), z)).transposed().to_4x4()
        cam.lens = 36 * d.length / (2 * view)
        sc.render.filepath = os.path.join(OUT, name + ".jpg")
        bpy.ops.render.render(write_still=True)

    def plain(name, prof, seg, flat, sx=1):
        m = Mesh()
        for (x0, r0), (x1, r1) in zip(prof, prof[1:]):
            for i in range(seg):
                a, b = i / seg * math.tau, (i + 1) / seg * math.tau
                m.quad([polar(x0, r0, a), polar(x1, r1, a), polar(x1, r1, b), polar(x0, r0, b)], [(0, 0)] * 4)
        o = obj(name, m, 40)
        o.data.materials.append(material(name, None, flat=flat))
        return o

    barrel = plain("barrel", BARREL, 72, ((70, 71, 75), 0.4, 0.5))
    shield = plain("shield", [(-0.19, 0.785), (-0.225, 0.62), (-0.235, 0.33), (-0.235, 0.001)], 48, ((18, 18, 20), 0.1, 0.7))
    stage = [barrel, shield]
    sx = 0.84  # (a 255 tyre on a 19 inch rim)
    for o in bpy.data.objects:
        if o.type == "MESH":
            o.scale = (sx, 1, 1)

    def paint(o, i):
        o.data.materials.clear()
        o.data.materials.append(list(mc.values())[i])
        return o

    sets = [("6C", "R2_Disc3C", "R2_Cal6A", 3), ("4D", "R2_Disc3D", "R2_Cal4A", 0), ("1P", "R2_Disc3P", "R2_Cal1A", 1)]
    for tag, d, c, i in sets[2:] if one else [] if light else sets:
        show = stage + [objs[d], paint(objs[c], i)]
        shoot("look_%s_front" % tag, 560 if quick or one else 900, (40, 0, 0), 1.02, show)
        shoot("look_%s_near" % tag, 560 if quick or one else 900, (7, -5, 1.6), 0.42, show, look=(0, 0.62, 0.08))
    if quick:
        say("quick look done")
        return
    a, b_ = objs["R2_Disc3C"], paint(objs["R2_Cal6A"], 3)
    for tag, loc in () if one else (("front", (40, 0, 0)), ("back", (-14, 5, 2)), ("side", (0.0, -14, 0.0)), ("threequarter", (9, -7, 2.5))):
        shoot("brakes3_" + tag, 420, loc, 0.9, [a, b_])
    # behind real spokes (a finished design, only to look)
    for wheel in ("BnwFlare10", "Toyoka16") if one else ("Bnw791",):
        g = os.path.join(ROOT, "build", "wheels3", wheel, wheel + "_look.glb")
        if not os.path.exists(g):
            continue
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=g)
        new = [o for o in bpy.data.objects if o not in before]
        for o in new:
            if o.parent is None:
                o.scale = tuple(a * b for a, b in zip(o.scale, (sx, 1, 1)))
        face = [o for o in new if o.type == "MESH" and o.name.split("_")[-1].split(".")[0] in ("Face", "Cap", "Nuts")]
        for tag, d, c, i in sets[2:] if one else sets:
            show = stage + face + [objs[d], paint(objs[c], 2 if one else i)]
            shoot("wheel_%s" % tag + (wheel if one else ""), 640 if light else 900, (9, -5, 1.8), 1.02, show)
        for o in new:
            bpy.data.objects.remove(o)
    say("looked at")

    # ---- files: every piece in the rim's box, at the origin
    for o in bpy.data.objects:
        if o.type == "MESH":
            o.scale = (1, 1, 1)
    import bmesh

    for o in objs.values():
        me = o.data
        me.calc_normals_split()
        nor = [tuple(q.normal) for q in me.loops]
        bm = bmesh.new()
        bm.from_mesh(me)
        lay = bm.loops.layers.uv.verify()
        uv = (0.25, SWATCH[0] + 0.012) if "Disc" in o.name else swatch("rubber")
        new = []
        for an in (0, 90, 180, 270):
            c, s = math.cos(math.radians(an)), math.sin(math.radians(an))
            new.append(((-RX, c, s), (-RX + 0.01, c * 0.99, s * 0.99), (-RX + 0.01, c * 0.99 - s * 0.004, s * 0.99 + c * 0.004)))
        c = math.cos(math.radians(45))
        new.append(((RX, c * 0.982, c * 0.982), (RX - 0.012, c * 0.981, c * 0.981), (RX - 0.012, c * 0.983 - c * 0.002, c * 0.983 + c * 0.002)))
        for t in new:
            f = bm.faces.new([bm.verts.new(p) for p in t])
            for l in f.loops:
                l[lay].uv = uv
        bm.to_mesh(me)
        bm.free()
        me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
        me.use_auto_smooth, me.auto_smooth_angle = True, math.pi
        me.normals_split_custom_set(nor + [(1.0, 0.0, 0.0)] * (len(me.loops) - len(nor)))
        co = np.array([tuple(v.co) for v in me.vertices])
        want = np.array([RX, 1, 1])
        assert np.abs(co.max(0) - want).max() < 1e-4 and np.abs(co.min(0) + want).max() < 1e-4, "box of " + o.name

    def export(path, keep, only=""):
        some = {k: o for k, o in objs.items() if only in k}
        old = {o: list(o.data.materials) for o in some.values()}
        bpy.ops.object.select_all(action="DESELECT")
        for k, o in some.items():
            if not keep:
                o.data.materials.clear()
                o.data.materials.append(material("m_" + k, None, flat=((204, 204, 204), 0, 0.5)))
            elif "Cal" in k:
                paint(o, 0)
            o.hide_viewport = False
            o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_format="GLB", export_yup=True)
        for o, q in old.items():
            o.data.materials.clear()
            for i in q:
                o.data.materials.append(i)

    export(os.path.join(OUT, "brakes3.glb"), False)
    export(os.path.join(OUT, "brakes3_look.glb"), True)
    import shutil

    os.makedirs(SYNC, exist_ok=True)
    if one:
        export(os.path.join(OUT, "brakes3_cal1.glb"), False, "R2_Cal1")
    for f in ["brakes3.glb", "brakes3_cal1.glb"] if one else ["brakes3.glb"] + [k + ".png" for k in img]:
        shutil.copy(os.path.join(OUT, f), os.path.join(SYNC, f))
    say("done:", {k: len(o.data.polygons) for k, o in objs.items()})


def sheet():
    """ours under the real ones (photos of other helpers' wheel studies, they stay in build/)"""
    from PIL import Image

    ref = os.path.join(ROOT, "build", "wheels3", "ref")
    real = [f for f in ("Artiglio5_shot.jpg", "BnwFork14_a.jpg", "Tasca10_shot.jpg", "BnwTwin10_a.jpg") if os.path.exists(os.path.join(ref, f))]
    ours = ["wheel_6C.jpg", "look_6C_near.jpg", "look_4D_near.jpg", "look_1P_near.jpg"]
    out = Image.new("RGB", (2000, 1000), (40, 40, 40))
    for row, names in enumerate(([os.path.join(ref, f) for f in real], [os.path.join(OUT, f) for f in ours])):
        for i, f in enumerate(names):
            if os.path.exists(f):
                im = Image.open(f).convert("RGB")
                im.thumbnail((500, 500))
                out.paste(im, (i * 500, row * 500))
    out.save(os.path.join(OUT, "brakes3_sheet.jpg"), quality=90)


def main():
    if "fit" in sys.argv:
        return fit()
    how = [q for q in ("quick", "files", "cal1") if q in sys.argv]
    lock = os.path.join(ROOT, "build", "swarm", "heavy.lock")
    if not how:
        while True:
            try:
                os.mkdir(lock)
                break
            except FileExistsError:
                time.sleep(0.5)
    try:
        blender = "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe"
        cmd = [blender, "-b", "--factory-startup", "-t", "2", "--python-exit-code", "1", "--python", os.path.abspath(__file__), "--", "inside"] + how
        p = subprocess.run(cmd, creationflags=subprocess.BELOW_NORMAL_PRIORITY_CLASS, capture_output=True, text=True, errors="replace")
        if not p.returncode:
            sheet()
        print("\n".join(l for l in (p.stdout + p.stderr).splitlines() if l.startswith("[") or "Error" in l or "  File" in l or "error" in l)[-5000:])
        return p.returncode
    finally:
        if not how:
            os.rmdir(lock)


if __name__ == "__main__":
    if "inside" in sys.argv:
        inside()
    else:
        sys.exit(main())
