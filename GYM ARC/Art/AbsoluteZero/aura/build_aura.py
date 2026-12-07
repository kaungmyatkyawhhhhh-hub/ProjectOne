# ABSOLUTE ZERO aura meshes (8 Dec 2026, worker absolute-zero), from sheet/vfx_sheet_chatgpt.png (ChatGPT) measured by
# analyse_sheet.py -> sheet/landmarks.json, numbers in sheet/build_spec.json. Run:
#   "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --python build_aura.py
# Units = studs for a standard body (height 5, HRP at y 0: feet -3, head top +2). Blender Z = Roblox Y, Blender -Y = the
# body's FRONT (the shell is open there). Every piece is a closed solid at the glb origin, flat-shaded crystal facets,
# HIGH detail (owner: paid VFX is never low-poly paper). Pieces:
#   AZ_ShellA / AZ_ShellB   open-front crystal frost-flame shells (sheet panel 1): 9 / 7 curved tapered tongues on the back
#                           arc, heights from the measured front top-profile, side barbs; ForceField in game (faint)
#   AZ_ShardL/M/S + *Core    bevelled double-pointed ice shards (panel 2, w/h 0.42 / 0.46 / 0.50), 6 orbit the body
#   AZ_Sigil + AZ_SigilCore  thin raised ring with 8 crystal points (panel 4, hole 0.41 R), under the feet
#   AZ_PulseRing             thin toothed frost ring (panel 5 frame 2) that blasts out at chest height
import bpy, bmesh, math, json, os, random
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, 'sheet', 'build_spec.json')))
LM = json.load(open(os.path.join(HERE, 'sheet', 'landmarks.json')))
OUT = os.path.join(HERE, 'mesh'); os.makedirs(OUT, exist_ok=True)
rng = random.Random(11)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

def mat(name, hexc, emit=0.0, alpha=1.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    c = tuple((int(hexc[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5))
    bsdf.inputs['Base Color'].default_value = (*c, 1); bsdf.inputs['Roughness'].default_value = 0.15
    if emit: bsdf.inputs['Emission'].default_value = (*c, 1); bsdf.inputs['Emission Strength'].default_value = emit
    if alpha < 1: bsdf.inputs['Alpha'].default_value = alpha; m.blend_method = 'BLEND'
    return m
M_ICE, M_CORE, M_SHELL = mat('Ice', '#3FA9E8', 0.12, 0.88), mat('Core', '#8FE6FF', 1.2), mat('Shell', '#6FD3F7', 0.8, 0.35)

def finish(bm, name, m):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); scene.collection.objects.link(o); me.materials.append(m)
    return o

def bipyramid(bm, centre, axis, length, w, d, up_share=0.5, sides=6, side_vec=None):
    axis = axis.normalized()
    sv = (side_vec or (Vector((0, 0, 1)) if abs(axis.z) < 0.9 else Vector((1, 0, 0)))).cross(axis).normalized()
    dv = axis.cross(sv).normalized()
    mid = centre + axis * (length * (up_share - 0.5))
    ring = [bm.verts.new(mid + sv * math.cos(2 * math.pi * k / sides) * w / 2 + dv * math.sin(2 * math.pi * k / sides) * d / 2 / 0.866) for k in range(sides)]
    tip = bm.verts.new(mid + axis * length * (1 - up_share)); root = bm.verts.new(mid - axis * length * up_share)
    for k in range(sides):
        a, b = ring[k], ring[(k + 1) % sides]
        bm.faces.new((a, b, tip)); bm.faces.new((b, a, root))

# ------------------------------------------------------------------ shells: the sheet's front outline (shell_contour.py) as a
# crystal slab (bevelled rim + raised ridge, both faces), then wrapped round the body: x -> angle on a cylinder (front
# projection stays exact), depth behind the body by cos(angle), top swept back like the sheet's side view.
CT = json.load(open(os.path.join(HERE, 'sheet', 'shell_contours.json')))
def shell(name, S, m):
    bm = bmesh.new(); k = S['scale']
    pts = max(CT['front'], key=lambda p: len(p['pts']))['pts']
    vs = [bm.verts.new((x * k, 0, z * k)) for x, z in pts]
    face = bm.faces.new(vs)
    ext = bmesh.ops.extrude_face_region(bm, geom=[face])
    top = [e for e in ext['geom'] if isinstance(e, bmesh.types.BMFace)]
    for v in [e for e in ext['geom'] if isinstance(e, bmesh.types.BMVert)]: v.co.y += S['thick']
    bmesh.ops.inset_region(bm, faces=top, thickness=S['rim'], depth=S['ridge'])
    bmesh.ops.inset_region(bm, faces=[face], thickness=S['rim'], depth=S['ridge'])
    bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method='BEAUTY', ngon_method='BEAUTY')
    bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if e.calc_length() > 0.6], cuts=2, use_grid_fill=False)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    h = CT['front_h'] * k; rows = CT['side_rows']; NB = 40
    # per height band: the |x| span of the shell (inner wall edge .. outer edge); outer edge -> sheet side FRONT edge,
    # inner edge (next to the body / the arch over the head) -> sheet side BACK edge, so the side silhouette = the sheet's
    lo, hi = [9e9] * NB, [-9e9] * NB
    for v in bm.verts:
        b = min(NB - 1, max(0, int(v.co.z / h * NB))); ax = abs(v.co.x); lo[b] = min(lo[b], ax); hi[b] = max(hi[b], ax)
    for v in bm.verts:
        x, y, z = v.co; b = min(NB - 1, max(0, int(z / h * NB)))
        t = 1 - (abs(x) - lo[b]) / max(0.05, hi[b] - lo[b])
        f = max(0, min(1, z / h)) * (len(rows) - 1); i = min(len(rows) - 2, int(f)); g = f - i
        fr = rows[i][0] * (1 - g) + rows[i + 1][0] * g; bk = rows[i][1] * (1 - g) + rows[i + 1][1] * g
        back = (fr + (bk - fr) * t) * h * S['depth'] - S['offset']
        v.co = Vector((x, back + y * 0.5, z + S['base_z']))
    return finish(bm, name, m)

objs = []
objs.append(shell('AZ_ShellA', SPEC['shellA'], M_SHELL))
objs.append(shell('AZ_ShellB', SPEC['shellB'], M_SHELL))
# ------------------------------------------------------------------ shards (L / M / S), each with a dim Neon core
for nm, sp in SPEC['shards'].items():
    for core in (False, True):
        bm = bmesh.new(); k = 0.55 if core else 1.0
        bipyramid(bm, Vector((0, 0, 0)), Vector((0, 0, 1)), sp['len'] * k, sp['len'] * sp['w_over_h'] * k, sp['len'] * sp['w_over_h'] * 0.62 * k)
        objs.append(finish(bm, 'AZ_Shard%s%s' % (nm, 'Core' if core else ''), M_CORE if core else M_ICE))
# ------------------------------------------------------------------ sigil: thick band (hole .43 R) + 8 big diamond points
# (N, NE, E...) + 8 small ones between, measured off panel 4 (R = big-point tip radius)
def sigil(name, G, core, m):
    bm = bmesh.new(); R = G['R']; segs = 96; k = 0.6 if core else 1.0
    rin, rout, th = R * G['hole'] + (0.03 if core else 0), R * G['band_out'] - (0.03 if core else 0), G['thick'] * k
    rows = []
    for i in range(segs):
        a = 2 * math.pi * i / segs
        rows.append([bm.verts.new((r * math.cos(a), r * math.sin(a), z)) for r, z in ((rout, 0), (rout - 0.04, th), ((rin + rout) / 2, th * 1.5), (rin + 0.04, th), (rin, 0), ((rin + rout) / 2, -th * 0.4))])
    for i in range(segs):
        a, b = rows[i], rows[(i + 1) % segs]
        for j in range(6):
            j2 = (j + 1) % 6
            bm.faces.new((a[j], b[j], b[j2], a[j2]))
    if not core:
        for i in range(16):
            big = i % 2 == 0; a = 2 * math.pi * i / 16
            r0, r1, w = (G['big'] if big else G['small'])
            ax = Vector((math.cos(a), math.sin(a), 0)); L = (r1 - r0) * R
            bipyramid(bm, ax * (r0 * R + L / 2), ax, L, w * R, th * (2.6 if big else 2.0), up_share=0.4, sides=6, side_vec=Vector((0, 0, 1)))
    return finish(bm, name, m)
objs.append(sigil('AZ_Sigil', SPEC['sigil'], False, M_ICE))
objs.append(sigil('AZ_SigilCore', SPEC['sigil'], True, M_CORE))
# ------------------------------------------------------------------ pulse ring: thin flat torus with 24 small teeth (XY plane)
bm = bmesh.new(); P = SPEC['pulse']; segs = 128; rows = []
for i in range(segs):
    a = 2 * math.pi * i / segs
    rows.append([bm.verts.new(((P['R'] + P['tube'] * math.cos(t)) * math.cos(a), (P['R'] + P['tube'] * math.cos(t)) * math.sin(a), P['tube'] * 0.6 * math.sin(t))) for t in [2 * math.pi * k / 6 for k in range(6)]])
for i in range(segs):
    a, b = rows[i], rows[(i + 1) % segs]
    for j in range(6): bm.faces.new((a[j], b[j], b[(j + 1) % 6], a[(j + 1) % 6]))
for i in range(24):
    a = 2 * math.pi * i / 24
    bipyramid(bm, Vector((math.cos(a), math.sin(a), 0)) * (P['R'] + P['tube']), Vector((math.cos(a), math.sin(a), 0)), P['tooth'], P['tooth'] * 0.45, P['tube'] * 1.2, up_share=0.8, sides=4, side_vec=Vector((0, 0, 1)))
objs.append(finish(bm, 'AZ_PulseRing', M_CORE))

tris = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs}; tris['_total'] = sum(tris.values())
json.dump(tris, open(os.path.join(OUT, 'tris.json'), 'w'), indent=1); print('TRIS', tris)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'aura.blend'))
for o in objs: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'AbsoluteZeroVFX.glb'), use_selection=True, export_apply=True)
print('EXPORTED')
