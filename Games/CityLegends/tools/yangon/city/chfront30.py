"""chfront30: the street kit in front of Yangon City Hall. python chfront30.py  ->  imports/sync/landmarks/chfront30/<piece>.glb, tex/*.png, build/famous30/chfront/pieces.json
Each file is one mesh, 1 unit = 1 stud. The file's origin is the middle of the foot; Roblox puts a part's position in the middle of its box, so pieces.json holds `foot` = the foot seen from that middle."""
import json, os, struct, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); R = os.path.abspath(HERE + '/../../..')
from glb import write_glb, check_glb
import chfront30_plants, chfront30_iron, chfront30_plants_tex, chfront30_iron_tex
OUT = R + '/imports/sync/landmarks/chfront30'; LIMIT = dict(palm=1500, clip=700, fence=600, pier=600, gate=600)


def move(path, c):
    """put the node at the box middle, so the file's own origin is the foot (x and z are written turned, see glb.py)"""
    b = open(path, 'rb').read(); n = struct.unpack_from('<I', b, 12)[0]; j = json.loads(b[20:20 + n]); rest = b[20 + n:]
    j['nodes'][0]['translation'] = [-c[0], c[1], -c[2]]; s = json.dumps(j, separators=(',', ':')).encode(); s += b' ' * (-len(s) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 20 + len(s) + len(rest)) + struct.pack('<I4s', len(s), b'JSON') + s + rest)


def main():
    os.makedirs(OUT + '/tex', exist_ok=True); res = {}
    if '--notex' not in sys.argv: chfront30_plants_tex.picture(OUT + '/tex/plants.png'); chfront30_iron_tex.picture(OUT + '/tex/iron.png')
    for tex, L in (('plants', chfront30_plants.pieces()), ('iron', chfront30_iron.pieces())):
        for name, m in L:
            p = '%s/%s.glb' % (OUT, name); info = write_glb(p, [(name, m)], 'chfront30.py'); n, bad = check_glb(p, info); i = info[name]; move(p, i['centre'])
            assert not bad and i['tris'] <= LIMIT[name.split('_')[0]], (name, bad, i['tris'])
            res[name] = dict(size=[round(v, 3) for v in i['size']], foot=[round(-v, 3) for v in i['centre']], tris=i['tris'], picture=tex + '.png'); print(name, res[name])
    json.dump(res, open(R + '/build/famous30/chfront/pieces.json', 'w'), indent=1)


if __name__ == '__main__': main()
