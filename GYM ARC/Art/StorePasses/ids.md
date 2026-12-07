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

## NORTH STAR (7 Dec, for creator-hub-ids worker: 799 R$ limited Christmas aura dev product)
| product | key | id | size | notes |
|---|---|---|---|---|
| NorthStar (dev product icon) | north_star | rbxassetid://86847383026581 | 512x512 | `GA_product_north_star`. 8-point star: warm gold gem core, icy-blue crystal points with frost, 2 snowflakes, red ribbon bow at the bottom. Reads inside a circle crop (`preview_northstar.png`). ChatGPT sheet 7 (`raw/passart_sheet7_northstar_raw.png`), same chat + gift style refs. Approved, delivers 512x512. |
