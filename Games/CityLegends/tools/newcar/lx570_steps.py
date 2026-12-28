"""LX 570: the steps of lx570_new.change, one after the other."""
import numpy as np
from mathutils import Vector
from lx570_new import SOLID, both, button, drape, face_n, lay, pick, put, sheet, shell, strip, take, tree, unit


def badge(B):
    """the grille's oval: ring in chrome, a plain dark dome where the maker's sign sat"""
    C = B["Body_Trim"][0].mean(1); r = np.hypot((C[:, 0] + .004) / .108, (C[:, 2] - .911) / .074); near = (r < 1.02) & (C[:, 1] < -2.36); got = take(B, "Body_Trim", near)
    f = face_n(got[0]); c = got[0].mean(1); rr = np.hypot((c[:, 0] + .004) / .094, (c[:, 2] - .911) / .066); disc = (f[:, 1] < -.8) & (rr < .9); print("BADGE ring", (~disc).sum(), "disc", disc.sum())
    put(B, "Body_Chrome", got[0][~disc], got[1][~disc]); q = got[0][disc].reshape(-1, 3); o = q.mean(0); n = np.linalg.svd(q - o)[2][2]; n = n if n[1] < 0 else -n; lo, hi = q.min(0), q.max(0); o = np.array([(lo[0] + hi[0]) / 2, 0, (lo[2] + hi[2]) / 2]); o[1] = q[:, 1].mean() - (n[0] * (o[0] - q[:, 0].mean()) + n[2] * (o[2] - q[:, 2].mean())) / n[1]
    u = unit(np.cross([0, 0, 1.], n)); v = np.cross(n, u); a, b = (hi[0] - lo[0]) / 2, (hi[2] - lo[2]) / 2 / abs(v[2]); t = np.linspace(0, 2 * np.pi, 49); R = np.array([1, .93, .8, .62, .42, .22, 0.])
    G = np.array([[o + u * a * r * np.cos(w) + v * b * r * np.sin(w) + n * (.0005 + .006 * (1 - r * r)) for r in R] for w in t]); P, N = sheet(G); ok = np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1) > 1e-9; P, N = P[ok], N[ok]
    if (face_n(P) @ n).mean() < 0: P, N = P[:, ::-1], N[:, ::-1]
    N[(N @ n) < 0] *= -1; N[np.linalg.norm(N, axis=2) < .5] = n; put(B, "Body_Trim2", P, N)


def covers(B):
    """headlamp washer covers and parking sensors, laid on the bumpers"""
    got = take(B, "Body_Paint", pick(B, "Body_Paint", .748, -2.245, .845, .812, -2.185, .882) & (np.linalg.norm(np.ptp(B["Body_Paint"][0], 1), axis=1) < .022)); print("WASHER crumbs out", len(got[0]))
    T = tree(B["Body_Paint"][0]); P, N = button(T, .755, .822, -1, .021, .0038, 40, 2.35, 5); both(B, "Body_Paint", P, N)
    for x, z, w in ((.60, .545, -1), (.80, .39, -1), (.33, .475, 1), (.60, .475, 1)): P, N = button(T, x, z, w, .0115, .0037); both(B, "Body_Paint", P, N)


def tail(B):
    """light guides behind the red glass, the lit shells over them, the ribbed reversing lamps"""
    T = tree(np.concatenate([B["SeeThrough_Lens"][0], B["SeeThrough_Lens_Red"][0]]))
    red = [([(.462, 1.126), (.440, 1.153), (.746, 1.153), (.746, 1.126)], 18, 4), ([(.548, 1.076), (.486, 1.114), (.746, 1.114), (.746, 1.076)], 18, 4),
           ([(.764, 1.122), (.764, 1.147), (.850, 1.147), (.868, 1.122)], 10, 4), ([(.868, 1.122), (.850, 1.147), (.838, 1.250), (.856, 1.250)], 12, 4),
           ([(.764, 1.076), (.764, 1.112), (.876, 1.112), (.900, 1.076)], 12, 4), ([(.900, 1.076), (.876, 1.112), (.863, 1.250), (.880, 1.246)], 14, 4)]
    for q, a, b in red: P, N = strip(T, q, 1, .0088, a, b, .0015); both(B, "Body_Lamp_RedGuide", P, N); P, N = strip(T, q, 1, .0042, a, b); both(B, "LampFx_Tail", P, N, True)
    for q, a, b in (([(.436, 1.1635), (.428, 1.178), (.745, 1.178), (.745, 1.1635)], 20, 3), ([(.770, 1.158), (.795, 1.245), (.832, 1.245), (.828, 1.158)], 6, 8)): P, N = strip(T, q, 1, .0042, a, b); both(B, "LampFx_TurnR", P, N, True)
    lens = B["SeeThrough_Lens"]; k = pick(B, "SeeThrough_Lens", .27, 2.5, .76, .41, 2.6, .95) & (lens[0].mean(1)[:, 0] > 0); q = lens[0][k].reshape(-1, 3); top, low = q[q[:, 2] > .93], q[q[:, 2] < .785]; box = [(low[:, 0].min(), .781), (top[:, 0].min(), .934), (top[:, 0].max(), .934), (low[:, 0].max(), .781)]; print("REV", np.round(box, 3).tolist())
    c = np.mean(box, 0); box = [tuple(c + (np.array(p) - c) * .93) for p in box]; P, N = strip(T, box, 1, .0042, 5, 7); both(B, "LampFx_Rev", P, N, True)
    na, nb = 13, 25; a, b = np.meshgrid(np.linspace(0, 1, na), np.linspace(0, 1, nb), indexing="ij"); q = np.array(box); f = lambda c: (1 - a) * ((1 - b) * q[0, c] + b * q[1, c]) + a * ((1 - b) * q[3, c] + b * q[2, c]); i, j = np.indices(a.shape)
    P, _ = lay(T, f(0), f(1), 1, .009 + .0035 * ((i + j) % 2)); both(B, "Body_Lamp_Rev", P, np.repeat(face_n(P)[:, None], 3, 1))
    s = B["Body_Lamp_Red"]; k = pick(B, "Body_Lamp_Red", 0, 2.2, 1.7, .12, 2.3, 1.76); f = face_n(s[0]); k &= f[:, 1] > .3; print("STOP faces", k.sum()); shell(B, "LampFx_Stop", [s[0][k], s[1][k]], .0036, False)


def front(B):
    out = lambda s, k: [s[0][k], s[1][k]]
    s = B["Body_Lamp_Drl"]; shell(B, "LampFx_HeadCore", out(s, s[1].mean(1)[:, 1] < .25), .0036)
    s = B["Body_Lamp_Led"]; shell(B, "LampFx_HeadCore", out(s, face_n(s[0])[:, 1] < -.2), .0036)
    s = B["SeeThrough_Lens"]; shell(B, "LampFx_HeadGlass", out(s, pick(B, "SeeThrough_Lens", .45, -2.4, .84, .95, -1.68, 1.13)), .0036)
    s = B["Body_Lamp_Guide"]; k = pick(B, "Body_Lamp_Guide", .45, -2.4, .85, .905, -1.96, .945) & (np.abs(s[0].mean(1)[:, 0]) < .8985); shell(B, "LampFx_TurnF", out(s, k & (face_n(s[0])[:, 1] < .3)), .0036)
    for d in "LR":
        s = B["SeeThrough_Lens_D" + d]; shell(B, f"LampFx_MirrorTurn{d}_D{d}", [s[0], s[1]], .0036, False)
    t = np.linspace(0, 2 * np.pi, 21); R = np.array([1, .7, .35, 0]); o = np.array([.863, -2.1335, .662])   # the small round lamp in the lower L
    for name, r, y in (("Body_Lamp_Led", .0125, 0), ("LampFx_Fog", .012, -.0045)):
        G = np.array([[o + [r * q * np.cos(w), y - .004 * (1 - q * q), r * q * np.sin(w)] for q in R] for w in t]); P, N = sheet(G); ok = np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1) > 1e-10; P, N = P[ok], N[ok]
        if face_n(P)[:, 1].mean() > 0: P, N = P[:, ::-1], N[:, ::-1]
        N[N[:, :, 1] > 0] *= -1; N[np.linalg.norm(N, axis=2) < .5] = (0, -1, 0); both(B, name, P, N)


def inner_paint(B):
    """painted faces of the shell that nobody outside sees (the bare inner walls) turn dark: a white car had white walls behind the glass"""
    S = np.concatenate([v[0] for k, v in B.items() if not k.startswith(("LampFx", "Body_Cabin"))]); T = tree(S); P = B["Body_Paint"][0]; f = face_n(P); C = P.mean(1); g = (1 + 5 ** .5) / 2
    i = np.arange(64) + .5; ph = np.arccos(1 - 2 * i / 64); th = 2 * np.pi * i / g; D = np.c_[np.cos(th) * np.sin(ph), np.sin(th) * np.sin(ph), np.cos(ph)]; dark = np.zeros(len(P), bool)
    for k in range(len(P)):
        d = D[D @ f[k] > .08]; seen = False
        for s in ((1, 1, 1), (4, 1, 1), (1, 4, 1), (1, 1, 4)):
            p = Vector(np.array(s) / sum(s) @ P[k] + f[k] * 2e-4)
            if any(T.ray_cast(p, Vector(v))[0] is None for v in d): seen = True; break
        dark[k] = not seen
    jamb = (np.abs(C[:, 0]) > .6) & (C[:, 1] > -.95) & (C[:, 1] < 1.35) & (np.abs(f[:, 0]) + np.abs(f[:, 2]) > .2) & (f[:, 0] * np.sign(C[:, 0]) > -.3); dark &= ~jamb
    k = (B["Body_Under"][0][:, :, 1].min(1) < -1.75) & (B["Body_Under"][0][:, :, 2].min(1) > .45); got = take(B, "Body_Under", k); put(B, "Body_Grille_Back", got[0], got[1])   # the carrier behind the grille is black
    got = take(B, "Body_Paint", dark); put(B, "Body_Trim_Inner", got[0], got[1]); print("INNER paint made dark", dark.sum())


def clean(B, H=.0035):
    """no two faces that look the same way closer than 3.5 mm: the hidden one goes, a half hidden one is cut finer and its hidden bits go"""
    have = set()   # the very same face twice (the sunroof's lining was there in glass and in black): the solid one stays
    for n in sorted((n for n in B if not n.startswith(("LampFx", "Body_Cabin"))), key=lambda n: (not SOLID(n), n)):
        p = B[n][0]; c = [tuple(x) for x in np.round(np.c_[np.sort(p.reshape(len(p), 9), axis=1) / 1e-3, face_n(p)]).astype(int)]; k = np.zeros(len(p), bool)
        for t, x in enumerate(c): k[t] = x not in have; have.add(x)
        if not k.all(): print("CLEAN twice", n, (~k).sum()); B[n] = [x[k] for x in B[n]]
    names = [n for n in sorted(B) if SOLID(n) or n.startswith("SeeThrough_Window")]; P = np.concatenate([B[n][0] for n in names]); part = np.repeat(np.arange(len(names)), [len(B[n][0]) for n in names]); F = face_n(P)
    door = np.array([n.rsplit("_", 1)[1] if n.rsplit("_", 1)[-1] in ("DL", "DR", "DL2", "DR2") else "" for n in names]); solid = np.array([SOLID(n) for n in names]); rank = np.array([("SeeThrough", "Body_Under", "Body_Trim_Inner", "Body_Grille_Back", "Body_Trim", "Body_Paint", "Body_Trim2", "Body_Grille", "Body_Chrome", "Body_").index(max((x for x in ("SeeThrough", "Body_Under", "Body_Trim_Inner", "Body_Grille_Back", "Body_Trim", "Body_Paint", "Body_Trim2", "Body_Grille", "Body_Chrome", "Body_") if n.startswith(x)), key=len)) for n in names])
    T = tree(P); S = np.array([[1, 1, 1], [8, 1, 1], [1, 8, 1], [1, 1, 8], [1, 1, .05], [.05, 1, 1], [1, .05, 1]]); S = S / S.sum(1, keepdims=True)
    def hidden(p, i):
        d = Vector(F[i]); c = 0
        for s in S:
            o = Vector(s @ p) + d * H; left = H + 2e-5; ok = False
            for _ in range(6):
                h = T.ray_cast(o, -d, left)
                if h[0] is None: break
                j = h[2]; gap = left - 2e-5 - h[3]
                if j != i and F[j] @ F[i] > .8 and solid[part[j]] and door[part[j]] == door[part[i]] and (gap > 4e-5 or (rank[part[j]], j) > (rank[part[i]], i)): ok = True; break
                left -= h[3] + 1e-6; o = o - d * (h[3] + 1e-6)
                if left <= 0: break
            c += ok
        return c
    def cut(p, n, u, i, deep):
        c = hidden(p, i)
        if c == len(S): gone.append((p, n, u, F[i])); return []
        e = max(np.linalg.norm(p[a] - p[a - 1]) for a in range(3))
        if c == 0 or deep == 0 or e < .012: return [(p, n, u)]
        k = np.argmax([np.linalg.norm(p[a] - p[(a + 1) % 3]) for a in range(3)]); w = [k, (k + 1) % 3, (k + 2) % 3]; out = []   # halve the longest side
        half = lambda q: ((q[w[0]] + q[w[1]]) / 2)
        for a, b in ((0, None), (None, 1)):
            t = lambda q: np.array([q[w[0]] if a == 0 else half(q), half(q) if a == 0 else q[w[1]], q[w[2]]]); out += cut(t(p), t(n), t(u), i, deep - 1)
        return out
    at = 0; gone, lost = [], []
    for n in names:
        gone.clear(); p, no, u = B[n]; keep, new, area = np.ones(len(p), bool), [], 0.
        for k in range(len(p)):
            if hidden(p[k], at + k) == 0: continue
            was = len(gone); r = cut(p[k], no[k], u[k], at + k, 9); left = sum(np.linalg.norm(np.cross(q[0][1] - q[0][0], q[0][2] - q[0][0])) for q in r) / 2; full = np.linalg.norm(np.cross(p[k][1] - p[k][0], p[k][2] - p[k][0])) / 2
            if left > .97 * full: del gone[was:]; continue
            keep[k] = False; new += r; area += full - left
        lost += [(n,) + g for g in gone]; at += len(p); B[n] = [np.concatenate([x[keep], np.array([q[i] for q in new]).reshape((-1,) + x.shape[1:])]) for i, x in enumerate((p, no, u))]
        if not keep.all(): print(f"CLEAN {n}: {(~keep).sum()} faces became {len(new)}, {area * 1e4:.0f} cm2 hidden skin out")
    K = [B[n][0] for n in names if SOLID(n)]; T = tree(np.concatenate(K)); G = face_n(np.concatenate(K)); back = {}   # a piece whose cover went too comes back: never a hole
    for n, p, no, u, f in lost:
        d = Vector(f); ok = True
        for s in S:
            o = Vector(s @ p) + d * (H + 1e-4); left = H + 6e-4; hit = False
            while left > 0:
                h = T.ray_cast(o, -d, left)
                if h[0] is None: break
                if G[h[2]] @ f > .5: hit = True; break
                left -= h[3] + 1e-6; o = o - d * (h[3] + 1e-6)
            if not hit: ok = False; break
        if not ok: back.setdefault(n, []).append((p, no, u))
    for n, q in back.items(): B[n] = [np.concatenate([x, np.array([w[i] for w in q])]) for i, x in enumerate(B[n])]; print("CLEAN back", n, len(q))


def pinholes(B, names=("Body_Chrome", "Body_Grille", "Body_Paint", "Body_Trim2", "Body_Rail"), most=.045):
    """the model has holes of a few millimetres in its skin (black dots in the chrome): every ring of open edges shorter than 4.5 cm gets closed"""
    for name in [n for n in B if n.startswith(names)]:
        P = B[name][0]; key = np.round(P.reshape(-1, 3) / 2e-5).astype(np.int64); _, first, v = np.unique(key, axis=0, return_index=True, return_inverse=True); v = v.reshape(-1, 3); X = P.reshape(-1, 3)[first]; f = face_n(P)
        E = {}
        for t, w in enumerate(v):
            for a in range(3): E[(w[a], w[(a + 1) % 3])] = t
        nxt = {}
        for (a, b), t in E.items():
            if a != b and (b, a) not in E: nxt.setdefault(b, []).append((a, t))
        seen, new, nn = set(), [], []
        for s in list(nxt):
            if s in seen or len(nxt[s]) != 1: continue
            ring, side, at = [s], [], s
            while True:
                if len(nxt.get(at, [])) != 1 or len(ring) > 14: ring = None; break
                a, t = nxt[at][0]; side.append(f[t])
                if a == s: break
                if a in ring: ring = None; break
                ring.append(a); at = a
            if not ring or len(ring) < 3: continue
            seen |= set(ring); q = X[ring]
            if np.linalg.norm(q - np.roll(q, 1, 0), axis=1).sum() > most: continue
            m = unit(np.mean(side, 0)); T = np.array([[q[0], q[i], q[i + 1]] for i in range(1, len(q) - 1)]); g = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]).sum(0)
            if np.linalg.norm(g) < 1e-8 or unit(g) @ m < .6: continue
            new += list(T); nn += [np.repeat(m[None], 3, 0)] * len(T)
        if new: put(B, name, np.array(new), np.array(nn)); print("PINHOLES", name, len(new), "small faces")


def sunroof(B):
    """the shut sunroof was there twice, in glass and in dull black: one panel in shiny black"""
    box = lambda n: pick(B, n, 0, -.17, 1.74, .5, .32, 1.803); ring = lambda P: [tuple(x) for x in np.round(np.sort(P.reshape(len(P), 9), axis=1) / 1e-3).astype(int)]
    k = box("SeeThrough_Window"); have = set(ring(B["SeeThrough_Window"][0][k])); j = np.array([x in have for x in ring(B["Body_Trim"][0])]); got = take(B, "Body_Trim", j); put(B, "Body_Trim2", got[0], got[1]); print("SUNROOF", k.sum(), j.sum())
