"""Fix a Bot - overstimulated-kid sim (14 Dec 2026), shop phase, 10 minutes.
Live HUD emitters (RepairWorkOrder LocalScript, Phone, GuideArrow, AimInteraction):
  goal pill, rival line, big-job line, input hint (under the pill), guide arrow + verb, hover label,
  +$ pop (centre-high, 1.5 s, chime), centre pop (passedPop: rival pass / NEW CUSTOMER / BIG JOB DONE, 1.8 s, chime),
  phone message (corner, 6 s).
Weights per the method: card 1.5, banner 1, toast/line 0.5, sting 0.5. Estimates, not measurements.
"""
import random, statistics as st

def run(v, age, rng):
    slots = 3 if age < 10 else 3.5
    wps = 1.5 if age < 9 else (2.2 if age < 10 else 3.0)
    T = 600; dt = 0.25
    ev = []  # (t, kind)
    t = rng.uniform(5, 15); fixes = 0; earned = 1400; ranks = [2500, 6000]
    while t < T:
        fixes += 1; earned += 40
        ev.append((t, "fix"))
        if fixes % 3 == 0: ev.append((t, "newcust"))
        if ranks and earned >= ranks[0]: ranks.pop(0); ev.append((t, "rank"))
        t += rng.uniform(18, 35)
    # big jobs: 2 min then 4 min; hiccup at 55% elapsed; kid collects 10-40 s after done
    t = 40
    for length in (120, 240):
        ev.append((t, "bigstart")); ev.append((t + length * 0.55, "hiccup"))
        done = t + length * 0.55 + rng.uniform(3, 12) + length * 0.45
        ev.append((done, "bigdone"))
        col = done + rng.uniform(10, 40); ev.append((col, "collect"))
        t = col + rng.uniform(5, 20)
    ev.sort()
    shown = []  # (start, end, region, weight, key, words, name)
    pop_free = 0.0
    def pop(t0, words, name, key=True):
        nonlocal pop_free
        dur = 1.8
        if v >= 1:  # queue + minimum reading time (7-year-old pace)
            t0 = max(t0, pop_free); dur = max(1.8, words / 1.5 + 0.5)
            pop_free = t0 + dur
        shown.append((t0, t0 + dur, "centre", 1.5, key, words, name))
    big_running = []
    for t0, k in ev:
        if k == "fix":
            if v >= 2:  # small payouts: smaller, shorter pop; centre pops wait for it
                shown.append((t0, t0 + 1.0, "centrehigh", 0.5, False, 1, "+$40")); pop_free = max(pop_free, t0 + 1.0)
            else:
                shown.append((t0, t0 + 1.5, "centrehigh", 1, False, 1, "+$40"))
        elif k == "newcust": pop(t0, 4, "NEW CUSTOMER")
        elif k == "rank": pop(t0, 3, "You passed X")
        elif k == "bigstart": big_running.append(t0)
        elif k == "bigdone":
            shown.append((t0, t0 + 6, "corner", 1, True, 8, "phone: big job done"))
        elif k == "collect":
            shown.append((t0, t0 + 1.5, "centrehigh", 1, False, 1, "+$300"))
            if v >= 1: pop(t0, 3, "BIG JOB DONE!", key=False)  # no second $ amount
            else: pop(t0, 5, "BIG JOB DONE: +$300!")
    # persistent lines: pill, rival, big line (v0: whole run; v1: only news moments), arrow, hover half the time
    base = 0.5 + 0.5 + 0.5 + 0.5
    over = 0.0; missed = 0; keys = 0; coll = 0
    bigline_on = lambda t: any(s <= t for s in big_running)
    def bigline(t):
        if v == 0: return bigline_on(t)
        return any(0 <= t - s < 20 for s in big_running) or any(n.startswith("phone") and a <= t < b for a, b, _, _, _, _, n in shown)
    run_over = 0.0
    t = 0.0
    while t < T:
        hover = (int(t / 3) % 2 == 0)
        w = base + (0.5 if hover else 0) + (0.5 if bigline(t) else 0)
        if hover and bigline(t) and v == 0: coll_now = True  # input hint sits on the big-job line
        else: coll_now = False
        w += sum(s[3] for s in shown if s[0] <= t < s[1])
        run_over = run_over + dt if w > slots else 0.0
        if run_over >= 0.5: over += dt
        if coll_now: coll += dt
        t += dt
    for a, b, reg, wt, key, words, name in shown:
        if not key: continue
        keys += 1
        clash = any(o is not s and o[2] == reg and o[0] < b and a < o[1] for o in shown for s in [(a, b, reg, wt, key, words, name)] if o[6] != name or o[0] != a)
        short = (b - a) < words / wps + 0.5 - 1e-6
        if clash or short: missed += 1
    return over, missed / max(1, keys), coll

for v, label in ((0, "live v64"), (1, "+queue"), (2, "+small $")):
    rng = random.Random(7)
    for age in (7, 10):
        r = [run(v, age, rng) for _ in range(300)]
        print(f"{label:9s} age {age}: overload {st.mean(x[0] for x in r):5.1f} s/10min  "
              f"KEY missed {100*st.mean(x[1] for x in r):4.0f}%  hint-on-line collision {st.mean(x[2] for x in r):5.1f} s")
