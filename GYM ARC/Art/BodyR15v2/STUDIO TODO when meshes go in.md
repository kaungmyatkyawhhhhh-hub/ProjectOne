# Studio to-do when the new body meshes go in (take the Founder lock first)
From the 16 Dec full detail audit (GYM ARC/Progress/2026-12-16 Full detail audit.md):
1. Delete Workspace.Player: a loose, unanchored R6 dummy at (0,500,0) that falls next to the spawn on live servers.
2. Once the new meshes are live, move unused body sets out of ReplicatedStorage (to ServerStorage, or archive them): BodyStagesR16, BlockyMusclePads, MuscleShells, the R6 stage rigs. Phones download them for nothing.
3. Archive the dormant scripts AlterSkin, AlterLook, BlockyMuscle, MuscleShell and BodyVanishProbe.
4. Keep the standard R15 part names, "Head" and "LeftFoot"/"RightFoot" in particular. The GROW moment (GrowthFX, v4237, onboarding session) frames its shot from them and clones the character. The new meshes are welded onto the normal R15 parts, so the names stay. If that ever changes, tell the onboarding session (local_10dccb89).
