"""GYM ARC debate-kids sim, LATE GAME (30 Nov 2026). Same model as debatekids_gymarc_v1914.py (kids, rivals, vetoes).
Question: friends who have ALREADY played GYM ARC for 8+ hours (Alter 15, first star) argue over tonight's game.
Which late-game design removes their vetoes? Scores for our late game come from the code map
(side notes: late-game-map-from-code.md): the loop gives nothing new after Alter 15 + the first star (depth 5),
no live contest decided by strength except a 150-coin arm wrestle (pvp_thrill 5), the one visible number
(Strength) falls to 0 at a rebirth (show_off 6), nothing new to find (novelty 3).
The deltas per design are my estimates; the crowd-dependent designs are scored at today's crowd (2-15 players).
Run: python debatekids_lategame.py
"""
import random, statistics as st
from debatekids_gymarc_v1914 import GYMARC, run

LATE = dict(GYMARC, depth=5, pvp_thrill=5, show_off=6, novelty=3, first_min=7, fair_money=7, phone=6)

DESIGNS = {
    "A RANK LADDER: one TOTAL (squat+bench+deadlift) that never falls, 10 drawn ranks, a buff each, beside every name":
        dict(depth=+1, show_off=+2, pvp_thrill=+1, collect=+1, novelty=+1),
    "B LIFT-OFF EVENTS: every 10 min the whole server maxes out one lift, no weight cap, spam-push, podium":
        dict(pvp_thrill=+2, novelty=+2, depth=+1, social=+1),
    "C WEEKLY LEAGUES: divisions of 30 with promotion (needs a crowd; at 2-15 players the divisions are empty)":
        dict(depth=+1, pvp_thrill=+1, updates=+1),
    "D RIVAL DUELS: challenge any player to a head-to-head lift (needs a second strong player online)":
        dict(pvp_thrill=+2, social=+1, pvp_safe=-1),
}

def apply(base, *names):
    g = dict(base)
    for n in names:
        for k, v in DESIGNS[n].items(): g[k] = max(0, min(10, g[k] + v))
    return g

def robust(g, tries=60):
    rng = random.Random(9); ag = []
    for _ in range(tries):
        noisy = {k: max(0, min(10, v + rng.choice((-1, 0, 1)))) for k, v in g.items()}
        ag.append(run(noisy, n=1000, seed=rng.randrange(10**6))["agree"])
    return st.median(ag), min(ag)

def line(label, g):
    r = run(g); med, worst = robust(g)
    top = "; ".join(f"{k.split(':')[0]} {c}" for k, c in r["top"][:3]) or "none"
    print(f"{label[:60]:60} agree {r['agree']:4.0f}%  1st {r['first']:3.0f}%  +-1 median {med:3.0f}% worst {worst:3.0f}%  | {top}")

if __name__ == "__main__":
    # the launch push (crowd 4) is marketing; shown both ways so the design effect is not hidden by "it's dead"
    for crowd, lab in ((LATE["crowd"], "TODAY'S CROWD"), (4, "AFTER THE AD PUSH (crowd 4)")):
        base = dict(LATE, crowd=crowd); names = list(DESIGNS)
        print(f"\n== {lab}")
        line("late game today", base)
        for n in names: line("+ " + n, apply(base, n))
        line("+ A + B", apply(base, names[0], names[1]))
        line("+ A + C", apply(base, names[0], names[2]))
        line("+ A + D", apply(base, names[0], names[3]))
        line("+ B + D (no ladder)", apply(base, names[1], names[3]))
        line("+ A + B + C", apply(base, names[0], names[1], names[2]))
    assert apply(LATE, list(DESIGNS)[0])["depth"] == 6  # self-check: deltas apply once
