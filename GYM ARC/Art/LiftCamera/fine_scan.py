"""Fine scan: python fine_scan.py <azimuth>. Heights .8-1.4, three screens. Views that break fewest rules, lowest camera first."""
import itertools, sys, time
from scan_bench import *
A = int(sys.argv[1]); R = []; T = time.time()
for v in itertools.product((A,), range(44, 65, 2), (5.5, 6, 6.5, 7, 7.5, 8), (0, .3), (-.6, -.3, 0)):
    if time.time() - T > 75: print('stopped early'); break
    if len(check(1, *v, 16/9)) > 1: continue
    t = total(v); R.append((sum(len(b) for *_, b in t), v, [(s, round(a, 1), b) for s, a, b in t if b][:2]))
R.sort(key=lambda t: (t[0], t[1][1], abs(t[1][3]) + abs(t[1][4]))); print(A, len(R)); [print('  ', *r) for r in R[:4]]; print('   no shift:', *[r for r in R if r[1][3] == r[1][4] == 0][:2])
