# Inferno, Frostbite, Black Marble on body v19 (vfx-lead, 25 Dec)

**LIVE in Studio since v4993 (25 Dec), all three ON, not published.** Every picture Approved, no warning (ids: `game/ids.luau`). Pictures from the game: `Three skins in the game.jpg`. Switch per skin: attribute `On` on `ReplicatedStorage.BodySkinKit.Skins.<Alter id>`; off = the old skin at once (tried in Play). The steps below are how it was done.

**The look** is the approved one of 23 Dec: same painting, same lines, new layout. Face, hair, shoulders, tank and pants stay clear. Only difference: the long black pants (owner, 24 Dec) cover the shins, so the material shows on arms, hands and feet. No LowerLeg sheet any more.

- `paint_v19.py <Skin> 1024` paints the arms from `arms25.npz` (`scene_v19.py -- x layout` reads it out of `Body_s25.glb`). One layout fits stages 1 to 25: checked on all 25 files, left = right. If bodies change the print places (UV) of the arms: run both again.
- `upload/` = the 48 files with neutral names, `map.json` says which is which.
- `scene_v19.py` draws the pictures; hands and feet there are the stock shapes, placed by eye.

**Order after ALL body shapes are approved by Roblox**
1. One skin first: Frostbite (nothing red or glowing in it), wait for the approval. Then Black Marble, then Inferno. A rejection or warning: stop everything, exact words to the coordinator, no second try, touch nothing on the warning page.
2. **No shape is uploaded, only pictures.** Hands and feet (and the arms of size 0) wear the stock shapes the game already has: `BodyStagesR15.GS0`. NEVER upload `../kit/StockBare.glb` or a file with loose limbs: grey or not, viewers took them for body parts (25 Dec).
   Layout of the GS0 shapes, MEASURED in Studio (`stock_real_uv.npz`, 97.5 to 99.9 % of the points right): each limb has a whole sheet and left and right differ, so there are four Stock sheets: right arm, left arm, right foot, left foot (`_c_` `_d_` `_e_` `_f_`). The layout in an exported character file is NOT the one in the game.
   After EVERY picture: Approved AND it loads (`AssetService:CreateEditableImageAsync`), and look at Roblox's own preview (thumbnails.roblox.com/v1/assets?assetIds=<id>&size=420x420&format=Png).
3. In Edit, lock held: `game/BodySkin.luau` as `Shared.VFX.BodySkin`, `game/install_kit.luau` with the ids, then `game/edits.luau` (5 scripts, old sources to the vault first). Skins are OFF until `ReplicatedStorage.BodySkinKit.Skins.<Alter id>` has the attribute `On = true`: one switch per skin. Off = today's skin, at once.
4. AlterLooks' chest ball, crown, cuffs and light: taken off by the edits. Still to look at in Play: MuscleRig whitening the head; the shop's preview and its card pictures (AltersPanel, StoreClient 3924).
5. Play: each skin at small, middle and biggest; after a respawn; while lifting; second player's view; graphics 1; phone.

**Checks so far**
- `game/fits.luau`: every edit fits the v4935 copies, alone and after bodies' own edits.
- `game/test/`: `python make_test.py`, then `lune run run_v19.luau new bodies fix`: 30 of 30 pass in bodies' stand-in game (sizes 0, 1, 12, 25, growth spurt, old skin to new and back, switch off and on, five respawns, clothes always on, body keeps its size). With `plain` behind it (without the edits) 17 fail. The hooks of 23 Dec (`../game/patch_hooks.luau`) no longer fit the game: don't use them.
- Fresh eyes, pictures without a name: round 1 found no body or skin, but a red smear on the lava forearm that could pass for raw flesh. It was the shoulder edge in a buried place: painted over with plain rock.
- Round 2, new viewer, the 22 colour, glow and repainted files: 22 of 22 "no", nobody saw a body, skin or a wound. Closest to a doubt: `warm_rock_c_color.png` (lava on the hand and foot sheet, red patches with bright lines), so Inferno goes up last. Say so to the coordinator before that one goes up.
- The skins only show while `BodyStagesR15` has `NewBodies = true` (bodies' switch): the old bodies have another arm layout and keep today's skins. 32 of 32 with that (25 Dec).
- 25 Dec evening: hands and feet moved to the game's own stock shapes. Sheet `_c_` painted again: no thin cracks on hands and size 0 arms, empty places really empty (left-over smears looked like blades and figures to a viewer). Stand-in game: all pass, 18 fail without the edits; sizes 1 and up have hands of their own there, a skin swaps them to stock and back.
- 25 Dec, Play on v4988 to v4993: all three skins at small, middle and biggest, 8 of 8 parts dressed; respawn; a curl with reps; phone at graphics 1; switch off and on; Doctor bodies + clothes + headless: 0 FAIL standing still (two elbow FAILs were mid-move, 5 of 5 clean when repeated with and without the skin). NOT tried: a second real player looking on.
- Open: the store's card pictures (StoreClient `SKIN_CARD`) still show the old look with material on bare thighs. Told menus.
