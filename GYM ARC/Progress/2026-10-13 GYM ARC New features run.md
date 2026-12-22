---
date: 2026-10-13
tags: [gymarc, progress]
status: done
---
# 2026-10-13 GYM ARC New features run

Back to [[00 GYM ARC Home|GYM ARC Home]]

Seven tasks, run in order from the owner's prompt `GYM_ARC_new_features.md` (13 Oct). Also [[2026-10-13 GYM ARC Prompt - Pick audios]].

## Still open (as of 13 Oct)
- **Not saved to Roblox yet:** File > Save to Roblox, then File > Download a Copy to `Documents\GymArc_backups\GymArc_2026-10-13.rbxl`.
- Not tested: two real players (all tasks solo), the phone emulator, a real midnight quest reset, the spotting quest with two players, leaderboard data from several servers (needs the published game).
- Check FPS on a phone. Listen to the weak sound fits: CrowdOoh, RivalLose, DoorSlide, SkateGrind.

## Rules the run was built to
- Kids' game, mostly mobile: big buttons, short text, no emojis in the UI, no grunts, no real people, brands or copyrighted art. Monetization OFF: everything earned with coins or by playing.
- Reuse existing systems (machines, HUD, toasts, titles, statue, poses, NPCs, Config); every new number in Config (one table per feature); new builds in a Decor/Feature folder per area; keep 60 FPS on the phone emulator.
- Server-authoritative rewards, votes, scores and stats, with rate limits on every new RemoteEvent. Screenshots, `src/` export, PROGRESS.md and a commit after each task.
- (The prompt asked for empty SoundId fields; the owner then asked for sounds to be picked.)

## Report (run finished)
- **All 7 tasks done**, each tested solo in Studio (phone sizes checked with the phone-layout switch).
- **Rivals are an extra goal:** gyms already open by Growth Spurt, so beating a rival gives coins and a title and points to the next rival.
- **FPS:** no "before" number on the phone emulator exists. After all tasks in Studio (PC): day 9.2 ms CPU / 10.8 ms GPU per frame, night 8.7 / 3.4 ms. Night costs nothing extra. Please check on a phone.
- **Sound ids:** none left empty.
- **TRY FIRST:** 1) the town at night on a phone; 2) hire a trainer and bench; 3) beat Benny on the bench; 4) photo mode at a mirror; 5) buy a smoothie, leave and rejoin.
- Full report with every config value and screenshot name: PROGRESS.md in the repo (commit 63d7cd0).

## Sounds picked (owner's request)
- Every placeholder and every new sound slot now has a real id, only from Roblox's licensed library (ProSoundEffects, APM Music). Full list: [[GYM ARC - Music and Sounds]].
- New area music for the beach and the town; the area check knows the bigger gyms now.
- Listen first (weak fits): CrowdOoh, RivalLose, DoorSlide, SkateGrind.

## Task 1: Posing Competition (done)
- Rounds every 12 minutes (`Config.PosingComp.Interval`) on the beach stage: 60 s countdown banner and waypoint, max 6 players (`MaxPlayers`), NPC bodybuilders fill in under 2, three timed poses (score = size + group balance + timing), judges' 1-10 cards, audience vote (not for yourself), podium, coins, the "Posing Champion" title, and the winner becomes the statue. Details: [[GYM ARC - Posing Competition]].
- New stage pieces in `Feature_PosingComp`: taped marks, a 3-step podium, a scoreboard screen. The stage's old Montserrat backdrop text now uses the game's fonts.
- Tested solo in Studio (perfect taps won 30 points; vote, podium, title, coins, statue all worked; no errors). Not tested: two real players, the phone emulator.
- Commit: 7761f14

![[GYM ARC/Screenshots/posing_3_contestants_score_cards.jpg]]
![[GYM ARC/Screenshots/posing_podium.jpg]]

## Task 2: Daily quests + login streak (done)
- 3 daily quests per player from a pool of 12 (reps by muscle or total, spotting, treadmill, posing, arm wrestling, muscle groups), reset at 00:00 UTC, tracked automatically; a Quests tile in the side menu with CLAIM, one SWAP a day and a +150 bonus for all three. Details: [[GYM ARC - Quests and Muscle of the Day]].
- The login streak is now a 7-day calendar with a CLAIM card on join; day 7 = 300 coins, a DNA token and the "Dedicated" title; missing a day starts again at day 1. Details: [[GYM ARC - Economy and Daily Rewards]].
- Tested solo (claims, swap limit, day 7, quest progress); no errors. Not tested: the spotting quest with two players, a real midnight reset.
- Commit: f9f6f1e

![[GYM ARC/Screenshots/daily_quests_panel.jpg]]
![[GYM ARC/Screenshots/streak_popup_day7.jpg]]

## Task 3: Arm wrestling (done)
- Two tables now (a new one in the pro gym), the machines' OCCUPY prompt and sign, NPC opponents to pick from (easy / medium / hard), a big TAP button, 8 s matches (`Config.ArmWrestle.MaxTime`), a 15 taps/s cap, a capped strength bonus (biceps + forearms + grip), a little EXP (less than a machine), and the "Arm Wrestling King" title. Details: [[GYM ARC - Arm Wrestling]].
- Fixed: pins against an NPC never counted ([[GYM ARC - Bug - Pins against an NPC never counted]]).
- Tested solo against the NPCs (pick, countdown, tapping, pin, win, title, coins, quest); no errors. Not tested: two real players.
- Commit: d1b3b0c

![[GYM ARC/Screenshots/armwrestle_vs_npc_live_bar.jpg]]
![[GYM ARC/Screenshots/armwrestle_win_screen.jpg]]

## Task 4: Leaderboards (done)
- Updated every 90 s from OrderedDataStores (daily key for today's). Six boards (Biggest, Strongest, Tallest, Most reps today, Posing wins, Arm wrestling wins), top 10 with headshots and "Your rank", on walls in the starter gym and the pro gym and a stand in the town plaza. Details: [[GYM ARC - Leaderboards and Statue]].
- Tested with example data on all three walls; the real read works (the new boards start empty). Not tested: real data from several servers (needs the published game).
- Commit: a518a47

![[GYM ARC/Screenshots/leaderboards_starter_gym.jpg]]
![[GYM ARC/Screenshots/leaderboards_town_plaza.jpg]]

## Task 5: Smoothie bar (done)
- Owner's answers: [[2026-10-13 GYM ARC Prompt - Task 5 answers and continue]].
- Protein Shake, Energy Smoothie, Chicken & Rice and Coconut Water (beach only) as timed boosts (Shake +20% EXP 5 min; Energy stamina refill 50% faster 5 min; Chicken & Rice +10% both 10 min; Coconut faster cardio 5 min; one per type, buying again extends up to a max; boosts pause while away) at the pro gym's smoothie bar (new menu board), a starter gym cart and a beach coconut cart; HUD timers. Details: [[GYM ARC - Energy Shakes]].
- Fixed in testing: [[GYM ARC - Bug - Smoothie boost charged when already full]], [[GYM ARC - Bug - Paused smoothie boosts wiped before the restore]].
- Commit: 0815b75

![[GYM ARC/Screenshots/meals_shop_panel_starter_cart.jpg]]
![[GYM ARC/Screenshots/meals_drinking_shaker.jpg]]

## Task 6: NPC rivals (done)
- Benny (starter gym, bench), Coral (beach gym, arm wrestling) and Dante (pro gym, squat), each with a challenge card, a title and coins. Rivals are an extra goal: gyms already open by Growth Spurt. Owner rules: kid-friendly, no insults; one fixed NPC size rule (rivals never grow or shrink). Details: [[GYM ARC - NPC Rivals]].
- Also fixed: [[GYM ARC - Bug - Tutorial path target nil]].
- Commit: 01aa58d

![[GYM ARC/Screenshots/rival_card_benny.jpg]]
![[GYM ARC/Screenshots/rival_win_benny.jpg]]

## Task 7: emotes, trainers, day / night, photo mode (done)
- A) Victory wave pose (the four flex poses were already there). B) [[GYM ARC - Personal Trainers]] instead of pets. C) [[GYM ARC - Day and Night]]. D) [[GYM ARC - Photo Mode]].
- Fixed in testing: [[GYM ARC - Bug - Trainer hair fell off]], [[GYM ARC - Bug - Trainer stood inside the next bench]], [[GYM ARC - Bug - Trainer desks built in the air]], [[GYM ARC - Bug - Photo mode missed the mirror wall]], [[GYM ARC - Bug - Photo mode froze without the player module]].
- Also in D: photo mode at mirrors and the posing area (hide HUD, orbit, pick a pose). C: full day 20 min (`Config.DayNight.Length`), lamps and signs on at night.
- Commit: 63d7cd0

![[GYM ARC/Screenshots/trainers_cheering_bench.jpg]]
![[GYM ARC/Screenshots/town_night_street.jpg]]
![[GYM ARC/Screenshots/photo_mode_mirror.jpg]]
