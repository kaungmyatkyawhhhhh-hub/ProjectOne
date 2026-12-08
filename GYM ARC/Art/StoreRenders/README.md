# Store real renders (founder, 8-9 Dec 2026)

Owner: "we get 0 sales cuz all our shop pictures look ai generated". Fix: every BIG Store picture is a real in-game render
of what the player gets: our own avatar, the game's own poses (`ReplicatedStorage.PoseData`), the real skins
(`ReplicatedStorage.SkinStages`) and the real aura VFX (`AuraVFX.Build`). No AI repaint. No ViewportFrames: plain images.

Owner on the Winter Arc reference: keep ONLY the principle (big cards = real renders of what you buy). Not their framing,
flat colour panels, burst icons or layout. Our cards keep their own kit frames, colours and finish. Check each card:
"would a player say we copied them?"

## Tools
- `store_render_rig_v7.lua`: the photo rig (client, Play). Pose + skin + aura + warm key upper-left + rim on the far
  side, fixed "bust" / "full" framings, black/white backdrop for mattes. Based on `../AuraPortraits/aura_icon_rig_v6.lua`.
- `compose_v7.py`: raw7 captures -> transparent cutouts in `out7/` (matte per shot; the aura's own emission kept as glow).

## Shot plan (first pass)
| tab | card | skin | pose | aura / prop | framing |
|---|---|---|---|---|---|
| Auras | each aura | Alter_Pumped | FrontDoubleBiceps / MostMuscular / SideChest (varied) | that aura live | bust |
| Skins | each skin | Alter_<Skin> | FrontDoubleBiceps | none | bust |
| Passes | Pumped / 2X EXP / VIP / Auto Rep ... | Alter_Pumped | per pass | pass VFX where one exists | bust |

Status: rig + compose written 8 Dec (before the Studio slot). Renders, ids and before/after sheets: see `ids.md` once made.
