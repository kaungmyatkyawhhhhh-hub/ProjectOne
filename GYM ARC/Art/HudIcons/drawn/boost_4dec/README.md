# boost_4dec: one matching icon set (active boosts row + 3 side-menu icons), 4 Dec 2026

Owner: "see how the icons dont match with each other" (the active-boosts row mixed a VIP photo, a Roblox Plus crown, a ringed coin and a plain "+"). Then (same day): the flat thick-ink set_3dec icons "look AI generated"; match `../out/shop.png` + `../out/trainers.png` instead (soft matte clay/vinyl toy renders, navy halo outline added in post).

- Made in **Google Gemini** (Create image, 16:9, chat "Gym Game Icons" https://gemini.google.com/app/7085880f55817959), with `../out/shop.png` + `../out/trainers.png` attached as the STYLE reference only.
- Extracted with the overlay + `zoom save_to_disk` method (1376x767). Sheets: `sheetA_raw.png` (magenta), `sheetB_raw.png` (green: crown gem and confetti are purple), `sheetC_raw.png` (magenta).
- `cut.py`: border flood key on the sheet's measured border colour (Gemini's "#00FF00" is about (28,242,15)), pocket pass, un-mix + despill, pieces assigned to grid cells by their centre (bolts, chevrons, confetti are separate blobs), defringe, navy (16,28,45) halo outline = same `finish()` as `../cut_icons.py`, 256x256. Out: `out/*.png`, `preview.png` (shop + trainers first, then all 19 at 128/48/28 px on dark navy).
- Uploaded to **Myanmar Builders Club (group 33151111)** via `apis.roblox.com/assets/user-auth/v1/assets` from a create.roblox.com tab. Display names `GA_icon_<key>`.

## Style block (pasted into every prompt)
STYLE (copy it exactly from the two attached icons, the red shopping bag with a yellow star and the white-and-red whistle; they are the STYLE reference only, do not draw them again): soft matte 3D clay / vinyl toy renders, simple rounded chunky shapes, one object per icon, soft studio light from the top-left, gentle smooth shading with no hard cel bands, satin matte paint, gold is warm yellow paint (not chrome, not metallic), saturated but soft colours, NO outline drawn around the objects, NO sparkles, NO glow, NO light rays, NO bloom, NO reflections, NO drop shadows, NO text, NO numbers, NO letters anywhere. NOT a photo.

## Prompts
- **A** (magenta): Draw ONE wide image of 8 game icons for a Roblox gym game in an exact 4 columns x 2 rows grid, each icon centred in its own cell with wide empty space around it, no icon touching another icon or the image edge, all icons about the same size. TOP ROW: 1) a gold VIP pass ticket card, slightly tilted, with one big raised white star in its middle and a small round notch on each short side; 2) a chunky blue dumbbell with three small yellow lightning bolts zapping off it and two stacked yellow up-chevrons floating above it; 3) two stacked thick gold coins seen at an angle, each with a simple raised dumbbell emboss, with a small green up-arrow at the top-right; 4) one big thick gold coin with a raised dumbbell emboss and a round green badge holding a white up-arrow on its lower-right. BOTTOM ROW: 5) a red and white cartoon rocket launching straight up with a short orange flame and a small puff of grey smoke under it; 6) a half-round gauge dial with a white face and red-yellow-green zones, its needle at the far right, and a big green arrow bursting up out of its top; 7) a chunky rounded green plus sign, a fat 3D plus shape like a toy block; 8) a gold first-place medal (round gold disc with a raised star) hanging from a red V-shaped ribbon. + STYLE + BACKGROUND: one flat solid MAGENTA #FF00FF colour everywhere behind the icons, no gradient, no floor, no shadow on it, and no magenta or pink in the art. (First try errored in Gemini; "Try again" worked.)
- **B** (green, same chat): "Great, exact same style as the image you just made." + the same grid text + 1) a simple chunky gold crown with three rounded points and one small purple gem in its front; 2) a party popper cone (red and yellow stripes) bursting out chunky red, yellow, blue and purple confetti pieces and curly streamers, the confetti close to the cone; 3) a round gold alarm clock with two bells on top and a white face with two dark hands, and one small gold coin leaning on its side; 4) a gold star badge with two short red ribbon tails hanging under it; 5) a blue circular refresh arrow around a small grey gear; 6) a yellow lightning bolt inside a chunky blue infinity loop; 7) a red Christmas gift box with a gold ribbon and bow resting on a chunky black-and-grey barbell; 8) a gold trophy cup with two handles on a dark base, a small chunky barbell lying across the top of the cup. + STYLE + flat solid pure GREEN #00FF00, NO green at all in the art.
- **C** (magenta, same chat): 3 icons in one row: 1) a chunky teal backpack with a front pocket, a zip line and two short shoulder straps, slight angle; 2) a cream clipboard with a grey clip, a bar chart of three rising bars (blue, green, yellow) and a red rising arrow; 3) four chunky rounded clay tiles in a tight 2x2 square (red, blue, green, yellow), each with one raised cream shape: dumbbell, star, heart, lightning bolt. + STYLE + magenta background.

## Asset table (group 33151111)
| key | asset id | use |
|---|---|---|
| vip | 83530296660050 | VIP pass boost |
| double_exp | 124081981375436 | 2x EXP |
| double_coins | 126346646927656 | 2x coins |
| plus_crown | 71729481385657 | Roblox Plus / Premium |
| coin_boost | 74713437855071 | coin boost |
| server_boost | 96557082071462 | server boost |
| rush_hour | 72259729954684 | rush hour |
| live_event | 132087529446999 | live event |
| launch_day | 136230723555812 | launch day |
| server_update | 139184126496329 | server update |
| top_rank | 115510021634842 | top rank |
| max_boost | 72589074993960 | max boost |
| endless_stamina | 73618756772760 | endless stamina |
| gift_lift | 111957432404380 | gift lift |
| add | 80813069001342 | "+" add-boost tile |
| liftoff_trophy | 127915998085568 | LIFT-OFF champion |
| items | 80612468854854 | side menu: items (replaces set_3dec look) |
| stats | 137957064239413 | side menu: stats (replaces set_3dec stats) |
| menu | 96005330573327 | side menu: menu (replaces set_3dec menu) |
| nextgoal | 92791432072314 | next goal (green up arrow) |
| gift | 82479505717412 | daily reward gift |
| top | 133416400943090 | leaderboard trophy |
| daily | 137927413831794 | daily calendar (blank page) |
| settings | 115594531086182 | settings gear |

Moderation (4 Dec, about 3 min after upload): 17 Approved; double_coins and menu still "Reviewing" (not rejected). Re-check with `GET apis.roblox.com/assets/user-auth/v1/assets/<id>?readMask=moderationResult`.

Notes: wide icons (gift_lift, endless_stamina) read a little smaller than square ones at 28 px. The halo fills small holes (infinity loop, gear centre), same as shop.png's handle.

## Wired in Studio (4 Dec, main session)
- double_coins and menu were held in moderation ("Reviewing", would not load in game). Re-uploaded 250 px copies (`out/*_r2.png`) via Studio: **menu = 116375906803408**, **double_coins = 135467811520816** (both load). The old ids 96005330573327 / 126346646927656 are unused.
- Boost row: `ActiveBoostsClient` ROW_ART (passes, Roblox Plus, coin boost, server boost, rush hour, event, launch day, server update, top rank, max boost, endless stamina, gift lift) + the clay "+" (add) on the BOOST slot. Supplements keep their item art.
- Side menu: `Config/HudIcons` Inventory = items, Stats = stats, Menu = menu (r2).
- LIFT-OFF CHAMP pill: liftoff_trophy (`MaxOutWorldClient`).
- Not used yet: double_exp is used (Pass_DoubleGains); vip, plus_crown etc. all used.

## Batch 2 (4 Dec): nextgoal, gift, top, daily, settings
- Same Gemini chat, `sheetD_raw.png` (magenta, 5 in one row). Prompt: "Great, exact same style again. Now draw ONE more wide image of 5 new icons in one row, evenly spaced ... 1) a chunky green arrow pointing straight up, a fat rounded 3D arrow; 2) a red gift box with a gold ribbon and a big gold bow on top; 3) a gold trophy cup with two handles on a short gold stem and a dark base; 4) a red desk calendar with a gold ring binding along its top and one blank cream page (no numbers, no marks); 5) a chunky grey-silver gear (matte grey paint, not chrome) with a round hole in its middle." + STYLE + magenta background.
- Cut with `cut.py` (sheetD row added; preview now has shop, trainers, items framed first). All 5 Approved within about 30 s in group 33151111, so no 250 px re-uploads were needed.

## v2 (4 Dec, UNUSED since v3): thin outline + gym side-menu icons
Owner: "the outline of the new icons are so much and it dont look like gym game icons".
- `cut.py` finish() now scales the object into 256 px first, then adds a 3 px navy (16,28,45) ring with a round kernel; small holes stay open (no hole fill). Old thick-halo cuts are not kept.
- items / stats / menu redrawn in the same Gemini chat (`sheetE_raw.png`, captured at 1188x663): a dark grey duffel with a red stripe, towel and water bottle; a flexed bicep with a yellow measuring tape; a teal double gym locker (Gemini drew it closed, not "slightly open"). Prompt: "Great, exact same style again. These are for a GYM game, so make them clearly gym things..." + the three descriptions + STYLE + magenta. The backpack / clipboard / tiles are cut as `out/*_v1.png` (unused).
- shop.png / trainers.png have no raw source left. `rethin_ref.py` strips their navy halo and adds the thin ring: `out/shop_thin.png`, `out/trainers_thin.png` (uploaded, optional). drawn/out/ is untouched.
- Display names `GA_icon2_<key>`. **All ids in the tables above (batch 1, batch 2 and the 250 px r2 re-uploads) are now UNUSED.**

| key | asset id (v2) | use |
|---|---|---|
| vip | 123865458545169 |  |
| double_exp | 117668094589747 |  |
| double_coins | 86396915502277 |  |
| plus_crown | 130056361332653 |  |
| coin_boost | 100187709950531 |  |
| server_boost | 107767832553932 |  |
| rush_hour | 122100710744698 |  |
| live_event | 106809268194280 |  |
| launch_day | 82156942317542 |  |
| server_update | 98483207508429 |  |
| top_rank | 116358699172993 |  |
| max_boost | 93846017222557 |  |
| endless_stamina | 125818163353604 |  |
| gift_lift | 96510737436614 |  |
| add | 76767219023833 |  |
| liftoff_trophy | 98932610961177 |  |
| items | 92787616592456 | side menu Inventory: gym duffel bag (v2) |
| stats | 115296039379418 | side menu Stats: bicep + measuring tape (v2) |
| menu | 136996175551633 | side menu Menu: gym locker (v2) |
| nextgoal | 91203450758726 |  |
| gift | 135127971873702 |  |
| top | 121803285266333 |  |
| daily | 90451547974027 |  |
| settings | 126049583700102 |  |
| shop_thin | 93620732451041 | optional: shop.png with the thin ring (halo stripped from the old PNG) |
| trainers_thin | 112259540603845 | optional: trainers.png with the thin ring |

## v3 (4 Dec, CURRENT): Roblox in-game look with real lighting (TDS menu icons)
Owner on v2: "the icons now look too realistic and not like a roblox game's", then: "the tds icons actually look good and not like an imagined icon in 3d with no lighting". Target = TDS's left column (`../tds_style_left_column.jpg`, `../tds_icon_style_reference.jpg`): real in-game Roblox objects with a strong top-left key light, a dark shadow side, rim light, contact shadows, SmoothPlastic, blocky R6 parts with Roblox-yellow skin, a thin dark outline.
- Sheets 1-2: **Gemini** Create image 16:9, a NEW chat "Roblox Gym Icons" (https://gemini.google.com/app/ffb8a243d25099e8) with the two TDS screenshots attached as STYLE. Sheet 2 on green came back with text labels twice (one was an edit of the other), so it was redone on magenta with "NO words, NO labels, NO captions": that worked. Then Gemini's daily image limit was hit.
- Sheet 3: **ChatGPT** (chat "Create Roblox Gym Icons", https://chatgpt.com/c/6b11ed9c-30ec-83ec-9845-6111d9756e8d) with v3 sheets 1+2 and the TDS column attached: "copy the EXACT style of the first two attached icon sheets". Matched well.
- Captured with the overlay + zoom method (1456x813 Gemini, 1344x896 ChatGPT): `v3_sheet1_raw.png`, `v3_sheet2_raw.png`, `v3_sheet3_raw.png`.
- `cut.py`: keys on the measured border colour; pockets count as background only when their median distance to the key is < 40 (keeps the purple gem); the soft pocket pass only touches pixels within 70 of the key. These sheets already carry Gemini's/ChatGPT's own thin dark outline, so it is KEPT (peeling it ate the gauge needle) and a 2 px navy ring is added on top (3 px when a sheet has no outline). 256x256, same object size.
- `preview.png`: TDS party / quests / coin crops + the 4 MENU drawer icons framed first, then all 24 at 128 / 48 / 28 px on dark navy.
- Earlier tries are kept in `v3a_blocky_unlit/` (blocky but evenly lit; unused) and `v2/` (clay + thin ring; unused).

STYLE block (v3): "each icon looks like a REAL IN-GAME ROBLOX OBJECT rendered in Roblox Studio with real lighting. One strong key light from the top-left, a clearly darker shadow side on the right and bottom of every part, a soft bright rim light on the edges, small dark contact shadows where parts meet, simple flat Roblox SmoothPlastic materials, chunky blocky Roblox proportions (any body part is a blocky R6 Roblox part with classic Roblox yellow skin), saturated but not candy colours, a thin dark outline around each icon. NOT glossy, NOT shiny, NOT realistic, NOT clay, no fabric or metal texture, no tiny details. NO sparkles, NO glow, NO light rays, NO drop shadow on the background, NO text, NO numbers, NO letters anywhere." Content lists = the same objects as before (sheet 3: gym duffel bag, blocky Roblox-yellow R6 arm with a measuring tape, blue gym locker, green up arrow, gift, trophy, blank calendar, grey gear).

Display names `GA_icon3_<key>`. **All v1 / v2 / r2 ids above are UNUSED.**

| key | asset id (v3) |
|---|---|
| vip | 122834671923853 |
| double_exp | 90630069883632 |
| double_coins | 117289190224327 |
| plus_crown | 106407536343725 |
| coin_boost | 99972909059872 |
| server_boost | 109225727726259 |
| rush_hour | 77268784551569 |
| live_event | 99572979520435 |
| launch_day | 95851386708476 |
| server_update | 93430660035935 |
| top_rank | 87306513208962 |
| max_boost | 108607151099711 |
| endless_stamina | 99394907396491 |
| gift_lift | 100659734493576 |
| add | 98860784478777 |
| liftoff_trophy | 105324659975913 |
| items | 101660652556291 |
| stats | 123426939093055 |
| menu | 90856153568012 |
| nextgoal | 92370319479637 |
| gift | 140363540619706 |
| top | 72029400075132 |
| daily | 123203907117132 |
| settings | 75581110538032 |

All 24 Approved (group 33151111). daily / settings / top are the 250 px copies (`out/*_r2.png`): the 256 px uploads hit repeated `INTERNAL Unknown Error` (an upload rate limit after ~70 uploads in a day); they went through after a 1-2 minute pause.

### v3 MENU drawer icons (4 Dec, same style)
Owner: "the icons in gym menu still look bad and not like the new chatgpt icons". Made in the same ChatGPT chat as sheet 3, with v3 sheets 3 + 1 attached ("EXACT same style ... real in-game Roblox objects with real lighting ..."), a 3x2 grid on magenta: `v3_sheet4_raw.png` (captured at 1098x732). Contents: Roblox-yellow R6 arm flexing with a red sweatband; toy DNA helix (gold + white strands, red/white rungs); R6 character double-biceps on a dark podium; three white blocky heads with red shirts (like TDS PARTY); blue dumbbell on a wooden shop counter with a blank yellow price tag; wooden wardrobe with a red tank top on a hanger.

| key | asset id (v3) |
|---|---|
| muscles | 80476550622685 |
| genetics | 122353962651841 |
| poses | 121086441936934 |
| crew | 90217516670045 |
| pumpshop | 84786948156568 |
| wardrobe | 82752518070310 |

All 6 Approved (group 33151111). Note: the earlier `INTERNAL Unknown Error` uploads were in fact created on Roblox, so there are spare `GA_icon3_gift` / daily / settings / top duplicates in the group; only the ids in the tables are used.
