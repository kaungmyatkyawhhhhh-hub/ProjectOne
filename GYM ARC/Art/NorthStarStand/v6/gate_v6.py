# IoU gate (skill step 4): orthographic white silhouettes of each v6 piece vs the exploded sheet (sheet_vfx.png).
# Blender part: blender -b --python gate_v6.py  -> gate/<piece>_render.png
# Python part:  python gate_v6.py              -> gate/<piece>_sheet.png, gate/iou.json, gate/gate_v6.png (side by side)
import os, sys, json, math
HERE = os.path.dirname(os.path.abspath(__file__))
GATE = os.path.join(HERE, "gate"); os.makedirs(GATE, exist_ok=True)
PIECES = {  # piece: (objects, view, sheet crop box x0,y0,x1,y1)
    "swirl": (["SwirlMid", "SwirlCore", "SwirlStar"], "front", (20, 80, 470, 500)),
    "star": (["SwirlStar"], "front", (490, 120, 800, 430)),
    "ring": (["Ring", "RingStar*8"], "top", (830, 110, 1220, 480)),
    "shard": (["Shard"], "front", (1320, 90, 1470, 500)),
    "board": (["BoardBezel", "BoardNeon"], "front", (40, 580, 420, 945)),
    "stats": (["StatsBezel", "StatsNeon"], "front", (505, 585, 745, 945)),
}
try:
    import bpy
except ImportError:
    bpy = None

if bpy:
    from mathutils import Vector
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "NorthStarStand_v6.glb"))
    src = {o.name: o for o in bpy.context.scene.objects if o.type == "MESH"}
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "SINGLE"; sc.display.shading.single_color = (1, 1, 1)
    sc.display.shading.show_object_outline = False
    sc.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("w"); sc.world = w; w.color = (0, 0, 0)
    sc.render.resolution_x = sc.render.resolution_y = 512
    cam = bpy.data.cameras.new("c"); cam.type = "ORTHO"; co = bpy.data.objects.new("c", cam); sc.collection.objects.link(co); sc.camera = co
    for key, (objs, view, _) in PIECES.items():
        for o in src.values(): o.hide_render = True
        made = []
        for name in objs:
            if name == "RingStar*8":
                for i in range(8):
                    a = 2 * math.pi * i / 8
                    c = src["RingStar"].copy(); sc.collection.objects.link(c); made.append(c)
                    c.rotation_mode = "XYZ"; c.rotation_euler = (math.radians(90), 0, a + math.pi / 2)
                    c.location = (2.4 * math.cos(a), 2.4 * math.sin(a), 0.03); c.hide_render = False
            else:
                src[name].hide_render = False
        vis = [o for o in sc.objects if o.type == "MESH" and not o.hide_render]
        bpy.context.view_layer.update()
        pts = [o.matrix_world @ Vector(v) for o in vis for v in o.bound_box]
        lo = Vector([min(p[i] for p in pts) for i in range(3)]); hi = Vector([max(p[i] for p in pts) for i in range(3)])
        ctr = (lo + hi) / 2; ext = hi - lo
        if view == "front":
            co.location = ctr + Vector((0, -20, 0)); co.rotation_euler = (math.radians(90), 0, 0); cam.ortho_scale = max(ext.x, ext.z) * 1.05
        else:
            co.location = ctr + Vector((0, 0, 20)); co.rotation_euler = (0, 0, 0); cam.ortho_scale = max(ext.x, ext.y) * 1.05
        sc.render.filepath = os.path.join(GATE, key + "_render.png")
        bpy.ops.render.render(write_still=True)
        for c in made: bpy.data.objects.remove(c)
    print("GATE renders done")
else:
    import numpy as np
    from PIL import Image
    sheet = np.asarray(Image.open(os.path.join(HERE, "sheet_vfx.png")).convert("RGB")).astype(int)
    def norm(mask, n=256, stretch=False):
        ys, xs = np.nonzero(mask)
        m = mask[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        if stretch:
            return np.asarray(Image.fromarray(m.astype(np.uint8) * 255).resize((n, n), Image.NEAREST)) > 127
        h, w = m.shape; s = max(h, w)
        pad = np.zeros((s, s), bool); pad[(s - h) // 2:(s - h) // 2 + h, (s - w) // 2:(s - w) // 2 + w] = m
        return np.asarray(Image.fromarray(pad.astype(np.uint8) * 255).resize((n, n), Image.NEAREST)) > 127
    res, tiles = {}, []
    for key, (_, _, (x0, y0, x1, y1)) in PIECES.items():
        c = sheet[y0:y1, x0:x1]
        mag = (c[..., 0] > 200) & (c[..., 1] < 90) & (c[..., 2] > 200)
        st = key == "ring"   # the sheet draws the ring as a slight ellipse: compare per-axis normalised
        s_mask = norm(~mag, stretch=st)
        r = np.asarray(Image.open(os.path.join(GATE, key + "_render.png")).convert("L")) > 40
        r_mask = norm(r, stretch=st)
        if key == "swirl":   # in game the swirl = mesh ribbons + the swirl.png particle disc (same radius): gate the pair
            disc = np.asarray(Image.open(os.path.join(HERE, "textures", "swirl.png")).split()[3]) > 20
            r_mask = r_mask | norm(disc)
        if key in ("board", "stats"):   # frames: compare filled outlines (the sheet's screen is see-through magenta)
            from scipy.ndimage import binary_fill_holes
            s_mask, r_mask = binary_fill_holes(s_mask), binary_fill_holes(r_mask)
        if key == "ring":   # thin neon line: 4 px tolerance (the sheet draws the glow, the mesh is the tube)
            from scipy.ndimage import binary_dilation
            s_mask, r_mask = binary_dilation(s_mask, iterations=4), binary_dilation(r_mask, iterations=4)
        iou = (s_mask & r_mask).sum() / max(1, (s_mask | r_mask).sum())
        res[key] = round(float(iou), 3)
        t = np.zeros((256, 512, 3), np.uint8); t[:, :256][s_mask] = (255, 80, 120); t[:, 256:][r_mask] = (255, 255, 255)
        tiles.append(Image.fromarray(t))
    json.dump(res, open(os.path.join(GATE, "iou.json"), "w"), indent=1)
    out = Image.new("RGB", (1024, 256 * math.ceil(len(tiles) / 2)))
    for i, t in enumerate(tiles): out.paste(t, ((i % 2) * 512, (i // 2) * 256))
    out.save(os.path.join(GATE, "gate_v6.png"))
    print(res)
