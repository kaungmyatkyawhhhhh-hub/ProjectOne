"""
Scissor doors cut from a converted car's own model (owner, 2026-11-08, `Prompts/Scissor doors on the SVJ and SVJ 63 (cut
properly).md`). The SVJs' models already have each door as its own loose pieces (outer skin, window, mirror, the door
card layers), so a door is those pieces taken out of the body parts; the body keeps its own door frame.

    blender -b --factory-startup --python tools/doors.py -- tools/doors/<car id>.json <outprefix> [view|build|quick|...]

view: takes the doors out, renders the shots (closed, half open, open, door taken away), checks the swing against the body
      and lists the pieces; writes nothing else.
build: the same, then writes the FBX + report for tools/riviera/DoorsApply.luau (the changed body parts and the doors).
quick: view's shots in Workbench (seconds, not minutes), to try a job.
Normal doors (2026-11-09): a near-upright axis at the door's front edge (left door: axis about (0, 0, -1), the door's
rear swings out); gullwing: the axis along the roof (left: (0, -1, 0)); butterfly: a slanted axis at the A-pillar.
Several doors a side: job "doors" (see door_specs).

job: {
  "source": the car's .blend, "overlay": ["imports/details/<id>.fbx", ...] (parts replaced in Studio since: theirs are used)
  "box": [x0, y0, z0, x1, y1, z1]     the left door's pieces lie wholly inside it (the right door: mirrored in x)
  "xmin": 0.655                       ... and reach no further in than this (cabin pieces next to the door stay), except
  "glass": ["SeeThrough_A_GLASS"]     glass parts: every piece in the box goes (the window curves in at its top)
  "keep": [[part, cx, cy, cz], ...]   pieces that stay anyway (the middle of the piece's box, within 1.5 cm)
  "take": [[part, cx, cy, cz], ...]   pieces that go anyway
  "hinge": [x, y, z], "axis": [x, y, z], "open": 72     the left door's hinge (metres), its turning axis (the door's rear goes
                                       up for a positive angle) and how far it opens
  "shots": [{"name", "eye", "look", "lens", "angle"}]   renders (angle: the doors open by that much for the shot)
  "out": "imports/doors/<id>.fbx"
}
Metres, the car as auto_car.py lays it: front -Y, up +Z, left +X, ground 0.
Added 2026-11-09 (normal / gullwing / butterfly doors on the 2026-11-08 imports; the old jobs give the same result):
  "doors": [{box, xmin, keep, take, keep_box, cut_faces, hinge, axis, open, jamb ...}, ...]   several doors a side
           (front first: tags L / R, then L2 / R2 ...; keys left out come from the job)
  "jamb": {...}           a painted door shut round the opening for models that have none (build_jamb)
  "keep" / "keep_box" part "*": any part (the cut-up _p1.._p4 parts split each side differently)
  "holes": {"eyes", "targets", "ground"}   where mode holes looks (default: the Aventadors' opening)
  shots: "hide_doors": "L" (only the left side's doors), "only_doors", "ortho" + "clip" (a section)
  "save_blend" (mode quick), "debug_rays" print a sample ray per hole cell, mode hits prints the body faces' box
Added 2026-11-14 (the AE86): a "take" / "keep" entry may carry a 5th number, the piece's point count (near(): the count must
  agree within 10 %, at least 2 points; entries of 4 numbers work as before)
Added 2026-11-14 (the Ronin CP9A Champion): a 6th number in a "take" / "keep" entry = the distance allowed for the piece's middle
  (metres), and then its point count must be exact (near()); entries of 4 or 5 numbers work as before
Added 2026-11-14 (the Chaser JZX100): "twins": true   a lone face lying exactly on another face of its part (a backs step's
  reversed copy) goes with that face (follow_twins); off unless the job asks, old jobs unchanged
"""

import json
import math
import os
import re
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector
from mathutils.bvhtree import BVHTree

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
args = sys.argv[sys.argv.index("--") + 1 :]
job = json.load(open(args[0], encoding="utf-8"))
PREFIX = args[1]
MODE = args[2] if len(args) > 2 else "view"
os.makedirs(os.path.dirname(PREFIX), exist_ok=True)

src = job["source"]
if not os.path.isabs(src):
    src = os.path.join(ROOT, src)
bpy.ops.wm.open_mainfile(filepath=src)
sc = bpy.context.scene
WHEELS = ("FL", "FR", "RL", "RR")


def base(n):
    return re.sub(r"\.\d+$", "", n)


def in_wheel(o):
    p = o.parent
    while p is not None:
        if p.name in WHEELS or p.name == "Wheels":
            return True
        p = p.parent
    return False


CAR = [o for o in bpy.data.objects if o.type == "MESH"]
BODY = [o for o in CAR if not in_wheel(o)]


def box_of(o):
    M = o.matrix_world
    me = o.data
    used = sorted({v for pl in me.polygons for v in pl.vertices})
    if not used:
        return None
    p = np.array([tuple(M @ me.vertices[i].co) for i in used])
    return p.min(0).tolist(), p.max(0).tolist()


# --- overlay: meshes replaced in Studio since the .blend (details.py / retext.py) -------------------------------------
for path in job.get("overlay", []):
    if not os.path.isabs(path):
        path = os.path.join(ROOT, path)
    before_objs = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=path, axis_forward="-Z", axis_up="Y")
    new = [o for o in bpy.data.objects if o not in before_objs]
    rep = json.load(open(path + ".json"))
    for o in new:
        if o.type != "MESH":
            continue
        key = base(o.name)
        name = rep.get(key, {}).get("part", key)
        lst = [c for c in BODY if base(c.name) == name]
        if not lst:
            print("DOORS overlay: no part", name, "(left out)")
            continue
        tgt = lst[0]
        mats = list(tgt.data.materials)
        me = o.data.copy()
        me.transform(tgt.matrix_world.inverted() @ o.matrix_world)
        me.materials.clear()
        for m in mats:
            me.materials.append(m)
        tgt.data = me
        print("DOORS overlay", name, len(me.polygons), "faces")
    for o in new:
        bpy.data.objects.remove(o)

BEFORE = {o.name: box_of(o) for o in BODY}


# --- pieces ----------------------------------------------------------------------------------------------------------
def world_co(o):
    me = o.data
    n = len(me.vertices)
    co = np.empty(n * 3)
    me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    M = np.array(o.matrix_world)
    return (M[:3, :3] @ co.T).T + M[:3, 3]


def loose_pieces(o):
    """[vertex index arrays], world points"""
    me = o.data
    n = len(me.vertices)
    co = world_co(o)
    parent = np.arange(n)

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    ev = np.empty(len(me.edges) * 2, int)
    me.edges.foreach_get("vertices", ev)
    for a, b in ev.reshape(-1, 2):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb
    roots = np.array([find(i) for i in range(n)])
    order = np.argsort(roots, kind="stable")
    cuts = np.flatnonzero(np.diff(roots[order])) + 1
    return np.split(order, cuts), co


def near(spec_list, part, c, n=None):
    # (part "*": any part; 2026-11-09, the cut-up parts split each side differently: Body_Cabin_p2 left, _p1 right)
    # (2026-11-14, the AE86: an entry may carry a 5th number, the piece's point count; then the count must agree too, within
    #  10 % and at least 2 points: that model's door skin and the body's door-aperture piece have the same box. Entries of 4
    #  numbers work as before)
    # (2026-11-14, the Ronin CP9A Champion: a 6th number is the distance allowed for the middle (metres) and then the point count
    #  must be exact: that model's door edge strips and the body's gap strips lie 2 mm apart with 39 / 40 points. Entries of 4 or 5
    #  numbers work as before)
    for s in spec_list:
        tol = s[5] if len(s) > 5 else 0.015
        if (s[0] == part or s[0] == "*") and np.linalg.norm(np.array(s[1:4]) - c) < tol:
            if len(s) > 5 and n is not None and n != s[4]:
                continue
            if len(s) > 4 and n is not None and abs(n - s[4]) > max(2, 0.1 * s[4]):
                continue
            return True
    return False


def side_box(b, side):
    b = np.array(b, float)
    lo, hi = b[:3].copy(), b[3:6].copy()
    if side < 0:
        lo[0], hi[0] = -b[3], -b[0]
    return lo, hi


def door_specs():
    """job "doors": [{...}, ...] the left side's doors, front first (2026-11-09: rear doors on four-door cars), each with
    its own box / xmin / glass / keep / take / keep_box / cut_faces / hinge / axis / open (a key it leaves out comes from
    the job). Tags: the first door L / R, the second L2 / R2 ... Without "doors" the job itself is the one door (L / R)."""
    lst = job.get("doors")
    if not lst:
        return [("", job)]
    out = []
    for i, d in enumerate(lst):
        spec = {k: v for k, v in job.items() if k != "doors"}
        spec.update(d)
        out.append(("" if i == 0 else str(i + 1), spec))
    return out


SPECS = door_specs()
SPEC_OF = {}  # tag -> spec
for _suffix, _spec in SPECS:
    SPEC_OF["L" + _suffix] = _spec
    SPEC_OF["R" + _suffix] = _spec


def door_faces(side, spec=job):
    """{object: set of face indices} of the door on that side (+1 left, -1 right): whole loose pieces (box, xmin, glass,
    keep, take, keep_box) and single faces of pieces joined to the body ("cut_faces")"""
    lo, hi = side_box(spec["box"], side)
    xmin = spec.get("xmin", 0.0)
    glass = set(spec.get("glass", []))
    mirror = lambda s: [s[0], s[1] * side, s[2], s[3]] + list(s[4:6])
    keep = [mirror(s) for s in spec.get("keep", [])]
    take = [mirror(s) for s in spec.get("take", [])]
    keep_boxes = [(k[0], *side_box(k[1:7], side)) for k in spec.get("keep_box", [])]
    cut_boxes = [(k[0], *side_box(k[1:7], side)) for k in spec.get("cut_faces", [])]
    # ("keep_faces", 2026-12-08, the Bentayga: B-pillar trim inside the front door's outline, split off only by the knife):
    # [[part or "*", x0, y0, z0, x1, y1, z1], ...] faces whose centre lies in a box never go by the outline
    keep_faces = [(k[0], *side_box(k[1:7], side)) for k in spec.get("keep_faces", [])]
    out = {}
    listing = []
    for o in BODY:
        comps, co = loose_pieces(o)
        name = base(o.name)
        go_verts = set()
        kept_verts = set()  # (2026-12-08, the Bentayga: a loose seal strip in the gap between the doors lay inside the front door's
        # outline; a loose piece wholly inside a keep_box now stays with the body even when the outline would take it)
        for comp in comps:
            if not len(comp):
                continue  # (a part with no points at all)
            p = co[comp]
            plo, phi = p.min(0), p.max(0)
            c = (plo + phi) / 2
            if not (np.all(plo >= lo - 1e-6) and np.all(phi <= hi + 1e-6)):
                if near(take, name, c, len(comp)):
                    go_verts.update(int(i) for i in comp)
                continue
            inward = plo[0] if side > 0 else -phi[0]
            go = name in glass or inward >= xmin
            if go and spec.get("poly_only") and name not in glass and any(cp.get("parts", "*") == "*" or name in cp["parts"] for cp in spec.get("cut_poly", [])):
                # ("poly_only", 2026-12-08, the GT3: a loose sill lip inside the door's box went with the door; parts
                # the outline cuts go only by the outline)
                go = False
            for kn, klo, khi in keep_boxes:
                if (kn == name or kn == "*") and np.all(plo >= klo) and np.all(phi <= khi):
                    go = False
                    kept_verts.update(int(i) for i in comp)
            if near(keep, name, c, len(comp)):
                go = False
            if near(take, name, c, len(comp)):
                go = True
            listing.append((go, name, len(comp), plo, phi, c))
            if go:
                go_verts.update(int(i) for i in comp)
        faces = set()
        M = o.matrix_world
        mine = [(clo, chi) for cn, clo, chi in cut_boxes if cn == name]
        polys = [cp for cp in spec.get("cut_poly", []) if cp.get("parts", "*") == "*" or name in cp["parts"]]
        for f in o.data.polygons:
            if f.vertices[0] in go_verts:
                faces.add(f.index)
                continue
            if polys and f.vertices[0] not in kept_verts:
                fc = M @ f.center
                if keep_faces and any((kn == name or kn == "*") and np.all(np.array(tuple(fc)) >= klo) and np.all(np.array(tuple(fc)) <= khi) for kn, klo, khi in keep_faces):
                    continue
                if any(cp["x"][0] <= fc.x * side <= cp["x"][1] and in_poly(fc.y, fc.z, cp["poly"]) for cp in polys):
                    faces.add(f.index)
                    continue
            if mine:
                fc = np.array(tuple(M @ f.center))
                for clo, chi in mine:
                    if np.all(fc >= clo) and np.all(fc <= chi):
                        faces.add(f.index)
                        break
        mi = spec.get("min_island", job.get("min_island"))
        if faces and polys and mi:
            faces = drop_islands(o, faces, go_verts, mi)
        if faces and (spec.get("twins") or job.get("twins")):
            faces = follow_twins(o, faces)
        if faces:
            out[o] = faces
    return out, listing


def drop_islands(o, faces, go_verts, mi):
    """job / door "min_island": [faces, metres] (2026-12-08, the scissor Murcielagos: faces whose centre fell inside the
    outline but that touch no other moving face (slivers on the window line's inner return) flew off with the raised door
    as floating specks): an island of outline-cut faces (joined by shared points) with fewer faces than the first number AND
    smaller than the second across stays on the body. Whole loose pieces that go (go_verts) are never dropped."""
    nf, size = (mi, 0.08) if isinstance(mi, (int, float)) else (mi[0], mi[1])
    me = o.data
    co = world_co(o)
    cut = [i for i in faces if me.polygons[i].vertices[0] not in go_verts]
    by_v = {}
    for i in cut:
        for v in me.polygons[i].vertices:
            by_v.setdefault(v, []).append(i)
    seen, drop = set(), set()
    for i in cut:
        if i in seen:
            continue
        stack, isl = [i], []
        seen.add(i)
        while stack:
            j = stack.pop()
            isl.append(j)
            for v in me.polygons[j].vertices:
                for k in by_v[v]:
                    if k not in seen:
                        seen.add(k)
                        stack.append(k)
        if len(isl) < nf:
            p = co[[v for j in isl for v in me.polygons[j].vertices]]
            if np.max(p.max(0) - p.min(0)) < size:
                drop.update(isl)
    if drop:
        print("DOORS min_island: %s kept %d faces" % (base(o.name), len(drop)))
    return faces - drop


def follow_twins(o, faces):
    """job "twins" (2026-11-14, the Chaser JZX100): a backs step gave one-sided faces a reversed copy, each copy its own loose
    face, so a copy lies wholly inside a door's box even when the face it backs is the body's (sill, B-pillar): a lone face
    lying exactly on another face of the same part (the same corners) goes with that face, whatever its own box says"""
    me = o.data
    co = world_co(o)
    cnt = np.bincount(np.array([v for p in me.polygons for v in p.vertices], int), minlength=len(me.vertices))
    key = lambda p: frozenset(tuple(np.round(co[v], 5)) for v in p.vertices)
    orig, lone = {}, []
    for p in me.polygons:
        if all(cnt[v] == 1 for v in p.vertices):
            lone.append(p)
        else:
            orig[key(p)] = p.index
    out = set(faces)
    for p in lone:
        j = orig.get(key(p))
        if j is None:
            continue
        if j in faces:
            out.add(p.index)
        else:
            out.discard(p.index)
    return out


def color_layer(me):
    ca = me.color_attributes.active_color
    if ca is None and len(me.color_attributes):
        ca = me.color_attributes[0]
    return ca


def split_off(o, faces, new_name):
    """those faces move to a new object (same materials, picture map, colours, normals)"""
    me = o.data
    me_d = me.copy()
    bm_d = bmesh.new()
    bm_d.from_mesh(me_d)
    bm_d.faces.ensure_lookup_table()
    bmesh.ops.delete(bm_d, geom=[f for f in bm_d.faces if f.index not in faces], context="FACES")
    bmesh.ops.delete(bm_d, geom=[v for v in bm_d.verts if not v.link_faces], context="VERTS")
    bm_d.to_mesh(me_d)
    bm_d.free()
    ob = bpy.data.objects.new(new_name, me_d)
    sc.collection.objects.link(ob)
    ob.matrix_world = o.matrix_world.copy()
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.faces[i] for i in faces], context="FACES")
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bm.to_mesh(me)
    bm.free()
    me.update()
    return ob


def repaint():
    """job "repaint": [[part, cx, cy, cz, z_min, to_part], ...] (the left side's piece by its box middle; mirrored for the
    right): that body piece's faces above z_min move into to_part (the door frame's uprights into the body paint, so
    Customs paints them like the body; the bottom run along the sill stays carbon)"""
    for spec in job.get("repaint", []):
        src_name, zmin, dst_name = spec[0], spec[4], spec[5]
        srcs = [o for o in BODY if base(o.name) == src_name]
        dsts = [o for o in BODY if base(o.name) == dst_name]
        if not srcs or not dsts:
            print("DOORS repaint: no part", src_name, dst_name)
            continue
        o, dst = srcs[0], dsts[0]
        for side in (1, -1):
            want = np.array([spec[1] * side, spec[2], spec[3]])
            comps, co = loose_pieces(o)
            piece = None
            for comp in comps:
                p = co[comp]
                if np.linalg.norm((p.min(0) + p.max(0)) / 2 - want) < 0.015:
                    piece = set(int(i) for i in comp)
            if piece is None:
                print("DOORS repaint: no piece", spec[:4], "side", side)
                continue
            M = o.matrix_world
            faces = {f.index for f in o.data.polygons if f.vertices[0] in piece and (M @ f.center).z >= zmin}
            if not faces:
                continue
            tmp = split_off(o, faces, "repaint_tmp")
            me = tmp.data
            me.transform(dst.matrix_world.inverted() @ tmp.matrix_world)
            tmp.matrix_world = dst.matrix_world.copy()
            me.materials.clear()
            for m in dst.data.materials:
                me.materials.append(m)
            for f in me.polygons:
                f.material_index = 0
            with bpy.context.temp_override(active_object=dst, object=dst, selected_objects=[dst, tmp], selected_editable_objects=[dst, tmp]):
                bpy.ops.object.join()
            print("DOORS repaint", len(faces), "faces of", src_name, "into", dst_name, "side", side)


# --- knife cuts (2026-12-08, the 330i): a model whose doors are welded into its body, with long triangles across the shut
# lines, can't give a clean door edge by picking whole faces. job "knife": [{"parts": [names] or "*", "co": [x, y, z],
# "no": [x, y, z], "box": [x0, y0, z0, x1, y1, z1]}, ...] (the left side; the right side is mirrored in x): the faces whose
# middle is in the box are cut along the plane (co, no) first, so a cut_faces box ending on the plane takes exactly one
# side of it. UVs and colours are interpolated by the cut.
def in_poly(y, z, poly):
    """(y, z) inside the outline [[y, z], ...] (even-odd rule)"""
    inside = False
    n = len(poly)
    for i in range(n):
        y1, z1 = poly[i]
        y2, z2 = poly[(i + 1) % n]
        if (z1 > z) != (z2 > z) and y < y1 + (z - z1) * (y2 - y1) / (z2 - z1):
            inside = not inside
    return inside


def poly_knives(cp):
    """job / door "cut_poly": [{"parts": [names] or "*", "x": [x0, x1], "poly": [[y, z], ...]}] (2026-12-08, the GT-R): the
    door's shut line drawn as an outline seen from the side; every face of those parts with its middle inside the outline
    (and x in range) goes with the door, and each edge of the outline is a knife plane first (margin "m", default 35 cm: long interior triangles, the M4)"""
    out = []
    pts = cp["poly"]
    m = cp.get("m", 0.35)
    for i in range(len(pts)):
        (y1, z1), (y2, z2) = pts[i], pts[(i + 1) % len(pts)]
        dy, dz = y2 - y1, z2 - z1
        ln = math.hypot(dy, dz)
        if ln < 1e-6:
            continue
        out.append({"parts": cp.get("parts", "*"), "co": [0.8, y1, z1], "no": [0, -dz / ln, dy / ln],
                    "box": [cp["x"][0] - 0.05, min(y1, y2) - m, min(z1, z2) - m, cp["x"][1] + 0.05, max(y1, y2) + m, max(z1, z2) + m]})
    return out


def knife_pass():
    cuts = [dict(k) for k in job.get("knife", [])]
    seen = set()
    for _sfx, sp in SPECS:
        for cp in sp.get("cut_poly", []):
            key = json.dumps(cp, sort_keys=True)
            if cp.get("knife", True) and key not in seen:
                seen.add(key)
                for k in poly_knives(cp):
                    # (2026-12-08, the F90: two doors share the B-pillar edge; cutting the same plane twice left zero-width
                    # slivers that spoiled the paint's shading, so a plane already cut (same parts) is skipped)
                    # (one plane, one cut: a plane met again (in line with an earlier edge, or the job's own knife)
                    # widens the earlier cut's box instead)
                    n = Vector(k["no"]).normalized()
                    d = n.dot(Vector(k["co"]))
                    same = None
                    for c in cuts:
                        nc = Vector(c["no"]).normalized()
                        if k.get("parts") == c.get("parts") and abs(abs(n.dot(nc)) - 1) < 1e-6 and abs(abs(d) - abs(nc.dot(Vector(c["co"])))) < 1e-4:
                            same = c
                            break
                    if same is None:
                        cuts.append(k)
                    else:
                        b, kb = list(same["box"]), k["box"]
                        same["box"] = [min(b[0], kb[0]), min(b[1], kb[1]), min(b[2], kb[2]), max(b[3], kb[3]), max(b[4], kb[4]), max(b[5], kb[5])]
    if not cuts:
        return
    total = 0
    # (2026-12-08, the M4: the models carry custom normals (smooth paint on few faces) and the bmesh cut drops them, so the
    # cut panels came out crumpled; each cut part gets them back from an untouched copy afterwards, see keep_normals)
    touched = {}
    for k in cuts:
        for side in (1, -1):
            co = Vector((k["co"][0] * side, k["co"][1], k["co"][2]))
            no = Vector((k["no"][0] * side, k["no"][1], k["no"][2])).normalized()
            lo, hi = side_box(k["box"], side)
            want = k.get("parts", "*")
            for o in BODY:
                if want != "*" and base(o.name) not in want:
                    continue
                M = o.matrix_world
                Mi = M.inverted()
                bm = bmesh.new()
                bm.from_mesh(o.data)
                faces = [f for f in bm.faces if np.all(np.array(tuple(M @ f.calc_center_median())) >= lo) and np.all(np.array(tuple(M @ f.calc_center_median())) <= hi)]
                if not faces:
                    bm.free()
                    continue
                if o.name not in touched and o.data.has_custom_normals:
                    src = o.copy()
                    src.data = o.data.copy()
                    src.name = "NORMALS_SRC_" + o.name
                    sc.collection.objects.link(src)
                    touched[o.name] = src
                verts = {v for f in faces for v in f.verts}
                edges = {e for f in faces for e in f.edges}
                geom = list(verts) + list(edges) + faces
                co_l = Mi @ co
                no_l = (M.to_3x3().transposed() @ no).normalized()
                res = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=co_l, plane_no=no_l, clear_inner=False, clear_outer=False)
                total += len(res["geom_cut"])
                bm.to_mesh(o.data)
                o.data.update()
                bm.free()
    print("DOORS knife", len(cuts), "planes,", total, "new edges and points")
    keep_normals(touched)


def keep_normals(touched):
    """custom normals back onto the cut parts from their untouched copies (nearest face, interpolated)"""
    for name, src in touched.items():
        o = bpy.data.objects[name]
        md = o.modifiers.new("keepn", "DATA_TRANSFER")
        md.object = src
        md.use_loop_data = True
        md.data_types_loops = {"CUSTOM_NORMAL"}
        md.loop_mapping = job.get("normals_map", "POLYINTERP_NEAREST")
        with bpy.context.temp_override(object=o, active_object=o, selected_objects=[o]):
            bpy.ops.object.modifier_apply(modifier=md.name)
        me = src.data
        bpy.data.objects.remove(src, do_unlink=True)
        bpy.data.meshes.remove(me)
    print("DOORS custom normals kept on", len(touched), "cut parts")


knife_pass()

DOORS = {}  # tag -> [objects]
LISTING = {}
for suffix, spec in SPECS:
    for side, tag in ((1, "L" + suffix), (-1, "R" + suffix)):
        faces_by_obj, listing = door_faces(side, spec)
        LISTING[tag] = listing
        objs = []
        for o, faces in faces_by_obj.items():
            objs.append(split_off(o, faces, "D%s__%s" % (tag, base(o.name))))
        DOORS[tag] = objs
        print("DOORS door", tag, {o.name: len(o.data.polygons) for o in objs})
LEFT = [t for t in DOORS if t.startswith("L")]
if job.get("debug_low") is not None:
    # (job "debug_low": z: the left doors' faces lower than z, by part, with their box: a piece hanging under a door)
    for t in LEFT:
        for o in DOORS[t]:
            M = o.matrix_world
            low = [M @ f.center for f in o.data.polygons if (M @ f.center).z < job["debug_low"]]
            if low:
                print("DOORS low %s %s: %d faces x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f" % (t, o.name, len(low), min(v.x for v in low), max(v.x for v in low), min(v.y for v in low), max(v.y for v in low), min(v.z for v in low), max(v.z for v in low)))
repaint()


# --- the jamb: a painted frame round the opening (2026-11-09, normal doors cut from models with no door shut) ----------
def outline_2d(door_objs, U, V, W, res, close, exclude):
    """the outline of the door's faces seen along -W (a loop of (u, v) points), and the door's points as (u, v, w)"""
    from scipy import ndimage
    pts3 = []
    tris = []
    for o in door_objs:
        if not len(o.data.polygons):
            continue
        co = world_co(o)
        for f in o.data.polygons:
            c = co[list(f.vertices)]
            mid = c.mean(0)
            if any(np.all(mid >= lo_) and np.all(mid <= hi_) for lo_, hi_ in exclude):
                continue
            for k in range(1, len(c) - 1):
                tris.append((c[0], c[k], c[k + 1]))
            pts3.extend(c)
    P = np.array(pts3)
    uv = np.stack([P @ U, P @ V], 1)
    lo = uv.min(0) - 0.05
    hi = uv.max(0) + 0.05
    nu, nv = int((hi[0] - lo[0]) / res) + 1, int((hi[1] - lo[1]) / res) + 1
    mask = np.zeros((nv, nu), bool)
    for a, b, c in tris:
        t = np.array([[a @ U, a @ V], [b @ U, b @ V], [c @ U, c @ V]])
        g = (t - lo) / res
        x0, y0 = np.floor(g.min(0)).astype(int)
        x1, y1 = np.ceil(g.max(0)).astype(int)
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
        px, py = xs.ravel() + 0.5, ys.ravel() + 0.5
        (ax, ay), (bx, by), (cx, cy) = g
        d = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(d) < 1e-12:
            continue
        l1 = ((by - cy) * (px - cx) + (cx - bx) * (py - cy)) / d
        l2 = ((cy - ay) * (px - cx) + (ax - cx) * (py - cy)) / d
        ins = (l1 >= -0.02) & (l2 >= -0.02) & (1 - l1 - l2 >= -0.02)
        mask[ys.ravel()[ins], xs.ravel()[ins]] = True
    if close:
        mask = ndimage.binary_closing(mask, structure=np.ones((3, 3)), iterations=close)
    mask = ndimage.binary_fill_holes(mask)
    lab, n = ndimage.label(mask)
    if n > 1:
        sizes = ndimage.sum(mask, lab, range(1, n + 1))
        mask = lab == (int(np.argmax(sizes)) + 1)
    # (Moore tracing of the outer boundary)
    H_, W_ = mask.shape
    nbr = [(-1, 0), (-1, 1), (0, 1), (1, 1), (1, 0), (1, -1), (0, -1), (-1, -1)]
    start = tuple(int(i) for i in np.argwhere(mask)[0])
    p, bdir, loop = start, 6, [start]
    for _ in range(H_ * W_):
        for k in range(1, 9):
            d = (bdir + k) % 8
            q = (p[0] + nbr[d][0], p[1] + nbr[d][1])
            if 0 <= q[0] < H_ and 0 <= q[1] < W_ and mask[q]:
                prev = (bdir + k - 1) % 8
                bp = (p[0] + nbr[prev][0], p[1] + nbr[prev][1])
                bdir = nbr.index((bp[0] - q[0], bp[1] - q[1]))
                p = q
                break
        if p == start:
            break
        loop.append(p)
    L = np.array([[lo[0] + (c + 0.5) * res, lo[1] + (r + 0.5) * res] for r, c in loop])
    return L, np.stack([P @ U, P @ V, P @ W], 1)


def resample(L, step, smooth):
    """a closed polyline smoothed (moving average over `smooth` points) and resampled every `step` metres"""
    if smooth > 1:
        k = np.ones(smooth) / smooth
        L = np.stack([np.convolve(np.concatenate([L[-smooth:, i], L[:, i], L[:smooth, i]]), k, "same")[smooth:-smooth]
                      for i in range(2)], 1)
    LL = np.vstack([L, L[:1]])
    seg = np.linalg.norm(np.diff(LL, axis=0), axis=1)
    s = np.concatenate([[0], np.cumsum(seg)])
    n = max(8, int(s[-1] / step))
    t = np.linspace(0, s[-1], n, endpoint=False)
    return np.stack([np.interp(t, s, LL[:, 0]), np.interp(t, s, LL[:, 1])], 1)


def copy_uv_colour(dst, first):
    """faces of dst from index `first` on: the picture map and corner colours of dst's nearest old corner"""
    from mathutils.kdtree import KDTree
    me = dst.data
    M = dst.matrix_world
    old_loops = [li for f in list(me.polygons)[:first] for li in f.loop_indices]
    if not old_loops:
        return
    kd = KDTree(len(old_loops))
    for i, li in enumerate(old_loops):
        kd.insert(M @ me.vertices[me.loops[li].vertex_index].co, i)
    kd.balance()
    uvs = list(me.uv_layers)
    cols = [ca for ca in me.color_attributes if ca.domain == "CORNER"]
    for f in list(me.polygons)[first:]:
        for li in f.loop_indices:
            _, j, _ = kd.find(M @ me.vertices[me.loops[li].vertex_index].co)
            src = old_loops[j]
            for uv in uvs:
                uv.data[li].uv = uv.data[src].uv
            for ca in cols:
                ca.data[li].color = ca.data[src].color


def add_faces(dst, quads, smooth=False):
    """quads (lists of world points) added to body part dst (its first material, the nearest corner's picture map);
    smooth: corners shared between the new quads and shaded smooth (the jamb's walls)"""
    me = dst.data
    first = len(me.polygons)
    Mi = dst.matrix_world.inverted()
    bm = bmesh.new()
    bm.from_mesh(me)
    made = {}
    for q in quads:
        vs = []
        for p in q:
            key = tuple(np.round(np.array(p, float), 5)) if smooth else None
            if key is not None and key in made:
                vs.append(made[key])
                continue
            v = bm.verts.new(Mi @ Vector(tuple(p)))
            if key is not None:
                made[key] = v
            vs.append(v)
        try:
            f = bm.faces.new(vs)
            f.material_index = 0
            f.smooth = smooth
        except ValueError:
            pass
    bm.to_mesh(me)
    bm.free()
    me.update()
    copy_uv_colour(dst, first)
    return len(me.polygons) - first


def build_jamb():
    """door spec "jamb": {"depth": 0.13, "gap": 0.004, "lip": 0.06, "belt": 0.95, "top": "seal", "part": "Body_Paint",
    "view": [1, 0, 0], "exclude": [[x0, y0, z0, x1, y1, z1], ...], "res": 0.004, "close": 2, "step": 0.02, "skip": [...]}:
    the outline of the door seen from outside (along "view", the left side's; its faces in an "exclude" box left out,
    e.g. the mirror); a hair ("gap") outside it, a wall "depth" deep into the car facing into the opening (the door shut
    / jamb / sill), and at its inner end a flange "lip" wide facing out (it closes the hollow between the skin and the
    cabin). Below "belt" (z) it goes into the body paint part (Customs paints it); above it "top": "seal" = plain black
    (part Body_JambSeal, the rubber round the window), "paint", or "none". "skip": [[y0, z0, y1, z1], ...] outline
    stretches left out (the left side's y, z)."""
    seals = []
    for suffix, spec in SPECS:
        J = spec.get("jamb")
        if not J:
            continue
        for side, tag in ((1, "L" + suffix), (-1, "R" + suffix)):
            w = np.array(J.get("view", [1, 0, 0]), float)
            w = w / np.linalg.norm(w)
            W = np.array([w[0] * side, w[1], w[2]])
            Uu = np.array([0.0, 1.0, 0.0]) - W * W[1]
            Uu /= np.linalg.norm(Uu)
            Vv = np.cross(W, Uu)
            ex = [side_box(b, side) for b in J.get("exclude", [])]
            L, D = outline_2d(DOORS[tag], Uu, Vv, W, J.get("res", 0.004), J.get("close", 2), ex)
            L = resample(L, J.get("step", 0.02), J.get("smooth", 5))
            if "floor" in J and abs(Vv[2]) > 0.9:
                # ("floor": the sill top's height: where the door laps over the sill skin, the outline's bottom is
                # raised to it, so the sill is a flat step at that height and not a trough under the sill skin)
                L[:, 1] = np.where(L[:, 1] * Vv[2] < J["floor"], J["floor"] / Vv[2], L[:, 1])
                keep_ = np.r_[True, np.linalg.norm(np.diff(L, axis=0), axis=1) > 1e-4]
                L = L[keep_]
            n = len(L)
            area = 0.5 * np.sum(L[:, 0] * np.roll(L[:, 1], -1) - np.roll(L[:, 0], -1) * L[:, 1])
            tang = np.roll(L, -1, 0) - np.roll(L, 1, 0)
            nout = np.stack([tang[:, 1], -tang[:, 0]], 1) * (1 if area > 0 else -1)
            nout /= np.linalg.norm(nout, axis=1)[:, None] + 1e-12
            gap, depth, lip = J.get("gap", 0.004), J.get("depth", 0.13), J.get("lip", 0.0)
            # (the outline points' y, z on the left side, for "stretch" and "skip" boxes)
            yz_ = [(np.array(P_[0] * Uu + P_[1] * Vv))[[1, 2]] for P_ in L]
            in_st = [[st["box"][0] <= q_[0] <= st["box"][2] and st["box"][1] <= q_[1] <= st["box"][3] for q_ in yz_]
                     for st in J.get("stretch", [])]
            gap_i = np.full(n, gap)
            taper_i = np.zeros(n)
            for st, m_ in zip(J.get("stretch", []), in_st):
                for i in range(n):
                    if m_[i]:
                        gap_i[i] = st.get("gap", gap_i[i])
                        taper_i[i] = st.get("taper", taper_i[i])
            Lg = L + nout * gap_i[:, None]
            # (how far out each outline point is: the door's surface just inside the outline and the body's just
            # outside it, seen straight from outside; the rim sits a hair under the outer of the two)
            from scipy.spatial import cKDTree
            kd = cKDTree(D[:, :2])
            d_bvh_, _ = layer_bvh([o for o in DOORS[tag] if len(o.data.polygons)])
            b_bvh_, _ = layer_bvh([o for o in BODY if len(o.data.polygons)])
            s_out = np.empty(n)
            far = 5.0
            for i in range(n):
                vals_ = []
                for bvh_x, at in ((d_bvh_, L[i] - nout[i] * J.get("inset", 0.006)), (b_bvh_, L[i] + nout[i] * (gap + J.get("outset", 0.008)))):
                    o_ = at[0] * Uu + at[1] * Vv + far * W
                    hit, hn, idx, dist = bvh_x.ray_cast(Vector(tuple(o_)), Vector(tuple(-W)), far + 0.5)
                    if hit is not None:
                        vals_.append(float(np.dot(np.array(hit), W)))
                if not vals_:
                    idx = kd.query_ball_point(L[i], J.get("reach", 0.025)) or [kd.query(L[i])[1]]
                    vals_ = [D[idx, 2].max()]
                s_out[i] = max(vals_) - 0.002
            k = J.get("smooth_depth", 5)
            if k > 1:
                s_out = np.convolve(np.concatenate([s_out[-k:], s_out, s_out[:k]]), np.ones(k) / k, "same")[k:-k]
            P3 = lambda uv, s: uv[0] * Uu + uv[1] * Vv + s * W
            outer = [P3(Lg[i], s_out[i]) for i in range(n)]
            # (each point's depth: down to the first face of the cabin straight in from it (a trim, the floor, the dash
            # end), at most "depth"; where nothing is there the flange closes the hollow)
            d_i = np.full(n, depth)
            hit_i = np.zeros(n, bool)
            if J.get("probe", True):
                pb, _ = layer_bvh([o for o in BODY if len(o.data.polygons)])
                for i in range(n):
                    o_ = outer[i] - W * J.get("probe_from", 0.02)
                    hit, hn, idx, dist = pb.ray_cast(Vector(tuple(o_)), Vector(tuple(-W)), depth)
                    if hit is not None:
                        d_i[i] = J.get("probe_from", 0.02) + dist - 0.002
                        hit_i[i] = True
                k = J.get("median", 5)
                if k > 1:
                    # (a median over neighbours: one ray that slipped past a small piece or hit a stray one doesn't
                    # make a notch)
                    pad = np.concatenate([d_i[-k:], d_i, d_i[:k]])
                    d_i = np.array([np.median(pad[i_:i_ + 2 * (k // 2) + 1]) for i_ in range(k - k // 2, k - k // 2 + n)])
                    hp = np.concatenate([hit_i[-k:], hit_i, hit_i[:k]])
                    hit_i = np.array([np.mean(hp[i_:i_ + 2 * (k // 2) + 1]) > 0.5 for i_ in range(k - k // 2, k - k // 2 + n)])
                d_i = d_i + J.get("overlap", 0.0)
            # ("stretch": [{"box": [y0, z0, y1, z1], "depth": .., "lip": ..}, ...]: outline points in that box (the left
            # side's y, z) get their own fixed depth (no probe) and flange, e.g. a sill that must reach under the
            # carpet past a low seal ridge)
            lip_i = np.full(n, lip)
            for st, m_ in zip(J.get("stretch", []), in_st):
                for i in range(n):
                    if m_[i]:
                        if "depth" in st:
                            d_i[i] = st["depth"]
                            hit_i[i] = not st.get("lip")
                        if "lip" in st:
                            lip_i[i] = st["lip"]
            # ("taper": the inner rim that much further out of the opening than the outer rim: a slanted jamb face
            # the door's edge clears as it swings)
            inner = [P3(Lg[i] + nout[i] * taper_i[i], s_out[i] - d_i[i]) for i in range(n)]
            flange = [P3(Lg[i] + nout[i] * (taper_i[i] + lip_i[i]), s_out[i] - d_i[i]) for i in range(n)]
            if J.get("debug") and side > 0:
                for i in range(0, n, J.get("debug")):
                    print("DOORS jamb pt %3d outer (%.3f, %.3f, %.3f) depth %.3f %s nout (%.2f, %.2f)" % (
                        i, *outer[i], d_i[i], "hit" if hit_i[i] else "-", *nout[i]))
            skips = [np.array(b, float) for b in J.get("skip", [])]
            paint, black, lips = [], [], []
            for i in range(n):
                j = (i + 1) % n
                mid = (outer[i] + outer[j]) / 2
                if any(b[0] <= mid[1] <= b[2] and b[1] <= mid[2] <= b[3] for b in skips):
                    continue
                inward = -(nout[i] + nout[j]) / 2
                inward3 = inward[0] * Uu + inward[1] * Vv
                q = [outer[i], outer[j], inner[j], inner[i]]
                if np.linalg.norm(outer[j] - outer[i]) < 1e-4:
                    continue
                if np.dot(np.cross(q[1] - q[0], q[3] - q[0]), inward3) < 0:
                    q = q[::-1]
                quads = [q]
                lipq = []
                above = mid[2] > J.get("belt", 99.0)
                if lip_i[i] > 0 and lip_i[j] > 0 and not above and not (hit_i[i] and hit_i[j]):
                    ql = [inner[i], inner[j], flange[j], flange[i]]
                    if np.dot(np.cross(ql[1] - ql[0], ql[3] - ql[0]), W) < 0:
                        ql = ql[::-1]
                    lipq.append(ql)
                top = J.get("top", "seal")
                if above and top == "none":
                    continue
                if above and top == "seal":
                    black.extend(quads + lipq)
                else:
                    paint.extend(quads)
                    lips.extend(lipq)
            # (a wall lying on a face the model already has there, facing the same way, would flicker: left out)
            tol = J.get("dedupe", 0.006)
            if tol:
                bvh_, norms_ = layer_bvh([o for o in BODY if len(o.data.polygons)])

                def dup(q):
                    q = np.array(q)
                    nq = np.cross(q[1] - q[0], q[3] - q[0])
                    nq /= np.linalg.norm(nq) + 1e-12
                    c = q.mean(0)
                    n_dup = 0
                    for sp in [c] + [c + (p_ - c) * 0.7 for p_ in q]:
                        for sgn in (1, -1):
                            hit, hn, idx, dist = bvh_.ray_cast(Vector(tuple(sp - nq * sgn * tol)), Vector(tuple(nq * sgn)), 2 * tol)
                            if hit is not None and float(np.dot(norms_[idx], nq)) > 0.5:
                                n_dup += 1
                                break
                    return n_dup >= 3
                n0 = len(paint) + len(black) + len(lips)
                paint = [q for q in paint if not dup(q)]
                black = [q for q in black if not dup(q)]
                lips = [q for q in lips if not dup(q)]
                if n0 - len(paint) - len(black) - len(lips):
                    print("DOORS jamb", tag, n0 - len(paint) - len(black) - len(lips), "faces left out (the model has its own there)")
            part = J.get("part", "Body_Paint")
            tgt = [o for o in BODY if base(o.name) == part]
            if (paint or lips) and tgt:
                k_ = add_faces(tgt[0], paint, smooth=J.get("smooth_shade", True)) + add_faces(tgt[0], lips)
                print("DOORS jamb", tag, k_, "faces into", part, "(outline %d points, depth %.3f)" % (n, depth))
            seals.extend(black)
    if not seals:
        return []
    # (the seal: plain black, both ways; each face its own corners, so the two sides never merge)
    verts, faces = [], []
    for q in seals:
        for qq in (q, q[::-1]):
            faces.append(list(range(len(verts), len(verts) + len(qq))))
            verts.extend(tuple(p) for p in qq)
    me = bpy.data.meshes.new("Body_JambSeal")
    me.from_pydata(verts, [], faces)
    ob = bpy.data.objects.new("Body_JambSeal", me)
    sc.collection.objects.link(ob)
    mat = bpy.data.materials.new("JambCover")
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.02, 0.02, 0.02, 1)
    mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
    mat.diffuse_color = (0.02, 0.02, 0.02, 1)
    me.materials.append(mat)
    print("DOORS jamb seal", len(me.polygons), "faces")
    return [ob]


def back_faces(cands, layers, max_layer=0.02):
    """cands: [(world points, centre, normal)]. Which faces need a black back: not a face that already has a twin facing
    the other way (a sheet modelled both sides: a back there would sit just in front of the twin and paint it black), and
    not a face with another face close behind it that faces the other way (that face already shows from behind, and a
    back between them would flicker against it). layers = (bvh, normals) of the faces to look behind into."""
    from mathutils.kdtree import KDTree
    kd = KDTree(len(cands))
    for i, cd in enumerate(cands):
        kd.insert(cd[1], i)
    kd.balance()
    bvh, lnorms = layers
    keep, twins, hidden = [], 0, 0
    for pts, c, n in cands:
        if any(float(np.dot(n, cands[j][2])) < -0.9 for _, j, _ in kd.find_range(c, 0.0015)):
            twins += 1
            continue
        back = Vector(tuple(-n))
        # (the middle and a spot near each corner must all have that face behind them: a big floor face can have a small
        # piece just behind its middle and still be bare everywhere else)
        P = np.array(pts)
        spots = [c] + [c + (q - c) * 0.75 for q in P]
        covered = True
        for sp in spots:
            hit, hn, idx, dist = bvh.ray_cast(Vector(tuple(sp)) + back * 1e-4, back, max_layer)
            if hit is None or float(np.dot(lnorms[idx], -n)) <= 0.5:
                covered = False
                break
        if covered:
            hidden += 1
            continue
        keep.append(pts)
    return keep, twins, hidden


def cover_objects(name, faces_pts, rgb, gap, max_tris=15000):
    """cover_object in parts of at most max_tris triangles (Roblox meshes take about 20,000): name, name2, name3 ..."""
    out, chunk, tris = [], [], 0
    for pts in faces_pts:
        t = len(pts) - 2
        if chunk and tris + t > max_tris:
            out.append(chunk)
            chunk, tris = [], 0
        chunk.append(pts)
        tris += t
    if chunk:
        out.append(chunk)
    return [cover_object(name + ("" if i == 0 else str(i + 1)), ch, rgb, gap) for i, ch in enumerate(out)]


def layer_bvh(objs):
    verts, polys, norms = [], [], []
    for o in objs:
        M = o.matrix_world
        N3 = M.to_3x3()
        off = len(verts)
        verts.extend([tuple(M @ v.co) for v in o.data.vertices])
        for p in o.data.polygons:
            polys.append([off + i for i in p.vertices])
            norms.append(np.array(tuple((N3 @ p.normal).normalized())))
    return BVHTree.FromPolygons(verts, polys, all_triangles=False, epsilon=0.0), norms


def cover_object(name, faces_pts, rgb, gap):
    """a mesh of the faces turned round (each a hair behind the face it backs), plain black"""
    verts, faces = [], []
    for pts in faces_pts:
        idx = []
        for p in reversed(pts):
            verts.append(p)
            idx.append(len(verts) - 1)
        faces.append(idx)
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.validate()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bm.normal_update()
    for v in bm.verts:
        v.co += v.normal * gap
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    sc.collection.objects.link(ob)
    mat = bpy.data.materials.new("JambCover")
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*rgb, 1)
    mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
    mat.diffuse_color = (*rgb, 1)
    me.materials.append(mat)
    return ob


def build_cover():
    """job "cover": {"box": [x0, y0, z0, x1, y1, z1], "skip": ["SeeThrough"], "color": [r, g, b], "doors": true}: Roblox
    draws only the front of a face, so where the door sat the body's jamb, sill and tub sides (single sheets, often facing
    in) let the ground show through once the door is up (owner, 2026-11-08: "cover it with a black thing"). Every body
    face in the box (the left side's; mirrored for the right) gets a copy facing the other way, in plain black: part
    Body_JambCover. From any side only one of the two shows, so nothing flickers. "doors": the doors' own faces get backs
    too (part Body_JambCover in each door: an open door's inner panel was see-through from below)."""
    spec = job.get("cover")
    if not spec:
        return []
    skip = spec.get("skip", ["SeeThrough"])
    out_max = spec.get("out_max", 0.7)  # (faces looking straight out of the car's side are its skin: their backs never show)
    rgb = spec.get("color", [0.02, 0.02, 0.02])
    gap = spec.get("gap", 0.001)
    body_objs = [o for o in BODY if len(o.data.polygons)]
    cands = []
    for side in (1, -1):
        lo, hi = side_box(spec["box"], side)
        for o in body_objs:
            name = base(o.name)
            if any(name.startswith(p) for p in skip):
                continue
            M = o.matrix_world
            N3 = M.to_3x3()
            co = world_co(o)
            for f in o.data.polygons:
                pts = co[list(f.vertices)]
                # (any face that reaches into the box: the underbody is a few big faces whose middles lie far inside)
                if np.all(pts.min(0) <= hi) and np.all(pts.max(0) >= lo):
                    n = np.array(tuple((N3 @ f.normal).normalized()))
                    if side * n[0] > out_max:
                        continue
                    cands.append(([tuple(p) for p in pts], np.array(tuple(M @ f.center)), n))
    keep, twins, hidden = back_faces(cands, layer_bvh(body_objs))
    print("DOORS cover: skipped", twins, "faces that have a back already,", hidden, "with a face just behind")
    obs = cover_objects("Body_JambCover", keep, rgb, gap) if keep else []
    for ob in obs:
        tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        print("DOORS cover", ob.name, len(ob.data.polygons), "faces,", tris, "triangles")
    if spec.get("doors"):
        for tag, objs in DOORS.items():
            solid = [o for o in objs if len(o.data.polygons) and not any(base(o.name).split("__", 1)[-1].startswith(p) for p in skip)]
            dc = []
            for o in solid:
                M = o.matrix_world
                N3 = M.to_3x3()
                co = world_co(o)
                for f in o.data.polygons:
                    dc.append(([tuple(p) for p in co[list(f.vertices)]], np.array(tuple(M @ f.center)), np.array(tuple((N3 @ f.normal).normalized()))))
            dkeep, dt, dh = back_faces(dc, layer_bvh(solid))
            for d in (cover_objects("D%s__Body_JambCover" % tag, dkeep, rgb, gap) if dkeep else []):
                objs.append(d)
                print("DOORS door cover", d.name, len(d.data.polygons), "faces (skipped", dt, "twins,", dh, "with a face just behind)")
    return obs


SEALS = build_jamb()
COVER = build_cover() + SEALS
EXTRA = []  # (new body parts made here, 2026-11-09)

if job.get("list"):
    for tag in (list(DOORS) if job.get("list") == "all" else LEFT):  # ("all": both sides, for a model that isn't mirror-alike)
        for go, name, n, plo, phi, c in sorted(LISTING[tag], key=lambda r: (r[1], r[3][0])):
            print("DOORS piece %s %s %-28s v%5d x %.3f..%.3f y %.3f..%.3f z %.3f..%.3f c [%.3f, %.3f, %.3f]" % (
                tag, "GO  " if go else "stay", name, n, plo[0], phi[0], plo[1], phi[1], plo[2], phi[2], c[0], c[1], c[2]))


# --- the hinge ---------------------------------------------------------------------------------------------------------
def hinge(tag):
    s = 1 if tag.startswith("L") else -1
    spec = SPEC_OF[tag]
    h = Vector(spec["hinge"])
    a = Vector(spec["axis"]).normalized()
    if s < 0:
        h.x = -h.x
        a = Vector((a.x, -a.y, -a.z))  # (mirrored in x: an axis is a pseudo-vector, it flips the other two)
    return h, a


def door_matrix(tag, deg):
    h, a = hinge(tag)
    R = Quaternion(a, math.radians(deg)).to_matrix().to_4x4()
    return Matrix.Translation(h) @ R @ Matrix.Translation(-h)


BASE_MW = {o.name: o.matrix_world.copy() for objs in DOORS.values() for o in objs}


def show_pieces():
    """job "show": [[part, cx, cy, cz, [r, g, b]], ...] body pieces painted in a flat colour for the renders (to find them)"""
    for spec in job.get("show", []):
        mat = bpy.data.materials.new("show")
        mat.use_nodes = True
        bsdf = mat.node_tree.nodes["Principled BSDF"]
        rgb = spec[4] if len(spec) > 4 else [1, 0, 1]
        bsdf.inputs["Base Color"].default_value = (*rgb, 1)
        bsdf.inputs["Emission Color"].default_value = (*rgb, 1)
        bsdf.inputs["Emission Strength"].default_value = 0.6
        mat.diffuse_color = (*rgb, 1)  # (mode quick)
        for o in BODY:
            if base(o.name) != spec[0]:
                continue
            comps, co = loose_pieces(o)
            for comp in comps:
                p = co[comp]
                c = (p.min(0) + p.max(0)) / 2
                if np.linalg.norm(c - np.array(spec[1:4])) < 0.015:
                    o.data.materials.append(mat)
                    mi = len(o.data.materials) - 1
                    vs = set(int(i) for i in comp)
                    for f in o.data.polygons:
                        if f.vertices[0] in vs:
                            f.material_index = mi
                    print("DOORS show", spec[:4])


def show_faces():
    """job "show_faces": [[part, x0, y0, z0, x1, y1, z1, [r, g, b]], ...] faces of a body part whose middles are in the
    box, in a flat colour for the renders"""
    for spec in job.get("show_faces", []):
        mat = bpy.data.materials.new("showf")
        mat.use_nodes = True
        bsdf = mat.node_tree.nodes["Principled BSDF"]
        rgb = spec[7] if len(spec) > 7 else [1, 0, 1]
        bsdf.inputs["Base Color"].default_value = (*rgb, 1)
        bsdf.inputs["Emission Color"].default_value = (*rgb, 1)
        bsdf.inputs["Emission Strength"].default_value = 0.6
        mat.diffuse_color = (*rgb, 1)  # (mode quick)
        lo_, hi_ = np.array(spec[1:4]), np.array(spec[4:7])
        for o in BODY:
            if base(o.name) != spec[0]:
                continue
            o.data.materials.append(mat)
            mi = len(o.data.materials) - 1
            M = o.matrix_world
            n = 0
            flt = spec[8] if len(spec) > 8 else {}
            N3 = M.to_3x3()
            for f in o.data.polygons:
                c = np.array(tuple(M @ f.center))
                if np.all(c >= lo_) and np.all(c <= hi_):
                    nn = (N3 @ f.normal).normalized()
                    if "nz_max" in flt and abs(nn.z) > flt["nz_max"]:
                        continue
                    if "nz_min" in flt and abs(nn.z) < flt["nz_min"]:
                        continue
                    f.material_index = mi
                    n += 1
            print("DOORS show faces", spec[0], n)


if MODE in ("view", "quick"):
    show_pieces()
    show_faces()


def open_of(tag):
    return SPEC_OF[tag].get("open", 72)


def set_open(deg):
    """every door open by deg (each at most its own "open"); deg "full": each door fully open"""
    for tag, objs in DOORS.items():
        M = door_matrix(tag, open_of(tag) if deg == "full" else min(deg, open_of(tag)))
        for o in objs:
            o.matrix_world = M @ BASE_MW[o.name]
    bpy.context.view_layer.update()


# --- does the swing hit the body? --------------------------------------------------------------------------------------
def bvh_of(objs):
    verts, polys = [], []
    for o in objs:
        M = o.matrix_world
        off = len(verts)
        verts.extend([tuple(M @ v.co) for v in o.data.vertices])
        polys.extend([[off + i for i in p.vertices] for p in o.data.polygons])
    return BVHTree.FromPolygons(verts, polys, all_triangles=False, epsilon=0.0), verts, polys


def swing_check():
    body_objs = [o for o in BODY if len(o.data.polygons)]
    body_bvh, _, _ = bvh_of(body_objs)
    rows = []
    top = max(open_of(t) for t in DOORS)
    for deg in sorted({0, 10, 20, 30, 40, 50, 60, job.get("open", 72)} | {open_of(t) for t in DOORS} | {top}):
        set_open(deg)
        bvhs = {}
        for tag, objs in DOORS.items():
            d_bvh, dv, dp = bvh_of(objs)
            bvhs[tag] = (d_bvh, dv, dp)
            hits = d_bvh.overlap(body_bvh)
            # (where: the door's faces that touch)
            pts = np.array([np.mean([dv[i] for i in dp[a]], 0) for a, _ in hits]) if hits else np.zeros((0, 3))
            where = ""
            if len(pts):
                lo_, hi_ = pts.min(0), pts.max(0)
                where = " at x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f" % (lo_[0], hi_[0], lo_[1], hi_[1], lo_[2], hi_[2])
            rows.append((deg, tag, len(hits), where))
        # (a front and a rear door on one side must not touch each other either)
        for a_ in DOORS:
            for b_ in DOORS:
                if a_ < b_ and a_[0] == b_[0]:
                    hits = bvhs[a_][0].overlap(bvhs[b_][0])
                    rows.append((deg, a_ + "-" + b_, len(hits), ""))
    set_open(0)
    for deg, tag, n, where in rows:
        print("DOORS swing %3d deg %s: %d face pairs touch%s" % (deg, tag, n, where))
    return rows


# --- renders -------------------------------------------------------------------------------------------------------------
def cull_backfaces():
    """job "cull": the renders show only the front of each face, as Roblox draws them (a back face lets you see through)"""
    for mat in bpy.data.materials:
        if not mat.use_nodes or mat.get("culled"):
            continue
        nt = mat.node_tree
        out = next((n for n in nt.nodes if n.type == "OUTPUT_MATERIAL" and n.is_active_output), None)
        if out is None or not out.inputs["Surface"].is_linked:
            continue
        link = out.inputs["Surface"].links[0]
        src = link.from_socket
        geo = nt.nodes.new("ShaderNodeNewGeometry")
        tr = nt.nodes.new("ShaderNodeBsdfTransparent")
        mix = nt.nodes.new("ShaderNodeMixShader")
        nt.links.remove(link)
        nt.links.new(geo.outputs["Backfacing"], mix.inputs[0])
        nt.links.new(src, mix.inputs[1])
        nt.links.new(tr.outputs[0], mix.inputs[2])
        nt.links.new(mix.outputs[0], out.inputs["Surface"])
        mat["culled"] = True


def setup_render():
    if MODE == "quick":
        # (mode "quick", 2026-11-09: the same shots in Workbench with the pictures, a few seconds each, to try a job)
        sc.render.engine = "BLENDER_WORKBENCH"
        sh = sc.display.shading
        sh.light = "STUDIO"
        sh.color_type = "TEXTURE"
        sh.show_backface_culling = bool(job.get("cull"))
        sc.world = bpy.data.worlds.new("w")
        # (no ground in quick: wherever the sky shows through the car it is magenta with "probe_ground")
        sc.world.color = (1, 0, 1) if job.get("probe_ground") else (0.55, 0.75, 0.95)
        cam = bpy.data.cameras.new("c")
        co = bpy.data.objects.new("cam", cam)
        sc.collection.objects.link(co)
        sc.camera = co
        sc.render.resolution_x, sc.render.resolution_y = 1280, 800
        sc.render.image_settings.file_format = "PNG"
        return cam, co
    if job.get("cull"):
        cull_backfaces()
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.8, 0.84, 0.9, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 1.0
    sun = bpy.data.lights.new("sun", "SUN")
    sun.energy = 2.5
    so = bpy.data.objects.new("sun", sun)
    so.rotation_euler = (0.8, 0.2, 0.9)
    sc.collection.objects.link(so)
    for p in job.get("lamps", []):
        ld = bpy.data.lights.new("lamp", "POINT")
        ld.energy = p[3] if len(p) > 3 else 60
        ld.shadow_soft_size = 0.3
        lo_ = bpy.data.objects.new("lamp", ld)
        lo_.location = p[:3]
        sc.collection.objects.link(lo_)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, 0))
    if job.get("probe_ground"):
        # (view: a glowing magenta ground, so anywhere you can see the ground through the car shows)
        g = bpy.context.active_object
        gm = bpy.data.materials.new("probe_ground")
        gm.use_nodes = True
        gm.node_tree.nodes["Principled BSDF"].inputs["Emission Color"].default_value = (1, 0, 1, 1)
        gm.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 2.0
        g.data.materials.append(gm)
        g.visible_diffuse = g.visible_glossy = g.visible_transmission = g.visible_volume_scatter = False
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = job.get("samples", 20)
    sc.cycles.use_denoising = True
    cam = bpy.data.cameras.new("c")
    co = bpy.data.objects.new("cam", cam)
    sc.collection.objects.link(co)
    sc.camera = co
    sc.render.resolution_x, sc.render.resolution_y = 1280, 800
    sc.render.image_settings.file_format = "PNG"
    return cam, co


def test_paint():
    """job "test_paint": [r, g, b] (2026-12-08, the black GT-R): mode quick only, the paint parts drawn in a light colour so
    the renders show the shut lines and any piece left behind (the export never sees it)"""
    col = job.get("test_paint")
    if not col or MODE != "quick" or getattr(test_paint, "done", False):
        return
    test_paint.done = True
    mats = set()
    for o in bpy.data.objects:
        if o.type == "MESH" and re.sub(r"^D[LR]\d*__", "", base(o.name)).startswith("Body_Paint"):
            for m in o.data.materials:
                if m:
                    mats.add(m)
    for m in mats:
        if m.use_nodes:
            for n in m.node_tree.nodes:
                if n.type == "BSDF_PRINCIPLED":
                    for l in list(n.inputs["Base Color"].links):
                        m.node_tree.links.remove(l)
                    n.inputs["Base Color"].default_value = (*col, 1)
        m.diffuse_color = (*col, 1)
    print("DOORS test paint on", len(mats), "materials")


def render(tag, shots):
    cam, co = setup_render() if not sc.camera else (sc.camera.data, sc.camera)
    test_paint()
    for shot in shots:
        cam.lens = shot.get("lens", 35)
        # (a section: "ortho" = width in metres, "clip" = [near, far] from the eye)
        cam.type = "ORTHO" if shot.get("ortho") else "PERSP"
        if shot.get("ortho"):
            cam.ortho_scale = shot["ortho"]
        if not hasattr(render, "clip0"):
            render.clip0 = (cam.clip_start, cam.clip_end)
        cam.clip_start, cam.clip_end = shot.get("clip", render.clip0)
        eye, look = Vector(shot["eye"]), Vector(shot["look"])
        co.location = eye
        co.rotation_euler = (look - eye).normalized().to_track_quat("-Z", "Y").to_euler()
        hide = shot.get("hide_doors", False)
        for tag_, objs in DOORS.items():
            for o in objs:
                # ("hide_doors": "L" hides only the left side's doors)
                o.hide_render = tag_.startswith(hide) if isinstance(hide, str) else hide
        # (shot "only_doors": the body hidden, to look at a door's own pieces)
        only = shot.get("only_doors", False)
        for o in BODY + COVER + EXTRA:
            o.hide_render = only
        set_open(shot.get("angle", 0))
        sc.render.filepath = "%s_%s_%s.png" % (PREFIX, shot["name"], tag)
        bpy.ops.render.render(write_still=True)
    set_open(0)
    for objs in DOORS.values():
        for o in objs:
            o.hide_render = False
    for o in BODY + COVER + EXTRA:
        o.hide_render = False
    print("DOORS rendered", tag, len(shots))


def search():
    """job "search": {"x": [...], "y": [...], "z": [...], "yaw": [...], "down": [...], "angles": [...]}: hinge spots and
    axis tilts tried on the left door; prints the ones whose swing touches the body least"""
    S = job["search"]
    body_objs = [o for o in BODY if len(o.data.polygons)]
    body_bvh, _, _ = bvh_of(body_objs)
    verts, polys = [], []
    for o in DOORS[S.get("door", "L")]:
        M = o.matrix_world
        off = len(verts)
        verts.extend([tuple(M @ v.co) for v in o.data.vertices])
        polys.extend([[off + i for i in p.vertices] for p in o.data.polygons])
    V = np.array(verts)
    rows = []
    for hx in S["x"]:
        for hy in S["y"]:
            for hz in S["z"]:
                for yaw in S["yaw"]:
                    for down in S["down"]:
                        b_, g_ = math.radians(yaw), math.radians(down)
                        a = Vector((math.cos(g_) * math.cos(b_), math.cos(g_) * math.sin(b_), -math.sin(g_)))
                        h = np.array([hx, hy, hz])
                        total, worst = 0, 0
                        for deg in S["angles"]:
                            R = np.array(Quaternion(a, math.radians(deg)).to_matrix())
                            W = (R @ (V - h).T).T + h
                            bvh = BVHTree.FromPolygons(W.tolist(), polys, all_triangles=False, epsilon=0.0)
                            n = len(bvh.overlap(body_bvh))
                            total += n
                            worst = max(worst, n)
                        # how far the door's rear end moves out at full open (a real one stays close to the body)
                        R = np.array(Quaternion(a, math.radians(S["angles"][-1])).to_matrix())
                        W = (R @ (V - h).T).T + h
                        out_ = W[:, 0].max() - V[:, 0].max()
                        rows.append((total, worst, out_, hx, hy, hz, yaw, down))
    rows.sort()
    for r in rows[:25]:
        print("DOORS search total %5d worst %4d out %.2f  hinge [%.3f, %.3f, %.3f] yaw %g down %g" % r)


def who_hits(deg):
    """which door pieces touch which body parts at that angle (the left door)"""
    set_open(deg)
    body_objs = [o for o in BODY if len(o.data.polygons)]
    fmap = []
    verts, polys = [], []
    for o in body_objs:
        M = o.matrix_world
        off = len(verts)
        verts.extend([tuple(M @ v.co) for v in o.data.vertices])
        for p in o.data.polygons:
            polys.append([off + i for i in p.vertices])
            fmap.append((o, p.index))
    body_bvh = BVHTree.FromPolygons(verts, polys, all_triangles=False, epsilon=0.0)
    dv, dp, dmap = [], [], []
    for o in DOORS[job.get("hit_door", "L")]:
        M = o.matrix_world
        off = len(dv)
        dv.extend([tuple(M @ v.co) for v in o.data.vertices])
        for p in o.data.polygons:
            dp.append([off + i for i in p.vertices])
            dmap.append((o, p.index))
    d_bvh = BVHTree.FromPolygons(dv, dp, all_triangles=False, epsilon=0.0)
    pairs = d_bvh.overlap(body_bvh)
    groups = {}
    for a, b in pairs:
        do, _ = dmap[a]
        bo, bi = fmap[b]
        dc = np.mean([dv[i] for i in dp[a]], 0)
        bc = np.mean([verts[i] for i in polys[b]], 0)
        key = (base(do.name), base(bo.name))
        g = groups.setdefault(key, [])
        g.append((dc, bc, np.array([verts[i] for i in polys[b]])))
    for (dn, bn), g in sorted(groups.items(), key=lambda kv: -len(kv[1])):
        d = np.array([x[0] for x in g])
        b = np.array([x[1] for x in g])
        bp = np.vstack([x[2] for x in g])
        print("DOORS hits %3d deg: %-28s x %-28s %4d pairs; door at %s, body at %s (body faces x %.3f..%.3f y %.3f..%.3f z %.3f..%.3f)" % (
              deg, dn, bn, len(g), np.round(d.mean(0), 3).tolist(), np.round(b.mean(0), 3).tolist(),
              bp[:, 0].min(), bp[:, 0].max(), bp[:, 1].min(), bp[:, 1].max(), bp[:, 2].min(), bp[:, 2].max()))
    set_open(0)


def show_hits():
    """job "show_hits": [angles]: the body faces the left door touches at those angles, in magenta for the renders"""
    angles = job.get("show_hits")
    if not angles:
        return
    body_objs = [o for o in BODY if len(o.data.polygons)]
    verts, polys, fmap = [], [], []
    for o in body_objs:
        M = o.matrix_world
        off = len(verts)
        verts.extend([tuple(M @ v.co) for v in o.data.vertices])
        for p in o.data.polygons:
            polys.append([off + i for i in p.vertices])
            fmap.append((o, p.index))
    body_bvh = BVHTree.FromPolygons(verts, polys, all_triangles=False, epsilon=0.0)
    hit = {}
    for deg in angles:
        set_open(deg)
        d_bvh, _, _ = bvh_of(DOORS[job.get("hit_door", "L")])
        for a, b in d_bvh.overlap(body_bvh):
            o, fi = fmap[b]
            hit.setdefault(o, set()).add(fi)
    set_open(0)
    mat = bpy.data.materials.new("hit")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (1, 0, 1, 1)
    bsdf.inputs["Emission Color"].default_value = (1, 0, 1, 1)
    bsdf.inputs["Emission Strength"].default_value = 1.0
    mat.diffuse_color = (1, 0, 1, 1)
    for o, faces in hit.items():
        o.data.materials.append(mat)
        mi = len(o.data.materials) - 1
        for fi in faces:
            o.data.polygons[fi].material_index = mi
        print("DOORS hit faces", base(o.name), len(faces))


def holes():
    """mode "holes": with the doors up, rays from many spots round the left side into the opening; the ones that reach the
    ground under the car went through a hole Roblox would show (one-sided faces count only from their front, as in
    Roblox). Prints where those rays cross the jamb planes, grouped in 5 cm cells."""
    set_open("full")
    objs = [o for o in BODY if len(o.data.polygons)] + COVER + [o for t in LEFT for o in DOORS[t]]
    verts, polys, norms = [], [], []
    for o in objs:
        M = o.matrix_world
        N3 = M.to_3x3()
        off = len(verts)
        verts.extend([tuple(M @ v.co) for v in o.data.vertices])
        for p in o.data.polygons:
            polys.append([off + i for i in p.vertices])
            norms.append(np.array(tuple((N3 @ p.normal).normalized())))
    bvh = BVHTree.FromPolygons(verts, polys, all_triangles=False, epsilon=0.0)
    owner = []
    for o in objs:
        owner.extend([base(o.name)] * len(o.data.polygons))
    for e, t in job.get("debug_rays", []):
        e, t = Vector(e), Vector(t)
        o_, d = e.copy(), (Vector(t) - e).normalized()
        for _ in range(20):
            hit, n, idx, dist = bvh.ray_cast(o_, d)
            if hit is None:
                print("DOORS ray", tuple(e), "->", tuple(t), ": escapes")
                break
            front = float(np.dot(norms[idx], np.array(tuple(d)))) < 0
            print("DOORS ray hit %-26s %s at (%.3f, %.3f, %.3f)" % (owner[idx], "FRONT" if front else "back ", *hit))
            if front:
                break
            o_ = hit + d * 1e-4
    glass = [re.match(r"(D[LR]\d*__)?SeeThrough", o2) is not None for o2 in owner]
    H = job.get("holes", {})
    # (job "holes": {"eyes": [xs, ys, zs], "targets": [[xs, ys, zs], ...], "ground": [x0, x1, y0, y1]}; in "targets" a
    # {"from", "to", "step"} is a range; without it: the Aventadors' spots, 2026-11-09: other cars' doors sit elsewhere)
    if "eyes" in H:
        ex, ey, ez = H["eyes"]
        eyes = [Vector((x, y, z)) for x in ex for y in ey for z in ez]
    else:
        eyes = [Vector((x, y, z)) for x in (1.8, 2.6, 3.4) for y in (-2.4, -1.6, -0.8, 0.0, 0.8, 1.6) for z in (0.5, 0.9, 1.4, 2.0)]
    if "targets" in H:
        targets = []
        for tx, ty, tz in H["targets"]:
            rng = lambda v: list(np.arange(v["from"], v["to"], v["step"])) if isinstance(v, dict) else v
            targets += [Vector((x, y, z)) for x in rng(tx) for y in rng(ty) for z in rng(tz)]
    else:
        targets = [Vector((x, y, z)) for x in (0.7, 0.85) for y in np.arange(-1.0, 0.45, 0.05) for z in np.arange(0.15, 0.95, 0.05)]
        # (2026-11-08, owner saw the front jamb by the wheel see-through on the SV: the front and rear ends of the opening
        # too, and any ray that went through a back face and then left the car counts, wherever it lands)
        targets += [Vector((x, y, z)) for x in (0.8, 0.9, 1.0) for y in np.arange(-1.3, -0.85, 0.05) for z in np.arange(0.15, 0.95, 0.05)]
        targets += [Vector((x, y, z)) for x in (0.8, 0.9, 1.0) for y in np.arange(0.2, 0.6, 0.05) for z in np.arange(0.15, 0.95, 0.05)]
    gx0, gx1, gy0, gy1 = H.get("ground", [0.3, 0.95, -1.05, 0.5])
    cells = {}
    ray_of = {}
    for e in eyes:
        for t in targets:
            o = e.copy()
            d = (t - e).normalized()
            last = None
            first = None
            blocked = False
            for _ in range(60):
                hit, n, idx, dist = bvh.ray_cast(o, d)
                if hit is None:
                    break
                if not glass[idx] and (DOUBLE or float(np.dot(norms[idx], np.array(tuple(d)))) < 0):  # a front face (or any face, "holes2"): the ray stops
                    blocked = True
                    break
                if not glass[idx]:
                    last = (hit.copy(), owner[idx])
                    first = first or last
                o = hit + d * 1e-4
            else:
                blocked = True
            if blocked:
                continue
            if first is not None:
                # (went through the back of a face and out of the car: the sky or the ground shows there in Roblox)
                p = first[0]
                key = (round(p.x * 20) / 20, round(p.y * 20) / 20, round(p.z * 20) / 20, first[1])
                cells[key] = cells.get(key, 0) + 1
                ray_of[key] = (tuple(round(v, 3) for v in e), tuple(round(v, 3) for v in t))
                continue
            if d.z >= 0:
                continue
            g = e + d * (-e.z / d.z)
            if DOUBLE:
                # ("holes2", 2026-12-08: in Roblox every car MeshPart is DoubleSided, so only a real gap shows: a ray that
                # met no face at all and came out under the car; it is a hole if it crossed the sill line above the floor)
                if d.x < 0 and gy0 < g.y < gy1 and -H.get("sill_x", 0.62) < g.x < H.get("sill_x", 0.62):
                    s_ = e + d * ((H.get("sill_x", 0.62) - e.x) / d.x)
                    if s_.z > H.get("floor_z", 0.3):
                        key = (round(s_.x * 20) / 20, round(s_.y * 20) / 20, round(s_.z * 20) / 20, "gap")
                        cells[key] = cells.get(key, 0) + 1
                        ray_of[key] = (tuple(round(v, 3) for v in e), tuple(round(v, 3) for v in t))
                continue
            if gx0 < g.x < gx1 and gy0 < g.y < gy1:
                # (through the floor of the opening or the jamb: where it last went through a back face)
                p = last[0] if last else g
                key = (round(p.x * 20) / 20, round(p.y * 20) / 20, round(p.z * 20) / 20, last[1] if last else "-")
                cells[key] = cells.get(key, 0) + 1
    # (rays with no back face on the way ("-") went under the car to the ground: not a hole)
    real = {k: n for k, n in cells.items() if k[3] != "-"}
    for k, n in sorted(real.items(), key=lambda kv: -kv[1])[:60]:
        print("DOORS hole through (%.2f, %.2f, %.2f) %s: %d rays%s" % (k[0], k[1], k[2], k[3], n,
              ("  e.g. eye %s -> %s" % ray_of[k]) if k in ray_of else ""))
    print("DOORS holes:", len(real), "cells,", sum(real.values()), "rays (and", sum(cells.values()) - sum(real.values()), "under the car)")
    set_open(0)


def piece_at():
    """mode "piece": job "piece_at": [[part, x, y, z], ...]: the body part's loose piece nearest that spot (the middle of its
    box, as "repaint" and "show" want it, its size and how many points)"""
    for spec in job.get("piece_at", []):
        for o in BODY:
            if base(o.name) != spec[0] or not len(o.data.polygons):
                continue
            comps, co = loose_pieces(o)
            want = np.array(spec[1:4])
            best = min(comps, key=lambda comp: np.min(np.linalg.norm(co[comp] - want, axis=1)))
            p = co[best]
            mid = (p.min(0) + p.max(0)) / 2
            print("DOORS piece at %s: %s middle [%.4f, %.4f, %.4f] size [%.3f, %.3f, %.3f] points %d, nearest %.3f" % (
                spec[1:4], spec[0], *mid, *(p.max(0) - p.min(0)), len(best), np.min(np.linalg.norm(p - want, axis=1))))


if MODE == "piece":
    piece_at()
    sys.exit(0)
if MODE in ("holes", "holes2"):
    DOUBLE = MODE == "holes2"
    holes()
    sys.exit(0)
if MODE == "search":
    search()
    sys.exit(0)
if MODE in ("view", "quick"):
    show_hits()
if MODE == "hits":
    for deg in job.get("hit_angles", [0, 30, 60]):
        who_hits(deg)
    sys.exit(0)

if job.get("save_blend") and MODE == "quick":
    # (to look at the result in Blender: the doors closed, the jamb and covers made)
    bpy.ops.wm.save_as_mainfile(filepath=job["save_blend"], copy=True)
swing = swing_check()
if job.get("shots") and MODE in ("view", "build", "quick"):
    render("doors", job["shots"])
if MODE != "build":
    sys.exit(0)

# --- export --------------------------------------------------------------------------------------------------------------
report = {"doors": {}, "parts": {}}
obs = []
for o in BODY:
    if any(o in objs for objs in DOORS.values()):
        continue
    if BEFORE.get(o.name) and box_of(o) and box_of(o) != BEFORE[o.name] or (BEFORE.get(o.name) and len(o.data.polygons) < 1):
        pass
changed = set()
for tag, objs in DOORS.items():
    for d in objs:
        changed.add(d.name.split("__", 1)[1])
for o in BODY:
    if base(o.name) in changed:
        box = box_of(o)
        if box is None:
            # (the doors took the whole part, e.g. a part that is only the two mirrors: Studio drops it)
            report["parts"][base(o.name)] = {"before": BEFORE[o.name], "after": None, "faces": 0}
            continue
        report["parts"][base(o.name)] = {"before": BEFORE[o.name], "after": list(box), "faces": len(o.data.polygons)}
        obs.append(o)
for tag, objs in DOORS.items():
    h, a = hinge(tag)
    report["doors"][tag] = {"hinge": list(h), "axis": list(a), "open": open_of(tag), "parts": {}}
    for d in objs:
        lo, hi = box_of(d)
        report["doors"][tag]["parts"][d.name] = {"part": d.name.split("__", 1)[1], "after": [lo, hi], "faces": len(d.data.polygons)}
        obs.append(d)
if COVER:
    rgb = job["cover"].get("color", [0.02, 0.02, 0.02])
    report["covers"] = {}
    for cv in COVER:
        lo, hi = box_of(cv)
        report["covers"][cv.name] = {"after": [lo, hi], "faces": len(cv.data.polygons), "color": rgb}
        obs.append(cv)
report["swing"] = [list(r) for r in swing]
for o in obs:
    W = o.matrix_world.copy()
    o.parent = None
    o.data.transform(W)
    o.matrix_world = Matrix.Identity(4)
for o in list(bpy.data.objects):
    if o not in obs:
        bpy.data.objects.remove(o)
for o in obs:
    o.name = base(o.name) if not o.name.startswith("D") or "__" not in o.name else o.name
bpy.ops.object.select_all(action="DESELECT")
for o in obs:
    o.select_set(True)
bpy.context.view_layer.objects.active = obs[0]
out = os.path.join(ROOT, job["out"])
os.makedirs(os.path.dirname(out), exist_ok=True)
bpy.ops.export_scene.fbx(filepath=out, use_selection=True, object_types={"MESH"}, global_scale=1.0, apply_unit_scale=True,
                         bake_space_transform=False, axis_forward="-Z", axis_up="Y", mesh_smooth_type="FACE", use_mesh_modifiers=False,
                         path_mode="STRIP")
# (read back and written again, as details.py: Open Cloud refused some first exports)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=out, axis_forward="-Z", axis_up="Y")
for o in bpy.data.objects:
    o.select_set(o.type == "MESH")
bpy.ops.export_scene.fbx(filepath=out, use_selection=True, object_types={"MESH"}, axis_forward="-Z", axis_up="Y",
                         mesh_smooth_type="FACE", path_mode="STRIP")
json.dump(report, open(out + ".json", "w"), indent=0)
print("DOORS wrote", out, os.path.getsize(out) // 1024, "KB")
