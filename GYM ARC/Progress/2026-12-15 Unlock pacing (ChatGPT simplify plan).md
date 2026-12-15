---
tags: [gymarc, progress, onboarding]
---
# Unlock pacing: the first 10 minutes (15 Dec 2026)

Source: [[2026-12-15 ChatGPT mechanics review (unbiased)]] "Follow-up". Owner OK 15 Dec: "ok sure do it all except for cutting genes".

## What changes
| Area | Before | Now |
|---|---|---|
| Early growth spurts (`Config.GrowthSpurts` requiredLevel GS1..6) | 9 / 20 / 31 / 34 / 41 / 47 | 8 / 13 / 26 / 38 / 49 / 60. GS7+ untouched (GS25 still ~28 h). Heights untouched. |
| Early stamina (`Config.Stamina.Pacing`) | cost x0.5 refill 10 until GS2, x0.9 to GS4 | x0.35 refill 6 until GS2, x0.6 refill 8 to GS4, x0.8 to GS6, x1.0 after. Waits GS1-4: 0/6/10/14% (were 8-27%). |
| Feature gates (`Config.Guides` Locks / TabLocks) | most open early | see schedule below. Locked = hidden (tiles, top pills, world prompts for this player only, goal cards, event cards). |
| NEW toast | none (gameplay toasts muted) | one LOADLINE banner "New · Arm wrestling unlocked" (graphite clipped panel, chalk ID strip), 2.6 s, top centre, through the moment gate (`UnlockGateClient`). |
| Store offers | 180 s session floor + calm until GS3 | also no offers until 10 min total playtime or while the tutorial runs (`Onboarding.NoOffersFirstSeconds = 600`), LiftBoost slab 600 s, side offer card from 10 min (was 8). Store button always works. |
| First bar | POWER BAR 2,500 | 600 (with the money session), so the first upgrade lands at ~5 min |
| Next goal card | trainer / boss / spurt | after GS2 shows the next ladder opponent ("NEXT OPPONENT · GO ARM WRESTLE"); boss card only once arm wrestling is open. |

## Schedule (version B, real minutes ≈ 1.3 x model + 0.7)
| Feature | Gate | ~When |
|---|---|---|
| Lifting, growth, cash | always | 0:00 |
| Poses, Arm wrestling (Benny in the tutorial) | GS1 | 2:30 |
| Items, Gear | GS2 + 150 reps | 5:20 |
| First ladder opponent (Twig) | GS2 card | 6-7 min |
| Trainers (free roll) | GS3 | 9-10 min |
| Daily quests | GS4 | ~14 min |
| Crew | GS5 | ~17 min (Coral, tier 1 boss ★9) |
| Events (Advent, Mega Lift, Blizzard, pass pill) | GS6 | ~21 min |
| Genetics, Auras, Supplements (Pump Shop, coconut) | GS7 | ~33 min |
| PvP, advanced gear | GS9 | ~70 min |
| Advanced trainers, harder bosses | existing spurt gates (agency pools, ladder tiers) | 3-5 h |

**Existing players keep everything:** saves with `meta.firstJoin` before `Guides.NewRulesFrom` (16 Dec 2026 00:00 UTC) use each lock's `legacy` rule (the old one, or always open).

## Kid sim (impatient-kid-sim, calibrated to the real funnel: 64% reach GS1)
Code: `GYM ARC/Calc/unlock_pacing_kidsim.py`, results `unlock_pacing_kidsim_results.txt`.
| version (median patience) | 2 min | 5 min | 7 min | 10 min | 15 min | mean min |
|---|---|---|---|---|---|---|
| LIVE v3958 | 97 | 64 | 59 | 8 | 0 | 6.1 |
| Unlock pacing | 99 | 76 | 42 | 42 | 11 | 8.6 |
| **B: + GS2 at level 13 (shipped)** | 99 | 76 | 76 | 47 | 11 | 9.3 |
It's a model; the real check is the onboarding funnel after the update.

Saved **v3995** (Edit, not Play-tested, not published). Backup `ServerStorage.UnlockPacing_Before15Dec`.

## Watch out
- The grandfather cutoff is 16 Dec 2026 00:00 UTC (`Guides.NewRulesFrom`). If the publish is much later, players who start between the cutoff and the publish get the new (later) unlocks on their next join. Move the date to the publish day if that matters.
- Prompts are switched off locally while a feature is locked (arm-wrestle / boss tables, Pump Shop + clerk + coconut stand, trainer desk + boards, aura stand). If a prompt is created somewhere untagged it stays on.

## Not done here (other sessions)
- Story bosses as ★9 tier capstones: already so (Coral/Dante/Hank/Magnus/Onyx rung 9); Benny stays the tutorial boss (arm-ladder session told).

## Owner test list (not Play-tested by me)
1. New save: only lift prompts + growth until GS1; NEW banner at GS1 (poses, arm wrestling) and GS2 (items, gear).
2. No store popup / LiftBoost slab in the first 10 min; Store button still opens.
3. Pump Shop / coconut / trainer desk / aura stand prompts don't show until their unlock.
4. Old save: everything still there.
5. GS1 at ~2.5 min, GS2 at ~5 min with normal lifting.

## Layered goals check (owner 15 Dec: "grind for days, weeks, months ... not bored or tired")
Code: `Calc/layered_goals_sim.py` (run with play hours a day), results `Calc/layered_goals_results.txt`. Medium = spurt, ladder rung, daily quest done; pop = also the 25/50/75% growth milestones.
| window | 1 h/day: longest gap medium / any pop | 3 h/day |
|---|---|---|
| first 10 min | 2 / 1 min | 2 / 1 |
| first hour | 6 / 5 | 6 / 5 |
| day 3 | 14 / 12 | 36 / 20 |
| day 14 | 14 / 14 | **126 / 126** |
GS25 lands at ~26 h of play (about day 26 at 1 h a day), so the top-end grind stays weeks long.
- **Daily players are fine** because the 4 daily quests are what fills the late gaps; late spurts take 1-3 h each and ladder rungs come every ~half spurt.
- **Long-session players hit a 2 h dead stretch by day 14** once the 4 quests are done. **Fixed by the money session in v3997:** after the daily bonus, an extra quest every 20 min (up to 8 a day, half coins). Re-run (`python layered_goals_sim.py 3 extras`): 3 h/day longest gap day 3 = 19 min, day 14 = 20 min (were 36 / 126). 1 h/day unchanged (14 min).
- **"Something pops every 1-3 min" isn't met after the first hour**: only the progress bars move. That needs a per-set pop such as PR / new heaviest weight (money session's queued PR payout hook) or rank % ticks.


## Part 2: first session (ChatGPT re-rate with the real dashboard, v4028)
Dashboard: playtime 7.0 min (genre median 12.3), D1 4.98%, 95% of new players don't return. Fix 1 (first 5 minutes), fix 2's funnel, fix 4's next-challenge card.
| Target | Now |
|---|---|
| 0-5 s spawn facing a bench | not changed (map; spawn placement is the map session's, owner's hand placements win) |
| 5-15 s first rep, big REP button | Roblox prompt (owner's v3883 choice); not changed |
| 45-90 s first rank + coins | **BEGINNER total 250 -> 90**: the tutorial's bench 45 + squat 45, ~1:15; money session pays 150 for it |
| 2-3 min growth | GS1 ~2.5 min (part 1) |
| 4-5 min first upgrade | first bar 600; money milestones (50/100/150/250/200/400) pay ~750 by 5 min |
| 5-7 min first arm win | Benny in the tutorial ~3.5 min |
| 7-10 min Christmas reward | **Events (Advent, Mega Lift, Blizzard, pass) open at GS3 (~9.5 min)**, was GS6 |
| Genes hidden to ~30 min | GS7 ~33 min (part 1) |
| Zero purchase prompts first session | **UIBus.CalmOffers true for the whole first visit** (meta.sessions <= 1), plus the 10-min floor |

**Funnel "FirstSession"** (Server.Analytics, new saves only, once each ever, data.analytics.fs): 01 Joined, 02 Character loaded, 03 First machine, 04 First rep, 05 First set (10 reps), 06 1 min played, 07 First rank, 08 First Growth Spurt, 09 First upgrade (bar), 10 First arm win, 11 First Christmas reward (Advent day claimed). Custom event **Exit_BeforeFirstRep** (value = seconds, field 1 = furthest of 01-03). The old "FirstGrowthSpurt" funnel is retired to free the slot (Roblox shows 10). Still at 3/5/10 min: the "Session" funnel. Targets: first rep 95%, 1/3/5/10 min 85/70/55/40%, first rank 75%. "First arm match" isn't a step (no match field in the save without editing ArmWrestleService); first arm WIN is.

**Next challenge card** (new NextChallengeClient): when the Roblox menu opens (where Leave is) or after 40 s standing still off a machine, 4+ min into a visit, from GS1: a LOADLINE card "Next challenge" with the next arm opponent (tier place x/10, bar) and the next bar (coins / price, bar). Once per 10 min, moment gate, tap closes, 8 s.

Not Play-tested (owner rule 10 Dec: no Play tests), not published. Backup ServerStorage.UnlockPacing2_Before15Dec.


## Part 3: first 15 min = a mini whole game (ChatGPT review 2, 15 Dec)
Review 2 rated the first session 4.5/10: no full train-earn-upgrade-challenge cycle. The tutorial already ends at Growth Spurt 1 (since the 14 Dec replan, `Onboarding.NextStep` jumps GrowthSpurt1 -> Done), so it stays short; what comes after is now guided by a contract card, not forced steps.

**Changes (Studio Team Create, backup ServerStorage.UnlockPacing3_Before15Dec):**
- **TODAY'S WORKOUT card** (NextGoalClient, the existing right-column goal card): from GS1, seven goals in order, auto-checked from the save, nothing to accept: Beat Benny -> Buy the POWER BAR (coins / 600) -> Growth Spurt 2 -> Free trainer roll -> Win 3 arm wrestles (x/3) -> Growth Spurt 3 -> Growth Spurt 4. Title "TODAY'S WORKOUT n/7", the bar = workout done, the button = that goal's existing GO (boss card, plate shop, agency, arm table, what to train). When finished this visit: "Workout done! A new workout tomorrow: daily quests" for 90 s.
- **Unlocks (new saves; old saves keep their legacy gates):** supplements + Pump Shop GS1 (was 7), trainers GS2 (was 3), genetics + auras GS3 (was 7), events GS3 (part 2). Free first samples already exist: genetics `freeReroll`, auras 3 welcome rolls.
- **Spurts:** GS5 level 49 -> 55 (~19 min), GS6 60 -> 70 (~25 min); GS1-4 unchanged (2:30 / 5:20 / 9.5 / 14 min); GS7 115 unchanged.
- **FirstSession funnel** now 15 steps in time order: + 09 first arm wrestle (wins + losses), 11 first purchase (coins went down), 13 10 min, 15 15 min (Christmas reward is 14).

**Kid sim** (`Calc/unlock_pacing_kidsim.py`, version D3 = this plan; still playing %, median patience): 2 min 99, 5 min 79, 7 min 78, 10 min 38, 15 min 17 (v4028: 99 / 77 / 77 / 49 / 11; live v3958: 97 / 64 / 59 / 8 / 0). It helps 15 min most (11 -> 17%). The 7-10 min dip stays: GS3 comes at 9 min with ladder wins around it; the real funnel will say more.

Not done: GS1 at 2:00 (kept 2:30: the sim was better with it, and the review's own timeline says 2:30); daily quests are not merged into the contract yet (the done card points at them). Not Play-tested (owner rule), not published.


## Part 4: workout card on the money v4049 numbers (15 Dec, saved v4051)
Money v4049: set pay ~370 coins / active min, PR pay 500 then 250, the POWER BAR (600) affordable at ~1.5 min, Silver plates (120 LB, 6,000, plate tier 2) at ~12.7 min.
- **Workout order now (8):** Buy the POWER BAR -> Beat Benny -> Growth Spurt 2 -> Free trainer roll -> Win 3 arm wrestles -> Growth Spurt 3 -> Buy 120 LB plates (coins / 6,000; GO TO PLATE SHOP once coins + the EXP gate allow) -> Growth Spurt 4.
- **The 7-10 min dip:** kid sim (median patience, % still playing at 2/5/7/10/15 min): D3 shipped 100/79/77/38/17; E = money v4049 alone 99/78/76/41/41; **E1 = second ladder win by ~7:50 (the card sends you to the ladder right after the trainer roll) 99/78/76/76/48** (picked); E2 + a tier-2 preview 76/46 and E3 + a body step 76/43 add nothing on top. The payoff in that window is the arm-wrestle wins; the Silver plates are the 12-13 min payoff.
- Watch in the funnel: whether rungs 4-5 (Mirror Guy, Resolution Ray) are winnable at GS2-3 by ~8 min; if not, the dip comes back (the sim assumes it).
- All part 2-4 edits checked present in Studio before the save (workout card, Guides part 3, GS levels, FirstSession 15 steps, NextChallengeClient, BEGINNER 90). Not Play-tested (owner rule), not published.


## Part 5: mechanics review 2 changes (15 Dec, saved v4065; owner: "do the mechanics review changes")
Backup ServerStorage.MechReview_Before15Dec. Not Play-tested (owner rule), not published.

**1. Workout contracts, three timescales, one system.**
- TODAY'S WORKOUT (first session, NextGoalClient, parts 3-4).
- **DAILY WORKOUT** = the 4 daily goals (one per slot: Lift / Chores / Strength / Compete) + the 20-min BONUS SETS after them. **Nothing to claim any more**: a finished goal pays itself (`DailyQuests.AutoPay`, DailyService.autoPay), then the all-done bonus (3,000 + DNA). Same coins and boost items as before. Window title "Daily workout", HUD pill + side tile "Workout", right-column tracker "Daily workout", toasts "Workout goal done" / "Daily workout done!", Guides lock label "Daily workout". Riley's prompt reads "Daily Workout" and opens it.
- **WEEKLY STRENGTH GOAL** (`DailyQuests.Weekly`, data.weeklyGoal): raise your lift total (best squat + bench + deadlift) from Monday's total by 12% (at least +40 lb, rounded to 5). Pays itself: 10,000 coins (x coin boosts), 2 Gains + 1 Pump supplement, 1 DNA token. Starts only once the Daily lock is open (GS4), so it never pays in the first session. Shown under the daily bonus and on the tracker when the day is done.

**2. Collections with roles (every owned item keeps its perks).**
- **Trainers = exercise specialists** (`Trainers.Focus`, `FocusById`): Chest & Arms / Legs & Core / Back & Shoulders / Recovery. A trainer's EXP perk counts x3 on his two groups and 0 on the other four (same six-group average as the old flat EXP); Recovery trainers (Nia, Lou, Carla, Sunny) turn their EXP perk into stamina regen. Coins / progress / stamina perks unchanged. Gains adds `data.trainers.bonus.groupGains[group]` in the same adding as other boosts; the flat trainer EXP source is 0. Panel, roll card and odds lines say "+15% Chest & Arms EXP".
- **Genetics = specialisation**: every gene is POWER (arm power, Story.PowerOf), ENDURANCE (stamina regen, new Script ServerScriptService.GeneSpecRegen -> BoostService "GeneSpec") or HYPERTROPHY (its group EXP + body, as before); Epic+ are combos, Mythics all three. Same gene ids and the old multipliers stay, the type perk is on top; Hypertrophy-only genes +0.05 on their group. So the migration is identity at equal or better value (no save change). The gene card shows the type and its perks.
- Supplements unchanged (GAINS / RECOVERY / PUMP).

**3. Goal card**: three lines above GO: Boss <next story boss>, Rank <next rank> <total>/<needed> lb, Body <next height> at Growth Spurt n.

**Kid sim** (first 15 min, median patience, % at 2/5/7/10/15 min): E1 v4051 99/78/76/76/48 -> F (this) 99/80/77/77/48: no harm, as expected (the daily workout opens at GS4, ~14 min; the rest is mid/long-term).

**Watch / follow-ups:** the money session should check the weekly 10,000 coins against its curve; the trainer focus x3 per-group cap is 3x the old flat cap (a team of 3 same-focus trainers stacks one pair of groups); Coach Dex's chain quests are still separate from the workout.


## Part 6: GENES like Silver's, fixed (15 Dec, saved v4091; Silver's study item 9)
Backup ServerStorage.Genes_Before15Dec. Not Play-tested (owner rule), not published.

**One DNA token rolls the tab you're on** (Genetics screen, LOADLINE kit: Kit.Tabs / Kit.Button / Kit.Text):
- **TRAITS**: our genes + 4 new trade-off traits (Easy Gainer: all x1.12, stamina regen -15% · Glass Cannon: arm power +25%, all x0.95 · Iron Lungs: regen +35%, all x0.95 · Gym Rat: all x1.3, arm power -10%) + a new **SECRET** rarity (0.004%: Divine Physique all x1.95, Titan Blood all x1.75 + arm power +60%). Old gene ids and values untouched (only the old genes' chances inside their rarity shrank a little to make room; every rarity total is the same). Trade-offs show in red.
- **2 trait slots**, both count (multiply). Slot 2 = 25,000 coins (two taps). Slots 3-4 not shown: no new Robux products (asked the money session; no answer yet).
- **HEIGHT** class: Short x0.95 / Average x1.00 / Tall x1.06 / Very Tall x1.12 / Giant x1.20 / Titan x1.30 muscle EXP every rep; normal 30/45/17/6/1.6/0.4%, LUCKY 0/35/38/18/7/2% (lucky never lands Short). No inches: the height you see stays your Growth Spurt (owner 14 Dec; 5'0" to 6'6").
- **BODY** shape (looks only): Classic / Wide / V-Taper / Mass Monster = Blocky body width x1 / 1.06 / 1.09 / 1.14 (GeneSpecRegen applies it every 3 s; attribute BodyShape).
- **LUCKY** = 3 tokens, better odds (shown next to the normal odds on every tab).
- **Pity line**: "EPIC+ IN n · LEGENDARY IN n" (new Epic+ pity at 15; Legendary+ 60, Mythic 200 as before).
- **AUTO** rolls until "Auto stops at Epic+ / Legendary+ / Mythic+" (tap to change), no rolls, or 100 rolls; 0.5 s flicks.
- **LOCK** per trait slot, and for height / body.
- **Silver's bad part fixed**: only a BETTER result replaces what you have. Equal or lower waits for **Keep <old> / Take <new>** (saved in data.genePending, survives a rejoin); AUTO and the Gene Lock pass keep the old one. The tutorial's free roll from Baseline always takes.
- **Reveal**: ~1.5 s name reel, then a rarity banner (TIER!, [ NAME ], 1 in N for Epic+) on the roblox-vfx-reveal ladder: Rare + glow, Epic + big banner + card shake, Legendary + flash, Mythic/Secret stronger. Reduced Motion: banner only.

Where: Config.Genetics (end block), PlayerData.RollGenes / AnswerGenePending / SetGeneLock / UnlockGeneSlot2, ActionService (Reroll takes {kind, slot, lucky, auto}; GenePending, GeneLock, GeneSlot2), GeneticsClient (card rewritten, 340x360), GeneSpecRegen (negative regen + body width).

**Owner should test**: roll each tab; a worse roll shows Keep / Take; AUTO stops at the chosen rarity; locks block rolls; buy slot 2; the Epic+ banner; a Body roll widens a Blocky avatar; the tutorial's free roll.

**v4092 (money session's answer):** slot 2 at 25,000 coins OK (~65 min of lifting). The weekly strength goal also pays **1 LUCKY gene roll** (3 DNA tokens; `DailyQuests.Weekly.luckyRolls`), named in its toast. No paid slots 3-4 in the store (6 passes only, v4072); if slots 3-4 come, the money session wants them earned (e.g. slot 3 ~150,000 coins or a Growth Spurt gate), or a plain LOCKED line with no Robux price. Not built yet: needs the owner's call.


## Part 7: Run Cards removed (15 Dec, saved v4105; owner: "lets remove runcards completely")
Not Play-tested, not published. Backups: ServerStorage.Removed_15Dec_RunCards (RunCardService, RunCardsClient, RunCardTip + CallersBefore = every edited caller as it was).

**Gone:** the CHOOSE A CARD pick after an alter (ActionService no longer grants picks), the "RUN CARDS · N picks" right-column card, MY BUILD (Physique), the Hall of Fame Legacy-card pick and its texts (HallChoiceClient chip, "+1 extra card", "Run Cards" under RESETS), the service in Main, UIBus / OwnTag / Story moment lists, the admin resend, and Run Card mentions in the Gem update texts (LiveEvents, launch cutscene). Config.RunCards stays (its art feeds Skins and the tutorial's muscle cards, and it adds the cards players already hold).

**Earned value kept** (ServerScriptService.RunCardsSunset, once per save on join, `runCards.sunset`):
- cards already WORKING (this run's cards + active Legacy cards) keep their boosts (EXP, stamina, coins per rep, trainer power). LEGEND mode never clears them, so they don't expire;
- every pick still waiting (runCards.pending + Hall of Fame legacy picks) = **25,000 coins** (RunCards.EmptyPoolCoins, the game's own price of a pick with no card left);
- every switched-off (stored) Legacy card, and any card id that no longer exists (old talents) = **1 LUCKY gene roll** (3 DNA tokens).

**The alter moment** keeps its cutscene and title card, which already says what it gave ("ALTER n: NAME · Gains xN · +DNA"); it now ends there instead of opening the pick. No new popup (gameplay notifications are muted, owner rule), so the conversion is silent too: the coins / DNA counters go up.

**Owner should test:** an alter ends on its title card with no pick; an old save with waiting picks gets the coins / DNA once; the Hall of Fame screen has no Legacy-card lines.

**Override (owner, via the money session, after v4105):** "Remove any boosts or things that we already removed". Held and active Legacy cards no longer work (Config.RunCards.Retired, Server.RetiredSweep: clears them once, flat 5,000 coins if you had any). RunCardsSunset is unchanged and doesn't clash: it only pays for waiting picks / stored Legacy cards / dead ids, and RetiredSweep clears what's left. Don't add code that reads held cards again.
