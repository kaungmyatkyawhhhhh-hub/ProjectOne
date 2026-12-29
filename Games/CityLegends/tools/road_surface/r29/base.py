"""The example's cells: the paint as it lies in the game now (road_drape.py's own code) -> build/road26/paint29/<cell>.npz
    python base.py <cells>"""
import os, sys
import numpy as np
H = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(H))
import road_drape as rd
W = os.path.join(H, '..', '..', '..', 'build', 'road26')
if __name__ == '__main__':
    rd.init(W)
    os.makedirs(os.path.join(W, 'paint29'), exist_ok=True)
    for c in sys.argv[1].split(','):
        _, o, st = rd.cell_paint(c)
        np.savez(os.path.join(W, 'paint29', c + '.npz'), **{k: v for k, v in o.items() if k != 'W' and len(v)})
        print(c, dict(st))
