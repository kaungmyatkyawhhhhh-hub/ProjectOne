"""Lamps: the base's own pieces get the names the game reads, the arrow of LEDs gets its cells and dots, crude bulbs become round lenses (photos: lamp, lamp_night, rear34_white)."""
import numpy as np
from .lib import *

def dome(c, n, r, h, k=10, m=3):
    n = unit(np.asarray(n, float)); a = unit(np.cross([0, 0, 1.], n)); b = np.cross(n, a); t = np.linspace(0, 2 * np.pi, k, endpoint=False); V = []
    for f in np.linspace(1, 0, m + 1): V.append(np.asarray(c) + n * h * np.sqrt(max(0, 1 - f * f)) + r * f * (np.cos(t)[:, None] * a + np.sin(t)[:, None] * b))
    return loft(np.array(V), 80, closed_v=True, ref=np.asarray(c) - n * r)

def build(G, split, add, STEP):
    front = lambda lo, hi: hi[1] < -1.5; right = lambda q: [x[q[0][:, :, 0].mean(1) < 0] for x in q]; left = lambda q: [x[q[0][:, :, 0].mean(1) > 0] for x in q]
    # headlamp: the arrow
    strip = split("Body_Lamp", lambda lo, hi, n: front(lo, hi) and n > 100); split("SeeThrough_Lens", lambda lo, hi, n: front(lo, hi) and n < 60 and lo[2] > .58)
    add("LampFx_Drl", strip); S = left(strip)[0]
    px = np.array([[335, 193], [480, 188], [620, 183], [776, 172], [789, 188], [784, 285], [768, 308], [735, 322], [700, 331], [560, 354], [430, 373], [300, 392], [135, 418]]); p = np.stack([.69 + (px[:, 0] - 475) * .000421, .66 - (px[:, 1] - 297) * .000421], 1)
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; at = lambda s: np.stack([np.interp(s, d, p[:, 0]), np.interp(s, d, p[:, 1])], 1); hits = 0
    def shot(s): q = at(np.atleast_1d(s)); O = np.stack([q[:, 0], 0 * q[:, 0] - 3, q[:, 1]], 1); t, n = cast(S, O, [[0, 1., 0]], strip_n); return O + [0, 1, 0] * np.nan_to_num(t)[:, None], n, np.isfinite(t)
    strip_n = left(strip)[1]; P = .0155
    for s in np.arange(P * .5, d[-1], P):
        c, n, ok = shot(s)
        if ok[0]: hits += 1; add("LampFx_Drl", both(dome(c[0] + n[0] * .0006, n[0] * np.sign(-n[0][1] + 1e-9), .0036, .0030, 8, 2)))
    for s in np.arange(P, d[-1] - .004, P):
        c, n, ok = shot(s); a = at(np.array([s - .003, s + .003])); t = unit(a[1] - a[0]); w = np.array([-t[1], t[0]]); r = []
        for e in np.linspace(-.0075, .0075, 7):
            q = at(np.array([s]))[0] + w * e; h = cast(S, [[q[0], -3, q[1]]], [[0, 1., 0]])[0]
            if np.isfinite(h): r.append([q[0], h - 3 - .0009, q[1]])
        if len(r) > 2: r = np.array(r); T = np.array([t[0], 0, t[1]]) * .0007; add("Body_Chrome2", both(loft(np.array([r - T + [0, .002, 0], r - T, r + T, r + T + [0, .002, 0]]), 30, ref=r.mean(0) + [0, .05, 0])))
    print("arrow dots", hits)
    # lenses in place of the crude bulbs and their cups
    b = left(split("Body_Lamp", lambda lo, hi, n: front(lo, hi) and n == 24)); g = islands(b[0]); C = [(b[0][g == i].reshape(-1, 3).min(0) + b[0][g == i].reshape(-1, 3).max(0)) / 2 for i in np.unique(g)]
    split("Body_Chrome", lambda lo, hi, n: front(lo, hi) and n == 16 and hi[1] - lo[1] < .004)
    for c in C: n = unit(np.array([.30, -1, .04])); add("Body_Chrome2", both(loft(np.array([c + n * k + r * np.stack([np.cos(t) * 1.0, np.cos(t) * .30, np.sin(t)], 1) for t in [np.linspace(0, 2 * np.pi, 16, endpoint=False)] for k, r in ((-.012, .0165), (.004, .0165), (.0055, .0150), (.004, .0130), (-.006, .0105))]), 40, closed_v=True, ref=c + n * -.004))); add("LampFx_Head", both(dome(c - n * .006, n, .0104, .007, 16, 4)))
    # the big projector: dark behind, a round-cornered lens that lights, the model's own glass dome in front
    f = split("Body_Lamp", lambda lo, hi, n: front(lo, hi) and n == 8); L = left(f)[0].reshape(-1, 3); lo, hi = L.min(0), L.max(0); add("Body_Dark", f); c = (lo + hi) / 2; V = []
    for e, k in ((0, .0015), (.003, .0045), (.010, .0075), (.020, .0095), (.028, .0100), (.060, .0101)): q = rrect((hi[0] - lo[0]) - .020 - 2 * e, max((hi[2] - lo[2]) - .014 - 2 * e, .00002), max(.022 - e, .0008), 6); V.append(np.stack([c[0] + q[:, 0], 0 * q[:, 0] + lo[1] - k, c[2] + q[:, 1]], 1))
    add("LampFx_Head", both(loft(np.array(V), 60, closed_v=True, ref=c + [0, .05, 0])))
    # indicators: front rows, mirrors, rear cells
    a = G.pop("Body_Lamp_Amber")
    add("LampFx_Turn_L", left(a)); add("LampFx_Turn_R", right(a))
    # rear: red cells = tail, the red bands = brake, the white field = reverse, the lamp in the rear window = brake
    add("LampFx_Tail", split("Body_Lamp_Red", lambda lo, hi, n: lo[1] > 1.8 and lo[2] > .6)); add("LampFx_Stop", split("Body_Lamp_Red2", lambda lo, hi, n: lo[1] > 1.8 and n < 100)); add("LampFx_Reverse", split("Body_Lamp", lambda lo, hi, n: lo[1] > 2.1)); add("LampFx_Stop", split("Body_Lamp", lambda lo, hi, n: 1.8 < lo[1] < 2.1 and lo[2] > 1))
    print("lamp rest", {k: len(G[k][0]) for k in G if "Lamp" in k})
