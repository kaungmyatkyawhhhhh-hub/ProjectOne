# Mechanics review 2, P1: active reps, intensity, PR attempt (15 Dec 2026)

Source: `2026-12-15 ChatGPT whole-game mechanics review 2 (unbiased).md`, where the core loop scored 5/10. Saved, not published: **v4071** (part A), **v4076** (part B). Code copies are in `GYM ARC/Code/MechReview/` and `GYM ARC/Code/HeadLook/`.

## What changed
1. **Optional active reps** (`Shared.UI.ActiveRep`, `MachineService` `RepTiming`, remote `Remotes.RepTiming`, config `Config.Intensity.Timing`).
   - Every rep is still a normal rep.
   - A slim LOADLINE track shows for the last 0.45 s before each lockout: a chalk tick slides into an ember notch.
   - A tap is GOOD within 0.2 s (+15% EXP, 5% stamina back) and PERFECT within 0.09 s (+35%, 10% back).
   - A PERFECT streak adds +3% per rep, at most +15%.
   - Feedback is calm: one small word ("Perfect x3" / "Good"), a quiet tick, and a 0.18 s chalk edge on PERFECT.
   - The **server judges** each tap from the arrival gap between the Lift and the RepTiming. The client sends the lockout time with the Lift; a client grade is never read. Mashing gets nothing (one tap per rep, nothing within 0.3 s of the last tap).
   - Off in the tutorial, on cardio and on Strongman stations.
   - The old PERFECT REP window (Gains.PowerRing PerfectEvery) is off.
   - Play-tested: 4 of 4 server-judged PERFECTs, with the streak bonus at 0.35 / 0.38 / 0.41 / 0.44.
2. **Training intensity** (`Config.Intensity`, `StarterPlayerScripts.IntensityClient`, `PlateRack.ApplyTarget / Ratio / CanPR / Machine / Panel`).
   - A tab row above CHANGE WEIGHT (or above the open rack): Light / Working / Heavy / PR attempt.
   - A tab only loads plates: 0.65 x / 1.0 x / 1.15 x the working max, or the working max for a PR attempt.
   - Manual plates still work; the row shows the level they land in.
   - "Repeat last set" re-loads the level you last picked on that machine.
   - Server pay is by the real load against the working max:

     | Level | EXP | Stamina |
     |---|---|---|
     | Light | 65% | 50% |
     | Working | 100% | 100% |
     | Heavy | 140% | 145% |
     | PR | 160% | 200% |

   - EXP is paid at the WORKING tier times the level. Gains.Zones.Bonus is no longer used, so nothing is counted twice.
   - Stamina is the working rep's cost times the level. The client's canAffordRep uses the same rule (`ActiveRep.Cost`).
3. **PR attempt** (`PRAttempt.Arm`, `MachineAction "PRArm"`, `ActiveRep.Cue`).
   - The tab only lights up when your working max beats your best.
   - The next tap starts a timing challenge: a mark sweeps every 0.9 s, and a tap within 0.12 s of it is a drive. The bar strains and tilts.
   - Three drives in 7 s = LOCKED OUT. The real rep then sets the PR, which fires the money session's PR pay and the PR banner.
   - A miss is a plain Working lift.
4. **60 s pump look.** Getting off after 3+ reps sets `PumpLookUntil` (+60 s). MuscleClient shows the pumped body until then.
5. **Head look** (`HeadLookClient`, `HeadLookRelay`, `ReplicatedStorage.HeadLook`).
   - Up to 70° yaw and 35° pitch, never backwards; Neck 65% / Waist 35% of the turn.
   - Sent 10 times a second, relayed with clamps.
   - Off on machines, poses, skating and arm wrestling.

## Kid sims (short pass, no screenshots)
- **Impatient kid:** auto-lift and tapping stay exactly as before. The track appears only near lockout and never blocks a rep, and a missed tap costs nothing. The Working tab is the default load. Nothing new must be read before lifting.
- **Overstimulated kid:** one slim line, one short word, sound on PERFECT only, no popups and no numbers on the tabs. The intensity row is four words in one row, hidden during moments, and the PR attempt is the only "big" moment.
- Risk to watch: on phones the tab row adds a second row above CHANGE WEIGHT. It is checked on PC only.

## Not done / follow-ups
- Not checked on a phone screen; no blind review of the new UI.
- The full PR attempt flow was not played end to end; only Hook / Arm / Cue were compile-checked.
- Fresh players move up a weight on almost every rep (the server's auto move-up). That can override a Light / Heavy pick in the first minutes.
- Animation pass (new lift animations, blind review) is still open.
