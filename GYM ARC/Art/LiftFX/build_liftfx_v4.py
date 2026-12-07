"""LIFT FX v4 step 3 (skill roblox-3d-model-from-sheet): build every set piece FROM ITS SHEET.
Reads sheet/trace_<set>.json (trace_sheets.py). Each solid piece = the visual hull of its sheet views:
TOP silhouette extruded up  ∩  SIDE silhouette extruded front-back  ∩  SIDE silhouette turned 90° (front view = side,
the pieces are radial). Flat pieces (Floor, Emblem) = the TOP silhouette extruded to the SIDE view's thickness.
Blender is Z-up (Roblox Y). Emblem faces -Y (upright; LiftFX turns it to the camera). Each piece is centred on its box
and scaled so its longest side = 2 (LiftFX dims() keeps the proportions). Flat shaded, triangulated.
Out: mesh/LiftFXSets_v4.glb, gate/v4_<set>_<piece>_top.png / _side.png (ortho silhouettes on magenta for the gate),
gate/v4_report.json (tris per piece).
usage: blender -b --factory-startup --python build_liftfx_v4.py -- frost inferno ..."""
import bpy, bmesh, json, os, sys, math
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
SETS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ["frost"]
UPRIGHT = {}  # object name -> True when built upright (gate cameras look at its face)


LEAN = 12


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def prism(name, view, sx, sy, depth, plane, blade=False):
    """an extruded silhouette. view: {outers, holes} in 0..1 (y up). sx, sy = its size. plane: 'top' (XY, extrude Z),
    'side' (XZ, extrude Y), 'front' (YZ, extrude X)"""
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "2D"
    cu.fill_mode = "BOTH"
    cu.extrude = depth / 2
    if blade:  # (v4 look) a crest is a faceted blade, not a flat card: chamfer the edges to a ridge
        cu.extrude = depth * 0.2
        cu.bevel_depth = depth * 0.3
        cu.bevel_resolution = 0
        cu.offset = -depth * 0.12  # small: a big inward offset inverts thin tips (spikes poked through the band)
    for pts in view["outers"] + view["holes"]:
        sp = cu.splines.new("POLY")
        sp.points.add(len(pts) - 1)
        for i, (x, y) in enumerate(pts):
            sp.points[i].co = ((x - 0.5) * sx, (y - 0.5) * sy, 0, 1)
        sp.use_cyclic_u = True
    ob = bpy.data.objects.new(name, cu)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)
    bpy.ops.object.convert(target="MESH")
    ob = bpy.context.view_layer.objects.active
    if plane == "side":
        ob.rotation_euler = (math.pi / 2, 0, 0)
    elif plane == "front":
        ob.rotation_euler = (math.pi / 2, 0, math.pi / 2)
    bpy.ops.object.transform_apply(rotation=True)
    ob.select_set(False)
    return ob


def intersect(a, b):
    m = a.modifiers.new("i", "BOOLEAN")
    m.operation, m.object, m.solver = "INTERSECT", b, "EXACT"
    bpy.context.view_layer.objects.active = a
    bpy.ops.object.modifier_apply(modifier="i")
    bpy.data.objects.remove(b)


def finish(ob, name):
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(4), verts=bm.verts, edges=bm.edges)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.to_mesh(ob.data)
    bm.free()
    # centre on the box, longest side = 2
    vs = [v.co.copy() for v in ob.data.vertices]
    lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    c, size = (lo + hi) / 2, hi - lo
    k = 2 / max(size)
    for v in ob.data.vertices:
        v.co = (v.co - c) * k
    for p in ob.data.polygons:
        p.use_smooth = False
    ob.name = ob.data.name = name
    return len(ob.data.polygons), [round(s * k, 3) for s in size]


def build_piece(setname, piece, tr, spec):
    """sizes from build_spec.json (the sheet's info box), shapes from the traced silhouettes"""
    top, side = tr["top"], tr["side"]
    W, D, H = spec["W"], spec["D"], spec["H"]
    name = f"{setname}_{piece}"
    mode0 = spec.get("build", "crown" if piece in ("Ring", "Aura") else "hull")
    if mode0 in ("hull", "crown"):
        # (v4 look fix) the info boxes repeat one boilerplate height for every set (Ring H 1.6 for 7 wide) while the
        # drawing's own crests are about half as tall as wide: the height follows the drawing's SIDE view proportions
        H = W * side["h"] / side["w"]
    mode = mode0
    if mode == "tiara":  # (tried 7 Dec, rejected by the look check: staircase walls, the band fills the gaps)
        # (v4 look fix 2) the EXACT top silhouette, cut by a crenellated cylinder: each top-view spike tip is a crest,
        # its height profile = the traced crest outline (side view), the band = the side view's gap level
        import re
        cr = tr["crown"]
        nums = [int(x) for x in re.findall(r"\d+", spec.get("count", "12"))]
        count = max(3, sum(nums[:2]) if "+" in spec.get("count", "") else (nums[0] if nums else 12))
        bh = max(cr["band_h"], 0.08) * H
        pts = [((x - 0.5) * 2, (y - 0.5) * 2) for x, y in max(top["outers"], key=len)]  # -1..1 ellipse space
        pol = sorted((math.atan2(y, x) % (2 * math.pi), math.hypot(x, y)) for x, y in pts)
        rs = sorted(r for _, r in pol)
        rmed, rmax = rs[len(rs) // 2], rs[-1]
        gap = 2 * math.pi / count
        dang = lambda a, b: abs((a - b + math.pi) % (2 * math.pi) - math.pi)
        peaks = []
        for a, r in sorted(pol, key=lambda p: -p[1]):
            if r < rmed:
                break
            if all(dang(a, b) > 0.6 * gap for b, _ in peaks):
                peaks.append((a, r))
            if len(peaks) == count:
                break
        if len(peaks) < 0.6 * count:  # the top view has no clear tips: even spacing from the biggest one
            a0 = pol[max(range(len(pol)), key=lambda i: pol[i][1])][0]
            peaks = [(a0 + k * gap, rmax) for k in range(count)]
        crest = cr["crest"] or {"outers": [[[0, 0], [0.5, 1], [1, 0]]], "w_rel": 0.2}
        cpts = max(crest["outers"], key=len)
        def prof(u):  # top envelope of the crest outline at u (0..1 across its width)
            best = 0.0
            for i in range(len(cpts)):
                (x1, y1), (x2, y2) = cpts[i], cpts[(i + 1) % len(cpts)]
                if (x1 - u) * (x2 - u) <= 0 and x1 != x2:
                    best = max(best, y1 + (y2 - y1) * (u - x1) / (x2 - x1))
            return best
        hw = min(crest["w_rel"] / max(rmed, 0.3), gap * 0.75)  # half angular width of one crest
        alt = "+" in spec.get("count", "")  # "6 large + 6 small": every other crest at 60 %
        peaks.sort()
        big = {pa: (1.0 if not alt else (1.0 if pr >= sorted(q for _, q in peaks)[len(peaks) // 2] else 0.6)) for pa, pr in peaks}
        def hgt(a):
            h = bh
            for pa, pr in peaks:
                d = dang(a, pa)
                if d < hw:
                    sc = big[pa]
                    h = max(h, bh + prof(0.5 + (a - pa + math.pi) % (2 * math.pi) / (2 * hw) - math.pi / (2 * hw)) * (H - bh) * sc)
            return h
        R0, R1 = 0.02, 1.6
        angs = set()
        for pa, _ in peaks:
            for j in range(-6, 7):
                angs.add(round((pa + hw * j / 6) % (2 * math.pi), 4))
        angs |= {round(2 * math.pi * i / 48, 4) for i in range(48)}
        angs = sorted(angs)
        N = len(angs)
        bm = bmesh.new()
        rows = []
        for i in range(N):
            a = angs[i]
            c_, s_, h = math.cos(a), math.sin(a), hgt(a)
            rows.append([bm.verts.new((r * c_ * W / 2, r * s_ * D / 2, z)) for r, z in ((R0, -0.05), (R1, -0.05), (R1, h), (R0, h))])
        cb, ct = bm.verts.new((0, 0, -0.05)), bm.verts.new((0, 0, bh))
        for i in range(N):
            A, B = rows[i], rows[(i + 1) % N]
            for k in range(3):  # bottom, outer wall, top (the inner wall is replaced by the two centre fans)
                bm.faces.new((A[k], A[k + 1], B[k + 1], B[k]))
            bm.faces.new((A[0], B[0], cb))
            bm.faces.new((A[3], ct, B[3]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        fme = bpy.data.meshes.new(name + "_fence")
        bm.to_mesh(fme)
        bm.free()
        fence = bpy.data.objects.new(name + "_fence", fme)
        bpy.context.scene.collection.objects.link(fence)
        ob = prism(name, top, W, D, 2 * H + 0.2, "top")
        intersect(ob, fence)
        return ob, finish(ob, name)
    if mode == "crown":
        import re
        cr, rd = tr["crown"], tr["radial"]
        nums = [int(x) for x in re.findall(r"\d+", spec.get("count", "12"))]
        count = max(3, sum(nums[:2]) if "+" in spec.get("count", "") else (nums[0] if nums else 12))
        alt = "+" in spec.get("count", "")  # "6 large + 6 small": every other crest at 60 %
        n = 16  # faceted low-poly band (house style), not a smooth 96-side cylinder
        rin = sorted(r for r in rd["rin"] if r > 0)
        rout = sorted(r for r in rd["rout"] if r > 0)
        ri, ro = rin[len(rin) // 2], rout[len(rout) // 2]  # median ring (the drawn oval's spikes are crests, not band)
        ri = min(ri, ro - 0.08)
        bh = max(cr.get("wall_h", cr["band_h"]), 0.08) * H
        bm = bmesh.new()
        ring = []
        for i in range(n):
            a = 2 * math.pi * i / n
            c_, s_ = math.cos(a), math.sin(a)
            ring.append([bm.verts.new((r * c_ * W / 2, r * s_ * D / 2, z)) for r, z in ((ri, 0), (ro, 0), (ro, bh), (ri, bh))])
        for i in range(n):
            A, B = ring[i], ring[(i + 1) % n]
            for k in range(4):
                bm.faces.new((A[k], A[(k + 1) % 4], B[(k + 1) % 4], B[k]))
        me = bpy.data.meshes.new(name)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me)
        bm.free()
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        if cr["crest"]:
            cw, ch = cr["crest"]["w_rel"] * W, cr["crest"]["h_rel"] * H
            cap = 1.15 * math.pi * (ri + ro) / 2 * W / count  # neighbours just overlap, never pile into each other
            if cw > cap:  # keep the crest's look: shrink its height too (thin needles otherwise)
                ch *= (cap / cw) ** 0.6
                cw = cap
            thick = max((ro - ri) * W / 2 * 0.7, 0.05)
            rm = (ri + ro) / 2
            parts = [ob]
            for k in range(count):
                a = 2 * math.pi * (k + 0.5) / count
                sc = 0.6 if (alt and k % 2) else 1.0
                p = prism(f"{name}_c{k}", cr["crest"], cw * sc, ch * sc, max(thick, cw * 0.3), "side", blade=True)  # face in XZ, thickness along Y
                for v in p.data.vertices:  # base 15 % of the crest below the band top (no coincident faces)
                    v.co.z += ch * sc / 2 - 0.15 * ch * sc
                p.rotation_euler = (math.radians(spec.get("lean", LEAN)), 0, a + math.pi / 2)  # lean out: the sheet's top view shows crests pointing outward
                p.location = (rm * math.cos(a) * W / 2, rm * math.sin(a) * D / 2, bh)
                parts.append(p)
            bpy.ops.object.select_all(action="DESELECT")
            for p in parts:
                p.select_set(True)
            bpy.context.view_layer.objects.active = ob
            bpy.ops.object.transform_apply(location=True, rotation=True)
            bpy.ops.object.join()
            ob = bpy.context.view_layer.objects.active
        return ob, finish(ob, name)
    if mode == "radial":  # (tried, rejected by the look check: mushy crests) a crown: top-view ring, side-view crest heights all the way round
        rd = tr["radial"]
        n = len(rd["h"])
        bm = bmesh.new()
        ring = []
        for i in range(n):
            a = 2 * math.pi * i / n
            ri, ro, hh = rd["rin"][i], rd["rout"][i], max(rd["h"][i], 0.02)
            if ro <= 0:  # a gap in the top view (the aura's opening): a thin sliver keeps the mesh closed
                ri, ro, hh = 0.98, 1.0, 0.02
            ri = min(ri, ro - 0.04)
            c, s_ = math.cos(a), math.sin(a)
            ring.append([bm.verts.new((r * c * W / 2, r * s_ * D / 2, z)) for r, z in ((ri, 0), (ro, 0), (ro, hh * H), (ri, hh * H))])
        for i in range(n):
            A, B = ring[i], ring[(i + 1) % n]
            for k in range(4):
                bm.faces.new((A[k], A[(k + 1) % 4], B[(k + 1) % 4], B[k]))
        me = bpy.data.meshes.new(name)
        bm.normal_update()
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me)
        bm.free()
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob, finish(ob, name)
    if mode == "flat":
        ob = prism(name, top, W, D, max(H, 0.04), "top")
        # (gate) the sheet's side view is a thin lens: shrink the top face toward the centre
        zmax = max(v.co.z for v in ob.data.vertices)
        for v in ob.data.vertices:
            if v.co.z > zmax - 1e-5:
                v.co.x *= 0.9
                v.co.y *= 0.9
        return ob, finish(ob, name)
    if mode == "upright":  # one view is its face (W x H), thickness D, standing up and facing -Y
        ob = prism(name, tr[spec.get("face", "top")], W, H, max(D, 0.04), "top")
        ob.rotation_euler = (math.pi / 2, 0, 0)
        bpy.context.view_layer.objects.active = ob
        ob.select_set(True)
        bpy.ops.object.transform_apply(rotation=True)
        ob.select_set(False)
        return ob, finish(ob, name)
    big = 4 * max(W, D, H)
    a = prism(name, top, W, D, big, "top")
    b = prism(name + "_s", side, W, H, big, "side")
    intersect(a, b)
    f = prism(name + "_f", side, D, H, big, "front")  # front view = the side view, fitted to the top's depth
    intersect(a, f)
    # sit the side view's base at z=0 before centring (finish centres anyway)
    return a, finish(a, name)


def render_views(ob, path_top, path_side):
    print("GATE", ob.name, ob.type, len(ob.data.polygons), tuple(round(x, 2) for x in ob.dimensions), ob.hide_render, ob.users_collection[0].name)
    """orthographic white silhouette on magenta, framing the object's box (for the gate)"""
    scn = bpy.context.scene
    scn.render.engine = "BLENDER_WORKBENCH"
    scn.display.shading.light = "FLAT"
    scn.display.shading.color_type = "SINGLE"
    scn.display.shading.single_color = (1, 1, 1)
    scn.display.shading.background_type = "VIEWPORT"
    scn.display.shading.background_color = (1, 0, 1)
    scn.world = scn.world or bpy.data.worlds.new("w")
    scn.world.color = (1, 0, 1)
    scn.render.film_transparent = False
    scn.view_settings.view_transform = "Standard"
    scn.render.resolution_x = scn.render.resolution_y = 256
    cam = bpy.data.objects.get("GateCam") or bpy.data.objects.new("GateCam", bpy.data.cameras.new("GateCam"))
    if cam.name not in scn.collection.objects:
        scn.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = 2.2
    cam.data.clip_start, cam.data.clip_end = 0.01, 100
    scn.camera = cam
    for o in scn.objects:
        if o.type == "MESH":
            o.hide_render = o != ob
    upright = UPRIGHT.get(ob.name, False)  # its sheet TOP view is its face (seen from -Y), its SIDE view the edge (from +X)
    if upright:
        cam.location, cam.rotation_euler = (0, -10, 0), (math.pi / 2, 0, 0)
    else:
        cam.location, cam.rotation_euler = (0, 0, 10), (0, 0, 0)
    scn.render.filepath = path_top
    bpy.ops.render.render(write_still=True)
    if upright:
        cam.location, cam.rotation_euler = (10, 0, 0), (math.pi / 2, 0, math.pi / 2)
    else:
        cam.location, cam.rotation_euler = (0, -10, 0), (math.pi / 2, 0, 0)
    scn.render.filepath = path_side
    bpy.ops.render.render(write_still=True)


def main():
    clear()
    report = {}
    os.makedirs(os.path.join(HERE, "gate", "v4"), exist_ok=True)
    built = []
    for key in SETS:
        tr = json.load(open(os.path.join(HERE, "sheet", f"trace_{key}.json")))
        spec = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))[key]
        setname = key.capitalize()
        for piece, views in tr.items():
            UPRIGHT[f"{setname}_{piece}"] = spec[piece].get("build") == "upright"
            ob, (tris, size) = build_piece(setname, piece, views, spec[piece])
            report[ob.name] = {"tris": tris, "size": size}
            built.append(ob)
            g = os.path.join(HERE, "gate", "v4", f"{key}_{piece}")
            ob.location = (0, 0, 0)
            render_views(ob, g + "_top.png", g + "_side.png")
    for o in bpy.context.scene.objects:
        o.hide_render = False
        o.select_set(o.type == "MESH")
    for i, ob in enumerate(built):  # lay them out so the glb is readable; LiftFX clones by name
        ob.location = ((i % 6) * 3, (i // 6) * 3, 0)
    os.makedirs(os.path.join(HERE, "mesh"), exist_ok=True)
    tag = "_".join(SETS)
    bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "mesh", f"LiftFXSets_v4_{tag}.glb"), use_selection=True,
                              export_apply=True, export_yup=True)
    json.dump(report, open(os.path.join(HERE, "gate", "v4", f"report_{tag}.json"), "w"), indent=1)
    print("V4", json.dumps(report))


main()
