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
