"""A new car that is not in the game yet -> the form tools/cabins/build.py reads.  python tools/newcar/npz_for_cabin.py <id> [car.npz]
In:  build/new4/<id>/car.npz (made by the outside's own scripts from <id>_doors.fbx): game/<part> = what the door file holds, src/<part>:<material> = the whole car.
     The door file holds only the parts the doors were cut from; every other part (roof, wings, underside ...) is taken over from src/ here.
Out: build/cabins27/<id>/car.npz   game/<part>/p,n,uv, the file's axes (x = left, -y = front, z = up, metres)
     build/cabins27/<id>/studio.txt  name|middle|size of every part in studs, as build/moves/parts_in_studio.txt has them for cars in the game (tools/cabins/car.py
     falls back to it). Root = the middle of the whole car standing on its wheels, as in the game's cars. When the car is in Studio, delete studio.txt: the real list counts.
Works for bentz_g63, bentz_cls63s, bentz_cla45, lexis_lx570. No Blender."""
import os, re, sys
import numpy as np
ROOT = os.path.abspath(os.path.dirname(os.path.abspath(__file__))+'/../..')


def convert(cid, path=None):
    path = path or ROOT+'/build/new4/%s/car.npz' % cid
    if not os.path.exists(path): raise SystemExit('no %s: first the outside with its doors (doors.py + car.npz), then this' % path)
    Z = np.load(path); names = sorted({k.rsplit('/', 1)[0] for k in Z.files}); P = {}
    base = lambda n: re.sub(r'\.\d+$', '', n.split('__')[-1])
    game = [n for n in names if n.startswith('game/')]; have = {base(n[5:]) for n in game}
    if not any('__' in n for n in game): raise SystemExit('no doors in %s: parts must be called DR__Body_Paint and so on' % path)
    for n in game: P[n[5:]] = n
    for n in names:                                                                          # whole parts no door was cut from
        if n.startswith('src/') and base(n[4:].split(':')[0]) not in have: P[n[4:].split(':')[0]] = n
    q = np.concatenate([Z[n+'/p'].reshape(-1, 3) for n in P.values()]); lo, hi = q.min(0), q.max(0)
    root = np.array([0, (lo[1]+hi[1])/2, hi[2]/2])                                           # z = 0 is the road
    f = lambda p: np.stack([-p[:, 0], p[:, 2]-root[2], p[:, 1]-root[1]], 1)*3
    out, rows = {}, ['#'+cid+'@doors']
    for k, n in sorted(P.items()):
        for t in ('p', 'n', 'uv'): out['game/%s/%s' % (k, t)] = Z[n+'/'+t]
        v = f(Z[n+'/p'].reshape(-1, 3).astype(float)); a, b = v.min(0), v.max(0)
        rows.append('%s|%s|%s' % (k.split('__')[-1], ' '.join('%.4f' % x for x in (a+b)/2), ' '.join('%.4f' % x for x in b-a)))
    d = ROOT+'/build/cabins27/%s/' % cid; os.makedirs(d, exist_ok=True); np.savez_compressed(d+'car.npz', **out); open(d+'studio.txt', 'w', encoding='utf8').write('\n'.join(rows)+'\n')
    print('%s: %d parts (%d from the door file), root %s, wrote %s' % (cid, len(P), len(game), root.round(4).tolist(), d))


if __name__ == '__main__': convert(*sys.argv[1:3])
