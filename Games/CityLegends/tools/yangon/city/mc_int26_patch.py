"""mc_int26_patch.py (2026-12-24): the 2026 Myanmar Plaza atrium and Melia lobby (mc_int2026.py) as a patch on the placed
Myanmar Centre: no full re-export (its flicker pass runs out of memory). The mall is built twice (MC_INT26 off / on);
the triangle difference decides everything:
  * placed meshes that lose triangles are rewritten from their LATEST glb (mc1.glb, then the later patches), found by
    centroid; new triangles of an old group join that group's mesh; a mesh left empty is only listed ("destroy");
  * the new groups (mc_int2026.GROUPS26) are merged by look into a few meshes that are white in Studio and carry their
    colours, and baked soft shadows, in the vertex colours (classes MIX, FAB, OAK, MBL, GRA); glass, neon and picture
    groups stay single; one set of meshes for the mall (tag i26m), one for the Melia (i26h);
  * collision boxes and lights: the old ones that are gone, the new ones.

    YANGON_SCALE=1to1 python mc_int26_patch.py geo      -> build/landmarks/p1_refit/int26/scene.json
    blender -b --factory-startup --python mc_int26_bake.py -- <int26 folder>              -> ao.json (+ preview pictures)
    YANGON_SCALE=1to1 python mc_int26_patch.py write    -> imports/sync/landmarks/mc1/mc1_int26_<n>.glb + mc1_int26.json
Studio: tools/yangon/MCInteriors2026.luau.
"""
import glob
import importlib.util
import json
import math
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
os.environ["YANGON_SCALE"] = "1to1"
import landmark_glb3d as LG  # noqa: E402
import onetoone as X1  # noqa: E402
from flicker_check import check, _n as fn  # noqa: E402
from glb import Mesh, check_glb, code, write_glb  # noqa: E402
from mc_portal_strip import D, read  # noqa: E402

WORK = os.path.join(HERE, "..", "..", "..", "build", "landmarks", "p1_refit", "int26")
OUT = os.path.join(D, "mc1_int26.glb")
MELIA_Z = 27640.0          # world Z: the Melia hall lies south of this, the atrium north of it
WHITE_FLOOR = ("MAR", "CAR")   # the mall's floors wear the granite variant now: white vertex colours, the Part has the tint
TESS = {"OKW": 5.0, "MWV": 6.0, "RGB": 4.0}
CLASS = {("SmoothPlastic", None): "MIX", ("Ground", None): "MIX", ("Metal", None): "MIX", ("Fabric", None): "FAB",
         ("Wood", "YgnOakVeneer"): "OAK", ("Marble", "YgnMarbleVein"): "MBL", ("Granite", "YgnGranitePolished"): "GRA"}
PICT = ("SG1", "SG2", "RB1", "RB3")


def load(flag):
    os.environ["MC_INT26"] = "1" if flag else "0"
    name = "_mc3d_%s" % ("new" if flag else "old")
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, "mc3d.py"))
    m = importlib.util.module_from_spec(spec)
    sys.modules[name] = m
    spec.loader.exec_module(m)
    assert m.ONE and m.INT26 == flag
    m.build()
    return m


def W(p, y0):
    return (round(X1.OX1 + p[0], 4), round(y0 + p[2], 4), round(X1.OZ1 - p[1], 4))


def cen(t):
    return tuple(sum(p[q] for p in t) / 3 for q in range(3))


def world(m):
    y0 = m.LAY["ground"]["y0"]
    return {grp: [tuple(W(p, y0) for p in t) for t in ts] for grp, ts in m.g.g.items()}


def class_of(grp, G26):
    mat, rgb, tr, rf, sh, var = G26[grp]
    return grp if tr > 0 or mat == "Neon" or grp in PICT else CLASS[(mat, var)]


def tess(t, col, L):
    """Split every edge longer than L at its middle (the rule looks at the edge only, so neighbours stay joined)."""
    out, stack = [], [(t, col)]
    while stack:
        (a, b, c), (ca, cb, cc) = stack.pop()
        e = [(math.dist(a, b), 0), (math.dist(b, c), 1), (math.dist(c, a), 2)]
        m, i = max(e)
        if m <= L:
            out.append(((a, b, c), (ca, cb, cc)))
            continue
        P, C = [a, b, c], [ca, cb, cc]
        p, q, r = P[i], P[(i + 1) % 3], P[(i + 2) % 3]
        cp, cq, cr = C[i], C[(i + 1) % 3], C[(i + 2) % 3]
        lo, hi = sorted((p, q))
        mid = tuple((lo[k] + hi[k]) / 2 for k in range(3))
        cm = tuple((cp[k] + cq[k]) / 2 for k in range(3))
        stack += [((p, mid, r), (cp, cm, cr)), ((mid, q, r), (cm, cq, cr))]
    return out


def geo():
    os.makedirs(WORK, exist_ok=True)
    old, new = load(False), load(True)
    I = new.I26
    y0 = new.LAY["ground"]["y0"]
    TO, TN = world(old), world(new)
    removed, added = {}, {}
    for grp in sorted(set(TO) | set(TN)):
        if grp in I.GROUPS26:
            continue
        so, sn = set(TO.get(grp, ())), set(TN.get(grp, ()))
        r = [t for t in TO.get(grp, ()) if t not in sn]
        a = [t for t in TN.get(grp, ()) if t not in so]
        if r or a:
            removed[grp], added[grp] = r, a
    # the new looks: [group, triangle, 3 colours, uvs or None]
    items = []
    for grp in I.GROUPS26:
        rgb = I.GROUPS26[grp][1]
        for t in TN.get(grp, ()):
            for q, c in (tess(t, (rgb,) * 3, TESS[grp]) if grp in TESS else [(t, (rgb,) * 3)]):
                items.append([grp, q, c, None])
        for t, cols in I.VCOL.get(grp, ()):
            items.append([grp, tuple(W(p, y0) for p in t), tuple(tuple(rgb[k] * c[k] / 255 for k in range(3)) for c in cols), None])
        for t, uv in I.UVTRI.get(grp, ()):
            items.append([grp, tuple(W(p, y0) for p in t), (rgb,) * 3, uv])
    items = [it for it in items if fn(it[1])[1] > 1e-5]
    # ---- the flicker rule: new faces against each other and against what stays, nudged along their normal if needed
    G26 = I.GROUPS26

    def cells(t, c=2.0):
        """The 2-stud cells of a triangle's box, or None for a very big one."""
        r = [(math.floor(min(p[k] for p in t) / c - 0.05), math.floor(max(p[k] for p in t) / c + 0.05)) for k in range(3)]
        if (r[0][1] - r[0][0] + 1) * (r[1][1] - r[1][0] + 1) * (r[2][1] - r[2][0] + 1) > 4000:
            return None
        return [(x, y, z) for x in range(r[0][0], r[0][1] + 1) for y in range(r[1][0], r[1][1] + 1) for z in range(r[2][0], r[2][1] + 1)]
    near = set()
    for it in items:
        near.update(cells(it[1]) or ())
    for ts in added.values():
        for t in ts:
            near.update(cells(t) or ())
    ext = [(min(c[k] for c in near) * 2.0 - 2, max(c[k] for c in near) * 2.0 + 4) for k in range(3)]
    fixed, occl = [], []
    for grp, ts in TN.items():
        if grp in G26:
            continue
        for t in ts:
            if any(max(p[k] for p in t) < ext[k][0] or min(p[k] for p in t) > ext[k][1] for k in range(3)):
                continue
            occl.append((t, grp))
            c = cells(t)
            if c is None or any(q in near for q in c):
                fixed.append((t, "old:" + grp))
    print("new", len(items), "old faces near them", len(fixed), "of", len(occl), flush=True)
    aset = {t for ts in added.values() for t in ts}
    for rnd in range(6):
        cur = [(tuple(it[1]), it[0]) for it in items] + fixed
        kept = [q for q, (t, _k) in enumerate(cur) if (lambda r: r[0] is not None and r[1] >= 1e-4)(fn(t))]
        bad = [(kept[i], kept[j], gp, ar) for i, j, gp, ar in check(cur)[0]]
        bad = [b for b in bad if b[0] < len(items) or b[1] < len(items) or cur[b[0]][0] in aset or cur[b[1]][0] in aset]
        if rnd == 0:
            pairs = {}
            for i, j, gp, ar in bad:
                k = tuple(sorted((cur[i][1], cur[j][1])))
                e = pairs.setdefault(k, [0, 0.0, None])
                e[0] += 1
                e[1] += ar
                e[2] = tuple(round(v, 1) for v in cen(cur[i][0]))
            print("flicker pairs before the nudge:", len(bad))
            for k, v in sorted(pairs.items(), key=lambda kv: -kv[1][1])[:40]:
                print("   ", k, v[0], round(v[1], 2), v[2])
        print("round", rnd, "pairs", len(bad), flush=True)
        if not bad:
            break
        done = set()
        for i, j, gp, ar in bad:
            ai, aj = fn(cur[i][0])[1], fn(cur[j][0])[1]
            m_ = i if (i < len(items) and (j >= len(items) or ai <= aj)) else j
            if m_ >= len(items) or m_ in done:
                continue
            done.add(m_)
            n = fn(cur[m_][0])[0]
            items[m_][1] = tuple(tuple(p[k] + n[k] * 0.07 for k in range(3)) for p in items[m_][1])
    # ---- collision and lights
    rnd3 = lambda b: tuple(round(v, 3) for v in b)
    ko, kn = {rnd3(b) for b in old.COLL}, {rnd3(b) for b in new.COLL}

    def bw(b):
        cx, cy, z0, sx, sy, sz, yaw = b[:7]
        return [round(X1.OX1 + cx, 3), round(y0 + z0 + sz / 2, 3), round(X1.OZ1 - cy, 3), round(sx, 3), round(sz, 3), round(sy, 3), round(yaw, 5)] \
            + ([round(b[7], 5)] if len(b) > 7 else [])
    drop = [bw(b) for b in old.COLL if rnd3(b) not in kn]
    addc = [bw(b) for b in new.COLL if rnd3(b) not in ko]
    L = lambda ms: {(d["kind"], W(d["p"], y0)) for d in ms.LIGHTS if not d.get("ground")}
    lo_, ln_ = L(old), L(new)
    texts = [dict(t, p=W(t["p"], y0), n=[t["n"][0], -t["n"][1]]) for t in I.TEXTS]
    data = {"items": items, "occl": [t for t, _ in occl], "fixed": [g for _, g in occl], "removed": removed, "added": added,
            "drop": drop, "add": addc, "lights_drop": sorted(lo_ - ln_), "lights_add": sorted(ln_ - lo_), "texts": texts, "y0": y0,
            "groups": {k: list(v) for k, v in G26.items()}}
    json.dump(data, open(os.path.join(WORK, "scene.json"), "w"))
    print("new triangles", len(items), "| old groups:", {g: (len(removed[g]), len(added[g])) for g in removed})
    print("collision drop", len(drop), "add", len(addc), "| lights drop", len(lo_ - ln_), "add", len(ln_ - lo_), "| texts", len(texts))


def latest():
    """The placed version of every mall mesh: key -> (file, name)."""
    out = {}
    for f in sorted(glob.glob(os.path.join(D, "*.glb")), key=os.path.getmtime):
        if "int26" in os.path.basename(f):
            continue
        b = open(f, "rb").read()
        js = json.loads(b[20:20 + struct.unpack("<I", b[12:16])[0]])
        for n in js["nodes"]:
            if "mesh" in n:
                out["_".join(n["name"].split("_")[:2])] = (f, n["name"])
    return out


def mesh_name(k, m):
    lo, hi = m.box()
    return code(k.split("_")[0], k.split("_")[1], [(lo[i] + hi[i]) / 2 for i in range(3)], [hi[i] - lo[i] for i in range(3)])


# mc1_corner.glb re-centred these meshes but kept the old box in their names: where they stand in Studio (24 Dec)
STANDS = {"CHR_mc1s8": (34940.9414, 74.11, 27376.6406), "DRK_mc1s12": (34884.6016, 210.5, 27570.748),
          "FAS_mc1s14": (34704.3398, 58.84, 27498.9785)}


def write():
    S = json.load(open(os.path.join(WORK, "scene.json")))
    ao = json.load(open(os.path.join(WORK, "ao.json")))["ao"]
    G26 = S["groups"]
    placed = latest()
    out, destroy, swap = [], [], []
    for grp in sorted(set(S["removed"]) | {"CAR"}):
        rem = [cen(t) for t in S["removed"].get(grp, [])]
        add = S["added"].get(grp, [])
        found = set()
        keys = [k for k in placed if k.split("_")[0] == grp and k.split("_")[1].startswith("mc1s")]
        assert keys, ("no placed mesh for", grp)
        for k in keys:
            f, name = placed[k]
            _, c0, P, N, U, C, T = read(f, k + "_")
            if k in STANDS:
                c0 = STANDS[k]
                name = code(grp, k.split("_")[1], c0, [max(q[i] for q in P) - min(q[i] for q in P) for i in range(3)])
            m, gone = Mesh(), 0
            tris = [[(c0[0] - P[i][0], c0[1] + P[i][1], c0[2] - P[i][2]) for i in T[q:q + 3]] for q in range(0, len(T), 3)]
            grid = {}
            for q, w in enumerate(tris):
                g = cen(w)
                grid.setdefault((round(g[0]), round(g[2])), []).append((q, g))
            pairs = []                                                    # nearest first, one to one (twin faces lie close)
            for i, r in enumerate(rem):
                if i in found:
                    continue
                for dx in (-1, 0, 1):
                    for dz in (-1, 0, 1):
                        for q, g in grid.get((round(r[0]) + dx, round(r[2]) + dz), ()):
                            if math.dist(r, g) < 0.3:
                                pairs.append((math.dist(r, g), i, q))
            out_t = set()
            for d_, i, q in sorted(pairs):
                if i not in found and q not in out_t:
                    found.add(i)
                    out_t.add(q)
            gone = len(out_t)
            for q, w in enumerate(tris):
                if q in out_t:
                    continue
                ids = T[3 * q:3 * q + 3]
                i0 = len(m.P)
                m.P += w
                m.N += [(-N[i][0], N[i][1], -N[i][2]) for i in ids]
                m.U += [U[i] for i in ids]
                m.C += [(255, 255, 255)] * 3 if grp in WHITE_FLOOR else [C[i][:3] for i in ids]
                m.T += [i0, i0 + 1, i0 + 2]
            if add and k == keys[-1]:
                assert len(m.T) // 3 + len(add) <= LG.MAX_TRIS
                for t in add:
                    m.tri(t[0], t[1], t[2], *LG.box_uv(t), (255, 255, 255) if grp in WHITE_FLOOR else LG.GROUPS[grp][1])
                add = []
            elif not gone and grp != "CAR":
                continue
            if m.T:
                nm = mesh_name(k, m)
                out.append((nm, m))
                swap.append({"old": name, "new": nm})
            else:
                destroy.append(name)
            print("%-12s gone %5d kept %5d %s" % (k, gone, len(m.T) // 3, os.path.basename(f)))
        lost = len(rem) - len(found)
        if lost:
            miss = [tuple(round(v, 1) for v in rem[i]) for i in range(len(rem)) if i not in found]
            print("   !! not in the placed meshes:", grp, lost, miss[:6])
    # ---- the new meshes
    B = {}
    for (grp, t, cols, uv), a in zip(S["items"], ao):
        cls = class_of(grp, G26)
        reg = "h" if sum(p[2] for p in t) / 3 > MELIA_Z else "m"
        parts = B.setdefault((cls, reg), [Mesh()])
        if len(parts[-1].T) // 3 >= LG.MAX_TRIS:
            parts.append(Mesh())
        m = parts[-1]
        merged = cls in ("MIX", "FAB", "OAK", "MBL", "GRA")
        t = [tuple(p) for p in t]
        i = len(m.P)
        m.tri(t[0], t[1], t[2], *(uv or LG.box_uv(t)), (255, 255, 255))
        if merged and len(m.P) > i:
            for k in range(3):
                sh = max(a[k], 0.74) if grp in TESS else a[k]              # a wall point hidden behind a picture must not smudge 5 studs of wall
                m.C[i + k] = tuple(int(max(0, min(255, round(cols[k][j] * sh)))) for j in range(3))
    looks = {}
    for (cls, reg), parts in sorted(B.items()):
        for j, m in enumerate(parts):
            nm = mesh_name("%s_i26%s%d" % (cls, reg, j), m)
            out.append((nm, m))
            if cls in G26:
                mat, rgb, tr, rf, sh, var = G26[cls]
            else:
                mat, var = [(k[0], k[1]) for k, v in CLASS.items() if v == cls][0]
                rgb, tr = (255, 255, 255), 0.0
            looks[nm] = {"mat": mat, "rgb": rgb, "tr": tr, "var": var}
            print("%-12s %5d tris" % ("%s_i26%s%d" % (cls, reg, j), len(m.T) // 3))
    for f in glob.glob(os.path.join(D, "mc1_int26_*.glb")):
        os.remove(f)
    files, pack, size = [], [], 0
    for nm, m in out + [(None, None)]:
        w = 0 if m is None else len(m.P) * 36 + len(m.T) * 4
        if pack and (m is None or size + w > 4_300_000):
            path = OUT.replace(".glb", "_%d.glb" % (len(files) + 1))
            info = write_glb(path, pack, generator="mc_int26_patch.py")
            n, bad = check_glb(path, info)
            print(os.path.basename(path), n, "meshes", os.path.getsize(path), "bytes", "bad" if bad else "ok", bad or "")
            files.append(os.path.basename(path))
            pack, size = [], 0
        if m is not None:
            pack.append((nm, m))
            size += w
    sync = os.path.dirname(os.path.dirname(D))                            # the new meshes alone, for M.refresh: under 5 MB a file
    for f in glob.glob(os.path.join(sync, "int26_new_*.glb")):
        os.remove(f)
    new, pack, size, no = [o for o in out if o[0].split("_")[1].startswith("i26")], [], 0, 0
    for nm, m in new + [(None, None)]:
        w = 0 if m is None else len(m.P) * 36 + len(m.T) * 4
        if pack and (m is None or size + w > 4_300_000):
            no += 1
            path = os.path.join(sync, "int26_new_%d.glb" % no)
            n, bad = check_glb(path, write_glb(path, pack, generator="mc_int26_patch.py"))
            print(os.path.basename(path), n, "meshes", os.path.getsize(path), "bytes", bad or "ok")
            pack, size = [], 0
        if m is not None:
            pack.append((nm, m))
            size += w
    json.dump({"files": files, "swap": swap, "destroy": destroy, "looks": looks, "drop": S["drop"], "add": S["add"],
               "lights_drop": S["lights_drop"], "lights_add": S["lights_add"], "texts": S["texts"]},
              open(OUT.replace(".glb", ".json"), "w"))
    print("meshes", len(out), "(swapped", len(swap), "+ new", len(looks), ") destroy", len(destroy))


if __name__ == "__main__":
    {"geo": geo, "write": write}[sys.argv[1]]()
