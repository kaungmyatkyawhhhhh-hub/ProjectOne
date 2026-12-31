"""clump_render.py (31 Dec 2026, owner: "fix the trees"): round LEAF CLUMPS for the third trees, built in 3D from the scanned leaves and
rendered in Cycles. The old sprays were wide, flat and all level: a crown of them looks combed. A clump is a handful of small leaf
masses round a few twigs, with sky between them.
"C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --factory-startup --python tools/trees/clump_render.py -- [rain rain2 broad loose]
Writes build/trees/v3/clump_<name>.png (1024 x 870 = 3.75 m wide). tools/trees/clump_atlas.py packs them."""
import math, os, random, sys
import bpy
from mathutils import Matrix, Vector
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import spray_render as S
OUT = os.path.join(S.ROOT, "build", "trees", "v3")
W, PX = 3.75, (1024, 870)
#        seed, leaf masses, tufts in each, mass size, leaf length
KIND = {"rain": (5, 10, 4, (.18, .34), (.46, .66)), "rain2": (23, 9, 4, (.18, .36), (.46, .66)),
        "broad": (7, 11, 7, (.28, .46), (.24, .34)), "loose": (17, 7, 3, (.14, .28), (.46, .66))}   # (big sprigs: small leaves melt into wool from the road)


def clump(name):
    seed, masses, tufts, size, leaf = KIND[name]
    r = random.Random(seed)
    lv, wd, spots = S.Mesh(), S.Mesh(), []
    cs, tries = [], 0
    while len(cs) < masses and tries < 5000:
        tries += 1
        a, q = r.uniform(0, 2 * math.pi), math.sqrt(r.random())
        c = Vector((math.cos(a) * q * 1.12, r.uniform(-.45, .45), math.sin(a) * q * .90))
        if all(math.hypot(c.x - d.x, c.z - d.z) > .52 for d, _ in cs):
            cs.append((c, r.uniform(*size)))
    root = Vector((0, .3, -.55))
    for c, rad in cs:
        mid, prev = root.lerp(c, .5) + Vector((0, 0, -.12)), None
        for k in range(1, 8):
            t = k / 7
            q = root * (1 - t) ** 2 + mid * 2 * t * (1 - t) + c * t * t
            if prev is not None:
                d = (q - prev).normalized()
                side = d.cross(Vector((0, 1, 0))).normalized() * (.020 * (1 - t) + .006)
                wd.poly([prev - side, prev + side, q + side, q - side], S.srgb((78, 68, 50)))
            prev = q
        for _ in range(tufts):
            v = Vector((r.gauss(0, 1), r.gauss(0, 1), r.gauss(0, 1))).normalized() * rad * r.random() ** .45
            spots.append((c + Vector((v.x, v.y, v.z * .72)), v / rad))
    for s, o in spots:
        for k in range(14 if name == "broad" else 7):
            out = math.atan2(o.y, o.x)
            az = out + r.gauss(0, 1.1)
            L, g = r.uniform(*leaf), r.uniform(.78, 1.20)
            if name == "broad":
                el, wide = r.uniform(-1.0, .7), L * r.uniform(.30, .38)
                col = S.srgb((104 * g, 128 * g, 48 * g)) if r.random() < .10 else S.srgb((78 * g, 108 * g, 40 * g))
                p = s + Vector((r.gauss(0, .06), r.gauss(0, .06), r.gauss(0, .06)))
                m = Matrix.Translation(p) @ S.rot(az, el, r.uniform(-.6, .6))
                up, dn, N = [], [], 5
                for i in range(N + 1):
                    t = i / N
                    w = wide * math.sin(math.pi * min(1, t * .93 + .04)) ** .8 / 2
                    up.append(m @ Vector((t * L, w, -.5 * L * t * t - w * .3)))
                    dn.append(m @ Vector((t * L, -w, -.5 * L * t * t - w * .3)))
                for i in range(N):
                    lv.poly([dn[i], dn[i + 1], up[i + 1], up[i]], col)
            else:
                rect, flip = S.SCANS[r.choice((0, 0, 2, 2, 1))]
                wide = L * (rect[3] - rect[1]) / (rect[2] - rect[0]) * 1.05
                tone = (1.30 * g, 1.34 * g, .62 * g) if r.random() < .08 else (.94 * g, 1.10 * g, .62 * g)
                m = Matrix.Translation(s) @ S.rot(az, r.uniform(-.6, .7), r.uniform(-.8, .8))
                lv.grid(m, L, wide, rect, flip, 5, r.uniform(.5, 1.4), r.uniform(.05, .35), tone)
    return lv, wd


os.makedirs(OUT, exist_ok=True)
sc, ml, mb, mw, _ = S.scene()
sc.render.resolution_x, sc.render.resolution_y = PX
sc.cycles.samples = 96
sc.camera.data.ortho_scale = W
for n in [a for a in S.ARGS if a in KIND] or KIND:
    for o in [o for o in bpy.data.objects if o.type == "MESH"]:
        bpy.data.objects.remove(o)
    a, b = clump(n)
    a.to_object("L", mb if n == "broad" else ml)
    b.to_object("W", mw)
    sc.render.filepath = os.path.join(OUT, "clump_%s.png" % n)
    bpy.ops.render.render(write_still=True)
