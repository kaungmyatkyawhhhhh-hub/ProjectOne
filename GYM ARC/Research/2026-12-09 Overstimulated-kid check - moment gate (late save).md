# Overstimulated-kid check: the shared moment gate (late save, 9 Dec 2026)

Founder asked: every popup that opens by itself goes through the shared moment gate. One at a time, queued, and none while seated at the start of a set unless the player asked for it. Then run the overstimulated-kid check on the first 10 minutes of a late save.

- **Saved:** v3399, by ui-polish. Not published.
- **Shots:** `GYM ARC/Art/UIPolish/moment_gate_9dec/`.
- **Sim code:** `GYM ARC/Calc/overstim_gate_sim_9dec.py`.

## The gate (ReplicatedStorage.Shared.UI.UIBus, end of the module)

**`UIBus.MomentFree(name, late?)`** is true only when all of these hold:
- No moment is up: `MomentOn`, a Dex tip/arrow (`DexTalking`), a small kit card (`MiniOffer.AnyShowing`), a gated top card holding the top lane (`GatedTop` = Runway, Streak, LiftRankUp, GymBanner), or the RANK UP screen.
- No other popup's 3 s claim is running.
- **1.5 s** have passed since the screen went calm (`UIBus.MomentGap`).
- It isn't the start of a set. That means:
  - seated with no rep yet (an idle sit lets popups through after 20 s);
  - or less than 2 s since rep 1 of a set (the set count comes from `UIBus.TutorialRep`).

**`UIBus.ClaimMoment(name, limit)`** waits for that, then holds the turn for 3 s while its screen comes up. After `limit` (120 s), only the start-of-set rule gives way. It never opens over another popup and never skips the gap.

A popup the player opens with a tap never waits.

**Wired in:**
- CANDY CANES! (AdventClient caneIntro)
- the trainer gifts' roll (TrainerClient Gift + AdminGift)
- BODY ALTER READY (ProgressClient)
- FREE ROLL (RollNowClient)
- the "Open MENU" / "Tap ITEMS" tip arrow (ChapterTipsClient)
- RANK UP (LiftRankClient)
- Dex's guide box (GuideClient)
- THE RUNWAY / streak / gym banner (TopClaim: a first show takes its turn)

Studio only: the player attribute `GateWhy` says why the gate is shut (moment / dex / topcard / card / claim / gap / setstart / free).

## How it was checked

Real Play on a phone layout (844x390, FreshPlayer + admin: 5T EXP, 6 Growth Spurts, 240 LB plates). A scripted kid:
1. PLAY;
2. flat bench with AUTO;
3. treadmill;
4. dumbbells;
5. incline bench.

Every ScreenGui's on-screen text was logged every 0.3 s. Runs 1-2 used an AFK kid (never taps), which is the worst case. Runs 3-4 used a reading kid, who taps LATER / NOT NOW / CLOSE with keyboard selection + Return. Synthetic mouse clicks don't land in this Studio.

| Run | What was live | What stacked |
|---|---|---|
| 0 | first patch (3 openers) | right after PLAY: BODY ALTER READY + FREE ROLL! + "OPEN MENU" arrow together (shot 01) |
| 1 | + FREE ROLL, tip, MiniOffer/Dex count as busy | THE RUNWAY beside the tip arrow (33 s); RANK UP 0.3 s after the alter; CANDY CANES under RANK UP; **worst at 5:21:** CANDY CANES left open 3 min → the gift's 120 s cap ran out → trainer roll + Benny line + Dex "POSES are open!" + CANDY CANES within 7 s |
| 2 | + top cards gated, guide gated, cap never opens over a popup | everything queued behind the unread alter card (correct); after LATER, RANK UP came 0.4 s later (cap skipped the gap) and CANDY CANES under RANK UP |
| 3-4 | + after the cap only the set rule gives way; RANK UP screen counts as busy | none: FREE ROLL → (Benny story steps in, the card steps aside) → tip arrow → 1.5 s → THE RUNWAY → sit, first rep → gap → CANDY CANES alone (shot 04) |

## The kid model (2,000 kids per version, ages 6-12)

- **Attention slots:** 2 (age 5-6) / 3 (age 7-9) / 3.5 (age 10-12).
- **Reading speed:** 1.0-3.5 words/s.
- **Closable cards:** stay until the kid has read them and tapped.
- **Weights:** full card 2, centre card 1.5, banner/arrow 1, toast 0.5.
- **When a KEY message counts as missed:**
  - a centre card, or an element in the same region, covers it while the kid is still reading;
  - or it's gone before they've read it.

| | Overload s / kid | KEY missed |
|---|---|---|
| Before (run 1) | 6.2 | CANDY CANES 100%, story Benny 100%, Dex POSES 100%, trainer roll 45%, RANK UP 38% |
| After (run 4 + fixes) | **0.0** | CANDY CANES 0%, BODY ALTER READY 0%, tip+arrow 0%, RANK UP 12% (6-7 y slow readers, 3-3.6 s card), story Benny 15% |

**Left (toast lane, not the moment gate):** two KEY toasts are missed by the slow readers.
- "+750 coins · FILL EVERY MUSCLE GROUP TO GROW" shows 1.2 s.
- "CHAPTER 1 · Beat Benny at arm wrestling to open the Beach…" shows 1.9 s, right after the Benny line.

For a 7-year-old, 9-10 words need 6-7 s. That's a Notify duration / merge job (founder decides).

**Also seen:**
- The SpurtStrip (ALTER NOW) screen switches on and off inside one frame several times a second while lifting. In 75 drawn frames it was never on, so it doesn't flash, but it is wasted work.
- With a reading kid there is no dead time: the longest calm gap in the first 70 s was 2 s.

Honest limits: the weights and reading speeds are estimates; the real check is a kid (or a recording) on a phone.

## Same hold

- **DUMBBELLS / ARM WRESTLING world sign (MachineSignsClient simple label):** the code-drawn pill (dark rounded frame + gold stroke + gradient text) is gone. It's now plain gold words with the dark outline (like the machine names): 3.4 x 0.62 studs (was 4.4 x 0.8), 2 studs higher (above the body, not across it), and a 0.75 s fade each way (shot 05).
- **Phone plate strip:** on the phone layout, the glass is lighter (background 0.8, image and overlay 0.55 transparent) and 8 px shorter, so the bench and legs show through. The chips stay 62 px. PC is unchanged (shot 06).
