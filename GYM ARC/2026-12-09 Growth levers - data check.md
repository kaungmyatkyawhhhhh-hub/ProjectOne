---
tags: [gymarc, data, founder]
created: 2026-12-09
---
# Growth levers: data check (9 Dec)

Asked by the founder session. Source list: [[Research/2026-12-09 Everything left from live play]] section E. Earlier read: [[Data - 8 Dec (after v2780)]].

**How it was read:**
- Creator Hub funnels and Explore, "data last updated Dec 9, 1:30 PM", in Chrome as the group "Myanmar Builders Club" (this account can open analytics now).
- Code was read only, in the GYM ARC Studio (Edit). Files: `Server.Analytics`, `ActionService` `handlers.TutorialStep`, `PlayerData.SetTutorialStep`, `Config.Onboarding`, `TutorialClient`, `FriendClient`, `UI.Notify`.
- No Studio edits and no publish.
- **Live build is v3291** (published 8 Dec ~19:22 UTC; v3244 went out at ~14:20 the same day). The 10-11 Dec read is still due. The numbers below are the newest cohorts available today.

**The cohort chart:** "Funnel step completion by cohort" = % of the players who JOINED that day who reached the step, whenever they reached it. The 8 and 9 Dec cohorts are still young: later steps will rise a little.

## 1. The Benny "65% wall" is a logging artifact, not a wall

**The logging code is right:**
- Each step is logged once per player ever, in order.
- The server only accepts the next tutorial step, so there are no double fires and no jumps.
- Step 16 is logged when the tutorial moves past BeatBenny (`Analytics.TutorialStep`), only for players who logged 15.
- Roblox also counts only the first instance of a step.

**What was wrong: the date range, not the code.**
- Steps 16-29 were added in v2780, live 6 Dec ~19:45 UTC ([[Decisions]] "6 Dec (funnels fork)").
- The 8 Dec read used "last 7 days". Roblox files a funnel under the day the player joined, so the 1-5 Dec cohorts (step 16 = 0.17%) were counted as "lost at Benny".
- Roblox's docs say this directly: after changing funnel steps, set the date range to start at the change.

| Cohort (joined) | 15 first Growth Spurt | 16 beat Benny | Lost at Benny (of 15) | 29 Growth Spurt 2 |
|---|---|---|---|---|
| 4 Dec | 54.3% | 0.17% | (not logged yet) | 0.17% |
| 6 Dec (v2780 from 19:45) | 63.9% | 47.0% | (part of the day not logged) | 35.6% |
| **7 Dec (first full day)** | **62.7%** | **59.4%** | **5.3%** | **41.6%** |
| 8 Dec (v3244 / v3291 from the afternoon) | 47.0% | 41.5% | 11.8% | 24.2% |
| 9 Dec (still filling) | 44.9% | 36.2% | (still filling) | 18.1% |

- The 7 Dec cohort's GS1 -> GS2 (41.6 / 62.7 = 66%) matches the Progression funnel's 66%. The two funnels agree once the date range is right.
- **Real chapter-1 leak (7 Dec cohort): after Benny, not at him.** 59.4% beat Benny, 41.6% reach Growth Spurt 2, so 30% of Benny winners stop in the beach lessons.
- The 7-day table spreads that loss evenly:

  | Step | Step loss |
  |---|---|
  | 21 beach chest | 8.5% |
  | 25 core | 7.5% |
  | 26 legs | 8.3% |
  | 27 back | 7.9% |
  | 19 to the Beach | 3.5% |

- One small logging oddity: steps 11, 12 and 13 fire in the same call today, but the 7-day table shows 3,022 at 11 and 2,919 at 12. That is mixed builds in the window (step 12 was renamed 5 Dec), not players leaving. Ignore it.

**Recommended change:**
- Leave Benny alone.
- Cut chapter 1's forced beach lessons:
  - keep CHEST (the first beach machine);
  - drop the forced CORE, LEGS and BACK 10-rep steps;
  - let FillSpurt2 + GO TRAIN lead to Growth Spurt 2 straight after CHEST.
- Keep their step numbers so saves don't move, auto-finished like GoAgency (`done = seconds 1, timeout 2`).
- Funnel reads from now on: date range from the build's publish day, or the cohort chart.

## 2. First 5 minutes, steps 03 / 09 / 12: step 03 loses the most, and it got worse with the 8 Dec publish

Two corrections to the 8 Dec read:
- "Lost at 12" there (9.0%) was really steps 10 + 11 + 12 together (69.8% -> 60.8%), mostly step 10 (3rd muscle, 7.1%).
- 03 to 09 covers six steps.

**Cohort % reaching each step:**

| Cohort | 03 on the Flat Bench | 09 2nd muscle | 12 GS1 step | 15 first GS |
|---|---|---|---|---|
| 6 Dec | 91.9% | 75.3% | 69.4% | 63.9% |
| 7 Dec | 89.7% | 71.2% | 65.6% | 62.7% |
| **8 Dec** | **80.1%** | **55.5%** | **50.7%** | **47.0%** |
| 9 Dec (still filling, but these are first-minute steps) | 76.4% | 59.1% | 50.4% | 44.9% |

**Points of the cohort lost in each stretch:**

| Stretch | 7 Dec | 8 Dec | 9 Dec |
|---|---|---|---|
| Join -> 03 (bench) | 10.4 | **19.9** | **23.6** |
| 03 -> 09 (first rep, 8 bench reps, pick, squat, 3 squats, 2nd muscle) | 18.4 | 24.6 | 17.3 |
| 09 -> 12 (3rd muscle, goal) | 5.6 | 4.8 | 8.7 |
| 12 -> 15 (fill the GS1 bar, grow) | 2.9 | 3.6 | 5.5 |

- **Most now: step 03, the first minute before the first bench.** It doubled with the 8 Dec publish: about 20-24 of every 100 new players are gone before they sit on the bench (was about 10).
- **The Intro funnel splits it into two halves.** By arithmetic, joined -> intro started fell from about 96% (7 Dec) to about 91% (8-9 Dec): players leaving during loading or the menu, before any cutscene. Intro finished -> on the bench fell from about 93.5% (7 Dec) to 88% (8 Dec) and 84% (9 Dec).

  | Intro funnel (7 days) | Players | Left at this step |
  |---|---|---|
  | Intro started | 4,731 | |
  | Intro finished | 4,650 | 1.7% |
  | On the Flat Bench | 4,290 | 7.7% |

- So the cutscene itself is not where players leave. They leave before it (load or menu) and after it (getting to the bench).
- What changed on 8 Dec in that minute (v3244 + v3291):
  - the new-player pass: no auto-moves; `Onboarding.AutoMove = false`, so a GO tap or a walk is needed to reach the bench;
  - the full Christmas update's extra load.
- **Watch:** the saved, not yet published "future you" intro (v3323) adds ~9 s before the bench, in exactly this stretch.
- 03 -> 09 is second (8 Dec: 24.6 points). In the 7-day table, the worst single steps are 09 (2nd muscle, 8.9%) and 05 (8 bench reps, 7.4%).

**Recommended change:**
- Put the new player AT the Flat Bench when the tutorial starts: StartSpot right in front of it, facing it.
- The first step becomes "tap the glowing bench / TRAIN", with no walk.
- This keeps the owner's 8 Dec "the game never moves you" rule (placing the spawn is not a move during play) and removes the step that broke on 8 Dec.
- Then check, before publishing the "future you" intro: if joined -> intro started stays at ~91% on the 10-11 Dec read, the load/menu is the other half to fix.

## 3. Invite card: shown 1,706 times, tapped 8; "used" is not measured at all

- From Explore (custom events, Sum, last 28 days; the card exists since 5 Dec):

  | | Total | Per day |
  |---|---|---|
  | `Offer_Shown_InviteCard` | ~1,706 (daily average 60.93 x 28) | about 280 / 455 / 320 / 410 / 240 on 5-9 Dec |
  | `Offer_Tapped_InviteCard` | 8 (daily average 0.286 x 28) | 6 on 6 Dec, 1 on 7 Dec, 1 on 8 Dec, 0 on 9 Dec |

- **0.47% overall.** The 8 Dec read's 0.9% was 7 / 817. Since 7 Dec it is about 2 taps in ~1,000 shows.
- **Nothing logs what happens after the tap.** There is no event for "invite screen opened", "invite sent" (SocialService `GameInvitePromptClosed`) or "a friend joined from an invite" (FriendService writes it to the `InviteRewards` DataStore only).
- The INVITE button in the MENU drawer and the Crew invite row are not logged either.
- So "how often used" can't be answered from data today.

**How the card works (FriendClient):**
- It appears once a session, ~7 min in, after the tutorial, with no friend in the server.
- It is a 4.5 s reward toast; tap = the invite screen.
- `Offer_Shown` is sent when the toast is queued, not when it is drawn.
- Taps fell from 6 to ~0 a day while shows stayed 300-450. That looks like a tap that stopped working or a toast nobody can catch, not only a weak offer.

**Recommended change:**
- Hand-test the card on the live build (fresh account, wait ~7 min, tap it). Studio: `TestInviteCard` = true shows it at 20 s.
- In the same patch, add three custom events: `Invite_Opened`, `Invite_Sent` (with the recipient count) and `Invite_Joined` (in FriendService on the invite launch data).
- Only then decide whether the card needs a new offer.

## Ads
No ad spend until D1 >= 10% and 5-min stay >= 45% (the owner's rule stands). The 8 Dec cohort's onboarding moved the wrong way, so this read gives no reason to start ads.

## Not checked
- The 10-11 Dec cohorts' D1 and 5-min stay are not readable yet.
- Whether the invite card's tap works on live was not played (read only).
- The 8 Dec cohort mixes morning servers on the build before v3244 and v3244/v3291 afternoon servers. A clean before/after needs the 9-10 Dec cohorts once they fill.

Sources: Roblox funnel docs (date range after a change, first instance only, skipped steps auto-complete): https://create.roblox.com/docs/production/analytics/funnel-events
