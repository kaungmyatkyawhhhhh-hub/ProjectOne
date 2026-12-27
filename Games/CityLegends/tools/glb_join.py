"""glb_join.py <out.glb> <a.glb> <b.glb> ...: many models in ONE upload (27 Dec 2026). Shapes only: pictures and materials are left
out (send those with pics_glb.py). Every mesh keeps its name, scale and turn; only the names tell them apart afterwards."""
import json, struct, sys
out, files = sys.argv[1], sys.argv[2:]
G = {'asset': {'version': '2.0'}, 'scene': 0, 'scenes': [{'nodes': []}], 'nodes': [], 'meshes': [], 'accessors': [], 'bufferViews': []}
blob = b''
for f in files:
    d = open(f, 'rb').read(); n = struct.unpack('<I', d[12:16])[0]; g = json.loads(d[20:20 + n]); b = d[28 + n:]
    keep = {}
    def acc(i):
        global blob
        if i in keep: return keep[i]
        a = dict(g['accessors'][i]); v = dict(g['bufferViews'][a['bufferView']]); assert 'sparse' not in a
        o = v.get('byteOffset', 0); blob += b'\0' * (-len(blob) % 4)
        G['bufferViews'].append({**v, 'buffer': 0, 'byteOffset': len(blob)}); blob += b[o:o + v['byteLength']]
        a['bufferView'] = len(G['bufferViews']) - 1; G['accessors'].append(a); keep[i] = len(G['accessors']) - 1; return keep[i]
    m0, n0 = len(G['meshes']), len(G['nodes'])
    for m in g['meshes']:
        ps = [{'attributes': {k: acc(v) for k, v in p['attributes'].items()}, **({'indices': acc(p['indices'])} if 'indices' in p else {}), 'mode': p.get('mode', 4)} for p in m['primitives']]
        G['meshes'].append({'name': m.get('name', ''), 'primitives': ps})
    for q in g['nodes']:
        q = {k: v for k, v in q.items() if k in ('name', 'mesh', 'translation', 'rotation', 'scale', 'matrix', 'children')}
        if 'mesh' in q: q['mesh'] += m0
        if 'children' in q: q['children'] = [c + n0 for c in q['children']]
        G['nodes'].append(q)
    G['scenes'][0]['nodes'] += [r + n0 for r in g['scenes'][g.get('scene', 0)]['nodes']]
blob += b'\0' * (-len(blob) % 4); G['buffers'] = [{'byteLength': len(blob)}]
j = json.dumps(G, separators=(',', ':')).encode(); j += b' ' * (-len(j) % 4)
open(out, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(j) + len(blob)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(blob), 0x004E4942) + blob)
print(out, len(files), 'files', len(G['meshes']), 'meshes', round((28 + len(j) + len(blob)) / 1e6, 2), 'MB', sorted(q.get('name', '') for q in G['nodes'])[:6])
