# GauntletFX v3: Studio hold checklist (my turn comes after north-star and great-xmas-event in the lock chain)
Owner rule 10 Dec: no Play test, no screenshots of the game. Patch, compile-check, save, report what the owner should test.

1. Lock: write my line on top, push, re-read ~20 s later.
2. Upload `mesh/NSGauntletFX_R.glb` and `mesh/NSGauntletFX_L.glb`:
   - Open Cloud `/assets/v1/assets`, assetType Model, creator group 33151111;
   - poll the operation;
   - `insert_asset` each into workspace;
   - rename them NSGauntletFX_R / NSGauntletFX_L.
3. Run `install_fx.lua` (Edit). It gives GymAssets.NSGauntletFX_R / _L.
4. Replace `ReplicatedStorage.Shared.VFX.GauntletFX` Source with `GauntletFX_v3.luau`:
   - keep the old one as ServerStorage.Backups.GauntletFX_v2;
   - compile-check with loadstring.
5. MachineClient line ~4035, multi_edit:
   - old: `if state.big or state.testBig then require(Shared.VFX.LiftFX).Critical(character, model, mine) elseif`
   - new: `if state.big or state.testBig then pcall(function() require(Shared.VFX.GauntletFX).Crit(character) end) end\n` + the same line again (the crit burst lands on the same frame as LiftFX.Critical, which fires NorthStarBig.FireCrit -> DragonAura.Crit).
   - compile-check.
6. Check that the v2 leftovers are gone:
   - GauntletFX v3 does not make the v2 billboard / emitters / light;
   - old gear models only have them until a respawn: fine.
7. Save. Release the lock as DONE. Commit the vault.
8. Report to the founder: what the owner should test (equip the gauntlets, lift: wisps + trail + dust; reps: flash + ring; crit: red blades with the serpent's roar; another player's gauntlets at 20 / 45 / 70 studs).
