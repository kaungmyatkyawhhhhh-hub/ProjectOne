"""signs_in_lots.py (31 Dec 2026): baked shop signs that still hang where a new building replaced the old houses.
    python signs_in_lots.py <keepout.csv> [write]    csv: name,x,z,halfx,halfz,rx,rz (KeepOut boxes, exported from Studio Edit)
Counts them per lot; write = imports/sync/signs/cut/<sheet>.glb for every sheet that loses signs. Then ShopSignsCut31 in Studio."""
import glob, json, os, struct, sys
import numpy as np
from collections import Counter
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
SRC = os.path.join(R, 'imports', 'sync', 'signs')
OUT = os.path.join(SRC, 'cut')
CT = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
GROW = 1.5
FLIP = np.array([-1, 1, -1])  # Studio turns a glb by 180 degrees; the sheets were written for that
def load(f):
    b = open(f, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]
    return json.loads(b[20:20 + n]), b[28 + n:]
def acc(j, d, i):
    a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); c = NC[a['type']]
    assert not v.get('byteStride')
    return np.frombuffer(d, CT[a['componentType']], a['count'] * c, o).reshape(-1, c).copy()
def main():
    lots = [l.strip().split(',') for l in open(sys.argv[1]) if l.count(',') == 6]
    L = np.array([[float(v) for v in l[1:]] for l in lots]); names = [l[0] for l in lots]
    write = 'write' in sys.argv; tot = bad = 0; by = Counter(); out = []
    if write:
        os.makedirs(OUT, exist_ok=True)
        for f in glob.glob(os.path.join(OUT, '*.glb')): os.remove(f)
    for f in sorted(glob.glob(os.path.join(SRC, 'shop_signs_pack_*.glb'))):
        j, d = load(f)
        for nd in j['nodes']:
            if 'mesh' not in nd: continue
            pr = j['meshes'][nd['mesh']]['primitives'][0]
            P = acc(j, d, pr['attributes']['POSITION']); I = acc(j, d, pr['indices']).reshape(-1, 3).astype(int)
            nm = nd['name']; c = [float(v.replace('m', '-')) / 100 for v in nm.split('_')[3:6]]
            W = P * FLIP + np.array(c)
            # pieces that hang together
            par = np.arange(len(P))
            def find(a):
                while par[a] != a: par[a] = par[par[a]]; a = par[a]
                return a
            for t in I:
                a, b2, c2 = find(t[0]), find(t[1]), find(t[2]); par[b2] = a; par[c2] = a
            root = np.array([find(i) for i in range(len(P))]); u, inv = np.unique(root, return_inverse=True)
            cen = np.stack([np.bincount(inv, W[:, k]) / np.bincount(inv) for k in (0, 2)], 1)
            kill = np.zeros(len(u), bool)
            for n, (x, z, hx, hz, rx, rz) in zip(names, L):
                e = cen - (x, z); a = e @ (rx, rz); b2 = e @ (-rz, rx)
                k = (abs(a) < hx + GROW) & (abs(b2) < hz + GROW) & ~kill
                if k.any(): by[n] += int(k.sum()); kill |= k
            tot += len(u); bad += int(kill.sum())
            if kill.any(): out.append((nm, int(kill.sum()), len(u)))
            if kill.any() and write:
                keep = ~kill[inv]; J = I[keep[I[:, 0]]]; m = np.cumsum(keep) - 1; J = m[J]
                bufs, views, accs, att = b'', [], [], {}
                def put(a, typ, ct, tgt, mm=False):
                    nonlocal bufs
                    r = a.tobytes(); views.append(dict(buffer=0, byteOffset=len(bufs), byteLength=len(r), target=tgt)); bufs += r + b'\0' * (-len(r) % 4)
                    q = dict(bufferView=len(views) - 1, componentType=ct, count=len(a), type=typ)
                    if mm: q['min'], q['max'] = a.min(0).tolist(), a.max(0).tolist()
                    accs.append(q); return len(accs) - 1
                Q = W[keep]; mid = (Q.min(0) + Q.max(0)) / 2
                for k, i in pr['attributes'].items():
                    a = acc(j, d, i)[keep]
                    if k == 'POSITION': a = ((Q - mid) * FLIP).astype(np.float32)
                    att[k] = put(a, j['accessors'][i]['type'], j['accessors'][i]['componentType'], 34962, k == 'POSITION')
                ix = put(J.astype(np.uint32).reshape(-1, 1), 'SCALAR', 5125, 34963)
                o = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=[0])], nodes=[dict(name='S', mesh=0)], meshes=[dict(name='S', primitives=[dict(attributes=att, indices=ix)])], accessors=accs, bufferViews=views, buffers=[dict(byteLength=len(bufs))])
                h = json.dumps(o).encode(); h += b' ' * (-len(h) % 4)
                s = '_'.join(nm.split('_')[:3])
                open(os.path.join(OUT, s + '.glb'), 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(h) + len(bufs)) + struct.pack('<I4s', len(h), b'JSON') + h + struct.pack('<I4s', len(bufs), b'BIN\0') + bufs)
                print('CUT', s, *(round(float(v), 4) for v in mid), *(round(float(v), 3) for v in np.ptp(Q, 0)))
    print('signs', tot, 'in lots', bad, 'sheets', len(out)); print(by.most_common(40)); print(out[:6])
if __name__ == '__main__': main()
