"""The street bench as meshes (26 Dec 2026, less lag, same look): StreetPropKit.Bench was 330 parts, 104 times on the map (34,000 parts).
Its two iron arms were 152 little blocks each. Here the outline of exactly those blocks becomes one mesh, the 22 bolts another.
python tools/street/bench_mesh.py   (from Games/CityLegends); reads imports/sync/bench26/bench_old_pieces.csv (kind, size, CFrame in the
bench's own box, printed from Studio), writes arm.glb, bolts.glb, bench26.json. Put in with tools/yangon/Bench26.luau."""
import json, numpy as np, trimesh
from shapely import constrained_delaunay_triangles
from shapely.geometry import Polygon
from shapely.ops import unary_union
D = 'imports/sync/bench26/'
rows = []
for l in open(D + 'bench_old_pieces.csv'):
    q = l.strip().split(',')
    if len(q) == 16: v = np.array(q[1:], float); rows.append((q[0], v[:3], v[3:6], v[6:].reshape(3, 3)))
print(len(rows), 'old pieces')
def flat(size, pos, rot):                                  # a block seen from the side: its corners in (y, z)
    c = np.array([[0, y, z] for y, z in ((-.5, -.5), (.5, -.5), (.5, .5), (-.5, .5))]) * size
    p = c @ rot.T + pos
    return Polygon(p[:, 1:])
def loops(poly): return [np.array(r.coords)[:-1] for r in (poly.exterior, *poly.interiors)]
def solid(shape, w, name):                                 # the outline, w thick
    ms = []
    for g in (shape.geoms if hasattr(shape, 'geoms') else [shape]):
        t = [np.array(a.exterior.coords)[:3] for a in constrained_delaunay_triangles(g).geoms]     # only the outline's own corners
        v, i = np.unique(np.concatenate(t).round(6), axis=0, return_inverse=True); f = i.reshape(-1, 3)
        a, b, c = v[f[:, 0]], v[f[:, 1]], v[f[:, 2]]; d, e = b - a, c - a; cw = d[:, 0] * e[:, 1] - d[:, 1] * e[:, 0] < 0; f[cw] = f[cw][:, ::-1]
        ms.append(trimesh.creation.extrude_triangulation(v, f, w))
    m = trimesh.util.concatenate(ms)
    v = m.vertices; m.vertices = np.c_[v[:, 2] - w / 2, v[:, 0], v[:, 1]]   # (y, z, thickness) -> (x, y, z): an even turn, faces stay right
    return m
def save(m, name, dark):
    lo, hi = m.bounds; mid = (lo + hi) / 2; m = m.copy(); m.apply_translation(-mid)
    m = trimesh.Trimesh(m.vertices[m.faces].reshape(-1, 3), np.arange(len(m.faces) * 3).reshape(-1, 3), process=False)   # hard edges
    h = (m.vertices[:, 1] - m.vertices[:, 1].min()) / np.ptp(m.vertices[:, 1])
    s = (dark + (1 - dark) * h) * 255                      # a little darker at the foot
    m.visual = trimesh.visual.ColorVisuals(m, vertex_colors=np.c_[s, s, s, np.full(len(s), 255)].astype(np.uint8))
    sc = trimesh.Scene(); sc.add_geometry(m, node_name=name, geom_name=name); sc.export(D + name + '.glb')
    t = trimesh.Trimesh(m.vertices, m.faces); t.merge_vertices()
    print(name, 'triangles', len(m.faces), 'size', (hi - lo).round(3), 'closed', t.is_watertight, 'volume %.3f' % t.volume)
    return dict(mid=mid.round(4).tolist(), size=(hi - lo).round(4).tolist(), tris=len(m.faces))
arm = [r for r in rows if r[0] == 'B' and r[2][0] < 0]
right = [r for r in rows if r[0] == 'B' and r[2][0] > 0]
x = [float(np.mean([r[2][0] for r in a])) for a in (arm, right)]
wide = unary_union([flat(*r[1:]) for r in arm if r[1][0] > .15]).buffer(.002).buffer(-.002)
thin = unary_union([flat(*r[1:]) for r in arm if r[1][0] < .15]).buffer(.002).buffer(-.002)
old = wide.union(thin); T = .004
wide, thin = wide.simplify(T), thin.simplify(T)
thin = thin.difference(wide.buffer(-.02))                  # what is inside the wide iron is never seen
new = wide.union(thin)
print('arm outline: old area %.4f, new %.4f, same %.4f' % (old.area, new.area, old.intersection(new).area / old.union(new).area))
R = {'arm': save(trimesh.util.concatenate([solid(wide, .1993, 'wide'), solid(thin, .0996, 'thin')]), 'arm', .74), 'arm_x': x}
b = []
for k, s, p, r in rows:
    if k == 'C':
        c = trimesh.creation.cylinder(radius=s[1] / 2, height=s[0], sections=8)   # along z
        turn = np.array([[0, 0, 1.], [1, 0, 0], [0, 1, 0]])                        # its z -> the part's x
        c.apply_transform(np.r_[np.c_[r @ turn, p], [[0, 0, 0, 1]]]); b.append(c)
R['bolts'] = save(trimesh.util.concatenate(b), 'bolts', .86)
json.dump(R, open(D + 'bench26.json', 'w'), indent=1); print(json.dumps(R))
# the old bench as one file, to compare pictures
o = []
for k, s, p, r in rows:
    if k in 'BC':
        m = trimesh.creation.box(s) if k == 'B' else None
        if m is None: m = trimesh.creation.cylinder(radius=s[1] / 2, height=s[0], sections=24); m.apply_transform(np.r_[np.c_[np.array([[0, 0, 1.], [1, 0, 0], [0, 1, 0]]), [0, 0, 0]], [[0, 0, 0, 1]]])
        m.apply_transform(np.r_[np.c_[r, p], [[0, 0, 0, 1]]]); o.append(m)
o = trimesh.util.concatenate(o); print('old iron and bolts:', len(o.faces), 'triangles'); o.export('build/bench26/old.glb')
n = []
for i, name in enumerate(('arm', 'arm', 'bolts')):
    m = trimesh.load(D + name + '.glb', force='mesh'); mid = np.array(R[name]['mid']); 
    if name == 'arm': mid[0] = x[i]
    m.apply_translation(mid); n.append(m)
trimesh.util.concatenate(n).export('build/bench26/new.glb')
