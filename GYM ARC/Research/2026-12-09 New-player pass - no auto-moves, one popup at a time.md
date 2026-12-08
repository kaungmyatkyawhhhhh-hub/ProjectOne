---
tags: [gymarc, onboarding, ui]
---
# 2026-12-09 New-player pass: no auto-moves, one popup at a time

Saved as v3284, not published. This answers the owner's new-account playtest report from 8 Dec. Screenshots are in `GYM ARC/Screenshots/2026-12-09 new-player pass/`.

## What changed
| Owner report | Root cause | Fix |
|---|---|---|
| "teleported to like machines ... didnt even say go train something" | ProgressClient `fullNext` auto-goTo (3 s after "Full!"), the GO TRAIN `autoTrain` self-press, and TutorialClient `autoGo` and `step.teleport` | `Onboarding.AutoMove = false`. Steps show the line, the arrow and the gold GO button, and you move only when you tap GO. The PICK card stays the only auto-move (it's your pick, or its visible countdown). A full machine says once: "This machine's muscles are full! Next: X. Tap the gold button to go." |
| Coral's "Hit Growth Spurt 3" talked over Coach Dex | Coral's story prompt was enabled during chapter 1 | During chapter 1, no bully prompt except Benny's, and no prompt at all while Dex talks (StoryClient) |
| (found in the test) GO TO BEACH GYM landed at a machine, so Coral's meet scene never started | The teleport went straight to Coral, but the GO target was `Gym:Beach` | GoBeach target = `Bully:Coral`: GO lands at Coral and her meet scene plays (checked live) |
| TRAIN LEGS at the beach took him to the Starter Gym | GoTo.Find limited targets to the Starter Gym for the whole tutorial, chapter 1 included | Only chapter 0 is Starter-only. From the beach, SquatRack resolves to `Town.BeachGym.SquatRack` (checked live) |
| Hall of Fame stand: only the reject sound | The Notify tutorial quiet rule dropped the `agencylocked` toast. The HoF window's agency button was silent. | Lock toasts (icon "lock") always show, go first in the queue, and are never held by a moment or the Dex box. The HoF button now says why. The line reads "Reach Alter 15, then earn Hall of Fame star 3 to open it. Keep training!" |
| Coach Dex "keeps randomly appearing" on a timer | RetentionService ComeBackPromise (PromiseAfterMinutes timer) → TourClient `sayDex` | The minutes timer is removed (only the Growth Spurt 2 milestone triggers it), and it is now a gift toast ("Tomorrow's present"), not Dex's box |
| ROLL NOW keeps popping up | RollNowClient: a coin card at every 25/75/90% milestone (150 s gap) plus every free roll | The coin card shows once a session. A card closed without ROLL NOW = no more cards this session. A free-roll card shows once per new free roll. The TRAINERS dot stays. |
| PR title + ALTER card + CANDY CANES at once (plates-vip) | No order between them | The ALTER card waits 2 s after a PR. The canes intro waits for the PR, ALTER, GROW, trainer roll and growth cutscene (up to 90 s). |
| Blue SKIP floating mid-lift | GuideClient's skip pill is its own screen and stayed up when the guide hid on a machine | `skip.SetShown(not hide)` |
| GENETICS tip said "Tap GENETICS" (it's in MENU), LIFT-OFF said "and the crown", three cards at once | Old text; LIFT-OFF didn't wait for Dex or guides | The tip says "Open MENU, then tap GENETICS..." and spotlights MENU, and the tile wears NEW. LIFT-OFF says "Top 3 win coins." and waits while Dex talks or a guide runs. |
| (found in the test) "Last one: BACK! Taking you to the Pull-Up Bar..." while nothing moves | Old autoGo text | "Next: LEGS! Tap GO TO SQUAT RACK." / "...CRUNCH BENCH." / "Last one: BACK! Tap GO TO PULL-UP BAR." |

## Dex lines: removed vs kept
- **Removed (timer):** the come-back promise after X minutes (RetentionService PromiseAfterMinutes → TourClient sayDex). It is now a gift toast, only after the Growth Spurt 2 milestone.
- **Kept (event-driven):** tutorial steps, unlock guides (new gym/feature), tours, the genetics lesson, Coral's trainer lesson, and the GrowthSpurt1 coach lines. None of these runs on a clock.

## Other "X NOW" nudges checked
- JoinFriend, ArmChallenge, ComeBack (once a day), ItemsAdded and CoinOffer (max once per 2 min, only after a "not enough coins") are all event-based. Left as is.
- **Not changed (report):** after one spurt, several unlock guides can queue about 2 min apart. Each is event-driven.

## Checked live (fresh profile, temporary data)
- **First step:** nothing moved for 8 s; GO TO FLAT BENCH was waiting (shot 1).
- **PICK card:** it still auto-picks. The last group (BACK) waits for the GO tap; shot 2 shows the old text, since fixed.
- **Beach open:** "Tap GO TO BEACH GYM", no move (shot 3). After the fix, GO landed at Coral, her meet scene played, the step moved to CHEST, and her prompt was disabled (shot 5).
- **From the Beach:** SquatRack, "Beach:SquatRack" and the CHEST, CORE and BACK targets all resolve to BeachGym machines.
- **Hall of Fame Agency desk:** the lock toast shows (shot 4). In that run it waited for the Dex box, which is fixed since (a lock is no longer held by the Dex box).
- **Not seen live:**
  - the "muscles are full" hint after 10+ min on one machine. The pull-up set ended in the spurt before the machine was full. The code path compiled and is gated by AutoMove.
  - the GENETICS tip: it fires on a live Growth Spurt 1→2 transition, and the admin spurt set didn't trigger it.
  - ROLL NOW once-a-session, the canes/ALTER order, LIFT-OFF and SKIP: code-reviewed and compile-checked only.

## Where
- Config/Onboarding: AutoMove, step texts, GoBeach target.
- Client scripts: TutorialClient, ProgressClient, StoryClient, HallOfFameClient, TourClient, RollNowClient, AdventClient, GuideClient, ChapterTipsClient, MaxOutClient.
- Shared/GoTo, Shared/UI/Notify, Config/Trainers.
- RetentionService.

## Live checks, round 2 (9 Dec, saved v3296, not published)
Fresh temporary profile (FreshPlayer, IsPersistent false), admin console only on that profile. Shots: `Screenshots/2026-12-09 new-player pass/live checks/`.

| # | Check | Result | Notes |
|---|---|---|---|
| 1 | Full machine: hint + gold button, no move | PASS | "This machine's muscles are full! Next: BACK. Tap the gold button to go." for ~4 s, gold FULL! NEXT: BACK, moved 0 studs. |
| 2 | ROLL NOW once, dismissed = gone | PASS after fix | Coin card showed once at the 75% step; X; the 90% step paid coins, no card. FAIL found: the card drew over the gold FULL! NEXT button (see-through). Fix: MiniOffer.AnyShowing(); ProgressClient's gold button steps aside while any small card is up, comes back after. Checked live. |
| 3 | PR, then ALTER, then CANDY CANES | PASS after 2 fixes | FAIL 1: CANDY CANES opened on the same frame as BODY ALTER READY (alter then stepped aside: canes first). Fix: the cane card waits 1.2 s before its busy check. FAIL 2: the "Busy gym: go TITAN?" offer card sat under CANDY CANES. Fix: CaneIntro is a UIBus moment; the cane card also waits for any MiniOffer. Live after: ALTER alone (5.4 s), CANDY CANES only after LATER (20.3 s). The PR title did not fire on that lift (first lift, server gave no `pr`), so PR -> ALTER is code-checked only (ALTER waits 2 s after a PR, canes 2.5 s). |
| 4 | No stray SKIP while lifting | PASS | No visible SKIP text on a machine. |
| 5 | GENETICS tip points at MENU | PASS | After a real GROW to spurt 2: band "Open MENU, then tap GENETICS..." + gold arrow "OPEN MENU" on the MENU tile. |

Not checked live: a FREE roll card (the session's coin card had been dismissed, which blocks the free card too by design); PR -> ALTER on the same rep.
Seen, not changed (own task): Benny's challenge card has no decline (any tap = wrestle); camera stayed Scriptable after leaving a machine via the raw Leave remote (test harness, not a player path).

## Post-tutorial next-step hint (9 Dec, saved v3304, not published)
Owner note from the Winter Arc study: after its tutorial there's only one clean line, "(press LIFT OFFS)", plus a bobbing triangle. Ours now does the same: `StarterPlayerScripts.NextStepClient`.

| Check | Result | Shot |
|---|---|---|
| Before: right after the tutorial | Busy: a DAY 1 CLAIM card, the NEXT BOSS card, red dots, nothing points at the next step | `Screenshots/2026-12-09 new-player pass/next-step hint/1_before_after_tutorial_PC.jpg` |
| PC: one line + arrow at the real button | PASS: "(press ARM WRESTLE) ▶" beside the NEXT BOSS button; the claim card waits | `.../2_after_PC_press_ARM_WRESTLE.jpg` |
| Phone 844x390 | PASS: "(press GO BEAT BENNY) ▼" above the gold button; off the head, clear of BOOSTS | `.../3_after_phone_844x390_press_GO_BEAT_BENNY.jpg` |
| Tap hides it; the queue goes on | PASS: hidden at once; "Muscle of the Day" toast shows only after | `.../4_after_tap_hidden_toast_waits.jpg` |
| Not over a moment | PASS: nothing over the trainer roll or Benny's call-out | (seen in run) |

How it works:
- **Target:** the button the flow wants. That's the gold GO button (GoTrain: its Label or text) or, when a boss is next, the NEXT BOSS card's Go button (arrow from the left).
- **Look:** plain outlined text and a ▼/▶ glyph. No plate. Sized by `Kit.Scale()`.
- **When it shows:**
  - only after the tutorial, and only below Growth Spurt 4;
  - it hides on a tap, then comes back after 2.5 s for the next step;
  - it stops after 3 taps a session;
  - it shows at most 15 s at a time, then rests 25 s (so Dex's guides never wait forever).
- **What waits for it:** while it shows (`UIBus.NextStepUp`), these wait:
  - `UIBus.TopClaim` / `TopBusy` / `GuideUp`;
  - GuideClient BUSY_GUIS (+ "NextStep");
  - ChapterTipsClient screenFree, RollNowClient calm, Notify.Hint.

## "Future you" intro (slot 8, saved v3323, not published)
Full decision: `Decisions.md` → "2026-12-09 First join: future you intro". Module copy: `Research/2026-12-09 FutureYouIntro (Studio v3323).luau`.

| Check | Result |
|---|---|
| Own avatar, max build, faces camera, well lit | PASS (run 7: head→camera 0.95; white top, dark shorts, 3 spotlights + key light) ![[1_PC_this_is_you_tap_to_lift.jpg]] |
| Lift + lockout + NEW RECORD + crowd cheer | PASS ![[2_PC_lockout_new_record.jpg]] |
| PLAY (skip) from second 1, skips Benny too | PASS (run 8: `skipped`, tutorial at 8.4 s) ![[6_after_PLAY_skip_tutorial_at_8s.jpg]] |
| Ready gate ≤ 2 s | PASS after Prefetch (0.14 s); run 6 without it hit `notready` once |
| Delay to first rep ≤ ~20 s | PASS: +8.7 s (tutorial at 25.4 s vs ~16.7 s before) |
| No popups / HUD during it | PASS (GuiGuard via the `IntroCutscene` name; hideScreens every frame) |
| Phone 844x390 | PASS with a note: emulator box vs full-screen letterbox ![[5_run9_phone844x390_emulator_contact_sheet.jpg]] |
| 3 fresh-profile runs | runs 7 (watched, video), 8 (skip), 9 (phone), 10 (timing) |

Video: [[run7_watched_fresh_profile.mp4]] · Contact sheet: ![[4_run7_watched_contact_sheet_2fps.jpg]]
