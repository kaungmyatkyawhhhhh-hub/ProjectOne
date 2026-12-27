"""glb_scale.py <in.glb> <out.glb> <factor>: the same model, bigger. Roblox's importer merges points closer than about
0.001 stud, so small fine pieces (plate letters, needles) come out chewed: upload them 20 times bigger, set Size in Studio."""
import json, struct, sys
import numpy as np
a, b, k = sys.argv[1], sys.argv[2], float(sys.argv[3])
d = open(a, 'rb').read()
n = struct.unpack('<I', d[12:16])[0]; g = json.loads(d[20:20 + n]); at = 20 + n; m = struct.unpack('<I', d[at:at + 4])[0]; blob = bytearray(d[at + 8:at + 8 + m])
done = set()
for mesh in g['meshes']:
    for p in mesh['primitives']:
        i = p['attributes']['POSITION']
        if i in done: continue
        done.add(i); acc = g['accessors'][i]; v = g['bufferViews'][acc['bufferView']]
        assert acc['componentType'] == 5126 and not v.get('byteStride') or v.get('byteStride') == 12
        o = v.get('byteOffset', 0) + acc.get('byteOffset', 0); c = acc['count'] * 3
        x = np.frombuffer(bytes(blob[o:o + c * 4]), '<f4') * k; blob[o:o + c * 4] = x.astype('<f4').tobytes()
        acc['min'] = [float(t) for t in x.reshape(-1, 3).min(0)]; acc['max'] = [float(t) for t in x.reshape(-1, 3).max(0)]
for q in g['nodes']:
    if 'translation' in q: q['translation'] = [t * k for t in q['translation']]
    if 'matrix' in q: q['matrix'][12:15] = [t * k for t in q['matrix'][12:15]]
j = json.dumps(g, separators=(',', ':')).encode(); j += b' ' * (-len(j) % 4)
open(b, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(j) + len(blob)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(blob), 0x004E4942) + bytes(blob))
print(b, len(done), 'meshes x', k)
