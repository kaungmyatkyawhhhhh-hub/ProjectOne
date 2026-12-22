---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 GYM ARC Prompts - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-12 GYM ARC - Is the tutorial too long (funnel) + shorter chapter 1 prompt

### GYM ARC: is the tutorial too long? (12 Nov, funnel data)

Owner: "can it also be because tutorial is so long".

#### Data (Creator Hub funnels, last 7 days, read 12 Nov)
- **FirstGrowthSpurt:**
  - 29,944 new players; **58.5% reach Growth Spurt 1** (cohort average 61%, +23.9%).
  - Drops: walk to bench 13.5%, bench reps 12.3%, crunch step 14.1%.
- **GrowthSpurt2** (the tutorial's Chapter 1: Benny, Trainer Agency, Trainers, Beach, Coral, Genetics, Inventory, Stats, core/legs/back):
  - only **53.4% of those who finish Growth Spurt 1 reach Growth Spurt 2** (cohort 54.5%, flat).
  - **The biggest drop is right after Growth Spurt 1: 18.5% quit before 25%.** That's where the Benny fight, the Agency tour and the menu tours happen.
  - Then 10-15% more quit at every quarter.
- **Overall:** about 31% of new players reach Growth Spurt 2. The tutorial (until Growth Spurt 2) takes ~23 minutes; average playtime is 13.4 min.

#### Answer
Yes. The FIRST part (to Growth Spurt 1, ~5 min) is fine now. The long part is Chapter 1: ~18 more forced steps over ~18 minutes, half of them menu tours (Agency, Trainers, Genetics, Inventory, Stats) that stop the training. Half the players who get there leave.

#### Fix (Chapter 1 = only what's fun: grow, beat a bully, new gym)
```text
GYM ARC – SHORTER TUTORIAL CHAPTER 1. Read Brain/00 BRAIN.md first. Do NOT publish. TEST save. Phone first.

DATA (funnels, 7 days): 58.5% of new players reach Growth Spurt 1, but only 53% of those reach Growth Spurt 2 (Chapter 1). The biggest drop is right after Growth Spurt 1 (18.5% quit before 25% of the goal), then 10-15% at every quarter. Chapter 1 takes ~18 minutes with ~18 forced steps, half of them menu tours that stop the training.

CHANGE (Config/Onboarding Steps after Growth Spurt 1; step NUMBERS must not move: a removed step stays in the list as an auto-finished step like "Trainers" (done = seconds 1, timeout 2), so saves never jump):
1. KEEP as forced steps: BeatBenny -> GoBeach -> MeetCoral -> the beach training (chest, core, legs, back) -> FillSpurt2 -> Grow2. That's the fun: a boss, a new gym, growing.
2. MAKE AUTO-FINISHED (no forced stop): GoAgency, Genetics, Inventory, Stats. Their teaching moves to the existing unlock guides / NEXT GOAL chip as ONE tip each, shown only off a machine, when it matters:
   - the Trainer Agency: the first time the player has 150+ coins after Benny ("Your first trainer roll is free! GO TO AGENCY"), as the NEXT GOAL chip, not a stop;
   - Genetics: after Growth Spurt 2;
   - Inventory: the first time they get an item;
   - Stats: never forced (the Physique window is on the Growth Spurt card).
3. FASTER GROWTH SPURT 2: lower its goal so a new player reaches it in ~8-10 minutes of training (now ~18). Check Config/GrowthSpurts (EarlyGrowthSpurts from 5 Nov) and measure it with a fresh test save on Auto/fast taps; report minutes before/after.
4. Every Chapter 1 step: one short Coach Dex line (part 3 already did this), never a window opening by itself while training.
5. Analytics: keep the funnel event names; add one event "Tutorial_Chapter1_Done" with the minutes taken.

TEST: fresh test save, play from join to Growth Spurt 2 with a timer. Target: Growth Spurt 1 in ~5 min, Growth Spurt 2 in ~15 min total, with no menu forced open. Report the times and the steps you saw. Write a Progress note.
```
After publishing: check the GrowthSpurt2 funnel after 3-4 days. **Target: 53% → 65%+ from GS1 to GS2.**

## 2026-11-12 GYM ARC - Like ratio 69 to 67 check + remaining lag prompt

### GYM ARC: like ratio 69% → 67% in one day (12 Nov check)

Owner: "the game went from 69% to 67% like ratio again in one day".

#### What the data says (Creator Hub + game page, 12 Nov ~13:20 MMT)
- **Votes:** 191 likes / 93 dislikes = **284 votes total**, so ~3 dislikes move the ratio 1%. 69 → 67 = about 6 more dislikes than likes in a day, out of ~5,000 new players. That's noise, not a trend.
- **Since the fixes (V1844, live 11 Nov 00:18):**

  | Metric | Change |
  |---|---|
  | Errors (last day) | 23,843, **−72%** |
  | Day 1 retention | **+21.5%** (7-day avg 6.98%, +34.8%) |
  | Avg playtime | **13.4 min (+44.6%)** |
  | Daily revenue | **+77%** |
  | New users | −21% (less traffic, not the fixes) |

- **Still bad:**
  - **client frame rate 36 FPS (−7.4%)**;
  - new re-entrancy loops in V1844: **5,902× Kit line 1433 `queue` (AbsoluteSizeChanged)**, 1,403× MachineHud `fitNeeds` line 299, 857× MachineHud `placeUnderTopbar` line 447 (SizeChanged), 789× Kit line 307 anonymous (AbsoluteSizeChanged), 184× task.defer.
  - The 10 Nov fix guarded each handler, but some OTHER handler on the same objects still changes sizes inside size events, and the error names whichever handler is at depth 80.

#### Decision
- Don't change the game because of the ratio. The real numbers went UP.
- Fix the remaining loops (FPS = the main dislike reason left).
- Judge the like ratio over a week, not a day.

```text
GYM ARC – REMAINING UI LOOPS (FPS 36). Maintenance fix only. Do NOT publish. TEST save.
Error report (V1844, last day):
- 5,902x "Maximum event re-entrancy depth exceeded for Object.AbsoluteSizeChanged when calling queue on line 1433 in ReplicatedStorage.Shared.UI.Kit"
- 1,403x the same for Object.TextBoundsChanged when calling fitNeeds on line 299 in ReplicatedStorage.Shared.UI.MachineHud
- 857x the same for Object.SizeChanged when calling placeUnderTopbar on line 447 in ReplicatedStorage.Shared.UI.MachineHud
- 789x the same for Object.AbsoluteSizeChanged when calling anonymous function on line 307 in ReplicatedStorage.Shared.UI.Kit
- 184x "Maximum re-entrancy depth (80) exceeded calling task.defer"
The 10 Nov guards stop each handler from re-running itself, but the event still re-enters: some handler writes Size / Position / TextSize / AutomaticSize INSIDE a size or text-bounds event of the same object (or its parent), which fires the event again.
Fix at the root:
1. Find every GetPropertyChangedSignal("AbsoluteSize" / "Size" / "TextBounds") and every .Changed in Shared.UI (Kit, MachineHud, RightColumn, HudBottom, TopBar, SideMenu) and the HUD scripts.
2. A handler must NEVER write a property that fires the event it listens to, on the same object or an ancestor. Measure in the event, write later: collect into one "layout dirty" flag and apply all writes once per frame in a single RunService.Heartbeat (or PreRender) step, and only when the value really changed (compare, with a 1 px tolerance).
3. Kit line 1433 (`queue`, the text-fit fallback): drop the AbsoluteSize listener. Re-check fit only when Text changes and when the screen size changes (one global camera ViewportSize listener, debounced 0.2 s).
4. MachineHud placeUnderTopbar (447): compute from the topbar inset + viewport only; never react to the panel's own SizeChanged.
5. Kit line 307: same rule.
Test: Play on phone emulation (iPhone SE size + a big tablet), train 3 minutes, open/close every window, rotate between 2 sizes. ZERO re-entrancy / task.defer errors in Output. Report the script time (MicroProfiler or Developer Console > ScriptProfiler) before / after for the HUD scripts and the FPS on a phone-size emulation.
```

## 2026-11-13 GYM ARC Prompt - Debate-kids fixes (lag, fair money, together, PvP)

### GYM ARC Prompt: debate-kids fixes (lag, fair money, play together, PvP, servers)

From [[2026-11-13 GYM ARC - Debate kids simulation]]. Do them in this order; each is its own commit + Studio save; owner publishes.

1. **Lag pass (phones):** measure first (MicroProfiler / Stats on a phone-size test, memory and FPS in the town, gyms and Gem Mine), then: auto low-end mode on touch devices (LowEnd module already exists: make it default on phones), StreamingEnabled tuning / stream out the far town, merge or cut small parts, cap particles and lights, no new high-triangle models. Target: steady 30+ FPS on a low-end phone. Report before/after numbers.
2. **Fair money:** no full-screen pack before Growth Spurt 2 (or 10 min); remove "worth X / save %" and "30 min only" timers from every offer; add one free daily boost (e.g. 15 min x2 EXP from the daily reward); check no feature is Robux-only.
3. **Play together:** a JOIN FRIEND button (friends in other servers, TeleportToPlaceInstance); SPOT ME: stand by a friend's machine and press SPOT for +EXP to both; crew gym sessions (crew members in the same gym get a small shared bonus).
4. **Real PvP arm wrestling:** challenge any player at a table (both accept), the existing tug-of-war, a ranked score and a weekly board; posing show results partly voted by players in the server.
5. **Servers:** fill the fullest server first (matchmaking), test 12-slot servers, keep NPC gym regulars.
