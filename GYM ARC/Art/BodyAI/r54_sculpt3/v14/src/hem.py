# hem.py <letters>: is the lower leg inside the shorts at the hem? smallest gap in studs, all the way round (negative = skin shows through)
import sys, os, numpy as np
H = os.path.dirname(os.path.abspath(__file__))
for L in sys.argv[1].split(','):
    B = np.load(f'{H}/body_{L}.npz'); T, S = B['LeftUpperLeg_V'], B['LeftLowerLeg_V']; TF, SF = B['LeftUpperLeg_F'], B['LeftLowerLeg_F']; y0 = T[:, 1].min() if 0 else np.sort(T[:, 1])[5]
    def ring(V, F, y):      # outline of a part at height y, as radius per angle round the shared middle
        P = []
        for a, b in ((0, 1), (1, 2), (2, 0)):
            p, q = V[F[:, a]], V[F[:, b]]; m = (p[:, 1] - y) * (q[:, 1] - y) < 0; t = ((y - p[m, 1]) / (q[m, 1] - p[m, 1]))[:, None]; P.append((p[m] + (q[m] - p[m]) * t)[:, [0, 2]])
        return np.concatenate(P)
    worst = 9; at = 0
    for y in y0 + np.array([.01, .04, .08, .14, .22, .30, .38, .46, .54]):
        a, b = ring(T, TF, y), ring(S, SF, y); c = a.mean(0) if len(a) else 0
        if len(b) < 3: continue
        pol = lambda p: (np.arctan2(*(p - c).T[::-1]), np.hypot(*(p - c).T)); (ta, ra), (tb, rb) = pol(a), pol(b); o = np.argsort(ta); g = np.interp(tb, ta[o], ra[o], period=2 * np.pi) - rb; i = int(np.argmin(g)); at = (y - y0, *(b[i] - c)) if g.min() < worst else at; worst = min(worst, g.min())
    print(f'hem {L} smallest gap {worst:+.3f} at (above hem, x, z)', np.round(at, 2), 'PASS' if worst > .004 else 'FAIL')
