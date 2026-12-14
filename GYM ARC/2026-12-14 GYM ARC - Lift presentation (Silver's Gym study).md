---
tags: [gymarc, lifting, ui, vfx]
---
# Lift presentation: Silver's Gym study (14 Dec 2026)

Owner (watching Silver's Gym): "see how their lifting visualizations and visualizations overall of their game looks clean, premium, vibey, chill and addictive".
**Saved v3851. Not published.** Played in Studio through MCP only (task asked for a Play check, no PC control). Test switches cleared, FreshPlayer kept.

## What Silver's does (graphics 1 frames, `refs_2026-12-14_silvers_g1/`)
- Close over-the-shoulder camera; the body fills the frame.
- One compact workout panel on the right (exercise, weight stepper, recommended weight, stamina, big red STOP).
- A top tip line ("TAP FAST! REP n ...").
- AUTO WEIGHT pill on the left, and a **PUMP %** bar at the bottom.
- Short hype pop words ("NICE", "MAX PUMP! 1.5x GAINS").
- A **green glow on the worked muscle** every rep.

## GYM ARC before (`refs_2026-12-14_lift_presentation/before_*.jpg`)
- HUD was already clean (Power Lifters / Mock C): AUTO REP + Stamina bottom-left, CHANGE WEIGHT + "N Reps / LB" bottom-right. Kept.
- Camera: plain Roblox camera on machines (owner 10 Dec, "dizzy"). **Kept on purpose**: no close camera added.
- Rep feedback was close to invisible: a small "+2" by the chest, no words, and **no muscle glow on Flat Bench** (the `quietBench` prototype skips repFlash).
- **The pump meter never drew.** It was 3 px tall and `Kit.Bar` pads 2 px a side, so its fill had no room. Players never saw it fill. Its AnchorPoint also stayed (0.5, 1), which would have put it half under the stamina card.

## What changed
1. **New `StarterPlayerScripts.LiftVibeClient`** (hooked to `UIBus.TutorialRep`, which fires on every local rep):
   - **Worked-muscle glow:** each rep, the main muscle group's body parts glow mint (gold while PUMPED). The glow is a pooled `Highlight` per part on the StageBody mesh: a soft fill at 0.66 with a bright outline, gone in 0.45 s and disabled between reps. It works on every machine, Flat Bench included. Settings "Rep flash" Off turns it off. Group → parts: Chest/Back = UpperTorso, Core = LowerTorso, Shoulders = upper arms, Arms = upper + lower arms, Legs = upper + lower legs.
   - **Hype words:** one at a time, above the lifter (30% height on PC, 33% on a phone), in Montserrat Heavy Italic with a gradient, a 7% ink outline and a depth copy. They punch in (0.55 → 1.12 → 1), drift up and fade over 0.9 s.
     - Set 1: rep 3 NICE!, rep 6 GREAT!, rep 8 STRONG!. Later sets: STRONG! / BEAST! / UNSTOPPABLE!.
     - 6 fast taps in a row: ON FIRE!.
     - PUMPED starts: **MAX PUMP! / x2 GAINS** (the multiplier is read from `Config.Gains.Pump`).
     - No word on the set's last rep (the SET SUMMARY card's beat) or while `UIBus.MomentBusy()`. No camera moves. Reduced Motion skips the punch.
   - Studio switch: `TestVibeSlow = n` holds words and glow n times longer, for screenshots.
2. **MachineHud pump gauge** (`layoutLiftCard` + `setPump`): a real 10 px gauge (8 on a phone, 140/110 wide) right of the stamina card, with "🔥 PUMP 40%" over it. It shows "TAP TO PUMP!" when full and "PUMPED x2 · 8s" while pumped (the gold card glow as before). It is still hidden during the first Growth Spurt lesson, as before.
   - Backup: `ServerStorage.LiftVibe_Before14Dec.MachineHud`.

## Checked (Studio Play, MCP)
| Case | Result |
|---|---|
| PC, tutorial Flat Bench | NICE! at rep 3 over the bench, no overlap with the quest card |
| PC, post-tutorial (TestTutorialStep 100, TestSpurts 2) | mint chest outline + PUMP 40% → 80% gauge beside stamina |
| PC, PUMPED | MAX PUMP! / x2 GAINS, gold card glow, "PUMPED x2 · 8s" |
| Phone 844x390 (TestPhoneSize + Touch) | word, glow, gauge and stamina card all fit, nothing covers the lifter |
| Console | no errors from the new code (the `[StageBody] npc is not a valid member` spam is older) |

After shots: `refs_2026-12-14_lift_presentation/after_*.jpg`.

## Not done / for the owner
- Not checked: a second set's BEAST! / ON FIRE! on camera, a legs machine's glow, a real phone, a big (late-game) body.
- No sound added for the words: the ambience session owns lift audio. A soft tick on NICE/GREAT is the obvious next step.
- No reviewer 10/10 loop (ChatGPT/Gemini) was run on this pass.
- Silver's close camera was **not** copied (owner's 10 Dec plain-camera rule).
