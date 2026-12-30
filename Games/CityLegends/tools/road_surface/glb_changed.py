"""Only what changed goes up again (26 Dec 2026): compares two sets of road packs and writes the kinds of a cell that differ.
    python glb_changed.py <old glb dir> <new glb dir> <out dir> <name>      -> <out dir>/<name>_<n>.glb + <name>_swap.txt
A fifth word = a .json list of cells: only those (the rest differs by a hair and may stay).
A sixth word = only these kinds, e.g. L,LY,LZ (the new folder holds nothing else).
The .txt has a line "cell kind" for every kind of a cell to take out in Studio before the new pieces go in (also kinds that are gone)."""
import collections, glob, hashlib, json, os, sys
import glb_join
old, new, out, name = sys.argv[1:5]


def parts(d):
    """{(cell, kind): {hash of a mesh: (json, bytes of that mesh alone)}}"""
    r = collections.defaultdict(dict)
    for f in sorted(glob.glob(os.path.join(d, '*.glb'))):
        j, b = glb_join.read(f)
        for n in j['nodes']:
            if 'mesh' not in n:
                continue
            m = j['meshes'][n['mesh']]
            q = m['name'].split('_')
            p = m['primitives'][0]
            acc, view, buf = [], [], bytearray()
            for i in list(p['attributes'].values()) + [p['indices']]:
                a = j['accessors'][i]
                v = j['bufferViews'][a['bufferView']]
                while len(buf) % 4:
                    buf.append(0)
                view.append(dict(v, buffer=0, byteOffset=len(buf)))
                acc.append(dict(a, bufferView=len(view) - 1))
                o = v.get('byteOffset', 0)
                buf += b[o:o + v['byteLength']]
            pr = dict(p, attributes={k: x for x, k in enumerate(p['attributes'])}, indices=len(acc) - 1)
            pr.pop('material', None)
            js = dict(accessors=acc, bufferViews=view, meshes=[dict(m, primitives=[pr])], nodes=[dict(n, mesh=0)])
            if 'material' in p:
                js['materials'] = [j['materials'][p['material']]]
                pr['material'] = 0
            r[q[1].split('s')[0], q[0]][hashlib.md5(m['name'].encode() + bytes(buf)).hexdigest()] = (js, bytes(buf))
    return r


A, B = parts(old), parts(new)
only = set(json.load(open(sys.argv[5]))) if len(sys.argv) > 5 else None
diff = sorted(k for k in set(A) | set(B) if set(A.get(k, ())) != set(B.get(k, ())) and (only is None or k[0] in only) and (len(sys.argv) < 7 or k[1] in sys.argv[6].split(',')))
os.makedirs(out, exist_ok=True)
for f in glob.glob(os.path.join(out, name + '_*.glb')):
    os.remove(f)
cur, size, n, tot = [], 0, 1, 0
for x in [m for k in diff for m in B.get(k, {}).values()] + [None]:
    s = len(x[1]) + 1200 if x else 0
    if cur and (x is None or size + s > 16e6):
        glb_join.write(os.path.join(out, '%s_%d.glb' % (name, n)), cur)
        tot += len(cur)
        cur, size, n = [], 0, n + 1
    if x:
        cur.append(x)
        size += s
open(os.path.join(out, name + '_swap.txt'), 'w').write('\n'.join('%s %s' % k for k in diff))
print('cells and kinds', len(set(A) | set(B)), 'changed', len(diff), dict(collections.Counter(k[1] for k in diff)), 'meshes', tot, 'files', n - 1)
