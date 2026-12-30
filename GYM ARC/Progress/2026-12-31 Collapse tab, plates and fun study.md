# 31 Dec 2026: collapse tab, real plates, what makes it fun

Links: [[00 GYM ARC Home]], [[2026-12-30 What players play for]], [[2026-12-30 Why players leave (live numbers)]]

## 1. Collapse tab (v5479, saved, not published)
- Owner: "make it so that u can collapse the buttons like the november version too". The "<" tab of 4 Nov is back beside the 8 buttons; ">" brings them back. Saved per player (`settings.menuCollapsed`, the old key).
- `Shared.UI.SideMenu` (main, live copy). 24 x 46, never under 32 x 48 px. Hidden: before Growth Spurt 2, on machines, while a window is open, while a guide arrow points at a button (then folded buttons come out by themselves).
- Also: the GENES tip said "Open MORE"; now "Tap GENES".
- Checked by real clicks: phone fold + saved, PC fold + saved; tab steps aside for a guide and comes back. Not checked: rejoin with it folded, folded buttons coming out for a guide, real phone.

## 2. Why the plates look fake (study + our own test picture)
Picture: `Art/2026-12-31 Plates today vs real.jpg`. Waits for the owner's choice; nothing changed in the game.
1. Colour: our blue is almost pure (#0a3887). Real rubber is duller: #12406F blue, #A8820F yellow, #1D5A33 green looked right. The study's brighter guesses (#1F5C99, #2E8F45) looked MORE like toys in our gym: rejected.
2. All logos line up; real ones sit at random turns.
3. Air between plates (0.02); real ones touch (0.004).
4. Too wide for their thickness: 2.7 studs; real proportion about 2.2 (thickness 45/35/25/10 = .263/.217/.165/.103). The bar would sit lower on floor lifts (1.35 -> 1.1): those poses need work first.
5. No bright line on the edge, no scuffs on the rim: needs a new mesh edge / texture (upload + 3D gate).
6. Motion: plates lag the bar 2-4 degrees and rattle a little at lockout and floor contact (real recording).
- Sizes: Rogue / Eleiko pages; all bumpers share 450 mm. Kilo colours: 25 red, 20 blue, 15 yellow, 10 green, 5 white.

## 3. What would raise fun and staying (v5477 has no numbers yet)
- Of 3,299 new players 79% did a rep, 67% did 10 reps, only 30% grew once (older versions). Biggest leak = before the first growth.
- Growth 2 -> 3: 28.7%. Rewards go from every ~90 s to every 4-6 min.
- D1 6.2% is normal for 4-6 min sessions (GameAnalytics): a longer first session comes before daily rewards.
- Moon Gym (98% likes) promises almost our loop, so the idea is fine; why it is liked is unknown.
- Order: (1) prove stable: crash 20% -> under 3%; (2) grow after bench + legs, core and back next (10-rep players who grow 45% -> 65%); (3) "you now / next you" at the goal; (4) free trainer roll at each quarter of the bar, minutes 5-20 (check the v2902 card first); (5) one present for tomorrow (D1 6.2% -> 8%).
- Not: ads now, new currencies or menus, a longer tutorial, higher prices.
- Sources: create.roblox.com/docs/discovery, .../analytics/retention, .../game-design/onboarding; gameanalytics.com/reports/2025-roblox-report.

## 4. Real plates built (v5480, saved, not published)
- Owner picked 3, "real size too". `Shared.PlateLook`: `RealSize` 2.2/2.7 on every plate but the 5 (forged ones too), `ByWeight` = 45 #12406F, 35 #9C4A1E, 25 #A8820F, 10 #1D5A33, 5 #ADB0B6, drawn exactly (no GlossDeepen when coloured), real thickness per weight; `Config.PlateTiers.Gap` 0.003; `PlateClient.turned` = random turns, outer plate nearly upright; Deadlift / BarbellRow bars may come down to the new plates (PlateLift may be negative: -0.06). 76 stored plates in the map recoloured (old colour in attribute `Was31Dec`); their sizes stay (the pegs are built for them).
- Existing meshes and prints only: no new 3D shape, no upload.
- Way back: v5479.
- Seen in Play on PC: 39 machines read out (size, colour, bar height), deadlift set-up, own bar with +, graphics 1; 0 errors. 455 lb still loads. Not checked: a full deadlift rep, a phone screen, the thinner 5 lb plate (changed after the Play), the heavy 100+ plates by eye.
- Later, needs new art: bright edge line, scuffs on the rim; plates rattling at lockout with a real recording.
- Goal: plates look real | Check: own picture, 1 (today) vs 3; live values match | Verified by: author only | Buffer: Patterns line | 3D gate: not needed, no new shape.

## 5. Publish check: v5483 (saved, clean, not published)
- FULL on v5480's code, 549 s: 25 pass, 4 fail, 1 skip. `place` = test switches on during a Play (TestFlags PASS after). The other three repaired and re-run in a new Play: start, prompts, hud, bag, apart, icons, errors 7/7.
  - `icons`: the Items window is drawn smaller on PC, `CanvasPosition` counts screen pixels: the last live 3D item (Frost Scarf) stayed empty in a long bag. `IconMenus.Items.sight` now divides by the scale.
  - `hud`: the machine key lay on the 2 x 4 menu by 9% at 844x390, not every time. `MachineKeyClient.place` keeps right of `MenuBar`. Phone simulator, 48 camera angles: 30 with both on screen, 0 overlaps.
  - `apart`: the test moved a boss who was already on a machine. Test repaired (skips `OnMachine`), not the game: 2 pairs part in 2 s.
- Plates: full deadlift reps measured: lowest plate 1.69, platform 1.70, hands follow the bar; 100, 35 and thin 5 seen; phone picture on graphics 1 good.
- FULL was not run again as a whole after the three repairs. Not checked: a real phone, several real players.
- Goal: v5480 safe to publish | Check: icons, hud, apart failed, pass now | Verified by: GymArcCheck, run by the author | Buffer: Patterns line | 3D gate: not needed.
