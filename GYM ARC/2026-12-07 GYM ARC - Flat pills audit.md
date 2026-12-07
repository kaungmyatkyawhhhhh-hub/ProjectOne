---
tags: [gymarc, ui, audit]
---
# Flat pills audit (7 Dec 2026)

**Owner (7 Dec), on the "SATURDAY DROP · SAT 12 DEC" pill:**
- "these look very bad"
- "same with the other ones that look like that"

**The look:** a flat dark brown fill, a thin gold hairline outline, small thin gold text, no icon, no depth.

**Root cause:** SATURDAY DROP is not hand-built. It is `Kit.Tag`, and `Kit.Tag` paints:
- the fill as `Kit.Tint(color, 0.7)`, so gold turns dark brown;
- the word in the colour itself, in a thin Title font, at 0.66 x the tag height.

`Kit.Badge` (7 Dec) added a lip and an edge, but on a dark tint they barely show. So **the kit piece itself is the bad look**: fixing `Kit.Tag` once fixes every caller.

Scope is everything outside the Christmas scripts. AdventClient and the Christmas UI belong to the great-christmas-event session. The Kit fix still reaches its SATURDAY DROP tag, because that tag is a `Kit.Tag`.

## Found (code scan, read-only, Edit)

### A. Through the lever: `Kit.Tag` (about 25 calls)
- StoreClient 3
- ProfileClient 4
- StarterPackClient 2
- MaxOutClient 2
- PlateRack 2
- Kit 2
- 1 each: CrewClient, MirrorClient, ProgressClient, StoryClient, RoadClient, RunCardsClient, StarTrackClient, MachineHud, DumbbellPicker, Tooltip
- AdventClient 1 (SATURDAY DROP)

### B. Hand-built in the same style
Each of these is a dark fill, a 1 px gold or white hairline, and coloured small text.

| Script | Piece | What it is |
|---|---|---|
| TitlesClient | `Equipped` | EQUIPPED tag on a title tile: #151518, 1 px gold, gold 8 px text |
| AltersPanel | `Worn` | worn tag on an alter tile: same recipe |
| AltersPanel | `Price` | price tag on an alter tile: same recipe |
| AltersPanel | `Lock` chip | 13 px lock chip, #151518 |
| TrainerClient | `PityPill` | pity counter pill on the roll screen: #131316, 1 px flat edge |
| TrainerClient | `Dupe` | dupe pill on a roll result: #0C0C0E, gold 1 px at 0.3 |
| StarterPackClient | `TimerPill` | sticky-offer timer: dark, 1 px gold |
| StarterPackClient | `OneTime` | ONE-TIME tag: white fill, 1.2 px gold |
| HallChoiceClient | `Chip` | `Kit.Tint(GOLD, 0.78)` fill, gold 1 px at 0.55 |
| TrainersPanel | `From` / `To` chips | INK fill, white 1 px at 0.55 |
| TrainerTile | `LvChip` | black fill, white 1 px edge |
| Theme | `Theme.RankTag` | S/A/B grade tag: panel fill + coloured 1.2 px border + coloured letter |

### C. HUD
- The **top-left TopbarPlus pills** (coins, `352M EXP · 6'3.2"`): a dark glass fill, thin outline and gold text, and the EXP pill has no icon. These come from TopbarPlus in TopBarClient, not the kit.
- These are **not pills, left alone:** tooltips and popovers (TrainerClient Tooltip and AutoDelete: these are windows), Store card inner rings, Leaderboard rows, the GrowthBar track, the TrainerTile pips, the LoadingScreen skip ring.

## Plan
1. Remake **`Kit.Tag`** as a finished colour plate:
   - a full-colour fill with a lit top and a darker lip (the `Kit.RarityTag` recipe);
   - a near-black edge;
   - a bold white word with a dark stroke in the colour's own shade;
   - an optional icon (`opts.icon`).
2. Route the hand-built B pieces through `Kit.Tag` / `Kit.Badge`.
3. Give the top-left HUD pills depth and an icon in front of EXP.
4. Check at phone 844x390 and 896x414 and at 1920x1080, then make a before | after contact sheet.

## Status
- [x] Before screenshots (Play)
- [x] Kit.Tag remade (saved v2992): colour plate (lit top, rim, dark lip), stat icon from Icon3D by keyword, big number + small word, reward = yellow face with dark ink, `MaxWidth` self-fit, `Kit.SetTagColor`
- [x] Store auras: perk chips, LIMITED, stock bar text 15; North Star perks go 2 per row when 3 would fall under 76 px each (phone was 9 px)
- [x] Trainer expand: `art = ""` left a blank frame; now falls back to the trainer icon (15 trainers: SolarCoach, PLGus, PLCarla, PLViktor, PLBull, PLGoliath, GEGino, GESunny, GEFrankie, GEMax, GEApollo, HFMarcus, HFReyes, HFTitan, HFHeracles)
- [x] After screenshots: phone 844x390 + 874x402, PC 1920x1080; before|after sheet in the founder notes folder (`flat-pills/store-auras-before-after.jpg`)
- [x] Full-body Starter-style renders for the 15 trainers (saved v3004): staged in FrontDoubleBiceps with the MuscleRig dress, black + white backdrop captures, difference matte; PNGs in `Art/TrainerRenders/`, ids in Config.Trainers Portraits `art`. Check: `Screenshots/2026-12-07 flat-pills/round2-trainer-art-starter-vs-new.jpg`
- [x] B pieces routed (saved v3004): Titles EQUIPPED, Alters WORN + price + lock chip, trainer pity pill + dupe pill, StarterPack timer + ONE-TIME, HallChoice chip, Trainers panel From/To chips, TrainerTile LV chip now Kit.Tag / Kit.Badge plates. `Theme.RankTag` has no callers (dead code), left alone
- [x] HUD pills: the TopbarPlus EXP pill has the biceps Icon3D (`level:setImage`)
- [x] Aura/skin card perk chips (saved v3004): number 17, word 16 (Kit.Tag `minWord`), one short word per perk (ALL, AUTO, STAMINA, BOOSTS, OFFLINE, EXP, COINS, SPURT, PRIZES), every word has an icon. On a narrow card the icon goes first; if it still doesn't fit, the word goes and icon + number stay (`dropWord`). At phone scale 0.925 that is 15.7 / 14.8 px. Check: `round2-perk-chips-phone-scale.jpg`. Not checked: inside the real Store on the phone emulator (the Store wouldn't open from code in this Play session)
