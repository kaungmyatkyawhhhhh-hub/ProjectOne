# SERVER LIFT-OFF: patch to apply (prepared offline 10 Dec, great-xmas-event)

Founder order (10 Dec), from the study's fix #1, `2026-12-10 Boredom + 1k CCU study.md`. The Blizzard becomes a 90 s whole-server LIFT-OFF every 10 min.

**Waiting on the founder:** the EXP number. Asked "50x for all, or 5x". It is one config value: `Advent.Blizzard.Gains`.

## 1. Config: `ReplicatedStorage.Shared.Config.Advent`
```lua
Advent.Blizzard = { Every = 600, FirstAfter = 420, Length = 90, Mult = 3, Gains = 50 --[[founder's number]],
	MinReps = 10, Rolls = { 3, 2, 1 }, CrownSeconds = 600 }
```
- **FirstAfter:** consider 240 (at 4 min, in the minute 5-20 hole).
- **Gains:** the EXP is added (additive in BoostService). Gains 50 means +4900%.

## 2. Server: `ServerScriptService.Server.BlizzardService`
Replace it with `BlizzardService.lua` (this folder). What it does:
- counts reps;
- publishes `LiftOffTop` (JSON) plus `LiftOffRank` and `LiftOffReps` for each player;
- at the end it gives the free rolls (`TrainerService.AddFreeRolls`) and sets `LiftOffCrownUntil` on the #1;
- it sends `PlayerEvent "LiftOffResult"`.

## 3. Hook: `MachineService`, next to line 1578 (`AdventService.OnRep`)
```lua
pcall(function() require(script.Parent.BlizzardService).OnRep(player) end)
```
Check: the tutorial's reps shouldn't count. It's fine: Advent is off in the tutorial for canes only, and the board needs real reps anyway. Optionally skip it when `tutorialStep < Done`.

## 4. Client: `BlizzardClient` (the countdown is always on and renamed)
- **Titles:**
  - "BLIZZARD!" becomes "LIFT-OFF!"
  - "BLIZZARD SOON" becomes "LIFT-OFF SOON"
  - "BLIZZARD OVER" becomes "LIFT-OFF OVER"
- **Sub line while it's on:** "LIFT NOW! Most reps wins · +X% EXP". The full text is used only when it fits.
- **Always on:** when it's not on, not soon and not over, show the **mini** chip (snowflake + clock "4:32"). Don't claim the top for it: no TopClaim, the lane stays free. It is placed **right of centre**: `AnchorPoint (0,0)`, `Position (0.5, 76, 0, y)`, so it never sits on JOIN GROUP (132 px wide, centred, ±66). A tap opens a toast "LIFT-OFF every 10 min: most reps wins a crown + rolls".
- Keep the X fold as it is.

## 5. New client: `StarterPlayerScripts.LiftOffClient`
Copy it from `LiftOffClient.lua` (this folder).
- **TOP LIFTERS board:** a kit hud_box at the top right, under the chip lane.
- **Crown:** the kit crown image (`102485338284122`) in a BillboardGui, plus a soft gold Highlight on the #1 for 10 min.
- **One result toast:** QuestClaim, with no other sound.

Before applying, check:
- that `Notify` has the "trophy" icon key (else use "sparkles");
- that `Theme.Panel` and `Kit.UnderTopbar` take these args;
- that the board doesn't overlap the right-side HUD (rings, the boost pills) on a phone.

## 6. Other text
These still say "BLIZZARD = 3x":
- `WinterLiftsClient` row 2;
- the `ActiveBoostsClient` pill "+50% EXP FOR EVERYONE";
- the AdventClient "NEED X MORE" lines.

Update them to LIFT-OFF and the real EXP number.

## Not done / owner tests
- 2-player test: the board order and the crown on another player.
- Phone: where the board sits.
- Whether the roll toast clashes with the Gift Lift toast (they're about 5 min apart, so it should be fine).
