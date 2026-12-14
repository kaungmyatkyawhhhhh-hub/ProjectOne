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

## v3883: Roblox's own prompts (owner: TRAIN button off-style, "just use ... the roblox's one")
Owner, on the gold TRAIN button: "some of the UI such as these dont fit our style", then "just use a proximityprompt, the roblox's one and not our custom one because our custom one sometimes mostly breaks".
- Every Custom-style prompt is now Roblox's Default prompt: MachineService (machines + dumbbell spots), ArmWrestleService, QuestService (Coach Dex), MegaLiftService, 20 prompts placed in the map, 18 in ServerStorage.FutureWorlds. MachineSignsClient / KitPromptClient only draw for Custom prompts, so they stay quiet (the machine signs themselves still show).
- TRAIN button removed (`TouchPromptButton` disabled in `ServerStorage.TouchPrompt_Before15Dec` as `TouchPromptButton_Removed15Dec`); its `Guard.TriggerFor` + GoToService "TouchPrompt" action removed. PromptGate (prompts stuck off) and the arm-wrestle fix stay.
- RequiresLineOfSight stays off: on, it also hides the machine's own prompt (the prompt sits on the floor plate, the floor blocks the ray).
- Checked in Play: 0 Custom prompts left; at the main squat rack Roblox picks the squat rack's prompt; E seats you on it.
- Not checked: a phone tap on the prompt. Studio's MCP clicks don't reach 3D billboard buttons (even a PC mouse click didn't), and Studio screen captures don't draw AlwaysOnTop billboards, so the prompt can't be seen in captures. Tapping Roblox's default prompt is standard on phones; test on a real phone.
- Known: Roblox shows the one prompt nearest the screen centre within reach, so with the camera turned away it can still pick a machine behind a thin wall (Pro Gym barbell row behind the main squat racks).

## v3888: our own key, made unbreakable (owner: "on mobile i cant see the E to train ... use our own custom one but make sure it never breaks")
- v3883's Roblox default prompts undone: machine / arm-wrestle / dumbbell prompts (and Dex, Mega Lift) are Custom again.
- NEW `StarterPlayerScripts.MachineKeyClient` draws THE key on every device: every 0.1 s it picks one prompt (in reach, ranked like the sign by machine centre, first one in line of sight), sets every other machine prompt's reach to 0 on this device (so E / Roblox can only use the key's machine), and shows a flat screen key over that machine inside the safe middle of the screen (E on PC, X on gamepad, a bigger breathing tap dot on phones, TRAIN / WRESTLE, OCCUPIED in red). Tap / click -> PlayerAction "MachineKey" (GoToService) -> `Guard.TriggerFor` (the prompt's own guarded handler).
- MachineSignsClient's billboard key is off (sign, name and floor outline stay).
- Checked: phone sim at the flat bench shows the tap key + TRAIN; the server path seats you. A simulated click on the key didn't land in Studio (the device simulator shifts click x), so the tap itself still needs a real-phone try.
- Studio restarted once mid-test and lost the unsaved script; reinstalled and saved v3888.
