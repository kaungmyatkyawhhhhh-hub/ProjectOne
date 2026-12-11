"""GYM ARC batch 3 kid sims (10 Dec 2026, progress-bars worker for the founder).
Overstimulated-kid + impatient-kid on the WHOLE batch-3 set layered on batch 1+2:
gene rework (STARTER DNA after GS1 + the 2.5 s spin), perfect rep, needed muscle, PR attempt,
next small win, flex moment, daily quests all-3 = +1 roll.
Model, not a measurement: weights, reading speeds and frequencies are estimates from the
specs (Art/PerfectRep/README.md, flex-moment-plan.md, playtime STARTER DNA note, pr_sim2.py,
Gene rework design) and the live UIBus moment gate (MomentGap 1.5 s, set-start hold 2 s).
Kids are BLIND: only on-screen words count; reading time = words / speed + 0.5 s.
"""
import random, collections

DT = 0.1
T = 600.0

# ---------------------------------------------------------------- emitters
# name: (weight, seconds, region, key, words, sting, flashes, gated)
#   gated = waits on the moment gate (one at a time, 1.5 s gap, not in a set's first 2 s)
E = {
    # batch 1+2 (live after the one publish)
    "tutorial_guide": (1.0, 0, "centre_low", True, 6, False, 0, False),   # continuous in tutorial
    "grow_cutscene":  (2.0, 4.0, "full", True, 3, True, 1, True),         # "4'0\" -> 4'4\""
    "gs_banner":      (1.0, 2.5, "top", False, 4, False, 0, False),       # replaced by flex in batch 3
    "dna_toast":      (0.5, 3.0, "toast", False, 4, False, 0, False),
    "roll_card":      (1.5, 6.0, "right_card", True, 4, True, 0, True),   # FREE ROLL MiniOffer, 25/50/75%
    "milestone_toast":(0.5, 2.5, "toast", False, 3, False, 0, False),
    "new_pr_word":    (0.5, 2.0, "machine", False, 2, False, 0, False),
    "rank_up":        (1.5, 3.5, "top", True, 5, True, 0, True),          # LiftRankUp card
    "like_prompt":    (2.0, 5.0, "full", False, 8, False, 0, True),
    "quest_toast":    (0.5, 3.0, "toast", False, 5, True, 0, False),
    "quest_claim":    (0.5, 2.5, "toast", False, 4, False, 0, False),
    "blizzard_warn":  (0.5, 15.0, "corner", False, 3, False, 0, False),
    "blizzard_start": (1.0, 4.0, "top", True, 4, True, 1, True),
    "alter_card":     (2.0, 8.0, "full", True, 8, True, 1, True),
    "login_streak":   (2.0, 8.0, "full", True, 10, True, 0, True),
    "buddy_toast":    (0.5, 3.0, "toast", False, 6, False, 0, False),
    "gain_pop":       (0.25, 0.8, "machine", False, 0, False, 0, False),
    # batch 3
    "flex":           (1.0, 1.6, "full", False, 0, False, 0, True),        # no words, any tap skips
    "starter_line":   (1.0, 2.4, "top", True, 5, True, 0, True),           # "STARTER DNA! 5 free rolls"
    "genetics_open":  (2.0, 0.0, "full", True, 6, False, 0, True),         # seconds = the kid's rolling time
    "gene_spin":      (0.0, 2.5, "full", True, 2, True, 0, False),         # inside the screen; flashes counted per version
    "perfect_glow":   (0.5, 0.8, "body", False, 0, False, 0, False),
    "perfect_pop":    (0.5, 0.7, "machine", False, 1, True, 0, False),
    "needed_marker":  (0.0, 0, "world", False, 2, False, 0, False),        # static, not a popup
    "pr_attempt":     (1.5, 5.0, "machine", True, 4, True, 1, False),      # banner + tap meter + floor crack
    "small_win":      (0.0, 0, "next_card", False, 6, False, 0, False),    # text swap in the NEXT card
    "allquests_roll": (0.5, 3.0, "toast", True, 4, True, 0, False),        # "+1 ROLL" for all 3
}
CONTROLS = {"machine"}  # a tap-to-fill meter over the rep area = on the button the kid needs


def ver(**kw):
    base = dict(batch3=False, pr_gated=False, pr_merge_rank=False, perfect_in_pr=True, allq_card=True,
                starter_forced=True, spin_fast=False, pr_cap=False, spin_flash=True, needed_in_tut=True,
                pr_early=True)
    base.update(kw)
    return base

VERSIONS = [
    ("V0 batch 1+2 only (baseline)", ver()),
    ("V1 + batch 3 as specced", ver(batch3=True)),
    ("V2 + PR attempt is one beat: through the gate, RANK UP folds into its result, no perfect window during it",
     ver(batch3=True, pr_gated=True, pr_merge_rank=True, perfect_in_pr=False)),
    ("V3 + all-3 quests roll = '+1 ROLL' on the claim line, no FREE ROLL card for it",
     ver(batch3=True, pr_gated=True, pr_merge_rank=True, perfect_in_pr=False, allq_card=False)),
    ("V4 + gene spin: names change on a steady backdrop (no colour flashes), spins 2-5 at 1.0 s, tap skips",
     ver(batch3=True, pr_gated=True, pr_merge_rank=True, perfect_in_pr=False, allq_card=False, spin_fast=True, spin_flash=False)),
    ("V5 + PR attempt: never in the first 3 min, at most 1 per 3 min, only a new plate TIER",
     ver(batch3=True, pr_gated=True, pr_merge_rank=True, perfect_in_pr=False, allq_card=False, spin_fast=True, spin_flash=False,
         pr_cap=True, pr_early=False)),
    ("V6 + needed-muscle marker/glow off in the tutorial (the guide arrow owns it)",
     ver(batch3=True, pr_gated=True, pr_merge_rank=True, perfect_in_pr=False, allq_card=False, spin_fast=True, spin_flash=False,
         pr_cap=True, pr_early=False, needed_in_tut=False)),
    ("V7 + STARTER DNA line 4 s (was 2.4 s: 5 words, a 7-year-old needs ~3.8 s)",
     ver(batch3=True, pr_gated=True, pr_merge_rank=True, perfect_in_pr=False, allq_card=False, spin_fast=True, spin_flash=False,
         pr_cap=True, pr_early=False, needed_in_tut=False, starter_long=True)),
    ("V8 + RANK UP folds into EVERY new PR (one line: NEW PR! 135 LB - RANK 12), not a 3.5 s card",
     ver(batch3=True, pr_gated=True, pr_merge_rank=True, perfect_in_pr=False, allq_card=False, spin_fast=True, spin_flash=False,
         pr_cap=True, pr_early=False, needed_in_tut=False, starter_long=True, rank_fold_all=True)),
    ("V9 + no PERFECT window for 2 s after a NEW PR (the word owns the machine readout)",
     ver(batch3=True, pr_gated=True, pr_merge_rank=True, perfect_in_pr=False, allq_card=False, spin_fast=True, spin_flash=False,
         pr_cap=True, pr_early=False, needed_in_tut=False, starter_long=True, rank_fold_all=True, no_perfect_on_pr=True)),
]

# ---------------------------------------------------------------- the kid's 10 minutes
def timeline(scene, v, rng):
    """returns (requests, lifting) requests = list of (t, name, dur_override)."""
    req = []
    lifting = [False] * int(T / DT)
    setstart = []
    t = 5.0 if scene == "early" else 0.0
    reps_since_perfect, next_perfect = 0, rng.randint(6, 10)
    rep_len = rng.uniform(1.4, 1.9)
    while t < T:  # sets of 8-14 reps, walks of 6-25 s
        n = rng.randint(8, 14)
        setstart.append(t)
        for r in range(n):
            if t >= T: break
            for k in range(int(t / DT), min(int((t + rep_len) / DT), len(lifting))):
                lifting[k] = True
            req.append((t + rep_len * 0.9, "gain_pop", None))
            tut = scene == "early" and t < 180
            if v["batch3"] and not tut:
                reps_since_perfect += 1
                if reps_since_perfect >= next_perfect:
                    reps_since_perfect, next_perfect = 0, rng.randint(6, 10)
                    req.append((t + rep_len * 0.95, "PERFECT_WINDOW", None))
            t += rep_len
        t += rng.uniform(6, 25)
    # milestones by scene
    if scene == "early":
        for x in range(0, 180, 1): pass
        req.append((0.0, "login_streak", None))
        gs = [rng.uniform(100, 130), rng.uniform(195, 230), rng.uniform(400, 440), rng.uniform(560, 600)]
        for i, g in enumerate(gs):
            req.append((g, "GROW", i + 1))
            for q in (0.25, 0.5, 0.75):  # roll heartbeat steps between spurts
                nxt = gs[i + 1] if i + 1 < len(gs) else g + 150
                req.append((g + (nxt - g) * q, "roll_card", None))
                req.append((g + (nxt - g) * q, "milestone_toast", None))
        pr_times = sorted(rng.uniform(60, 600) for _ in range(rng.randint(4, 6)))
        req.append((rng.uniform(300, 420), "quest_toast", None))
        req.append((rng.uniform(420, 560), "quest_toast", None))
        if rng.random() < 0.15: req.append((rng.uniform(200, 600), "buddy_toast", None))
        if rng.random() < 0.5: req.append((rng.uniform(240, 600), "BLIZZARD", None))
        if v["batch3"]:
            req.append((max(gs[1], 200) + rng.uniform(5, 40), "STARTER", None))  # first calm after the chapter
    else:
        alters = [rng.uniform(60, 200), rng.uniform(320, 470)]
        for a in alters:
            req.append((a, "ALTER", None))
        for q in range(3):
            req.append((rng.uniform(0, 600), "roll_card", None))
        pr_times = sorted(rng.uniform(0, 600) for _ in range(rng.randint(2, 3)))
        qs = sorted(rng.uniform(0, 600) for _ in range(3))
        for i, q in enumerate(qs):
            req.append((q, "quest_toast", None))
            req.append((q + rng.uniform(2, 20), "quest_claim", None))
            if i == 2 and v["batch3"]:
                req.append((q + rng.uniform(2, 20) + 0.1, "ALLQ", None))
        req.append((rng.uniform(100, 500), "BLIZZARD", None))
        if rng.random() < 0.3: req.append((rng.uniform(0, 600), "buddy_toast", None))
    # PR events (a new heaviest weight); rank up comes from the same lift
    last_pr = -999
    for p in pr_times:
        if v["batch3"]:
            if v["pr_cap"] and (p - last_pr < 180 or rng.random() < 0.35):  # not a new tier: plain NEW PR word
                req.append((p, "new_pr_word", None)); req.append((p, "RANK_PLAIN", None)); continue
            if not v["pr_early"] and scene == "early" and p < 180:
                req.append((p, "new_pr_word", None)); req.append((p, "RANK_PLAIN", None)); continue
            req.append((p, "PR_ATTEMPT", None)); last_pr = p
        else:
            req.append((p, "new_pr_word", None))
            req.append((p, "rank_up", None))
        req.append((p + 12, "like_prompt_once", None))
    return sorted(req, key=lambda r: r[0]), lifting, setstart


def run_kid(scene, v, rng):
    age = rng.choice([6, 7, 7, 8, 8, 9, 9, 10, 11, 12])
    slots = 2 if age <= 6 else 3 if age <= 9 else 3.5
    speed = (1.2 if age <= 6 else 1.5 if age <= 7 else 2.0 if age <= 9 else 3.0) * rng.uniform(0.8, 1.2)
    patience = rng.uniform(5, 16) * (0.8 if age <= 7 else 1.0)  # s of an un-asked block before "ugh"
    req, lifting, setstart = timeline(scene, v, rng)
    shown = []   # (start, end, name)
    gate_free_at = 0.0
    like_done = False
    pr_until = -1
    blocked_wait = 0.0  # un-asked seconds the kid couldn't play
    blocks = []
    annoyed = 0
    gene_flash_times = []

    def gate(t, dur):
        nonlocal gate_free_at
        start = max(t, gate_free_at)
        for s in setstart:  # not in a set's first 2 s (own actions excepted, handled by caller)
            if s <= start < s + 2: start = s + 2
        gate_free_at = start + dur + 1.5
        return start

    def show(t, name, dur=None, gated=None):
        w, d, reg, key, words, sting, fl, g = E[name]
        d = d if dur is None else dur
        if gated is None: gated = g
        st = gate(t, d) if gated else t
        shown.append((st, st + d, name))
        return st, st + d

    for t, name, extra in req:
        if t >= T: continue
        if name == "PERFECT_WINDOW":
            busy = any(s <= t < e and E[n][7] for s, e, n in shown) or (not v["perfect_in_pr"] and t < pr_until) or t < gate_free_at - 1.5
            if busy and v["batch3"]: continue
            if rng.random() < 0.55:  # the kid hits it
                show(t, "perfect_glow"); show(t + 0.1, "perfect_pop")
            else:
                show(t, "perfect_glow")
            continue
        if name == "GROW":
            s, e = show(t, "grow_cutscene")
            blocked_wait += 4.0; blocks.append(4.0)
            if v["batch3"]:
                s2, e2 = show(e + 0.5, "flex", 1.6 if rng.random() > 0.4 else 0.6, gated=False)  # 40% tap-skip
                gate_free_at = max(gate_free_at, e2 + 1.5)  # FlexMoment is in UIBus's moment list
                blocked_wait += e2 - s2; blocks[-1] += e2 - s2
            else:
                show(e, "gs_banner")
            show(e + 2.0, "dna_toast")
            continue
        if name == "ALTER":
            s, e = show(t, "alter_card")
            blocked_wait += 8.0; blocks.append(8.0)
            if v["batch3"]:
                s2, e2 = show(e + 0.5, "flex", 1.6 if rng.random() > 0.4 else 0.6, gated=False)
                gate_free_at = max(gate_free_at, e2 + 1.5)
                blocked_wait += e2 - s2; blocks[-1] += e2 - s2
            continue
        if name == "STARTER":
            s, e = show(t, "starter_line", 4.0 if v.get("starter_long") else None)
            spins = 5
            first = 2.5
            rest = 1.0 if v["spin_fast"] else 2.5
            roll_time = first + rest * (spins - 1) + spins * 1.2  # tap ROLL + read the gene name
            if v["spin_fast"] and rng.random() < 0.5: roll_time -= 2.0  # taps skip
            s2, e2 = show(e, "genetics_open", roll_time, gated=False)
            gate_free_at = max(gate_free_at, e2 + 1.5)  # a window is open: popups and the like ask wait
            tt = s2
            for i in range(spins):
                d = first if i == 0 else rest
                shown.append((tt, tt + d, "gene_spin"))
                if v["spin_flash"]:
                    # names flash in rarity colours: ~8 names in 2.5 s, each a colour change of the backdrop
                    n = 8 if d >= 2.5 else 4
                    for k in range(n): gene_flash_times.append(tt + d * k / n)
                tt += d + 1.2
            if v["starter_forced"]:
                if rng.random() >= 0.6:  # 60% of kids WANT the rolls (fun); the rest wanted to lift
                    blocked_wait += roll_time; blocks.append(roll_time)
            continue
        if name == "PR_ATTEMPT":
            if v["pr_gated"]:
                s, e = show(t, "pr_attempt", gated=False)  # own action: never waits, but takes the gate
                gate_free_at = max(gate_free_at, e + 1.5)
            else:
                s, e = show(t, "pr_attempt")
            pr_until = e
            show(e, "new_pr_word")
            if v["pr_merge_rank"]:
                pass  # the rank line sits inside the PR result ("NEW PR! 135 LB · RANK 12")
            else:
                show(t + 0.2, "rank_up", gated=False)  # same lift fires LiftRankUp at once
            continue
        if name == "BLIZZARD":
            show(t - 15, "blizzard_warn"); show(t, "blizzard_start")
            continue
        if name == "ALLQ":
            show(t, "allquests_roll", None if v["allq_card"] else 4.0)
            if v["allq_card"]:
                show(t, "roll_card")
            continue
        if name == "RANK_PLAIN":
            if not v.get("rank_fold_all"): show(t, "rank_up")
            pr_until = max(pr_until, t + 2.0) if v.get("no_perfect_on_pr") else pr_until
            continue
        if name == "like_prompt_once":
            if not like_done:
                like_done = True
                st, en = show(t, "like_prompt")
            continue
        show(t, name)

    # tutorial guide (continuous) + needed marker in tutorial
    if scene == "early":
        shown.append((0, 180, "tutorial_guide"))
        if v["batch3"] and v["needed_in_tut"]:
            shown.append((100, 180, "needed_marker_tut"))

    # ---- score on a 0.1 s grid
    n = int(T / DT)
    load = [0.0] * n
    regions = [collections.defaultdict(list) for _ in range(n)]
    for s, e, name in shown:
        base = name if name in E else "needed_marker"
        w = E[base][0] if name != "needed_marker_tut" else 0.75  # a 2nd pointer competing with the guide arrow
        reg = E[base][2]
        for k in range(max(0, int(s / DT)), min(n, int(e / DT))):
            load[k] += w
            regions[k][reg].append(name)
    over = 0.0; run_ = 0
    over_k = [False] * n
    for k in range(n):
        if load[k] > slots:
            run_ += 1
        else:
            if run_ * DT >= 0.5:
                over += run_ * DT
                for j in range(k - run_, k): over_k[j] = True
            run_ = 0
    if run_ * DT >= 0.5:
        over += run_ * DT
        for j in range(n - run_, n): over_k[j] = True
    collisions = collections.Counter()
    seen_pair = set()
    for k in range(n):
        for reg, names in regions[k].items():
            u = sorted(set(x for x in names if x not in ("gain_pop", "tutorial_guide")))
            if "genetics_open" in u and "gene_spin" in u: u.remove("gene_spin")
            if len(u) >= 2 and reg not in ("toast",):
                for i in range(len(u)):
                    for j in range(i + 1, len(u)):
                        p = (u[i], u[j], int(k * DT / 3))
                        if p not in seen_pair:
                            seen_pair.add(p); collisions[u[i] + " x " + u[j]] += 1
        if "pr_attempt" in sum(regions[k].values(), []) and any(x in ("perfect_glow", "perfect_pop") for x in regions[k]["machine"] + regions[k]["body"]):
            p = ("prtap", int(k * DT / 3))
            if p not in seen_pair:
                seen_pair.add(p); collisions["pr_attempt meter x perfect window (two tap rules)"] += 1
    missed = collections.Counter(); keys = collections.Counter()
    for s, e, name in shown:
        if name not in E or not E[name][3]: continue
        if name == "gene_spin": continue
        keys[name] += 1
        words = E[name][4]
        need = words / speed + 0.5
        k0, k1 = max(0, int(s / DT)), min(n - 1, int(e / DT))
        if k1 <= k0: continue
        calm = sum(1 for k in range(k0, k1 + 1) if not over_k[k]) * DT
        reg = E[name][2]
        def others(k):
            o = set(regions[k][reg]) - {name, "gain_pop", "tutorial_guide"}
            if name == "genetics_open": o.discard("gene_spin")
            return o
        covered = reg != "toast" and any(others(k) for k in range(k0, min(k1, k0 + int(need / DT))))
        if (e - s) < need or calm < need or covered:
            missed[name] += 1
    stings = sorted(s for s, e, name in shown if name in E and E[name][5])
    noise = sum(1 for i in range(len(stings)) if i + 3 < len(stings) and stings[i + 3] - stings[i] <= 2.0)
    flashes = sorted([s for s, e, name in shown if name in E and E[name][6] > 0] + gene_flash_times)
    flash_fail = any(i + 3 < len(flashes) and flashes[i + 3] - flashes[i] <= 1.0 for i in range(len(flashes)))
    annoyed = sum(1 for b in blocks if b > patience)
    news = sorted(s for s, e, nm in shown if nm not in ("gain_pop", "tutorial_guide", "needed_marker_tut", "perfect_glow", "blizzard_warn"))
    news = [x for x in news if 0 <= x <= T]
    gaps = [b - a for a, b in zip([0.0] + news, news + [T])]
    dead = max(gaps) if gaps else T
    return dict(age=age, over=over, missed=missed, keys=keys, coll=collisions, noise=noise, flash=flash_fail,
                blocked=blocked_wait, annoyed=annoyed, dead=dead)


def _job(args):
    scene, v, N, seed = args
    rng = random.Random(seed)
    return [run_kid(scene, v, rng) for _ in range(N)]


def summarise(label, v, N=2000, seed=11, pool=None):
    out = {}
    for scene in ("early", "mid"):
        chunks = [(scene, v, N // 8, seed * 100 + i) for i in range(8)]
        res = sum(pool.map(_job, chunks), [])
        over = sum(r["over"] for r in res) / N
        m = collections.Counter(); k = collections.Counter(); m7 = collections.Counter(); k7 = collections.Counter()
        coll = collections.Counter()
        for r in res:
            m.update(r["missed"]); k.update(r["keys"]); coll.update(r["coll"])
            if r["age"] <= 7: m7.update(r["missed"]); k7.update(r["keys"])
        out[scene] = dict(over=over, miss=sum(m.values()) / max(1, sum(k.values())),
                          miss7=sum(m7.values()) / max(1, sum(k7.values())),
                          per={x: (m[x] / k[x]) for x in k}, per7={x: (m7[x] / max(1, k7[x])) for x in k7},
                          coll=coll.most_common(6), noise=sum(r["noise"] for r in res) / N,
                          flash=sum(r["flash"] for r in res) / N, blocked=sum(r["blocked"] for r in res) / N,
                          annoyed=sum(r["annoyed"] for r in res) / N,
                          dead=sum(r["dead"] for r in res) / N, dead60=sum(1 for r in res if r["dead"] > 60) / N)
    return out


if __name__ == "__main__":
    import multiprocessing as mp
    rows = []
    with mp.Pool() as pool:
        for label, v in VERSIONS:
            rows.append((label, summarise(label, v, pool=pool)))
            print("done", label[:40], flush=True)
    print("version | scene | overload s/10min | KEY missed all | KEY missed age<=7 | noise bursts | flash-fail kids | un-asked block s | blocks > patience /kid | longest gap s | kids with a >60 s gap")
    for label, o in rows:
        for sc in ("early", "mid"):
            x = o[sc]
            print(f"{label[:60]:60s} | {sc:5s} | {x['over']:5.1f} | {x['miss']*100:5.1f}% | {x['miss7']*100:5.1f}% | {x['noise']:4.2f} | {x['flash']*100:5.1f}% | {x['blocked']:5.1f} | {x['annoyed']:4.2f} | {x['dead']:5.1f} | {x['dead60']*100:4.1f}%")
    for label, o in rows:
        print("\n==", label)
        for sc in ("early", "mid"):
            x = o[sc]
            worst = sorted(x["per7"].items(), key=lambda kv: -kv[1])[:6]
            print(f"  {sc}: missed (age<=7) by KEY:", ", ".join(f"{a} {b*100:.0f}%" for a, b in worst))
            print(f"  {sc}: top collisions /2000 kids:", "; ".join(f"{a} {b}" for a, b in x["coll"]))
