"""Joins many small .glb files into a few big ones (24 Dec 2026): one Open Cloud upload each instead of 140.
    python glb_join.py <out dir> <name> <max MB> <in1.glb> <in2.glb> ...
Only node + mesh glbs as road_pack.py / glb.py write them (one buffer, no pictures)."""
import json, os, struct, sys


def read(p):
    b = open(p, 'rb').read()
    n = struct.unpack('<I', b[12:16])[0]
    j = json.loads(b[20:20 + n])
    m = struct.unpack('<I', b[20 + n:24 + n])[0]
    return j, b[28 + n:28 + n + m]


def write(path, parts):
    buf, out = bytearray(), dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=[])], buffers=[], bufferViews=[], accessors=[], meshes=[], nodes=[], materials=[])
    for j, b in parts:
        while len(buf) % 4:
            buf.append(0)
        off, v0, a0, m0, n0, t0 = len(buf), len(out['bufferViews']), len(out['accessors']), len(out['meshes']), len(out['nodes']), len(out['materials'])
        buf += b
        for v in j['bufferViews']:
            out['bufferViews'].append(dict(v, byteOffset=v.get('byteOffset', 0) + off))
        for a in j['accessors']:
            out['accessors'].append(dict(a, bufferView=a['bufferView'] + v0))
        out['materials'] += j.get('materials', [])
        for m in j['meshes']:
            ps = []
            for p in m['primitives']:
                q = dict(p, attributes={k: x + a0 for k, x in p['attributes'].items()}, indices=p['indices'] + a0)
                if 'material' in p:
                    q['material'] = p['material'] + t0
                ps.append(q)
            out['meshes'].append(dict(m, primitives=ps))
        for n in j['nodes']:
            if 'children' in n: # (the file's own root: ours takes its place)
                assert not {'matrix', 'rotation', 'scale', 'translation'} & set(n), n
                continue
            q = dict(n)
            if 'mesh' in n:
                q['mesh'] = n['mesh'] + m0
            out['nodes'].append(q)
            out['scenes'][0]['nodes'].append(len(out['nodes']) - 1)
    out['nodes'].append(dict(name='Roads', children=out['scenes'][0]['nodes']))
    out['scenes'][0]['nodes'] = [len(out['nodes']) - 1]
    if not out['materials']:
        del out['materials']
    out['buffers'] = [dict(byteLength=len(buf))]
    js = json.dumps(out, separators=(',', ':')).encode()
    js += b' ' * (-len(js) % 4)
    buf += b'\0' * (-len(buf) % 4)
    with open(path, 'wb') as f:
        f.write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + buf)


if __name__ == '__main__':
    d, name, mb, files = sys.argv[1], sys.argv[2], float(sys.argv[3]) * 1e6, sys.argv[4:]
    os.makedirs(d, exist_ok=True)
    k, cur, size, meshes = 1, [], 0, 0
    for i, f in enumerate(files + [None]):
        s = os.path.getsize(f) if f else 0
        if cur and (f is None or size + s > mb):
            write(os.path.join(d, '%s_%d.glb' % (name, k)), cur)
            meshes += sum(len(j['meshes']) for j, _ in cur)
            k, cur, size = k + 1, [], 0
        if f:
            cur.append(read(f))
            size += s
    print(name, k - 1, 'files', meshes, 'meshes')
