"""GYM ARC SET SUMMARY: overstimulated-kid sim on the set-end flow (10 Dec 2026, progress-bars).
Every set end (10 reps) in the live build already fires: the set line beside REP ("+12 CHEST · +1 cm taller", 1.5 s),
a sting (80%), chalk + steam puff, sometimes the trainer's cheer bubble. Around it: the NEW PERSONAL RECORD banner (top,
2.6 s) + NEW PR word, a perfect-rep pop, the PR attempt moment, gated popups (roll card, grow, AutoRep offer after the
break). Versions:
  V0 live: the one line.
  V1 naive card: 3 lines (SET DONE · 10 REPS / +12 CHEST · +1 cm / NEW PR! 135 LB), 2.0 s, shown always.
  V2 smallest: kit panel, gains line FIRST and big, 2nd line small, PR line only when the PR banner is not up (never the
     same value twice), 2.4 s + fade; only if UIBus.MomentFree (else nothing new: the moment is the bigger news);
     it takes the moment 3 s (gated popups wait); off in the tutorial; under Auto Train the old one line.
Kids blind: what counts is reading the GAINS line (the reward) in time. Model, not a measurement.
"""
import random

DT = 0.05


def run(version, n=20000, seed=5):
    rng = random.Random(seed)
    over = 0.0; read_ok = 0; shown_sets = 0; twice = 0; on_moment = 0; pr_lines = 0; pr_read = 0; pr_sets = 0
    for _ in range(n):
        age = rng.choice([6, 7, 7, 8, 8, 9, 9, 10, 11, 12])
        slots = 2 if age <= 6 else 3 if age <= 9 else 3.5
        speed = (1.2 if age <= 6 else 1.5 if age <= 7 else 2.0 if age <= 9 else 3.0) * rng.uniform(0.8, 1.2)
        el = []  # (start, end, weight, name)
        el.append((0, 0.3, 1.0, "steam/chalk"))
        el.append((0, 0.8, 0.5, "sting"))
        if rng.random() < 0.6: el.append((0.3, 2.3, 0.5, "trainer cheer"))
        pr = rng.random() < 0.18
        banner = pr and rng.random() < 0.7  # the banner shows (else: 20 s cap / top busy / spurt ready)
        if pr: pr_sets += 1
        if banner:
            b0 = rng.uniform(-1.5, 0.4)  # the PR rep was earlier in the set or the last one
            el.append((b0, b0 + 2.6, 1.0, "PR banner")); el.append((b0, b0 + 2.0, 0.5, "NEW PR word"))
        if rng.random() < 0.10: el.append((0.0, 0.7, 0.5, "perfect pop"))
        moment = None
        r = rng.random()
        if r < 0.03: moment = (rng.uniform(-2, 0.5), 5.0, 1.5, "PR attempt")
        elif r < 0.08: moment = (rng.uniform(-1, 1.5), 4.0, 2.0, "grow / roll card")
        if moment:
            el.append((moment[0], moment[0] + moment[1], moment[2], moment[3]))
        free = moment is None or not (moment[0] - 1.5 <= 0.35 <= moment[0] + moment[1] + 1.5)
        # the set-end piece
        if version == "V0":
            piece = (0, 1.5, 0.5, "set line"); gain_words, lead_words = 3, 0
        elif version == "V1":
            piece = (0, 2.0, 1.0, "summary card"); gain_words, lead_words = 4, 4  # line 1 "SET DONE · 10 REPS" read first
        else:
            piece = (0.35, 2.75 + 0.6, 1.0, "summary card") if free else None; gain_words, lead_words = 2, 0
        pr_line = False
        if version == "V1" and pr:
            pr_line = True
        if version == "V2" and pr and piece:
            banner_up = banner and (b0 <= 0.35 <= b0 + 2.6)
            pr_line = not banner_up
        if piece:
            el.append(piece); shown_sets += 1
            if moment and moment[0] <= piece[1] and piece[0] <= moment[0] + moment[1]: on_moment += 1
            if pr_line:
                pr_lines += 1
                if banner and (b0 <= piece[1] and piece[0] <= b0 + 2.6): twice += 1
        # overload
        t = -2.0; run_ = 0.0; o = 0.0
        while t < 6:
            w = sum(x[2] for x in el if x[0] <= t < x[1])
            if w > slots: run_ += DT
            else:
                if run_ >= 0.5: o += run_
                run_ = 0
            t += DT
        if run_ >= 0.5: o += run_
        over += o
        # did the kid read the gains? needs (lead + gain words)/speed + 0.5 s inside the piece, and not under overload
        if piece:
            need = (lead_words + gain_words) / speed + 0.5
            calm = 0.0; t = piece[0]
            while t < piece[1] - (0.6 if version == "V2" else 0):
                w = sum(x[2] for x in el if x[0] <= t < x[1])
                if w <= slots: calm += DT
                t += DT
            if calm >= need: read_ok += 1
            if pr_line:
                needp = (lead_words + gain_words + 3) / speed + 0.5
                if calm >= needp: pr_read += 1
    return dict(over=over / n * 100, shown=shown_sets / n, read=read_ok / n, twice=twice / n * 100, on_moment=on_moment / n * 100,
                pr_line_rate=pr_lines / max(1, pr_sets), pr_read=pr_read / max(1, pr_lines))


if __name__ == "__main__":
    print("version | overload s per 100 set ends | sets with the piece | gains line read | PR shown twice per 100 sets | piece on a moment per 100 sets | PR sets with a PR line | PR line read")
    for v in ("V0", "V1", "V2"):
        r = run(v)
        print(f"{v} | {r['over']:5.1f} | {r['shown']*100:4.0f}% | {r['read']*100:4.0f}% | {r['twice']:4.1f} | {r['on_moment']:4.1f} | {r['pr_line_rate']*100:4.0f}% | {r['pr_read']*100:4.0f}%")
