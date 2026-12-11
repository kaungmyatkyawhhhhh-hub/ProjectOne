> **DROPPED 10 Dec (founder + owner):** the owner said "theres already blizzard", and the old 10-min LIFT-OFF contest + crown were removed with RECORD LIFT (v3511). Don't apply the Lift-Off. BlizzardService.lua and LiftOffClient.lua in this folder are kept only for the record.
>
> **Batch-2 hold keeps only:**
> 1. BlizzardClient: `Audio.PlayUI("XmasBells")` becomes `Audio.PlayUI("XmasBells", { volume = 0.2 })` (4 → 0.8; the def stays at 4).
> 2. Rush Hour stays off: `Economy.RushHour.Enabled = false`. Check that no client shows its pill.

# SERVER LIFT-OFF: patch to apply (prepared offline 10 Dec, great-xmas-event)

Founder order (10 Dec), from the study's fix #1, `2026-12-10 Boredom + 1k CCU study.md`. The Blizzard becomes a 90 s whole-server LIFT-OFF every 10 min.

**Founder decided (c), 10 Dec:** 3x EXP for everyone training during the 90 s, about 1.3x overall pace. The #1 gets the crown + x2 EXP for 10 min. The top 3 get more rolls; everyone who lifted gets a free roll. It must FEEL big through visuals (a big "3X LIFT-OFF" banner, the countdown, numbers popping), not through the number.

## 1. Config: `ReplicatedStorage.Shared.Config.Advent`
```lua
Advent.Blizzard = { Every = 600, FirstAfter = 420, Length = 90, Mult = 3, Gains = 1.5 }
Advent.LiftOff = { Gains = 3, MinReps = 10, Rolls = { 3, 2, 1 }, CrownSeconds = 600, CrownGains = 2 }
```
Gains = 3 means x3 (BoostService adds +200%). It replaces the Blizzard's 1.5 while a Lift-Off is on.
- **FirstAfter:** consider 240 (at 4 min, in the minute 5-20 hole).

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
- **Sound (founder, 10 Dec):** the start's `Audio.PlayUI("XmasBells")` becomes `Audio.PlayUI("XmasBells", { volume = 0.2 })`, which is 0.8 (the def stays at 4). The Whoosh stays as it is.
- **Make it feel big (founder):**
  - at the start, a big "3X LIFT-OFF!" banner. Use the kit's moment/title card (the same one as GROWTH SPURT), not a drawn plate; it shows for 2 s.
  - while it's on, each rep pops a "+1" by the chip and the board row bumps (UIScale 1 → 1.15 → 1).
  - in the last 10 s the clock turns red and ticks.

## 5. New client: `StarterPlayerScripts.LiftOffClient`
Copy it from `LiftOffClient.lua` (this folder).
- **TOP LIFTERS board:** a kit hud_box at the top right, under the chip lane.
- **Crown:** the kit crown image (`102485338284122`) in a BillboardGui, plus a soft gold Highlight on the #1 for 10 min.
- **One result toast:** QuestClaim, with no other sound.

Before applying, check:
- that `Notify` has the "trophy" icon key (else use "sparkles");
- that `Theme.Panel` and `Kit.UnderTopbar` take these args;
- that the board doesn't overlap the right-side HUD (rings, the boost pills) on a phone.

## 5b. Rush Hour stays off (founder, 10 Dec: Lift-Off replaces it)
- `Economy.RushHour.Enabled` is already `false` in the live place (cut list, 29 Oct), so the timed x2 coins and its pill don't run.
- When applying, check that it is still `false`, and that no client shows a Rush Hour pill when Enabled is false: grep `RushHour` in the client scripts.
- No code is deleted.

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
