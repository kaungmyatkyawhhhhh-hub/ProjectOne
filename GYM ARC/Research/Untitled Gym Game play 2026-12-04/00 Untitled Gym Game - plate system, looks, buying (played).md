---
tags: [gymarc, research, rivals, plates, ugg]
date: 2026-12-04
---
# Untitled Gym Game (UGG): the plate system, the plate looks, buying plates (played as a new player)

Owner (4 Dec, 23:1x): "no i mean the plate system in untitled gym game and the looks too and how u have to buy plates using cash & strength requirement and play the game like a normal player for 20 mins".

**Honest time:** joined 23:20, in the gym 23:21-23:37 = about 16 minutes of play (+ ~3 min loading / intro). A fresh account: $0, 0 strength. I reached 124 strength; the first shop plate needs 1K, so I could not buy one (the shop + requirements are fully read, the buy itself was not done).

## The loop a new player sees
1. Loading (34K assets, Skip), a short intro cam, Play. "Would you like a tutorial?" (6 slides: build your body on machines; cable machines first, then free weights; buy weights at the shop beside the spawn; rewards; special gyms (Magma x2), punching machines).
2. Lobby: SUPPLEMENTS SHOP shelf (items with prices on the shelf itself), **WEIGHTS SHOP counter with a Shop Keeper NPC and a green pad** (step on it = the shop opens), a "Hit to Earn $$$" punching machine ($700/hit, needs strength), turnstiles into the gym. ![[15_lobby_supplements_and_weights_shop.png]]
3. Gym zones by floor colour: green/orange = cable machines, red = racks / free weights, purple = benches. Plate trees and barbells with real plates on the floor.

## Two weight systems, by machine type
- **Cable machines: "+ / Level: 0 / -"** on the right (a stepper). Level 1 = 5 kg. Each rep costs energy (4 at level 0, more per level; level 2-3 = "Not Enough Energy!" at 60/101). ![[09_cable_machine_level_stepper.png]]
- **Free weights (racks, deadlift, bench): a PLATE COLUMN** on the right: the plates you own as pictures (no text; the number is printed on the plate), a padlock for the next one, a "Remove Weight" tab (takes off the LAST plate added). A tap adds that plate; "Lifting Weight: 25KG" in the middle; the plates appear on the bar. Too heavy for your strength = "Not Enough Energy!" (the rep cost scales with the weight). ![[06_free_weight_plate_column.png]] ![[07_starter_plates_10_15_25.png]] ![[08_loaded_25kg.png]] ![[14_50kg_not_enough_energy.png]]
- You start owning 10 kg (green), 15 kg (yellow), 25 kg (red).

## The WEIGHTS SHOP (buy plates with strength + cash)
![[01_weights_shop_open.png]]
- One window: a scrolling grid of plates, each named ONLY by weight (50kg, 100kg, 250kg, 500kg, 1t, 1.5t, 10t, 25t, 50t, 100t, 500t, 1kt, 10kt, 100kt, 500kt, 1mt, 10mt, 50mt, 100mt, 1gt, 5gt, 10gt, 25gt, 50gt, ...). Not owned = a black silhouette of the plate's shape.
- Tap a plate: right panel shows it big, "Requirements! <Strength> <cash>", one green Buy.
- Prices (read): 50kg 1K str $0 · 100kg 25K $0 · 250kg 50K $0 · 500kg 100K $0 · 1t 300K $0 · 1.5t 500K $5,000 · 50t 300M $200,000 · 1kt 10B $2,500,000 · 100mt 100T $500,000,000 · 1gt 1Qa $2,500,000,000. So: the first 5 plates are strength-only (free), then cash climbs with strength. ![[02_first_5_plates_strength_only.png]] ![[04_mid_plates_cash_and_strength.png]] ![[05_late_plates_prices.png]] ![[03_plate_list_50kg_to_50gt.png]]
- (A bug of theirs: the detail panel said "1 Ton" while showing the 100kg plate.)

## How the plates LOOK
- Starter plates: worn rubber bumpers, flat colour (green 10 / yellow 15 / red 25), "UGG" printed top and bottom, the number twice beside the hub.
- 50kg: dark green rubber with a texture, "UGG" + "50 KG". 100kg / 250kg / 500kg / 1t: **tri-grip / Olympic grip plates with handle cut-outs** (yellow, purple, red, grey), number printed. 1.5t black grip. 50t / 1kt: light-blue / blue grip plates. 100mt / 1gt: blue plates with black handle bars. So each band of weights has its OWN SHAPE and colour, and a heavier plate looks different, not just recoloured.
- Floor barbells: dark green "50 KG" bumpers with "GF" / "GOOD FITNESS" round the rim, light hub. ![[13_floor_barbells_50kg_plates.png]]

## Also seen
- Machine Mastery: every machine has its own level (18 machines, cap 250), a card top right "Cable Row · Mastery Lv.0 · Progress 5/30 XP · Efficiency +0% · Best 5KG · Reps 5". ![[10_machine_mastery_card.png]] ![[12_machine_mastery_list.png]]
- Stats = labels pinned to the body parts on your avatar (Strength, Back, Biceps ...). ![[11_stats_on_body.png]]
- Paid: Fast Training, Auto Train, Infinite Energy (top of the machine screen), Rebirth Menu, Auras, Titles ("Millionaire", "9-5 Job" over heads).
- The stamina bar is drawn as a barbell with plates on its ends.

## What this means for GYM ARC (see the plan in Decisions / the reply)
Our Plate Forge already sells plates for coins with a strength (muscle EXP) gate, and they unlock heavier weights. What UGG does better: the shop is at the spawn from minute one, it is a list of PLATES named by weight (many small steps, the first ones free), owning a plate = you can load it, each plate band has its own look, and loading is "tap a plate picture, Remove takes the last one off".

## Built from this (5 Dec, Studio, not published)
- **PLATE SHOP at Coach Dex's desk** (owner: "coach dex is a good plate shop guy?"): the front desk beside the spawn is a plate shop from minute one (tag PlateForgeCounter + ShopTitle "PLATE SHOP", prompt "Open · PLATE SHOP" on **F**, so it never fights Dex's Talk on E). The desk's front panel says PLATE SHOP (its text had been on the hidden side). "GO TO PLATE SHOP" goes to Dex without the Gem Mine. The Gem Mine's Plate Forge still sells the same plates.
- **Requirements like UGG: EXP + coins.** Buying plate k needs your total EXP (the top bar) at that plate's first weight (`PlateTiers.NeedExp`: 100 LB from the forged level, then 700M, 1.9B ...) and its coins; the server checks both (`PlayerData.BuyPlateTier`).
- **The shop window (PLATE SHOP):** a grid of plates named by weight (45 LB owned free, 100 ... 200 LB), drawn as plates in their colour, not owned yet = a dark silhouette with "?"; the picked plate big on the left; REQUIREMENTS with a tick per line; one BUY that says what's missing ("NEED 4,101 MORE COINS"). No ViewportFrames. ![[20_ours_PLATE_SHOP_window.jpg]] ![[21_ours_PLATE_SHOP_phone.jpg]] ![[22_ours_coach_dex_plate_shop_desk.jpg]]
- **Not done yet:** each plate band its own shape (UGG's grip plates with handle cut-outs); free strength-only early plates and many more plate steps (UGG has ~30); the rack as a column of plate pictures with "remove last". The F prompt itself could not be pressed by the test tool (synthetic keys don't reach Roblox's prompt UI); the window was opened through the same server message instead.

## Built next (5 Dec, owner: "Yes, build them")
- **Grip plates.** The forged plates (100 ... 200 LB) are now tri-grip plates on every bar: `ReplicatedStorage.GymAssets.PlateGrip`, a CSG union made in Studio (a disc with a recessed face, a raised band and 3 handle cut-outs), recoloured per plate (`PlateLook.GripTemplate`, shape "Grip", pooled in PlateClient). The free plates (5 ... 75) stay round bumpers, so a heavier band looks different, like UGG. ![[23_grip_plate_3d.jpg]]
- **One plate drawing for all UI:** `Shared/UI/PlateArt` (rim, groove, lit face, chrome hub, the weight; grip plates show their 3 handles). Used by the PLATE SHOP and the rack. ![[26_shop_grip_art_free_100.jpg]]
- **The rack like UGG's:** each card is the plate's picture (tap = one more pair on), a "x2" badge with the pairs on the bar, LOAD BEST, and REMOVE (takes the outer plate off). A tap moves from the real weight (483 -> REMOVE -> 463 -> +10 -> 483 exactly). ![[24_rack_plate_pictures_pc.jpg]] ![[25_rack_plate_pictures_phone.jpg]]
- **100 LB is free** (EXP only, like UGG's first plates; was 50,000 coins). The shop says "✓ FREE".
- **Not done:** more plate steps (UGG has ~30; ours are 6 forged plates on fixed weight ladders, so more steps = a ladder rebuild: after launch).
