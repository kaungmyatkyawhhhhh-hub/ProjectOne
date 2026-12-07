"""GYM ARC playtime sim (7 Dec 2026): why sessions end at ~9 min, and which fixes move it.
Owner data (Creator Hub, 7 Dec): average playtime 9 min; typical game 12; top 10% 30.
Live numbers read from Studio (v2874): Config.Playtime gifts at 2,4,6,8,10(roll),15,20(roll),25,30(roll),35,40(roll),45..60;
Blizzard every 10 min (60 s, 3x canes +50% EXP); ComeBackClient card "COME BACK TOMORROW!" at 10 min;
Growth Spurt times from the 7 Dec fresh-save play (fast tapper ~2.5 taps/s): GS1 1:50, GS2 4:50, GS3 ~12:00 (61% at 11:00).
Live funnel (7 days, 4 Dec): GS3 bar loses 24/20/23/31% per quarter; GS4 27/13/18/23%.
A heuristic boredom model in the impatient-kid-sim style, NOT real kids. Read the table relatively.
Run: python playtime_gymarc.py
"""
import random, math, statistics as st

END = 60 * 60

# minutes of bar time for a FAST tapper (speed 1.0); a kid's speed s scales bar time by 1/s
BAR_FAST = [1.8, 3.0, 7.0, 6.0, 7.0, 8.0]          # GS1..GS6 (GS3 incl. its higher level need)
ALTER_FAST = 8.0

def timeline(V, s, rng):
    """returns sorted list of (t_seconds, value, label, new)"""
    ev = []
    def R(t, v, label, new=False):
        if t < END: ev.append((t, v, label, new))
    # Growth Spurts
    t = 20.0  # intro / loading
    bars = list(BAR_FAST)
    if V.get("gs3_bar"): bars[2] = V["gs3_bar"]
    if V.get("gs4_bar"): bars[3] = V["gs4_bar"]
    n = 0
    while t < END:
        bar = (bars[n] if n < len(bars) else ALTER_FAST) * 60 / s
        start = t
        # small steady rewards inside the bar: weight unlocks / titles (wear off fast)
        k = 1
        step = V.get("small_every", 35) / max(0.5, s)
        while start + k * step < start + bar:
            R(start + k * step, 0.35, "weight unlock / title")
            k += 1
        # mid-bar milestones: live = tiny coins at 25/50/75/90 (coins mean nothing by then)
        for frac in (0.25, 0.5, 0.75):
            if V.get("milestone_reward") and rng.random() < V.get("milestone_take", 1.0):
                R(start + bar * frac, V["milestone_reward"], "SPURT STEP reward (new)", new=True)
            else:
                R(start + bar * frac, 0.25, "milestone +coins")
        t = start + bar
        n += 1
        label = f"GROWTH SPURT {n}" if n <= 6 else f"ALTER {n-6}"
        R(t, 3.0, label, new=True)
        if n == 1:
            R(t + 15, 2.5, "BENNY arm wrestle", new=True)
            R(t + 45, 2.0, "BEACH GYM opens", new=True)
        if n == 2 and V.get("tour_after_gs2", True):
            R(t + 5, -1.2 * V.get("tour_weight", 1.0), "menu tour pile-up (ITEMS / GENETICS / POSES / friend card)")   # a chore
        if n == 3:
            R(t + 20, 2.5, "CORAL boss", new=True)
            R(t + 60, 2.0, "PRO GYM opens", new=True)
        if n == 5:
            R(t + 20, 2.5, "DANTE boss", new=True)
    # Blizzard: every 10 min, random phase per server
    ph = rng.uniform(0, 600)
    k = 0
    while True:
        bt = ph + 600 * k; k += 1
        if bt >= END: break
        if bt > 60: R(bt, 1.6 if k <= 2 else 1.0, "BLIZZARD", new=(k <= 1))
    # Playtime gifts
    for g in V["gifts"]:
        m, kind = g
        tt = m * 60
        if kind == "roll":
            taken = rng.random() < V.get("roll_take", 0.3)   # live: GO TO AGENCY card folds away on a machine
            R(tt, 2.2 if taken else 0.5, "GIFT: trainer roll" + ("" if taken else " (not taken)"), new=taken)
        else:
            R(tt, 0.6, "GIFT: coins/item")
    # coin rolls: coins pile up (6K by 11 min); a roll costs 150. Live: only at the Agency
    if V.get("roll_anywhere"):
        r = V["roll_anywhere"]
        tt = 6 * 60 + r
        while tt < END:
            if rng.random() < 0.6: R(tt, 2.0, "TRAINER ROLL with coins (new face 1 in 3)", new=rng.random() < 0.33)
            tt += r
    # quit cue
    if V.get("comeback_at"):
        R(V["comeback_at"] * 60, "QUIT", "COME BACK TOMORROW card")
    if V.get("goal_chest"):
        for m in V["goal_chest"]:
            R(m * 60, 1.8, "SESSION GOAL chest", new=True)
    return sorted(ev, key=lambda e: e[0])

def kid(V, rng, patience, s, quit_cue):
    ev = timeline(V, s, rng)
    bored, t, i = 0.0, 0.0, 0
    had = 0.0
    last_new = 0.0
    nxt_big = [e[0] for e in ev if isinstance(e[1], float) and e[1] >= 2.0]
    while t < END:
        # next big thing visible? (a bar about to fill, a countdown under 30 s)
        soon = any(0 <= nb - t <= 30 for nb in nxt_big)
        rate = 0.6 if soon else 1.0
        if t - last_new > 120: rate *= 1.3
        if V.get("goal_visible") and not soon: rate *= V["goal_visible"]
        bored += rate
        while i < len(ev) and ev[i][0] <= t:
            _, v, label, new = ev[i]; i += 1
            if v == "QUIT":
                if rng.random() < quit_cue: return t
                continue
            if v < 0:
                bored += -v * 18
                continue
            had += 1
            gain = v * 22 / (1 + V.get("hab", 0.09) * had)
            if new: gain *= 1.6; last_new = t
            bored = max(0.0, bored - gain)
        if bored > patience: return t
        t += 1.0
    return END

LIVE_GIFTS = [(2, "c"), (4, "c"), (6, "c"), (8, "c"), (10, "roll"), (15, "c"), (20, "roll"), (25, "c"), (30, "roll"),
              (35, "c"), (40, "roll"), (45, "c"), (50, "c"), (55, "c"), (60, "roll")]

LIVE = dict(gifts=LIVE_GIFTS, comeback_at=10, roll_take=0.3)

def run(V, n=3000, seed=7, med_patience=None, quit_cue=0.15):
    rng = random.Random(seed)
    out = []
    for _ in range(n):
        p = rng.lognormvariate(math.log(med_patience or PAT), 0.55)
        s = min(1.2, rng.lognormvariate(math.log(0.55), 0.35))   # most kids tap slower than my fast run
        out.append(kid(V, rng, p, s, quit_cue) / 60)
    return out

def summary(xs):
    return dict(mean=st.mean(xs), median=st.median(xs), p5=sum(x >= 5 for x in xs) / len(xs), p10=sum(x >= 10 for x in xs) / len(xs),
                p15=sum(x >= 15 for x in xs) / len(xs), p20=sum(x >= 20 for x in xs) / len(xs), p30=sum(x >= 30 for x in xs) / len(xs))

# calibrate patience so LIVE mean ~ 9 min (owner number) - Creator Hub "after 5 min" for new users was 39-47%
PAT = 60.0
if __name__ == "__main__":
    lo, hi = 10.0, 400.0
    for _ in range(18):
        PAT = (lo + hi) / 2
        m = st.mean(run(LIVE, n=1200))
        if m < 9.0: lo = PAT
        else: hi = PAT
    print(f"calibrated median patience {PAT:.1f} (boredom units); LIVE mean {st.mean(run(LIVE)):.2f} min")
    A = dict(LIVE)
    B = dict(A, comeback_at=None)                                   # 1. no quit cue at 10 min
    C = dict(B, roll_take=0.85, roll_anywhere=240)                  # 2. rolls you can take where you stand (gift rolls + coin rolls ~4 min)
    D = dict(C, milestone_reward=1.4)                               # 3. every spurt pays 3 real steps (25/50/75%) instead of coins
    E = dict(D, tour_after_gs2=False)                               # 4. no menu tour pile-up after GS2
    F = dict(D, gifts=[(m, k) for m, k in LIVE_GIFTS])              # (same as D, control)
    G = dict(D, goal_chest=[12, 18, 25])                            # 5. a session goal chest ladder
    H = dict(A, gs3_bar=4.5, gs4_bar=4.5)                           # 6. shorter GS3/GS4 bars (numbers only)
    I = dict(B, milestone_reward=1.4)                               # B + steps (no roll change)
    J = dict(B, roll_take=0.85, roll_anywhere=240, tour_after_gs2=False)
    K = dict(D, tour_after_gs2=False, gs3_bar=5.0)
    rows = [("A live (v2874)", A), ("B  - come-back card at 10 min removed", B), ("C  B + rolls where you stand (gift + coin ~4 min)", C),
            ("D  C + 3 real steps per spurt (25/50/75%)", D), ("E  D + no menu-tour pile-up after GS2", E),
            ("G  D + session goal chests 12/18/25", G), ("H  A + shorter GS3/GS4 bars only", H), ("I  B + 3 steps (no roll change)", I),
            ("J  B + rolls + no tour (no steps)", J), ("K  E + shorter GS3", K)]
    print(f"{'version':52s} mean  med   >5   >10  >15  >20  >30")
    lines = []
    for name, V in rows:
        sm = summary(run(V))
        line = f"{name:52s} {sm['mean']:4.1f}  {sm['median']:4.1f}  {sm['p5']:.0%}  {sm['p10']:.0%}  {sm['p15']:.0%}  {sm['p20']:.0%}  {sm['p30']:.0%}"
        print(line); lines.append(line)
    BUILT = dict(LIVE, comeback_at=30, roll_take=0.65, milestone_reward=2.0, milestone_take=0.55, tour_weight=0.5)
    print("\nBUILT (come-back card at 30 min, ROLL NOW card at each step tapped 55%, gift rolls taken 65%, tours spread):")
    for name, V in (("A live", A), ("BUILT", BUILT)):
        sm = summary(run(V))
        print(f"  {name:8s} mean {sm['mean']:.1f}  median {sm['median']:.1f}  >10 {sm['p10']:.0%}  >15 {sm['p15']:.0%}  >20 {sm['p20']:.0%}  >30 {sm['p30']:.0%}")
    for take in (0.3, 0.8):
        sm = summary(run(dict(BUILT, milestone_take=take)))
        print(f"  BUILT with ROLL NOW tapped {take:.0%}: mean {sm['mean']:.1f}  >15 {sm['p15']:.0%}")
    print("\nsensitivity (quit cue strength 0.05 / 0.30), A vs E:")
    for q in (0.05, 0.30):
        print(f"  q={q}: A {st.mean(run(A, quit_cue=q)):.1f}  E {st.mean(run(E, quit_cue=q)):.1f}")
    print("patience x0.7 / x1.4, A vs E:")
    for f in (0.7, 1.4):
        print(f"  x{f}: A {st.mean(run(A, med_patience=PAT*f)):.1f}  E {st.mean(run(E, med_patience=PAT*f)):.1f}")
