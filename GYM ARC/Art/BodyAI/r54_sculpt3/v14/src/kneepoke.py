# kneepoke.py <folder>: does the bent lower leg come through the SIDE of the shorts? worst distance outside the thigh surface (body units), per knee angle; > 0 = skin shows
import sys, os, runpy, math, numpy as np; sys.dont_write_bytecode = True; D = sys.argv[1]; m = runpy.run_path(f'{D}/sculpt54.py', run_name='x'); d = np.load(f'{D}/dense.npz'); S = d['LowerLeg_v'].astype(float); B = m['BK']['UpperLeg']; kn = .305 * 5.3
for a in (0, 30, 50, 70, 85, 95, 110):
    r = math.radians(a); y, z = S[:, 1] - kn, S[:, 2]; q = np.c_[S[:, 0], kn + y * math.cos(r) - z * math.sin(r) * -1 * -1, z * math.cos(r) + y * math.sin(r)]      # shin swings back
    k = (q[:, 1] > B.y0 + .03) & (q[:, 1] < 2.6) & (q[:, 0] > 1.2) & (q[:, 2] > -.62) & (q[:, 2] < .7); q = q[k]
    if not len(q): print(a, 'no points'); continue
    e = m['surf']('UpperLeg', q); i = e.argmax(); print('knee %3d worst %+.3f at x %.2f y %.2f z %.2f  points outside %d' % (a, e[i], *q[i], (e > 0).sum()))
