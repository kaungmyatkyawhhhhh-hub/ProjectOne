"""What the M3 shares with the M4 (front, sills, rear bumper) comes from our own M4: cut along the real shut lines, its flat triangles made round (curved subdivision)."""
import numpy as np; from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
from shape import M4, C, BELT
def comps(P, tol=1e-4):
    _, i = np.unique(np.round(P.reshape(-1, 3)/tol).astype(np.int64), axis=0, return_inverse=True); f = i.reshape(-1, 3); r = np.r_[f[:, 0], f[:, 1]]; c = np.r_[f[:, 1], f[:, 2]]
    return connected_components(coo_matrix((np.ones(len(r)), (r, c)), (i.max()+1,)*2), False)[1][f[:, 0]]
def clip(P, N, f):
    """keep where f(points) <= 0; triangles across the line are cut"""
    v = f(P.reshape(-1, 3)).reshape(-1, 3); k = (v <= 0).all(1); op, on = [P[k]], [N[k]]
    for t, n, w in zip(*(a[~k & (v <= 0).any(1)] for a in (P, N, v))):
        q, m = [], []
        for i in range(3):
            j = (i+1) % 3
            if w[i] <= 0: q.append(t[i]); m.append(n[i])
            if (w[i] <= 0) != (w[j] <= 0): s = w[i]/(w[i]-w[j]); q.append(t[i]+s*(t[j]-t[i])); m.append(n[i]+s*(n[j]-n[i]))
        for i in range(1, len(q)-1): op.append(np.array([[q[0], q[i], q[i+1]]])); on.append(np.array([[m[0], m[i], m[i+1]]]))
    return np.concatenate(op), np.concatenate(on)
def unit(n): return n/np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
def rounder(P, N, rounds=2, turn=5., least=.02):
    """edges whose two ends look in different directions are split; the new point lies on the curve the shading promises (PN triangles). Same rule from both sides: no cracks."""
    P, N = P.astype(float), unit(N.astype(float))
    for _ in range(rounds):
        key = np.round(P.reshape(-1, 3)*1e4).astype(np.int64); _, vi = np.unique(key, axis=0, return_inverse=True); f = vi.reshape(-1, 3); nv = vi.max()+1
        # a corner shared by faces of different shading is a crease: no bulge there
        s = np.zeros((nv, 3)); np.add.at(s, vi, N.reshape(-1, 3)); s = unit(s); sharp = np.zeros(nv); np.maximum.at(sharp, vi, 1-(N.reshape(-1, 3)*s[vi]).sum(1)); sharp = sharp > 1-np.cos(np.radians(8)); sn = s
        i, j = [0, 1, 2], [1, 2, 0]; a, b = P[:, i], P[:, j]; na, nb = N[:, i], N[:, j]; L = np.linalg.norm(b-a, axis=2); va, vb = f[:, i], f[:, j]
        ga, gb = np.where(sharp[va][..., None], 0, sn[va]), np.where(sharp[vb][..., None], 0, sn[vb]); d = b-a; mid = (a+b)/2+(ga*((d*ga).sum(-1, keepdims=True))-gb*((d*gb).sum(-1, keepdims=True)))/8*1.0
        ang = np.degrees(np.arccos(np.clip((sn[va]*sn[vb]).sum(-1), -1, 1))); sp = (L > least)&(ang > turn)&~(sharp[va]&sharp[vb]); w = unit(na+nb); oP, oN = [], []
        c = sp.sum(1); oP.append(P[c == 0]); oN.append(N[c == 0])
        def out(k, idx):                                  # idx: triples in 0..5 (corners 0-2, middles 3-5)
            Q = np.concatenate([P[k], mid[k]], 1); M = np.concatenate([N[k], w[k]], 1); oP.append(Q[:, idx].reshape(-1, 3, 3)); oN.append(M[:, idx].reshape(-1, 3, 3))
        out(c == 3, [[0, 3, 5], [3, 1, 4], [5, 4, 2], [3, 4, 5]])
        for e in range(3): r = lambda t: [(x+e) % 3+(3 if x > 2 else 0) for x in t]; k = (c == 1)&sp[:, e]; out(k, [r([0, 3, 2]), r([3, 1, 2])]); k = (c == 2)&~sp[:, e]; out(k, [r([0, 1, 4]), r([0, 4, 5]), r([5, 4, 2])])
        P, N = np.concatenate(oP), np.concatenate(oN)
    return P, N
L = lambda t: (lambda q: np.interp(q, [a[0] for a in t], [a[1] for a in t]))
WING = L([(.20, -.760), (.265, -.752), (.35, -.772), (.5, -.796), (.65, -.803), (.75, -.796), (.8, -.782), (.85, -.752), (.9, -.704), (.93, -.655), (.97, -.615), (1.1, -.56)])     # its rear edge, by height
SILL = L([(-.80, .2635), (-.77, .2650), (-.40, .2830), (.45, .309), (1.04, .347)]); SEAM = L([(1.5, .605), (1.627, .637), (2.05, .745), (2.075, .760), (2.088, .782), (2.0885, .800), (2.098, .797), (2.118, .787), (2.144, .780), (2.18, .777), (2.6, .777)])
FY = L([(z, y+.0015) for x, y, z in C['frame'] if y < -.4])                       # the window frame's front line: the wing runs up to it, as far as the short joint with the A-pillar
def f_front(p):
    from flank import FRONT, GAP; i = np.argsort(FRONT[:, 1]); WING = lambda z: np.where(z > .2645, np.minimum(np.interp(z, FRONT[i, 1], FRONT[i, 0])-GAP, globals()['WING'](z)), globals()['WING'](z))
    y, z = p[:, 1], p[:, 2]; w = np.where(z > .8935, np.maximum(FY(z), WING(.8935)), WING(np.minimum(z, .8935))); a, b = np.array([-.6035, .9635]), np.array([-.640, 1.0005]); t = b-a; n = np.array([-t[1], t[0]])/np.hypot(*t)
    return np.maximum(np.maximum(y-w, np.where(z > .93, (y-a[0])*-n[0]+(z-a[1])*-n[1], -1)), y+.55)
def f_sill(p): return np.maximum(np.maximum(p[:, 2]-SILL(p[:, 1]), -(p[:, 1]-WING(np.minimum(p[:, 2], .27)))), p[:, 1]-1.2)
def f_rear(p): return np.maximum(p[:, 2]-SEAM(p[:, 1]), 1.5-p[:, 1])
def take(k): return M4[k+'/p'].astype(float), M4[k+'/n'].astype(float)
def headlamps(add):
    """the M4's lamp inside, each piece with its own job: dark housing, bright brow and bowls, the U-shaped light rings (they glow), the turn signal"""
    P, N = take('Body_Lamp_B'); l = comps(P)
    for i in range(l.max()+1):
        m = l == i; p, n = P[m], N[m]; q = p.reshape(-1, 3); a, b = q.min(0), q.max(0); side = 'L' if q[:, 0].mean() > 0 else 'R'; w = abs(b[0]-a[0])
        if b[1] > -1.3: continue
        if w > .3: out = 'Body_TrimGloss' if m.sum() < 200 else 'Body_LampBrow' if m.sum() < 760 else 'Body_LampHouse'
        elif m.sum() > 100: out = 'LampFx_TurnF'+side
        else: out = 'Body_LampHouse' if b[2]-a[2] > .085 else 'Body_LampBowl'
        add(out, p, n)
        if out == 'Body_LampHouse' and w > .3:
            c = p.mean(1); u = unit(n.mean(1)); x = abs(c[:, 0]); r = np.minimum(np.hypot(x-.572, c[:, 2]-.598), np.hypot(x-.705, c[:, 2]-.612)); k = (u[:, 1] < -.55)&(r > .046)&(r < .082)&(c[:, 2] < .645); add('LampFx_HeadCore'+side, p[k]+n[k]*.0036, n[k]); print('light rings', side, k.sum())
def others(add):
    """grille, lamps, vents, floor, wheel houses, mirrors of the M4; its cabin, engine, coupe roof, boot and diffuser stay behind"""
    BOX = lambda P: (P.reshape(len(P), -1, 3).min(1), P.reshape(len(P), -1, 3).max(1))
    def part(k, out, keep, r=0, whole=True):
        P, N = take(k)
        if whole: l = comps(P); a = np.full((l.max()+1, 3), 9.); b = -a; np.minimum.at(a, l, P.min(1)); np.maximum.at(b, l, P.max(1)); a, b = a[l], b[l]
        else: a, b = P.min(1), P.max(1)
        m = keep(a, b); P, N = P[m], N[m]; print(out, k, len(P)); len(P) and add(out, *(rounder(P, N, r, 8, .012) if r else (P, N)))
    front = lambda a, b: b[:, 1] < -.6
    headlamps(add); part('SeeThrough_Lens_Clear_B', 'SeeThrough_LensClear', front, 1); part('Body_Grille_B', 'Body_Grille', front); part('Body_Chrome_B', 'Body_Chrome', lambda a, b: b[:, 1] < 2.0, 1)
    part('Body_Trim_B', 'Body_TrimGloss', front); part('Body_Trim3_B', 'Body_Trim', lambda a, b: (b[:, 1] < -.6)&(b[:, 2] < .93)); part('Body_Lamp2_B', 'Body_LampRed', lambda a, b: (a[:, 1] > 2.2)&(b[:, 2] < .55)); part('SeeThrough_Lens_Red2_B', 'SeeThrough_LensRed', lambda a, b: a[:, 1] > 2.2)
    part('Body_Trim2_B', 'Body_Trim', lambda a, b: ((b[:, 1] < -.55)|((a[:, 1] > 1.5)&(b[:, 2] < .56)))&(b[:, 2] < .97), 0, False)
    part('Body_Base_B', 'Body_Under', lambda a, b: (b[:, 2] < .50)|((b[:, 1] < -.75)&(b[:, 2] < .92))|((a[:, 1] > 2.0)&(b[:, 2] < .6)), 0, False)
    part('Body_JambCover_B', 'Body_JambCover', lambda a, b: ((b[:, 2] < .60)&~((a[:, 1] > -.72)&(b[:, 1] < .98)&(np.maximum(abs(a[:, 0]), abs(b[:, 0])) > .80)))|(b[:, 1] < -.80)|((a[:, 1] > 1.02)&(b[:, 1] < 1.82)&(b[:, 2] < .76)), 0, False)
    for s, t in (('L', 'L|'), ('R', 'R|')):                      # the outside mirrors go with the front doors
        for k, o, r in (('Body_Paint', 'Body_Paint_Door', 2), ('Body_Trim', 'Body_TrimGloss', 1), ('Body_Trim2', 'Body_Trim', 1), ('Body_JambCover', 'Body_JambCover', 0), ('Body_Lamp2', 'LampFx_MirrorTurn'+s, 0), ('Body_Mirror', 'Body_Mirror', 1)):
            part(k+'_Door_'+s, t+o, lambda a, b: (np.maximum(abs(a[:, 0]), abs(b[:, 0])) > .84)&(a[:, 2] > .90)&(b[:, 1] < -.2), r)
def build():
    D = {}; add = lambda k, P, N: D.setdefault(k, []).append((P, N))
    P, N = take('Body_Paint_B'); l = comps(P); lo = np.array([P[l == i].reshape(-1, 3).min(0) for i in range(l.max()+1)]); hi = np.array([P[l == i].reshape(-1, 3).max(0) for i in range(l.max()+1)]); body = l == np.bincount(l).argmax()
    small = ~body&(hi[l][:, 1] < -.7)|(~body&(lo[l][:, 1] > 2.2)&(hi[l][:, 2] < .65)&~((lo[l][:, 0] > -.47)&(hi[l][:, 0] < -.38)))
    for n, f in (('Body_Paint_Front', f_front), ('Body_Paint_BumperR', f_rear)): add(n, *rounder(*clip(P[body], N[body], f), 2, 4.5))
    from bonnet import smooth; m = small&(hi[l][:, 1] < 0); add('Body_Paint_Front', *smooth(*rounder(P[m], N[m], 2, 4.5))); m = small&(hi[l][:, 1] > 0); add('Body_Paint_BumperR', P[m], N[m])
    others(add)
    for k in ('Body_JambCover', 'Body_Under', 'Body_Trim'):     # slivers of the M4's inner wing that would show through the skin next to the bonnet line
        for v in range(len(D[k])): P, N = D[k][v]; q = P.copy(); q[..., 0] = abs(q[..., 0]); q = q.mean(1)[:, None]; m = ~((q[..., 0] > .735)&(q[..., 0] < .82)&(q[..., 1] > -.93)&(q[..., 1] < -.70)&(q[..., 2] > .85)).all(1); D[k][v] = (P[m], N[m])
    for v in range(len(D['Body_JambCover'])):                  # the M4's seat shells go: the inside is another job
        P, N = D['Body_JambCover'][v]; l = comps(P); lo, hi = (np.array([f(P[l == i].reshape(-1, 3)) for i in range(l.max()+1)]) for f in (lambda q: q.min(0), lambda q: q.max(0))); seat = (lo[:, 2] > .36)&(hi[:, 2] < .62)&(lo[:, 1] > -.4)&(hi[:, 1] < .35)|((lo[:, 2] > .22)&(hi[:, 2] < .6)&(lo[:, 1] > .45)&(hi[:, 1] < 1.12)); D['Body_JambCover'][v] = (P[~seat[l]], N[~seat[l]]); print('seats off', int(seat[l].sum()))
    for k in ('L|Body_Mirror', 'R|Body_Mirror'):
        for v in range(len(D[k])): D[k][v] = (D[k][v][0]+[0, .0028, 0], D[k][v][1])
    for k, d in (('Body_LampRed', .0008), ('SeeThrough_LensRed', .0027)): D[k] = [(P+[0, d*1., 0], N) for P, N in D[k]]        # reflectors: 3.7 mm between paint, red plate and lens
    from flank import F
    for P, N in D['Body_Paint_Front']:                          # the wing's foot meets the A-pillar's own sheet at the short joint
        q = P.reshape(-1, 3); s = np.sign(q[:, 0]); y, z = q[:, 1], q[:, 2]; a, b = np.array([-.6035, .9635]), np.array([-.640, 1.0005]); t = np.clip(((y-a[0])*(b-a)[0]+(z-a[1])*(b-a)[1])/((b-a)@(b-a)), 0, 1); d = np.hypot(y-a[0]-t*(b-a)[0], z-a[1]-t*(b-a)[1]); w = np.clip(1-d/.09, 0, 1)**1.5*((abs(q[:, 0]) > .69)&(z > .93)); q[:, 0] += s*w*np.clip(F(y, z)-abs(q[:, 0]), -.02, .02)
    for k in ('Body_JambCover', 'Body_Under'):          # the crumpled wheel houses go: extra.py makes round ones
        for v in range(len(D[k])): P, N = D[k][v]; c = P.mean(1); r = np.minimum(np.hypot(c[:, 1]+1.406, c[:, 2]-.335), np.hypot(c[:, 1]-1.4095, c[:, 2]-.335)); m = ~((r < .43)&(abs(c[:, 0]) > .50)); D[k][v] = (P[m], N[m])
    return {k: (np.concatenate([a for a, _ in v]), np.concatenate([b for _, b in v])) for k, v in D.items()}
if __name__ == '__main__':
    from shape import OUT; D = build(); print({k: len(v[0]) for k, v in D.items()}); np.savez(OUT+'keep.npz', **{k+s: v[i].astype(np.float32) for k, v in D.items() for i, s in enumerate(('/p', '/n'))})
