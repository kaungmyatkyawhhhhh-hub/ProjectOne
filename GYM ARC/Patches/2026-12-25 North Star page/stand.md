# North Star stand in the gym, 25 Dec (v4930)
By lifting. No uploads: everything is from the game.

**`Workspace.Gym.NorthStarStand.Mannequin` is a new model**
- Body: clone of `ReplicatedStorage.BodyStagesR15.GS24` (the body players wear now; the old one had the rough meshes of 17 Dec). Same height, feet at the same level as before.
- Head: `Workspace.NPCs.Marcus.Head` mesh and picture (`ApplyMesh` + `TextureID`), sized to the stage's head. Hair: his `MessyHair`, held by a Weld.
- Clothes: `GymArcSafeTop` in `DarkOutfit.Top`, trousers by `DarkOutfit.Legs`, `LongPants` = true.
- The old model's attributes were copied over.

**`StandV6Client`, three edits**
1. `POSE_A`: right arm low like the left (`RightShoulder {6,0,28}`, `RightElbow {18,0,0}`, `RightWrist {0,0,0}`; before `{25,-10,75}`, `{115,0,0}`, `{-25,0,0}`). The raised fist stood where the dragon's head rests.
2. In `animBody` the two lines that called `LiftFX.Preview` and `Dragon.Rep` are out: they sent the dragon round the face every 8 to 10 s.
3. `FACE_YAW` = -18 degrees; before 28, which put the dragon in front of the face for people walking past.

**Undo:** put the values above back; take the old Mannequin from v4928 in the version history.

**Trap:** a cloned `Accessory` keeps its `AccessoryRigidConstraint` tied to the head it came from. The clone pulled Marcus' head across the map to the stand. Destroy it in the clone, make a Weld.

# Second pass, 25 Dec (v4934)
Replan: swirls float beside him, gaps at the bent knees, he hovers.

**Check** (Play, 12 s; before -> now): feet above the stand 0.74 to 1.13 -> 0.00; knee bend 71 degrees -> 0, leg parts overlap 0.07; aura parts past the hands' reach (3.6 studs): swirls 5.3, star 5.7, flying shards 8.2 -> none.

- One switch, `opts.still`, passed by `AuraStandClient` for a `FixedBody` stand. Players' own auras never pass it.
  - `NorthStarBig`: no swirls (`NSB_Vortex`). The module still attaches: the dragon hangs on it, without it there is no dragon.
  - `NorthStarFX`: no bursts, no loose sparkles or streaks.
  - `PolarisCompassXmas`: star behind the head, facing the walkway (-Z); no light wisps.
- `StandV6Client`: `FLOAT_UP, FLOAT_AMP` 1.2, 0.25 -> 0, 0; hips, knees, ankles all 0 (before: hips 38 / 4, knees -70 / -22, ankles -45 / -55); no knee breathing.
- Stand attribute `AuraScale` 1.4 -> 1. Mannequin 0.534 lower (feet at y 1.86). Thighs 5% and shins 3% longer to close a hairline at the knees.

**Undo:** the values above, or the stand from v4931 in the version history.
