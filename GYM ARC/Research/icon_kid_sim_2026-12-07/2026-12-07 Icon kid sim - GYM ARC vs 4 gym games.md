---
date: 2026-12-07
tags: [gymarc, icon, kid-sim, research]
---
# Icon kid sim: GYM ARC vs Gym League, Power Lifters, Silver's Gym, Gym Star Simulator (7 Dec)

Owner: "try to do the test where a simulation of kids pick the best icon. gym arc, gym league, powerlifters, silver's gym, gym star simulator".

## Method
- Live 512 px icons pulled 7 Dec (Gym League 5972059550, Power Lifters 10131026507, Silver's Gym 10772698331, Gym Star Simulator 6443367640) + ours: **A** (live, face fixed) and **C** (A + the tiny shocked kid).
- 4 runs, each in a NEW ChatGPT chat, the row shuffled (A-E letters, no names given; the logos are visible as on the real page). Runs 1-2 have our A, runs 3-4 our C. Answer key: `answer_key.json`, rows `row_run*.png`.
- Prompt: 40 kid personas (boys 8-15 mostly, our countries, casual / grinder / anime / small phone), 1 second at phone size, first click + reason + second choice, then tallies.
- Caveat: a simulation, not real CTR. Use it to rank and find reasons, then confirm with real data.

## Results (first clicks out of 40)
| Run | Ours | GYM ARC | Gym Star | Power Lifters | Gym League | Silver's Gym |
|---|---|---|---|---|---|---|
| 1 | A (slot A) | **12** | 9 | 8 | 7 | 4 |
| 2 | A (slot D) | **13** | 11 | 6 | 7 | 3 |
| 3 | C (slot E) | **13** | 11 | 6 | 6 | 4 |
| 4 | C (slot D) | **12** | 10 | 7 | 7 | 4 |
| **Total (160 kids)** | | **50 (31%)** | 41 (26%) | 27 (17%) | 27 (17%) | 15 (9%) |

A runs: 25/80. C runs: 25/80. Gym Star was also the most common second choice in all 4 runs.

## What kids said
- **GYM ARC (won every run, ~30-33%):** brightest, the happy face reads at phone size, candy-cane dumbbells, it says "Christmas event". Skips: "a bit childish" for 14+ grinders; logo is big; no number showing how strong you get.
- **Gym Star (always 2nd, and the most common 2nd choice):** green +100 / +500 numbers = "you get strong fast". Skips: crowded, glowing legs look odd, angry Santa face.
- **Power Lifters:** clearest lifting promise (500 KG). Skips: "looks like every gym game".
- **Gym League:** anime power look. Skips: dark and messy at small size; "is it even a gym game?".
- **Silver's Gym:** premium physique. Skips: too dark, no face, logo hard to read.

## Round 2: no bias, no shared memory (owner: "no bias or kid keeping memory")
Problems with round 1: ChatGPT's account memory is on (it may know GYM ARC from earlier chats), and one answer wrote all 40 kids, so it could balance the votes.
- Fix: **24 separate agents**, one kid each. Each had a fresh context, no memory and no project info, and was never told any game is ours. Each got its own persona and its own row (`indep/row_01..24.png`, our icon spread across all 5 slots: 4-7 times each). It answered with one line: first, why, second.
- Results (`indep/results.json`):

| Game | 1st picks | 2nd picks | Top-2 |
|---|---|---|---|
| **GYM ARC** | **14 (58%)** | 5 | 19 |
| Gym Star Simulator | 4 | 12 | 16 |
| Power Lifters | 3 | 6 | 9 |
| Gym League | 3 | 0 | 3 |
| Silver's Gym | 0 | 1 | 1 |

- Who picked GYM ARC: young and casual kids, girls, small phones, the Christmas fans, and even 2 of the simulator grinders ("santa gym guy looks fun and the dumbbells look huge").
- Who didn't: older and real-gym players picked Power Lifters ("looks like a real lifting game, 500 KG, not kiddy"); anime fans and the dark-taste 14-year-old picked Gym League ("dark and hardcore, other ones are babyish"); grinders who want numbers picked Gym Star ("+500 popups, looks OP").
- Caveat: all 24 kids are the same AI model, so their tastes are less varied than real kids. Both rounds still agree on the order: GYM ARC > Gym Star > Power Lifters ≈ Gym League > Silver's Gym.

## Takeaways
1. Our icon wins first clicks in every order: bright + face + seasonal beats dark/realistic in this genre.
2. A vs C: same first-click score (13/40 in both). The tiny kid doesn't help, so keep **A** (cleaner, the one-hero icon rule).
3. The one gap all runs named: progression. Gym Star's "+500" makes kids feel the growth. Next icon test: A + one bold green "+500" near the dumbbell (and the logo ~15% smaller), in this same sim and then live.

## Round 3: every audience (owner: "we need all type of audience like real gym kids too")
- Variants (`Art/Icon_2026-12-07_sky/`): **A2** = live candy-cane curl; **V1** = real loaded barbell, 500 LB plate; **V2** = A2 + green "+500"; **V3** = real barbell + 500 LB plate + green "+500".
- Panel: 20 personas, 4 per segment (young/casual, sim grinders, real-gym lifters, anime/dark, girls/social), `round3/personas.json`. Between-subjects: each variant got the same 20 personas, 80 separate no-memory agents, so no kid saw two variants. Our slot moved across rows; key in `round3/key.json`, answers `round3/answers.txt`, tally `round3/results.json` (`tally.py`).

| Variant | 1st picks /20 | Top-2 /20 | Young | Grinders | Real gym | Anime/dark | Girls |
|---|---|---|---|---|---|---|---|
| A2 (was live) | 11 | 15 | 4 | 2 | 1 | 0 | 4 |
| V1 real lift | 11 | 16 | 3 | 1 | 2 | 1 | 4 |
| V2 +500 | 14 | 15 | 4 | 4 | 1 | 1 | 4 |
| **V3 real lift + 500** | **15** | **17** | 4 | 4 | **3** | 0 | 4 |

- What moved them: "+500" won the grinders ("looks like fast gains"); the real loaded barbell won the lifters ("loaded 500 LB bar, looks like a real lift", "proper gym game"). Only V3 has both.
- Still lost: anime/dark kids pick Gym League ("dark anime fighter, like Jujutsu") or Power Lifters ("no kiddie Santa stuff"). A bright Christmas icon won't win them; if we chase them later, that's a separate dark-aura variant for a Home-page thumbnail test, not the icon.
- **Result:** V3 uploaded as the icon on 7 Dec. Rollback: A2.
