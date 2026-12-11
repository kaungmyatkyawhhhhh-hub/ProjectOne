# Fix the serpent's one-sided parts at the source (owner, 10 Dec: "some parts only show one sided and not double sided in
# north star serpent"). check_backfaces.py / render_backfaces.py found on NorthStarDragon_v5.glb:
#   * Seg01-Seg04: the whole body tube is INSIDE OUT (negative volume): from outside you saw its far inner wall;
#   * small 11-face spike shells inside out (Seg02, 05, 06, 09, 10, 11) and 5 head shells;
#   * open shells (no base: side frills on every segment, head whiskers / mane plates, the Head_Glow whisker tips);
#   * 4 zero-thickness single plates on the head.
# Fix per island (vertex positions + UVs kept, so the palette texture and the fitted sizes stay): close holes (new faces
# copy the UV of a neighbour at the same vertex), give zero-thickness plates a real 0.03-stud shell, then flip every island
# whose signed volume is negative. Out: mesh/NorthStarDragon_v5b.glb (same object names, origins and transforms).
# Run: blender -b --python fix_backfaces.py
import bpy, bmesh, os, json
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, 'mesh', 'NorthStarDragon_v5.glb'))
THICK = 0.03
log = {}


def islands_of(bm):
    bm.faces.ensure_lookup_table()
    seen, out = set(), []
    for f in bm.faces:
        if f.index in seen:
            continue
        stack, isl = [f], []
        seen.add(f.index)
        while stack:
            g = stack.pop()
            isl.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h.index not in seen:
                        seen.add(h.index)
                        stack.append(h)
        out.append(isl)
    return out


def vol(isl):
    return sum(f.calc_center_median().dot(f.normal) * f.calc_area() for f in isl) / 3


def ext(isl):
    vs = [v.co for f in isl for v in f.verts]
    return min(max(v[i] for v in vs) - min(v[i] for v in vs) for i in range(3))


for ob in [o for o in bpy.context.scene.objects if o.type == 'MESH']:
    me = ob.data
    bm = bmesh.new()
    bm.from_mesh(me)
    uv = bm.loops.layers.uv.active
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    L = {'closed': 0, 'thickened': 0, 'flipped': 0, 'flipped_faces': 0}
    # 1. zero-thickness plates -> a thin closed shell (offset copy, reversed, walls on the open edges)
    for isl in islands_of(bm):
        if ext(isl) < 0.01 and any(len(e.link_faces) == 1 for f in isl for e in f.edges):
            n = sum((f.normal * f.calc_area() for f in isl), Vector())
            n = n.normalized() if n.length > 1e-9 else Vector((0, 0, 1))
            vmap = {}
            for f in isl:
                for v in f.verts:
                    if v not in vmap:
                        vmap[v] = bm.verts.new(v.co - n * THICK)
            for f in isl:
                g = bm.faces.new([vmap[v] for v in reversed(f.verts)])
                if uv:
                    for lo, lsrc in zip(g.loops, reversed(f.loops)):
                        lo[uv].uv = lsrc[uv].uv
            bnd = {e for f in isl for e in f.edges if sum(1 for x in e.link_faces if x in isl) == 1}
            for e in bnd:
                a, b = e.verts
                f0 = next(x for x in e.link_faces if x in isl)
                lp = next(l for l in f0.loops if l.edge == e)
                a, b = (lp.vert, lp.link_loop_next.vert)
                w = bm.faces.new([b, a, vmap[a], vmap[b]])
                if uv:
                    for lo in w.loops:
                        lo[uv].uv = lp[uv].uv
            L['thickened'] += 1
    bm.normal_update()
    # 2. open shells -> closed (holes filled; new faces take a neighbour's UV)
    bnd = [e for e in bm.edges if len(e.link_faces) == 1]
    if bnd:
        before = set(bm.faces)
        bmesh.ops.holes_fill(bm, edges=bnd, sides=0)
        new = [f for f in bm.faces if f not in before]
        for f in new:
            for lo in f.loops:
                src = next((l for l in lo.vert.link_loops if l.face not in new), None)
                if uv and src:
                    lo[uv].uv = src[uv].uv
        L['closed'] = len(new)
    bm.normal_update()
    # 3. every island outward: flip the inside-out ones
    for isl in islands_of(bm):
        if len(isl) <= 24:  # small convex bits (spikes, frills, studs): face each face away from the bit's centre
            c = sum((f.calc_center_median() for f in isl), Vector()) / len(isl)
            fl = [f for f in isl if f.normal.dot(f.calc_center_median() - c) < 0]
            if fl:
                bmesh.ops.reverse_faces(bm, faces=fl, flip_multires=False)
                L['flipped'] += 1
                L['flipped_faces'] += len(fl)
            continue
        if vol(isl) < 0:
            bmesh.ops.reverse_faces(bm, faces=isl, flip_multires=False)
            L['flipped'] += 1
            L['flipped_faces'] += len(isl)
    bm.normal_update()
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = False
    log[ob.name] = L
json.dump(log, open(os.path.join(HERE, 'gate', 'backface_fix_log.json'), 'w'), indent=1)
print('FIXLOG', json.dumps(log))
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, 'mesh', 'NorthStarDragon_v5b.glb'), use_selection=True)
