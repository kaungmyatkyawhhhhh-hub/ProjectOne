"""shop_signs.py (2026-12-26): readable Burmese + English shop signs on the ordinary (kit) buildings of the 1:1 Yangon.

    python shop_signs.py extract <place.rbxl>   read-only: the kit data, the KeepOut boxes and the building shells out of a
                                                saved copy of the place -> build/city_1to1/shop_signs/place_state.pkl
    python shop_signs.py [--keepout file]       places the signs, writes imports/sync/signs/shop_signs_pack_<n>.glb and
                                                build/city_1to1/shop_signs/{signs.json,stats.json}
Pictures: shop_sign_atlas.py. Studio: ShopSigns.luau. --keepout: a fresh export of ReplicatedStorage.YgnKit.KeepOut
("name x y z sx sy sz rx rz lx lz" a line, as in night_keepout.py) on top of the saved one.

What stands where: ReplicatedStorage.YgnKit.Data_P1..12 as they were IN the place (not the repo's ygnkit_p*.rbxmx: about
190 of its tiles were edited in Studio after they were packed). kit_layout.expand lays every building out as the client
does; a front panel with shops (walkup, township, colonial) has one shop per bay. Each panel's own mesh (kit_panels.Kit)
tells how far its blank board, slab edge and awning stand out behind a sign: the sign's back is GAP in front of that.

A bay can get a sign when: its panel and shell are in the place, outside every KeepOut box and later landmark site; the
first road straight out of the wall is a main or middle road (ROADS) with its carriageway edge within REACH, nothing
between; the sign touches no building outline, no far-view box (shell) and no other panel (CLEAR studs free in front); its foot is 9.0-10.2 studs over the ground; not in a school / religious /
hospital / military compound (OSM). SHARE of those bays get one. Same sign never within APART studs.
Cells, axes, centres: as buildings_1to1.py (1,792-stud cells, world studs, centre and size in the mesh's name, glb.py).
"""
import json
import math
import os
import pickle
import re
import struct
import sys
import time
import zlib
from collections import Counter, defaultdict

os.environ["YANGON_SCALE"] = "1to1"
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
B1 = os.path.join(ROOT, "build", "city_1to1")
WORK = os.path.join(B1, "shop_signs")
STATE = os.path.join(WORK, "place_state.pkl")
OUT = os.path.join(ROOT, "imports", "sync", "signs")

CELL = 1792.0
GAP = 0.12            # studs between the kit's outermost face behind the sign and the sign's back
THICK = 0.3
CLEAR = 3.3           # nothing of the kit this close in front of a sign
REACH = 60.0
APART = 60.0
SHARE = 0.64          # of the bays that can have a sign
SHARE_MIN = 0.55      # in the few cells that would go over BUDGET triangles (those also leave out the undersides)
BUDGET = 1500
FOOT = (9.0, 10.2)    # studs from the pavement to the sign's lower edge (3.0-3.4 m)
RAISE = 0.65          # where the ground is higher than the building's base: up to this much higher (and so less tall)
BLADES = 0.05         # of all signs
TWO_ATLASES = 150     # a cell with more signs than this uses both pictures (one more draw call)
ROADS = {"trunk", "primary", "secondary", "tertiary", "trunk_link", "primary_link", "secondary_link", "tertiary_link",
         "unclassified"}
# fascia per archetype, metres in the panel's frame: bays a sign spans, side margin, foot, highest top
FASCIA = {"walkup": (1, 0.10, 3.22, 3.87), "township": (1, 0.05, 3.08, 4.20), "colonial": (2, 0.35, 3.36, 4.28)}
ASPECT = (4.6, 5.05)  # the picture's own, and the most a sign may be stretched to
BLADE_FOOT = {"walkup": 3.94, "township": 4.36, "colonial": 4.64}   # over the ground-floor slab, over the fascias
BLADE_OUT, BLADE_H, BLADE_T = 2.0, 2.0 * 227 / 62, 0.16
SENSITIVE = {("amenity", v) for v in ("school", "college", "university", "kindergarten", "hospital", "place_of_worship",
                                      "monastery", "police", "prison", "courthouse", "embassy", "fire_station")} | \
            {("landuse", v) for v in ("religious", "military", "cemetery", "education")} | \
            {("office", "diplomatic"), ("office", "government"), ("building", "school"), ("building", "temple"),
             ("building", "monastery"), ("building", "church"), ("building", "mosque"), ("building", "pagoda")}


# ------------------------------------------------------------------------------------------- a saved place (.rbxl)
def read_rbxl(path, want):
    """a few properties of a few classes: {class: {"ref": [...], prop: values}}, {child: parent}"""
    import lz4.block
    import numpy as np
    import zstandard

    def ints(b, o, n):
        a = np.frombuffer(b, np.uint8, 4 * n, o).reshape(4, n).astype(np.uint32)
        v = (a[0] << 24) | (a[1] << 16) | (a[2] << 8) | a[3]
        return (v >> 1).astype(np.int64) ^ -(v & 1).astype(np.int64), v

    def floats(b, o, n):
        v = ints(b, o, n)[1]
        return ((v >> 1) | (v << 31)).astype(np.uint32).view(np.float32)
    types, res, parent = {}, {}, {}
    with open(path, "rb") as f:
        f.read(32)
        while True:
            head = f.read(16)
            if len(head) < 16:
                break
            c, u, _ = struct.unpack("<III", head[4:])
            b = f.read(c or u)
            kind = head[:4].rstrip(b"\0")
            if kind not in (b"INST", b"PROP", b"PRNT"):
                continue
            if c:
                b = zstandard.ZstdDecompressor().decompress(b, max_output_size=u) if b[:4] == b"\x28\xb5\x2f\xfd" \
                    else lz4.block.decompress(b, uncompressed_size=u)
            if kind == b"PRNT":
                n = struct.unpack_from("<i", b, 1)[0]
                parent = dict(zip(np.cumsum(ints(b, 5, n)[0]).tolist(), np.cumsum(ints(b, 5 + 4 * n, n)[0]).tolist()))
                continue
            t, ln = struct.unpack_from("<iI", b, 0)
            nm, o = b[8:8 + ln].decode(), 8 + ln
            if kind == b"INST":
                n = struct.unpack_from("<i", b, o + 1)[0]
                types[t] = (nm, n)
                res.setdefault(nm, {})["ref"] = np.cumsum(ints(b, o + 5, n)[0])
                continue
            cls, n = types[t]
            if nm not in want.get(cls, ()):
                continue
            vt, o = b[o], o + 1
            if vt == 1:
                v = []
                for _ in range(n):
                    ln = struct.unpack_from("<I", b, o)[0]
                    v.append(b[o + 4:o + 4 + ln].decode("utf-8", "replace"))
                    o += 4 + ln
            elif vt == 0x0e:
                v = np.stack([floats(b, o + 4 * n * k, n) for k in range(3)], 1)
            elif vt == 0x10:
                rot = np.zeros((n, 9))
                for i in range(n):
                    r, o = b[o], o + 1
                    if r == 0:
                        rot[i], o = np.frombuffer(b, "<f4", 9, o), o + 36
                    else:   # one of the 24 axis rotations: X and Y axes by number (Roblox NormalId)
                        ax = np.array([[1, 0, 0], [0, 1, 0], [0, 0, 1], [-1, 0, 0], [0, -1, 0], [0, 0, -1]])
                        X, Y = ax[(r - 1) // 6], ax[(r - 1) % 6]
                        rot[i] = np.stack([X, Y, np.cross(X, Y)], 1).ravel()
                v = (rot, np.stack([floats(b, o + 4 * n * k, n) for k in range(3)], 1))
            else:
                raise ValueError((cls, nm, vt))
            res[cls][nm] = v
    return res, parent


def extract(path):
    import numpy as np
    part = {"Name", "size", "CFrame"}
    R, parent = read_rbxl(path, {"StringValue": {"Name", "Value"}, "Folder": {"Name"}, "Model": {"Name"}, "Part": part,
                                 "MeshPart": part, "Workspace": {"Name"}, "ReplicatedStorage": {"Name"}})
    name = {}
    for v in R.values():
        if "Name" in v:
            name.update(zip(v["ref"].tolist(), v["Name"]))

    def up(r):
        o = []
        while r != -1:
            o.append(name.get(r, ""))
            r = parent.get(r, -1)
        return o[::-1]
    paths = {}

    def folder(r):
        p = parent.get(r, -1)
        if p not in paths:
            paths[p] = "/".join(up(p))
        return paths[p]
    tiles = defaultdict(dict)
    sv = R["StringValue"]
    for r, n, v in zip(sv["ref"].tolist(), sv["Name"], sv["Value"]):
        m = re.search(r"/YgnKit/Data_(P\d+)$", folder(r))
        if m:
            tiles[m[1]][n] = v
    boxes = {"keepout": [], "shell": [], "other": []}
    for cls in ("Part", "MeshPart"):
        P = R[cls]
        rot, pos = P["CFrame"]
        for i, r in enumerate(P["ref"].tolist()):
            f = folder(r)
            k = "keepout" if f.endswith("/YgnKit/KeepOut") else None
            if "/Yangon1to1/" in f + "/":
                if "/Buildings/Shell" in f:
                    k = "shell" if cls == "Part" else None      # (MeshParts there: pitched roofs)
                elif not re.search(r"/Yangon1to1/(Buildings|Green|Roads/Collide|Roads/Meshes)", f) and cls == "Part":
                    k = "other"
            if k:
                boxes[k].append((*pos[i], *P["size"][i], *rot[i]))
    os.makedirs(WORK, exist_ok=True)
    st = dict(source=os.path.basename(path), saved=time.strftime("%Y-%m-%d %H:%M", time.localtime(os.path.getmtime(path))),
              tiles={k: dict(v) for k, v in tiles.items()}, **{k: np.array(v, np.float64) for k, v in boxes.items()})
    pickle.dump(st, open(STATE, "wb"), 4)
    print(st["source"], st["saved"], {k: len(v) for k, v in st["tiles"].items()}, {k: len(st[k]) for k in boxes})


class Boxes:
    """oriented boxes (x y z sx sy sz + 9 rotation numbers, rows): which ones hold a point"""

    def __init__(self, a, cell=64.0):
        self.a, self.c, self.g = a, cell, defaultdict(list)
        self.big = []
        for i, b in enumerate(a):
            r = math.hypot(b[3], b[4], b[5]) / 2
            if r > 600:
                self.big.append(i)
                continue
            for gx in range(int((b[0] - r) // cell), int((b[0] + r) // cell) + 1):
                for gz in range(int((b[2] - r) // cell), int((b[2] + r) // cell) + 1):
                    self.g[gx, gz].append(i)

    def hit(self, x, y, z, flat=False, grow=0.0):
        for i in self.g.get((int(x // self.c), int(z // self.c)), []) + self.big:
            b = self.a[i]
            d = (x - b[0], 0.0 if flat else y - b[1], z - b[2])
            ok = True
            for k in ((0, 2) if flat else (0, 1, 2)):
                if abs(d[0] * b[6 + k] + d[1] * b[9 + k] + d[2] * b[12 + k]) > b[3 + k] / 2 + grow:
                    ok = False
                    break
            if ok:
                return i
        return None


def later_sites():
    """landmarks built after the saved place (28 Nov - 24 Dec): their outlines, read from the Studio tools that built them"""
    from shapely.geometry import MultiPoint, Point, box
    T = os.path.join(ROOT, "tools", "yangon")
    out = [Point(27350, 30130).buffer(190), Point(35227, 18354).buffer(110),      # Novotel, Gems Museum
           box(33600, 26850, 34635, 27730)]      # the lawn by Inya Lake at the spawn (its one building went on 24 Dec)
    for f in ("Malls.luau", "RealTowers.luau", "TheCentralData.luau", "TheCentral.luau"):
        for ln in open(os.path.join(T, f), encoding="utf-8"):
            pts = [(float(a), float(b)) for a, b in re.findall(r"\{\s*(\d{5}(?:\.\d+)?),\s*(\d{5}(?:\.\d+)?)\s*\}", ln)]
            if len(pts) >= 3:
                out.append(MultiPoint(pts).convex_hull.buffer(15))
            m = re.search(r'keepOut\("\w+", (\d+), (\d+), (\d+), (\d+)\)', ln)
            if m:
                a = [float(v) for v in m.groups()]
                out.append(MultiPoint([(a[0], a[2]), (a[1], a[3]), (a[0], a[3]), (a[1], a[2])]).envelope.buffer(10))
    for ln in open(os.path.join(T, "Dealers.luau"), encoding="utf-8"):
        m = re.search(r"x = (\d{5}[\d.]*), z = (\d{5}[\d.]*), bearing = \S+ w = ([\d.]+), d = ([\d.]+)", ln)
        if m:
            x, z, w, d = (float(v) for v in m.groups())
            out.append(Point(x, z).buffer(math.hypot(w, d) / 2 + 25))
    return out


# ---------------------------------------------------------------------------------------------------- the kit's faces
def clip_out(tris, x0, x1, y0, y1):
    """how far (Z) the panel's triangles stand out inside the rectangle x0..x1, y0..y1 of the wall"""
    best = 0.0
    for t in tris:
        if max(p[0] for p in t) <= x0 or min(p[0] for p in t) >= x1 or max(p[1] for p in t) <= y0 or min(p[1] for p in t) >= y1 \
                or max(p[2] for p in t) <= best:
            continue
        poly = list(t)
        for k, v, s in ((0, x0, 1), (0, x1, -1), (1, y0, 1), (1, y1, -1)):
            nxt = []
            for i in range(len(poly)):
                a, b = poly[i], poly[(i + 1) % len(poly)]
                da, db = s * (a[k] - v), s * (b[k] - v)
                if da >= 0:
                    nxt.append(a)
                if (da > 0 > db) or (da < 0 < db):
                    q = da / (da - db)
                    nxt.append(tuple(a[j] + (b[j] - a[j]) * q for j in range(3)))
            poly = nxt
            if not poly:
                break
        for p in poly:
            best = max(best, p[2])
    return best


class Panels:
    """per panel: the sign places in its own frame (studs before the sideways stretch) with the depth behind them"""

    def __init__(self):
        from kit_panels import Kit, ARCH, S
        self.kit, self.ARCH, self.S, self.c = Kit(), ARCH, S, {}

    def get(self, key):
        if key in self.c:
            return self.c[key]
        arch, _, floors, k = key[:4]
        d = self.kit.data[self.kit.panel(*key[:5], shop=key[5], stripe=key[6])]
        tris = []
        for m in (d["W"], d["M"], d["G"]):
            tris += [(m.P[m.T[i]], m.P[m.T[i + 1]], m.P[m.T[i + 2]]) for i in range(0, len(m.T), 3)]
        bay = self.ARCH[arch]["bay"] * self.S
        n, mar, y0, y1 = FASCIA[arch]
        y0, y1, mar = y0 * self.S, y1 * self.S, mar * self.S
        low = [t for t in tris if min(p[1] for p in t) < 14.5]
        places = []
        for b in range(0, k - n + 1, n):
            x0, x1 = b * bay + mar, (b + n) * bay - mar
            places.append((b, n, x0, x1, y0, y1, clip_out(low, x0, x1, y0, y1)))
        blades = []
        yb = BLADE_FOOT[arch] * self.S
        if floors >= 2:
            for b in range(1, k):
                blades.append((b * bay, yb, clip_out(tris, b * bay - 0.1, b * bay + 0.1, yb, yb + BLADE_H)))
        self.c[key] = (places, blades)
        return self.c[key]


class Walls:
    """every kit panel of the map: does a piece of ANOTHER panel (awning, cage, a crossing wall) stand in a sign's room?"""

    def __init__(self, panels):
        self.P, self.r, self.g, self.t = panels, [], defaultdict(list), {}

    def add(self, key, r):
        i = len(self.r)
        L = self.P.ARCH.get(key[0], self.P.ARCH["walkup"])["bay"] * self.P.S * max(key[3], 0.5) * r[6]
        self.r.append((key, r, L))
        n = max(1, int(L // 48) + 1)
        for q in {(int((r[2] + math.cos(r[5]) * L * k / n) // 48), int((r[4] - math.sin(r[5]) * L * k / n) // 48)) for k in range(n + 1)}:
            self.g[q].append(i)
        return i

    def tris(self, key):
        import numpy as np
        if key not in self.t:
            d = self.P.kit.data[self.P.kit.panel(*key[:5], shop=key[5], stripe=key[6])]
            a = [np.array(m.P)[np.array(m.T)] for m in (d["W"], d["M"], d["G"]) if m.T]
            a = np.concatenate(a).reshape(-1, 3, 3)
            self.t[key] = a[a[:, :, 1].min(1) < 24]
        return self.t[key]

    def block(self, own, o, a, n, x0, x1, y0, y1, v1):
        """the sign's room x0..x1, y0..y1 along the wall, from the wall plane to v1 in front of it"""
        import numpy as np
        cx, cz = o[0] + a[0] * (x0 + x1) / 2, o[2] + a[1] * (x0 + x1) / 2
        gx, gz = int(cx // 48), int(cz // 48)
        for i in {i for dx in (-1, 0, 1) for dz in (-1, 0, 1) for i in self.g.get((gx + dx, gz + dz), ())} - {own}:
            key, r, L = self.r[i]
            c, s = math.cos(r[5]), math.sin(r[5])
            # the other panel's strip (its wall and 4 studs in front) in this sign's frame
            q = [(r[2] + c * u + s * v - o[0], r[4] - s * u + c * v - o[2]) for u in (0, L) for v in (-0.6, 4.0)]
            xs, vs = [d[0] * a[0] + d[1] * a[1] for d in q], [d[0] * n[0] + d[1] * n[1] for d in q]
            if max(xs) < x0 or min(xs) > x1 or max(vs) < 0.02 or min(vs) > v1 or abs(r[3] - o[1]) > 40:
                continue
            t = self.tris(key)
            X = r[2] + c * r[6] * t[:, :, 0] + s * t[:, :, 2] - o[0]
            Z = r[4] - s * r[6] * t[:, :, 0] + c * t[:, :, 2] - o[2]
            Y = t[:, :, 1] + r[3] - o[1]
            u, v = X * a[0] + Z * a[1], X * n[0] + Z * n[1]
            if ((u.max(1) > x0) & (u.min(1) < x1) & (Y.max(1) > y0) & (Y.min(1) < y1) & (v.max(1) > 0.02) & (v.min(1) < v1)).any():
                return True
        return False


# --------------------------------------------------------------------------------------------------------- the map
def candidates(state, extra_keepout=None):
    import numpy as np
    from shapely.geometry import LineString, Point, Polygon
    from shapely.strtree import STRtree
    import geo
    import kit_layout as KL
    KL.roof_slabs, KL.frame = (lambda *a, **k: []), (lambda ring: None)      # (roofs are not needed here)
    drop = Counter()
    keys = {}
    foot = []
    for t in range(1, 13):
        d = os.path.join(B1, "buildings_P%d" % t)
        for pid, m in json.load(open(os.path.join(d, "kit_meta.json"))).items():
            keys.setdefault(pid, tuple(m["key"]))
        foot += [Polygon(b["poly"]).buffer(0) for b in json.load(open(os.path.join(d, "plots.json")))]
    ftree = STRtree(foot)
    keep = Boxes(np.vstack([state["keepout"]] + ([extra_keepout] if extra_keepout is not None else [])), 256.0)
    shells, others = Boxes(state["shell"]), Boxes(state["other"])
    later = STRtree(later_sites())
    sens = []
    for a in json.load(open(os.path.join(geo.OSM, "areas.json"), encoding="utf-8"))["areas"]:
        if any(kv in SENSITIVE for kv in a["t"].items()) and len(a["p"]) >= 4:
            g = Polygon(geo.proj(a["p"])).buffer(0)
            if not g.is_empty and g.area < 4e6:
                sens.append(g)
    stree = STRtree(sens)
    segs, att = [], []
    for r in json.load(open(os.path.join(B1, "roads05_LP1to12", "roads.json")))["roads"]:
        pts = r["s"][::2] + ([r["s"][-1]] if len(r["s"]) % 2 == 0 else [])
        for a, b in zip(pts, pts[1:]):
            if a[0] != b[0] or a[2] != b[2]:
                segs.append(LineString([(a[0], a[2]), (b[0], b[2])]))
                att.append((r["hw"], max(a[6], a[7]), r["name"], (a[1] + b[1]) / 2, max(r.get("walkL", 0), r.get("walkR", 0))))
    rtree = STRtree(segs)
    terr = {}

    def ground(tag, x, z):
        if tag not in terr:
            d = np.load(os.path.join(B1, "terrain_%s_state.npz" % tag))
            terr[tag] = (d["H"], d["origin"])
        H, o = terr[tag]
        i, j = (min(max(int((v - o[k]) / 4), 0), H.shape[k] - 1) for k, v in ((0, x), (1, z)))
        return float(H[i, j])
    P = Panels()
    out, walls = [], Walls(P)
    for tag, tiles in state["tiles"].items():
        meta = dict(q.split("=", 1) for q in tiles["Meta"].splitlines() if "=" in q)
        pids, codes = meta["PIDS"].split(), meta["CODES"].split()
        for tn, s in tiles.items():
            if tn == "Meta":
                continue
            i, j = map(int, tn.split("_"))
            for r in KL.expand(s if s[:1] == "!" else "!" + s, i, j, KL.stable_panel, KL.stable_prop, pids, codes):
                key = keys.get(r[1]) if r[0] == "P" else None
                me = walls.add(key, r) if key and len(key) == 7 else None
                if not key or key[0] not in FASCIA or key[1] != "front" or not key[5] or key[3] < 1:
                    continue
                _, _, ox, py, oz, yaw, sx, col = r
                nx, nz = math.sin(yaw), math.cos(yaw)
                ax, az = nz, -nx
                bay = P.ARCH[key[0]]["bay"] * P.S * sx
                L = key[3] * bay
                drop["bays"] += key[3]
                mx, mz = ox + ax * L / 2, oz + az * L / 2
                near = rtree.query(LineString([(mx, mz), (mx + nx * 140, mz + nz * 140)]).buffer(L / 2), predicate="intersects")
                if not any(att[q][0] in ROADS for q in near):
                    drop["no main or middle road in front"] += key[3]
                    continue
                places, blades = P.get(key)

                def look(x):
                    """the first road straight out of the wall at local x"""
                    a = (ox + ax * x + nx * 0.3, oz + az * x + nz * 0.3)
                    ray = LineString([a, (a[0] + nx * 140, a[1] + nz * 140)])
                    best = None
                    for q in near:
                        if ray.intersects(segs[q]):
                            e = Point(a).distance(ray.intersection(segs[q])) + 0.3 - att[q][1]
                            if best is None or e < best[0]:
                                best = (e, q)
                    return best, a
                for b, n, x0, x1, y0, y1, deep in places:
                    x0, x1 = x0 * sx, x1 * sx
                    xm = (x0 + x1) / 2
                    road, a = look(xm)
                    if not road or att[road[1]][0] not in ROADS or road[0] > REACH:
                        drop["no main or middle road in front"] += n
                        continue
                    cx, cz = ox + ax * xm, oz + az * xm
                    if keep.hit(cx, 0, cz, flat=True) is not None or keep.hit(mx, 0, mz, flat=True) is not None:
                        drop["KeepOut box"] += n
                        continue
                    if len(later.query(Point(cx, cz), predicate="intersects")):
                        drop["later landmark site"] += n
                        continue
                    if len(stree.query(Point(cx - nx * 2, cz - nz * 2), predicate="intersects")):
                        drop["school / religious / hospital / office compound"] += n
                        continue
                    if deep > 1.4:
                        drop["kit piece in the way"] += n
                        continue
                    if not any(shells.hit(cx - nx * q, py + y0 + 1, cz - nz * q) is not None for q in (2, 4, 7)):
                        drop["no shell behind (building not in the place)"] += n
                        continue
                    # ground in front of the shop (terrain skin; on the road's own pavement: its height)
                    gy = max(ground(tag, ox + ax * u + nx * 2.5, oz + az * u + nz * 2.5) for u in (x0, xm, x1))
                    e = road[0]
                    if e < att[road[1]][4] + 1.5:
                        gy = max(gy, att[road[1]][3] + 0.5)
                    clear = py + y0 - gy
                    up = min(max(0.0, FOOT[0] + 0.005 - clear), RAISE)
                    y0, clear = y0 + up, clear + up
                    if not FOOT[0] <= clear <= FOOT[1]:
                        drop["foot not 9.0-10.2 studs over the pavement"] += n
                        continue
                    w = x1 - x0
                    h = min(w / ASPECT[0], y1 - y0)
                    w2 = min(w, h * ASPECT[1])
                    # the line of sight and the sign's own plan against every building
                    if e > 1 and len(ftree.query(LineString([a, (a[0] + nx * (e - 0.5), a[1] + nz * (e - 0.5))]), predicate="intersects")):
                        drop["another building between"] += n
                        continue
                    back, front = deep + GAP, deep + GAP + THICK
                    rect = Polygon([(ox + ax * u + nx * v, oz + az * u + nz * v) for u, v in
                                    ((xm - w2 / 2, back), (xm + w2 / 2, back), (xm + w2 / 2, front), (xm - w2 / 2, front))])
                    if any(foot[q].intersection(rect).area > 1e-4 for q in ftree.query(rect, predicate="intersects")):
                        drop["would touch another building"] += n
                        continue
                    if others.hit(cx + nx * front, py + y0 + h / 2, cz + nz * front) is not None:
                        drop["another placed part there"] += n
                        continue
                    out.append(dict(tag=tag, tile=tn, arch=key[0], n=n, bay=b, o=(ox, py, oz), a=(ax, az), nrm=(nx, nz), x0=xm - w2 / 2,
                                    x1=xm + w2 / 2, y0=y0, y1=y0 + h, back=back, deep=deep, wall=col, key=key, sx=sx, me=me,
                                    road=att[road[1]][2], hw=att[road[1]][0], edge=round(e, 1), clear=round(clear, 2), rect=rect,
                                    c=(cx + nx * front, py + y0 + h / 2, cz + nz * front),
                                    blade=[(q[0] * sx, q[1], q[2]) for q in blades if q[2] <= 1.2 and abs(q[0] * sx - x1) < bay * 0.2]))
    # what other panels and the far-view boxes (shells) do to the place, now that every panel is known
    good = []
    for q in out:
        (ox, py, oz), (ax, az), (nx, nz), front = q["o"], q["a"], q["nrm"], q["back"] + THICK

        def at(u, y, v):
            return ox + ax * u + nx * v, py + y, oz + az * u + nz * v
        if any(shells.hit(*at(u, y, front), grow=0.1) is not None for u in (q["x0"], (q["x0"] + q["x1"]) / 2, q["x1"])
               for y in (q["y0"], q["y1"])):
            drop["inside a far-view box"] += q["n"]
        elif walls.block(q["me"], q["o"], q["a"], q["nrm"], q["x0"], q["x1"], q["y0"], q["y1"], front + CLEAR):
            drop["a piece of another panel in the way"] += q["n"]
        else:
            q["blade"] = [b for b in q["blade"] if not any(shells.hit(*at(b[0], b[1] + h, b[2] + GAP + v), grow=0.1) is not None
                                                           for h in (0, BLADE_H) for v in (0.2, BLADE_OUT))
                          and not walls.block(q["me"], q["o"], q["a"], q["nrm"], b[0] - 0.3, b[0] + 0.3, b[1], b[1] + BLADE_H,
                                              b[2] + GAP + BLADE_OUT + 0.5)]
            good.append(q)
    return good, drop, (foot, ftree)


# ------------------------------------------------------------------------------------------------------- choosing
def rnd(*key):
    return zlib.crc32(repr(key).encode()) / 4294967296.0


def choose(cand, foot):
    from shapely.geometry import Polygon
    from shapely.strtree import STRtree
    import shop_sign_atlas as A
    foot, ftree = foot
    pics = {n: [s for s, _ in A.cells(n)] for n in (1, 2)}
    cand.sort(key=lambda q: (q["tag"], q["tile"], round(q["o"][0], 1), round(q["o"][2], 1), q["bay"]))
    # SHARE of the shops, in runs (neighbours open together), no sign into another (inner corners)
    def cell(q):
        return int(q["c"][0] // CELL), int(q["c"][2] // CELL)
    room = Counter(cell(q) for q in cand)
    dense = {c for c, n in room.items() if n * SHARE * 7.2 > BUDGET}     # (about 7.2 triangles a sign, 5.4 with no underside)
    share = {c: max(SHARE_MIN, min(SHARE, 0.97 * BUDGET / 5.4 / n)) if c in dense else SHARE for c, n in room.items()}
    signs = [q for q in cand if rnd("s", round(q["c"][0]), round(q["c"][2])) < share[cell(q)]]
    tree = STRtree([q["rect"].buffer(0.05) for q in signs])
    gone = set()
    for i, q in enumerate(signs):
        if i not in gone:
            gone.update(j for j in tree.query(q["rect"].buffer(0.05), predicate="intersects") if j > i)
    cut = len(gone)
    signs = [q for i, q in enumerate(signs) if i not in gone]
    # blades: beside a sign, at the joint of two bays, over the fascias
    blades = []
    want = round(BLADES / (1 - BLADES) * len(signs))
    taken = []
    for q in sorted((q for q in signs if q["blade"]), key=lambda q: rnd("b", round(q["c"][0]), round(q["c"][2]))):
        if len(blades) >= want:
            break
        x, y, deep = q["blade"][0]
        (ox, py, oz), (ax, az), (nx, nz) = q["o"], q["a"], q["nrm"]
        v0, v1 = deep + GAP, deep + GAP + BLADE_OUT
        rect = Polygon([(ox + ax * (x + s * BLADE_T / 2) + nx * v, oz + az * (x + s * BLADE_T / 2) + nz * v)
                        for s, v in ((-1, v0), (1, v0), (1, v1), (-1, v1))])
        c = (ox + ax * x + nx * (v0 + v1) / 2, py + y + BLADE_H / 2, oz + az * x + nz * (v0 + v1) / 2)
        if q["edge"] < v1 + 0.5 or any(foot[k].intersection(rect).area > 1e-4 for k in ftree.query(rect, predicate="intersects")) or \
                any(math.dist(c, t) < 45 for t in taken):
            continue
        taken.append(c)
        blades.append(dict(q, is_blade=True, x=x, y0=y, y1=y + BLADE_H, back=v0, deep=deep, rect=rect, c=c, n=0, clear=q["clear"] - q["y0"] + y))
    signs += blades
    for q in signs:
        q["cell"], q["under"] = cell(q), cell(q) not in dense
    per = Counter(q["cell"] for q in signs)
    # a picture for every place: never the same one within APART, the least used first
    used, grid = Counter(), defaultdict(list)
    for q in sorted(signs, key=lambda q: (q["tag"], q["road"], q["c"][0] * q["a"][0] + q["c"][2] * q["a"][1])):
        both = per[q["cell"]] > TWO_ATLASES
        g = (int(q["c"][0] // APART), int(q["c"][2] // APART))
        near = [k for dx in (-1, 0, 1) for dz in (-1, 0, 1) for k in grid[g[0] + dx, g[1] + dz]]
        no = {k["pic"]["id"] for k in near if math.dist(k["c"], q["c"]) <= APART}
        side = {k["pic"]["look"].split()[0] for k in near if math.dist(k["c"], q["c"]) < 17}
        best = None
        for n in ((1, 2) if both else (1 + (q["cell"][0] + q["cell"][1]) % 2,)):
            for s in pics[n]:
                if s["id"] in no or bool(s.get("blade")) != bool(q.get("is_blade")):
                    continue
                v = used[s["id"]] * (1.0 if s["my"] else 2.0) + 6 * rnd(s["id"], round(q["c"][0]), round(q["c"][2])) + \
                    (4 if s["look"].split()[0] in side else 0)       # (not three red ones in a row)
                if best is None or v < best[0]:
                    best = (v, s)
        assert best, "no picture left"
        q["pic"] = best[1]
        used[best[1]["id"]] += 1
        grid[g].append(q)
    return signs, used, cut


# ------------------------------------------------------------------------------------------------------- the meshes
def quad(m, pts, uv, n):
    k = len(m.P)
    m.P += pts
    m.N += [n] * 4
    m.U += uv
    m.C += [(255, 255, 255)] * 4
    m.T += [k, k + 1, k + 2, k, k + 2, k + 3]


def mesh_of(q, m, px, dark, sides):
    """pts counter-clockwise from outside; u to the right for somebody who stands in the street"""
    (ox, py, oz), (ax, az), (nx, nz) = q["o"], q["a"], q["nrm"]

    def W(u, y, v):
        return (ox + ax * u + nx * v, py + y, oz + az * u + nz * v)
    x0, y0, x1, y1 = ((v + d) / 1024 for v, d in zip(px, (0.5, 0.5, -0.5, -0.5)))
    pic = [(x0, y1), (x1, y1), (x1, y0), (x0, y0)]
    a, b, c, d = (v / 1024 for v in dark)
    plain = [(a, d), (c, d), (c, b), (a, b)]
    lo, hi, back = q["y0"], q["y1"], q["back"]
    if q.get("is_blade"):
        l, r, out = q["x"] - BLADE_T / 2, q["x"] + BLADE_T / 2, back + BLADE_OUT
        quad(m, [W(r, lo, out), W(r, lo, back), W(r, hi, back), W(r, hi, out)], pic, (ax, 0.0, az))
        quad(m, [W(l, lo, back), W(l, lo, out), W(l, hi, out), W(l, hi, back)], pic, (-ax, 0.0, -az))
        quad(m, [W(l, lo, out), W(r, lo, out), W(r, hi, out), W(l, hi, out)], plain, (nx, 0.0, nz))
        if q["under"]:
            quad(m, [W(l, lo, back), W(r, lo, back), W(r, lo, out), W(l, lo, out)], plain, (0.0, -1.0, 0.0))
        return
    l, r, out = q["x0"], q["x1"], back + THICK
    quad(m, [W(l, lo, out), W(r, lo, out), W(r, hi, out), W(l, hi, out)], pic, (nx, 0.0, nz))
    if q["under"]:
        quad(m, [W(l, lo, back), W(r, lo, back), W(r, lo, out), W(l, lo, out)], plain, (0.0, -1.0, 0.0))
    if sides[0]:
        quad(m, [W(l, lo, back), W(l, lo, out), W(l, hi, out), W(l, hi, back)], plain, (-ax, 0.0, -az))
    if sides[1]:
        quad(m, [W(r, lo, out), W(r, lo, back), W(r, hi, back), W(r, hi, out)], plain, (ax, 0.0, az))


def build(signs):
    import glob
    import shop_sign_atlas as A
    from glb import Mesh, check_glb, code, write_glb
    px = {s["id"]: b for n in (1, 2) for s, b in A.cells(n)}
    ends = defaultdict(list)       # a side that looks at the next sign (under 1 stud away, same depth) is left out
    for q in signs:
        if not q.get("is_blade"):
            for k, u in enumerate((q["x0"], q["x1"])):
                p = (q["o"][0] + q["a"][0] * u + q["nrm"][0] * q["back"], q["o"][2] + q["a"][1] * u + q["nrm"][1] * q["back"])
                ends[round(p[0] / 2), round(p[1] / 2)].append((p, q, k))
    cells = defaultdict(Mesh)
    for q in signs:
        sides = [True, True]
        if not q.get("is_blade"):
            for k, u in enumerate((q["x0"], q["x1"])):
                p = (q["o"][0] + q["a"][0] * u + q["nrm"][0] * q["back"], q["o"][2] + q["a"][1] * u + q["nrm"][1] * q["back"])
                g = (round(p[0] / 2), round(p[1] / 2))
                for dx in (-1, 0, 1):
                    for dz in (-1, 0, 1):
                        for p2, q2, k2 in ends[g[0] + dx, g[1] + dz]:
                            if q2 is not q and k2 != k and math.dist(p, p2) < 1.0 and abs(q2["o"][1] - q["o"][1]) < 0.3 and \
                                    q2["nrm"][0] * q["nrm"][0] + q2["nrm"][1] * q["nrm"][1] > 0.99:
                                sides[k] = False
        mesh_of(q, cells[q["cell"], q["pic"]["atlas"]], px[q["pic"]["id"]], A.DARK, sides)
    named, tri = [], Counter()
    for (cell, n), m in sorted(cells.items()):
        lo, hi = m.box()
        cen, siz = [(lo[i] + hi[i]) / 2 for i in range(3)], [max(0.05, hi[i] - lo[i]) for i in range(3)]
        assert max(siz) <= 2048
        named.append((code("ShopSigns", "c%dx%d_%d" % (cell[0], cell[1], n), cen, siz), m))
        tri[cell] += m.tris
    os.makedirs(OUT, exist_ok=True)
    for f in glob.glob(os.path.join(OUT, "shop_signs_pack_*.glb")):
        os.remove(f)
    files = []
    for i in range(0, len(named), 90):
        path = os.path.join(OUT, "shop_signs_pack_%d.glb" % (i // 90 + 1))
        info = write_glb(path, named[i:i + 90], generator="shop_signs.py")
        n, bad = check_glb(path, info)
        assert not bad, bad
        files.append((os.path.basename(path), n, round(os.path.getsize(path) / 1e6, 2)))
    return files, tri, len(named)


def main():
    t0 = time.time()
    state = pickle.load(open(STATE, "rb"))
    extra = None
    if "--keepout" in sys.argv:
        import numpy as np
        rows = [ln.split() for ln in open(sys.argv[sys.argv.index("--keepout") + 1], encoding="utf-8") if ln.strip()]
        # name x y z sx sy sz rx rz lx lz: RightVector and LookVector on the ground plane
        extra = np.array([[*map(float, r[1:7]), float(r[7]), 0, -float(r[9]), 0, 1, 0, float(r[8]), 0, -float(r[10])] for r in rows])
    cand, drop, foot = candidates(state, extra)
    print("can have a sign: %d places, %d bays  %.0f s" % (len(cand), sum(q["n"] for q in cand), time.time() - t0), flush=True)
    signs, used, cut = choose(cand, foot)
    files, tri, meshes = build(signs)
    fas = [q for q in signs if not q.get("is_blade")]
    per = Counter(q["cell"] for q in signs)
    st = dict(place=state["source"], saved=state["saved"], signs=len(signs), fascias=len(fas), blades=len(signs) - len(fas),
              bays_that_can=sum(q["n"] for q in cand), bays_with_sign=sum(q["n"] for q in fas),
              share=round(sum(q["n"] for q in fas) / max(1, sum(q["n"] for q in cand)), 3), left_out_inner_corner=cut,
              triangles=sum(tri.values()), meshes=meshes, cells=len(tri), tris_per_cell_max=max(tri.values()),
              cells_over_1500={"c%dx%d" % c: [v, per[c]] for c, v in tri.most_common() if v > BUDGET},
              files=files, by_arch=Counter(q["arch"] for q in signs), by_road=Counter(q["hw"] for q in signs),
              gap_to_kit_face=[round(f(q["back"] - q["deep"] for q in signs), 3) for f in (min, max)],
              gap_to_wall_plane=[round(f(q["back"] for q in signs), 3) for f in (min, max)],
              foot_over_pavement=[f(q["clear"] for q in fas) for f in (min, max)],
              aspect=[round(f((q["x1"] - q["x0"]) / (q["y1"] - q["y0"]) for q in fas), 2) for f in (min, max)],
              used_min_max=[min(used.values()), max(used.values())], not_used=drop, seconds=round(time.time() - t0))
    json.dump(st, open(os.path.join(WORK, "stats.json"), "w"), indent=1)
    json.dump([dict(id=q["pic"]["id"], c=[round(v, 2) for v in q["c"]], n=[round(v, 4) for v in q["nrm"]], arch=q["arch"],
                    road=q["road"], blade=bool(q.get("is_blade"))) for q in signs], open(os.path.join(WORK, "signs.json"), "w"))
    pickle.dump(signs, open(os.path.join(WORK, "signs.pkl"), "wb"), 4)
    print(json.dumps(st, indent=1))


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "extract":
        extract(sys.argv[2])
    else:
        main()
