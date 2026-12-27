# Calm auras: NORTH STAR, ABSOLUTE ZERO, WHITEOUT (27 Dec 2026, gym-arc-three-fixes) = v5168, not published
Owner: "Yes, build them" (pictures 03 and 04). [[Decisions]], recipe: `Art/NorthStar/light_27dec/README.md`.

`CalmAura.luau` = the new module `Shared.VFX.CalmAura` as it is in the place. `patches.luau` = every change in the order it was made. The scripts before it: version history of the place, the save before this one.

## What it does
- Light close to the body, drawn behind it. Nothing solid, no floor light. Half as much from the moment you are on a machine. Lying down: nothing goes up. First person: none. Weak devices and round other players: 0.6.
- North Star's lift effects are its own light too: no gold rings, dust or crack on the floor. All sounds stay.
- Big rep: one burst; ABSOLUTE ZERO first stands still for 0.45 s.
- Your own white outline is off while you wear any aura; round others with a calm aura it is faint.
- `NorthStarFX.LightOnly = false` brings the old North Star back, dragon included.

## Start the ABSOLUTE ZERO offer (it is OFF)
In Studio's command bar, in Edit, right before the publish, then save and publish:

    game.ReplicatedStorage:SetAttribute("AbsoluteZeroStart", DateTime.now().UnixTimestamp)

It ends by itself 14 days later. 0 = off. Test in Play: set it in Edit, or the stand stays undressed.
The pack has its own switch, `AbsoluteZeroPackOn`. Leave it off: product 3741462388 costs 1,299 and shows the old halo.

## Owner decides
1. Price of the pack (949 was only an idea) and its text and picture on the Creator Hub.
2. New pictures (an upload). Until then the cards use the Frost, Shadow and Golden aura pictures. On the Hub the ABSOLUTE ZERO product still shows ice shards.

## Tested (v5168)
FULL 26 of 28, no script errors. `roam` fails: 8 of 662 points of the trainers' ways lie in a machine (PLBlockPull, on the way to dumbbell spots 3, 5, 6), again in a second run; not from this change. `icons` failed once on the gift picture of Settings > Codes, passed the second time: that row is meant to have it. With the offer switched on in Edit: stand, page and perks pass.
Seen by eye: growth 0, 12, 25; incline bench, leg press, crunch bench; 844x390; weak device; big rep. Speed the same with and without (Studio, noisy). A fresh checker found the floor light of the lift kit and two smaller things, all repaired.
The checker again on the saved v5168, North Star really owned: 41 real reps, 0 plates on the floor (103 in about 20 reps before), profile card 26. SHORT 14 of 15: `speech` failed once (a rival's line not in the speech box), passed alone; cause unknown.
Not tested: a receipt while the offer is off (only the code is there), a second real player, a real phone, a real purchase.

## Also changed
- The profile card counts only auras you can get (it said 28 with the two hidden ones).
- While the offer is off a receipt for its products gives nothing, so Roblox pays the money back.

## Lessons
- The try-on (`AuraPreview`) is not the same as owning. `DragonAura.Init` has a sweep that looks at who wears North Star and put the dragon back on real owners. Only the check that really gives the item saw it.
- `PumpMeter` is empty until the first rep. `OnMachine` is there from the first second.
- A temporary client Script that opens a window owns its render steps: destroy the Script and the closing window freezes. Not a game bug.
