# Winter Shop item icons (worker winter-icons, PARKED 8 Dec until the founder's publish is out)

Job: redo the icons of the 5 cane items as renders of OUR buff avatar wearing each one, in a dynamic pose (double-biceps flex), on a lit backdrop with a vignette and a glow in the item's colour (style: North Star card `Art/AuraPortraits/card6/NorthStar.png`, aura portraits).

Items (from Studio, read-only):
| id | where | kind | colour / bg | current image |
|---|---|---|---|---|
| SantaHat | Config.Advent.Shop + Config.Seasonal | hat (XmasItems.SantaHat) | #E8343C / #4B1924 | rbxassetid://103701572655246 |
| Gingerbread | Config.Advent.Shop | skin (SkinStages Alter_Gingerbread + _T) | #B9743E / #50301A | rbxassetid://83288976003949 |
| FrostTitan | Config.Advent.Shop | skin (Alter_FrostTitan + _T) | #7FD4FF / #142E49 | rbxassetid://126101306300594 |
| FrostScarf | Config.Advent.Climb + Config.Seasonal | neck accessory (XmasItems.FrostScarf) | #9FE3FF / #17324A | rbxassetid://75792971327470 |
| BlizzardCrown | Config.Advent.Climb + Config.Seasonal | hat (XmasItems.BlizzardCrown) | #7FD4FF / #2A2140 | rbxassetid://128015359380384 |
Blizzard Aura already has a v6 aura portrait, so it's left out.

Files:
- `winter_icon_rig.lua`: client rig for Play (execute_luau). `W.dress(id)` -> capture on black; `W.bg(true)` -> capture on white; `W.plate(false/true)` once. Save as raw/<id>_b.jpg, raw/<id>_w.jpg, raw/plate_b.jpg, raw/plate_w.jpg.
- `compose.py`: matte + square 512 backdrop/glow/vignette -> out/<id>_render.png.

To resume (after the publish, with the Studio lock):
1. Take the lock (Play render only, no save). Run the rig; check the flex pose works (anchored root, Motor6D C0). If muscle meshes don't follow, fall back to the v6 standing pose with a 3/4 camera.
2. compose.py, then a Gemini enhance pass per icon ("keep pose, character, clothing and item exactly; richer light only"), ChatGPT if Gemini runs out. Zoom the face at 100%.
3. Upload to the group (Creator Hub decal -> Image id), swap `image` in Config.Advent (Shop/Climb) and Config.Seasonal, check the Winter Shop + GEAR tab at phone size, log in Decisions, push.
