# Candy cane economy check (7 Dec 2026)

Owner: "rethink about the christmas candy cane prices, is it even good rn?" This is analysis only. Nothing was changed in Studio.
- Sim: `GYM ARC/Calc/cane_economy_check.py`
- Results: `GYM ARC/Calc/cane_economy_check_results.txt`

## Short answer
The **start and middle are good**. The **top ends too early for grinders**, and **Frost Titan is not a real chase**:
- Its 750 price was set when the rate was 1 cane / 60 reps.
- On 6 Dec the rate went to 1 / 15, so it became 4x easier.
- It is also free on calendar day 24 for everyone.

Fix with **one number: Blizzard Crown 3,000 → 5,000.** Leave the live shop alone.

## Live numbers (read from Studio, live v2872 config, 7 Dec)
**Sources of canes**

| Source | Rate |
|---|---|
| Reps | 1 cane / 15 reps |
| Golden cane | 1 in 25 (1 in 8 in a Blizzard), worth 10 |
| BLIZZARD | 60 s of every 600 s, reps count 3x, +50% EXP |
| First lift of a session | +5 |
| Free gift | +25 (and 500 coins) |
| Mega Gift Lift | every 10 min: 5 for 5+ lifts, +20 when it bursts |
| Invite a friend | 25 each |
| Holiday Pass (399 R$) | x2 on reps and the Mega Gift |
| Rush Hour | x1.5 |
| Daily quests | **no canes** (coins only) |

**Advent calendar canes**
- Day by day: 10, 10, 15, 10, 15, 15, **100**, 15, 20, 20, 20, 20, 25, 50, 25, 25, 25, 30, 30, 30, 60, 35, 40, 100.
- Days 1-7 are 175 canes at once for anyone who joins today.
- **Days 14 / 21 / 24 also give the Gingerbread, Santa Hat and FROST TITAN for free.**

**Robux cane packs**
- 150 for 49 R$
- 500 for 149 R$
- 1,600 for 399 R$

**Prices**
- Shop: Santa Hat 40, Gingerbread 200, Frost Titan 750.
- Climb: Frost Scarf 400, Blizzard Aura 1,500, Blizzard Crown 3,000.
- Saturday: Candy Cane Aura 800 (opens 12 Dec).
- Frost Present: 100, can be bought again and again.
- All one-time items together: **6,690**.

**What the sim assumes**
- Pace: 0.7 reps/s over a whole session (walking, menus, stamina), the same as the 7 Dec calc. That is 5.2 canes a minute from reps plus about 1.25 from the Mega Gift.
- A low case at 0.5 reps/s is in the results file. It changes the dates by only 1-3 days.
- The free gift is counted once per day played.
- The player joins half of the Mega Gift rounds while online.
- Rush Hour and invites are not counted.
- The server scripts could not be read: another session had Studio in Play, so the client could not see ServerScriptService. The rates come from Config.Advent and its comments. Check them against real "canes earned per session" data once the analytics are in.

## Three players, LIVE prices (7 Dec → 6 Jan)

| | canes / session | day 1 (with 175 calendar catch-up) | Santa Hat + Gingerbread | Frost Titan | Frost Scarf | Candy Cane Aura | Blizzard Aura | Crown 3,000 |
|---|---|---|---|---|---|---|---|---|
| **Casual** 15 min, 3 days a week | ~127 | ~300 | 7 Dec (session 1) | 14-16 Dec (FREE 24 Dec anyway) | 21 Dec | 2 Jan | never | never |
| **Regular** 40 min daily | ~290 | ~460 | 7 Dec | **8-9 Dec** | 11 Dec | 13 Dec | 18 Dec | 27 Dec |
| **Grinder** 2 h daily | ~805 | ~980 | 7 Dec | **7-8 Dec** | 8 Dec | 12 Dec | 10 Dec | **14 Dec**, then ~19,000 spare canes |

**Casual on day 3** (2nd session, Wed 9 Dec):
- They bought the Santa Hat + Gingerbread in session 1 and still have ~60 canes.
- Day 3 brings ~127 from lifting + 35 from the calendar = ~220 canes.
- They can't buy anything new, but the next bar shows Frost Scarf 220 / 400 or Frost Titan 220 / 750.
- That feels fine: two items on day 1 and a goal over a third full.

## Judged against good event design (WINTER LIFTS note + roblox-great-event)

| Rule | Live | Verdict |
|---|---|---|
| First cane item in the first session | Santa Hat at minute ~1 (calendar catch-up), Gingerbread too | ✅ |
| A mid item in ~3-5 days of regular play | Frost Scarf day 4, Candy Cane Aura day 6 (opens 12 Dec) | ✅ |
| Showpiece reachable for a regular by ~Christmas, a stretch for casuals | Frost Titan: regular day 2, casual ~day 9, **and free for everyone on 24 Dec**. Blizzard Aura (Legendary, +8% EXP): regular 18 Dec, casual never | ⚠️ Frost Titan isn't a chase. Treat it as "get it two weeks early"; the **Blizzard Aura is the real regular showpiece**, and it lands right |
| Grinders not done in 2 days | Done with EVERYTHING by **14 Dec**; 3+ weeks left with only the Frost Present sink and ~19k spare canes | ❌ the top is too short |
| No paid wall | Everything is free to earn. The 1,600 pack is ~5.5 h of a regular's lifting: a shortcut, not a wall | ✅ |

## Proposal: change one number

| Item | Now | Proposed | Why |
|---|---|---|---|
| **Blizzard Crown** | 3,000 | **5,000** | Grinders finish ~17-20 Dec instead of 14 Dec. A regular gets it in the last days (~3 Jan) as a real stretch. It's grind-only by design. |
| Santa Hat | 40 | 40 (keep) | First-session buy, works |
| Gingerbread | 200 | 200 (keep) | Day-1 buy with the calendar catch-up; free on day 14 anyway |
| Frost Titan | 750 | 750 (keep) | Live since 5 Dec, kids are saving and some already bought it. It's free on day 24 (promised on the explainer), so buying it is "2 weeks early" and 750 fits that |
| Frost Scarf / Candy Cane Aura | 400 / 800 | keep | Mid items land on regular days 4-6 |
| Blizzard Aura | 1,500 | 1,500 (keep) | The regular's showpiece, lands 18-20 Dec: right before Christmas |
| Cane packs | 150 / 500 / 1,600 | keep | Still a shortcut; the higher Crown makes the 399 pack less of a "buy the whole event" |
| Earn rate (1 / 15 reps) | keep | keep | Kid sims chose 15 for the "something every 15 s" feel; prices are the safer lever |

**Option B, only if Frost Titan must be THE chase:** Frost Titan 750 → 1,500.
- Regular buys it 11-13 Dec, casual gets it free on 24 Dec.
- Cost: it breaks "kids are saving toward these prices" and the 6 Dec decision to keep the shop prices. Not recommended.

**For the next Saturday drops (not built yet):** price them in "regular days". One day of a regular's play ≈ 290 canes, a week ≈ 2,000.
- Elf Trainer 19 Dec: 900 → about **1,500**. It also gives a grinder done with the Crown something new.
- Class of 2027 (2 Jan): 300 is fine as a goodbye item.

## With Crown 5,000 (sim)
- Regular: Crown 3 Jan (at 0.5 reps/s: not reached, ~4k short).
- Grinder: Crown 17 Dec (at 0.5 reps/s: 20 Dec).
- Casual: unchanged.

## Still to check
- Read `AdventService` once Studio is in Edit: what happens when a player who BOUGHT Frost Titan / Gingerbread / Santa Hat claims calendar day 24 / 14 / 21? The client knows a "Refund" cane source, so it's probably canes back. Confirm the amount: a refund of 750 on 24 Dec is a nice Christmas surprise and changes nothing above.
- Confirm the free gift really resets daily.
- After publish, compare real canes per session with ~127 / ~290 / ~805.
