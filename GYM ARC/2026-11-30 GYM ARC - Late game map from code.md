# GYM ARC late game: map from code (read 30 Nov 2026)

Source: Studio place 80031260599632, read-only. Studio was in Play mode during the read (someone else's session), so server scripts were read as Source text through the Server datamodel and config numbers were computed by requiring the config modules. Nothing was written, played, stopped or saved.

Paths: configs = `ReplicatedStorage.Shared.Config.<Name>`, server = `ServerScriptService.Server.<Name>`, clients = `StarterPlayer.StarterPlayerScripts.<Name>`.

Live state at read time (`LiveEvents.Unlocked`): HallOfFame, GemAlters, GemMine, RunCards, StarTrack, ElementAlters = true. Christmas = false (launch set for 5 Dec 15:00 UTC). `Alters.LastAvailable()` = 25.

Note on heights: many comments still say 7'0". The code says the last Growth Spurt is 6'0" (`GrowthSpurts.MaxHeightInches = 72`), each alter adds 0.8", Alter 25 = 7'8" (92"), Alter 30 would be 8'0".

---

## 1. The progression spine

| Step | Goal (every one of 6 muscle groups) | Time (from code comments) | What it opens |
|---|---|---|---|
| Tutorial | `Config/Onboarding` (not read) | not read | - |
| Growth Spurt 1 | level 9 = 24.7K EXP a muscle | ~2 min | Trainers, Beach Gym (after beating Benny), poses, crews, Local Show |
| Growth Spurt 2 | level 24 = 101K | ~5 min | Gear, arm wrestling tables, Regional Show |
| Growth Spurt 3 | level 35 = 185K | ~5 min | Pro Gym (beat Coral), auras, Pump Shop |
| Growth Spurt 4 | level 37 = 203K | ~5 min | National Show, basketball court, 2nd trainer slot (`Trainers.SpurtSlotAt = 4`) |
| Growth Spurt 5 | level 41 = 241K | ~5 min | Powerlifting Gym (beat Dante), Pro Card Qualifier |
| Growth Spurt 6 (6'0", last) | level 47 = 304K | ~5 min | Universe Championship, Body Alters |
| Alter 1 to 15 | 5.1M up to 77.6M EXP a muscle | Alter 2 ~17 min, 11 ~27, 14 ~53, 15 ~75 (comment in `Config/Alters`). Alter 1 not stated for the current tuning. My sum: about 7 hours | skin each alter, Run Card pick on odd alters, Strongman Yard at Alter 2 (beat Hank), Golden Era Gym at Alter 8 (beat Magnus), Vince at Alter 12, tier title + aura + DNA at 5 / 10 / 15 |
| Hall of Fame goal | level 902 = 81.4M a muscle after Alter 15 | ~75 min | first star |
| Alter 16 to 20 (Gem) | 159M to 219M | 80 / 85 / 90 / 95 / 100 min in the Gem Mine (2.7x longer outside it) | Gem skins, Flint (15), Ruby (17, Ruby Wraps look), Onyx (19), entering at Alter 20 gives 2 stars + 2 legacy cards |
| Alter 21 to 25 (Elements) | 230M to 280M (+5% EXP each) | no time in code. My estimate ~100+ min each | Frost / Storm / Lava / Toxic / Plasma skins, AlterElements title + aura at 25 |
| Alter 26 to 30 (Legend) | defined, no textures | unreachable ("COMING SOON") | - |

Growth Spurt total: `GrowthSpurts.Targets = { 2, 5, 5, 5, 5, 5 }` = 27 min of lifting. Each spurt resets muscles to 0 and gives a permanent EXP bonus (x1.36 up to x4.3).

Body Alters (`Config/Alters`, `PlayerData.Alter`): 30 defined in 6 tiers of 5, 25 reachable. An alter keeps 25% of each muscle's EXP (`KeepShare = 0.25`), puts on the new skin, adds +15% EXP (`Bonus = 1 + 0.15 x highest`, so x3.25 at 15, x4.75 at 25), +0.8" height and +1% head size. Nothing else changes.

Hall of Fame rebirth (`Config/HallOfFame`, `PlayerData.EnterHallOfFame`, `HallOfFameService.Enter`):
- When: Alter 15 or higher AND every group at level 902. Past Alter 15 it is always ready.
- Resets: muscles to 0, alters to 0 (their EXP bonus goes), Growth Spurts to the star's start (3 for stars 1 to 3, 4 for stars 4 to 9, 5 from star 10), this run's Run Cards.
- Kept: coins, trainers, titles, auras, gear, passes, alter skins as looks, every gym, 1 Run Card per star as a legacy card (max 3 active).
- Gives: EXP x2 at star 1 rising to x4.5 at star 10, then +15% a star with no cap; +10% coins from star 3, +20% from star 5.
- Stars possible: no cap. The Star Track is 15 long. Rewards you can see: star 1 bronze tag, HALL OF FAMER title, free trainer roll, Alter Skip. Star 2 silver tag, RISING STAR, Silver Star aura, spurts claim themselves. Star 3 Hall of Fame trainer agency. Star 4 Star Belt + Wraps. Star 5 gold tag, GOLDEN STAR, Gold Star aura. Star 6 profile star frame + gold statue base. Star 10 diamond tag, LEGEND, Diamond Star aura. Star 15 IMMORTAL title. Stars 7, 8, 9, 11 to 14 and 16+ give only a bigger EXP number and one more legacy card.

After that:
- Plate Forge (`Config/PlateTiers`, `PlayerData.BuyPlateTier`): Bronze to Diamond, 50K / 100K / 200K / 400K / 800K / 1.6M coins (3.15M total). Each tier is 13 heavier steps, gated by the CURRENT EXP of the machine's main muscle: 250M / 700M / 1.9B / 5.3B / 14.5B / 40B. Steps give NO extra EXP (`gains = top.gains`), only +9% coins a tier and a bigger number on the bar. An alter drops the muscle to 25% and the Hall of Fame to 0, so plates and stars fight each other.
- Top 3 on the star board = Olympian (section 5).
- Story ends at chapter 9 (Onyx, Alter 19). Onyx's last line teases the elements but no Elements bully exists.

### Where the LAST new thing is
- Last new gym: Gem Mine, at Alter 15 or with any star.
- Last new machine weights: the 7 Gem weights need muscle level 274 to 346 (12.4M EXP). A player entering at Alter 15 already has level 880+, so every Gem weight is open the moment they walk in. The Gem Mine adds zero weight progression.
- Last new mechanic: Run Cards (Alter 1), Hall of Fame (Alter 15), Alter Skip (star 1), Plate Forge (Gem Mine).
- Last new look: Plasma skin and the AlterElements aura at Alter 25. For a star collector: IMMORTAL title at star 15.

### What a player with everything does in a session
Claim the login day, do 3 daily quests, collect playtime gifts, then hold the rep button on one Gem Mine machine. The only choices are: alter again (same machines, new skin), reset in the Hall of Fame and replay Growth Spurt 4/5 to Alter 15 with a bigger multiplier, or stay unreset and grind one muscle toward the next plate gate. Every 5 / 10 / 15 minutes a timed event pays coins worth under a minute of lifting.

---

## 2. What still changes session to session for a maxed player

| Thing | Script | Cadence | Reward | Visible to others? |
|---|---|---|---|---|
| Login calendar | `Config/Economy.Login`, `DailyService` | daily, 7-day loop, 1 grace day | 100 to 1,500 coins, scaled by lifetime EXP up to 25,000 on day 7; DNA token on days 4 and 7; "Dedicated" title once | no |
| Daily quests | `Config/DailyQuests`, `DailyService` | 3 a day from a pool of 12, reset 00:00 UTC, 1 free reroll | 300 coins each + 1,000 for all three | no |
| Playtime gifts | `Config/Playtime`, `PlaytimeService` | 15 gifts in the first 60 min of each day | 200 to 1,800 coins, shakes, creatine, 4 trainer rolls | no |
| Coach Dex repeatables | `Config/Quests`, `QuestService` | loop of 6 after the 12-quest chain | 700 coins (+1 shake on one) | no |
| Legend NPC | `Config/Legends`, `LegendService` | one visits every 20 to 30 min for 3 min | 500 coins + a title, once per legend (8 legends, then done) | title |
| Posing show (runway) | `Config/PosingComp`, `PosingCompService` | every 5 min | 1st 150 to 700 coins by your CURRENT Growth Spurts, 2nd 60%, 3rd 40%; `posingWins` stat; titles at 1 / 10 / 50 wins | winner broadcast to the server, Posing wins board, profile |
| Powerlifting meet | `Config/Powerlifting`, `PowerliftingService` | every 10 min for 60 s | +20% EXP on the platform machines. No ranking, no winner | judge lights inside the gym |
| Strongman Showdown | `Config/Strongman`, `StrongmanService` | every 15 min for 120 s, Truck Pull and Atlas Stones in turn | 1,500 / 900 / 500 coins, 100 for joining; `yardWins`; YARD KING title on the first win | yard scoreboard, "LAST YARD KING" (lost when the server closes), profile |
| Mega Gift Lift | `MegaLiftService`, `Config/Advent.Lift` | every 10 min, only while the Christmas event is on (not launched yet) | 5 Candy Canes, +20 if the server finishes it; a server-wide EXP boost | co-op, no ranking |
| Advent calendar | `Config/Advent`, `AdventService` | daily 1 to 24 Dec | coins, canes, items, DNA, a title, 2 alter skins, a Santa hat | the looks |
| Seasons | `Config/Seasons`, `SeasonService` | Halloween 15 Oct to 2 Nov, Winter 10 Dec to 6 Jan, Summer 15 Jun to 31 Aug | x1.25 coins, a title for 200 reps, gym decorations | title |
| Fastest run board | `ActionService`, `Config/HallOfFame.Week` | weekly, resets Monday 00:00 UTC | none. A row on a board in the Hall | board |
| Muscle of the Day | `Config/MuscleOfTheDay` (not read in detail) | daily | +100% EXP on one muscle | no |

Scale check: a top Gem weight pays 30 coins a rep before boosts (46 on Diamond plates), coin boosts cap at x4, a rep takes about 1.05 s. So 1st place in a posing show (700) is about 23 base reps, and a Showdown win (1,500) is about 50. Coins buy plate tiers, trainer rolls and DNA tokens. No event gives EXP, a star, a rank or a unique look. Every repeatable reward is coins or a one-time title.

A Hall of Famer earns SMALLER show prizes: the prize row is picked by `PosingComp.ShowFor(data.growthSpurts)` and a rebirth puts Growth Spurts back to 3 to 5.

---

## 3. What other players can see of you

- Player list: `leaderstats.Strength` (NumberValue) = `Muscles.TotalExp(data.muscles)`, the 18 muscles' CURRENT EXP (`PlayerData.setStrength`). `LeaderboardClient` draws its own panel: rank in this server, head, name, Strength. It is the only stat. It falls to 25% on an alter and to 0 on a Hall of Fame entry, so a fresh star 10 ranks under a new player.
- Over the head:
  - `TitleTag` billboard (`TitleService.updateTag`): rarity disc, "PEAK 7'0" ★n" in the star tier colour (`HallOfFame.PeakText`), the equipped title. Legendary titles shine (`OverheadTitleClient`).
  - `CrewTag` "[TAG]" (`CrewService.updateTag`, 40 studs).
  - Alter pill "ALTER n · skin" from the character attributes `AlterNumber` / `Alter` (`BodyService`, `OverheadTitleClient`).
  - Top 3 only: crown, "OLYMPIAN · TOP n" line, laurel aura, chat tag (`TopRankClient`).
- The body itself: height, muscle size, alter skin or variant, aura, gear, star belt and wraps, trainers following.
- Profile card (tap a player; `ProfileService.build`, `ProfileClient`): name, stars, title, membership tier (by lifetime reps: Silver 500, Gold 2,500, Platinum 10,000, Diamond 30,000), crew, strength, height with peak, alter, total reps, BEST LIFT, posing wins, strongman wins, playtime, 3 best trainers, collection counts (titles / auras / skins), badges, CHALLENGE (arm wrestle), VIEW STATUE.
- Statues: plaza statue = the strongest lifter in the game (`ShowOffService`, store `LeaderboardV1_Total`, uses best physique `data.alter.best`). Hall of Fame: 3 marble statues of the top 3 by stars (global). Your own statue on the middle stage is shown to your client only; others see it for 60 s through VIEW STATUE.
- Boards in the world:
  - `Workspace.LeaderboardWall` above the front desk: top 5 per muscle group, global (`ShowOffService`).
  - `LeaderboardPanel` boards in the Starter Gym, Pro Gym and town plaza, top 25, global (`LeaderboardService`, stores `LB2_<id>`): Biggest, Strongest lifter (best lifetime EXP ever), Tallest, Most reps today (daily), Posing wins, Arm wrestling wins, Alters. Fastest run (weekly) stands in the Hall.
  - Hall of Fame top 10 all time, global (`LB2_HallOfFame`).
  - Powerlifting record board: all-time #1 per lift (global) and top 3 in this server.
  - Strongman scoreboard, runway screen, court scoreboard: this server, live only.
  - Top 25 crews: in the Crew panel only, global.
- Server-wide messages: the Hall of Fame ceremony (`FireAllClients "Ceremony"`), runway results and winner toast, the chat line "<name> entered TITAN MODE!" (`ItemService`), emotes and screams, live-event launches. PR bell and record toasts reach only players inside the Powerlifting Gym; Showdown messages only the yard. There are no cross-server announcements (MessagingService is used only for data erasure).

---

## 4. Every place a player meets another real player

| Place | PvP or NPC | Is strength decisive | Winner gets | Persists where | Reset |
|---|---|---|---|---|---|
| Arm wrestling (`ArmWrestleService`, `Config/Social.ArmWrestle`) | real PvP when two sit down or through Profile > CHALLENGE; otherwise 3 NPCs and the story bullies | yes, almost fully. Strength = `Story.PowerOf` (1 + spurts + 2 x alter + 4 x stars, best run counts) x arm look (1 to 1.5) x arm gear. Each tap pushes by your share of the two strengths; taps capped at 12 a second | 150 coins + 40 XP to biceps and forearms (loser 5 coins + 20 XP) | `stats.armWins`, the Arm wrestling board (global, all time), titles at 10 wins and for beating Big Lou | none |
| Posing show, runway mode (`Runway.Enabled = true`) | up to 8 players in ONE group, NPC models fill to 4 sized 85 to 105% of the biggest player; other players vote 1 to 5 stars, NPCs and 3 judges vote by size and balance | partly: NPC and judge votes follow size; player votes are free | 150 to 700 coins, `posingWins`, `posingTrophies` | Posing wins board (global, all time), profile, winner toast | none |
| Basketball 1v1 (`CourtService`, `Config/Court`) | PvP; a bot steps in after 12 s alone | barely: arms and shoulders widen the shot window by 0.06, a dunk needs 6'0" | 700 coins (175 for losing, x0.6 against the bot), `courtWins`, COURT KING title at 5 wins | nowhere public (no board, not on the profile) | none |
| Strongman Showdown | PvP race, players in the yard only | no. Score = number of reps x a constant. Weight and strength are not in the score | 1,500 / 900 / 500 coins, `yardWins`, YARD KING title | profile STRONGMAN WINS, the yard board until the server closes | none |
| Powerlifting meet | not a contest | - | +20% EXP for everyone on the platform | - | - |
| Powerlifting record board | async PvP by heaviest weight on PLSquat / PLMonolift / PLBench / PLDeadlift | capped: the top weight (875 lb squat and deadlift, 595 bench) needs muscle level 262, which every player past Alter 2 has. Above that only bought plate tiers count (max 1,397 / 955). Ties go to whoever was first. Gem Mine machines have `lift = nil` and never count | a flash, white judge lights, a toast inside the gym | DataStore `PowerliftingRecords_v1` top 3 per lift, all time | none |
| Crews (`CrewService`) | async, crew against crew | score = each member's CURRENT muscle EXP + 1,000,000 x Growth Spurts, summed (max 8 members) | nothing. No reward code exists | Top 25 crews list in the panel (`CrewLeaderboardV1`) | none; the score falls when members alter or rebirth |
| Leaderboards (8 boards) | async | Tallest (92"), Alters (25) and Biggest (look stops at the mass monster) all end in ties at the cap. Arm wins counts NPC wins too (`armWins` is raised for any win), so it is a farm count | nothing for any place | global stores | Most reps = daily, Fastest run = weekly, the rest never |
| Hall of Fame star board | async | no. Stars = number of rebirths; ties go to whoever got there first, forever | top 3: +15 / +10 / +5% EXP and coins, crown, chat tag, laurel aura, statue; Olympian title, badge and skin for good | global, all time | never |
| Spotting, workout together, friend boost | co-op | - | small coin and EXP bonuses | - | - |

Summary: the only live head-to-head where the bigger player wins is arm wrestling, for 150 coins, with no rating, no streak, no opponent on record and a board that mixes in NPC wins. Nothing has a season. The one weekly board pays nothing.

---

## 5. Rank-like systems

1. **Top Ranks / Olympian** (`Config/TopRanks`, `TopRankService`, `TopRankClient`). The top 3 of the Hall of Fame all-time board. Board value = `stars x 1e10 + (1e10 - 1 - time reached)` (`HallOfFameService.encodeBoard`), cheat-checked by `HallOfFame.Plausible`. `TopRankService.Recompute` runs every 300 s, reads `HallOfFameService.Top()`, sets the Player attribute `TopRank` (1 / 2 / 3) and `BoostService.SetPlayer(player, "TopRank", ...)` for +15 / +10 / +5% EXP and coins. Shown as a crown, the line "OLYMPIAN · TOP n", a laurel aura, the chat tag "[👑 TOP n]" and coloured rows on the Hall's board. First time: `PlayerData.EarnOlympian` sets `data.olympian.earned`, which gives the Olympian title, badge 1363293758019677 and the Olympian skin. At most 3 players in the whole game hold it.
2. **Hall of Fame stars** (`data.fame.stars`, `HallOfFame.StarsOf`, `HallOfFame.TierOf`): Bronze 1, Silver 2 to 4, Gold 5 to 9, Diamond 10+. Player attribute `FameStars`. Shown over the head as "PEAK h ★n", on the profile, the Hall's top 10 board, the statues and the Star Track screen.
3. **Titles** (`Config/Titles`, `TitleService.Check`, `data.titles.owned` / `.equipped`): 68 titles. Categories: Social 24, Alter 13, Legend 8, Genetics 6, Physique 5, Activity 4, Seasonal 3, Growth Spurt 2, Trend 2, Secret 1. One is worn over the head; the profile shows the count.
4. **Posing divisions** (`PosingComp.Divisions`, `PosingComp.DivisionFor(height, alterTier)`): Bantam (to 4'4"), Middle (to 5'0"), Heavy (to 5'11"), Open, then Human / Stone / Metal / Gem / Elements / Legend by alter tier (Gem needs Flint beaten). Only the old judged show (`PosingCompService.runShow`) uses them, and it runs only when the live switch `Runway_Enabled` is off. With the runway on, divisions are never shown or used. The show names (Local to Universe) are only a prize table picked by current Growth Spurts.
5. **LVL**: `Muscles.Lvl(data)` = `LvlFromRaw(RawLvl(data))`, with `stats.levelBase` banking what spurts, alters and rebirths took. Since 1 Nov nothing shows a LVL ("remove the entire muscle level system"). Kept inside for re-rack coins and pacing (`stats.bestLevel`). What players see instead: STRENGTH = `Muscles.TotalExp(data.muscles)` (top bar, profile, crew list, `leaderstats.Strength`) and lifetime EXP = `Muscles.LifetimeExp(data)`, saved as `stats.bestExp` by `PlayerData.NoteBestExp`, shown on the Strongest lifter board. `Muscles.RawLvl` itself was not read.
6. **Membership tier** (`ShowOff.Tier(stats.totalReps)`): Bronze / Silver / Gold / Platinum / Diamond at 0 / 500 / 2,500 / 10,000 / 30,000 lifetime reps. Colours the profile card.
7. **Alter number**: `data.alter.highest`; the pill over the head and the Alters board.
8. **Plate tier**: `data.plateTiers` 0 to 6 (Standard to Diamond). Seen only as the plates on your bar.
9. Genetics grades exist (`Config/Genetics`, not read).

There is no skill rating, league, division you climb, weekly rank or per-lift rank anywhere.

---

## 6. Lifts

**Saved data.** There is no field called BestLift, PR, 1RM, squat, bench or deadlift. What exists:
- `data.machines[machineId] = { unlocked, selected, best, toastTop }` (`DataTemplate`, written by `PlayerData.SetMachine(player, machineId, unlocked, selected, best)`). `best` is the heaviest TIER INDEX ever lifted on that machine id, not pounds. It is set in `MachineService` (lines 824 to 831) when `tierIndex > (progress.best or 1)`; that also rings the PR bell and bursts the aura.
- `data.stats.bestSet` (most reps in one set), `data.stats.bestExp`, `data.stats.bestLevel`, `data.alter.best` (best physique: `{ muscles, spurts, alter, exp }`), `data.fame.weekBest = { week, seconds }`, `data.talents.prs` (Titan's Grip PR attempts this run).
- The profile's "BEST LIFT" is worked out each time by `ProfileService.bestLift(data)`: the largest `tier.weight` over every `data.machines[*].best`, skipping tiers with a `unit` or `label` (treadmill, bodyweight "+lb"), cardio and the Truck Pull. Shown as "1085 lb GEM SQUAT". It is one number, not per exercise.
- The Powerlifting board (`PowerliftingService`): `serverBests[lift][userId]` rebuilt on join from `machine.tiers[data.machines[id].best].weight` for machines with `machine.lift` (PLSquat and PLMonolift = Squat, PLBench = Bench, PLDeadlift = Deadlift). All-time top 3 per lift in DataStore `PowerliftingRecords_v1`, key `AllTime`.
- `LeaderboardService.heaviestLift(data)` still exists but nothing calls it: the Strongest lifter board was switched from heaviest weight to best EXP on 28 Oct.

**Choosing weight.** The server keeps `selected` (a tier index) per machine and lifts `Machines.LiftTier` = min(selected, `Machines.UsableTier`). A tier is usable when the machine's MAIN muscle level is at or above `tier.unlockLevel`, and for plate-tier steps when `tier.plateTier <= data.plateTiers`. Weights cost nothing. The client's weight picker (`Shared/UI/MachineHud`) was not read.

**Caps.** Every machine has a fixed ladder:
- Starter 12 weights (top needs level 95), Pro +7 (178), Powerlifting +7 (262), Gem Mine +7 (346 = 12.4M EXP).
- Then 6 plate tiers x 13 steps, +10% weight a tier.

| Machine | Top standard | Top with Diamond plates |
|---|---|---|
| Flat Bench (starter) | 315 lb | 513 |
| Comp Bench (PL) | 595 | 955 |
| Gem Bench | 735 | 1,189 |
| Squat Rack (starter) | 455 | 721 |
| Comp Squat / Comp Deadlift (PL) | 875 | 1,397 |
| Gem Squat / Crystal Deadlift / Gem Leg Press | 1,085 | 1,735 |
| Yoke Carry | 1,220 | 1,952 (the heaviest that counts) |
| Truck Pull | 15,000 | 24,000 (left out of BEST LIFT on purpose) |

The last step needs 40B EXP in that one muscle. For scale, the Alter 25 goal is 280M a muscle, and the code comment says a star 10 player with 2 Heracles trainers needs about 28 hours on one muscle for Diamond.

So weight is a lookup from muscle level, not something the player tests or attempts. Two players with the same muscle level and plate tier lift exactly the same number.

---

## 7. Where the loop stops giving anything new

**My judgement: at Alter 15 plus the first Hall of Fame entry, about 8 to 9 hours in.** A second, weaker ending is at Alter 25.

Evidence:
1. The last new gym (Gem Mine) and the last new mechanic (rebirth) both arrive at Alter 15. `Progression.Stops()` has nothing after the Hall of Fame stop except alter stops whose only item is "<NAME> skin", three bully fights and one aura.
2. The Gem Mine's weights are all unlocked on entry (need level 346, the player has 880+). The moment of "a heavier weight opened" never happens again except through plate steps, which give no EXP (`gains = top.gains`).
3. From Alter 2 to 25 an alter changes four things: a skin, +0.15 on a multiplier, 0.8" of height, a Run Card every second alter. The action is the same rep on the same machine, and the time per alter goes up (17 min to 100+ min).
4. A rebirth replays the same Growth Spurt 3/4/5 to Alter 15 content with a bigger EXP number. Stars 7, 8, 9, 11 to 14 and 16+ add nothing visible.
5. Every repeating event pays fixed coins sized for early players (150 to 1,500) against 30 to 46 coins a rep before boosts. None gives EXP, stars, rank or a unique look.
6. Competition, concretely:
   - The in-server rank is current EXP, which the game's own prestige systems reset to 25% or 0.
   - The Showdown ignores strength; the meet has no winner.
   - The record board, Tallest, Alters and Biggest boards all end in ties at a cap, decided by who got there first.
   - The star board is ordered by rebirth count with first-come tie-break, so a later player can never pass an equal earlier one, and only 3 players get anything.
   - Crew score pays nothing and drops when members progress.
   - Arm wrestling is the one strength-decided live duel and pays 150 coins with no rating.
   - No weekly or seasonal reset exists except Most reps (daily) and Fastest run (weekly), and neither pays.
7. Lifting has no attempt, no fail, no chosen risk: the weight is derived from muscle level, and there is no per-exercise record stored in pounds.

---

## Not found or not read (stated, not guessed)

- `Config/Onboarding`: tutorial length and steps.
- Time for Alter 1 under the current goals and for Alters 21 to 25: no number in code. The Alter 21 to 25 figure above is my estimate.
- `Muscles.RawLvl`, `Config/Genetics`, `Config/Trainers` detail, `Config/PumpShop` (coin sinks, gear), `Config/MuscleOfTheDay`, `StoryService`, `RivalService`, `QuestService`, `DailyService`, `RetentionService`, `TalentService` (only headers or the configs they run were read).
- The client weight picker.
- Live Creator Hub config values (`Runway_Enabled`, `HallOfFame_EXPScale`, event times): the defaults in code are reported; the published values could differ.
- No crew reward, crew war or crew season code was found. No board placement reward was found other than the Hall of Fame top 3.
- Minor config mismatch: `GrowthSpurts.Unlocks[2]` (fallback text) lists "2ND TRAINER SLOT" and "ARM WRESTLING" at Spurt 2, while `Trainers.SpurtSlotAt = 4` and `Config/Progression` puts arm wrestling at the start.
