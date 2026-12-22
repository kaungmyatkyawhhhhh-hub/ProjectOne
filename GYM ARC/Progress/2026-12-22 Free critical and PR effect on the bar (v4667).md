---
tags: [gymarc, progress, vfx]
---
# Free critical and PR effect on the bar (v4667, saved, not published)
**What changed**
- Free critical: the loaded bar whips, the plate rims go white-hot then ember, sparks fly off both ends. The floor crack stays. The gold tent, white poles, ring and grey blocks are gone.
- New record: a bigger whip, rims in the weight's plate colour, chalk off the bar. The two heaviest bands light three white judge lamps on the record banner.
- Machines without loaded ends (weight stacks, dumbbells) keep the old effects.
- Leg curl and calf raise: hands hold the real grips, and the leg curl head is clear of the tower.

**Checked in Play, temporary data**
- 10 critical squat reps and 5 bench reps: all counted and paid, 0 errors, nothing left behind.
- A record really earned on the squat (255 LB): banner and rims fire together.
- Blind round, Gemini, fresh chats: critical 6 vs 4, record 5 vs 3. Strips and setup: `Art/LiftFX/gate/iron_v4667/`.
- Record on a phone at graphics 1: rims and lamps readable.

**Not checked**
- The lamps on a top-band record earned by playing (weights unlock one step at a time); they were triggered by a test call.
- Reduce Motion (code only), how it looks to other players, leg press view, stage 0 grips.

Code: `Shared.VFX.LiftIron` (copy: `Art/LiftFX/LiftIron.luau`), `LiftFX`, `LiftMoment`, `MachineClient`. Undo: place version 4658.
