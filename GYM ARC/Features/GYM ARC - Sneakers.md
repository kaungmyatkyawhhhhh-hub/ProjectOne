---
tags: [gymarc, feature]
status: removed (23 Oct, owner)
---
Back to [[00 GYM ARC Home|GYM ARC Home]]

# GYM ARC - Sneakers (removed: nobody has shoes)

**Removed 23 Oct.** The owner: they look bad (prompt [[2026-10-23 GYM ARC Prompt - 35b Remove sneakers|35b]]), then "completely remove shoes" (prompt [[2026-10-23 GYM ARC Prompt - 35c Remove all shoes|35c]]).

## Now
- All feet of trainers, Coach Dex, Dante and posing show NPCs are bare, in their skin colour. No black block shoes (Duke, Volta, The Shadow), no shoe pictures (Coaches Sam, Nia, Lou, Rex), no dark shoe paint.
- Players' own Roblox shoes still show. Regular gym NPCs and rivals keep their feet as part of their normal Roblox clothes.
- The sneaker code is gone from `Shared/Gear`, `Config/Trainers`, `TrainerService`, `GymGoerService`, `NpcService`, `CosmeticService`. `GearClient` only calls `Gear.Fit`, so it needed no change. Asking for the "Sneakers" gear kind builds nothing and breaks nothing. No save ever held sneaker data.
- The imported mesh (13 pieces) is in `ServerStorage.SneakerBackup.Sneaker`; nothing loads it.
- **To bring them back:** revert game commit d9fccdd and move the model back to `ReplicatedStorage.GearMeshes`. 35c is game commit 1d3906b.

## Tested (23 Oct, Studio, temporary save)
All 16 characters on the server and Duke as follower after 35b; after 35c every trainer model has 0 shoe parts or pictures and skin-colour feet. No script errors, game tests pass.
![[GYM ARC/Screenshots/prompt35b/01_standing.jpg]]
![[GYM ARC/Screenshots/prompt35b/02_posing.jpg]]
![[GYM ARC/Screenshots/prompt35b/03_walking.jpg]]
![[GYM ARC/Screenshots/prompt35b/04_no_shoes_player_and_duke.jpg]]
![[GYM ARC/Screenshots/prompt35b/05_no_shoes_duke_feet.jpg]]

## History: how sneakers worked (built 22 Oct, [[2026-10-21 GYM ARC Prompt - 35 Sneakers|prompt 35]])
- A gear kind "Sneakers" in `Shared/Gear`, one copy welded to each foot; sized from the foot, or the calf when the calf was big; re-fitted on each client about twice a second (`GearClient`); no collision, touch, ray or shadow.
- Colors in `Config/Trainers`: Sam red, Nia green, Lou yellow, Rex purple (white stripes), Duke black + gold, Volta black + red, The Shadow black + purple, Atlas white + gold, gym NPCs black with one of six stripe colors (Dex red), players black + white.
- The mesh was imported by the owner (Claude had no tool to import a mesh file, and a live mesh would use the last of the 8 live-mesh slots the muscles need). Source: `Downloads\gym_arc_gear_meshes\sneaker.glb`; re-import keeps the part names (Shoe_Upper, Shoe_Midsole, Shoe_Lace ...) in one model named Sneaker.
