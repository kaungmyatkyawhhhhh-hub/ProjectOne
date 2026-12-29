"""python merge.py <work>   bridge pieces: the old ones of the four cells, the foot's new parapets, and every new BG piece"""
import os, sys
import numpy as np
from kit import OLD
CELLS = ['22x24', '23x24', '23x27', '23x28']


def main(work):
    f = os.path.join(work, 'bridge_foot.npz')
    old = np.load(f if os.path.exists(f) else os.path.join(OLD, 'bridge.npz'))
    out = {k: old[k] for k in old.files if any('_' + c in k for c in CELLS)}
    for n in ('bg.npz', 'bg_foot.npz'):
        if os.path.exists(os.path.join(work, n)):
            z = np.load(os.path.join(work, n))
            q = np.floor(z['T'].mean(1)[:, [0, 2]] / 1536).astype(int)
            for c in CELLS:
                i = (q == list(map(int, c.split('x')))).all(1)
                if i.any():
                    for k, v in ((f'BG_{c}', z['T'][i]), (f'BG_{c}_c', z['C'][i])):
                        out[k] = np.concatenate([out[k], v]) if k in out else v
    np.savez(os.path.join(work, 'bridge.npz'), **out)
    print({k: len(v) for k, v in out.items()})


if __name__ == '__main__':
    main(sys.argv[1])
