"""mc_int26_bake.py (2026-12-24): soft shadows for the 2026 mall / Melia insides, and preview pictures.

    blender -b --factory-startup --python mc_int26_bake.py -- <int26 folder> [views.json]
Reads scene.json (mc_int26_patch.py geo), casts 28 rays from every corner of the new faces (up to REACH studs) against
everything near and writes ao.json: three darkening factors a triangle. With views.json ({name: [[cam], [look], lens]},
world studs) it renders <name>.png too: Roblox's rules (back faces culled), our colours x the baked shadow.
"""
import json
import math
import os
import random
import sys

import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

A = sys.argv[sys.argv.index("--") + 1:]
DIR = A[0]
S = json.load(open(os.path.join(DIR, "scene.json")))
G = S["groups"]
REACH = 7.0
NO_OCC = ("CRG", "GLC", "GLF", "AMR", "LWM", "LT2", "WLN", "GYG", "CGL")   # clear glass and lamps throw no shadow
items = S["items"]


def tree():
    V, F = [], []
    for grp, t, _c, _u in items:
        if grp not in NO_OCC:
            i = len(V)
            V += [Vector(p) for p in t]
            F.append((i, i + 1, i + 2))
    for t, g in zip(S["occl"], S["fixed"]):
        if g not in ("GLS", "RAL", "LIT"):
            i = len(V)
            V += [Vector(p) for p in t]
            F.append((i, i + 1, i + 2))
    return BVHTree.FromPolygons(V, F, all_triangles=True)


def bake():
    T = tree()
    rng = random.Random(3)
    dirs = []
    for k in range(28):                                   # a cosine-weighted hemisphere round +Z
        r2 = (k + 0.5) / 28
        a = 2 * math.pi * k * 0.6180339887 + 0.3
        r = math.sqrt(r2)
        dirs.append((r * math.cos(a), r * math.sin(a), math.sqrt(1 - r2)))
    cache, out = {}, []
    for grp, t, _c, uv in items:
        mat, rgb, tr = G[grp][0], G[grp][1], G[grp][2]
        if tr > 0 or mat == "Neon" or uv is not None or grp in ("FLM", "CGR", "CGL", "FTP"):
            out.append([1.0, 1.0, 1.0])
            continue
        P = [Vector(p) for p in t]
        n = (P[1] - P[0]).cross(P[2] - P[0])
        if n.length < 1e-9:
            out.append([1.0, 1.0, 1.0])
            continue
        n.normalize()
        c = (P[0] + P[1] + P[2]) / 3
        e1 = n.orthogonal().normalized()
        e2 = n.cross(e1)
        row = []
        for p in P:
            key = (round(p.x, 2), round(p.y, 2), round(p.z, 2), round(n.x, 1), round(n.y, 1), round(n.z, 1))
            v = cache.get(key)
            if v is None:
                d = c - p
                o = p + d * min(0.12, 0.25 / max(d.length, 1e-6)) + n * 0.04
                occ = 0.0
                for a, b, h in dirs:
                    hit = T.ray_cast(o, e1 * a + e2 * b + n * h, REACH)
                    if hit[0] is not None:
                        occ += 1.0 - 0.75 * (hit[3] / REACH)
                v = 1.0 - 0.62 * (occ / len(dirs)) ** 0.9
                cache[key] = v
            row.append(round(v, 3))
        out.append(row)
    json.dump({"ao": out}, open(os.path.join(DIR, "ao.json"), "w"))
    vals = [v for r in out for v in r]
    print("BAKE", len(out), "triangles", len(cache), "points, shade min", min(vals), "mean", sum(vals) / len(vals))
    return out


def render(ao, views):
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import landmark_glb3d as LG
    sc = bpy.context.scene
    V3 = lambda p: (p[0], -p[2], p[1])                    # Roblox Y up -> Blender Z up
    lin = lambda c: (max(0, c) / 255.0) ** 2.2
    imgs = {g: f for g, f in (("SG1", "signs1"), ("SG2", "signs2"), ("RB1", "ribbon1"), ("RB3", "ribbon3"))}
    IMG = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "imports", "interior_2026")
    by = {}
    for (grp, t, cols, uv), a in zip(items, ao):
        by.setdefault(grp, []).append((t, [[c[j] * a[k] for j in range(3)] for k, c in enumerate(cols)], uv))
    for t, g in zip(S["occl"], S["fixed"]):
        rgb = (140, 136, 130) if g == "MAR" else (170, 134, 88) if g == "CAR" else LG.GROUPS[g][1]
        by.setdefault("old:" + g, []).append((t, [rgb] * 3, None))
    for grp, L in by.items():
        spec = LG.GROUPS[grp[4:]][:4] if grp.startswith("old:") else G[grp][:4]
        mat, _rgb, tr = spec[0], spec[1], spec[2]
        me = bpy.data.meshes.new(grp.replace(":", "_"))
        vs = [V3(p) for t, _, _ in L for p in t]
        me.from_pydata(vs, [], [(i, i + 1, i + 2) for i in range(0, len(vs), 3)])
        ca = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        uvl = me.uv_layers.new(name="UV")
        ca = me.color_attributes["Col"]
        flat = []
        for _, cs, _ in L:
            for c in cs:
                flat += [lin(c[0]), lin(c[1]), lin(c[2]), 1.0]
        ca.data.foreach_set("color", flat)
        if L[0][2] is not None:
            f2 = []
            for _, _, uv in L:
                for u in uv:
                    f2 += [u[0], 1 - u[1]]
            me.uv_layers[0].data.foreach_set("uv", f2)
        m = bpy.data.materials.new(me.name)
        m.use_nodes = True
        nt = m.node_tree
        b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
        if grp in imgs:
            src = nt.nodes.new("ShaderNodeTexImage")
            src.image = bpy.data.images.load(os.path.join(IMG, imgs[grp] + ".png"))
        else:
            src = nt.nodes.new("ShaderNodeVertexColor")
            src.layer_name = "Col"
        nt.links.new(src.outputs[0], b.inputs["Base Color"])
        b.inputs["Roughness"].default_value = 0.45
        if mat == "Neon" or grp in imgs:
            nt.links.new(src.outputs[0], b.inputs["Emission"])
            b.inputs["Emission Strength"].default_value = 1.1 if mat == "Neon" else 0.5
        if tr > 0:
            b.inputs["Alpha"].default_value = 1 - tr
            m.blend_method = "BLEND"
        m.use_backface_culling = True
        me.materials.append(m)
        me.update()
        sc.collection.objects.link(bpy.data.objects.new(me.name, me))
    w = bpy.data.worlds.new("W")
    sc.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.9, 0.93, 1, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.85
    sc.render.engine = "BLENDER_EEVEE"
    sc.eevee.taa_render_samples = 8
    sc.eevee.use_gtao = False
    sc.view_settings.view_transform = "Standard"
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.clip_end = 2000
    sc.collection.objects.link(cam)
    sc.camera = cam
    sc.render.resolution_x, sc.render.resolution_y = 1280, 720
    for name, (c, l, lens) in views.items():
        c, l = Vector(V3(c)), Vector(V3(l))
        cam.location = c
        cam.rotation_euler = (l - c).to_track_quat("-Z", "Y").to_euler()
        cam.data.lens = lens
        sc.render.filepath = os.path.join(DIR, name + ".png")
        bpy.ops.render.render(write_still=True)
        print("RENDER", name)


p = os.path.join(DIR, "ao.json")
ao = json.load(open(p))["ao"] if "--keep" in A and os.path.exists(p) else bake()
vw = [a for a in A[1:] if a.endswith(".json")]
if vw:
    render(ao, json.load(open(vw[0])))
