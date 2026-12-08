# Blender 3.6 headless: build the NorthStarBig VFX meshes from regions.json (fitted to the Gemini sheet),
# one object per colour region set, export mesh/NorthStarBig.glb + gate renders (front colour, top/side silhouettes).
# Plane: X = u (right), Z = v (up), thickness along Y (front face looks at -Y). glb -> Roblox: profile in XY, thickness on Z.
import bpy, bmesh, json, os, math
from mathutils import Vector, geometry
HERE = os.path.dirname(os.path.abspath(__file__))
R = json.load(open(os.path.join(HERE, "regions.json")))
COL = {"gold": (1.0, 0.831, 0.353), "red": (0.878, 0.149, 0.227), "white": (1, 1, 1), "ice": (0.659, 0.902, 1.0)}
# thickness from the sheet's top/side views where they disagree with the spec (sheet is the contract)
T_OVR = {"STAR_BLADE": 0.33, "VORTEX": 0.28}
NAME = {"STAR_BLADE": "Blade", "SHOCKWAVE_RING": "Ring", "VORTEX": "Vortex", "STAR_FLASH": "Flash", "SPARK_STREAK": "Spark"}

bpy.ops.wm.read_factory_settings(use_empty=True)
scn = bpy.context.scene

def hfun(piece, P):
    T = T_OVR.get(piece, P["T"]); rule = P["h"]
    if rule == "flat": return lambda u, v: T / 2
    if rule == "blade":
        u0, u1 = P["u0"], P["u1"]
        return lambda u, v: T / 2 * (0.3 + 0.7 * (u - u0) / (u1 - u0))
    if rule == "cone":
        Rr = P["R"]
        if piece == "SPARK_STREAK": return lambda u, v: T / 2 * (1 - 0.7 * min(1, abs(u) / Rr))
        return lambda u, v: T / 2 * (1 - 0.75 * min(1, math.hypot(u, v) / Rr))

def signed_area(loop):
    return sum(loop[i][0] * loop[(i + 1) % len(loop)][1] - loop[(i + 1) % len(loop)][0] * loop[i][1] for i in range(len(loop))) / 2

def mat(col):
    m = bpy.data.materials.get("M_" + col) or bpy.data.materials.new("M_" + col)
    m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    o = nt.nodes.new("ShaderNodeOutputMaterial"); e = nt.nodes.new("ShaderNodeEmission")
    e.inputs[0].default_value = (*COL[col], 1); e.inputs[1].default_value = 1.0
    nt.links.new(e.outputs[0], o.inputs[0]); return m

report = {}
for piece, P in R.items():
    h = hfun(piece, P)
    bycol = {}
    for r in P["regions"]:
        bycol.setdefault(r["col"], []).append(r)
    for col, regs in bycol.items():
        bm = bmesh.new()
        for r in regs:
            ext = r["ext"]; wext = r["wext"]
            if signed_area(ext) < 0: ext = ext[::-1]; wext = wext[::-1][1:] + wext[::-1][:1]
            holes, wh = [], []
            for hl, fl in zip(r["holes"], r["wholes"]):
                if signed_area(hl) > 0: hl = hl[::-1]; fl = fl[::-1][1:] + fl[::-1][:1]
                holes.append(hl); wh.append(fl)
            loops = [ext] + holes; flags = [wext] + wh
            pts = [p for L in loops for p in L]
            F = [bm.verts.new((u, -h(u, v), v)) for u, v in pts]
            B = [bm.verts.new((u, h(u, v), v)) for u, v in pts]
            tris = geometry.tessellate_polygon([[Vector((u, v, 0)) for u, v in L] for L in loops])
            for a, b, c in tris:
                pa, pb, pc = Vector((*pts[a], 0)), Vector((*pts[b], 0)), Vector((*pts[c], 0))
                ccw = ((pb - pa).cross(pc - pa)).z > 0
                tri = (a, b, c) if ccw else (a, c, b)
                bm.faces.new([F[i] for i in tri]); bm.faces.new([B[i] for i in tri[::-1]])
            off = 0
            for L, fl in zip(loops, flags):
                n = len(L)
                for i in range(n):
                    if not fl[i]: continue
                    a, b = off + i, off + (i + 1) % n
                    # CCW exterior / CW hole: outside is on the right of a->b; quad order gives that normal
                    bm.faces.new([F[b], F[a], B[a], B[b]])
                off += n
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
        me = bpy.data.meshes.new(f"NSB_{NAME[piece]}_{col}"); bm.to_mesh(me); bm.free()
        ob = bpy.data.objects.new(me.name, me); scn.collection.objects.link(ob)
        me.materials.append(mat(col))
        vs = [v.co for v in me.vertices]
        mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs))); mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
        c, sz = (mn + mx) / 2, mx - mn
        # glb / Roblox axes: X = X, Y = Blender Z, Z = -Blender Y
        report[me.name] = {"tris": sum(len(p.vertices) - 2 for p in me.polygons), "piece": NAME[piece],
                           "c": [round(c.x, 4), round(c.z, 4), round(-c.y, 4)], "size": [round(sz.x, 4), round(sz.z, 4), round(sz.y, 4)]}

os.makedirs(os.path.join(HERE, "mesh"), exist_ok=True); os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "mesh", "NorthStarBig.glb"), export_format="GLB", export_apply=True)

# gate renders: each piece alone, orthographic, flat emission on magenta
scn.render.engine = "BLENDER_EEVEE"; scn.render.film_transparent = False
w = bpy.data.worlds.new("W"); scn.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (1, 0, 1, 1)
scn.view_settings.view_transform = "Standard"
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scn.collection.objects.link(cam); scn.camera = cam
cam.data.type = "ORTHO"
VIEWS = {"front": ((0, -20, 0), (math.radians(90), 0, 0)), "top": ((0, 0, 20), (0, 0, 0)), "side": ((20, 0, 0), (math.radians(90), 0, math.radians(90)))}
for piece in R:
    obs = [o for o in scn.objects if o.name.startswith(f"NSB_{NAME[piece]}_")]
    for o in scn.objects:
        if o.type == "MESH": o.hide_render = o not in obs
    xs = [ (o.matrix_world @ Vector(c)) for o in obs for c in o.bound_box]
    mn = Vector((min(v.x for v in xs), min(v.y for v in xs), min(v.z for v in xs))); mx = Vector((max(v.x for v in xs), max(v.y for v in xs), max(v.z for v in xs)))
    ctr = (mn + mx) / 2; ext = mx - mn
    report[piece] = {"bbox": [round(ext.x, 3), round(ext.z, 3), round(ext.y, 3)]}
    for vn, (loc, rot) in VIEWS.items():
        if vn == "side" and piece not in ("STAR_BLADE",): pass
        cam.location = ctr + Vector(loc); cam.rotation_euler = rot
        span = {"front": max(ext.x, ext.z), "top": max(ext.x, ext.y), "side": max(ext.y, ext.z)}[vn]
        cam.data.ortho_scale = span * 1.15
        scn.render.resolution_x = scn.render.resolution_y = 512
        scn.render.filepath = os.path.join(HERE, "gate", f"r_{piece}_{vn}.png")
        bpy.ops.render.render(write_still=True)
json.dump(report, open(os.path.join(HERE, "gate", "build_report.json"), "w"), indent=1)
print("NSB_DONE", json.dumps(report))
