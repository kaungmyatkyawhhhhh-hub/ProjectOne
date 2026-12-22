# North Star lift: v4 vs v2, blind round 2, 22 Dec 2026

**Result: v4 won with both reviewers, but is below the target of 8.** v4 is in the place (v4637) as `LiftKits.NorthStarV4`, NOT live. v2 is still live.

Setup, written before scoring: `Art/VFX/loaded/northstar/blind2/key.json`. Same station, camera, times and prompt as round 1. A = old, B = new.

| Reviewer | New (v4) | Old (v2) | Ships |
|---|---|---|---|
| Gemini, temporary chat | 7 | 6 | new ("barely") |
| Fresh Claude agent, saw only the two sheets | 6 | 4.5 | new |
| Claude (author, not blind, scored first) | 7.5 | 5.5 | new |

ChatGPT did not take part: it was signed out in Chrome. The agent replaced it, decided before any score was read. It is weaker evidence (same model family as the author).

Gemini, new / old: heavy 8 / 5, premium 7 / 6, readable 7 / 7, not overstimulating 5 / 7, unique 4 / 5.
Agent, new / old: heavy 7 / 3, premium 6 / 4.5, readable 7 / 6, not overstimulating 6 / 7.5, unique 4.5 / 5.

**Both said:** rep chalk too thick; the crack lingers or stands still; ring + crack is a common Roblox effect. The agent also wants the bar and plates to react on a critical.

**v4.1 (`NorthStar_v4_1.luau`, offline test only, not in the place, not seen in Play, not rated):** rep chalk halved; the crack runs outward over 0.12 s, turns at random and cools to gold. Uniqueness is not solved.

Limits: still frames, no motion or sound; one camera, one station.

## Checked in Play
- v4 at phone size (a06) with graphics 1: critical and rep readable. Reduced Motion: smaller, no chalk.
- Flat Bench set end: the release now shows, once, on rep 10 in two sets. Tested with the live v2 kit, not v4.

## Found on the way: lifting was broken on the server
MachineService calls `PlayerData.HoldStaminaRegen` on every rep, but PlayerData had gone back to its copy from before 18 Dec (identical to `ServerStorage.StaminaRegen_Before18Dec`), so the function was gone. Every rep threw at MachineService:983 and gave nothing; the client still counted it. I put back both 18 Dec edits (the function, and recovery to 25%). After it: 10 reps, no error, EXP 81 to 132. Saved v4637. When it went back, who did it, and whether a published version has it: not known.
