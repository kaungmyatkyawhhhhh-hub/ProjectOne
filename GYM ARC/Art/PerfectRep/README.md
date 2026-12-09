# Perfect Rep + Needed Muscle (10 Dec 2026, worker lift-fx; owner-approved core-loop features)

Both are prepared offline and not yet in Studio. They apply in batch 3, in one Studio hold, in this order:
1. `Art/StationMarkers/patch_markers.luau` (the double outline; Needed Muscle builds on it).
2. `Art/PerfectRep/patch_perfectrep.luau`: first set `_G.LIFTFX_NEW_POWERRING` = the text of `Art/PerfectRep/PowerRing.luau`.
3. `Art/NeededMuscle/patch_needed.luau`: first set `_G.LIFTFX_NEEDED_MODULE` = `NeededMuscles.luau` and `_G.LIFTFX_NEEDED_GLOW` = `NeededGlowClient.luau`.

Each patch:
- runs a find/replace where every old text must match exactly once;
- compile-checks every changed script before it writes anything.

All find texts were dry-run against the live scripts on 10 Dec, and every one matched exactly once.

## PERFECT REP
- **Built on the old POWER RING.**
  - The 4 Dec POWER RING (`Shared/UI/PowerRing` + `Server/PowerRingService`) had been dormant since the REP button was removed on 10 Dec (`MachineClient` used `if false then ...Bind`).
  - The module is rewritten in place with the same API, so MachineClient needs 2 edits and no new locals (it is at the 200-local limit).
- **When it shows:**
  - a window opens every 6-10 reps (random), at a rep's lockout;
  - the kit's **ReadyGlow** 9-slice is a soft white glow on your chest, 230 px, projected every frame, lasting 0.8 s.
- **Hitting it:**
  - Any tap, click, E/Space or R2 inside the window counts; with no REP button, the whole screen is the hit area.
  - The tap starts the next rep with the claim "PERFECT".
  - Feedback: the glow blooms and fades, "PERFECT!" through MachineClient's existing gain pop (the "BIG REP!" pop, so no new HUD piece), a Clank + GoodLift ding, and a chalk puff.
- **Missing:** the glow fades, with no words and no sound.
- **Server (PowerRingService.OnLift):**
  - it accepts a claim only after more than 6 reps since the last one, with a Lift gap of 0.2-7 s;
  - a PERFECT rep pays x1.5 (`Gains.PowerRing.Mult.PERFECT`);
  - a cheater can get at most one x1.5 rep per 6 reps.
- **Founder rules (10 Dec, owner: "new features ... can overstimulate them"):**
  - **Anti-spam:** the window opens only after a READY pause (no tap for 0.35 s, `PerfectReady`), so a masher never sees it; the first tap inside it is the one judged.
  - **Moment gate:** it never opens while a moment, top card or popup is up (`UIBus.MomentBusy`, non-blocking: it tries again at the next lockout).
  - **The server can't see taps**, only Lifts. It limits the damage instead: at most one claim per 6 reps, Lift gap 0.2-7 s. The pause is enforced on the client.
- **Never during:** Auto Rep / AUTO TRAIN, the tutorial, the treadmill, or Strongman stations. Auto never hits a perfect.
- **Kid sims (10 Dec, `GYM ARC/Calc/2026-12-10 Batch 3 kid sims.md`):** no window on a PR attempt (the weight you're lifting is above your best on that machine), and none while a RECORD LIFT screen is open. No window for 2 s after a NEW PERSONAL RECORD (`PerfectAfterPR`), and a window already up gives way when the PR banner fires.
- **Dropped:** SECOND WIND and the set-end x3 stay off. They had been dead since the REP button left, and the owner wants one timing rule.
- **Studio test:** set the Workspace attribute `TestPerfectRep = true`, which auto-hits halfway through the window.

## NEEDED MUSCLE
- **The rule** lives in `Shared/NeededMuscles` (new). It is the same as the NEXT card's (ProgressClient `refresh`):
  - progress comes from the Growth Spurt, Alter or Hall of Fame goal;
  - at most 2 groups are named, each ≥15% behind the best group, ties kept in group order.
- **Server:** MachineService multiplies the rep's EXP by 1.25 when the machine trains a needed group. That means the main muscle or a secondary with share ≥ `Machines.GoalShare`, the Train-next window's rule. The treadmill is excluded. MachineClient's shown gain includes it.
- **Station marker on needed machines:**
  - the double outline (diamond + floor, glow included) turns warm gold #FFCD5F;
  - the diamond shows "+25% NEEDED" in plain outlined kit-gold text at the top, with the body figure shrunk a little to make room;
  - the client reads the card's own `SpurtNeeds` attribute.
- **Body glow (`NeededGlowClient`, new):**
  - a faint, steady pale warm-gold Highlight (fill 0.93, outline 0.7, no pulsing), on the needed regions of YOUR body, using the PumpGlow regions/pieces, at most 4;
  - off while you lift, because PumpGlow owns your body then;
  - it fades when the group is no longer needed.
- **Kid sims (10 Dec):** fully OFF until the tutorial is done (it put a second pointer next to the guide arrow). This covers the server bonus (`NeededMuscles.TutorialDone`), the gold marker and the body glow.
- **Keep in step:** if ProgressClient's needsText rule changes, change NeededMuscles too.

Batch 3 ships one or two features at a time, after batch 2's data and the founder's kid sims. Not Play-tested, per the owner rule. The owner should test:
- a window every 6-10 reps;
- that tapping inside it gives a bigger gain number;
- a gold marker on machines for the NEEDS groups;
- the body glow while walking.
