"""Plate phase EXP vs time, ours before / after against the owner's reference game (8 Dec 2026).
Owner: "in other game, its like 2 mins of gameplay for 1k exp and then after like 10 mins its like 10k exp then 1 hour
its like 250k exp." -> reference points (2, 1k), (10, 10k), (60, 250k); local power 1.43 then 1.80; past 1 h extended at 1.80.
Ours: EXP EARNED since the plate phase started (main muscle, from 12.4M at the Gem Mine top), same player as plate_pace_sim.
Scale: our numbers are ~10^4-10^5 x bigger, so the reference is multiplied by ONE factor (least squares in log over 2-60 min
against AFTER); only its SHAPE is compared. Run: python plate_pace_chart.py -> check/plate_pace_chart.png
"""
import math, os
import plate_pace_sim as p
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def trace(gates, G, t_end):
    st = p.steps(gates, G)
    L, t, gains, i = float(p.FROM_LEVEL), 0.0, p.TOP_GAINS, 0
    E0 = p.shown(p.FROM_LEVEL)
    pts, marks, k = [], [], 0
    targets = [math.ceil(p.level_of(g)) for g in gates]
    while t < t_end:
        while i < len(st) and L >= st[i][0]:
            gains = st[i][1]; i += 1
        xp_rep = 34 * gains * p.M / (1 + L / 50)
        t += (2 * L + 20) / xp_rep / p.REPS; L += 1
        pts.append((t, p.shown(L) - E0))
        if k < len(targets) and L >= targets[k]:
            marks.append((t, p.shown(L) - E0, p.NAMES[k])); k += 1
    return pts, marks

REF = [(2, 1e3), (10, 1e4), (60, 2.5e5)]
def ref(t):
    if t <= 10: a, b = REF[0], REF[1]
    else: a, b = REF[1], REF[2]
    s = math.log(b[1] / a[1]) / math.log(b[0] / a[0])
    return a[1] * (t / a[0]) ** s

if __name__ == "__main__":
    T = 240
    before, bm = trace(p.GATES_NOW, 1.0, T)
    GATES_NEW = [250e6, 500e6, 1e9, 2e9, 4e9, 8e9, 16e9, 32e9]
    after, am = trace(GATES_NEW, 1.9, T)
    # one scale factor for the reference: fit to AFTER over 2..60 min (log least squares)
    logs = [math.log(e / ref(t)) for t, e in after if 2 <= t <= 60 and e > 0]
    scale = math.exp(sum(logs) / len(logs))
    def at(pts, t):
        return next(e for tt, e in pts if tt >= t)
    print(f"reference scale factor x{scale:.3g}")
    print("min | reference(scaled) | before | after")
    for t in (2, 10, 30, 60, 120, 240):
        print(f"{t:4} | {ref(t)*scale:10.3g} | {at(before, t):10.3g} | {at(after, t):10.3g}")
    # local power (d ln E / d ln t) 10->60 and 60->240
    for a_, b_ in ((10, 60), (60, 240)):
        f = lambda pts: math.log(at(pts, b_) / at(pts, a_)) / math.log(b_ / a_)
        print(f"local power {a_}->{b_} min: reference {1.80 if a_>=10 else 1.43:.2f}  before {f(before):.2f}  after {f(after):.2f}")

    fig, ax = plt.subplots(figsize=(9, 5.4), dpi=130)
    ts = [t / 10 for t in range(10, T * 10)]
    ax.plot(ts, [ref(t) * scale for t in ts], color="#888888", lw=2, ls="--", label=f"reference game (owner's 1k / 10k / 250k, x{scale:.2g})")
    ax.plot([t for t, _ in before], [e for _, e in before], color="#C8102E", lw=2.4, label="ours BEFORE (live)")
    ax.plot([t for t, _ in after], [e for _, e in after], color="#1F55D6", lw=2.4, label="ours AFTER (gates x2, plate EXP x1.9 a tier)")
    for t, e, n in am:
        ax.plot(t, e, "o", color="#1F55D6", ms=6); ax.annotate(f"{n}", (t, e), textcoords="offset points", xytext=(-6, 7), fontsize=8, color="#1F55D6")
    for t, e, n in bm:
        ax.plot(t, e, "o", color="#C8102E", ms=6); ax.annotate(f"{n}", (t, e), textcoords="offset points", xytext=(4, -12), fontsize=8, color="#C8102E")
    ax.set_xscale("log"); ax.set_yscale("log")
    ax.set_xlim(1, T); ax.set_ylim(1e7, 1e11)
    ax.set_xlabel("minutes of lifting in the plate phase (log)")
    ax.set_ylabel("EXP earned on the main muscle (log)")
    ax.set_title("GYM ARC plate phase vs the owner's reference pace (dots = new plate unlocked, LB)")
    ax.grid(True, which="both", alpha=0.25)
    ax.legend(loc="lower right", fontsize=9, frameon=False)
    os.makedirs("check", exist_ok=True)
    fig.tight_layout(); fig.savefig("check/plate_pace_chart.png")
