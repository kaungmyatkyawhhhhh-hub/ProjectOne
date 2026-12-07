# North Star world stand (GYM ARC, 7 Dec 2026)

A plinth by the spawn shows the North Star limited aura on a copy of the player's own avatar, with a sign that shows the live stock.

- `build_stand.lua`: builds `workspace.Gym.NorthStarStand` in Edit (the plinth, the dressed BaconHair fallback mannequin, the sign through BoardPlacer, and the StandZone).
- `AuraStandClient.lua`: installed as `StarterPlayer.StarterPlayerScripts.AuraStandClient`. It:
  - copies the local player's avatar onto the plinth;
  - adds AuraVFX plus NorthStarFX at full power, off past 140 studs;
  - writes the live stock and the Config words on the sign;
  - opens the Store on North Star when the prompt is used.

## Layout table
| zone | object | position (x, z) | ground y | facing | size | why here |
|---|---|---|---|---|---|---|
| Main floor | Plinth + mannequin | (5, -53) | 0.15 | the spawn (6, -26) | 5 x 5 | Right of the spawn sight line, 27 studs ahead. Clear of the Legend NPC visit spot (-8, -44). 15 studs from the LegPress prompts. |
| Main floor | NorthStarSign (BoardPlacer) | (10, -59) | 0.15 | angle -50.2, tilt back 10 | 6 x 3.6 panel, centre y 6.2 | Behind and right of the plinth, readable from the spawn and the aisle. |
| Main floor | SeePrompt | on the plinth | - | - | distance 9 | Its 4x4 standing spot in front of the plinth is free. Other prompts are at least 6 studs away. |

MapAudit: clean apart from the old `Xmas.FreeGift unreachable` line, which isn't from this stand.

Shots in `GYM ARC/Research/offer_design_2026-12-07/ours/`:
- `stand_spawn_eye.jpg`
- `stand_close.jpg`
- `stand_prompt_opens_store.jpg`
