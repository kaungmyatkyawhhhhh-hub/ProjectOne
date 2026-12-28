import numpy as np, os; from shape import OUT
def build(B):
    p = OUT+'keep.npz'; Z = np.load(p)
    for k in sorted({k[:-2] for k in Z.files}): B.add(k, Z[k+'/p'], Z[k+'/n'])
