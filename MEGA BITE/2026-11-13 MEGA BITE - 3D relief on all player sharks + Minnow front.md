---
tags: [mega-bite, art, fishkit, relief, build-log]
date: 2026-11-13
---
# MEGA BITE - 3D relief on all player sharks + the Minnow's nose

## Current state (14 Nov)
All player sharks have 3D relief, checked in Play (evolution 2-7 spawn with the new models, 0 errors). The nose fix was place save v284 (not published). **The Minnow was put back on 14 Nov evening** (owner: "minnow should go back to the one where my friend said it was bad"), so the live one is the first relief version, without the front and nose fixes: [[2026-11-14 MEGA BITE - Minnow revert, loose Leviathan, new bites, 4K Leviathan and Mosasaurus]]. Why relief: owner (13 Nov) "my friend said for the player sharks we should make it 3d and not just with textures". The kit PAINTED plates, seams and scars on a smooth body, so light never caught them and the outline stayed smooth (a picture wrapped on a balloon).

| Shark | Model | Texture | Coral | Lantern | Ghost | Ember |
|---|---|---|---|---|---|---|
| Minnow (front fix 13 Nov, not live) | 109207817439667 | 95082541061776 | 82557960387951 | 80013489721080 | 93594061352222 | 98065173126952 |
| Dunkleosteus (hse3) | 119713036518763 | not recorded | 88791190178581 | 116653728689041 | 116258858306770 | 121575859110771 |
| Clownfish (Piranha key; face repainted 14 Nov) | 122196184207784 | 116819693430896 | 121644393185718 | 80301870440702 | 108005810031726 | 108714310651768 |
| Barracuda | 101273344944415 | 90395502732071 | 110747914491988 | 89122225317826 | 108097149882328 | 120529174134187 |
| Reef Shark | 127323407638833 | 139902637491688 | 118735578077458 | 72051790896190 | 132971672468448 | 87819521552976 |
| Hammerhead | 83116494963994 | 127261169800962 | 80103688023453 | 134949315209083 | 135782722157157 | 138148667088526 |
| Great White | 98734994353495 | 91969056810542 | 91589738996014 | 122695288153251 | 116272346756692 | 136821592153750 |
| Megalodon | 71425818249139 | 116402184692651 | 116712491859333 | 86652665281556 | 87357358783702 | 83859466035476 |

**Live Minnow (since 14 Nov evening):** a copy of `ServerStorage.MB_Minnow_hse_relief_backup_13Nov`, which should be the pilot version (model 77630620681726, mesh 131598685349157, see the pilot section). **Nose version (not live; three more Minnow versions followed it on 14 Nov before the revert, see [[2026-11 MEGA BITE - merged log]]):** model **117387754280623**, mesh **90209228481490**, same texture 95082541061776 and the same 4 skins (file `Art\Minnow_hse\nose_14Nov\Minnow_hse_nose_v3.fbx`).

## Relief method
- Builder step (`Art\FishKit_v3_hse\fishbuild_relief.py`, later `fishbuild_relief_v2.py`; key `relief` in rig.json): head faces cut finer, each vertex moves along its normal by a height read from the texture (dark line = groove, light form = bump). Same UVs, so textures and skins still fit. Relief moves the surface in and out only; separate shells (armour plates) are not done this way.
- Settings for the six: x_from = -0.40 x length (head + front body; Clownfish -0.45), amp 0.010, wide 16, contrast 0.11, up 0.4, soft 3.5, jaw_k 0.35, end_fade 0.04, belly_rows 0.2. `side_only = [0.35, 0.75]` (relief only where the side view sees the surface, else the snout outline became a saw-tooth), `skip_px` on each painted eye (glowing eyes stay clean).
- Other keys: `end_fade` (none at nose/tail poles, where it crumpled), `belly_rows` (none on the stretched belly), each texture band filtered on its own (blurring across a band edge made false cracks), `dome_px` (painted eye becomes a real eyeball; only on the side-facing part), `jaw_k`, `front_pow = 4` (only faces looking straight ahead take the front view, so the white face ring doesn't stripe the cheeks).
- **Triangles** (owner rule; first try 29-34K was too many): lighter base mesh `NR=34, NA=26, fin_step=14, fin_grid=18` gives Barracuda 17,980 / Reef Shark 18,046 / Hammerhead 18,710 / Great White 18,730 / Megalodon 18,838 / Clownfish ~11K (the pilot Minnow, with `fin_step=13, fin_grid=18`, was 18,420; painted 10,406).
- Install: `ServerStorage.MB_Reinstall(KEY, modelId, texId, backupName)` (CURRENT model as template, parks the 11 Nov v1 backup, sets the texture). Backups `MB_<KEY>_preRelief_backup_13Nov`, `GameConfig_preRelief6_13Nov`; SkinTex lines keep old ids in a comment (`GameConfig.Store.SkinTex.Minnow`).
- Files: `Art\Relief_13Nov\<Shark>\` (fbx, tex, skins, cfg.py, rig.json, views, skin sheets) and the kit files.

## Open
- A newly evolved shark is pitch black for a moment while its texture loads (Great White, Clownfish): (done 13 Nov: `StarterPlayerScripts.MB_Preload` loads all shark textures when a player joins).
- Phone performance with several relief sharks on screen is not measured.
- A faint dark vertical line on the Minnow's back in one in-game 3/4 shot (not in side view), not tracked down.
- (Done by 14 Nov) Mosasaurus and Leviathan were to be built with relief from the start (pilot plan).

## The Minnow's front and nose
- **Front (13 Nov).** Owner: "the first evolution fish front looks funny too. do 3,4,5 and then 1,2 and then 6 at last. no questions". It had TWO smiles (side-view mouth wrapped round each cheek), a pinched beak crease, white belly up to the nose tip. Cause: `front_box` off to the left and too narrow (968..1238 instead of 1035..1360) and the front view never used for paint (`front_w = 0`). Fix: right box, `front_w = 1.4`, front view cleaned first (`fixfront`: eyes filled with skin, pelvic fins and chin outline removed), eyeball dome 0.04 -> 0.075. Result: one centred smile under a round yellow muzzle. Backups `MB_Minnow_hse_relief_backup_13Nov`, `MB_Minnow_front_v3a_backup_13Nov`. Vault `Art\Minnow_hse\front_v3\` (cfg.py, rig.json, sheet_frontclean.png, views). Clownfish got the same fix (`fixfront.py`).
- **Nose (14 Nov).** Owner: "the nose just needed to stick out a bit", "C shape from the side, not <", "eyes stick out a bit less". After three full redesigns (v4-v6, `art/minnow` in the session folder) the owner chose to KEEP this Minnow and only fix the nose: edit of `front_v3\Minnow_hse_front_eyes.fbx` (same verts, UVs, weights, bones): whole head front moved forward evenly (0.19 kit units, ~0.4 studs), eye domes pressed 35% back, the flat nose-cap disc with sunken rim (looked like a hole) smoothed into one round tip. Backup `ServerStorage.MB_Minnow_preNose_backup_14Nov`.

## History: Clownfish before the repaint (13 Nov)
Model 108495866826428, texture 113504433067486, Coral 110976244684845, Lantern 74385196650519, Ghost 70598051229968, Ember 98895299603020.

## History: the pilot (13 Nov, 13:50-14:40)
- Dunkleosteus (hse3) first: owner "also for the starter fish (the first evolution) too", "front looks funny". Settings `{x_from=-2.08 (head only), cuts=1, amp=0.011, wide=18, contrast=0.10, up=0.4, soft=4.0, fade=0.2}`; 16,661 tris vs 13,136 painted (first try 24,361; paid for with `fin_step=15, fin_grid=20`, `NR=32, NA=24`); outline IoU 0.944 (was 0.947). Relief costs ~3,000-4,000 triangles unless fins are lightened.
- First relief asset 76709978946489 (mesh 78427980231591); painted build `ServerStorage.MB_Dunkleosteus_hse1_flat_backup_13Nov` (model 131587222338524). Pictures `Art\Dunkleosteus_hse\dunk_relief_before_after.jpg`, `MEGA_BITE_Dunkleosteus_3D_relief_before_after_ingame.jpg`.
- hse3 front fix (a frowning face painted on the nose, side blades, hidden eyes): `front_w=0`, `fwd_deg=30`, `tooth_inset=0.52`, `tooth_start=0.78`, `tooth_px=110`, `n_lo=0`, `jaw_k=0.35`, `texfix.py` inpaints a dark jaw streak. Model **119713036518763** (mesh 118347879396376), skins Coral 88791190178581, Lantern 116653728689041, Ghost 116258858306770, Ember 121575859110771; 16,685 tris; files `Art\Dunkleosteus_hse\hse3\`; hse2 backup `ServerStorage.MB_Dunkleosteus_hse2_backup_13Nov`.
- First Minnow 3D pilot: model 77630620681726 (mesh 131598685349157), skins 136562207829390 / 104812335900169 / 81115071587659 / 93608642056371 (re-made because the lighter fins changed the texture), lighter fins `fin_step=13, fin_grid=18`, files `Art\Minnow_hse\relief\`, backups `MB_Minnow_hse_painted_backup_13Nov`, `GameConfig_preRelief_13Nov`, picture `MEGA_BITE_3D_Minnow_and_Dunkleosteus_front_13Nov.jpg`. Replaced the same day by the front fix, then put back live on 14 Nov evening.
