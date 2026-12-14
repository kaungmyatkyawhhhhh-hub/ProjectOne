# Wire kit v2 for Fix a Bot, built FROM THE SHEET (owner, 14 Dec: "for modeling, always use the skill
# roblox-3d-model-from-sheet ... redo ur wire model with the skill"). v1 (build_wirekit.py) invented its
# shapes in code; this one reads them:
#   sheet_exploded_v1.png (ChatGPT exploded sheet, Gemini image limit was used up)
#   trace.json  (trace.py: per-row outline of every part = the lathe profiles; jack radii from the top view)
#   build_spec.json (sizes in studs, scale per group, stack order)
# Low-poly props (many copies on screen): 10-sided lathes, alternate rings staggered half a step,
# flat shading; the cable segment is smooth (a rope of many short pieces).
# Blender Z = Roblox Y. One object per tintable part:
#   PlugBoot (wire colour), PlugRelief (dark rubber), PlugPin (steel)  - origin = boot bottom, +Z up
#   JackMetal (washer + hex nut, steel), JackCollar (wire colour), JackHole (black insert) - origin = panel face
#   Grommet (black rubber ring, axis Z), CableSeg (unit tube along X)
import bpy, bmesh, math, os, json
HERE = os.path.dirname(os.path.abspath(__file__))
T = json.load(open(os.path.join(HERE, "trace.json")))
S = json.load(open(os.path.join(HERE, "build_spec.json")))
bpy.ops.wm.read_factory_settings(use_empty=True)
N = S["sides"]

def rdp(pts, eps):
    if len(pts) < 3: return pts
    a, b = pts[0], pts[-1]
    def d(p):
        (x1, y1), (x2, y2), (x0, y0) = a, b, p
        den = math.hypot(x2 - x1, y2 - y1) or 1e-9
        return abs((y2 - y1) * x0 - (x2 - x1) * y0 + x2 * y1 - y2 * x1) / den
    i, m = max(((i, d(p)) for i, p in enumerate(pts[1:-1], 1)), key=lambda t: t[1])
    if m > eps: return rdp(pts[:i + 1], eps)[:-1] + rdp(pts[i:], eps)
    return [a, b]

def profile(name, trim_top, trim_bot, scale, y0):
    """traced rows -> [(z, r)] bottom to top; z = (y0 - row) * scale. Ends whose width drops because the
    drawing shows the rim ellipse are trimmed (trim_* rows)."""
    rows = T[name]["rows"][trim_top: len(T[name]["rows"]) - trim_bot]
    pts = []
    for y, a, b in rows:
        hw = (b - a + 1) / 2
        pts.append(((y0 - y) * scale, hw / math.cos(math.pi / N / 2) * scale))  # mean of flats/corners
    pts.reverse()
    pts = rdp(pts, S["rdp_px"] * scale)
    # the drawing shows each flat end as a thin ellipse; its centre line is the real end: extend the end
    # rings half the trimmed rows at the same radius
    if trim_bot: pts.insert(0, (pts[0][0] - trim_bot * 0.5 * scale, pts[0][1]))
    if trim_top: pts.append((pts[-1][0] + trim_top * 0.5 * scale, pts[-1][1]))
    return pts

def lathe(name, prof, cap_bot=True, cap_top=True, apex_bot=False, apex_top=False, stagger=True):
    bm = bmesh.new()
    rings = []
    for k, (z, r) in enumerate(prof):
        off = (math.pi / N) * (k % 2) if stagger else 0
        rings.append([bm.verts.new((r * math.cos(2 * math.pi * i / N + off), r * math.sin(2 * math.pi * i / N + off), z)) for i in range(N)])
    for k in range(len(rings) - 1):
        A, B = rings[k], rings[k + 1]
        odd = stagger and (k % 2 == 0)
        for i in range(N):
            j = (i + 1) % N
            if odd:   # B is turned +half step: triangles
                bm.faces.new((A[i], A[j], B[i])); bm.faces.new((A[j], B[j], B[i]))
            elif stagger:
                bm.faces.new((A[i], A[j], B[j])); bm.faces.new((A[i], B[j], B[i]))
            else:
                bm.faces.new((A[i], A[j], B[j], B[i]))
    def cap(ring, z, apex, up):
        if apex:
            c = bm.verts.new((0, 0, z))
            for i in range(N):
                j = (i + 1) % N
                bm.faces.new((ring[i], ring[j], c) if up else (ring[j], ring[i], c))
        else:
            bm.faces.new(ring if up else list(reversed(ring)))
    if cap_bot: cap(rings[0], prof[0][0] - (0.012 if apex_bot else 0), apex_bot, False)
    if cap_top: cap(rings[-1], prof[-1][0] + (0.012 if apex_top else 0), apex_top, True)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    return ob

def ring_solid(name, prof_out, prof_in, sides=None):
    """closed annulus: outer wall up, top, inner wall down, bottom. prof_* = [(z, r)] bottom->top, same z ends."""
    n = sides or N
    bm = bmesh.new()
    loop = [(z, r) for z, r in prof_out] + [(z, r) for z, r in reversed(prof_in)]
    rings = [[bm.verts.new((r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n), z)) for i in range(n)] for z, r in loop]
    for k in range(len(rings)):
        A, B = rings[k], rings[(k + 1) % len(rings)]
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((A[i], A[j], B[j], B[i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    return ob

def hexprism(name, flats, z0, z1):
    rc = flats / 2 / math.cos(math.pi / 6)
    bm = bmesh.new()
    lo = [bm.verts.new((rc * math.cos(math.pi / 3 * i), rc * math.sin(math.pi / 3 * i), z0)) for i in range(6)]
    hi = [bm.verts.new((v.co.x, v.co.y, z1)) for v in lo]
    bm.faces.new(list(reversed(lo))); bm.faces.new(hi)
    for i in range(6):
        j = (i + 1) % 6
        bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    # chamfer look: bevel the top edges a little (a real nut's 30-degree chamfer)
    top = [e for e in bm.edges if all(v.co.z > z1 - 1e-6 for v in e.verts)]
    bmesh.ops.bevel(bm, geom=top, offset=S["jack"]["nut_chamfer"], segments=1, affect="EDGES", profile=0.5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    return ob

def join(name, obs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    if len(obs) > 1: bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    ob.name = ob.data.name = name
    return ob

def mat(ob, hexcol):
    m = bpy.data.materials.new(ob.name)
    h = hexcol.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    m.diffuse_color = (c[0] ** 2.2, c[1] ** 2.2, c[2] ** 2.2, 1); m["hex"] = hexcol
    ob.data.materials.append(m)

P = S["plug"]; sp = P["stud_per_px"]
# boot: bottom of its lip at z=0
bt = P["boot"]; boot_rows = T["PlugBoot"]["rows"]
boot_bot_px = boot_rows[-1 - bt["trim_bot"]][0]
boot = lathe("PlugBoot", profile("PlugBoot", bt["trim_top"], bt["trim_bot"], sp, boot_bot_px))
boot_h = boot.dimensions.z
# strain relief sits into the boot top
sr = P["relief"]; sr_rows = T["StrainRelief"]["rows"]
sr_bot_px = sr_rows[-1 - sr["trim_bot"]][0]
relief = lathe("PlugRelief", profile("StrainRelief", sr["trim_top"], sr["trim_bot"], sp, sr_bot_px))
relief.location.z = boot_h - sr["sink"]
# pin: collar top meets the boot bottom, shank goes up inside the boot, rounded tip closes on an apex
pn = P["pin"]
pin = lathe("PlugPin", profile("PlugPin", pn["trim_top"], 0, sp, pn["collar_top_px"]), apex_bot=True)
# jack
J = S["jack"]
washer = ring_solid("Washer", [(0, J["washer_od"] / 2), (J["washer_t"], J["washer_od"] / 2)],
                    [(0, J["washer_id"] / 2), (J["washer_t"], J["washer_id"] / 2)], 12)
nut = hexprism("Nut", J["nut_flats"], J["washer_t"], J["washer_t"] + J["nut_t"])
jack_metal = join("JackMetal", [washer, nut])
z0 = J["washer_t"] + J["nut_t"] - 0.005
co, ci, ch, rb = J["collar_od"] / 2, J["collar_id"] / 2, J["collar_h"], J["collar_round"]
collar = ring_solid("JackCollar",
    [(z0, co), (z0 + ch - rb, co), (z0 + ch - rb * 0.3, co - rb * 0.55), (z0 + ch, co - rb)],
    [(z0, ci), (z0 + ch - rb * 0.4, ci), (z0 + ch, ci + rb * 0.4)], 12)
mat(collar, "#E8382F")
ins_top = z0 + ch - J["insert_recess"]
hole = ring_solid("JackHole", [(z0, ci + 0.004), (ins_top, ci + 0.004)],
                  [(ins_top - J["hole_depth"], J["hole_d"] / 2), (ins_top, J["hole_d"] / 2)], 12)
# floor of the hole
fl = lathe("HoleFloor", [(ins_top - J["hole_depth"] - 0.03, J["hole_d"] / 2 + 0.002), (ins_top - J["hole_depth"] + 0.002, J["hole_d"] / 2 + 0.002)], stagger=False)
jack_hole = join("JackHole", [hole, fl])
# grommet: rounded rubber ring (section = 8-gon), axis Z, front face at +Z
G = S["grommet"]
R, rs = (G["od"] + G["id"]) / 4, (G["od"] - G["id"]) / 4
gb = bmesh.new(); M = 14; K = 8
rings = []
for a in range(M):
    th = 2 * math.pi * a / M
    rings.append([gb.verts.new(((R + rs * math.cos(2 * math.pi * k / K)) * math.cos(th),
                                (R + rs * math.cos(2 * math.pi * k / K)) * math.sin(th),
                                G["t"] / 2 * math.sin(2 * math.pi * k / K))) for k in range(K)])
for a in range(M):
    A, B = rings[a], rings[(a + 1) % M]
    for k in range(K):
        l = (k + 1) % K
        gb.faces.new((A[k], B[k], B[l], A[l]))
bmesh.ops.recalc_face_normals(gb, faces=gb.faces)
me = bpy.data.meshes.new("Grommet"); gb.to_mesh(me); gb.free()
grommet = bpy.data.objects.new("Grommet", me); bpy.context.scene.collection.objects.link(grommet)
# cable segment: smooth unit tube along X (the rope scales it)
cb = bmesh.new(); n = S["cable"]["sides"]
lo = [cb.verts.new((-0.5, 0.5 * math.cos(2 * math.pi * i / n), 0.5 * math.sin(2 * math.pi * i / n))) for i in range(n)]
hi = [cb.verts.new((0.5, v.co.y, v.co.z)) for v in lo]
cb.faces.new(lo); cb.faces.new(list(reversed(hi)))
for i in range(n):
    j = (i + 1) % n
    cb.faces.new((lo[i], lo[j], hi[j], hi[i]))
bmesh.ops.recalc_face_normals(cb, faces=cb.faces)
me = bpy.data.meshes.new("CableSeg"); cb.to_mesh(me); cb.free()
cable = bpy.data.objects.new("CableSeg", me); bpy.context.scene.collection.objects.link(cable)
for p in cable.data.polygons: p.use_smooth = len(p.vertices) == 4

COL = {"PlugBoot": "#E8382F", "PlugRelief": "#2A2D33", "PlugPin": "#C9CED6", "JackMetal": "#B8BEC7",
       "JackHole": "#141518", "Grommet": "#22252A", "CableSeg": "#E8382F"}
for o in (boot, relief, pin, jack_metal, jack_hole, grommet, cable):
    mat(o, COL[o.name])
order = [boot, relief, pin, jack_metal, collar, jack_hole, grommet, cable]
report = {}
for o in order:
    bpy.context.view_layer.update()
    ws = [o.matrix_world @ v.co for v in o.data.vertices]
    mn = [min(v[i] for v in ws) for i in range(3)]; mx = [max(v[i] for v in ws) for i in range(3)]
    report[o.name] = {"tris": sum(len(p.vertices) - 2 for p in o.data.polygons),
                      "size": [round(mx[i] - mn[i], 4) for i in range(3)],
                      "centre_z": round((mx[2] + mn[2]) / 2, 4), "min_z": round(mn[2], 4), "max_z": round(mx[2], 4)}
report["_total_tris"] = sum(v["tris"] for v in report.values())
report["_plug_top_z"] = round(relief.location.z + relief.dimensions.z, 4)
json.dump(report, open(os.path.join(HERE, "build_report_v2.json"), "w"), indent=1)
print("REPORT", json.dumps(report))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "wirekit_v2.blend"))
# dump tris for the gate (assembled positions), then spread out for the import
D = {}
for o in order:
    me = o.data; me.calc_loop_triangles()
    D[o.name] = {"hex": me.materials[0]["hex"], "v": [list(o.matrix_world @ v.co) for v in me.vertices],
                 "t": [list(t.vertices) for t in me.loop_triangles]}
json.dump(D, open(os.path.join(HERE, "tris_v2.json"), "w"))
for i, o in enumerate(order):
    o.location.x += i * 1.5
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "wirekit_v2.glb"), export_format="GLB", export_apply=True)
print("DONE")
