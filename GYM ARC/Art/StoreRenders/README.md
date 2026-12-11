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

## Audit of the live Store pictures (8 Dec, PC shots in `Screenshots/2026-12-09 store real renders/before_*`)
| tab | reads as AI? | why |
|---|---|---|
| Passes | yes | every card is the same painted black-haired guy: over-veined airbrushed muscles, glowing eyes, painted lightning/flames, a Roblox smiley pasted on a painted body |
| Auras | yes | same painted guy per aura, painterly backgrounds (blood moon, nebula), sparkles |
| Skins | no, but useless | a texture swatch + a generic orb icon (flame, snowflake, diamond): never shows the body wearing the skin |
| Boosts | yes (Starter / Premium / DNA) | painted guy holding a sack; glossy AI DNA hexes; the stamina-day icons are plainer |
| Coins | yes | glossy coin piles with green gems + gold bars, AI "everything shiny" look |
Also seen: Skins tab left panel: the Buy button overlaps TRY ON + Gift (price cut to "1").

## Progress
- 8 Dec, slot 7 hold: rig tested live (`rig_test_*.jpg`). Straight-on Front Double Biceps reads plain; **Most Muscular from a
  3/4 angle with the aura's flames behind reads premium**, now the rig's default "bust" framing. Fixes found: remove the
  `Cosmetics` folder (worn gear), pin the camera every frame (the game's camera script takes it back), hold the Christmas
  blizzard (`Camera.BlizzardSnow`) off every frame (never blanket-disable emitters: the aura lives in `workspace.AuraLocal`).
- Next hold: plates (b/w) + per-aura shots, skins (Alter_<Skin>, no aura), then compose, sheets at 844x390, upload, swap.
