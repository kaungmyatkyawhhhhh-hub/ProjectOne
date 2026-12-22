# Hands on the grips + North Star v4.1 live (v4644, lifting, 22 Dec)

**Hands.** Leg press, hack squat and squat used fixed arm angles, so bigger bodies missed the handles. `MachineClient` now aims both fists by arm IK: `bars.holdHandles` for leg press and hack squat, the bar on the back for the squat.

| Fist to grip, studs (limit 0.3) | Before, stage 25 | After, stage 6 | After, stage 25 |
|---|---|---|---|
| Leg press | 2.20 | 0.03 | 0.04 |
| Hack squat | 2.73-2.97 | 0.03 | 0.04 |
| Squat rack | 0.99 | 0.02 | 0.03 |

The other 6 Starter machines and 9 Pro machines already passed (worst 0.27, pull-up bar, bottom of the rep). Not run: calf raise, leg curl, Pro leg press, Pro hack squat, Pro pull-up bar; stage 0 only by eye on the squat.

**North Star v4.1.** Seen next to v4, same frame and light: the floor shows through the chalk and the crack cools to gold. Not worse, so it is live. The only blind scores are v4's (Gemini 7, fresh agent 6, against v2's 6 and 4.5); v4.1 has no blind score.

**Play proof.** Fresh Play: leg press 10 reps, a beat on every rep, 3 crack pieces, 0 client and 0 server errors, no leftovers. Squat 3 reps took EXP 81 -> 97.

Undo: `Art/VFX/loaded/northstar/NorthStar_v2_backup.luau`, `NorthStar_v4.luau`; the old poses are in place version 4640.
