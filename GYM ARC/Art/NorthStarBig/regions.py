# 2D colour regions (studs, u right / v up) for every NorthStarBig piece, fitted to the sheet masks.
# Output regions.json: {piece: {"T":..., "h": rule, "regions":[{"col":..., "ext":[[u,v]..], "holes":[[..]]}]}}
import numpy as np, json, cv2, itertools
from PIL import Image
from shapely.geometry import Polygon, Point, MultiPolygon, box
from shapely.ops import unary_union
from shapely import affinity
S = json.load(open("sheet/build_spec.json"))["pieces"]
TR = json.load(open("sheet/trace.json"))
def mask(k): return np.asarray(Image.open(f"sheet/mask_{k}.png")) > 0
def raster(geom, w, h, sc, cx, cy):          # studs -> px image (v up), for IoU
    img = np.zeros((h, w), np.uint8)
    gs = geom.geoms if hasattr(geom, "geoms") else [geom]
    for g in gs:
        ext = np.array([[cx + x * sc, cy - y * sc] for x, y in g.exterior.coords], np.int32)
        cv2.fillPoly(img, [ext], 1)
        for i in g.interiors:
            cv2.fillPoly(img, [np.array([[cx + x * sc, cy - y * sc] for x, y in i.coords], np.int32)], 0)
    return img > 0
def iou(a, b): return (a & b).sum() / max(1, (a | b).sum())
def parts(g):
    if g.is_empty: return []
    return [p for p in (g.geoms if hasattr(g, "geoms") else [g]) if p.area > 1e-5]
def reg(col, g):
    return [{"col": col, "ext": [list(c) for c in p.exterior.coords[:-1]], "holes": [[list(c) for c in i.coords[:-1]] for i in p.interiors]} for p in parts(g.buffer(0))]
OUT, GATE = {}, {}

# ---- STAR BLADE (traced outline + star notch hole) ----
t = TR["BLADE_side"]; sc = S["STAR_BLADE"]["L"] / t["w"]
P = lambda pts: [((x - t["w"] / 2) * sc, -(y - t["h"] / 2) * sc) for x, y in pts]
blade = Polygon(P(t["polys"][0]), [P(h) for h in t["holes"]]).buffer(0)
hole = Polygon(P(t["holes"][0]))
rim = (hole.buffer(0.13, join_style=2).difference(hole)).intersection(blade)
edge = blade.difference(blade.buffer(-0.045, join_style=2)).difference(rim)
gold = blade.difference(edge).difference(rim)
A = blade.area; GATE["STAR_BLADE_regions_pct"] = {k: round(100 * g.area / A) for k, g in [("gold", gold), ("white", edge), ("ice", rim)]}
OUT["STAR_BLADE"] = {"T": S["STAR_BLADE"]["T"], "h": "blade", "u0": blade.bounds[0], "u1": blade.bounds[2],
                     "regions": reg("gold", gold) + reg("white", edge) + reg("ice", rim)}

# ---- SHOCKWAVE RING (band arcs + crest hexagons, sharing edges) ----
m = mask("RING_top"); h_, w_ = m.shape; Rpx = 139.5; R = S["SHOCKWAVE_RING"]["D"] / 2; sc = Rpx / R
ri, ro, rin, rout = 97 / Rpx * R, 117 / Rpx * R, 84.5 / Rpx * R, R
def ring_geom(dl):
    crests, arcs = [], []
    for k in range(8):
        a = np.radians(90 + 45 * k)
        pol = lambda r, da: (r * np.cos(a + da), r * np.sin(a + da))
        crests.append(Polygon([pol(rout, 0), pol(ro, dl), pol(ri, dl), pol(rin, 0), pol(ri, -dl), pol(ro, -dl)]))
        n = 2; a0, a1 = a + dl, a + np.radians(45) - dl
        ang = np.linspace(a0, a1, n + 1)
        for i in range(n):
            arcs.append(Polygon([(ri * np.cos(ang[i]), ri * np.sin(ang[i])), (ro * np.cos(ang[i]), ro * np.sin(ang[i])),
                                 (ro * np.cos(ang[i + 1]), ro * np.sin(ang[i + 1])), (ri * np.cos(ang[i + 1]), ri * np.sin(ang[i + 1]))]))
    return crests, arcs
best = max((iou(raster(unary_union(sum(ring_geom(np.radians(d)), [])), w_, h_, sc, w_ / 2, h_ / 2), m), d) for d in np.arange(3, 12, 0.5))
GATE["SHOCKWAVE_RING_iou"] = round(best[0], 3); cr, ar = ring_geom(np.radians(best[1]))
OUT["SHOCKWAVE_RING"] = {"T": S["SHOCKWAVE_RING"]["T"], "h": "flat", "crest_half_deg": best[1],
                         "regions": sum([reg("ice", a) for a in ar], []) + sum([reg("gold", c.difference(c.buffer(-0.09, join_style=2))) + reg("red", c.buffer(-0.09, join_style=2)) for c in cr], [])}

# ---- VORTEX (4 tapered spiral arms + white core, ice near centre, gold outer trim) ----
m = mask("VORTEX_front"); h_, w_ = m.shape; R = S["VORTEX"]["D"] / 2; sc = max(h_, w_) / 2 / R
def vortex(turn, w0, a0, rc=0.09, N=10, spin=-1, pk=0.4):
    arms = []
    for k in range(4):
        L, Rr = [], []
        for i in range(N + 1):
            s = i / N; r = R * (rc + (1 - rc) * s); th = a0 + np.radians(90 * k) + spin * np.radians(turn) * s
            wid = R * w0 * (np.sin(np.pi * min(1, s / (2 * pk))) if s < pk else np.cos(np.pi / 2 * (s - pk) / (1 - pk))) + 1e-4
            n = np.array([np.cos(th), np.sin(th)]); tng = np.array([-np.sin(th), np.cos(th)])
            c = r * n
            L.append(c + tng * wid / 2); Rr.append(c - tng * wid / 2)
        arms.append((L, Rr))
    return arms
def arm_polys(arms, trim=0.3, ice=0.36):
    out = []
    for L, Rr in arms:
        N = len(L) - 1
        for i in range(N):
            s = i / N; seamA = L[i] * (1 - trim) + Rr[i] * trim; seamB = L[i + 1] * (1 - trim) + Rr[i + 1] * trim
            body = "ice" if s < ice else "red"
            out.append(("gold", Polygon([L[i], L[i + 1], seamB, seamA])))
            out.append((body, Polygon([seamA, seamB, Rr[i + 1], Rr[i]])))
    return out
def vgeom(p):
    arms = vortex(*p); core = Point(0, 0).buffer(R * 0.11, 3)
    return unary_union([g.buffer(0) for _, g in arm_polys(arms)] + [core])
# traced (the parametric spiral fit only reached IoU .77 by filling the gaps): fine outline, colour by radius + gold edge band
mm = (m * 255).astype(np.uint8)
cs, _ = cv2.findContours(mm, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
c = max(cs, key=cv2.contourArea); c = cv2.approxPolyDP(c, 0.0018 * cv2.arcLength(c, True), True)[:, 0, :]
vs = Polygon([((x - w_ / 2) / sc, -(y - h_ / 2) / sc) for x, y in c]).buffer(0)
GATE["VORTEX_iou"] = round(iou(raster(vs, w_, h_, sc, w_ / 2, h_ / 2), m), 3); GATE["VORTEX_pts"] = len(c)
core = Point(0, 0).buffer(R * 0.08, 3).intersection(vs)
icez = Point(0, 0).buffer(R * 0.27, 4).intersection(vs).difference(core)
edge = vs.difference(vs.buffer(-0.07, join_style=2)).difference(core).difference(icez)
red = vs.difference(edge).difference(core).difference(icez)
A = vs.area; GATE["VORTEX_regions_pct"] = {k: round(100 * g.area / A) for k, g in [("red", red), ("gold", edge), ("ice", icez), ("white", core)]}
OUT["VORTEX"] = {"T": S["VORTEX"]["T"], "h": "flat", "regions": reg("red", red) + reg("gold", edge) + reg("ice", icez) + reg("white", core)}

# ---- STAR FLASH (8 rays, light/red halves, white core) ----
m = mask("FLASH_front"); h_, w_ = m.shape; Rpx = 111; R = S["STAR_FLASH"]["D"] / 2; sc = Rpx / R
def flash(diag=94 / 111, valley=48 / 111, core=0.26):
    regs = []; cpts = []
    for k in range(8):
        a = np.radians(90 + 45 * k); rt = R * (1 if k % 2 == 0 else diag)
        tip = (rt * np.cos(a), rt * np.sin(a)); ax = (core * R * np.cos(a), core * R * np.sin(a))
        vl = (valley * R * np.cos(a + np.radians(22.5)), valley * R * np.sin(a + np.radians(22.5)))
        vr = (valley * R * np.cos(a - np.radians(22.5)), valley * R * np.sin(a - np.radians(22.5)))
        regs.append(("gold", Polygon([ax, tip, vl]))); regs.append(("red", Polygon([ax, vr, tip])))
        cpts += [vr, ax]
    regs.append(("white", Polygon(cpts)))
    return regs
fr = flash(); GATE["STAR_FLASH_iou"] = round(iou(raster(unary_union([g for _, g in fr]), w_, h_, sc, w_ / 2, h_ / 2), m), 3)
OUT["STAR_FLASH"] = {"T": S["STAR_FLASH"]["T"], "h": "cone", "R": R, "regions": sum([reg(c, g) for c, g in fr], [])}

# ---- SPARK STREAK (ice tips, gold middle) ----
L_, H_ = S["SPARK_STREAK"]["L"], S["SPARK_STREAK"]["H"]; t = TR["SPARK_side"]; H_ = L_ * t["h"] / t["w"]
xs = [-L_ / 2, -L_ / 2 + 0.24 * L_, 0, L_ / 2 - 0.24 * L_, L_ / 2]
yv = lambda x: H_ / 2 * (1 - abs(x) / (L_ / 2))
sp = [("ice", Polygon([(xs[0], 0), (xs[1], yv(xs[1])), (xs[1], -yv(xs[1]))])),
      ("gold", Polygon([(xs[1], -yv(xs[1])), (xs[1], yv(xs[1])), (0, H_ / 2), (xs[3], yv(xs[3])), (xs[3], -yv(xs[3])), (0, -H_ / 2)])),
      ("ice", Polygon([(xs[3], yv(xs[3])), (xs[4], 0), (xs[3], -yv(xs[3]))]))]
m = mask("SPARK_side"); h_, w_ = m.shape; sc = w_ / L_
GATE["SPARK_STREAK_iou"] = round(iou(raster(unary_union([g for _, g in sp]), w_, h_, sc, w_ / 2, h_ / 2), m), 3)
OUT["SPARK_STREAK"] = {"T": S["SPARK_STREAK"]["T"], "h": "cone", "R": L_ / 2, "regions": sum([reg(c, g) for c, g in sp], [])}

# blade side IoU (traced, so near 1 by construction; checks the scaling)
m = mask("BLADE_side"); h_, w_ = m.shape; sc = w_ / S["STAR_BLADE"]["L"]
GATE["STAR_BLADE_iou"] = round(iou(raster(blade, w_, h_, sc, w_ / 2, h_ / 2), m), 3)
# wall flags: an edge gets a side wall only if it lies on the outline of the whole piece
from shapely.geometry import LineString
for k, P_ in OUT.items():
    U = unary_union([Polygon(r["ext"], r["holes"]).buffer(0) for r in P_["regions"]]).buffer(1e-7).buffer(-1e-7)
    B = U.boundary
    for r in P_["regions"]:
        def flags(loop):
            return [B.distance(Point((np.array(loop[i]) + np.array(loop[(i + 1) % len(loop)])) / 2)) < 2e-4 for i in range(len(loop))]
        r["wext"] = flags(r["ext"]); r["wholes"] = [flags(h) for h in r["holes"]]
json.dump(OUT, open("regions.json", "w")); json.dump(GATE, open("gate/gate2d.json", "w"), indent=1); print(json.dumps(GATE))
