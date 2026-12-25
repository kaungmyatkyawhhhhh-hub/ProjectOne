# Inferno, Frostbite, Black Marble on body v19 (vfx-lead, 25 Dec)

**Offline ready. Nothing uploaded, nothing in the game.** Owner, 25 Dec: "Yes, upload them" (new bodies and these three skins). Picture: `Three skins on body v19.jpg`.

**The look** is the approved one of 23 Dec: same painting, same lines, new layout. Face, hair, shoulders, tank and pants stay clear. Only difference: the long black pants (owner, 24 Dec) cover the shins, so the material shows on arms, hands and feet. No LowerLeg sheet any more.

- `paint_v19.py <Skin> 1024` paints the arms from `arms25.npz` (`scene_v19.py -- x layout` reads it out of `Body_s25.glb`). One layout fits stages 1 to 25: checked on all 25 files, left = right. If bodies change the print places (UV) of the arms: run both again.
- `upload/` = the 39 files with neutral names, `map.json` says which is which.
- `scene_v19.py` draws the pictures; hands and feet there are the stock shapes, placed by eye.

**Order after ALL body shapes are approved by Roblox**
1. One skin first: Frostbite (nothing red or glowing in it), wait for the approval. Then Black Marble, then Inferno. A rejection or warning: stop everything, exact words to the coordinator, no second try, touch nothing on the warning page.
2. `StockBare.glb` (`../kit/`): the ten stock limb shapes with a clean layout, needed for hands and feet. A shape upload, so it goes with the bodies' rules.
3. In Edit, lock held: `game/BodySkin.luau` as `Shared.VFX.BodySkin`, `game/install_kit.luau` with the ids, then `game/edits.luau` (4 scripts, old sources to the vault first). Skins are OFF until `ReplicatedStorage.BodySkinKit.Skins.<Alter id>` has the attribute `On = true`: one switch per skin. Off = today's skin, at once.
4. Look at in the live code: does anything else dress a worn skin (AlterLooks' crown, cuffs, chest ball; MuscleRig whitening the head; the shop's preview and card pictures)?
5. Play: each skin at small, middle and biggest; after a respawn; while lifting; second player's view; graphics 1; phone.

**Checks so far**
- `game/fits.luau`: every edit fits the v4935 copies, alone and after bodies' own edits.
- `game/test/`: `python make_test.py`, then `lune run run_v19.luau new bodies fix`: 30 of 30 pass in bodies' stand-in game (sizes 0, 1, 12, 25, growth spurt, old skin to new and back, switch off and on, five respawns, clothes always on, body keeps its size). With `plain` behind it (without the edits) 17 fail. The hooks of 23 Dec (`../game/patch_hooks.luau`) no longer fit the game: don't use them.
- Fresh eyes, pictures without a name: round 1 found no body or skin, but a red smear on the lava forearm that could pass for raw flesh. It was the shoulder edge in a buried place: painted over with plain rock.
- Round 2, new viewer, the 22 colour, glow and repainted files: 22 of 22 "no", nobody saw a body, skin or a wound. Closest to a doubt: `warm_rock_c_color.png` (lava on the hand and foot sheet, red patches with bright lines), so Inferno goes up last. Say so to the coordinator before that one goes up.
- The skins only show while `BodyStagesR15` has `NewBodies = true` (bodies' switch): the old bodies have another arm layout and keep today's skins. 32 of 32 with that (25 Dec).
