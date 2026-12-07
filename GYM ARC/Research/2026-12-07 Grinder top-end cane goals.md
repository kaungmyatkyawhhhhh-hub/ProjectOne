# Grinder top-end cane goals (7 Dec 2026, design only, not built)

Owner: "we need more for the grinders".

**The problem:** with the Crown at 5,000 (v3031), a grinder (2 h a day) owns every item by ~17-20 Dec and then sits on ~10-19k spare canes.

**Rules for the fix:**
- Free to earn, no paid wall.
- Boosts stay small.
- One line each to explain.
- Reuse the existing UI.

**Files:** model in `Calc/grinder_topend_sim.py` (results: `Calc/grinder_topend_sim_results.txt`). It uses the same earning model as [[2026-12-07 Candy cane economy check]].

## The ideas, judged

| Idea | Verdict | Why |
|---|---|---|
| **Winter Legend track** on canes LIFTED (earned, never spent) | ✅ pick | It can't be "finished" by spending, so it keeps counting after the shop is empty. Tier I also reaches regulars. Titles were removed 7 Dec, so it gives a nameplate frost glow, not a title. |
| **Saturday grinder item** each week (2.5-3.5k) | ✅ pick | The Saturday tab already exists. A new thing to spend on each week, so the shop never "ends". |
| **CANES LIFTED leaderboard** (top 100 at the end) | ✅ pick (cheap) | Same stat as the track. It is a chase that by design lasts to the last day. Reuses the Hall of Fame board kit. Counts lifted canes only, never packs. |
| Ice throne / mantle at ~12k (Blender) | ❌ not now | A big Blender build. At the low pace (0.5 reps/s) a grinder can't afford it on top of the ladder. The 26 Dec Saturday item can BE the mantle at 3,500 instead. |

## Proposal

| Item | Price / goal | What it gives | Grinder gets it (0.7 / 0.5 reps/s) | Regular |
|---|---|---|---|---|
| Winter Legend I | 5,000 canes lifted | Frost nameplate glow + **+1% EXP** forever | 12 / 14 Dec | 22-25 Dec ✅ |
| Winter Legend II | 10,000 lifted | Brighter glow (snow sparkles) + **+1% EXP** (total +2%) | 18 / 22 Dec | — |
| Winter Legend III | 20,000 lifted | Gold-ice glow + **+1% EXP** (total +3%) + "Winter Legend" badge | **30 Dec / 6 Jan** | — |
| Sat 19 Dec grinder item (was "Elf Trainer 900") | 2,500 | A cosmetic (Elf Trainer skin or similar) | 20 / 23 Dec | — |
| Sat 26 Dec grinder item: Frost Mantle (Blender cape, low-poly mesh) | 3,500 | Cosmetic | 26 / 29 Dec | — |
| Sat 2 Jan goodbye item | 300 | Cosmetic, for everyone | 2 Jan | ✅ |
| CANES LIFTED board (event only) | top 100 on 6 Jan | Roblox badge + a frost "TOP 100 2026" nameplate glow | live rank to the last day | can climb too |

**On 1 Jan a grinder still has:**
- Legend III (lands 30 Dec-6 Jan);
- the 2 Jan drop;
- their board rank.

At 0.7 reps/s they still have ~10k spare canes, which go to the Frost Present (100 each) and the board. Casual and regular dates don't move: their shop dates are unchanged and Legend I is a bonus for regulars.

**Fair to free players:**
- EXP from the track is +3% at most (Pumped pass +15%, Candy Cane Aura +5%, Blizzard Aura +8%).
- Packs don't count toward "lifted".
- The Holiday Pass x2 does count, like any shortcut. Note it in the HOW? card.

## My pick
Build **Winter Legend track + Saturday grinder items + the board**.
- **One stat** ("canes lifted", saved per player) drives both the track and the board.
- **The UI already exists:**
  - the track = a 4th row on the Climb tab;
  - the items = Saturday tab entries;
  - the board = the Hall of Fame board kit.
- **Order:**
  1. the stat + the track (biggest effect);
  2. the 19 Dec item before Sat 19 Dec;
  3. the board;
  4. the Frost Mantle (Blender) before 26 Dec.
