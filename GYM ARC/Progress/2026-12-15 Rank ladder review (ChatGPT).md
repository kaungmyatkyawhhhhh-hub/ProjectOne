# Rank ladder review (ChatGPT, unbiased), 15 Dec 2026
The owner said "isnt this rank requirement jump so high" and asked ChatGPT to review all the ranks. Owner rule on secret ranks: they are normal lift-total ranks ABOVE all 16 normal ranks, shown as SECRET, and each is revealed once you're progressing from the rank right below it.
Chat: https://chatgpt.com/c/6b20ae43-b2f4-83ec-b353-4d568c1ab4f4

**Problem with today's ladder:** past 4,659 lb (the heaviest plates today) totals only rise through small bonuses, so ranks 12–16 crawl (5,200 → 8,700 took ~40 → 250 h). The new heavy bars and plates fix that, but the thresholds need to stretch to match.

## Proposed ladder (keep all 20)
| # | Rank | Total lb | Gap | Target cumulative time |
|---|---|---|---|---|
| 1 | UNTRAINED | 0 | | start |
| 2 | BEGINNER | 250 | +250 | 4 min |
| 3 | REGULAR | 505 | +255 | 10 min |
| 4 | GYM RAT | 755 | +250 | 25 min |
| 5 | LIFTER | 1,225 | +470 | 50 min |
| 6 | HEAVY HITTER | 1,785 | +560 | 1h45 |
| 7 | POWERHOUSE | 2,345 | +560 | 3h30 |
| 8 | JUGGERNAUT | 3,250 | +905 (39%) | 6 h |
| 9 | IRON BEAST | 4,950 | +1,700 (52%) | 10 h |
| 10 | BAR BENDER | 7,650 | +2,700 (55%) | 16 h |
| 11 | GOLIATH | 11,500 | +3,850 (50%) | 24 h |
| 12 | WORLD BREAKER | 17,500 | +6,000 (52%) | 36 h |
| 13 | LEVIATHAN | 27,000 | +9,500 (54%) | 54 h |
| 14 | GYM GOD | 41,300 | +14,300 (53%) | 80 h |
| 15 | GODSLAYER | 64,200 | +22,900 (55%) | 120 h |
| 16 | THE UNKILLABLE | 100,000 | +35,800 (56%) | 180 h |
| 17 | SECRET: BLOODIRON | 138,000 | +38,000 (38%) | 240 h |
| 18 | SECRET: GRAVEBORN | 180,000 | +42,000 (30%) | 305 h |
| 19 | SECRET: HOLLOW KING | 230,000 | +50,000 (28%) | 380 h |
| 20 | SECRET: THE NAMELESS | 290,000 | +60,000 (26%) | 470 h (about 16 months at 1 h/day) |

**Why:**
- 4 promotions in the first 50 min, then each step about 1.5× longer than the last, with the total about 1.5× per rank from JUGGERNAUT up.
- Secret ranks grow more gently in time (+60, 65, 75, 90 h); following the 1.5× curve would put THE NAMELESS at 911 h.
- Reach POWERHOUSE before the first excitement fades.

**Fill the gaps:** a PR chance every 5–15 min, a milestone every 15–30 min, and a bigger unlock (gear, physique change, arm-wrestle boss) every 2–6 h. Never fill gaps with forced chores or more tapping.

**Calibrate before release:** the totals are provisional until the new bars and plates and the real gains rates exist. Players keep ranks they've already earned (rank-by-id save, `LiftRanks.SeenOf`).

## Applied, calibrated (15 Dec, v3986)
Owner: "yes apply the new rank totals". Calibrated against the real game before applying:
- **Ceiling:** the heavy plates (v3981, PlateTiers tiers 9-13) top out at about 47,000 lb (S+B+D, every plate on the JUGGERNAUT bar). ChatGPT's 64,200 / 100,000 can't be reached.
- **Time:** the pacing sim (`Calc/plate_gate_total_exp.py` run to 250 h) puts the shown total EXP at 8M ≈ 32 h, 10M ≈ 48 h, 12.5M ≈ 70 h, 15.6M ≈ 100 h, 19.5M ≈ 150 h. So the lifting session's TotalGate already opens tiers 9-13 on the hour targets. No gate change needed. Caveat: the sim leaves out the heavy plates' extra EXP per rep, so real times may run shorter.
- **Ranks 1-11 unchanged** (0 … GOLIATH 4,659): their old live-measured hours fit the early game.

| Rank | Old | New | ~Hours |
|---|---|---|---|
| WORLD BREAKER | 5,200 | 6,500 | 36 (300 LB plates) |
| LEVIATHAN | 5,800 | 10,500 | 54 (400 LB) |
| GYM GOD | 6,600 | 17,000 | 80 (500 LB) |
| GODSLAYER | 7,600 | 27,500 | 120 (750 LB) |
| THE UNKILLABLE | 8,700 | 45,000 | 180 (1,000 LB) |
| secret BLOODIRON / GRAVEBORN / HOLLOW KING / THE NAMELESS | 138K / 180K / 230K / 290K | 62K / 81K / 104K / 130K | need the LV5-7 bars and more plate tiers |

Earned ranks are kept (LiftRankService uses the higher of the saved rank and the total's rank), so there are no drops and no false rank-ups. Backup: `ServerStorage.SecretRanks_Before15Dec.LiftRanks_BeforeTotals`.

## Re-scaled (v3991)
The lifting session lowered HeavyGrowth from 1.62 to 1.59 (v3990: the JUGGERNAUT sleeve holds at most 16,045 lb in 1,000s), so the plate ceiling drops to about 43K. The new totals are about 95% of each heavy tier's new top:
- WORLD BREAKER 6,300 / LEVIATHAN 10,100 / GYM GOD 16,000 / GODSLAYER 25,500 / THE UNKILLABLE 41,000.
- Secret ranks: 56K / 74K / 95K / 118K.

The hours are unchanged (the gates didn't move).
