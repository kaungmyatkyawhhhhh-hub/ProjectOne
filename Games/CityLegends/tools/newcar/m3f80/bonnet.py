"""The bonnet's shading: the M4's bonnet has few, long triangles, so its reflections came out as shards. Here it gets smaller triangles and the light of one smooth sheet laid through it. The skin is laid onto that sheet (mostly under a millimetre, a few at the crease)."""
import numpy as np
from field import Field
from keep import rounder, unit
def split_long(P, N, sel, longest=.085, rounds=4):
    """edges longer than `longest` between two bonnet corners are halved (same rule from both sides: no cracks)"""
    for _ in range(rounds):
        i, j = [0, 1, 2], [1, 2, 0]; a, b, na, nb = P[:, i], P[:, j], N[:, i], N[:, j]; ok = sel(a)&sel(b); L = np.linalg.norm(b-a, axis=2); sp = (L > longest)&ok
        if not sp.any(): break
        d = b-a; flat = (na*nb).sum(-1, keepdims=True) > .9; mid = (a+b)/2+np.where(flat, (na*(d*na).sum(-1, keepdims=True)-nb*(d*nb).sum(-1, keepdims=True))/8, 0); w = unit(na+nb); c = sp.sum(1); oP, oN = [P[c == 0]], [N[c == 0]]
        def out(k, idx): Q = np.concatenate([P[k], mid[k]], 1); M = np.concatenate([N[k], w[k]], 1); oP.append(Q[:, idx].reshape(-1, 3, 3)); oN.append(M[:, idx].reshape(-1, 3, 3))
        out(c == 3, [[0, 3, 5], [3, 1, 4], [5, 4, 2], [3, 4, 5]])
        for e in range(3): r = lambda t: [(x+e) % 3+(3 if x > 2 else 0) for x in t]; k = (c == 1)&sp[:, e]; out(k, [r([0, 3, 2]), r([3, 1, 2])]); k = (c == 2)&~sp[:, e]; out(k, [r([0, 1, 4]), r([0, 4, 5]), r([5, 4, 2])])
        P, N = np.concatenate(oP), np.concatenate(oN)
    return P, N
def zone(p): x, y = abs(p[..., 0]), p[..., 1]; return (x < np.interp(y, [-2.0, -1.9, -.95, -.8], [.60, .69, .735, .74]))&(y > -2.084)&(y < -.80)&(p[..., 2] > .55)
def smooth(P, N, knots=.035, stiff=2e-4):
    P, N = split_long(P, N, zone); m = (N[..., 2] > .72).all(1)&zone(P).all(1); p = P[m]; n = N[m]; B = np.array([[1, 0, 0], [0, 1, 0], [0, 0, 1], [.5, .5, 0], [0, .5, .5], [.5, 0, .5], [1/3, 1/3, 1/3]])
    q = np.einsum('kb,tbc->tkc', B, p).reshape(-1, 3); s = unit(np.einsum('kb,tbc->tkc', B, n)).reshape(-1, 3); A = np.linalg.norm(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]), axis=1); w = np.repeat(np.clip(np.sqrt(A/2e-3), .25, 1.5), len(B))
    coarse = Field(-.76, .76, .19, -2.10, -.78, .19).fit(np.c_[q, w*np.where(s[:, 2] > .8, 1, .3)], 1e-4, tol=.01, it=8); ok = abs(coarse(q[:, 0], q[:, 1])-q[:, 2]) < .03; q, s, w = q[ok], s[ok], w[ok]      # hidden sheets under the bonnet do not count
    F = Field(-.76, .76, knots, -2.10, -.78, knots); F.fit(np.c_[q, w], stiff, [(a, b, 0, -c[0]/c[2], .012*v) for (a, b, _), c, v in zip(q, s, w)]+[(a, b, 1, -c[1]/c[2], .012*v) for (a, b, _), c, v in zip(q, s, w)], tol=.002)
    t = P.reshape(-1, 3); o = N.reshape(-1, 3).copy(); k = zone(t)&(o[:, 2] > .72); k[k] &= abs(F(t[k, 0], t[k, 1])-t[k, 2]) < .015; x, y = t[k, 0], t[k, 1]; g = unit(np.stack([-F(x, y, 1, 0), -F(x, y, 0, 1), np.ones_like(x)], -1)); ang = np.degrees(np.arccos(np.clip((g*o[k]).sum(-1), -1, 1)))
    edge = np.clip((np.interp(y, [-2.0, -1.9, -.95, -.8], [.60, .69, .735, .74])-abs(x))/.05, 0, 1)*np.clip((y+2.084)/.02, 0, 1); a = (np.clip((60-ang)/10, 0, 1)*edge)[:, None]; o[k] = unit(o[k]*(1-a)+g*a)
    z = zone(t); x, y = t[z, 0], t[z, 1]; dz = F(x, y)-t[z, 2]; back = np.clip((-.95+.15*(x/.68)**2-y-.005)/.02, 0, 1); rim = np.clip((np.interp(y, [-2.0, -1.9, -.95, -.8], [.60, .69, .735, .74])-abs(x))/.05, 0, 1)*np.clip((y+2.084)/.02, 0, 1)*back
    mv = dz*rim*np.clip((.014-abs(dz))/.004, 0, 1); t = t.copy(); t[z, 2] += mv; P = t.reshape(-1, 3, 3); print('laid onto the sheet, mm', np.percentile(abs(mv)*1000, (50, 95, 100)).round(2))        # the M4's crease was a narrow sawtooth step; it is a soft fold now
    print('bonnet: triangles', len(P), 'sheet off by mm', np.percentile(abs(F.res), (50, 95)).round(5)*1000, 'light turned by deg', np.percentile(ang, (50, 90, 99)).round(1)); return P, o.reshape(-1, 3, 3)
