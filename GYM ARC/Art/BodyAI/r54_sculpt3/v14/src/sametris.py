# sametris.py <folder> <letters> [reference letter y] : does every part have stage 25's exact triangle list, corner by corner? One uv layout and one set of maps only fit then. Exit code 1 = no.
# How: the built file numbers its points by place, so the raw F arrays of two stages can't be compared. Here every corner gets the number of its POINT, counted in the order the corners come; two equal lists of these numbers = same triangles, same order, same first corner, same neighbours. If only two points of a stage happen to lie on one place the numbers shift; then both ways round no point may tear.
# Also: every edge shared by exactly two triangles (closed), left = right mirrored with reversed corner order.
import sys, numpy as np
P9 = ('UpperTorso', *(s + k for s in ('Right', 'Left') for k in ('UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'))); ALL = P9 + ('LowerTorso',)
def label(V, F): return np.unique(np.round(V, 5), axis=0, return_inverse=True)[1].ravel()[F]
def canon(V, F): _, i, inv = np.unique(label(V, F).ravel(), return_index=True, return_inverse=True); return np.argsort(np.argsort(i))[inv.ravel()].reshape(-1, 3)
def tear(V, F, W):      # largest distance between corners that the reference holds together, as a share of the part's size
    if len(F) != len(W): return np.inf
    q = V[F].reshape(-1, 3); w = W.ravel(); n = w.max() + 1; hi, lo = np.full((n, 3), -9e9), np.full((n, 3), 9e9); np.maximum.at(hi, w, q); np.minimum.at(lo, w, q); return float((hi - lo).max() / np.ptp(V, axis=0).max())
def openedges(F): d = (F[:, 0] == F[:, 1]) | (F[:, 1] == F[:, 2]) | (F[:, 0] == F[:, 2]); F = F[~d]; c = np.unique(np.sort(np.r_[F[:, :2], F[:, 1:], F[:, [2, 0]]], 1), axis=0, return_counts=True)[1]; return int((c != 2).sum()), int(d.sum())
if __name__ == '__main__':
    D, LS, R = sys.argv[1], sys.argv[2].split(','), sys.argv[3] if len(sys.argv) > 3 else 'y'; A = np.load(f'{D}/body_{R}.npz'); REF = {p: canon(A[p + '_V'], A[p + '_F']) for p in ALL}; bad, op, mir, same = {}, [], 0, {p: 0 for p in ALL}; dead = 0; near = []
    for l in LS:
        B = np.load(f'{D}/body_{l}.npz')
        for p in ALL:
            V, F = B[p + '_V'], B[p + '_F']; c = canon(V, F); o, z = openedges(c); eq = np.array_equal(c, REF[p]); same[p] += eq; dead += z; op += [f'{l} {p}: {o}'] if o else []
            if not eq and max(tear(V, F, REF[p]), tear(A[p + '_V'], A[p + '_F'], c)) < 1e-3: near.append(f'{l} {p}')
            elif not eq: bad.setdefault(p, []).append(f'{l}({len(F)} triangles, ' + (f'{(c != REF[p]).any(1).sum()} differ' if len(c) == len(REF[p]) else 'other count') + f', corners torn {tear(V, F, REF[p]):.2f} of the part)')
        for k in ('UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'): r, q = B[f'Right{k}_V'][B[f'Right{k}_F']], B[f'Left{k}_V'][B[f'Left{k}_F']]; mir = max(mir, float(np.abs(r[:, ::-1] * [-1, 1, 1] - q).max()))
    print(f'{D}: {len(LS)} stages against {R}', {p: len(REF[p]) for p in ALL if 'Left' not in p})
    for p in ALL: print(f'  {p:14s}', f'SAME list in {same[p]} of {len(LS)}', '' if p not in bad else 'DIFFERENT: ' + ' '.join(bad[p][:6]) + (' ..' if len(bad[p]) > 6 else ''))
    print('same list, but two points fall on one place:', ' | '.join(near) if near else 'none'); print('open edges:', 'none, every part of every stage is closed' if not op else ' | '.join(op[:8]), f'({dead} triangles without any area; finish54.py and packbare.py drop them)' if dead else ''); print('left against right (mirrored, corner order reversed): largest gap %.6f' % mir); print('SAMETRIS', 'FAIL' if bad or op else 'PASS'); sys.exit(1 if bad or op else 0)
