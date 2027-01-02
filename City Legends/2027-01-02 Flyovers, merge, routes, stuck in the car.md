# 2 Jan 2027: the squashed car, the closed merge, the 9 km race, stuck in the car

Four faults, three of them found by the owner while playing.

## 1. "An invisible slope squashes my car"
- **Cause:** flyovers have invisible floor plates, 42 to 57 studs wide. They stuck out past the flyover's wall and hung 2 to 7 studs over the side roads next to the ramps.
- **Tool:** `tools/yangon/DeckTrim37.luau` (pack `merge37`, 117930899969086). `T.scan()` then `T.trim()` cuts what hangs over a lane; `T.walls()` cuts a plate back to the flyover's own wall; `T.edges()` then `T.walls()` does the same where no lane line is close but cars do drive.
- **Lesson:** look 7.5 studs up, not 5.5: the tallest car is 6.1. And `edges()` without the "a lane is near" test made 2,600 cuts over grass: taken back.
- **Check afterwards:** 7,868 lane spots on the cut plates, none lost its floor. The tallest car (LX570) drove both side roads by Myanmar Plaza at 80 without a hit.
- **A pier of terrain** 8 studs tall stood in the southbound lane at (34474, 44, 28190): taken out by hand (4 cells). A ray along all 510,756 lane pieces found no second one.
- **Still open, a different fault:** roads drawn straight under the foot of a ramp, too low to pass. Worst: (28094,41117) Aung Yadana St, (34274,42567) Road #54, (40406,31147), (43914,34660) Than Thu Mar Rd, (28077,41086), (27357,29125) and (27365,29156) Pyay Rd, (27223,27304), (30152,44956) Strand Rd, (34257,42603), (27422,29173), (18004,17255) Thamaing Station Rd, (36974,44065) Pansodan St, (25780,31083) Baho Rd. Cure: close the lane there or move the ramp's foot.

## 2. "You should be able to merge here"
`tools/yangon/Merge37.luau`: the kerb island from z 27905 to 28003 is out, new asphalt and lines, `M.undo()` puts it back. Our satellite picture shows the place from before the flyover, so the exact paint is our own design, like the real merge on the west side. **If StreetDress31 for melia runs again, the island returns: run `M.go()` again.**

## 3. "A 1 km race shows 9 km"
The side road by the Plaza had no lane leading INTO it, so the route went round the district. `ENTRANCES` in `src/shared/RivieraTraffic.lua` adds three. 9,864 m became 1,063 m. After a change there: `dump_lanes.py`, `bake_roads.py`, `streets/bake_streets.py`. More lanes nothing leads into: Baho Rd #3, Parami, Zoological Garden, Ayeyar Wun, Hledan #3, Sanchaung, Min Ye Kyawswa, Maha Bandula #2, Pansodan #2, Bayint Naung #8.

## 4. Stuck in the car (found by the long check, rare)
Getting out waits for the avatar from Roblox, and once it never came. `src/server/OnFoot.lua` now waits 6 s, then gives a plain body; the own avatar takes its place when it comes. Tested: 10 of 10 normal (0.6 s), and with an avatar 9 s late.

## Photo spots for the store pictures
Sule: camera (36166, 21.1, 45223) to (36006, 58, 45119), hour 18.0, yellow SVJ. Style: `build/swarm36/cine/STUDY.md`.
