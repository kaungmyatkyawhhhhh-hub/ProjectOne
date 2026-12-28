"""python tools/newcar/g63/build.py [views] -> build/new4/bentz_g63/parts.npz (+ quick pictures q_<view>.png). Then to_blend.py in Blender."""
import sys, os, time; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from kit import *
import importlib, rast, cv2
OUT = os.path.abspath(HERE+'/../../../build/new4/bentz_g63')+'/'
def all_parts():
    B = Bag()
    for m in ('side', 'flank', 'front', 'nose', 'rear', 'top'):
        if os.path.exists(f'{HERE}/{m}.py'): importlib.import_module(m).build(B, B)
    return B.done()
if __name__ == '__main__':
    t = time.time(); D = all_parts(); np.savez(OUT+'parts.npz', **{k+s: v[i].astype(np.float32) for k, v in D.items() for i, s in enumerate(('/p', '/n'))})
    print('triangles', sum(len(v[0]) for v in D.values()), {k: len(v[0]) for k, v in sorted(D.items())}, round(time.time()-t, 1), 's')
    if len(sys.argv) > 1:
        for v in sys.argv[1].split(','): cv2.imwrite(OUT+f'q_{v}.png', rast.render(D, v, 1200, 750))
