---
date: 2026-12-09
tags: [gymarc, hall-of-fame, lategame, retention, design]
status: proposal (design + plan only, nothing built)
---
# After Hall of Fame: why it's tiring, and the fix (9 Dec 2026)

Owner (9 Dec): "something is wrong with our game design and system. i get tired of training after i hall of fame".
Methods: Data first, Owner eye, Dead game method (study). Built on: [[2026-10-29 GYM ARC Hall of Fame - good or bad]], [[2026-11-01 GYM ARC Plan - Hall of Fame repeat value and alters 16-30]], [[2026-11-30 GYM ARC - Late game map from code]], [[2026-11-03 GYM ARC Pace by star - realistic trainers]], [[Calc/Plate pace (8 Dec)]], [[2026-12-09 Cut list]].

**Data note:** there is no Hall of Fame analytics read yet (no HallOfFame_Entered / SecondRun_Done numbers in the data notes). The owner's own report (a ★2 player) is the data point. Everything else below is read from the live code (Studio v3359, read-only, 9 Dec).

## 1. What the code does today (live truth)
**Entering** (`PlayerData.EnterHallOfFame`, line 1358): needs Alter 15 + the Hall of Fame goal (every group at level 902, about one more alter of training, ~75 min for a normal player).
- **Resets:** every muscle to level 0, alters to 0 (their x1.15-per-alter gains go), Growth Spurts to the star's start (3 for ★1-3, 4 for ★4-9, 5 for ★10+), this run's Run Cards.
- **Keeps:** coins, trainers, auras, gear, passes, alter skins as looks, plate tiers bought, Beach / Pro / Powerlifting gyms, lift records (TOTAL never drops), 1 Legacy card per star.
- **Gives** (`Config/HallOfFame.Stars`): ★1 x2 EXP ... ★10 x4.5, then +0.15 a star; +10% coins from ★3, +20% from ★5. Screen text: "Run 2 is about 2x faster".
- **Star Track rewards you can see:** ★1 bronze tag + free roll + Alter Skip, ★2 silver tag + aura + spurts claim themselves, ★3 Hall of Fame trainer agency, ★4 Star Belt + Wraps, ★5 gold tag + aura, ★6 profile frame + statue base, ★10 diamond tag + aura. **Stars 7, 8, 9, 11-15: only a bigger EXP number.**

**What you see change at the moment you enter:**
| | Last minute of run 1 | First minute of run 2 (★1) |
|---|---|---|
| Height | 7'0" (84") | **5'0"** (60", Growth Spurt 3) |
| Bar weight | Gem Mine top 1,085 lb squat (or plates) | starter weights: plates are gated by the muscle's CURRENT EXP (250M for the first plate tier), so every bought plate locks |
| EXP a rep | Gem top gains 153.9 x Gem Mine 2.5 x alters 3.25 x slowdown 0.054 = ~67 | lightest weight x star 2 x slowdown 1 = ~2 (starter tier gains taken as ~1, not read) |
| | | → the number a rep shows falls **tens of times** (rough: ~60x with the Growth Spurt bonus difference) |
| Public number | TOTAL / rank | the same TOTAL, and it **can't move** until your new muscles beat your old records (about Alter 3+ if your record was the Gem top; later if you had plates) |

## 2. Run 2 vs run 1, with live numbers
From the 3 Nov rep-by-rep sim (`Calc/pace_sim.luau`, same goals as today except Alter 1, which went 218 → 100 on 3 Dec and moves the total by under 2%). Studio was in another session's Play, so the sim was not re-run; re-run it when Studio is free.
| Player | Run 1 (★0) | Run 2 (★1) | Speed-up |
|---|---|---|---|
| Normal (2 Voltas, no pass) | ~224 lifting min ≈ **8.8 h** | ~107 lifting min ≈ **4.2 h** | 2.1x |
| ★3 with 2 Bronze Titans | | ~50 lifting min ≈ 2 h | |
| Owner-like maxed (★2-4, 4 Atlas, pass) | | ~12-14 lifting min ≈ 30 min | |
Real time ≈ lifting x 2.35 (1 Nov calibration).

**What's NEW in run 2, minute by minute (★1 normal player):**
- 0:00 ceremony (14 s). You are 5'0", lifting light weights, small EXP numbers.
- 0:30-4:00 Growth Spurts 4, 5, 6 again: same popups, same heights you already had.
- 4:00-~3:50 h Alters 1-15 again: same machines, same gyms, same skins (you already own all 15 as looks, so a "new skin" is not new), Run Card picks (since 9 Dec talents are gone: cards are plain stat boosts).
- ~3:50-4:20 h the Hall of Fame goal again.
- **New in the whole run:** the ★ tag, one free roll, the Alter Skip button. That's it. ★2 adds a silver aura; ★3 the trainer agency (the only real new thing); ★7-9 and 11+ add nothing to see.

## 3. Study: how top games keep post-rebirth play fun
- **Muscle Legends:** rebirth resets strength, keeps pets / auras / gems, adds a small permanent boost, later rebirths open new gyms. Top players have **22,000-62,000 rebirths** ([[2026-11-30 GYM ARC - Rivals study (Silver's Gym, Gym Star, Muscle Legends)]]): one rebirth takes seconds to minutes, so losing strength never hurts. Rebirths are a column in the player list (status).
- **Rock-lifting / size sims:** rebirth = x1.5 at R1 → x3.5 at R5, a new zone every few rebirths ([allthings.how](https://allthings.how/roblox-1-lift-rock-for-treasure-how-luck-zones-and-rebirths-work/)).
- **GloryBound / +1 Power Fruit:** only the main number resets; equipment, skill tree and currency survive ([allthings.how](https://allthings.how/?p=109969)).
- **Winter Arc** has a REBIRTH row on its HUD; details not seen yet ([[2026-12-09 Competitor - Winter Arc (Hypertrophy Studios)]]).
- **Idle-game rule** (already in our 29 Oct note): a reset must be "acceleration, not punishment", clearly faster within ~30 s.

**Pattern:** a rebirth works when it is **short and frequent** (seconds to minutes) and you never lose what others can see. Ours is the opposite: one long reset (4 h replay) that takes the two things you can see (height, bar weight). And we already have a short frequent rebirth: **the Body Alter** (keeps 25%, +15% gains, new skin). The Hall of Fame is a second, long reset stacked on top of it.

## 4. Diagnosis: why a strong player gets tired (ranked)
1. **Run 2 starts WEAKER than run 1 ended.** 7'0" → 5'0", the bar back to light weights, bought plates locked (gate = current EXP), EXP a rep down tens of times. x2 EXP can't make up for losing the alter x3.25, the Gem Mine x2.5 and the top weights. Rule broken: "faster within the first minute". (Evidence: `EnterHallOfFame` lines 1390-1397, `PlateTiers.gateExp` 250M, table in section 1.)
2. **Nothing new to see or do.** Same spurts, same 15 alters, same skins (already owned as looks), same gyms. Stars 7-9 and 11-15 give only a number. Talents were cut today, so Run Cards no longer change how a run plays. (Evidence: `HallOfFame.TrackRewards`, section 2 minute list.)
3. **The long replay.** A normal player replays ~4.2 h for a star; the top sims' rebirths take minutes. Even for the owner's fast setup (~30 min), it's 30 min of content they've done 2-3 times. (Evidence: pace table.)
4. **The public number freezes.** TOTAL never drops (good) but also can't rise until your new muscles pass your old records; the star board is just a count of resets with first-come ties. Others see no change for the first part of every run. (Evidence: `LiftRanks.Bests`, `HallOfFameService.encodeBoard`.)
5. **Stars fight plates.** The newest late-game reward (plates-only weights, plate pace fixed 8-9 Dec) is exactly what entering the Hall locks again; the extra ~75-min Hall of Fame goal sits in front of the reset too. A strong player must pick: push plates OR reset. (Evidence: plate gate on current EXP, `HallOfFame.GoalProgress`.)

## 5. The fix: two options
Rules kept: no Robux skip for any rank or star; nothing earned is taken away (owned stars keep their full EXP bonus); faster within the first minute; something new every star.

### Option A (my pick): LEGEND, nothing resets
"Enter the Hall of Fame = become a LEGEND. You keep your body, your weights, everything. Every new plate tier is a new star."
1. **Entering resets nothing.** At Alter 15 you enter (the extra ~75-min goal goes: it only existed to stop instant resets). Ceremony, ★1, the x2 EXP shows on your very next rep, on your 7'0" body with your heavy bar. You keep growing: Alters 16-25 (Gem, Elements) to 7'8".
2. **Stars come from progress, not resets:**
   - ★ for each new plate tier unlocked after ★1: 100 LB = ★2, 120 = ★3 ... 240 LB = ★9 (8 tiers, all built and drawn already).
   - ★ at Alter 20 and Alter 25 (tier finishes).
   - Then +1 ★ for every new plate tier we add (260, 280 ...: gate x2, plate EXP x1.9, price x2, the 8 Dec plate-pace rule). One new plate print per weekly update = endless, and each star is a plate you SEE on your bar.
3. **Star EXP:** ★1 x2, then +0.10 a star (★9 = x2.8). Saves that already have stars keep their old, bigger bonus (`max(old row, new formula)`); their stars stay.
4. **Plates never re-lock:** the plate gate reads the muscle's BEST EXP ever, not its current EXP, so an alter's 25% keep never takes your plates away (same rule as TOTAL: records never drop).
5. **Star Track = the plate road:** each row shows the plate (and the existing rewards moved onto it: auras at ★2 / ★5 / ★10, belt ★4, frame ★6). No empty rows.
6. **Star board = real competition:** stars now measure how far you've pushed, not how many times you reset. The weekly Fastest Run board retires (no runs any more).
7. **Optional, only if data asks:** a "start fresh" button for players who like resets. Not in the first build (simple first).

**First-minute feel:** tap ENTER → ceremony → same 7'0" body → the next rep shows double EXP and the plate road shows your next star 2-5 min away (100 LB plate: ~2.2 min for a strong free player, [[Calc/Plate pace (8 Dec)]]).
**Pace (estimate, to check with plate_pace_sim + the star):** a free strong player reaches ★9 (240 LB) in ~40-75 min after ★1 (x2 star roughly halves the 76 min), a weaker one in ~2-4 h. If a free ★1 player clears all 8 tiers in under 60 min, gates go x2.5 instead of x2 past the 140 LB tier.

### Option B: keep the reset, make it a sprint
1. Star EXP x6 at ★1 (`exp = 5`), +1 a star to ★5 (x10), then +0.5.
2. Every run starts at Growth Spurt 6 (6'0", `startSpurts = 6`), and from ★1 on the Hall of Fame goal is skipped (enter at Alter 15).
3. Each star gives a star plate finish on your bar (a look) and the Fastest Run board pays its weekly top 3 a crown.
4. Run 2 ≈ 107 x 2/6 ≈ ~35 lifting min ≈ ~1-1.5 h for a normal player; an alter every few minutes.
- Catch: the owner's setup would finish a run in ~10 min, under `HallOfFame.MinRunSeconds` (1800) and the cheat check's "runs too fast" (30 min a run): both need lowering. You still drop 7'0" → 6'0", lose your plates every run and replay the same 15 alters.

### Why A
- It removes the cause (the loss) instead of shortening it. B still takes height and plates away every hour.
- It uses content that already exists (8 plate tiers, Alters 16-25) and the plate pace fixed this week; B needs new art per star anyway.
- Our Body Alter already IS the short rebirth (keep 25%, +15%, new skin). A second long reset is a duplicate system, which is what the 9 Dec cut list is removing.
- It's the "Plan B: fame without reset" we wrote on 29 Oct with the trigger "if top players stop playing after entering". The owner's report is that trigger.
- Risk: the content ceiling moves to "the next plate tier". Fix: one plate tier per weekly update (we ship weekly anyway).

## 6. Build order for Option A (sizes)
| # | What | Touches | Size |
|---|---|---|---|
| 1 | Entering resets nothing; enter at Alter 15 (goal off); ENTER screen text "Become a LEGEND. Nothing resets." | `PlayerData.EnterHallOfFame` (drop lines 1387-1401, keep stars/peak), `Config/HallOfFame.CanEnter` / `GoalProgress`, `HallOfFameClient` text, `RunSpeedText` | S (half day) |
| 2 | Plates never re-lock (gate on best EXP per muscle) | save field `stats.muscleBest[id]` (filled from current on load), `Machines.UsableTier`, `PlateTiers` gate reads, `PlateForgeUI`, MachineClient preview | M (1 day) + sim |
| 3 | Stars from progress: plate tiers + Alter 20 / 25, star EXP +0.10 a star, old saves keep max | new small `StarService` hook in `PumpShopService` plate unlock + `ActionService` alter; `fame.earned = { plate_3 = true, alter20 = true }`; `HallOfFame.Perks` | M (1 day) |
| 4 | Star Track = plate road (rewards remapped, plate icons); retire the Fastest Run board | `HallOfFame.TrackRewards`, Star Track UI, `Config/Leaderboards` | S |
| 5 | Checks: plate_pace_sim with the star; Play as a fresh Alter 15 save and a ★12 save (nothing lost, rank/board right, phone + PC shots) | `Calc/plate_pace_sim.py`, Studio Play (lock) | S |
| 6 | Endless: 260 / 280 LB plate tiers with their own prints (owner rule: own surface design) | `Config/PlateTiers`, art pipeline | M (art), then 1 tier per weekly update |
| 7 | Measure | events `HoF_Legend`, `StarEarned{source}`; ★ players' sessions/day and minutes 7 days before/after | S |

**Not changing:** coins, trainers, passes, auras, owned stars and their bonus, TOTAL, alter skins.
**Save safety:** no field removed; players mid-run (already reset) just continue and earn plate stars from here on. Old `fame.runs` / `weekBest` stay readable.

## Built + what rival rebirths add (9 Dec, after the build)
Built as Option A ("LEGEND"), saved v3372, not published: see [[Decisions]] 9 Dec LEGEND.
Rival rebirth screens (played 9 Dec, [[2026-12-09 Gym games played - HUD, reps, bodies, store, rebirth]] section 5) agree with the direction and point at two gaps LEGEND still has:
1. **Something new right away.** Muscle Legends hands gems → first pet → a new gym seconds after the rebirth; Winter Arc's rebirth cards list a new bar (to 1000-5000 kg), 500/1000 kg plates and new shops. LEGEND's ★1 gives x2 EXP + statue + title, but no new THING to use that minute. Candidate: a Legend-only plate or bar look at ★1, or the star gear (now ★4) at ★1.
2. **Status everyone sees.** Power Lifters shows a rank plate over every head (Untrained → … → The Apex). We show ★N by the name; a Legend title plate step at ★5 / ★10 / ★20 would make it read from across the gym.
Not built; for the founder to pick.
Update (same day, Power Lifters, research commit caa9270b; Strongman dropped by the owner, ignore its point): Power Lifters puts the END goal on show at spawn: a pedestal "REACH CELESTIAL TITAN TO EARN" a title + a gold belt, with your own % bar under it. For LEGEND the same idea would be a spawn pedestal "REACH ★20 IMMORTAL" with the next-star % under it. Not built; founder's pick. (Genes = their 2nd prestige layer; we already have Genetics.)

## Next step (design only, founder 9 Dec): the LEGEND ladder + an end goal at spawn
From Power Lifters: the top title + a showpiece on a pedestal at spawn, with YOUR % bar to it, and a clear title ladder.

**1. The ladder on the Star Track screen.** A strip across the top of the Star Track: 4 steps left to right, each = the word + its star in the tier colour, the reached ones lit, the next one with a thin progress bar under it (stars now / stars needed):
`★1 HALL OF FAME (bronze)  ·  ★5 LEGEND (gold)  ·  ★10 ICON (diamond)  ·  ★20 IMMORTAL (diamond, glow)`
Kit pieces only (outlined text + the kit's bar fill; no code-drawn pill). Height 44 px PC / 36 px phone, above the track tiles.

**2. The end-goal pedestal near spawn** (Starter Gym, one new piece; nothing owner-placed moves). Spot checked in Edit 9 Dec: a free 6x8x6 box, floor y 0.15, clear sight line from the spawn eye (6, 5, -26), 20.6 studs away, Benny 8.6 studs off, nearest prompt (Barbell Row) 8.0 studs off.

| zone | object | position (x, z) | ground y | facing target | size (studs) | why here |
|---|---|---|---|---|---|---|
| Starter Gym, left of the spawn view | LegendGoal base (black + gold trim) | (-13, -34) | 0.15 | spawn (6, -26) | 4 x 1.2 x 4 | edge of the open floor, in the spawn's first look (spawn faces -Z, 15° left) |
| same | showpiece: the LEGEND BAR on two gold J-hooks, slowly turning | (-13, -34) | 1.35 (on base) | spawn | bar 5 long, hooks 0.4 x 2.2 | shows the thing star 1 gives, at hand height |
| same | board (BoardPlacer): "REACH ★20 IMMORTAL" + your next title + % bar | (-13, -34.6) | centre y 7 | spawn | 6 x 3.4, words ≥ 0.8 tall (20.6 studs / 30 = 0.7) | readable from spawn; the % is YOURS (client-drawn: "★3 → ★5 LEGEND 60%") |

Rules to meet when it's built: lookAt the spawn, Y-only rotation, MapAudit clean, 4x4 standing spot in front, no prompt on it (it's a sign, tap = nothing), phone-shot from spawn. Not built.
