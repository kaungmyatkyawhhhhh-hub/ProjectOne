"""clump_tree.py (31 Dec 2026, owner: "fix the trees"): the third street trees. Trunk, limbs and crown lobes are those of tree_mesh.py (same
seeds: the far trees still fit), the leaves are round clumps (clump_atlas.png) spread over every lobe with sky between them.
"C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --factory-startup --python tools/trees/clump_tree.py -- [render] [only=RainA]
Writes imports/trees/clump_trees.glb (metres, origin = trunk foot) and .json. Flame trees keep their old model."""
import json, math, os, random, sys
import bpy
import numpy as np
from mathutils import Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tree_mesh as T
CELLS = json.load(open(os.path.join(T.IMP, "clump_atlas.json")))
IMG = bpy.data.images.load(os.path.join(T.IMP, "clump_atlas.png"))
PX = np.array(IMG.pixels[:]).reshape(1024, 1024, 4)[::-1, :, 3]
BOX = {}
for k, (x, y, w, h) in CELLS.items():                              # the part of a cell that holds leaves
    a = PX[y:y + h, x:x + w] > .5
    c, r = np.where(a.any(0))[0], np.where(a.any(1))[0]
    BOX[k] = (x + c[0], y + r[0], x + c[-1] + 1, y + r[-1] + 1)
M = 3.75 / 512                                                      # metres per pixel
#        lobe size, height of a lobe / its width, clumps round a lobe, clump size, which pictures
LOOK = {"RainA": (.94, .54, 21, .90, ("rain", "rain2", "rain", "loose")), "RainB": (.94, .60, 24, .90, ("rain2", "rain", "rain2", "loose")),
        "Shade": (.94, .80, 22, .78, ("broad",))}


PLAN = []


def plan(g, r, name, p, face, up, size, out, home):
    PLAN.append([name, p, face, up, size, out, home])


def settle(g, r):
    """a card with too few others round it shows as a needle against the sky when seen from the side: it moves in, or goes"""
    gone = 0
    for c in list(PLAN):
        for step in range(7):
            near = sum(1 for d in PLAN if d is not c and (d[1] - c[1]).length < 1.25)
            if near >= 5:
                break
            c[1] = c[1].lerp(c[6], .22)
        else:
            PLAN.remove(c); gone += 1
    for name, p, face, up, size, out, _ in PLAN:
        card(g, r, name, p, face, up, size, out)
    print("cards", len(PLAN), "taken out", gone); PLAN.clear()


def card(g, r, name, p, face, up, size, out):
    x0, y0, x1, y1 = BOX[name]
    w, h = (x1 - x0) * M * size, (y1 - y0) * M * size
    face = face.normalized(); up = (up - face * up.dot(face)).normalized(); side = up.cross(face)
    uv = [(x0, y1), (x1, y1), (x1, y0), (x0, y0)]
    if r.random() < .5:
        uv = [(x1, y1), (x0, y1), (x0, y0), (x1, y0)]
    q = [p + side * (a * w / 2) + up * (b * h / 2) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    # (single-sided leaves: a normal that points past the viewer washes out white in Roblox, so it bends to the lobe only partly)
    n = [(face + (out + (k - p) * .25).normalized() * .85 * max(.12, face.dot(out))).normalized() for k in q]
    g.face([g.add_v(k) for k in q], [(u / 1024, 1 - v / 1024) for u, v in uv], n)


def wood(s, r, cr):
    base, fork, limbs, twigs = T.limbs_of(s, r, cr)
    g, r0 = T.Geo(), s["r0"]
    tr = T.bez(base, Vector((fork.x * .2, fork.y * .2, fork.z * .55)), fork, 5)
    tr.insert(1, tr[0].lerp(tr[1], .45)); tr[-1] = tr[-1] + (tr[-1] - tr[-2]).normalized() * .08
    T.tube(g, tr, [r0 * k for k in (1.12, .93, .82, .76, .74, .72, .04)], 8, seed=s["seed"], flare=.55)
    drawn, tufts = [], []                                            # tufts: small leaf masses at every end and along the arms
    for i, l in enumerate(limbs):
        k = [0, 2, 4, 6, 9, 12]
        line, rad = [l[j].copy() for j in k], [r0 * (.56 + (.10 - .56) * j / 12) for j in k]
        drawn += list(zip(line, line[1:]))
        line[0] = Vector((fork.x, fork.y, line[0].z)).lerp(line[0], .25) - Vector((0, 0, r0 * .75)); rad[0] = r0 * .40
        T.tube(g, line, rad, 5, seed=i + 1)
        tufts += [(l[12], 1.25), (l[10], 1.15), (l[8] + Vector((r.gauss(0, .5), r.gauss(0, .5), .1)), 1.0)]
    for i, (a, p, d) in enumerate(twigs):
        m = Vector((a.x + (p.x - a.x) * .38, a.y + (p.y - a.y) * .38, a.z + max(.3, p.z - a.z) * .72))
        line = [T.bez(a, m, p, 12)[j] for j in (0, 4, 8, 12)]
        line[0] = min((u + (v - u) * max(0, min(1, (line[0] - u).dot(v - u) / (v - u).length_squared)) for u, v in drawn), key=lambda q: (q - line[0]).length)
        T.tube(g, line, [.15, .11, .07, .03], 3, seed=i)
        tufts += [(line[3], 1.15), (line[2], .95)]
    return g, tufts


def build(name):
    s = T.SHAPES[name]; r = random.Random(s["seed"]); cr = T.Crown(s, r)
    if name != "Shade":
        cr.lobes = [(Vector((cr.c.x + (c.x - cr.c.x) * T.GROW, cr.c.y + (c.y - cr.c.y) * T.GROW, c.z)), rad) for c, rad in cr.lobes]
    g, tufts = wood(s, r, cr)
    k, flat, n, size, pics = LOOK[name]
    for t, R in tufts:
        a0 = r.uniform(0, 6.28); away = Vector((t.x - cr.c.x, t.y - cr.c.y, 0)); away = away / max(1, away.length)
        for i in range(6):
            a = a0 + i * math.pi / 3 + r.gauss(0, .2); el = math.radians(r.uniform(-32, 4))
            u = Vector((math.cos(a), math.sin(a), 0))
            plan(g, r, r.choice(pics[1:] or pics), t + u * R * r.uniform(.15, .6) + Vector((0, 0, r.uniform(-.55, .35))), u * math.cos(el) + Vector((0, 0, math.sin(el))),
                 Vector((0, 0, 1)) + Vector((-u.y, u.x, 0)) * r.gauss(0, .5), size * r.uniform(.66, .92), (u + away * .5 + Vector((0, 0, -.1))).normalized(), t)
    for li, (c, rad) in enumerate(cr.lobes):
        R = rad * k * r.uniform(.86, 1.12); a0 = r.uniform(0, 6.28)
        crown = Vector((c.x - cr.c.x, c.y - cr.c.y, 0)); crown = crown / max(1, crown.length)
        for i in range(n):                                          # evenly round the lobe (golden angle), from a little under the hem to the top
            z = -.55 + 1.5 * (i + .5) / n
            a = a0 + i * 2.39996 + r.gauss(0, .18); q = math.sqrt(max(0, 1 - z * z))
            u = Vector((math.cos(a) * q, math.sin(a) * q, z))
            p = c + Vector((u.x * R, u.y * R, u.z * R * flat)) * r.uniform(.50, .82)
            if any(lj != li and Vector((p.x - d.x, p.y - d.y, (p.z - d.z) / flat)).length < e * k * .55 for lj, (d, e) in enumerate(cr.lobes)):
                continue                                            # deep inside the next lobe: never seen
            fa = a + r.gauss(0, .30)
            el = math.radians((-34 if z < -.1 else -20 + 20 * max(0, z)) + r.gauss(0, 7))      # (seen from the road: from below)
            face = Vector((math.cos(fa) * math.cos(el), math.sin(fa) * math.cos(el), math.sin(el)))
            up = Vector((0, 0, 1)) + Vector((-math.sin(fa), math.cos(fa), 0)) * r.gauss(0, .40)      # rolled: no two lie the same way
            out = (Vector((u.x, u.y, u.z * .8 + .1)) + crown * .5).normalized()
            plan(g, r, r.choice(pics), p, face, up, size * r.uniform(.82, 1.18), out, c)
        for _ in range(3):                                          # looks at the sky: the tree's shadow, and the view from a flyover
            a, q = r.uniform(0, 6.28), R * r.uniform(.1, .55)
            b = r.uniform(0, 6.28)
            plan(g, r, pics[0], c + Vector((math.cos(a) * q, math.sin(a) * q, R * flat * .35)), Vector((r.gauss(0, .1), r.gauss(0, .1), 1)),
                 Vector((math.cos(b), math.sin(b), 0)), size * 1.35, Vector((0, 0, 1)), c)
    settle(g, r)
    return g


def main():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    old = T.leaf_material
    T.leaf_material = lambda image, solid=False: old("clump_atlas.png", solid)
    names = [n for n in LOOK if not T.ONLY or n in T.ONLY[0]]
    obs, info = {}, {}
    for n in names:
        g = build(n); obs[n] = T.to_object(n, g); info[n] = dict(tris=g.tris(), **T.bbox_studs(obs[n])); print(n, info[n])
    if not T.ONLY:
        json.dump(info, open(os.path.join(T.IMP, "clump_trees.json"), "w"), indent=1)
        for o in bpy.data.objects:
            o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=os.path.join(T.IMP, "clump_trees.glb"), use_selection=True, export_format="GLB", export_yup=True,
                                  export_image_format="NONE", export_normals=True, export_apply=False)
    if "render" in T.ARGS:
        d = os.path.join(T.ROOT, "build", "trees", "v3")
        sc, cam = T.setup_render(1300, 760)
        for i, n in enumerate(names):
            obs[n].location.x = i * 21
        L = (len(names) - 1) * 21
        T.shoot(sc, cam, (L / 2 - 2, -62, 2.0), (L / 2 - 2, 0, 7), 26, os.path.join(d, "row.png"))
        T.shoot(sc, cam, (3, -15, 1.5), (0, 0, 7), 60, os.path.join(d, "near.png"))


main()
