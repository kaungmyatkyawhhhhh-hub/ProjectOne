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

## Round 3 (slot 16, 9 Dec): STOPPED, account moderated mid-upload, nothing saved
At ~03:10 UTC an upload returned 403 "User is moderated" and Studio dropped the GYM ARC place (MCP: no place open). The edits below were made in Studio but NOT saved (v3342 is the last save, by the founder):
- StoreClient: AURA_CARD / ANIME / ANIME9G -> the v10 tight crops (Inferno 115523417007247, BloodMoon 129593926840948, Void 89903993132727, Neon 72562123305539, Galaxy 131671386536705, Royal 137698215042060, NorthStar 93607477259432). Revert = the round-2 ids above.
- StoreClient: unsold skin foot "SOON" -> "EXCLUSIVE", panel button "Soon" -> "Exclusive".
- SkinsPanel: ruleOf "Coming soon" -> "EXCLUSIVE"; whereOf -> "Exclusive to the Christmas event: get it with Candy Canes." (unlock Xmas) / "Exclusive to the <event> event." / "Exclusive: not sold in the store."
Uploaded, not wired yet (Config.UI.ShopIcons, old ids there = revert): pass_bundle_auto_2x 102640125832023 (old 115559130513358), pass_auto_rep 118322981429415 (old 136706206556784), pass_pumped 97439673282842 (old 102915509520376), pass_2x_exp 70933601519994 (old 83274598928869), pass_2x_coins 80981569092933 (old 126275603398375), pass_aura_pack 91967748494138 (old 104612747206941).
Not uploaded (moderation): pass11_HolidayPass, pass11_VIP, boost11_StarterPack, boost11_PremiumPack, card11_skin_* (all in out7/, made by cards_v11.py from raw7/P_*, B_*, S10_*).

## Round 3b (slot 16b, 9 Dec, alt account): wired + saved v3346, NOT yet seen in game
Note: the round-3 code edits (tight aura ids, EXCLUSIVE) were in v3342 after all, nothing had been lost.
Uploaded on the alt (no 403): boost11_PremiumPack 107902506720399, boost11_StarterPack 80711846745949, skin cards: Inferno 82900521369571, Frostbite 105146418553543, BlackMarble 119758193320827, Patina 114046142107958, RoseGold 125446867907753, Zombie 74796674771690.
Config.UI.ShopIcons (new <- old = revert): pass_bundle_auto_2x 102640125832023 <- 115559130513358; pass_auto_rep 118322981429415 <- 136706206556784; pass_pumped 97439673282842 <- 102915509520376; pass_2x_exp 70933601519994 <- 83274598928869; pass_2x_coins 80981569092933 <- 126275603398375; pass_aura_pack 91967748494138 <- 104612747206941; product_starter_pack 80711846745949 <- 103278970871606; product_premium_pack 107902506720399 <- 115366932222566.
StoreClient SKIN_CARD (new <- old): Inferno 82900521369571 <- 88713320421005; Frostbite 105146418553543 <- 94184797320773; BlackMarble 119758193320827 <- 94438614621194; Patina 114046142107958 <- 80689958082760; RoseGold 125446867907753 <- 119886043020810; Zombie 74796674771690 <- 121907904962144.
StoreClient dressPass12: RENDER12 = {AutoGainsPack, AutoLift, Pumped, DoubleGains, DoubleCoins, AuraPack} shows Name12 (outlined kit text) because the renders have no baked title. Holiday Pass and VIP keep their painted art (the two images refused on 9 Dec: looked at, nothing unsafe in them, skipped this round).
Not verified: in Play every image (old live ones too) failed to load with HTTP 502, so no after shots yet. Check the Store before publishing.

## Round 3c (slot 16c, 9 Dec, alt account): lit re-renders, wired + saved v3351, seen in Play (PC + phone)
cards_v12.py (rim light + radial glow in pass colour, real props/VFX, own pose, ~85% height, edges fade to alpha so the art melts into the card face). Raw shots in raw7/P2_*, cards in out7/.

| ShopIcons key | new | old (revert) |
|---|---|---|
| pass_auto_rep | 101333850733142 | 118322981429415 |
| pass_2x_exp | 109570324106639 | 70933601519994 |
| pass_pumped | 91117017749770 | 97439673282842 |
| pass_2x_coins | 126749215852750 | 80981569092933 |
| pass_bundle_auto_2x | 99257718595144 | 102640125832023 |
| product_starter_pack | 138123627123979 | 80711846745949 |

First upload of the same cards (opaque square, unused): 124852022301475, 72637161844197, 101238035569982, 110891221339892, 105113132960673, 73197491399227.
Play check tip: workspace TestExisting = true skips the tutorial's Store lock (the client UIBus override from execute_luau does NOT reach game scripts: separate sandbox). TestPhoneSize must be a Vector2 (844, 390).

**REVERTED 9 Dec (v3352):** owner: "these type of style look ugly" (the 3c lit/floating-bar style). All 6 keys are back to the round 3b ids (the 'old' column above). Don't use the 3c style again.
