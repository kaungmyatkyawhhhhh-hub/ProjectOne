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

## Takeaways
1. Our icon wins first clicks in every order: bright + face + seasonal beats dark/realistic in this genre.
2. A vs C: same first-click score (13/40 in both). The tiny kid doesn't help, so keep **A** (cleaner, the one-hero icon rule).
3. The one gap all runs named: progression. Gym Star's "+500" makes kids feel the growth. Next icon test: A + one bold green "+500" near the dumbbell (and the logo ~15% smaller), in this same sim and then live.
