import json, os, shapely
from shapely.geometry import Polygon, MultiPolygon
from shapely import affinity
HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = {"GYMARC": (0.34, 2.0), "COLD": (0.36, 3.1), "W25": (0.22, 1.3), "W10": (0.22, 1.3), "W35": (0.22, 1.3), "W5": (0.22, 1.3)}
def polys(g): return list(g.geoms) if isinstance(g, MultiPolygon) else [g]
def ring(r): return [[round(a, 5), round(b, 5)] for a, b in list(r.coords)[:-1]]
raw = json.load(open(os.path.join(HERE, "raw_detail.json"))); res = {}
for key, (H, W) in SPEC.items():
    g = shapely.unary_union([Polygon(t) for t in raw[key] if Polygon(t).area > 1e-9]).buffer(1e-4).buffer(-1e-4)
    x0, y0, x1, y1 = g.bounds; s = min(H / (y1 - y0), W / (x1 - x0))
    g = affinity.translate(affinity.scale(g, s, s, origin=((x0 + x1) / 2, (y0 + y1) / 2)), -(x0 + x1) / 2, -(y0 + y1) / 2).simplify(0.004)
    out = []
    for p in polys(shapely.make_valid(g)):
        for q in polys(p):
            if not isinstance(q, Polygon) or q.area < 1e-5: continue
            q = shapely.geometry.polygon.orient(q, 1.0)
            tris = [shapely.geometry.polygon.orient(t, 1.0) for t in shapely.constrained_delaunay_triangles(q).geoms if t.area > 1e-8]
            out.append({"ext": ring(q.exterior), "holes": [ring(h) for h in q.interiors], "tris": [ring(t.exterior) for t in tris]})
    res[key] = out; print(key, len(out), sum(len(p["tris"]) for p in out), "w %.2f" % ((x1 - x0) * s))
json.dump(res, open(os.path.join(HERE, "glyphs_detail.json"), "w"))
