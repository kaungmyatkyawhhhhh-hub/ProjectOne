# System Python (shapely 2.x): union the font fill triangles into clean glyph polygons, fit + place them on the sign,
# make the dark outline as a true offset (buffer, no self-intersections), and triangulate every cap with constrained
# Delaunay (no slivers, no n-gons). -> glyphs.json for build_dexsign.py
import json, os, shapely
from shapely.geometry import Polygon, MultiPolygon
from shapely import affinity
HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = {  # key: (fit height, max width, centre x, centre z)
    "title": (1.85, 12.7, 1.15, 13.23),
    "sub": (0.44, 9.1, 0.8, 11.02),
}
def polys(g):
    return list(g.geoms) if isinstance(g, MultiPolygon) else [g]
def ring(r): return [list(map(lambda v: round(v, 5), p)) for p in list(r.coords)[:-1]]
def pack(g):
    out = []
    for p in polys(g):
        p = shapely.make_valid(shapely.set_precision(p, 1e-4))
        for q in polys(p) if not isinstance(p, Polygon) or True else [p]:
            if not isinstance(q, Polygon) or q.area < 1e-4: continue
            q = shapely.geometry.polygon.orient(q, 1.0)  # exterior CCW, holes CW
            tris = [t for t in shapely.constrained_delaunay_triangles(q).geoms if t.area > 1e-7]
            out.append({"ext": ring(q.exterior), "holes": [ring(h) for h in q.interiors],
                        "tris": [ring(shapely.geometry.polygon.orient(t, 1.0).exterior) for t in tris]})
    return out
res = {}
for key, (H, W, cx, cz) in SPEC.items():
    tris = json.load(open(os.path.join(HERE, "raw_%s.json" % key)))
    g = shapely.unary_union([Polygon(t).buffer(0) for t in tris if Polygon(t).area > 1e-9])
    g = g.buffer(1e-4).buffer(-1e-4)  # weld hairline seams between fill triangles
    x0, y0, x1, y1 = g.bounds
    s = min(H / (y1 - y0), W / (x1 - x0))
    g = affinity.translate(affinity.scale(g, s, s, origin=((x0 + x1) / 2, (y0 + y1) / 2)), cx - (x0 + x1) / 2, cz - (y0 + y1) / 2)
    g = g.simplify(0.006)
    res[key] = pack(g)
    print(key, "glyph polys", len(res[key]), "tris", sum(len(p["tris"]) for p in res[key]), "w %.2f h %.2f" % ((x1-x0)*s, (y1-y0)*s))
    if key == "title":
        o = g.buffer(0.15, quad_segs=2, join_style="round").simplify(0.01)
        res["title_outline"] = pack(o)
        print("outline polys", len(res["title_outline"]), "tris", sum(len(p["tris"]) for p in res["title_outline"]))
json.dump(res, open(os.path.join(HERE, "glyphs.json"), "w"))
