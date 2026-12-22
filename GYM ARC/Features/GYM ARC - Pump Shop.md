---
tags: [gymarc, feature]
status: built
---
Back to [[00 GYM ARC Home|GYM ARC Home]]

# GYM ARC - Pump Shop

## Now: what the shops sell
One shop window (`PumpShopClient`), title and tabs follow the shop; config `Config/PumpShop.Shops`; the server only sells a shop's own items to a player standing at it ([[2026-10-21 GYM ARC Prompt - 31 Shops rework and undiscovered|prompt 31]], 22 Oct, three shops).
- **PUMP SHOP** (town) tabs: **SUPPLEMENTS · STYLE · DNA LAB** (no GEAR since 23 Oct: all gear is at Coach Dex; prompts 57 / 59 / 60 / 61, [[2026-10-23 GYM ARC Gear, shop items, monetization and economy]]).
  - (5 Nov) The shelf sells **GAINS + STAMINA** (Robux x1 25 / x5 99; products created 5 Nov: Gains x1 3728450584, Gains x5 3728450635, Stamina x1 3728450686, Stamina x5 3728450731). The 4 older specials are off the shelf. Owners kept them until 15 Dec (v4110), when Whey and Mass Gainer became Gains Supplement and BCAA became Recovery Supplement. Their 22 Oct values (Whey was +100% and Mass Gainer +150% by 5 Nov): Mass Gainer (+50% progress, 10 min), Elite Pre-Workout (+50% rep speed, 10 min), Whey Isolate (+50% EXP, 15 min), BCAA Recovery (stamina refills 2x, 15 min); they were Robux only (x1 25, x5 99). The same window opens from the HUD "+" boost slot and the "See boost" cards. [[2026-11-05 GYM ARC Supplements Gains + Stamina, alter tints removed]]
  - DNA LAB: the coin token (25,000 base, +10% per token bought this week, resets Monday 00:00 UTC; applies everywhere tokens cost coins) and Robux x1 / x3; "Reroll genetics" opens the Genetics screen.
  - STYLE: name tag and title colours, aura colours (Config/Style, StyleService). Alter tints removed for good (5 Nov).
- **Coach Dex** (Starter Gym front desk, the main shop): SUPPLEMENTS (Protein Shake, Creatine, Protein Powder, Supplements, Pre-Workout, + Shake Bundle, DNA Token and x3 for Robux), GEAR (Belt and Wraps rows, Basic / Pro), ALTERS (prompt 31; Body Alters were switched off in the 14 Dec replan, built in Studio, [[2026-12-14 Progression replan]]). Talking to him: tutorial's first quest, else pays out a finished quest, then opens. Quests are claimed in **Quests > Goals (CLAIM)**; new ones come by themselves after the tutorial.
- **Coconut Stand** (beach gym, tag `CoconutStand`): Coconut Water only, x1 / x5.
- Off sale / removed: apparel (players keep theirs); all smoothie stands (Starter Gym cart is a plant, Pro Gym bar a lounge, town smoothie building a park `Town.PocketPark`).
- Links: the Shop window has "Coach Dex" and "Go to Pump Shop" (teleports, 10 s cooldown, server-checked; `UIBus.GoPumpShop`); no PUMP SHOP side menu button since 21 Oct ([[2026-10-21 GYM ARC UI cleanup]]).

## The building and room
- 2-storey red brick corner store (38 x 44) on the north-east of the old parking lot (`Workspace.Town.PumpShop`, `tools/builders/PumpShop.luau`; [[2026-10-21 GYM ARC Pump Shop building rebuilt]]): black storefront, display windows with gear mannequins and the DNA helix, striped awning, lit sign, blade sign, windows all round, AC units and water tank; the rest of the lot is paving and a small park. Old lot and first shop (`PumpShop_old`) are in `ServerStorage.PumpShopBackup`.
- **Room (23 Oct, prompt 51, [[2026-10-23 GYM ARC Prompt - 51 Pump Shop redesign|51 Pump Shop redesign]]):** builder `tools/builders/PumpShopRedesign.luau`; backup `ServerStorage.PumpShopBackup_23Oct`.
  - ONE black counter in the middle of the back wall (`Town.PumpShop.Interior.Counter`; its `Top` is the tagged PumpShopCounter with the SHOP prompt, E), straight 13-stud aisle from the door with gold inlay lines; register, bell, THANKS! jar, tub with scoop, shaker.
  - Behind: PUMP SHOP in gold, trophy shelf with the 4 specials, two SPECIALS menu boards (read from the boost config). Side walls: 3 tall shelf units each (PROTEIN, PRE-WORKOUT, RECOVERY / MASS, SHAKES, VITAMINS).
  - Front left GEAR (2 mannequins, Champion belt on a gold pedestal, pegboard); front right DNA LAB (glass case with a turning, pulsing teal helix, lab bench). Middle: BEST SELLER Mass Gainer pyramid and a turning Elite Pre-Workout tub (NEW!).
  - Dark slate floor, gold LED strip, warm cans, cream walls over black wainscot. Motion on each client (`TownClient`, tags ShopSpin / ShopPulse, within 80 studs). Town music carries on at 55% (`Config/Sounds` AreaMusic.PumpShop / AreaVolume).
  - Shopkeeper **Mo**: 1.4x tall, broad, black shirt with gold band and badge, black cap with gold peak; leans, breathes, looks at you, points when you open the shop (`CoachDexClient`; built at `Interior.ClerkSpot` by PumpShopService).
  - Outside: chalkboard NEW: ELITE PRE-WORKOUT; two south trees moved 1.2 studs out. Parts 738 -> 1,351 (~830 inside), lights 20 -> 24. Teleport, GO TO / guide target and unlock rules unchanged.
  - The GET PUMPED north-wall mural was removed by the owner on purpose (23 Oct); a copy is in the backup.

## Tubs match the item pictures (27 Oct)
Owner: "most of the pump shop tubs don't have images like the item picture".
- All 161 tubs are Blender meshes ([[2026-10-27 GYM ARC Strongman Yard and Blender models]]) and every one now matches its item picture:
  - Mass Gainer: dark tub, yellow band + lid, black arrow. Elite Pre-Workout: dark tub, purple band, yellow lid, gold bolt.
  - Whey Isolate: white tub + lid, cyan band, white drop. BCAA Recovery: white tub, green band + lid, white plus.
- The display tubs (counter case, BEST SELLER, NEW IN, back wall: 65) were plain coloured cylinders; each was given a product from its colour (yellow = Mass Gainer, purple = Elite Pre, cyan = Whey, green = BCAA, white = by its band / lid), a `Product` attribute, a band and the symbol front + back, turned to face into the shop. Their old loose bands are in `ServerStorage.PumpShopBackup_27Oct`.
- The big spinning ELITE tub keeps its ELITE labels (dark body, purple band) and has the bolt on its two free sides.
- New: the Whey drop symbol (uploaded 27 Oct, rbxassetid://112939125218985); the 21 Whey shelf tubs had no symbol before.
- The counter case front (`Interior.Counter.Glass`) is SmoothPlastic now (was Glass, attribute WasMaterial): Roblox's Glass material hides the see-through symbol plates behind it.

## Unlocks, gear and prices
- Opens after 8 minutes of play or the first Growth Spurt (Supplements only); Gear at Growth Spurt 2 (21 Oct rule, apparel too then). Coach Dex says a line each time. "You can afford: Pro Lifting Belt!" gold note at most every 5 min; owned gear and apparel under Inventory > Gear.
- Gear is worn, perk while worn (Basic -> Pro -> Elite): 750 / 4,000 / 25,000 coins; +5% / +10% / +15% EXP. Belt: squats and deadlifts; Wrist Wraps: pressing; Lifting Straps: pulling; Knee Sleeves: legs. Champion gear (22 Oct): +20%, gold, 150,000. Looks: Basic black, Pro red, Elite silver (was gold; gold is Champion) ([[GYM ARC - Wardrobe and Gear and Fits Store]]).
- Coin rates per minute of play (`lune run tests/pacing coins`): Spurt 0: 57, 1: 110, 2: 152, 3: 200, 4: 220, 5: 222, 7'0": 328. Supplement price = minutes x stage rate: Protein Shake 3 min, Coconut Water 3, Creatine 5, Protein Powder 5, Supplements 4, Pre-Workout (+25% rep speed, 5 min) 4 (at Spurt 2: shake 455, Creatine 760). The specials' coin prices (Mass Gainer 14, Elite Pre 12, Whey 16, BCAA 12 min) ended when they went Robux only.

## Open
- Phone check (844x390) of walking into the new room: not done on a real phone. PC test (23 Oct): bought 1 Mass Gainer (11,738 -> 7,138 coins), no errors.

## History
- 21 Oct (prompt 19, [[2026-10-20 GYM ARC Prompt - 19 Coins useful again (shops)]]; prompt 23 building): one coin-only store with 4 sections and clerks (Mo, Rita, Jay, Dr. Vale) and a side-menu tile; apparel sold (shorts 500-750, tank tops 1,000-1,500, headbands 400-600, shakers 600-900, gym bags 1,200-1,500).
- 22 Oct three shops; 23 Oct new room and Robux items; 27 Oct tubs; 5 Nov Gains + Stamina.

## Screenshots
![[GYM ARC/Screenshots/pump_shop/outside.jpg]]
![[GYM ARC/Screenshots/pump_shop/inside.jpg]]
![[GYM ARC/Screenshots/pump_shop/panel_phone.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_before_front.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_after_front.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_before_side.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_after_side.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_before_above.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_after_above.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_before_inside.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_after_inside_door.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_after_counter.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_after_gear.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_after_dna_lab.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_shopkeeper.jpg]]
![[GYM ARC/Screenshots/pump_shop/p51_bought.jpg]]
