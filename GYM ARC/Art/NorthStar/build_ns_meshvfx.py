# GYM ARC NORTH STAR mesh VFX (7 Dec 2026). Owner, on the lift VFX: "these vfx made in blender (the lifting vfx) was so
# good, i rate it the best one in game rn" -> North Star is rebuilt the SAME way: every layer is a low-poly Blender MESH
# (no sprite cards), tinted Neon / ForceField in Roblox, animated by the sheet's timing keys.
# Skill roblox-3d-model-from-sheet:
#   sheet   sheet/northstar_meshvfx_sheet_chatgpt.png (ChatGPT; Gemini errored 3x), refs: the liked lift meshes + sheet
#   spec    sheet/meshvfx_build_spec.json (sizes in studs, counts, colours, timing; 3,624 tri budget, hard limit 4,000)
# Export: mesh/NorthStarMeshVFX.fbx (one object per piece, names = Roblox MeshPart names), same FBX settings as lift_vfx.py.
# Axes: built Blender Z-up; in Roblox Blender X -> X, Z -> Y, Y -> -Z. Shell openings face Blender +Y (Roblox forward -Z).
import bpy, bmesh, math, json, os, random
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, "sheet", "meshvfx_build_spec.json"), encoding="utf-8"))["pieces"]
os.makedirs(os.path.join(HERE, "mesh"), exist_ok=True)
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
random.seed(7122026)
sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)

def new_obj(name, bm):
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob)
    return ob

def V(bm, p): return bm.verts.new(p)

def star4(bm, centre, a, b, n, r_long, r_short, r_valley, depth):
    """a 4-point star in the plane (a, b) with normal n: 4 tips (long on a, short on b), 4 valleys, a raised point both sides"""
    c = Vector(centre); a, b, n = Vector(a).normalized(), Vector(b).normalized(), Vector(n).normalized()
    ring = []
    for i in range(8):
        ang = math.pi / 4 * i
        r = (r_long if i % 4 == 0 else r_short) if i % 2 == 0 else r_valley
        ring.append(V(bm, c + (a * math.cos(ang) + b * math.sin(ang)) * r))
    f, k = V(bm, c + n * depth / 2), V(bm, c - n * depth / 2)
    for i in range(8):
        j = (i + 1) % 8
        bm.faces.new((f, ring[i], ring[j])); bm.faces.new((k, ring[j], ring[i]))

def diamond_tube(bm, pts, widths, depths, side_dirs, up_dirs, ridge=1.0, close=True):
    """a tapered 4-sided crystal blade along pts: cross-section (+side w/2, +up d/2*ridge, -side w/2, -up d/2)"""
    rings = []
    for p, w, d, s, u in zip(pts, widths, depths, side_dirs, up_dirs):
        p = Vector(p); s = Vector(s).normalized(); u = Vector(u).normalized()
        rings.append([V(bm, p + s * w / 2), V(bm, p + u * d / 2 * ridge), V(bm, p - s * w / 2), V(bm, p - u * d / 2)])
    for i in range(len(rings) - 1):
        A, B = rings[i], rings[i + 1]
        for k in range(4):
            bm.faces.new((A[k], A[(k + 1) % 4], B[(k + 1) % 4], B[k]))
    if close:
        bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    return rings

def ring_mesh(name, R, width, height, seg=48, crest=None, lower=0.45):
    """a crested ring (diamond cross-section) in the XY plane; crest(a) -> (extra outer radius, extra height)"""
    bm = bmesh.new(); rings = []
    for i in range(seg):
        a = 2 * math.pi * i / seg
        eo, eh = crest(a) if crest else (0, 0)
        c, s = math.cos(a), math.sin(a)
        prof = [(R - width / 2, 0), (R + eo * 0.35, height / 2 + eh), (R + width / 2 + eo, 0), (R, -height / 2 * lower)]
        rings.append([V(bm, (c * r, s * r, z)) for r, z in prof])
    for i in range(seg):
        A, B = rings[i], rings[(i + 1) % seg]
        for k in range(4):
            bm.faces.new((A[k], B[k], B[(k + 1) % 4], A[(k + 1) % 4]))
    return bm

objs = []
# ---------------------------------------------------------------- STAR B: the SUN (core + 12 curled flame rays)
g = SPEC["STAR_B"]["geometry"]
bm = bmesh.new()
bmesh.ops.create_icosphere(bm, subdivisions=2, radius=g["core_diameter_studs"] / 2)
for v in bm.verts: v.co.z *= g["core_depth_studs"] / g["core_diameter_studs"]
objs.append(new_obj("NS_SunCore", bm))
bm = bmesh.new()
for i in range(g["ray_count"]):
    th = math.radians(g["ray_spacing_deg"] * i)
    n = 6
    pts, ws, ds, sd, ud = [], [], [], [], []
    for k in range(n):
        t = k / (n - 1)
        # S-curled flame ray: bends 22 deg clockwise by the tip with a small counter-wave near the base (the sheet's rays)
        off = -math.radians(g["ray_tip_angular_offset_deg"]) * (t ** 1.6) + math.radians(7) * math.sin(math.pi * t)
        r = g["ray_start_radius_studs"] + (g["ray_tip_radius_studs"] - g["ray_start_radius_studs"]) * t
        a = th + off
        p = Vector((math.cos(a) * r, math.sin(a) * r, 0))
        pts.append(p)
        w = g["ray_base_width_studs"] + (g["ray_max_width_studs"] - g["ray_base_width_studs"]) * math.sin(math.pi * min(1, t / 0.5) / 2) if t < 0.25 else \
            g["ray_max_width_studs"] + (g["ray_tip_width_studs"] - g["ray_max_width_studs"]) * ((t - 0.25) / 0.75) ** 0.9
        ws.append(w); ds.append(g["ray_depth_studs"] * (1 - 0.7 * t) + 0.01)
    for k in range(n):
        tan = (pts[min(k + 1, n - 1)] - pts[max(k - 1, 0)]).normalized()
        sd.append(Vector((-tan.y, tan.x, 0))); ud.append(Vector((0, 0, 1)))
    diamond_tube(bm, pts, ws, ds, sd, ud, ridge=1.3)
objs.append(new_obj("NS_SunRays", bm))

# ---------------------------------------------------------------- ORBIT PATH: crested ring + 8 mounted stars (vertical, facing out)
g = SPEC["ORBIT_PATH"]["geometry"]
objs.append(new_obj("NS_PathRing", ring_mesh("NS_PathRing", g["centerline_radius_studs"], g["tube_width_studs"], g["tube_height_studs"], g["ring_segments"])))
bm = bmesh.new()
for i in range(g["mounted_star_count"]):
    a = math.radians(g["mounted_star_spacing_deg"] * i)
    out = Vector((math.cos(a), math.sin(a), 0)); tang = Vector((-math.sin(a), math.cos(a), 0))
    r = g["mounted_star_size_studs"][0] / 2
    star4(bm, out * g["centerline_radius_studs"], (0, 0, 1), tang, out, r, r * 0.8, r * g["mounted_star_valley_to_tip_radius_ratio"], g["mounted_star_size_studs"][2])
objs.append(new_obj("NS_PathStars", bm))

# ---------------------------------------------------------------- COMET TAIL: curved tapered crystal blade, head at the origin
g = SPEC["COMET_TAIL"]["geometry"]
bm = bmesh.new(); n = g["length_segments"] + 1
R, arc = g["arc_radius_studs"], math.radians(g["arc_deg"])
pts, ws, ds, sd, ud = [], [], [], [], []
for k in range(n):
    t = k / (n - 1); a = arc * t
    pts.append(Vector((-R * math.sin(a), R * (1 - math.cos(a)), 0)))   # leaves the head along -X, curving to +Y (inside)
    w = g["width_at_head_studs"] + (g["width_at_midpoint_studs"] - g["width_at_head_studs"]) * min(1, t / 0.5) if t <= 0.5 else \
        g["width_at_midpoint_studs"] + (g["width_at_tail_studs"] - g["width_at_midpoint_studs"]) * ((t - 0.5) / 0.5)
    ws.append(w); ds.append(g["depth_at_head_studs"] + (g["depth_at_tail_studs"] - g["depth_at_head_studs"]) * t)
for k in range(n):
    tan = (pts[min(k + 1, n - 1)] - pts[max(k - 1, 0)]).normalized()
    sd.append(Vector((0, 0, 1))); ud.append(Vector((-tan.y, tan.x, 0)))  # wide in Z (faces the orbit's normal), ridge in-plane
# (sheet: a flat blade seen from above the orbit) width along the orbit normal would hide it edge-on from the side, so the
# blade's width lies IN the orbit plane and its ridge stands up out of it
sd = [Vector((-((pts[min(k + 1, n - 1)] - pts[max(k - 1, 0)]).normalized()).y, ((pts[min(k + 1, n - 1)] - pts[max(k - 1, 0)]).normalized()).x, 0)) for k in range(n)]
ud = [Vector((0, 0, 1))] * n
diamond_tube(bm, pts, ws, ds, sd, ud, ridge=1.6)
objs.append(new_obj("NS_Tail", bm))

# ---------------------------------------------------------------- FLAME SHELLS: open-front crystal petals + star tongues
def petal(bm, phi, H, base_r, max_r, neck_r, half_w, lean_out, curl_in, thick, rows=7):
    """a curved crystal petal round the body at angle phi (front = +Y): bulb profile, leaning out, tip curling in"""
    cols = [-1, -0.5, 0, 0.5, 1]
    outer, inner = [], []
    for r_ in range(rows + 1):
        u = r_ / rows
        if u < 0.4: rad = base_r + (max_r - base_r) * math.sin(math.pi / 2 * u / 0.4)
        else: rad = neck_r + (max_r - neck_r) * math.cos(math.pi / 2 * (u - 0.4) / 0.6) ** 1.2
        rad += math.tan(math.radians(lean_out)) * H * u * 0.35 - math.sin(math.radians(curl_in)) * max(0, u - 0.7) / 0.3 * 0.45
        w = half_w * (1 - u) ** 0.75 + 0.004
        z = H * u
        orow, irow = [], []
        for c in cols:
            a = phi + c * w
            ridge = (1 - abs(c)) * 0.07 * (1 - u * 0.6)
            orow.append(V(bm, (math.cos(a) * (rad + ridge), math.sin(a) * (rad + ridge), z)))
            irow.append(V(bm, (math.cos(a) * (rad - thick), math.sin(a) * (rad - thick), z)))
        outer.append(orow); inner.append(irow)
    for r_ in range(rows):
        for c in range(len(cols) - 1):
            bm.faces.new((outer[r_][c], outer[r_][c + 1], outer[r_ + 1][c + 1], outer[r_ + 1][c]))
            bm.faces.new((inner[r_][c + 1], inner[r_][c], inner[r_ + 1][c], inner[r_ + 1][c + 1]))
        for c in (0, len(cols) - 1):
            bm.faces.new((outer[r_][c], outer[r_ + 1][c], inner[r_ + 1][c], inner[r_][c]) if c == 0 else
                         (outer[r_ + 1][c], outer[r_][c], inner[r_][c], inner[r_ + 1][c]))
    for c in range(len(cols) - 1):
        bm.faces.new((outer[0][c + 1], outer[0][c], inner[0][c], inner[0][c + 1]))
    tip = outer[rows][2].co.copy()
    return tip

def shell(name, g, phis, heights, leans, curls, centre_star, side_star):
    bm = bmesh.new(); bs = bmesh.new()
    tips = []
    for phi, H, lean, curl in zip(phis, heights, leans, curls):
        tips.append((petal(bm, phi, H, g["base_radius_studs"], g["maximum_radius_studs"], g["neck_radius_studs"],
                           math.radians(20 if H == max(heights) else 15), lean, curl, g["shell_wall_thickness_studs"]), phi, H == max(heights)))
    order = sorted(tips, key=lambda t: -t[0].z)[:g["star_tongue_count"]]
    for p, phi, main in order:
        out = Vector((math.cos(phi), math.sin(phi), 0))
        size = centre_star if main else side_star
        r = size[0] / 2
        star4(bs, p + Vector((0, 0, r * 0.7)), (0, 0, 1), Vector((-out.y, out.x, 0)), out, r, r * 0.78, r * 0.3, size[2])
    objs.append(new_obj(name, bm)); objs.append(new_obj(name + "Stars", bs))
back = -math.pi / 2  # the back (front = +Y)
g = SPEC["FLAME_SHELL_A"]["geometry"]
shell("NS_ShellA", g, [back, back - math.radians(70), back + math.radians(70)],
      [g["central_petal_height_studs"], g["left_petal_height_studs"], g["right_petal_height_studs"]],
      [g["central_petal_lean_deg"], g["side_petal_lean_outward_deg"], g["side_petal_lean_outward_deg"]],
      [0, g["side_petal_tip_curl_inward_deg"], g["side_petal_tip_curl_inward_deg"]], g["central_star_size_studs"], g["side_star_size_studs"])
g = SPEC["FLAME_SHELL_B"]["geometry"]
shell("NS_ShellB", g, [back + math.radians(d) for d in (-110, -55, 0, 55, 110)], g["petal_heights_studs_left_to_right"],
      [abs(x) for x in g["petal_lean_deg_left_to_right"]], g["petal_tip_curl_inward_deg"], g["central_star_size_studs"], g["side_star_size_studs"])

# ---------------------------------------------------------------- GROUND SIGIL: ring + 8 horizontal star nodes + 8 ticks
g = SPEC["GROUND_SIGIL"]["geometry"]
objs.append(new_obj("NS_SigilRing", ring_mesh("NS_SigilRing", g["centerline_radius_studs"], g["ring_radial_width_studs"], g["ring_height_studs"] * 2, g["ring_segments"], lower=0.1)))
bm = bmesh.new()
for i in range(g["star_node_count"]):
    a = math.radians(g["star_node_spacing_deg"] * i)
    out = Vector((math.cos(a), math.sin(a), 0)); tang = Vector((-math.sin(a), math.cos(a), 0))
    r = g["star_node_size_studs"][0] / 2
    star4(bm, out * g["centerline_radius_studs"] + Vector((0, 0, g["ring_height_studs"] * 0.9)), out, tang, (0, 0, 1), r, r * 0.8, r * g["star_node_valley_to_tip_radius_ratio"], g["star_node_size_studs"][1])
objs.append(new_obj("NS_SigilStars", bm))
bm = bmesh.new()
for i in range(g["tick_count"]):
    a = math.radians(g["tick_spacing_deg"] * i + 22.5)
    out = Vector((math.cos(a), math.sin(a), 0)); tang = Vector((-math.sin(a), math.cos(a), 0))
    pts = [out * g["tick_outer_radius_studs"], out * g["tick_inner_radius_studs"]]
    diamond_tube(bm, pts, [g["tick_width_studs"], 0.02], [g["tick_height_studs"] * 2, 0.02], [tang, tang], [(0, 0, 1), (0, 0, 1)], ridge=1.0)
objs.append(new_obj("NS_SigilTicks", bm))

# ---------------------------------------------------------------- COLLIDE BURST: crown ring (4 points), star shard, light blade, flash
sub = SPEC["COLLIDE_BURST"]["submeshes"]
g = sub["CROWN_SHOCK_RING"]["geometry"]
def crown(a):
    c = max(0.0, math.cos(2 * a)) ** 10      # 4 sharp crown points
    w = 0.5 + 0.5 * math.cos(8 * a)          # + 8 small crests between them (the sheet's wavy crown)
    return (g["crown_point_outer_radius_studs"] - g["centerline_radius_studs"] - g["tube_width_studs"] / 2) * c + 0.04 * w, g["crown_point_rise_studs"] * c + 0.04 * w
objs.append(new_obj("NS_CrownRing", ring_mesh("NS_CrownRing", g["centerline_radius_studs"], g["tube_width_studs"], g["tube_height_studs"], 64, crest=crown)))
g = sub["STAR_SHARDS"]["geometry"]
bm = bmesh.new()
star4(bm, (0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1), g["long_point_radius_studs"], g["short_point_radius_studs"], g["valley_radius_studs"], g["center_depth_studs"])
objs.append(new_obj("NS_Shard", bm))
g = sub["LIGHT_BLADES"]["geometry"]
bm = bmesh.new(); L = g["length_studs"]
zs = [-L / 2, -L / 2 + L * g["widest_point_along_length_ratio"], L / 2]
diamond_tube(bm, [(0, 0, z) for z in zs], [g["tip_width_studs"], g["maximum_width_studs"], g["tip_width_studs"]],
             [g["tip_width_studs"], g["maximum_depth_studs"], g["tip_width_studs"]], [(1, 0, 0)] * 3, [(0, 1, 0)] * 3)
objs.append(new_obj("NS_Blade", bm))
g = sub["COLLISION_FLASH"]["geometry"]
bm = bmesh.new()
for ax in [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]:
    ax = Vector(ax); side = Vector((0, 0, 1)) if abs(ax.z) < 0.5 else Vector((1, 0, 0)); up = ax.cross(side)
    diamond_tube(bm, [ax * 0.02, ax * g["core_radius_studs"], ax * g["tip_radius_studs"]], [0.2, 0.16, 0.01], [0.2, 0.16, 0.01], [side] * 3, [up] * 3)
objs.append(new_obj("NS_Flash", bm))

# ---------------------------------------------------------------- report, look render, export
tris = {o.name: len(o.data.polygons) for o in objs}
print("NSMESH tris", tris, "total", sum(tris.values()))
# a look render of every piece laid out (sheet compare), lit, on magenta like the sheet
for i, o in enumerate(objs): o.location.x = (i % 6) * 5.0 - 12.5; o.location.y = (i // 6) * -6.0 + 6
cols = {"NS_Sun": "#FFE999", "NS_Path": "#DDF5FF", "NS_Tail": "#A8E2FF", "NS_ShellA": "#A8E2FF", "NS_ShellB": "#82C8F4", "NS_Sigil": "#DDF5FF",
        "NS_Crown": "#FFE999", "NS_Shard": "#FFE999", "NS_Blade": "#A8E2FF", "NS_Flash": "#FFFFFF"}
def lin(h): return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1.0,)
for o in objs:
    hexc = next((v for k, v in cols.items() if o.name.startswith(k)), "#FFFFFF")
    if o.name.endswith("Stars") or o.name == "NS_SunCore": hexc = "#FFE999" if "Sigil" in o.name or "Shell" in o.name or "Path" in o.name else hexc
    m = bpy.data.materials.new(o.name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = lin(hexc)
    o.data.materials.append(m)
sc.render.engine = "BLENDER_EEVEE"
w = bpy.data.worlds.new("W"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.0, 0.6, 1); sc.world = w
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (0, -34, 22); cam.rotation_euler = (math.radians(58), 0, 0); cam.data.lens = 35
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); sc.collection.objects.link(sun); sun.rotation_euler = (0.7, 0.2, 0.4); sun.data.energy = 4
sc.render.resolution_x, sc.render.resolution_y = 1536, 1024
sc.render.filepath = os.path.join(HERE, "gate", "meshvfx_pieces.png")
bpy.ops.render.render(write_still=True)
for o in objs: o.location = (0, 0, 0); o.data.materials.clear()
bpy.ops.object.select_all(action="DESELECT")
for o in objs: o.select_set(True)
bpy.context.view_layer.objects.active = objs[0]
bpy.ops.export_scene.fbx(filepath=os.path.join(HERE, "mesh", "NorthStarMeshVFX.fbx"), use_selection=True, apply_unit_scale=True,
                         axis_forward="-Z", axis_up="Y", bake_anim=False, add_leaf_bones=False, mesh_smooth_type="FACE")

# ---------------------------------------------------------------- GATE: assembled on a stand-in avatar (sheet frames 0 + 2) + sun close-up
import copy
def emis_mat(name, hexc, strength=1.6, alpha=1.0):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear()
    em = nt.nodes.new("ShaderNodeEmission"); em.inputs[0].default_value = lin(hexc); em.inputs[1].default_value = strength
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    if alpha < 1:
        tr = nt.nodes.new("ShaderNodeBsdfTransparent"); mx = nt.nodes.new("ShaderNodeMixShader"); mx.inputs[0].default_value = alpha
        nt.links.new(tr.outputs[0], mx.inputs[1]); nt.links.new(em.outputs[0], mx.inputs[2]); nt.links.new(mx.outputs[0], out.inputs[0])
        m.blend_method = "BLEND"; m.shadow_method = "NONE"
    else:
        nt.links.new(em.outputs[0], out.inputs[0])
    return m
def solid_mat(name, hexc):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = lin(hexc)
    return m
def inst(src, loc=(0, 0, 0), rot=(0, 0, 0), scale=1.0, mat=None):
    o = bpy.data.objects.new(src.name + "_i", src.data.copy()); sc.collection.objects.link(o)
    o.location, o.rotation_euler, o.scale = loc, rot, (scale, scale, scale)
    o.data.materials.clear()
    if mat: o.data.materials.append(mat)
    return o
P = {o.name: o for o in objs}
for o in objs: o.hide_render = True
sc.eevee.use_bloom = True; sc.eevee.bloom_intensity = 0.25
w.node_tree.nodes["Background"].inputs[0].default_value = (0.03, 0.035, 0.07, 1)
avatar = solid_mat("av", "#4A3A44")
def block(loc, size):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc); o = bpy.context.active_object; o.scale = size; o.data.materials.append(avatar); return o
def scene(frame):
    for o in list(sc.objects):
        if o.name.endswith("_i") or o.name.startswith("Cube"): bpy.data.objects.remove(o, do_unlink=True)
    block((0, 0, 1.0), (0.9, 0.9, 2.0)); block((0, 0, 3.0), (2.0, 1.0, 2.0)); block((0, 0, 4.6), (1.2, 1.2, 1.2))
    ice, gold, white = "#A8E2FF", "#FFE999", "#FFFFFF"
    inst(P["NS_SigilRing"], (0, 0, 0.11), mat=emis_mat("sr", "#DDF5FF", 1.2, 0.75)); inst(P["NS_SigilStars"], (0, 0, 0.11), mat=emis_mat("ss", gold, 2.5))
    inst(P["NS_SigilTicks"], (0, 0, 0.11), mat=emis_mat("st", white, 2.0))
    inst(P["NS_ShellA"], (0, 0, 0), mat=emis_mat("sa", ice, 1.0, 0.35)); inst(P["NS_ShellAStars"], (0, 0, 0), mat=emis_mat("sas", gold, 2.5))
    inst(P["NS_ShellB"], (0, 0, 0), rot=(0, 0, math.radians(15)), mat=emis_mat("sb", "#82C8F4", 0.8, 0.22)); inst(P["NS_ShellBStars"], (0, 0, 0), rot=(0, 0, math.radians(15)), mat=emis_mat("sbs", gold, 2.5))
    pc = Vector((0, 0, 4.6 + 1.18)); tilt = math.radians(12)
    if frame == 0:
        inst(P["NS_PathRing"], pc, (tilt, 0, 0), mat=emis_mat("pr", "#DDF5FF", 1.6)); inst(P["NS_PathStars"], pc, (tilt, 0, 0), mat=emis_mat("ps", gold, 2.5))
        for ang, sun in ((math.radians(200), False), (math.radians(-20), True)):
            p = pc + Vector((math.cos(ang) * 1.4, math.sin(ang) * 1.4 * math.cos(tilt), math.sin(ang) * 1.4 * math.sin(tilt)))
            if sun:
                inst(P["NS_SunCore"], p, (math.radians(90), 0, 0), mat=emis_mat("sc", "#FFF6CC", 3.0)); inst(P["NS_SunRays"], p, (math.radians(90), 0, 0), mat=emis_mat("sr2", gold, 1.8))
            else:
                inst(P["NS_Shard"], p, (math.radians(90), 0, math.radians(45)), 2.4, emis_mat("sa_", ice, 2.0))
            # tail: head at the star, curving back along the orbit
            tang = Vector((-math.sin(ang), math.cos(ang), 0))
            inst(P["NS_Tail"], p, (tilt, 0, ang + math.pi / 2 + (math.pi if sun else 0)), mat=emis_mat("tl", ice if not sun else gold, 1.6, 0.85))
    else:
        cc = Vector((0, 0, 3.6))
        inst(P["NS_CrownRing"], cc, mat=emis_mat("cr", gold, 2.2)); inst(P["NS_Flash"], pc, scale=1.6, mat=emis_mat("fl", white, 4.0))
        el = [25, -10, 18, -15, 25, -10, 18, -15]
        for i in range(8):
            a = math.radians(45 * i); e = math.radians(el[i]); r = 3.2
            inst(P["NS_Shard"], pc + Vector((math.cos(a) * math.cos(e) * r, math.sin(a) * math.cos(e) * r, math.sin(e) * r - 1.0)), (math.radians(90), 0, a + math.pi / 2), 1.0, emis_mat("sh", gold, 2.6))
        el2 = [55, 20, -15, -35, 15, 40, 55, 20, -15, -35, 15, 40]
        for i in range(12):
            a = math.radians(30 * i + 15); e = math.radians(el2[i]); r = 2.85
            d = Vector((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e)))
            o = inst(P["NS_Blade"], pc + d * r + Vector((0, 0, -1.0)), mat=emis_mat("bl", ice, 2.2))
            o.rotation_mode = "QUATERNION"; o.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d)
    cam.data.lens = 50; cam.location = (5.5, -13.5, 6.0)
    look = Vector((0, 0, 3.4)) - cam.location; cam.rotation_euler = look.to_track_quat("-Z", "Y").to_euler()
    sc.render.resolution_x, sc.render.resolution_y = 900, 1000
    sc.render.filepath = os.path.join(HERE, "gate", f"meshvfx_frame{frame}.png"); bpy.ops.render.render(write_still=True)
scene(0); scene(2)
for o in list(sc.objects):
    if o.name.endswith("_i") or o.name.startswith("Cube"): bpy.data.objects.remove(o, do_unlink=True)
inst(P["NS_SunCore"], (0, 0, 0), (math.radians(90), 0, 0), mat=solid_mat("c1", "#FFF6CC")); inst(P["NS_SunRays"], (0, 0, 0), (math.radians(90), 0, 0), mat=solid_mat("c2", "#FFD36A"))
inst(P["NS_Tail"], (2.4, 0, 0), (math.radians(90), 0, 0), mat=solid_mat("c3", "#A8E2FF"))
cam.location = (0.9, -6, 0); cam.rotation_euler = (math.radians(90), 0, 0); cam.data.lens = 50
sc.render.resolution_x, sc.render.resolution_y = 1200, 600
sc.render.filepath = os.path.join(HERE, "gate", "meshvfx_sun_tail.png"); bpy.ops.render.render(write_still=True)
print("NSMESH DONE")
