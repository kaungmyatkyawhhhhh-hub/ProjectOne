# 31 Dec 2026: code clean-up (v5498, saved, not published)

Rules and next steps: [[Architecture]]

| | Before | After |
|---|---|---|
| Second copies of a script (`Round2`) | 16 | 0 |
| Modules nobody uses | 10 | 0 |
| Copied helpers found by ArchCheck | 36 (undercounted) | 0 |
| `Pose` compared with nil | 5 | 0 |

- About 15,600 lines moved to `ServerStorage.Removed_31Dec_Arch` (not deleted).
- `RepFeel` and `ActiveRep`: the copy that really ran is now the only one.
- 11 Lib modules (8 shared, 3 server); `Main` has one service list, same 70 services, same order.
- Real bug fixed on the way: after a pose, `Pose` stays `""`, so the show-off poses after a buff or an action and the held-item motion stayed blocked.
- Box ray: old and new answers equal in 5,000 random tries.

**Checked in Play (temporary data):** start, people, prompts, hud, windows, shop, reps, bag, growth, bosses, armwrestle, calm, speech, heights, lighting, oldsave, skins, skate, wear, offer, icons, phonefloor, machines, apart: PASS, no script errors.
**Not clean:** `firstmin` FAILS (squat 2 of 5 reps, then the tutorial step stands still). Same known failure as 30 Dec ([[2026-12-30 Low graphics look and new page text]]): the runner's shortcuts. By hand the squat step counted and moved on to the Crunch Bench; the later steps were not played by hand. `start` passed in the first Plays and failed once in the last (first floor arrow 117 degrees off at one spot): cause not found, look again before a publish.
**Not run:** `roam`, a real phone, v5494 side by side.

Goal: modular code, nothing broken | Check: ArchCheck 4 rules broken, now PASS | Verified by: GymArcCheck (automatic), no second person | Buffer: yes | 3D gate: no 3D made
