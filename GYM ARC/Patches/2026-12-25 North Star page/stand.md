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
