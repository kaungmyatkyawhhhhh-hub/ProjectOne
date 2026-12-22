# New Inferno / Frostbite / Black Marble: how they go in (after Christmas, with the new bodies)
Owner said yes to the picture `Progress/2026-12-23 Three skins redo for the owner.jpg`. Perks, prices and names stay.
1. Limbs freezes the layout -> `bash all.sh 1024 <layout.npz> <folder with <Part>_n.png>` repaints everything (layout needs `<Part>_P` and `<Part>_UV` for UpperArm, LowerArm, LowerLeg). Look at the pictures again.
2. UPLOADS ARE STOPPED (23 Dec, account warning): only after the coordinator says uploads are open again. Look at every sheet as a picture first: stone / ice / marble on arms, hands, lower legs and feet only, never chest, bottom or a whole body. Checked 23 Dec: all 12 colour sheets show only stone and ice. Then upload `kit/<Skin>/*.png` and `kit/StockBare.glb`; put the ids in `kit/ids.json`.
3. Edit: `Shared.VFX.BodySkin` from `BodySkin.luau`, run `install_kit.luau`, add `Body.BodySkins = false`.
4. Run `test_patch.luau` on the LIVE StageBodyClient, then apply `patch_hooks.luau`. Write the old sources to the vault first.
5. Check in the live code, not covered by the patch: MuscleRig must not whiten the head (`Alters.PlainSkin`), `shortsUp` must keep the shorts when a new skin is worn, AlterLooks' old crowns / cuffs / chest ball must stay off for these three (they are not in the picture he approved), and TrainingGlow must still tint.
6. Play, temp data: each skin at stages 0, 8, 25; skin on and off; a second player's view; graphics 1; phone. Picture to the owner, then the switch on together with the new shop pictures.
