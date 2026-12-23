"""Same rules with a spotter standing at Spot_Middle (0, z -4.3): python spotter_scan.py <azimuth>"""
import itertools, sys, time
import scan_bench as b
from scan_bench import *
old = b.boxes; b.boxes = lambda bar, R=1.15: old(bar, R) + [(np.array([0, 2.6, -4.3]), np.array([1.0, 2.6, .55]))]
A = int(sys.argv[1]); R = []; T = time.time()
for v in itertools.product((A,), range(50, 65, 2), (5.5, 6, 6.5, 7, 7.5), (0, .6, 1.2), (0, .4, .8)):
    if time.time() - T > 70: print('stopped early'); break
    if len(check(1, *v, 16/9)) > 1: continue
    t = total(v); R.append((sum(len(x) for *_, x in t), v, [(s, round(a, 1), x) for s, a, x in t if x][:2]))
R.sort(key=lambda t: (t[0], abs(t[1][3]) + abs(t[1][4]), t[1][1])); print(A, len(R)); [print('  ', *r) for r in R[:3]]
