"""GYM ARC early game + tutorial: one kid simulation for minutes 0-15 (4 Dec 2026).

Replaces the three older sims for this job (impatientkid / tutorialsim / tenmin): one second-by-second model of a new
player, built from the CURRENT Studio code (Config.Onboarding, TutorialClient, ProgressClient, StoryClient, OfferClient,
StarterPackClient, Notify, UIBus, GrowthSpurts) and REP COUNTS measured in Studio with the real gains code
(execute_luau, 4 Dec: Gains.PerRep + GrowthSpurts.Progress + the GO TRAIN rule "lowest group first, its best machine";
muscles reset at every spurt):
    GS1 = 24 tutorial reps + 11-18 GO TRAIN reps           (bar is 62-73% after the 3 starter machines)
    GS2 = 40 beach reps + 30-59 FillSpurt2 reps            (req 24; 30-38 with req 20)
    GS3 = 91-104 reps (req 31; 80-93 with req 28)          GS4 = 58-75 reps with the 2x EXP trial; GS5 = 108-119
New vs the old sims (they said 98-100% at 5 min, the live dashboard says 39%):
  * CALIBRATED to the live dashboard on the old live build (v1914 timeline): ~84% stay past 60 s, ~63% past 3 min,
    ~39% past 5 min (new users still playing after 5 min), new users' session ~6.9 min. Fit: patience median, a background
    leave rate (kids who leave anyway), and the boredom of repetitive reps.
  * OVERLOAD: more than 3 NEW things inside 30 s -> the extra ones pay 30% and add confusion (overstimulated-kid method).
  * CONFUSED: a step with no clear next action is a "stall" (boredom 1/s); a STUCK step (machine taken, rep step without
    timeout) lasts until the kid quits.
  * PAID popups before Growth Spurt 3 cost a little (annoyance), never pay.
A heuristic model with guessed weights, not real kids. Check: Creator Hub funnels 1 week after the publish.
Run: python earlygame_gymarc.py
"""
import random, math, statistics as st

RATE = dict(watch=0.10, drag=0.40, tap=0.03, grind=0.06, wait=0.35, stall=1.0, tour=0.2)
REW = 6.0; HAB = 0.09; NEW_BONUS = 2.0; AUTO_PAY = 0.65
H0 = 0.0012          # background leave chance per second (calibrated)
END = 15 * 60

class TL:
    """a kid's timeline: spans (start, len, kind, label) and rewards (t, size, new, own, label, paid)"""
    def __init__(s, rng): s.t = 0.0; s.spans = []; s.rews = []; s.rng = rng
    def seg(s, kind, d, label=""):
        if d > 0: s.spans.append((s.t, d, kind, label)); s.t += d
    def rew(s, size, label, new=False, own=True, at=None, paid=False):
        s.rews.append((s.t if at is None else at, size, new, own, label, paid))
    def reps(s, n, per, label, every=None, size=0.6, kind="tap", stamina_every=None, wait=8):
        done = 0
        while done < n:
            k = n - done
            if stamina_every: k = min(k, stamina_every)
            t0 = s.t
            s.seg(kind, k * per, label)
            if every:
                for j in range(every, k + 1, every): s.rew(size, label + " step", at=t0 + j * per)
            done += k
            if stamina_every and done < n: s.seg("wait", wait, "stamina refill")
    def coin(s, p): return s.rng.random() < p
    def u(s, a, b): return s.rng.uniform(a, b)

# ---------------------------------------------------------------- the LIVE build (v1914, measured 25-26 Nov) for calibration
def live(tl, V):
    tl.seg("watch", 15, "loading"); tl.seg("watch", 18.1, "intro (no skip)"); tl.seg("watch", 13, "auto-walk")
    tl.rew(2.5, "first rep", new=True, own=False)
    for m in ("bench", "squat", "crunch", "pull-up"):
        tl.reps(8 if m == "bench" else 5, 1.3, m, every=2, kind="grind")
        tl.rew(1.2, "new machine " + m, new=True, own=False); tl.seg("watch", 4.5, "walk")
    tl.reps(20, 1.3, "GO TRAIN to READY", every=7, kind="grind")
    tl.rew(2.0, "READY", new=True); tl.seg("watch", 6, "wait"); tl.seg("watch", 6, "GROW")
    tl.rew(4, "TALLER", new=True, own=False); tl.seg("watch", 5, "Benny story"); tl.seg("watch", 2.5, "walk")
    find = 1
    while tl.rng.random() > 0.15 and find < 300: find += 1
    tl.seg("stall", find, "at Benny's table, nothing opens")
    tl.seg("watch", 3, "card"); tl.seg("grind", 15, "auto match"); tl.rew(4, "BEAT BENNY", new=True, own=False)
    tl.seg("watch", 8, "Coral + walk"); tl.rew(2, "beach", new=True, own=False)
    tl.reps(70, 2.1, "beach grind", every=15, size=0.8, kind="grind", stamina_every=45, wait=6)
    tl.rew(2, "GS2 READY"); tl.seg("watch", 6, "GROW 2"); tl.rew(4, "TALLER 2", new=True)
    tl.seg("watch", 4, "trainer roll"); tl.rew(3.5, "NEW TRAINER", new=True)
    tl.seg("tour", 50, "quests tour"); tl.seg("watch", 3, "starter pack"); tl.rew(0, "paid", paid=True)
    tl.reps(30, 1.4, "wrong muscle", every=8, size=0.7, kind="grind"); tl.seg("grind", 25, "bar doesn't move")
    tl.seg("watch", 4, "stamina offer"); tl.rew(0, "paid", paid=True)
    tl.reps(130, 1.8, "GS3 grind", every=25, size=0.7, kind="grind", stamina_every=25, wait=8)
    tl.rew(2, "GS3"); tl.seg("watch", 6, "GROW 3"); tl.rew(4, "PRO GYM", new=True)
    tl.reps(150, 1.8, "GS4 grind", every=25, size=0.7, kind="grind", stamina_every=25, wait=8)
    for g in (333, 354, 593): tl.rew(1.5, "playtime gift", at=g)

# ---------------------------------------------------------------- the CURRENT Studio build (4 Dec) and the fixes
def current(tl, V):
    f = V.get
    tl.seg("watch", tl.u(10, 18), "loading + auto PLAY")
    intro = 12.0
    skip_at = 1.0 if f("intro_skip1") else 3.0
    tl.seg("watch", intro, "intro")          # skippable (handled in the kid loop through 'skip')
    tl.spans[-1] = tl.spans[-1] + (skip_at,)
    # Dex welcome box: a kid who taps it goes on at once; else autoGo waits 10 s (3 s with the fix)
    if tl.coin(0.6): tl.seg("tap", 2.5, "tap Dex's box")
    else:   # reads the box for ~3 s, then nothing moves (autoGo waits up to 10 s for the box to close)
        tl.seg("watch", 3, "reads Dex's box")
        if not f("dex_3s"): tl.seg("stall", 7, "Dex box, nothing moves")
    tl.seg("watch", 2, "dash to bench")
    if not tl.coin(0.7): tl.seg("stall", 2.5 if f("hint_2s") else 5.5, "doesn't know to tap REP")
    tl.rew(2.5, "FIRST REP", new=True)
    tl.reps(8, 1.0, "bench", every=2)
    tl.seg("watch", 1.2, "auto leave")
    # PICK YOUR NEXT MUSCLE: 15 s first (6 s with the fix), 5 s second, none third
    if tl.coin(0.7): tl.seg("tap", tl.u(2, 4), "pick"); tl.rew(2, "your pick", new=True)
    else: tl.seg("watch", 6 if f("pick_6s") else 15, "picker countdown")
    stuck_p = 0.0 if f("no_stuck") else V.get("busy", 0.06)
    for i, m in enumerate(("legs", "core", "back")):
        tl.seg("watch", 2, "dash")
        if tl.coin(stuck_p):   # the arrow led to another machine type (all taken): reps never count, no timeout
            tl.seg("stall", 600, "STUCK: reps don't count"); return
        tl.rew(1.2, "new machine " + m, new=True)
        tl.reps(5, 1.0, m, every=5)
        tl.seg("watch", 1.2, "auto leave")
        if i == 0:
            if tl.coin(0.8): tl.seg("tap", 2, "pick 2"); tl.rew(1.0, "pick 2")
            else: tl.seg("watch", 5, "picker 2")
        elif i == 1: tl.seg("watch", 2.2, "band + beat")
    if not f("goal_flash_off"): tl.seg("watch", 2, "Goal spotlight 2 s")
    # GS1: the whole HUD comes back + noisy toasts (LVL, weight, 75%) unless kept quiet
    tn = tl.t
    if not f("quiet_gs1"):
        for k in range(3): tl.rew(0.4, "toast flood", new=True, at=tn + 0.5 + k * 0.7)
    tl.seg("watch", 2.5, "GO TRAIN (auto after 5 s)") if tl.coin(0.5) else tl.seg("watch", 5, "GO TRAIN wait")
    n = int(tl.u(11, 18)); tl.reps(n, 1.0, "GO TRAIN GS1", every=6, size=0.8)
    tl.seg("watch", 6, "2 FULL! NEXT moves")
    tl.rew(2, "READY", new=True)
    tl.seg("tap", 1.5, "tap GROW") if tl.coin(0.8) else tl.seg("watch", 8, "auto GROW")
    tl.seg("watch", 4, "GROW"); tl.rew(4, "YOU GREW", new=True)
    tl.data_gs1 = tl.t
    # Benny -> beach: GROW, Benny, card, match, win card, cliffhanger, free roll chip, 2 fades, Coral, beach
    tl.seg("watch", 3, "Benny walks in"); tl.rew(1.5, "Benny challenge", new=True)
    tl.seg("tap", 8, "arm wrestle"); tl.rew(4, "BEAT BENNY", new=True)
    tl.seg("watch", 3 if f("short_chain") else 6, "win card"); tl.seg("watch", 4, "cliffhanger")
    if not f("short_chain"): tl.rew(1.0, "FREE TRAINER chip", new=True)
    tl.seg("watch", 3, "blank steps"); tl.seg("watch", 4.2, "GO TO BEACH fade")
    if not f("short_chain"): tl.seg("watch", 3.3, "2nd fade to Coral")
    tl.seg("watch", 8, "Coral scene"); tl.rew(2, "the beach", new=True, own=False)
    # beach: Dex box, 4 x 10 reps, then FillSpurt2
    if tl.coin(0.6): tl.seg("tap", 2.5, "tap Dex")
    else:
        tl.seg("watch", 3, "reads Dex's box")
        if not f("dex_3s"): tl.seg("stall", 7, "Dex box, nothing moves")
    for g in ("chest", "core", "legs", "back"):
        tl.seg("watch", 2.8, "dash"); tl.reps(10, 1.0, "beach " + g, every=5); tl.rew(1.0, g + " done")
    if f("short_chain"): tl.rew(1.0, "FREE TRAINER chip", new=True)
    fill = int(tl.u(30, 38)) if f("gs2_20") else int(tl.u(43, 59))
    tl.reps(fill, 1.0, "FillSpurt2", every=10, size=0.7)
    tl.seg("watch", 3 * 5, "5 dashes")
    if not f("visible_gifts"): pass        # gifts at 2:00 / 4:00 are paid with no message
    tl.rew(2, "GS2 READY", new=True)
    if not f("quiet_gs1"): tl.rew(0.3, "Dex box + spotlight on READY", new=True)
    tl.seg("tap", 1.5, "GROW"); tl.seg("watch", 4, "GROW 2"); tl.rew(4, "YOU GREW 2", new=True)
    g2 = tl.t
    # after GS2: Auto Rep trial toast, MAX OUT NEW, gift 3, GENETICS tip, Starter Pack popup, DAY1 + Favourite, POSES, promise
    tl.rew(2.0, "FREE AUTO REP trial", new=True, at=g2 + 6)
    tl.rew(1.0, "MAX OUT NEW", new=True, at=g2 + 7)
    tl.rew(1.5, "playtime gift 3", at=g2 + 3)
    tl.rew(1.0, "GENETICS tip", new=True, at=g2 + 10)
    if not f("no_pack_popup"):
        tl.rew(0, "STARTER PACK full screen", paid=True, at=g2 + tl.u(9, 40))
        tl.seg_at = None
    if f("space_gs2"):
        tl.rew(2.0, "DAY 1 streak claim", new=True, at=g2 + 35); tl.rew(0.3, "favourite prompt", at=g2 + 60)
        tl.rew(1.0, "POSES open", new=True, at=g2 + 80); tl.rew(1.0, "come back gift promise", new=True, at=g2 + 110)
    else:
        tl.rew(2.0, "DAY 1 streak claim", new=True, at=g2 + 35); tl.rew(0.3, "favourite prompt", at=g2 + 35.5)
        tl.rew(1.0, "POSES open", new=True, at=g2 + 45); tl.rew(1.0, "come back gift promise", new=True, at=g2 + 90)
    # MAX OUT window yank: FULL! NEXT auto-move during a MAX OUT try (ProgressClient:1146)
    if not f("no_yank") and tl.coin(0.25): tl.seg("stall", 6, "teleported out of MAX OUT, what happened?")
    # GS3 grind: Auto Rep trial for 180 s (auto reps), then 'Trial over' card replaces whatever is on screen
    gs3 = int(tl.u(80, 93)) if f("gs3_28") else int(tl.u(91, 104))
    tl.reps(gs3, 1.4, "GS3 grind", every=24, size=0.7, kind="grind", stamina_every=22, wait=8)
    tl.seg("watch", 3 * 5, "5 FULL! NEXT moves")
    tl.rew(0, "Auto Rep trial over card", paid=True, at=g2 + 185)
    if f("visible_gifts"):
        tl.rew(1.5, "playtime gift 4 (400)", at=480); tl.rew(1.2, "FREE ROLL at 50% (shown)", new=True, at=g2 + 0.5 * (tl.t - g2))
    else:
        tl.rew(1.5, "playtime gift 4 (400)", at=480)
    for q in (0.25, 0.5, 0.75, 0.9): tl.rew(0.8, "GS3 bar %d%%" % (q * 100), at=g2 + q * (tl.t - g2))
    tl.rew(2, "GS3 READY", new=True); tl.seg("tap", 1.5, "GROW"); tl.seg("watch", 4, "GROW 3"); tl.rew(4, "YOU GREW 3", new=True)
    g3 = tl.t
    tl.rew(2.0, "FREE 2x EXP 5 MIN", new=True, at=g3 + 2)
    tl.seg("watch", 6, "Coral call-out")
    if f("space_gs3"):
        tl.rew(1.0, "AURAS open", new=True, at=g3 + 40); tl.rew(1.0, "CREW open", new=True, at=g3 + 85)
        tl.rew(1.0, "PUMP SHOP", new=True, at=g3 + 130); tl.rew(0, "Starter Pack side card", paid=True, at=g3 + 150)
    else:
        tl.rew(1.0, "CREW open", new=True, at=g3 + 20); tl.rew(0, "Starter Pack side card", paid=True, at=g3 + 8)
        tl.rew(1.0, "AURAS open", new=True, at=g3 + 50); tl.rew(1.0, "PUMP SHOP", new=True, at=g3 + 110)
        tl.rew(0, "TITAN card", paid=True, at=g3 + 6)
    tl.rew(2.2, "playtime gift 5: FREE ROLL", new=True, at=600); tl.rew(1.0, "come back tomorrow card", at=635)
    g4n = int(tl.u(58, 75))
    tl.reps(g4n, 1.4, "GS4 grind (2x)", every=24, size=0.7, kind="grind", stamina_every=22, wait=8)
    tl.rew(2, "GS4 READY", new=True); tl.seg("watch", 4, "GROW 4"); tl.rew(3.5, "YOU GREW 4", new=True)
    tl.rew(0, "2x trial over card", paid=True, at=g3 + 300)
    tl.reps(113, 1.4, "GS5 grind", every=24, size=0.7, kind="grind", stamina_every=22, wait=8)

def kid(build, V, rng, patience):
    tl = TL(rng); build(tl, V)
    spans = sorted(tl.spans, key=lambda e: e[0]); rews = sorted(tl.rews, key=lambda e: e[0])
    bored = 0.0; had = 0.0; t = 0.0; tick = 0.5; ri = 0; watched = 0.0; dead = 0.0; deadest = 0.0
    recent_new = []; shift = 0.0; si = 0
    while t < END:
        kind = None; cur = None
        while si < len(spans) and t >= spans[si][0] - shift + spans[si][1]: si += 1
        if si < len(spans):
            e = spans[si]
            if e[0] - shift <= t: kind = e[2]; cur = e
        else: kind = "grind"
        # skip a skippable scene (the intro) when bored
        if cur is not None and len(cur) > 4 and bored > 0.5 * patience and t >= cur[0] - shift + cur[4]:
            cut = cur[0] - shift + cur[1] - t; shift += cut; continue
        watched = watched + tick if kind == "watch" else 0.0
        rate = RATE.get(kind, 1.0) if kind else 1.0
        if kind == "watch" and watched > 6: rate = RATE["drag"]
        bored += rate * tick
        dead = dead + tick if kind in ("stall", "wait") else 0.0; deadest = max(deadest, dead)
        while ri < len(rews) and rews[ri][0] - shift <= t:
            at, size, new, own, label, paid = rews[ri]; ri += 1
            if paid:
                bored += 1.5 if V.get("calm_offers", True) else 0.0; continue
            if rng.random() > 0.9: continue
            pay = size * REW / (1 + HAB * had) * (NEW_BONUS if new else 1.0) * (1.0 if own else AUTO_PAY)
            if new:
                recent_new = [x for x in recent_new if t - x < 30] + [t]
                if len(recent_new) > 3: pay *= 0.3; bored += 1.0
            bored = max(0.0, bored - pay); had += 1
        if bored > patience or rng.random() < H0 * tick: return t, deadest
        t += tick
    return END, deadest

MARKS = (30, 60, 180, 300, 600, 900)
def run(build, V, n=2000, med=11.0, seed=11):
    rng = random.Random(seed); qs = []; ds = []
    for _ in range(n):
        q, d = kid(build, V, rng, rng.lognormvariate(math.log(med), 0.45)); qs.append(q); ds.append(d)
    stay = {m: 100 * sum(q >= m for q in qs) / n for m in MARKS}
    return stay, st.mean(qs) / 60, st.median(ds)

def calibrate():
    """fit to the live dashboard (old build): 60 s 84%, 3 min 63%, 5 min 39%, mean (capped at 15 min) ~6 min"""
    global H0, HAB
    best = None
    for med in (14, 20, 28):
        for drag in (0.15, 0.25):
            for g in (0.02, 0.04, 0.06):
                for hab in (0.03, 0.06):
                    for h0 in (0.0004, 0.0010):
                        H0 = h0; RATE["grind"] = g; RATE["drag"] = drag; HAB = hab
                        s, mean, _ = run(live, {}, n=300, med=med)
                        err = (s[60] - 84) ** 2 + (s[180] - 63) ** 2 + (s[300] - 39) ** 2 + 9 * (mean - 6.0) ** 2
                        if best is None or err < best[0]: best = (err, med, h0, g, drag, hab, s, mean)
    return best

FIXES = [
    ("F1  tutorial can't get stuck (reps count on the fallback machine; rep steps time out)", dict(no_stuck=True)),
    ("F2  no auto-move / dash while a window (MAX OUT) is open; blocked dash retries", dict(no_yank=True)),
    ("F3  Dex box goes on by itself after 3 s; REP hint at 2 s; first pick 15 -> 6 s", dict(dex_3s=True, hint_2s=True, pick_6s=True)),
    ("F4  intro skippable after 1 s (tap anywhere)", dict(intro_skip1=True)),
    ("F5  GS1 + GS2 READY stay quiet (no toast flood, no Dex box on READY); no 2 s Goal flash", dict(quiet_gs1=True, goal_flash_off=True)),
    ("F6  Benny -> beach in one move: 1 fade not 2, win card 3 s, free-roll chip after the beach steps", dict(short_chain=True)),
    ("F7  Growth Spurt 2 goal 24 -> 20 (FillSpurt2 43-59 -> 30-38 reps)", dict(gs2_20=True)),
    ("F8  no full-screen Starter Pack at GS2 (PopupsPerSession 0 + calm offers honoured)", dict(no_pack_popup=True)),
    ("F9  spread the GS2 aftermath (DAY 1, favourite, POSES, promise 25 s apart)", dict(space_gs2=True)),
    ("F10 gifts / 50% free roll shown, never silent", dict(visible_gifts=True)),
    ("F11 Growth Spurt 3 goal 31 -> 28 (91-104 -> 80-93 reps)", dict(gs3_28=True)),
    ("F12 spread the GS3 pile-up (AURAS / CREW / PUMP SHOP 45 s apart, paid cards after 2.5 min)", dict(space_gs3=True)),
]

if __name__ == "__main__":
    best = calibrate()
    err, MED, H0, g, drag, HAB, s, mean = best
    RATE["grind"] = g; RATE["drag"] = drag
    print(f"calibration on LIVE v1914: patience median {MED} s, leave rate {H0:.4f}/s, grind boredom {g}, watch drag {drag}, habituation {HAB}")
    print("  target 60 s 84% / 3 min 63% / 5 min 39% / mean (cap 15) ~6 min ->", f"{s[60]:.0f}% / {s[180]:.0f}% / {s[300]:.0f}% / {mean:.1f} min\n")
    hdr = f"{'version (cumulative)':92}" + "".join(f"{('%ds' % m) if m < 60 else ('%dm' % (m // 60)):>6}" for m in MARKS) + "   mean  dead"
    print(hdr)
    s, m, d = run(live, {}, med=MED); print(f"{'LIVE v1914 (calibration)':92}" + "".join(f"{s[k]:5.0f}%" for k in MARKS) + f"  {m:4.1f}m  {d:3.0f}s")
    s, m, d = run(current, {}, med=MED); print(f"{'A  CURRENT Studio build (4 Dec, unpublished)':92}" + "".join(f"{s[k]:5.0f}%" for k in MARKS) + f"  {m:4.1f}m  {d:3.0f}s")
    V = {}
    single = []
    for name, add in FIXES:
        V = dict(V, **add)
        s, m, d = run(current, V, med=MED)
        print(f"{name:92}" + "".join(f"{s[k]:5.0f}%" for k in MARKS) + f"  {m:4.1f}m  {d:3.0f}s")
    print("\neach fix ALONE on the current build (15-min stay / mean):")
    base, bm, _ = run(current, {}, med=MED)
    for name, add in FIXES:
        s, m, _ = run(current, add, med=MED)
        print(f"  {name[:60]:60} 3m {s[180] - base[180]:+4.0f}  5m {s[300] - base[300]:+4.0f}  10m {s[600] - base[600]:+4.0f}  15m {s[900] - base[900]:+4.0f}  mean {m - bm:+.2f} min")
    print("\nsensitivity (all fixes vs current), patience median:")
    for med in (7, 11, 16):
        a, am, _ = run(current, {}, med=med); z, zm, _ = run(current, V, med=med)
        print(f"  {med:2d} s: current 3m {a[180]:.0f}% 5m {a[300]:.0f}% 10m {a[600]:.0f}% 15m {a[900]:.0f}% ({am:.1f}m)   fixed 3m {z[180]:.0f}% 5m {z[300]:.0f}% 10m {z[600]:.0f}% 15m {z[900]:.0f}% ({zm:.1f}m)")
    print("busy servers (share of kids whose tutorial machine is taken): current vs F1")
    for busy in (0.02, 0.06, 0.12):
        a, _, _ = run(current, dict(busy=busy), med=MED); z, _, _ = run(current, dict(busy=busy, no_stuck=True), med=MED)
        print(f"  {busy:.2f}: 3 min {a[180]:.0f}% -> {z[180]:.0f}%")
