"""Borders between asphalt and concrete as one clean line across the mouth of a side street (30 Dec 2026)."""
import numpy as np
import shapely
from shapely.geometry import LineString, Point, Polygon


def polys(g):
    return [p for p in shapely.get_parts(shapely.make_valid(g)) if p.geom_type == 'Polygon' and p.area > 1e-3] if g is not None and not g.is_empty else []


def lines_of(a, b):
    """the shared borders of two polygons as whole lines"""
    s = shapely.intersection(a.boundary, b.boundary)
    s = [g for g in shapely.get_parts(s) if g.geom_type in ('LineString', 'LinearRing') and g.length > 0]
    return [g for g in shapely.get_parts(shapely.line_merge(shapely.union_all(s))) if g.length > .5] if s else []


def corners(ln, over=25.0):
    """corners of a line sharper than 'over' degrees (pieces under half a stud do not count)"""
    c = np.array(ln.simplify(.1).coords)
    d = np.diff(c, axis=0)
    d = d[np.hypot(*d.T) > .5]
    if len(d) < 2:
        return 0
    u, v = d[:-1], d[1:]
    t = np.degrees(np.arctan2(u[:, 0] * v[:, 1] - u[:, 1] * v[:, 0], (u * v).sum(1)))
    return int((np.abs(t) > over).sum())


def straight(a, b, Q, tol=.12):
    """(a, b) with every border between them, that runs from kerb to kerb, replaced by its chord; plus what was done"""
    n = 0
    for ln in lines_of(a, b):
        p, q = Point(ln.coords[0]), Point(ln.coords[-1])
        ch = LineString([p, q])
        if ln.is_ring or max(p.distance(Q.boundary), q.distance(Q.boundary)) > tol or ch.length < 1 or ln.hausdorff_distance(ch) < .05:
            continue
        out = ch.difference(Q.buffer(.4)).length
        moved = sum(f.intersection(Q).area for f in shapely.get_parts(shapely.polygonize([shapely.union_all([ln, ch])]))) if out > .5 else 0
        print('   seam', [round(v) for v in ch.coords[0]], 'long', round(ch.length), 'outside', round(out), 'moved', round(moved)) if out > .5 else None
        if out > .6 * ch.length or moved > 6 * ch.length:            # where the chord cuts a kerbed corner the big road's surface runs to that kerb
            continue
        for f in shapely.get_parts(shapely.polygonize([shapely.union_all([ln, ch])])):
            r = f.representative_point()
            if a.contains(r):
                a, b = a.difference(f), shapely.union_all([b, f.intersection(Q)])
            else:
                b, a = b.difference(f), shapely.union_all([a, f.intersection(Q)])
        n += 1
    return a, b, n
