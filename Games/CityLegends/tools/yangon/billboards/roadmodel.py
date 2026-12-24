"""roadmodel.py: the 1:1 map's roads as flat shapes with heights, for checking where a billboard may stand (offline).
Source: build/city_1to1/roads05_LP1to12/roads.json (the network the place's road boxes and lanes were built from; OSM ODbL).
  Roads(root).hits(poly)  -> [(kind, name, height)] of every carriageway "R" / deck "D" / roundabout "R" under a flat shape
  Roads(root).walks(poly) -> pavement strips it touches
Sample fields: x y z tx tz _ halfLeft halfRight median lanes laneW walk; right of travel = (-tz, tx)."""
import json, os, pickle
import numpy as np
from shapely.geometry import Polygon, Point
from shapely.strtree import STRtree


class Roads:
    def __init__(self, root, cache=None):
        if cache and os.path.exists(cache):
            self.polys, self.info, self.wpolys, self.winfo, self.junctions = pickle.load(open(cache, 'rb'))
        else:
            d = json.load(open(os.path.join(root, 'build/city_1to1/roads05_LP1to12/roads.json')))
            self.polys, self.info, self.wpolys, self.winfo = [], [], [], []
            for r in d['roads']:
                self._strip(r['name'], 'R', r['s'], r.get('closed'), r.get('walkL', 0), r.get('walkR', 0), d['cut'].get(r['name']))
            for k in d['decks']:
                self._strip(k['name'], 'D', k['s'], False, 0, 0, None)
                for side in k.get('sides', []):
                    if isinstance(side, dict) and 's' in side:
                        self._strip(k['name'] + ' side', 'R', side['s'], False, 0, 0, None)
            for r in d['roundabouts']:
                ring = Point(r['c'][0], r['c'][2]).buffer(r['r_out'], 32).difference(Point(r['c'][0], r['c'][2]).buffer(max(r['r_in'], 0.1), 32))
                self.polys.append(ring); self.info.append(('R', r['name'], r['c'][1]))
            for w in d['driveways']:
                self.polys.append(Point(w['x'], w['z']).buffer(w['hw'] + 6)); self.info.append(('R', 'driveway', None))
            self.junctions = [(j['x'], j['z']) for j in d['junctions']]
            if cache:
                pickle.dump((self.polys, self.info, self.wpolys, self.winfo, self.junctions), open(cache, 'wb'))
        self.tree, self.wtree = STRtree(self.polys), STRtree(self.wpolys)

    def _strip(self, name, kind, s, closed, wl, wr, cut):
        a = np.array([q[:9] for q in s], float)
        n = len(a)
        for i in range(0, n - 1, 4):  # 4 samples (32 studs) a piece
            q = a[i:min(i + 5, n)]
            if len(q) < 2:
                continue
            nx, nz = -q[:, 4], q[:, 3]
            R = np.c_[q[:, 0] + nx * q[:, 7], q[:, 2] + nz * q[:, 7]]
            L = np.c_[q[:, 0] - nx * q[:, 6], q[:, 2] - nz * q[:, 6]]
            p = Polygon(np.r_[R, L[::-1]]).buffer(0)
            if p.is_empty:
                continue
            y = float(q[:, 1].mean())
            self.polys.append(p); self.info.append((kind, name, y))
            for sg, half, w in ((1, q[:, 7], wr), (-1, q[:, 6], wl)):
                if w and w > 0:
                    A = np.c_[q[:, 0] + sg * nx * half, q[:, 2] + sg * nz * half]
                    B = np.c_[q[:, 0] + sg * nx * (half + w), q[:, 2] + sg * nz * (half + w)]
                    pw = Polygon(np.r_[A, B[::-1]]).buffer(0)
                    if not pw.is_empty:
                        self.wpolys.append(pw); self.winfo.append((name, y, w))

    def hits(self, poly):
        return [self.info[i] for i in self.tree.query(poly, predicate='intersects')]

    def dist(self, poly, r):
        """nearest carriageway / deck within r studs: (distance, info)"""
        best = (r, None)
        for i in self.tree.query(poly.buffer(r)):
            d = self.polys[i].distance(poly)
            if d < best[0]:
                best = (d, self.info[i])
        return best

    def walks(self, poly):
        return [self.winfo[i] for i in self.wtree.query(poly, predicate='intersects')]
