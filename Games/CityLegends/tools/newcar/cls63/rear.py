"""The 63's rear: bumper with its ledge, diffuser with four fins, four square pipes, the small boot lip, side skirts (photos: rear, rear34_white, side)."""
import numpy as np
from .lib import *
from .wrap import *
C = 1.3
EA, EZ = [0, 4, 14, 25, 35, 45, 52, 58, 62], [.405, .405, .4025, .396, .374, .330, .299, .267, .25]                 # height of the paint's lower edge by angle
OS, OO = [-.05, 0, .012, .030, .050, .075, .11], [.0, .011, .016, .013, .001, -.006, 0]             # the ledge above that edge

def build(G, split, add, STEP):
    q = G["Body_Paint"]; k = q[0][:, :, 1].min(1) > 1.70; k &= ~((q[0][:, :, 1].max(1) < 1.86) & (abs(q[0][:, :, 0]).max(1) < .80)); P, N = q[0][k], q[1][k]; ZC = .478
    a, cuts = clip([b[k] for b in q], lambda p: p[:, 2] - ZC); G["Body_Paint"] = join([b[~k] for b in q], a); base = Skin(C, True, None); p, t, r = cut_curve(cuts, base, 63, P); print("rear cut", len(p), np.degrees(t[[0, -1]]).round(1), "largest gap", np.degrees(np.diff(t)).max().round(2))
    if t[0] > 1e-3: p, t, r = np.concatenate([[[0, C + r[0], ZC]], p]), np.r_[0, t], np.r_[r[0], r]
    g = np.radians(np.arange(0, 61.01, .5)); d = np.stack([np.sin(g), np.cos(g), 0 * g], 1); O = np.array([0, C, 0]) + 3 * d; a, b = (cast(P, O + [0, 0, ZC + h], -d) for h in (.002, .016)); sl = np.clip(np.nan_to_num((a - b) / .014), -.05, .16); sl = np.convolve(np.pad(sl, 6, "edge"), np.ones(13) / 13, "valid")
    g2 = np.radians(np.arange(0, 63.01, .25)); rs = np.interp(g2, t, r); w = np.exp(-.5 * (np.arange(-20, 21) * .25 / 1.6) ** 2); rs = np.convolve(np.concatenate([rs[20:0:-1], rs, 2 * rs[-1] - rs[-2:-22:-1]]), w / w.sum(), "valid")
    ez, off = curve(np.radians(EA), np.array(EZ)), curve(OS, np.array(OO))
    def rad(th, z):
        th, z = np.broadcast_arrays(np.abs(th), np.asarray(z, float)); dz = z - ZC; q = ss(-dz, 0, .03); return np.interp(th, t, r) * (1 - q) + np.interp(th, g2, rs) * q + np.interp(th, g, sl) * np.maximum(dz, -.22) + off(z - ez(th)) * ss(-dz, 0, .02)
    sk = Skin(C, True, rad); STEP["RK"] = sk; top = np.stack([t * K, p[:, 2]], 1); D = np.pi / 180 * K
    arch = np.array([[61.6, .465], [60.75, .44], [59.75, .40], [59.25, .36], [59, .32], [58.4, .29], [58, .267]]) * [D, 1]; arch[:, 0] += (top[-1, 0] - .0040 - arch[0, 0]) * np.linspace(1, 0, len(arch)); arch = dense(arch, .012, False)
    ub = np.arange(arch[-1, 0], 0, -.012); bottom = np.append(ub, 0); bottom = np.stack([bottom, ez(bottom / K)], 1); arch[-1] = bottom[0]
    outer = np.concatenate([top, arch, bottom[1:], np.stack([np.zeros(8), np.linspace(float(ez(0.)), ZC, 10)[1:-1]], 1)])
    def nfix(v, P3, N3):
        dz = ZC - v[:, 1]; i = np.flatnonzero(dz < .02); x = P3[i]; dd = x - [0, C, 0]; dd[:, 2] = 0; dd = unit(dd); _, m = cast(P, x + dd * .3 + [0, 0, .0015], -dd, N); w = (1 - ss(dz[i], 0, .02))[:, None] * ss((m * N3[i]).sum(1, keepdims=True), .95, .985); N3 = N3.copy(); N3[i] = unit(N3[i] * (1 - w) + m * w); return N3
    skin = panel(sk, outer, [], (.014, .009), nfix)
    add("Body_Paint", both(join(skin, edge(sk, bottom, False, .006, .030, flip=-1), edge(sk, np.concatenate([top[-1:], arch]), False, .004, .022, flip=-1, back=[-1, 0, 0]))))
    # diffuser
    th = np.radians(np.linspace(0, 57, 58)); h = np.interp(np.degrees(th), [0, 30, 45, 57], [1, 1, .55, .12]); V = []
    for dr, dz in ((-.016, .010), (-.016, -.004), (-.018, -.022), (-.026, -.045), (-.044, -.078), (-.062, -.098), (-.10, -.114), (-.30, -.120)):
        z = ez(th) + dz * (h if dz < 0 else 1); rr = rad(th, ez(th)) + dr; V.append(np.stack([rr * np.sin(th), C + rr * np.cos(th), z], 1))
    V = np.array(V); add("Body_Trim", both(loft(V, 60, ref=[.3, 1.6, .5])))
    zz = lambda x: ez(np.arctan2(x, 1.2)); yy = lambda x, z: sk.at(sk.u_of_x(x, z), np.float64(z))[1]
    for x in (.115, .335):
        ze, ys = float(zz(x)), float(yy(x, float(zz(x)))); s = np.array([[ys - .030, ze - .022], [ys - .008, ze - .050], [ys - .014, ze - .088], [ys - .050, ze - .116], [ys - .16, ze - .124], [ys - .16, ze - .09]]); f = [np.stack([0 * s[:, 0] + x + e * w, s[:, 0] - c, s[:, 1]], 1) for e, w, c in ((-1, .009, .012), (-1, .004, 0), (1, .004, 0), (1, .009, .012))]
        add("Body_Trim", both(loft(np.array(f), 50, ref=[x, ys - .12, ze - .03])))
    # rear fog lamp in the diffuser (Europe)
    u = np.linspace(-.13, .13, 15); y0, z0 = float(yy(0., .40)) - .030, .347
    for nm, ins, dy in (("SeeThrough_Lens_Red", 0, .006), ("Body_Lamp_Red", .004, .000)):
        W = [np.stack([u * (1 - ins * 4) * k, y0 + dy + e - .10 * u * u, 0 * u + z0 + s * (.011 - ins)], 1) for s, k, e in ((1, .94, -.012), (1, .95, 0), (-1, 1, 0), (-1, .99, -.012))]; add(nm, loft(np.array(W), 40, ref=[0, y0 - .2, z0]))
    # pipes: two each side, leaning like the real ones
    for x, z, yaw, w in ((.546, .3435, 7, .128), (.678, .3470, 16, .123)):
        ys = float(yy(x, .40)) + .006; a = np.radians(yaw); X, Y = np.array([np.cos(a), -np.sin(a), 0]), np.array([np.sin(a), np.cos(a), 0]); O = np.array([x, ys, z])
        ring = lambda e, dep: (lambda p: O + p[:, :1] * X + np.array([0, 0, 1.]) * p[:, 1:] + Y * -dep)(rrect(w - 2 * e, .078 - 2 * e, max(.020 - e, .004), 6, .30))
        add("Body_Chrome", both(loft(np.array([ring(0, .16), ring(0, .012), ring(.0006, .004), ring(.0022, .0008), ring(.0042, 0), ring(.0085, .0010), ring(.0102, .004), ring(.0106, .030)]), 50, closed_v=True, ref=O + Y * -.02)))
        inn = np.array([ring(.0106, .030), ring(.0108, .10)]); add("Body_Dark", both(loft(inn, 50, closed_v=True, ref=None, flip=True)), both(piece(np.stack([np.repeat(inn[1].mean(0)[None], len(inn[1]), 0), inn[1], np.roll(inn[1], -1, 0)], 1))))
    # boot lip: found on the boot's own rear edge
    B = q[0][(q[0][:, :, 1].min(1) > 1.85) & (q[0][:, :, 2].min(1) > .86)]; X = np.linspace(0, .60, 21); Ye, Ze = [], []
    for x in X:
        y = np.arange(2.25, 2.53, .004); zt = 2 - cast(B, np.stack([0 * y + x, y, 0 * y + 2], 1), [[0, 0, -1.]]); dz = np.gradient(zt, .004); k = np.flatnonzero((dz > -.55) & np.isfinite(dz)); Ye.append(y[k[-1]]); Ze.append(zt[k[-1]])
    fy, fz = np.polyfit(X ** 2, Ye, 3), np.polyfit(X ** 2, Ze, 3); print("boot edge", np.round(Ye[::5], 3), np.round(Ze[::5], 3)); X = np.linspace(-.605, .605, 81); ye, ze = np.polyval(fy, X ** 2), np.polyval(fz, X ** 2); s = 1 - .6 * ss(abs(X), .42, .605); V = []
    for dy, dz in ((-.055, .0), (-.050, .0022), (-.034, .0052), (-.016, .0110), (.002, .0190), (.010, .0222), (.0125, .0212), (.0115, .0185), (.007, .007), (-.004, -.012), (-.016, -.022)):
        yb = ye + dy * np.where(dy < 0, 1, s); zb = 2 - cast(B, np.stack([X, np.minimum(yb, ye - .002), 0 * X + 2], 1), [[0, 0, -1.]]); zb = np.where(np.isfinite(zb), zb, ze); zb = zb if dy < 0 and dz >= 0 else ze; V.append(np.stack([X, yb, zb + dz * (s if dz > 0 else 1)], 1))
    add("Body_Paint", loft(np.array(V), 38, ref=[0, 2.40, .90]))
    # side skirts
    Yk = np.linspace(-1.045, 1.035, 60); f = np.interp(Yk, [-1.045, -.9, .6, 1.035], [.45, .7, 1, 1]); V = [np.stack([.874 + (x - .874) * f, Yk, 0 * Yk + z], 1) for x, z in ((.872, .266), (.884, .2590), (.902, .2510), (.9120, .2440), (.9155, .2350), (.9130, .2250), (.902, .2100), (.880, .1920), (.835, .1800))]
    sk1 = loft(np.array(V), 45, ref=[.80, 0, .24]); caps = [piece(np.stack([np.repeat(c.mean(0)[None], len(c), 0), c, np.roll(c, -1, 0)], 1)[:, ::r]) for c, r in ((np.array(V)[:, 0], 1), (np.array(V)[:, -1], -1))]; add("Body_Paint", both(join(sk1, *caps)))
