# Bar-scale copy of NorthStarDragon/check_backfaces.py (15 Dec): exact signed volume, min extent 0.002 (bar inlays are 0.003-0.008 thick by design), report in Bars/gate.
# Backface check (skill roblox-3d-model-from-sheet): per piece of NorthStarDragon_v5.glb -> islands, open edges,
# per-island signed volume (negative = inside-out), faces whose normal points INTO their island (local flips).
import bpy, bmesh, os, json, sys
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
SRC = sys.argv[sys.argv.index('--') + 1] if '--' in sys.argv else os.path.join(HERE, 'mesh', 'NorthStarDragon_v5.glb')
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
rep = {}
for ob in bpy.context.scene.objects:
    if ob.type != 'MESH':
        continue
    bm = bmesh.new(); bm.from_mesh(ob.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)  # glb splits flat-shaded verts per face
    bm.faces.ensure_lookup_table()
    seen, islands = set(), []
    for f in bm.faces:
        if f.index in seen: continue
        stack, isl = [f], []
        seen.add(f.index)
        while stack:
            g = stack.pop(); isl.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h.index not in seen: seen.add(h.index); stack.append(h)
        islands.append(isl)
    info = []
    for isl in islands:
        vol = sum(f.calc_center_median().dot(f.normal) * f.calc_area() for f in isl) / 3
        edges = {e for f in isl for e in f.edges}
        opn = sum(1 for e in edges if len(e.link_faces) == 1)
        nm = sum(1 for e in edges if len(e.link_faces) > 2)
        # local consistency: an edge shared by two faces that both use it in the SAME direction = a flipped neighbour
        bad = 0
        for e in edges:
            if len(e.link_faces) == 2:
                a, b = e.link_faces
                la = [l for l in a.loops if l.edge == e][0]; lb = [l for l in b.loops if l.edge == e][0]
                if la.vert == lb.vert: bad += 1
        c = sum((f.calc_center_median() for f in isl), Vector()) / len(isl)
        ext = [max(v.co[i] for f in isl for v in f.verts) - min(v.co[i] for f in isl for v in f.verts) for i in range(3)]
        info.append({'faces': len(isl), 'vol': vol, 'open': opn, 'nonman': nm, 'flip_edges': bad, 'min_ext': round(min(ext), 4)})
    rep[ob.name] = info
    bm.free()
flagged = {k: [i for i in v if i['vol'] <= 0 or i['open'] or i['flip_edges'] or i['min_ext'] < 0.002] for k, v in rep.items()}
flagged = {k: v for k, v in flagged.items() if v}
json.dump({'all': rep, 'flagged': flagged}, open(os.path.join(HERE, 'gate', os.path.basename(SRC) + '_backface.json'), 'w'), indent=1)
print('FLAGGED', json.dumps(flagged))
print('ISLANDS', {k: len(v) for k, v in rep.items()})
