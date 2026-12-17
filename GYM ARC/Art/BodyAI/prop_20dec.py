# 20 Dec (b) - owner: "proportions are messed up, compare it to robloxian 2.0 ... forearm look like it have no muscle ...
# short legged guy". Retargets every mesh tier (GS6/9/13/17/20/24) to the stock Robloxian 2.0 R15 proportions, measured in
# Studio from its bundle parts (fractions of the neck height above the sole):
#   ankle .055, knee .292, crotch (LowerTorso bottom) .508, wrist = crotch + .062, upper arm : forearm = .181 : .189.
# Never shortens the legs (crotch' = max(now, .508)); knee and ankle follow the Robloxian thigh:shin split of that leg.
# Torso: linear in y between the crotch and the neck (UpperTorso / LowerTorso only change Size.Y + position, so the
# 19 Dec waist taper, hip flare and level tank hem meshes stay as they are). Limb meshes are bent by a monotone cubic y-map.
# Also: forearm muscle flaps (brachioradialis, flexor and extensor masses, grooves, flat tendon wrist), a fuller gastroc,
# feet 10% narrower. Input = the live state after limbs.py (new/), output new2/ (same layout) for preview + swap.
import json, os, sys, numpy as np, trimesh
from scipy.interpolate import PchipInterpolator
from limbs import smooth_pos, bins, ss, ld
HERE = os.path.dirname(os.path.abspath(__file__))
R = json.load(open(f'{HERE}/rig.json'))
ST = {'6': '0.4', '9': '0.6', '13': '0.8', '17': '1.0', '20': '1.2', '24': '1.4'}
RB = dict(ankle=.055, knee=.292, crotch=.508, wrist_over_crotch=.062, ua=.181, fa=.189)
# live torso / head / root data (Studio dump after the v4428 swap)
TOR = json.load(open(f'{HERE}/torso_live.json'))
# width ladder (limb width : UpperTorso width): GS20 torso was narrower than GS17 (2.21 vs 2.41) -> widen it;
# GS24 limbs had outgrown the torso (thigh .71, forearm .68 of the torso width; a tube with no taper) -> slim them.
TW = {'20': 1.12}
LW = {'24': {'UpperLeg': .86, 'LowerLeg': .95, 'UpperArm': .93, 'LowerArm': .8, 'Foot': .95}, '20': {'LowerArm': .9}}
def slim(W, f, nw):   # scale x/z about the per-height centre line of the tpl part (first nw verts)
    if f == 1: return W
    Bn = bins(W[:nw], 24); cx = np.interp(W[:, 1], Bn[:, 0], Bn[:, 1]); cz = np.interp(W[:, 1], Bn[:, 0], Bn[:, 2])
    W = W.copy(); W[:, 0] = cx + (W[:, 0] - cx) * f; W[:, 2] = cz + (W[:, 2] - cz) * f; return W
LIMBS = [s + p for s in ('Right', 'Left') for p in ('UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg', 'Foot')]

def tier(g, write=True):
    s = ST[g]; NR = json.load(open(f'{HERE}/new/rig_{g}.json')); T = TOR[g]
    P = lambda n: np.array(NR['parts'][n]['pos']) if n in NR['parts'] else np.array(T[n][0])
    S = lambda n: np.array(NR['parts'][n]['size']) if 'size' in NR['parts'].get(n, {}) else np.array(R[g][n][1])
    MZ = lambda n: np.array(NR['parts'][n]['msz']) if 'msz' in NR['parts'].get(n, {}) else np.array(R[g][n][2])
    M = NR['motors']
    def jw(name, part, i): return P(part) + np.array(M[name][i])
    UT, LT = np.array(T['UpperTorso'][0]), np.array(T['LowerTorso'][0]); UTs, LTs = np.array(T['UpperTorso'][1]), np.array(T['LowerTorso'][1])
    neck = UT[1] + T['Neck'][0][1]
    y0 = np.mean([P(f + 'Foot')[1] - S(f + 'Foot')[1] / 2 for f in ('Right', 'Left')])
    N = neck - y0
    crotch = LT[1] - LTs[1] / 2
    knee = np.mean([jw(f + 'Knee', f + 'UpperLeg', 0)[1] for f in ('Right', 'Left')])
    ankle = np.mean([jw(f + 'Ankle', f + 'LowerLeg', 0)[1] for f in ('Right', 'Left')])
    C2 = y0 + max(crotch - y0, RB['crotch'] * N); L2 = C2 - y0
    K2 = y0 + L2 * RB['knee'] / RB['crotch']; A2 = y0 + L2 * RB['ankle'] / RB['crotch']
    a = (neck - C2) / (neck - crotch)                       # torso y scale
    lin = lambda y: C2 + (y - crotch) * a                   # torso map (crotch -> neck)
    legmap = PchipInterpolator([y0 - 1, y0, ankle, knee, crotch, neck, neck + 1], [y0 - 1, y0, A2, K2, C2, neck, neck + 1])
    rep = dict(N=round(N, 3), before=dict(ankle=round((ankle - y0) / N, 3), knee=round((knee - y0) / N, 3), crotch=round((crotch - y0) / N, 3)),
               after=dict(ankle=round((A2 - y0) / N, 3), knee=round((K2 - y0) / N, 3), crotch=round((C2 - y0) / N, 3)), torso_scale=round(a, 3))
    tw = TW.get(g, 1.0)
    hx = {f: (LT[0] + M[f + 'Hip'][0][0]) * (tw - 1) for f in ('Right', 'Left')}
    sx = {f: (UT[0] + M[f + 'Shoulder'][0][0]) * (tw - 1) for f in ('Right', 'Left')}
    out = {'parts': {}, 'motors': {}, 'torso_scale': a}
    newW = {}
    # ---- legs
    for side in ('Right', 'Left'):
        for part in ('UpperLeg', 'LowerLeg', 'Foot'):
            n = side + part; tp = ld(f'{HERE}/new/s{s}/{n}_tpl.obj'); lo = ld(f'{HERE}/new/s{s}/{n}_lo.obj')
            k = S(n) / MZ(n); Wt = tp.vertices * k + P(n); Wl = lo.vertices * k + P(n)
            W = np.vstack([Wt, Wl]); W[:, 1] = legmap(W[:, 1]); W = slim(W, LW.get(g, {}).get(part, 1), len(Wt)); W[:, 0] += hx[side]
            if part == 'LowerLeg':   # fuller gastrocnemius (back, upper third), a touch more on the inner head
                Kw, Aw = K2, A2; Bn = bins(W[:len(Wt)], 24); cx = np.interp(W[:, 1], Bn[:, 0], Bn[:, 1]); cz = np.interp(W[:, 1], Bn[:, 0], Bn[:, 2])
                t = (Kw - W[:, 1]) / (Kw - Aw); dz = W[:, 2] - cz; dx = W[:, 0] - cx
                lat = 1 if side == 'Right' else -1
                back = ss(dz / max(np.ptp(W[:, 2]) * .25, 1e-3)); inner = 1 + .25 * ss(-dx * lat / max(np.ptp(W[:, 0]) * .3, 1e-3))
                gq = .11 * np.exp(-((t - .3) / .16) ** 2) * back * inner
                W[:, 2] = cz + dz * (1 + gq); W[:, 0] = cx + dx * (1 + .45 * gq)
            if part == 'Foot':
                cx = (W[:len(Wt), 0].min() + W[:len(Wt), 0].max()) / 2; W[:, 0] = cx + (W[:, 0] - cx) * .9
            newW[n] = (tp, lo, W[:len(Wt)], W[len(Wt):], k)
    # ---- arms
    for side in ('Right', 'Left'):
        UA, LA, HD = side + 'UpperArm', side + 'LowerArm', side + 'Hand'; lat = 1 if side == 'Right' else -1
        Sw = UT + np.array(M[side + 'Shoulder'][0]); E = jw(side + 'Elbow', UA, 0); Wr = jw(side + 'Wrist', LA, 0)
        S2 = lin(Sw[1]); W2 = S2 - (RB['ua'] + RB['fa']) / .94 * (S2 - y0); E2 = W2 + (S2 - W2) * RB['fa'] / (RB['ua'] + RB['fa'])
        armmap = PchipInterpolator([Wr[1] - 3, Wr[1], E[1], Sw[1], Sw[1] + 3], [W2 - 3, W2, E2, S2, S2 + 3 * a])
        rep[side + 'Arm'] = dict(before=[round((Sw[1] - E[1]) / N, 3), round((E[1] - Wr[1]) / N, 3)], after=[round((S2 - E2) / N, 3), round((E2 - W2) / N, 3)])
        for n in (UA, LA):
            tp = ld(f'{HERE}/new/s{s}/{n}_tpl.obj'); lo = ld(f'{HERE}/new/s{s}/{n}_lo.obj')
            k = S(n) / MZ(n); Wt = tp.vertices * k + P(n); Wl = lo.vertices * k + P(n)
            W = np.vstack([Wt, Wl]); W[:, 1] = armmap(W[:, 1]); W = slim(W, LW.get(g, {}).get(n[len(side):], 1), len(Wt)); W[:, 0] += sx[side]
            if n == LA:   # forearm muscle: brachioradialis ridge, flexor + extensor masses, grooves, flat tendon wrist
                Bn = bins(W[:len(Wt)], 28)
                mid = (Bn[:, 0] < E2 - .1 * (E2 - W2)) & (Bn[:, 0] > W2 + .1 * (E2 - W2))
                kx = np.polyfit(Bn[mid, 0], Bn[mid, 1], 1); kz = np.polyfit(Bn[mid, 0], Bn[mid, 2], 1)
                cx, cz = np.polyval(kx, W[:, 1]), np.polyval(kz, W[:, 1])
                dx, dz = W[:, 0] - cx, W[:, 2] - cz
                th = np.arctan2(dx * lat, -dz); t = (E2 - W[:, 1]) / (E2 - W2)
                G = lambda c, w: np.exp(-((np.angle(np.exp(1j * (th - c)))) / w) ** 2)
                belly = lambda c, w: np.exp(-((t - c) / w) ** 2)
                f = (.12 * belly(.3, .3)                         # whole upper forearm fuller than the wrist half
                     + .24 * G(1.0, .4) * belly(.24, .2)         # brachioradialis: lateral-front ridge, high on the forearm
                     + .18 * G(-.75, .55) * belly(.3, .24)       # flexor mass: front-inner
                     + .14 * G(2.25, .5) * belly(.32, .24)       # extensor mass: back-outer
                     - .09 * G(.15, .16) * belly(.35, .3)        # groove brachioradialis | flexors
                     - .07 * G(1.65, .16) * belly(.35, .3)       # groove brachioradialis | extensors
                     - .05 * G(-2.4, .3) * belly(.4, .3))        # ulna line (back-inner)
                f = f * (1 - ss((t - .62) / .3)) - .06 * ss((t - .65) / .3)   # muscle ends ~60%, flat tendons to the wrist
                W[:, 0] = cx + dx * (1 + f); W[:, 2] = cz + dz * (1 + f)
            newW[n] = (tp, lo, W[:len(Wt)], W[len(Wt):], k)
        out['parts'][HD] = dict(pos=(P(HD) + [sx[side], W2 - Wr[1], 0]).round(4).tolist())
        out[side + 'W'] = (Sw, E, Wr, S2, E2, W2)
    # ---- write limbs
    for n, (tp, lo, Wt, Wl, k) in newW.items():
        mn, mx = Wt.min(0), Wt.max(0); Pn = (mn + mx) / 2; Sn = mx - mn; Mn = Sn / k
        out['parts'][n] = dict(pos=Pn.round(4).tolist(), size=Sn.round(4).tolist(), msz=Mn.round(4).tolist())
        if write:
            os.makedirs(f'{HERE}/new2/s{s}', exist_ok=True)
            for m, Wv, kind in ((tp, Wt, 'tpl'), (lo, Wl, 'lo')):
                trimesh.Trimesh((Wv - Pn) / k, m.faces, visual=m.visual, process=False).export(f'{HERE}/new2/s{s}/{n}_{kind}.obj')
    # ---- torso: y scale + position
    UT2 = UT.copy(); UT2[1] = lin(UT[1]); LT2 = LT.copy(); LT2[1] = lin(LT[1])
    out['parts']['UpperTorso'] = dict(pos=UT2.round(4).tolist(), size=(UTs * [tw, a, 1]).round(4).tolist(), msz=R[g]['UpperTorso'][2])
    out['parts']['LowerTorso'] = dict(pos=LT2.round(4).tolist(), size=(LTs * [tw, a, 1]).round(4).tolist(), msz=R[g]['LowerTorso'][2])
    pos = lambda n: np.array(out['parts'][n]['pos']) if n in out['parts'] else np.array(T[n][0])
    # ---- motors (world joint point -> mapped -> c0 / c1)
    def put(name, p0, p1, Pw):
        out['motors'][name] = [(Pw - pos(p0)).round(4).tolist(), (Pw - pos(p1)).round(4).tolist()]
    for side in ('Right', 'Left'):
        UL, LL, FT, UA, LA, HD = (side + x for x in ('UpperLeg', 'LowerLeg', 'Foot', 'UpperArm', 'LowerArm', 'Hand'))
        Hp = LT + np.array(M[side + 'Hip'][0]); Hp[1] = legmap(Hp[1]); Hp[0] += hx[side]; put(side + 'Hip', 'LowerTorso', UL, Hp)
        Kp = jw(side + 'Knee', UL, 0); Kp[1] = K2; Kp[0] += hx[side]; put(side + 'Knee', UL, LL, Kp)
        Ap = jw(side + 'Ankle', LL, 0); Ap[1] = A2; Ap[0] += hx[side]; put(side + 'Ankle', LL, FT, Ap)
        Sw, E, Wr, S2, E2, W2 = out.pop(side + 'W')
        Sp = Sw.copy(); Sp[1] = S2; Sp[0] += sx[side]; put(side + 'Shoulder', 'UpperTorso', UA, Sp)
        Ep = E.copy(); Ep[1] = E2; Ep[0] += sx[side]; put(side + 'Elbow', UA, LA, Ep)
        Wp = Wr.copy(); Wp[1] = W2; Wp[0] += sx[side]; put(side + 'Wrist', LA, HD, Wp)
    Wa = LT + np.array(T['Waist'][0]); Wa[1] = lin(Wa[1]); put('Waist', 'LowerTorso', 'UpperTorso', Wa)
    Nk = UT + np.array(T['Neck'][0]); out['motors']['Neck'] = [(Nk - UT2).round(4).tolist(), T['Neck'][1]]
    Hr = np.array(T['HumanoidRootPart'][0]); out['motors']['Root'] = [[0, 0, 0], (Hr - LT2).round(4).tolist()]
    out['report'] = rep
    if write: json.dump(out, open(f'{HERE}/new2/rig_{g}.json', 'w'), indent=0)
    return out

if __name__ == '__main__':
    for g in (sys.argv[1:] or ST):
        o = tier(g); print(g, json.dumps(o['report']))
