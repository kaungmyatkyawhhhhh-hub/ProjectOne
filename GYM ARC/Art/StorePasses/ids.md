# Store pass hero art: asset ids (7 Dec 2026)

8 new Store pass icons. Brief: payer-conversion worker (`pass-art-brief.md`). Quality bar: the advent gift tiers (crystal + frost gift), attached as STYLE in every prompt.
Made in **ChatGPT** (Gemini was at its daily limit), one chat, 4 sheets of 2 icons on magenta. Prompts + style block: [[prompts]]. Raw sheets: `raw/`. Cutter: `cut.py` (border-flood magenta key, pocket pass, un-mix, navy-halo un-mix, defringe, 512 square). Preview: `preview.py`, `preview_sheet.png` (current live icons vs new, on dark and light).

Uploaded to **Myanmar Builders Club (group 33151111)** as Image assets `GA_pass_<key>`. All 8 **Approved** within ~1 min; each delivers as 512x512 from assetdelivery (checked 7 Dec).

| pass (Config key) | key | id | size | notes |
|---|---|---|---|---|
| DoubleGains (2X EXP) | double_exp | rbxassetid://96889720941241 | 512x512 | cyan crystal bolt + gold 3D "2X" |
| DoubleCoins (2X COINS) | double_coins | rbxassetid://123949462663401 | 512x512 | gold dumbbell coins + lime "2X" |
| VIP | vip | rbxassetid://96713613571457 | 512x512 | gold crown, pearls, ruby + sapphires, red velvet; no baked "VIP" word |
| AuraPack | aura_pack | rbxassetid://84440821543259 | 512x512 | 3 flame-aura glass orbs (orange, cyan, gold) on a gold stand |
| AutoLift (AUTO REP) | auto_rep | rbxassetid://120901253955921 | 512x512 | red-plate weight inside a gold repeat-arrow loop; no baked "AUTO" word |
| HolidayPass | holiday_pass | rbxassetid://73308175048498 | 512x512 | crossed candy canes + green gift + white/red "2X"; no orbs |
| ExtraTrainer (+1 slot) | extra_trainer | rbxassetid://81584263816783 | 512x512 | one gold-framed coach card + green "+1" |
| ExtraTrainer2 (4TH TRAINER) | fourth_trainer | rbxassetid://131912221498374 | 512x512 | 4 fanned coach cards + gold "4" badge |

Wiring notes for the Store worker:
- No baked words except 2X / +1 / 4, so **remove the top-404 / top-350 px crop** the Store applies to pass_auto_rep / pass_vip (it would cut the new art).
- Art is square with ~4% transparent padding; use ScaleType Fit.
- Old ids (unused once swapped): auto_rep 130822231832547, 2x_exp 137970570833539, 2x_coins 139439539739456, vip 117186665302232, aura_pack 86171692297932, extra_trainer 109848179089518.

## Candy Cane packs (7 Dec, optional extra from the brief)
Same ChatGPT chat, sheet 5 (`raw/passart_sheet5_raw.png`, 3 in a row). Replace the DNA token art these packs reused. All 3 **Approved** in group 33151111, each delivers 512x512. Preview: `preview_canepacks.png`.

| product (Config key) | key | id | size | notes |
|---|---|---|---|---|
| CanePack150 | cane_pack_150 | rbxassetid://81283340432338 | 512x512 | 3 candy canes tied with a green bow |
| CanePack500 | cane_pack_500 | rbxassetid://114326834100739 | 512x512 | red sack overflowing with canes |
| CanePack1600 | cane_pack_1600 | rbxassetid://130192232153408 | 512x512 | big heap of canes + red gift box on top |

Cutter fix for this sheet: the navy-halo un-mix now also runs next to enclosed pockets (inside a cane hook), not only next to the border background. The 8 pass PNGs in `out/` are the exact uploaded versions.

## PUMPED + bundle (7 Dec, store-design, for payer-conversion's new passes)
| pass (Config key) | key | id | size | notes |
|---|---|---|---|---|
| Pumped (+15% EXP forever, 39) | pass_pumped | rbxassetid://128686479174016 | 512x512 | gold flexed-bicep trophy, red sweatband + base, red flame licks. ChatGPT sheet 6 (`raw/passart_sheet6_pumped_raw.png`, option A; B = `out/pumped_b.png`, arm + dumbbell + up-arrow, unused) |
| AutoGainsPack (AUTO + 2X EXP bundle, 349) | pass_bundle_auto_2x | rbxassetid://93214825276344 | 768x512 | the two approved icons joined by a chunky gold "+" (`bundle_art.py`), Gym League's A + B card |
| VipCoinsPack (VIP + 2X COINS bundle 2) | pass_bundle_vip_2x_coins | rbxassetid://97086429228029 | 768x512 | the v2 VIP + 2X COINS art joined by the gold "+" (`python bundle_art.py vip double_coins bundle_vip_2x_coins_v2 v2/art`; the v1-icon version 130469183172275 is unused), 7 Dec store-design v4 |

## NORTH STAR (7 Dec, for creator-hub-ids worker: 799 R$ limited Christmas aura dev product)
| product | key | id | size | notes |
|---|---|---|---|---|
| NorthStar (dev product icon) | north_star | rbxassetid://86847383026581 | 512x512 | `GA_product_north_star`. 8-point star: warm gold gem core, icy-blue crystal points with frost, 2 snowflakes, red ribbon bow at the bottom. Reads inside a circle crop (`preview_northstar.png`). ChatGPT sheet 7 (`raw/passart_sheet7_northstar_raw.png`), same chat + gift style refs. Approved, delivers 512x512. |

## v2 REDO: Gym League style (7 Dec, owner: "ours looks cartoony")
Recipe: our buff avatar (or one hero object for currency products) in a high-end 3D render, tier-colour rim light + energy back glow, one shared lit-metal frame, chrome wordmark drawn in code (`v2/badge.py`, `v2/icons.py`). Same ChatGPT chat for all 22. Owner fixes applied: frame redone (thin lit metal bevel), all text rebuilt (chrome fill, thin outline, extrusion), smooth high-detail hands. Preview: `v2/preview_v2.png`.

Two images per key, all 512x512, group 33151111:
- **badge** = `v2/out/<k>.png`: framed, with the wordmark. Use it as the Roblox game pass / dev product icon (Creator Hub).
- **art** = `v2/art/<k>.png`: transparent, no frame, soft-edged, wordmark kept. Use it in the in-game Store steel card (drawn in code), ScaleType Fit.

| key | badge id (Roblox icon) | art id (in-game card) |
|---|---|---|
| auto_rep | rbxassetid://124763594161383 | rbxassetid://136706206556784 |
| double_exp | rbxassetid://86626342299897 | rbxassetid://83274598928869 |
| double_coins | rbxassetid://109483442380285 | rbxassetid://126275603398375 |
| vip | rbxassetid://101643860748341 | rbxassetid://125650057312251 |
| aura_pack | rbxassetid://110473345392838 | rbxassetid://104612747206941 |
| holiday_pass | rbxassetid://89705065563270 | rbxassetid://85333737813607 |
| extra_trainer | rbxassetid://82063875302023 | rbxassetid://114513066627714 |
| fourth_trainer | rbxassetid://101491325413218 | rbxassetid://118694443338955 |
| pumped | rbxassetid://100195683845411 | rbxassetid://102915509520376 |
| bundle_auto_2x | rbxassetid://89455122642170 | rbxassetid://115559130513358 |
| north_star | rbxassetid://128751406863044 | rbxassetid://121983784177843 |
| starter_pack | rbxassetid://100026225947143 | rbxassetid://103278970871606 |
| premium_pack | rbxassetid://104521736361807 | rbxassetid://115366932222566 |
| coins_s | rbxassetid://138237531401046 | rbxassetid://71094538550963 |
| coins_m | rbxassetid://82010621047620 | rbxassetid://137338376067702 |
| coins_l | rbxassetid://81326171231585 | rbxassetid://132943222055099 |
| shakes | rbxassetid://115962484156431 | rbxassetid://122289741443761 |
| dna_token | rbxassetid://80190254335479 | rbxassetid://129143362434609 |
| dna_token_x3 | rbxassetid://131677507419055 | rbxassetid://103881363599623 |
| cane_pack_150 | rbxassetid://137939765634620 | rbxassetid://111330740382682 |
| cane_pack_500 | rbxassetid://112329297413683 | rbxassetid://96846167757570 |
| cane_pack_1600 | rbxassetid://107640115609319 | rbxassetid://139437518046331 |

All 44 Approved in group 33151111 and each delivers 512x512 (checked). The v1 ids above are now old once these are wired.

**Live (7 Dec):** create-products set the v2 badges as the Roblox icons on all 22 items (11 passes incl. VIP 30% OFF with the vip art, 11 dev products); prices unchanged. In-game art ids sent to offer-design for the Store cards.
**In-game (7 Dec):** offer-design wired the v2 art ids into Config.UI (20 keys + new product_dna_token_x3), saved v2942 (not published). Bundle 2 VIP + 2X COINS card = 97086429228029 (v2 vip + double_coins art). North Star keeps its aura card in the Store. Screenshot: `GYM ARC/Research/offer_design_2026-12-07/ours/v4_pc_passes.jpg`.

## v2 batch 2 (7 Dec, for creator-hub-ids: new Creator Hub items)
Framed Roblox icons only (512x512), in `v2/out/<key>.png`. creator-hub-ids uploads them onto the items. Preview: `v2/preview_batch2.png`.
- Built by `icons.py`: bundle_vip_2x_coins, coins_huge, deal_gym_rat_day, deal_titan_day, deal_power_day, deal_stamina_day.
- Built by `gift.py`: the gift badges (the pass render, a "<PASS> / GIFT" wordmark and a red-and-gold gift box breaking the top-right corner; box from `raw/gift_box.png`, cut with rembg).

| item | key | art | id |
|---|---|---|---|
| VIP + 2X Coins pass (329) | bundle_vip_2x_coins | crowned champion in a cape, gold and green coin rain, "VIP / +2X COINS" | 2109704809 |
| Huge Coins (80,000, 699) | coins_huge | an open bank vault pouring gem coins and gold bars | 3741030429 |
| Gym Rat Day deal | deal_gym_rat_day | 2 GAINS + 2 STAMINA tubs + TITAN SERUM, gold | 3741030522 |
| Titan Day deal | deal_titan_day | 3 TITAN SERUMs + a GAINS tub, orange | 3741030546 |
| Power Day deal | deal_power_day | 2 GAINS tubs + 2 shakers, red | 3741030630 |
| Stamina Day deal | deal_stamina_day | 2 STAMINA tubs + 2 shakers, green | 3741030667 |
| Gift Pumped | gift_pumped | PUMPED / GIFT + gift box | 3741030752 |
| Gift 2X Coins | gift_double_coins | 2X COINS / GIFT + gift box | 3741030779 |
| Gift 2X EXP | gift_double_exp | 2X EXP / GIFT + gift box | 3741030851 |
| Gift Auto Rep | gift_auto_rep | AUTO REP / GIFT + gift box | 3741030873 |
| Gift VIP | gift_vip | VIP / GIFT + gift box | 3741030897 |
| Create Crew (99, managed pricing OFF) | create_crew | our character planting a blue crew banner with a gold bicep emblem, "CREATE / CREW" | 3741042787 |

## Gift twins for the other passes (7 Dec, creator-hub-ids; founder job "GIFT for every pass + product")
Badges built by `v2/gift.py` (NAMES extended), preview `v2/preview_gifts_batch3.png`. Dev products in universe 10769199336, **managed pricing OFF** (the gift costs exactly the pass price everywhere), icon uploaded with the product.

| item | gift product id | price | badge |
|---|---|---|---|
| Gift: Aura Pack | 3741175863 | 199 | v2/out/gift_aura_pack.png |
| Gift: Holiday Pass | 3741176287 | 399 | v2/out/gift_holiday_pass.png |
| Gift: Extra Trainer | 3741176505 | 99 | v2/out/gift_extra_trainer.png |
| Gift: 4th Trainer | 3741176711 | 149 | v2/out/gift_fourth_trainer.png |
| Gift: Auto + 2X EXP | 3741177032 | 349 | v2/out/gift_bundle_auto_2x.png |
| Gift: VIP + 2X Coins | 3741177258 | 329 | v2/out/gift_bundle_vip_2x_coins.png |

Products need no twin: a product gift is the same product bought with a gift pick (PassSocialService.ProductGift).
