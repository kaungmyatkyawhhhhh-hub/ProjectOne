---
tags: [gymarc, lift, animation, reference]
date: 2026-12-15
---
# Our lift animations vs Silver's Gym (15 Dec)

This checks GYM ARC's lifts against the owner's capture ([[2026-12-15 Silver's Gym animations (owner video)]]), with frames every 0.2 s:
- ![[refs_2026-12-15_silvers_anims/bench_vik_0.2s_33-38s.jpg]] Iron Vik, 0:33–0:38.
- ![[refs_2026-12-15_silvers_anims/bench_player_0.2s_38-41.6s.jpg]] the cyan-outlined player, 0:38–0:41.6.

Our side comes from `Shared.LiftMotion`, `MachineClient` FEEL, and the 14 Dec screenshots in `refs_2026-12-14_lift_presentation/`.

## What Silver's bench actually does (measured)
- **Slow and heavy.**
  - Iron Vik: the bar is down on the chest at 0:35.4–0:36.0. It is clearly up over the chest by 0:36.2–0:36.8, so the press takes about 0.8 s. The camera cuts before the next rep.
  - The player: the bar is high at 0:38.0–0:38.6, then low and **held** from about 0:38.8 to 0:41.6 (2.8 s, no visible movement).
  - So the cycle is about 2–3 s, with real pauses. Nothing snaps.
- **Full range.** The bar goes from touching the chest to locked arms. The arms bulge out past the bench on both sides.
- **No effects on a rep at all.** No rings, sparks, shells or flashes in any of the ~45 frames. The read comes only from body + bar + plates, plus a thin cyan outline round the player.
- **The plates sell the weight.** 5–6 thick plates a side in one colour (pink, or dark iron for the NPCs), about as tall as the lifter's torso. No logos or rainbow sizes.
- **The camera is close and at chest height from a 3/4 angle**, so the body fills about 60% of the screen. (Theirs. Our owner chose the plain Roblox camera on machines; see below.)

## Ours (v3862)
- A rep is Lower 0.35 s + Press 0.3 s + Hold 0.1 s = **0.75 s**. It's tap-driven, so it reads as a quick pump, not a heavy lift. Heavy tiers add only 0.035 s per tier.
- Range: the bar travels a short way over a small blocky torso, and (per the body session) dips about 0.03–0.06 studs into the UpperTorso at the abs at the bottom.
- Plates: thin, multi-coloured (yellow 25 / green / blue 45, "GYM-ARC" logos), small next to the body. They read as toy plates.
- Effects: since v3862, heavy reps have no shell, and a critical has one ring + crack. Hype words, the mint muscle glow and the pump bar stay (part 1).
- Camera: high and behind, so the lifter is small in the middle of the screen.

## Gaps, worst first, and the fix in our own style
1. **Weight doesn't look heavy (plates).** Make the plates thicker and taller, in one colour per tier band (iron → coloured at higher tiers, "rarer looks better"). Stack count grows with tier, up to 6+ a side. Remove the logo text at range. *Owner: the map / equipment session.* This matches ChatGPT's list, point 4.
2. **The rep is too fast and too small.** Keep the tap pace, because the economy is tied to `Gains.RepSeconds`. Change only the shape inside the 0.75 s:
   - the press uses the full depth (chest touch → lockout);
   - the top hold goes from 0.1 s to about 0.18 s, taken out of Lower;
   - Auto Rep and NPC champions use a slow 2–2.5 s cycle with a 0.5 s hold at the chest, which is Silver's look.

   Also lift the bench bottom about 0.08 studs and move it toward the chest. That fixes the dip into the torso, and is the body session's finding. *Lift presentation (me), `LiftMotion` + Poses; needs one Play check.*
3. **Body silhouette.** Their read is arms bulging past the bench. That is the body session's work (muscle pads on Blocky R15), point 1 in ChatGPT's list. Lift poses should spread the elbows a little wider on the bench so the arms show past the pad.
4. **Effects.** Already done in v3862. Silver's proves that plain reps with no effect look premium, so keep effects for criticals, MAX PUMP and auras only.
5. **Player outline.** Silver's uses a thin cyan outline on players. We could add a thin soft outline on the local lifter only while on a machine. Our LiftVibe glow already outlines the worked muscle in mint, so check this against the aura rim (tier 4+) before adding it, to avoid two outlines.
6. **Champion NPCs lifting all the time**, with a name plate, total, LOCKED bar and a "Lift-off" prompt. This is the parent session's progression plan (ChatGPT, point 5).
7. **Camera.** Theirs is close and low. Ours stays the plain Roblox camera (owner decision; `LiftCamera` off). Don't change it without the owner.

## BUILT (15 Dec, v3892, saved, not published)
Parent session go-ahead: owner on autopilot, "make our lifts match Silver's". Backups: `ServerStorage.LiftHeavy_Before15Dec`.
- **Slow heavy rep.**
  - `MachineClient` FEEL: Lower 0.45 / Press 0.75 / Hold 0.2. A rep is 1.4 s (was 0.75 s).
  - `Gains.RepSeconds` is 1.4, so `TempoScale` follows and pays each rep more. **EXP, coins and canes a minute are unchanged.**
  - `AutoRepGap` 0.52 → 0.97 (same rep-to-rest ratio, so Auto Rep pays the same a minute).
  - `Muscles.RepUnitXp` uses 1.4, so a first-weight rep still shows "1".
- **The press shape** (`LiftMotion.Depth`): a 14% pause with the weight at the bottom, then a steady drive. It used to be an explosive out3 start; it is now half out2, half smoothstep, and keeps the slow sticking point. CRITICAL reps still explode.
- **Measured in Play** (hand height over the torso front, every 0.1 s):
  - down 0.4 s → pause on the chest about 0.2 s → press about 0.85 s, with a visible slow-down at the sticking point → lockout hold;
  - the whole rep took about 1.5 s;
  - no console errors.
- **Bench bar off the torso.** The bottom point moved toward the chest (-0.22 → -0.14 of torso height) and higher (+0.2 → +0.3 × kit scale). At the bottom, the hands sit 0.14 studs off the torso front. Before, the bar sank 0.03–0.06 into the abs.
- **Plates.**
  - Every free bumper (10–75 lb) is full size, diameter 2.7–2.82 (25 lb was 1.6, 10 lb was 1.3), in ONE deep iron colour, `PlateLook.StandardColor` #2B2E35. The weight print stays.
  - Forged tiers are +0.5 bigger (3.00 → 3.56), so they are still bigger and coloured: rarer looks better.
  - Thickness is **not** changed. It sets how many plates fit the sleeve (the server's Loadout rule), so thicker plates would cut players' max loads.
- **Rep effects stay quiet** (v3862): no shell on heavy reps; a CRITICAL gets one ring + the crack.

![[refs_2026-12-15_silvers_anims/ours_after_seated_lockout.jpg]]
![[refs_2026-12-15_silvers_anims/ours_after_bench_bottom.jpg]]

**Follow-ups:**
- Phone not re-checked. The changes are timing and plates only, with no layout change.
- The storage-horn props on the racks are still blue/green/yellow (map models): map session.
- The change-weight plate icons keep their per-weight colours on purpose, so weights stay easy to tell apart.
- Rep-count goals (quests, spurts, "10 reps") now take about 1.9× as long in time, though pay a minute is the same. Watch retention.

## Not checked
- Silver's exact rep sound. The 0.1 s frames can't show it.
- Silver's deadlift rep from the floor. Only lockout holds are visible.
- Whether Silver's is tap-driven or auto. The video shows no tapping.
