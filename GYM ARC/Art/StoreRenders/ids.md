# Store real renders: asset ids (9 Dec 2026, slot 13)

Real in-game renders (rig v7: `store_render_rig_v7.lua`, the MostMuscular pose, 3/4 camera, real aura particles and real skin SurfaceAppearances). Composed by `compose_v7.py` + `cards_v7.py` at 1024 px. Uploaded to the group (Myanmar Builders Club). No AI repaint, no ViewportFrames.

## Live in StoreClient (Studio v3336, not published)
| Item | 1024 card id (live) | 512 test id (unused) | Old id (anime art, revert) |
|---|---|---|---|
| Aura Inferno | 70598703221250 | 110654491150978 | 90266436754882 |
| Aura Blood Moon | 75000896211822 | 116797563603651 | 129933948808616 |
| Aura Void | 128362731004272 | 106261654364541 | 109559415024165 |
| Aura Neon | 100643564012121 | 79161206934740 | 102361344700847 |
| Aura Galaxy | 100393900487425 | 82124806305556 | 135153637567241 |
| Aura Royal | 134150155117686 | 76856132737151 | 80594664356495 |
| Aura North Star | 102535029277801 | 127959928716716 | 111432368380431 |
| Skin Inferno | 100082971927498 | 105828479918254 | (badge) |
| Skin Frostbite | 98025979529920 | 84053354474531 | (badge) |
| Skin Black Marble | 111214790180411 | 74220846976144 | (badge) |
| Skin Patina | 76858821765432 | 95256564298919 | (badge) |
| Skin Rose Gold | 72324102833972 | 138515099477020 | (badge) |
| Skin Zombie | 76406534541055 | 95514177152872 | (badge, not on sale) |

## Where
- Aura grid cards + tapped panel: `ANIME` (v9 block) and `ANIME9G` (v9g block) in StoreClient; `AURA_CARD` (top) keeps the same ids.
- Skins: `SKIN_CARD` (top) is used by `skinArt` = the big tapped panel. The skin GRID keeps its texture + badge on purpose: a body render on those small cards sat under the name and perk words (`Screenshots/2026-12-09 store real renders/rejected_skin_grid_render.jpg`).

## Self-check (honest)
- Skins: clear win. The panel shows the real body in that skin (lava cracks, ice, marble, patina, rose gold).
- Auras: real, but weak. Around a bust the in-game aura is only a few faint swirls, so the 7 cards look almost the same apart from the background colour. They are less eye-catching than the anime art. To revert, put the old ids back in ANIME / ANIME9G. Better fix: a full-body reshoot that frames the swirl and ground ring.
- Not copied: our kit frames, our tint and glow, our own pose and rig. No flat panels like Winter Arc's.
- Passes, Boosts and Coins: not done (still painted art).
- Phone 844x390: not captured. Only PC sheets this hold.

## Round 2 (slot 15, 9 Dec, Studio v3341, not published): LIVE now
Auras: full 3/4 body (rig frame `full34`, camera 17 studs), a different pose per aura, the aura's particles x2 for the photo only (rig `o.boost`), each with its own body matte; composed by `cards_v8.py` (crop 670,58,740).
| Aura | Pose | r2 id (live: AURA_CARD = ANIME = ANIME9G) |
|---|---|---|
| Inferno | FrontDoubleBiceps | 71047911429395 |
| Blood Moon | MostMuscular | 89055547020331 |
| Void | FrontLatSpread | 112820564543174 |
| Neon | SideChest | 105186836639975 |
| Galaxy | AbsAndThigh | 70501802162483 |
| Royal | Relaxed | 102885723699061 |
| North Star | FrontDoubleBiceps | 135553133527925 |

Skins (tapped panel, SKIN_CARD), tighter crop + the fixed background (no top-left blob): Inferno 88713320421005, Frostbite 94184797320773, Black Marble 94438614621194, Patina 80689958082760, Rose Gold 119886043020810, Zombie 121907904962144.

Code (StoreClient): skin items carry `heroBleed`, so the tapped panel shows the render as big as an aura's (the `fullBleed` hero path checks `fullBleed or heroBleed`). TRY ON has its own full-width row above Buy + Gift, so the whole price always shows (phone and PC). The skin grid keeps texture + badge.

Revert: put the anime ids (third column of the first table) back in ANIME / ANIME9G / AURA_CARD.
Shots: `Screenshots/2026-12-09 store real renders/sheet_r2_auras_pc.jpg`, `sheet_r2_skins_pc.jpg`, `sheet_r2_phone.jpg`, `r2_*_phone_844x390.jpg`.
