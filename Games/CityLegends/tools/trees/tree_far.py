"""The far version of the broadleaf trees: pictures of the real tree meshes on three crossed planes + a crown lid.

1. "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --factory-startup --python tools/trees/tree_far.py
2. python tools/trees/tree_far.py pack
From Games/CityLegends. A far tree is 16 triangles (before: a 220-triangle dome) and keeps the real outline with its trunk
and sky gaps. Writes imports/trees/broadleaf_far.glb (<shape>_Far, metres, origin = trunk foot, single-sided: every plane
has a face each way) + broadleaf_far.json, and imports/trees/tree_far.png (512 x 512: 5 side views + one crown from above).
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
IMP = os.path.join(ROOT, "imports", "trees")
TMP = os.path.join(ROOT, "build", "trees", "far")
NAMES = ["RainA", "RainB", "Shade", "FlameA", "FlameB"]
CW, CH, PAD = 256, 170, 3
CELL = {n: (i % 2 * CW, i // 2 * CH) for i, n in enumerate(NAMES + ["top"])}
GRADE = 1.0                                          # set on the stage next to the near trees


def pack():
    import numpy as np
    from PIL import Image
    sys.path.insert(0, HERE)
    W = 512
    rgb, al = np.zeros((W, W, 3), np.float32), np.zeros((W, W), np.float32)
    from scipy import ndimage
    for n, (x, y) in CELL.items():
        im = np.asarray(Image.open(os.path.join(TMP, n + ".png")).convert("RGBA"), np.float32) / 255
        c, a = im[..., :3], im[..., 3]
        w, h = CW - 2 * PAD, CH - 2 * PAD
        sm = [np.asarray(Image.fromarray((c[..., i] * a)).resize((w, h), Image.LANCZOS)) for i in range(3)]
        sa = np.asarray(Image.fromarray(a).resize((w, h), Image.LANCZOS)).clip(0, 1)
        sc = (np.stack(sm, -1) / np.maximum(sa, 1e-3)[..., None]).clip(0, 1) * GRADE
        sa = np.clip((sa - 0.08) * 1.25, 0, 1)
        cc, ca = np.zeros((CH, CW, 3), np.float32), np.zeros((CH, CW), np.float32)
        cc[PAD:PAD + h, PAD:PAD + w], ca[PAD:PAD + h, PAD:PAD + w] = sc, sa
        idx = ndimage.distance_transform_edt(ca <= 0.35, return_distances=False, return_indices=True)
        k = np.clip(ca / 0.35, 0, 1)[..., None]
        near = cc[idx[0], idx[1]]
        near = np.stack([ndimage.gaussian_filter(near[..., i], 2) for i in range(3)], -1)
        rgb[y:y + CH, x:x + CW], al[y:y + CH, x:x + CW] = cc * k + near * (1 - k), ca
    img = Image.fromarray((np.dstack([rgb, al]).clip(0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")
    img.save(os.path.join(IMP, "tree_far.png"), optimize=True)
    bg = Image.new("RGB", (W, W), (150, 185, 220))
    bg.paste(img, (0, 0), img)
    bg.save(os.path.join(TMP, "preview.png"))
    print("packed")


def blender():
    import bpy
    from mathutils import Vector
    sys.path.insert(0, HERE)
    import tree_mesh as T
    os.makedirs(TMP, exist_ok=True)
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.film_transparent = True
    sc.eevee.taa_render_samples = 64
    sc.eevee.use_soft_shadows = True
    sc.eevee.shadow_cascade_size = "4096"
    sc.eevee.use_gtao = True
    sc.eevee.gtao_distance = 4
    sc.eevee.gtao_factor = 1.4
    sc.render.resolution_x, sc.render.resolution_y = (CW - 2 * PAD) * 4, (CH - 2 * PAD) * 4
    sc.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("W")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (0.95, 1.0, 1.0, 1)
    bg.inputs["Strength"].default_value = 0.62
    sc.world = w
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy = 1.7
    sun.data.angle = 0.3
    sun.rotation_euler = (math.radians(24), 0, math.radians(20))
    sc.collection.objects.link(sun)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    cam.data.type = "ORTHO"
    sc.collection.objects.link(cam)
    sc.camera = cam
    aspect = sc.render.resolution_x / sc.render.resolution_y
    info, far = {}, []

    def uvbox(n):
        x, y = CELL[n]
        return (x + PAD) / 512, 1 - (y + CH - PAD) / 512, (x + CW - PAD) / 512, 1 - (y + PAD) / 512

    for n in NAMES:
        g, _, _ = T.build(n)
        ob = T.to_object(n, g)
        mat = ob.data.materials[0]
        vs = [v.co for v in ob.data.vertices]
        rad = max(max(abs(v.x) for v in vs), max(abs(v.y) for v in vs))
        top = max(v.z for v in vs)
        width = max(2 * rad, top * aspect)                        # the picture: trunk foot at the bottom middle
        height = width / aspect
        cam.data.ortho_scale = width
        cam.location = (0, -60, height / 2)
        cam.rotation_euler = (math.pi / 2, 0, 0)
        sc.render.filepath = os.path.join(TMP, n + ".png")
        bpy.ops.render.render(write_still=True)
        if n == "RainA":
            mat.use_backface_culling = False                      # (the lid stands for the whole leaf roof)
            cam.location = (0, 0, 60)
            cam.rotation_euler = (0, 0, 0)
            cam.data.ortho_scale = 2 * rad * aspect
            sc.render.filepath = os.path.join(TMP, "top.png")
            bpy.ops.render.render(write_still=True)
        ob.hide_render = True
        # the mesh
        q = T.Geo()
        u0, v0, u1, v1 = uvbox(n)
        vt = v0 + (v1 - v0) * min(1, top / height * 1.02)
        ztop = height * min(1, top / height * 1.02)
        for k in range(3):
            a = math.pi * k / 3
            d = Vector((math.cos(a), math.sin(a), 0))
            nr = Vector((math.sin(a), -math.cos(a), 0))
            shift = nr * 0.05 * (k - 1)
            p = [d * -width / 2 + shift, d * width / 2 + shift, d * width / 2 + shift + Vector((0, 0, ztop)), d * -width / 2 + shift + Vector((0, 0, ztop))]
            uv = [(u0, v0), (u1, v0), (u1, vt), (u0, vt)]
            up = Vector((0, 0, 0.55))
            q.face([q.add_v(x) for x in p], uv, [(nr * 0.8 + up).normalized()] * 4)
            q.face([q.add_v(x) for x in p[::-1]], uv[::-1], [(-nr * 0.8 + up).normalized()] * 4)
        if n in ("RainA", "RainB", "Shade"):                      # the crown from above (hills, flyovers): a low tent
            u0, v0, u1, v1 = uvbox("top")
            um, hw = (u0 + u1) / 2, (u1 - u0) / 2 / aspect
            s = T.SHAPES[n]
            c = Vector((s["lean"][0], s["lean"][1], 0))
            zr, zt = s["rim"] + 1.6, s["top"] - 0.6
            for sx in (-1, 1):
                p = [c + Vector((0, -rad, (zr + zt) / 2)), c + Vector((sx * rad, -rad, zr - 0.6)), c + Vector((sx * rad, rad, zr - 0.6)), c + Vector((0, rad, (zr + zt) / 2))]
                uv = [(um, v0), (um + sx * hw, v0), (um + sx * hw, v1), (um, v1)]
                if sx < 0:
                    p, uv = p[::-1], uv[::-1]
                q.face([q.add_v(x) for x in p], uv, [Vector((sx * 0.3, 0, 1)).normalized()] * 4)
        mat.use_backface_culling = True
        far.append(T.to_object(n + "_Far", q, "tree_far.png" if os.path.exists(os.path.join(IMP, "tree_far.png")) else "tree_atlas.png"))
        far[-1].hide_render = True
        info[n + "_Far"] = dict(tris=q.tris(), **T.bbox_studs(far[-1]))
        print(n + "_Far", q.tris(), [round(x, 1) for x in info[n + "_Far"]["size"]])
    json.dump(info, open(os.path.join(IMP, "broadleaf_far.json"), "w"), indent=1)
    for ob in bpy.data.objects:
        ob.select_set(ob in far)
    bpy.ops.export_scene.gltf(filepath=os.path.join(IMP, "broadleaf_far.glb"), use_selection=True, export_format="GLB",
                              export_yup=True, export_image_format="NONE", export_normals=True)


pack() if "pack" in sys.argv else blender()
