---
tags: [gymarc, founder, queue]
updated: 2026-12-05
---
# GYM ARC: founder queue (Claude runs the game while the owner is away)

Owner, 5 Dec 2026: "Become me, the founder of the game. I will be gone for a week or a month ... no resting time". Targets: D1 20%+, playtime 30+ min, payers 3%+, 1,000+ CCU that keeps growing without ads; professional, never sloppy; "Test, Fix, Loop again till perfectism. New feature? These again. For everything." Plan and honest reality check: [[Progress/2026-12-05 GYM ARC - Owner targets plan (20% D1, 30 min, 3% payers, 1000 CCU)]].

## How a shift works
1. Read `Current State.md`, this queue, `Decisions.md` (tail), `Brain/00 BRAIN.md`, the Playbook rules note.
2. Check `Founder lock.md`: if it says a shift started under 2 hours ago and isn't marked done, stop (another shift is working in Studio).
3. Write the lock (start time). Take the TOP open item. Test → fix → re-test in Studio (GYM ARC Studio only, placeId 80031260599632) until it's right, at phone size 844x390.
4. Log it: Decisions entry, Lessons if a mistake, tick the item here with the date, add any new items found. Save the place (save_place, never a publish unless the item says so). Commit + push.
5. Next item. At the end: rewrite `Current State.md`, mark the lock done.
6. **Improve the founder (owner, 5 Dec: "i am just a beginner ... u have to be me but BETTER and keep improving 'me'").** Last step of every shift: add 1-3 lines to "Founder playbook" below — what a better founder would have done this shift (a check that caught a bug, a wrong assumption, a faster test). Short prompts from the owner mean: guess the full intent, aim higher than the words.

## Founder playbook (grows every shift)
- (5 Dec, owner: "test after everything like alot of stuff is done") Workers build in Edit only (each patch compile-checked with loadstring) and log how to test each change in `Progress/2026-12-05 Worker log.md`; the main session runs ONE Play pass for the whole batch, sends bugs back, then publishes. No worker Play tests: they block every other worker's edits.
- (5 Dec, owner) The founder runs parallel worker sessions like the owner ran Claude: play, spot bad details, send each worker a detailed prompt (what's wrong, the owner's preferences, files, done means), review their screenshots before accepting. Only the main session publishes, after every worker reports a checkpoint.
- (5 Dec) One Studio window = one Play at a time and no Edit patches while anyone plays: workers mostly wait on each other. For real parallel work, each worker gets its own Studio window on the same Team Create place (open them while the owner is away; two windows of one place both sync).
- Data before opinion: read the funnel / error report before deciding what to build (Brain: Data first).
- A decision already in `Decisions.md` stays unless a number or a test shows it's wrong; then write the new decision with the reason.
- Look at every screen as a 10-year-old on a phone: anything that looks like a glitch IS a bug (a half-see-through ghost, a cut-off word, two things overlapping).
- Save the place before big work (save_place is a version, not a publish).
- (shift 1) Test with the join queue ON (a free roll, Dex, Benny all fire at join): most pile-ups only show when two systems start at once. After any fix, re-run the same join and look at the first 20 seconds.
- (shift 1) "X is inside Y" in a screenshot: measure world boxes first (GetPartBoundsInBox). Twice it was only a camera angle; a real 0.1-stud overlap (a loose plate) was found by the same check.
- (5 Dec) Shifts run on Opus 5.5, medium effort (owner). The 01:57-05:57 UTC shifts failed on a Fable usage limit: when a lock is stale, check the task's runs before assuming work was done.
- (shift 2) Read the right column as the player: which card wins, and is it their goal? Card priorities set for one event (a countdown at 90) can hide the main goal for a whole day.
- (shift 1) A body shot at FOV 70 needs camera distance >= 1.1x the body height, or the phone top bar eats the head.
- (shift 3) Before touching data in Studio, read the console's first PlayerData line: no "temporary data" = it's the owner's REAL save. One wrong attribute combo wrote test values into it (restored from DataStore versions).
- (shift 3) An admin-made player is not a real player: strong trainers and genetics turned 60K EXP into 13.7M in a minute. Use the built-in test presets (TestSpurts, TestMuscleShare) on FreshPlayer for timing runs.
- (shift 4) A screenshot taken right after an execute_luau call can show a different camera than the player's: take the screenshot FIRST, measure after.
- (shift 4) Play the run by the game's own hints (strip -> WHAT TO TRAIN -> GO), not by teleports: a stalled bar with no hint only shows that way.
- (shift 5) `TestPhoneSize` is a Vector2(844, 390) (and `TestInput` = "Touch"); `true` is ignored and you test the PC layout. Read the console's "HUD layout = phone" line before trusting any screenshot.
- (shift 5) Before tuning a reward ladder, check the player can SEE it: grep where its timer is drawn and whether that row is Visible.
- (shift 5) Read a feature's own design note before setting its publish time: Live Update Events need an early publish (countdown + cutscene); "publish at launch time" would have skipped both.
- (shift 5) When a site's upload button does nothing, use its API from the page (publish.roblox.com icon / thumbnail with the page's csrf token) and check the result with the read API.
- (shift 6) Studio scripts can't use VirtualInputManager (no capability): a test bot drives the game through its own remotes (GoTo, auto reps) and I tap the moments by instance path. Never hide a game window from a script to "close" it.
- (shift 6) Measure an NPC's real distance in play before moving its spot: Benny's spot was right by design (his table is at the spawn); the bug was his walk-up stop distance.
- (shift 6) A bot run's "nothing pulls the coins" can be the bot itself (it never taps menus): grep the nudges ("afford", "READY") before building a new one.
- (shift 6) A fallback hides a broken lookup: GO TO's table search failed silently for weeks and the -Z fallback 'worked'. When a spot looks odd, print which branch made it.
- (shift 6) A UI piece hidden by "act only when the state flips" stays wrong when another script flips it back: re-assert the wanted state every tick while it matters. And grep for every script that writes a property before trusting one owner (3 scripts wrote head tags).
- (5 Dec 14:00 UTC, scheduled shift) Read the time with `date -u` only: Git Bash's plain `date` showed "20:27 MST" (a wrong zone) and a 45-minute-old lock looked 14 hours stale. Also check `list_sessions` for a live "working" session before taking the lock.
- (shift 6) When save_place fails with "Internal server error", read Studio's Output: a "Disconnect from <ip>" line means the Team Create session is gone. Reopen the place in a new Studio window and check the edits by grepping the sources there (scripts sync live, so they survived).
- (shift 3) Click by instance path, never by screenshot pixels: with TestPhoneSize the screenshot and the GUI disagree (missed clicks on CLOSE / GO).

## Open (top first)
- [ ] **Bad details from the owner's live PC screenshot (5 Dec 14:25 UTC, 1917x1078), for the main session or a worker:**
  - A big yellow SPRINT button on the right on PC (Shift does it there): phone-only control shown on a PC.
  - Roblox's voice / party list (top left, under the menu button) sits over our SHOP / TRAINERS / ITEMS / STATS / MENU column when the player is in voice: move the column down or right while it shows, or check the safe inset.
  - HALL OF FAME card text "+2★ · +1 CARD · MAX REWARD READY!" is jargon for a kid: say what to do and what you get.
  - Boost row: the first tile (blue dumbbell + arrows) has no word under it; every tile should say what it is at a glance.
- [ ] **Owner back, 5 Dec ~14:30 UTC, live-game notes (do these first, then the hotfix publish):**
  - [x] (14:47 UTC: all 4 were kept by Team Create; no re-apply needed) `Patches/2026-12-05 owner live notes (boost wrap, rank wordmark, board, menu).lua` in the next connected Studio (tested 14:35 UTC, then the Studio window closed before Team Create kept it): boost row wraps above the hotbar; overhead rank = drawn wordmark; leaderboard back after RANKS / PROFILE + PROFILE button on a tapped row; MENU drawer without the click-eating shield.
  - [x] "Why is there still auto train without the pass? remove it": it was MachineClient's free slow auto pace (a rep every 0.8 s for everyone); lifts now rep only on a tap or with AUTO REP (Decisions "part 10").
  - [x] Machine weight card: "keeps moving and changing in sizes", MAX OUT unclear, the weight number unclear, "NEXT: 393" is the old tier system. A kid must get it at a glance: one clear weight, one clear goal, a card that never resizes. **5 Dec part 12: built (5 fixed rows, one goal line, RECORD LIFT); phone check OK on a fresh save; rest of the test in the batch pass (Progress/2026-12-05 Worker log).**
  - [x] Plates not glossy enough (v6 plates). **5 Dec: built (no variant + Reflectance 0.25 + deeper colour on normal plates; gloss on the rack pictures); waits for the batch Play test (Worker log).**
  - [x] Rework every OLD animation completely (not the trainer animations: those are new). Built 5 Dec in Edit (lifts, walk/idle via Shared.AnimIds, emotes, spotters, arm wrestling, poses); waits for the batch Play test (Decisions "Old animations reworked", Worker log).
- [ ] **After 15:00 UTC 5 Dec:** read the Error report "new since" v2553 (Creator Hub > Analytics > Errors) and the live game once (join, see the launch or the NEW popup); hotfix anything new (test in Studio, then publish). **The hotfix publish ships v2586 (saved 14:47 UTC; adds the owner's live notes: boost row wrap, rank wordmark, leaderboard PROFILE / back after RANKS, MENU without the shield, no free auto reps): the stuck tug bar after beating Benny (Decisions "shift 6, part 4", likely live), GO TO boss spots, own-tag fixes, DEAL tag, GROW framing, 30-min roll, the giant ROOKIE after the Beach teleport + plates in Benny's challenge shot ("part 5") + machines opening on a locked weight after every GROW ("part 6", likely live). Fresh-player tutorial through Beat Benny PASSED 13:45 UTC (0 errors). Publish right after 15:00 UTC (the launch must fire from v2553 first).**
- [ ] Mid-game loop GS2-GS4 (59.5% of GS2 players never reach GS3 on the live build): play it at phone size, fix every dead stretch / unclear goal / bad detail, re-play. **5 Dec shift 1: GS2 -> GS3 pass done (12 fixes, Decisions 5 Dec founder shift 1 + part 2). 5 Dec shift 2: GS3 join fixed (goal card hidden by the launch countdown; cold-load blanks); runway NOT NOW works. 5 Dec shift 3: GS3 run on a realistic test save (FreshPlayer + TestExisting + TestSpurts 3 + TestMuscleShare 0.3): 32% -> 65% in ~2.5 min on one bench, no dead stretch; fixed GO TO seating you on the wrong machine, a pillar in the roll cutscene, standing on Benny's table. 5 Dec shift 4: GS4 -> GS5 run: a full group stalled the bar at 33% with no hint (strip now says "LEGS FULL · TRAIN CHEST"); the WHAT TO TRAIN list sends you to the right machine; lift views cleared (plates, NPCs); your trainer stands beside you in the lift camera. 5 Dec shift 5: arm wrestling vs Rocco checked (WRESTLE prompt, no Dex line over the picker, trainer beside you); GS2 -> GS3 at phone size: no sign pile-up after GROW, racks/plates fade in the normal camera, Benny's tag off the HUD. Next: GS3 -> GS4 the same way after launch. 5 Dec shift 6 part 2: GS3 join + GO TO BENNY fixed (landed behind every boss; tags stacked; Decisions "shift 6, part 2"). Part 3: GS3 -> GS5 played (DEAL tag peeking, ghost plates, GROW shot cropping hats fixed; v2567). Part 5-6 (13:45 UTC): Beach Gym after Benny played (push-ups, crunch, squat, row): locked-weight cards after GROW fixed. Next: GS2 at the Beach to Coral, then GS5 -> GS6.**
- [x] **Launch Sat 5 Dec 15:00 UTC**: launch gate PASSED (shift 3); **PUBLISHED v2553 at 11:33 UTC, early on purpose** (Decisions "part 6"). Do NOT publish again for the launch: it fires by itself at 15:00 UTC.
- [ ] Session length to 30 min: what pays off at 10 / 20 / 30 / 60 min; test a 30-minute session. **5 Dec shift 5: found the next-gift countdown hidden since 22 Oct (HudBottom row); it is now a tile in the boost row (Decisions "shift 5, part 2"). Next: play 30 min on a fresh save and note each payoff. 5 Dec shift 6: 22-min bot run (Decisions "shift 6"): spurts every ~5-8 min, rolls at 10/20, Benny at 10; 30-min gift is now a roll; coins pile up (10K at 22 min) with nothing pulling them: next, check Dex's gear / plate shop is pointed at when coins pile up. 5 Dec 13:00: checked, already pointed at 4 ways (ROLL READY chip at >=150 coins, "You can afford: X!" note every 5 min, Dex's gear tour, NEXT GOAL plate tier); sinks run 150-15,000 (rolls, Pump Shop 250-15K, apparel 400-1.5K). The pile-up was the bot never tapping menus, not a game hole. Next: minutes 22-30 played with taps. 5 Dec 17:25: minutes 25-30 checked (gifts pay + pop up); the free roll now lights TRAINERS' "!" (v2616).**
- [ ] Payers: one cheap first purchase at a real need moment; hero passes (Auto Rep, 2x EXP, VIP) at their moments; check every offer is logged (Offer_Shown / Offer_Tapped). **5 Dec 17:25: checked; StaminaOut was never logged, fixed (v2616). Next: the cheap first purchase moment.**
- [ ] Co-play: invite + friend boost visible in the first 10 minutes. **5 Dec shift 5: PLAY WITH FRIENDS card at ~7 min (Decisions "part 4"); read Offer_Tapped_InviteCard after launch.**
- [ ] Day 1-3 after publish: read D1, 5-min stay, first-play bounce, Progression GS2-4, offer tap rates, errors (Creator Hub in Chrome, account HEINHEIN1922). Write a data note; re-rank this queue from the numbers.
- [ ] Game-page video (<=30 s real gameplay, skill roblox-game-video-pipeline) + Christmas title/description line 1 + 2 Christmas thumbnails (Creator Hub). **5 Dec shift 5: 2 Christmas thumbnails + Christmas icon made (ChatGPT, from the live winners: `Art/Thumbnails/2026-12-05 Christmas`); uploaded 12:10 UTC with the Christmas title + description line + icon. Video still open.**
- [ ] Translated name + description (es, ru, pt-BR, id).
- [ ] Error report items: DataStore queue burst, missing Config keys, infinite-yield WaitForChild. **5 Dec shift 5: DataStore read burst fixed (retired wall reads + budget checks), config keys all exist, stale warns gone, 15 SurfaceGuis got a draw distance (Decisions "shift 5, part 3"). Left: infinite-yield WaitForChild (find the names in the live Error report after publish).**
- [ ] Weekly: one small update (a named part + a code), one Group announcement.

## Ads: $200 budget (owner, 5 Dec: "Game will hit 1k ccu if great game after the ads, and if game bad -> after ads, the game dies")
- [ ] Gate: the new build's D1 >= 10% AND 5-min stay >= 45% AND 0 new errors, read over 3-5 days of cohorts. Until then, no ad spend.
- [ ] Before: game-page video + a fresh icon / thumbnail test (ad clicks land on the page), 5-8 ad creatives ready (see the 25 Nov creative notes).
- [ ] Spend: one campaign, objective Plays, New Players 9-17, US/UK/CA/PH, Fri-Sun bursts, ~$65 per burst x 3; kill creatives under 1.2% CTR after day 1; stop if ad players' D7 < 0.5%.
- [ ] Use only ad credit already in the account; Claude never types card or payment details. If there's no credit, it goes to "Owner when back".

## Owner when back (money / accounts: Claude does not do these)
- Typing payment details for ad credit.
- Anything that spends Robux or real money; new paid products at prices above 549.

## Done
