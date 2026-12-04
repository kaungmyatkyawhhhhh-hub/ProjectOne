---
tags: [gymarc, research, rivals, plates]
date: 2026-12-04
---
# Rival gym games: how you pick a weight, and how plates look (played 4 Dec, 21:46-22:05)

Owner: "our exercise system rn have both plate rack and weight + and - so go play other gym games as reference so we can decide which one to choose ... check everything in details too. our plate rn look very ugly".

Played for real (Roblox player): Gym Star Simulator, Gym Monster, Power Lifters, Gym League. Gym League loaded twice, then kicked me ("Please rejoin", their bug), so its weight screen is the 29 Nov shot (`../Popular games study 2026-11-29/01 Gym League/training.png`). Silver's Gym from the 29 Nov shot too.

## How each game picks the weight
| Game (playing) | Picker | Details |
|---|---|---|
| **Gym Star Simulator** (6.9K, the biggest) | ONE ROW of weight buttons | 10 / 20 / 50 / 100 / 200 / 500 / 750 / 1K LB along the bottom; the weight big above; "Recommended: [muscle] 0.5 (5)" = gain per rep (your level). Locked weights are just grey. Stamina ring beside the lifter, a hand pointer says "tap". ![[01_gymstar_weight_row.png]] |
| **Gym Monster** (2.1K) | PLATE CARDS, - xN +, padlocks | 6 cards (5 / 10 / 20 / 50 / 100 / 200 LB), each a plate picture in its colour, "- x0 +" and a padlock until unlocked; the total big above, "Recommended: 7.5 (8)". Hard cap: one plate too many = toast "Too heavy for now: train to get stronger first!" and the plate locks again. Treadmill: the same row of speed buttons, and it SWITCHES TO THE NEW SPEED BY ITSELF when one unlocks. ![[04_gymmonster_plate_cards.png]] ![[05_gymmonster_too_heavy.png]] ![[03_gymmonster_speed_row_autoswitch.png]] |
| **Power Lifters** (3.7K) | PLATE BUTTONS, a tap adds a pair | A column of IWF-coloured plate buttons (2.5 white, 5 grey, 10 green, 15 yellow, 20 blue, 25 red; scrolls), the total starts at 20 KG (the bar), "Remove Weight" (red) appears once plates are on, "Save Weight", "0 Reps". No cap: an untrained player loaded 70 kg, spam-clicked and got thrown off. One rep at 20 kg = 57 of 100 stamina, $60. ![[07_powerlifters_plate_column.png]] ![[08_powerlifters_70kg_loaded.png]] |
| **Gym League** (0.5K) | PLATE GRID - n + | 6 plate cards with counts, the total, Recommended (3 muscles), green Auto Load, red Remove Weights, Auto Train (29 Nov shot). New since 29 Nov: a body creator first (you start chubby), a school-bully story intro, 6 themed gyms with preview pictures. ![[10_gymleague_body_creator.png]] ![[11_gymleague_gyms_list.png]] |
| **Silver's Gym** | - / + with type-in | "5 LB = about 3 reps", "Recommended 0 LB · 8-12 reps", and AUTO WEIGHT sold as a pass (R$199). |

**Nobody has both.** 3 of 5 load plates (Gym Monster, Power Lifters, Gym League), 1 has a weight row (Gym Star), 1 has - / + (Silver's).

## How their plates look (Power Lifters is the reference)
![[09_powerlifters_plate_closeup.png]] ![[06_powerlifters_key_art.png]]
- Few, THICK plates (2-4 a side), real bumper colours by weight (10 green, 15 yellow, 20 blue, 25 red), a raised rim, the weight stamped twice ("15 KG"), the brand round the rim, a steel hub. The plates you tap appear on the bar at once.
- Key art = a bar with huge black bumper plates, "500 KG" in white.

## Ours before (4 Dec)
![[20_ours_BEFORE_plates.jpg]] ![[21_ours_BEFORE_rack.jpg]]
- 13 THIN discs a side (0.075 studs on a 2.5 face: a roll of coins), 12-sided (faceted edges), painted faces, "15" on a 483 lb bar.
- The rack said 45 x4 + 25 + 10 while the bar showed 13 bronze / green discs: what you load isn't what you see (the bar draws the weight ladder's forged stack).
- The weight card had - / + AND a plate rack.

## Decided + built (5 Dec, Studio)
1. **ONE picker: the plate rack.** On machines with plates the card's - / + are gone; PLATES (a blue 45 icon) sits in +'s spot and a tap on the weight opens the rack too. LOAD BEST stays one tap. Dumbbells, treadmill, Strongman and the tutorial keep - / +. The heavier-weight glow goes to PLATES.
2. **Plates v6:** every plate is the smooth imported plate mesh (raised band, recessed face, bevelled rim), 2.4x thicker, at most 8 a side (an even pick along the stack, the outer plate kept), real bumper colours (45 blue, 25 yellow, 10 green, 35 orange, 55 red, 5 steel), forged tiers in their metal colour with more shine the higher the tier, a chrome hub collar on the outer plate. Full detail within 32 studs (was 60), one cylinder a side further out.
![[22_ours_AFTER_plates_v6.jpg]] ![[23_ours_AFTER_card_pc.jpg]] ![[24_ours_AFTER_card_phone.jpg]]

3. **The bar = the rack (5 Dec, owner "yes, do it now").** One split (`PlateLook.Split`) decides a bar's plates and both use it: 45 / 25 / 10 / 5, plus 100 LB plates when a side would pass 8 plates (black), and on a forged step 100s in the tier's metal (BRONZE 100 ...). The rack's cards: 100 (black or the forged metal), 45, 25, 10, 5, the next forged tier locked (tap = Plate Forge); its counts always follow the bar. Over 8 a side (only the top Powerlifting / Gem weights: 9-11) the plates get a bit thinner, never dropped. Bronze = #B8691C with little shine (more shine read pink).
![[25_rack_equals_bar_483.jpg]] ![[26_rack_equals_bar_275.jpg]] ![[27_bronze_100s_close.jpg]]

## Not done / ideas for later
- Gym Monster's auto-switch to a newly unlocked weight (we already move you up when you're on your best).
- Silver's sells AUTO WEIGHT as a pass: we have LOAD BEST free; fine.
- Gym Star / Gym Monster show "Recommended: +0.5 per rep" under the weight: a clear gain number per rep. Worth copying on the card.
- Everyone has a story intro now (Gym Monster, Gym League: school bully). Gym League has a body creator (start chubby).

## Untitled Gym Game (5 Dec, owner: "make it weight based names and not like silver bronze ... play untitled gym game")
![[12_ugg_weights_shop_named_by_weight.png]] ![[13_ugg_tutorial_slides.png]]
- Its Weights Shop names every plate by its weight: 50kg (green), 100kg (yellow), 250kg (purple), 500kg (red), 1t (grey), 1.5t (black). Each heavier plate has its own colour and its own requirement ("1 Ton: 1 Million Strength, 25,000$"). No metal / gem names.
- Also: cable machines first, then free weights; "Special Gyms" (Magma Gym x2 boost, seasonal x5); punching machines with a strength check.

**Done (Studio):** the forged tiers are named by their plate: Bronze -> **100 LB**, Silver -> **120 LB**, Gold -> **140 LB**, Platinum -> **160 LB**, Ruby -> **180 LB**, Diamond -> **200 LB** (colours kept, save ids kept). A forged step's bar loads that plate (e.g. 547 lb = 140 + 45 + 45 + 10 + 10 a side). The free big plate is a teal **75 LB** (not 100, so it never shares a name with a Forge plate). Every text uses the name: "100 LB PLATES 3/13", "Buy 120 LB PLATES", "140 LB PLATES FORGED", the Forge rack's tags and plate numbers, the help text.
![[28_rack_weight_names.jpg]]
