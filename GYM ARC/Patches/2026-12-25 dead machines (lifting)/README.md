# Dead machines (25 Dec 2026, lifting)

**Status: prepared offline. Not in the place, not Play-tested.**

## What was wrong
In one Play of v4998, 76 of 119 machines were dead on the player's screen: you get on, but the hands stay off the bar and the counter stays 0. The server counts the reps.

- MachineClient set a machine up only when Roblox's one-time "Machine" tag signal arrived. Nothing checked again, so one missed signal = dead for good.
- **Proven** (onboarding's probes): on a dead machine none of the setup's listeners react, and setting it up again cures it.
- **Not proven:** why the signal was missed in that Play. My guess is Roblox's event queue overflowing ("Exponential deferred event growth", MachineHud line 515).
- v4935 has the same hole: the registering code in v4998 matches the 23 and 24 Dec copies, except two lines about other lifters' reps. There is no exact v4935 file here.

## The fix
MachineClient:
- Twice a second every machine is looked at; each complete one that isn't set up yet gets set up, once.
- Stepping on a missed machine sets it up at once.
- An error in one machine never stops the others; that machine is tried again after 2, 4, 8 ... 30 s.
- A machine that goes away and comes back is let go of and set up cleanly (before: double listeners).
- Off switch: `ReplicatedStorage` attribute `MachineSweepOff` = true stops only the twice-a-second check, live. The signals and the step-on net stay on.

MachineHud line 515 (a precaution, not shown to be the real source of the warning): the weight's text is placed once per frame (Layout.Dirty) instead of inside its own size event.

## Files
| File | Use |
|---|---|
| `edits.luau` | the text edits |
| `patch.luau` | Edit: MODE = "dry" / "apply" / "undo", with edits.luau's text in `_G.EDITS` |
| `test.luau` | offline: `lune run test <MachineClient source>`; runs each case on the old and the new text |
| `storm.luau` | Play, Client: makes an event storm on purpose and counts lost tag signals. Lost signals support the guess above; none lost does not disprove it |
| `check.luau` | Play, Client: counts dead machines; FAULT = true makes the fault on purpose |

## In Studio (once onboarding hands it over)
1. `patch.luau` dry. All texts must be found once in both live scripts, and it must compile.
2. Old script: Play, `check.luau` with FAULT = true. Expect DEAD 1.
   In the same Play run `storm.luau` once, last (it can leave the client upset).
3. Apply, Play, the same check. Expect DEAD 0. Then lift on the bench, deadlift, a Members gym machine, the leg press and a stack machine.
4. Save, check that the version went up.

## The same hole elsewhere (read in the 24 Dec copies, nothing changed)
None of these can hold a player fast in place. The first two can make something unusable until a later signal.

| Script | What a missed signal costs |
|---|---|
| MachineKeyClient | that machine gets no E key. Heals by itself: any later machine or table signal rebuilds the whole list. In the bad Play the key did work |
| NpcPromptGate | an NPC's prompt keeps its old key and look, so talking to him may not work |
| ArmWrestleClient | the match runs, but the arms don't move at that table |
| MachineSignsClient | no name sign over the machine until the next signal |
| UnlockGateClient | a locked machine looks open; the server still says no |
| AuraStandClient | the stand shows no aura (North Star too) |
| CoachDexClient, NpcLookClient | stands still, doesn't look at you |
| TrainerClient, WorldBoardsClient | an empty trainer or leader board (leader boards are refilled by a loop) |
| PowerliftingClient, StrongmanClient, VipFlourishClient, AlterLookClient | a missing sound or effect on that machine |
| SkateClient | that rail can't be ground |
| TownClient | that sliding door stays shut on screen (whether you can still walk through is not checked) |
| AreaSignsClient, NameplateClient, PoseClient, TextDepthClient | looks only |

PlateClient reads the tag list again and again, so it has no hole.

## In the place: v5001 (25 Dec, saved, not published)

| Play | Result |
|---|---|
| v4998, untouched | the real fault came up by itself: 42 alive, **55 dead**; planted fault +1 dead; "Exponential deferred event growth" (MachineHud 515) twice at the start |
| fix in, repeat check off | 114 alive, planted machine **dead** |
| repeat check on, 1.2 s later | 118 alive, **0 dead** |
| PC, past the tutorial | bench, leg press, deadlift, stack machine (Lateral Raise) lift; leg press and deadlift: 2 clicks = 2 reps; 116 machines taken out and put back 3 times: 0 dead, 0 moved, none lifted twice, no errors |
| phone (Galaxy A06 size) | 115 alive, 0 bad; pull-up lifts |

Frame time with the check off / on: PC 22.9 / 23.2 ms, phone size 26.4 / 26.1 ms (this PC, not a real phone).

- Forced storm (`storm.luau`): 1 warning, 76 of 76 signals heard. The storm is still a guess: seen in both bad starts, never shown to lose a signal.
- A pull-up machine cannot show the planted fault (it also has a part called "Bar"); the check uses a crunch bench.
- Not tried: a Members gym machine, stone and keg (their world is not open), a real phone, a bad start healing by itself.
- Lifts of others far away or off screen stand still on purpose (old rule, saves phones): do not count them as dead.
- If `start_stop_play` hangs on "Start play hasn't finished yet": `StudioTestService:ExecutePlayModeAsync({})` in a `task.spawn` from Edit starts Play.

## v5002: the counter (onboarding's wish)

`MachinesRescued` on the player (this screen only) counts every machine that the repeat check or a step-on set up because its signal had not. 0 = a good start; "rescued 76, dead 0" = a bad start that healed. In Play: good start 0, three planted machines 3, 0 dead. Offline: the 76 lost ones count 76.
