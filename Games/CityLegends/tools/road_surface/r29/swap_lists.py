"""python swap_lists.py <batch> [road boxes.json] [median boxes.json ...]   writes build/roads29/upload/<batch>_data.luau for RoadSwap29.luau"""
import glob, json, math, os, sys
import numpy as np
import shapely
from kit import ROOT
import glb_join
U = os.path.join(ROOT, 'build', 'roads29', 'upload')


def strip(work, line, w, cells, step=5.0):
    """boxes for a narrow kerbed strip: top on its drawn pavement"""
    T = np.concatenate([np.load(os.path.join(work, 'kp', c + '.npz'))['P'] for c in cells])
    T = T[shapely.intersects(line.buffer(w / 2), shapely.polygons(T[:, :, [0, 2]]))]
    from scipy.spatial import cKDTree
    v = T.reshape(-1, 3)
    t, r = cKDTree(v[:, [0, 2]]), []
    for s in np.arange(step / 2, line.length, step):
        p, a, b = (np.array(line.interpolate(max(0, min(line.length, s + e))).coords[0]) for e in (0, -step / 2, step / 2))
        r.append(dict(x=round(p[0], 2), z=round(p[1], 2), top=round(float(v[t.query(p)[1], 1]), 2), sx=w, sz=round(abs(b - a)[1], 1), slopeX=0, slopeZ=0))
    return r


if __name__ == '__main__':
    name = sys.argv[1]
    row = lambda b: '\t{ %s, %s, %s, %s, %s, %s, %s },' % (b['x'], b['top'], b['z'], b['sx'], b['sz'], b['slopeX'], b['slopeZ'])
    road = [b for b in json.load(open(sys.argv[2])) if not b.get('why', '').startswith('height -')] if len(sys.argv) > 2 else []   # lower than the old picture: the box there is right already
    med = []
    for f in sys.argv[3:]:
        for b in json.load(open(f)):
            if 'pitch' in b:
                p = math.radians(b['pitch'])
                b = dict(x=b['x'], z=b['z'], top=round(b['y'] + .5, 2), sx=b['sx'], sz=round(b['sz'] * math.cos(p), 1), slopeX=0, slopeZ=round(-math.tan(p), 4))
            med.append(b)
    files = sorted(glob.glob(os.path.join(U, name + '_[0-9]*.glb')))
    n = sum(len(glb_join.read(f)[0]['meshes']) for f in files)
    lst = open(os.path.join(U, name + '_swap.txt')).read().strip()
    open(os.path.join(U, name + '_data.luau'), 'w', encoding='utf-8', newline='\n').write(
        '-- batch %s for tools/road_surface/RoadSwap29.luau (made by r29/swap_lists.py). Boxes: x, top, z, size x, size z, rise per stud to +x, to +z\n' % name
        + 'return {\n\tname = "%s",\n\tpieces = %d,\n\tlist = [[\n%s\n]],\n\troad = {\n%s\n\t},\n\tmedian = {\n%s\n\t},\n}\n' % (name, n, lst, '\n'.join(map(row, road)), '\n'.join(map(row, med))))
    print(name, 'files', len(files), 'pieces', n, 'lines in the list', lst.count('\n') + 1, 'road boxes', len(road), 'median boxes', len(med))
