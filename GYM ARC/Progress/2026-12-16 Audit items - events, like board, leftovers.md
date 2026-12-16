# 2026-12-16 Audit items: events, like board, leftovers (saved v4227, not published)

From `2026-12-16 Full detail audit.md` (planning session).

1. **Advent catch-up**: already OK. `Config.Advent.State` never returns "missed"; every past day is "ready", OPEN ALL claims them all at once, Restore is free. No change.
2. **Two more opt-in events**: Tire flip (Deadlift, maxShare 2.4) and Atlas stones (Squat, maxShare 0.8) added to `Config.Events.Types`. The rotation is now Boulder → Tire → Farmers → Atlas. Same flow as before (invite, weight pick, timing bar, per-muscle result card).
   - The tire lies flat ahead of the player and flips over on every good step, standing up on edge mid-flip. The stone is welded at the chest. Platforms sit at each lane's finish line, and the stone is set down on the platform when the player crosses.
   - New **winner banner** for the whole server when an event ends: the fastest finisher, or the one who got furthest (LOADLINE top strip, 6 s).
   - Models via the Blender skill: Gemini sheet `Art/EventProps/sheet_gemini.png` and spec `build_spec.json` → `build_event_props.py` (headless Blender), gate `render_gate.py`.
     - Silhouette IoU: tire top 0.947, stone 0.993, platform 0.931.
     - check_backfaces: `FLAGGED {}`.
     - Tris: tire 4,496, stone 1,224 + chalk 396, platform 104.
     - Assets: Tire 116038592001342, AtlasStone 115349631389015, AtlasPlatform 114594274731398.
     - Stored as `ServerStorage.EventKit`. Materials: Rubber, Granite, Concrete; the chalk cap is SmoothPlastic at 0.62 transparency.
3. **Like-goal board** `Workspace.Gym.Facility.LikeGoalBoard`: a mirror twin of the EventBoard on the other side of the spawn.
   - Shows "NEXT CODE AT 300 LIKES · LIKES n / 300" plus an ember progress bar.
   - Driven by `ServerScriptService.LikeGoalService`, which reads the votes API through games.roproxy.com every 2 min and sets the ReplicatedStorage attribute `LikeCount`. The goal is `Config.Codes.LikeGoal.likes`.
   - The Edit-mode HTTP probe is blocked by the Assistant allowlist, so the live fetch is NOT verified. If the fetch fails, the board shows only the goal.
4. **Leftover scripts**: NpcSantaHats, GoldenEraVisit and GemMineVisit were moved to `ServerStorage.Removed_16Dec_Leftovers`, disabled (this is the backup).

Not done: the Xmas_Enabled key in Creator Hub Configs needs the owner. Not Play-tested (Edit checks only, everything compiles).

**Update (v4230, money session's asks):**
- The like count's main source is now the Creator Hub Configs key `LikeGoal_Current` (number, added to LiveConfig.Defaults, read from `Live_LikeGoal_Current`), so the owner can set it by hand.
- roproxy is optional: polled at most every 5 min, only while that key is unset, and a failure keeps the last value.
- The goal is always `Config.Codes.LikeGoal.likes`.
- When the count is unknown, the board shows only "NEXT CODE AT <goal> LIKES" (no 0/goal, no bar).
- The events above were removed later the same day (v4229, see Decisions.md).
