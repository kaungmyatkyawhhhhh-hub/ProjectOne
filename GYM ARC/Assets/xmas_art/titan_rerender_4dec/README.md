# Frost Titan loading picture v2: with muscles (4 Dec 2026)
Owner: "frost titan in loading screen have no muscle" -> "re-render the frost titan loading picture with muscles".
Why the old one had none: it was rendered on 29 Nov while the statue sat on its pedestal outside Workspace.NPCs, and MuscleClient only draws muscles in NPCs (AdventService moves it there while the event is on).

## How it was made (repeatable)
1. Edit: Workspace attribute `TestChristmas = true` (the event moves the statue into Workspace.NPCs, so it gets its muscles). **Clear it afterwards (done).**
2. Play, client: rename the client copy to `FrostTitanStatue_Shot` (stops MegaLiftClient's spin), hold it with BindToRenderStep at a fixed angle (half-way between its own front and the camera), hide every ScreenGui + the character, force the camera.
3. Framing (FOV 70): statue pivot p = (80.05, 12.12, -162.02), its front look = (-0.958, 0, 0.287), right = look x Y. camPos = p + look*18.5 - right*9 + (0,-5.2,0); target = p + (0,-0.9,0) + right*3.2.
4. 3x3 tiles at FOV 31.7: base * CFrame.fromEulerAnglesYXZ(pitch {21.5, 0, -21.5}, yaw {35, 0, -35}); rotations in `spec.json`.
5. `python ../stitch.py spec.json stitched.png` (3200x1800, FOV 70) -> `../grade.py` -> `../tiles.py` -> two 960x1080 halves.

## Ids (group 33151111)
- loading_titan_v2_L.png: 99094908562058
- loading_titan_v2_R.png: 71551678697506
- Swapped in ReplicatedFirst.LoadingScreen (LOOK.Art) and Config/UI.LoadingArt. Old: 110960756891376 / 110260012590110 (backups: ServerStorage.UIFix_Before4Dec).
