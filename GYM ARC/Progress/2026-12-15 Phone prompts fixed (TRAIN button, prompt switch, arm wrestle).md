---
tags: [gymarc, progress, mobile]
---
# 2026-12-15 Phone prompts fixed

Owner: "Mobile players cant play gym cuz proximity prompt is mostly broken. Fix these or the players cant even play the game."

Saved **v3882** (not published). Backups: `ServerStorage.TouchPrompt_Before15Dec`.

## What was broken
1. **Prompts switched off for good.** 7 scripts (Kit windows, ArmWrestle screen, trainer roll, tank top, photo mode, GrowthFX, menu) each saved `ProximityPromptService.Enabled`, set it false and later put "their" saved value back. Overlap two (a window open while the menu or the growth FX held them off) and one restored OFF: no prompt in the game worked for the rest of the session (PC too). Photo mode forced them ON over other holds.
2. **No tap target on phones.** Machine prompts are Custom style (no Roblox UI). MachineSignsClient's small key sits on the machine IT picks, but Roblox shows ONE prompt and flips between side-by-side machines several times a second; when they differ the sign shows no key at all.
3. **Through-wall machine.** Prompts don't need line of sight; Roblox picked the Pro Gym barbell row through the wall from in front of the main squat rack (a tap sat you there). A client can only trigger the prompt Roblox shows.
4. **Arm wrestling broken for everyone.** `ArmWrestleService:103 attempt to call a nil value`: `ladderChoices` called `strengthOf` before it was defined (14 Dec replan). Sitting at a table gave no opponents.

## Fix
- NEW `ReplicatedStorage.Shared.UI.PromptGate`: one switch with named holds (Hold/Release/Set); prompts on only when nobody holds; raw writes are put back. All 7 writers + LoadingScreen use it.
- NEW `StarterPlayerScripts.TouchPromptButton`: on touch, a big gold TRAIN / WRESTLE / OCCUPIED button above the jump button whenever a machine / arm-wrestle / dumbbell prompt is in reach. Picks the nearest one you can SEE (walls block, machines and people don't), 10x a second. Tap -> `PlayerAction "TouchPrompt"` -> server `Guard.TriggerFor` runs that prompt's own guarded handler (same distance + rate checks).
- `Guard.OnTriggered` keeps each prompt's checked handler; `Guard.TriggerFor(player, prompt)`. `GoToService` registers the "TouchPrompt" action (Machine / ArmWrestleTable prompts only).
- MachineSignsClient: the small billboard key hides on touch (still shows OCCUPIED).
- ArmWrestleService: `strengthOf` forward-declared.

## Checked (Studio Play, phone sim Galaxy A06)
- Incline/crunch bench, main squat rack: button steady (no blink), tap -> on the right machine.
- Pro arm-wrestle table: WRESTLE -> seated, ARM WRESTLE LADDER picker opens, no errors.
- PromptGate: overlapping holds released in the "bad" order -> prompts back on; a stray raw write corrected.
- Not checked: a real phone, dumbbell spots (same server path), PC E-key unchanged by design.

## Notes / follow-ups
- During the tutorial the "GO TO FLAT BENCH" button sits over the arm-wrestle picker's bottom (where STAND UP is).
- Studio MCP `execute_luau` resets the camera to Scriptable when the game changed it during a call: that looked like a frozen camera in tests; it is the tool, not the game.
