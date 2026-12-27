# NPC height cap, first arrow, phone floor on higher graphics (28 Dec 2026, gym-arc-three-fixes) = v5210, not published
Exact changes and the undo: `patches.luau`.

## 1. Nobody over 6'6"
Owner, 28 Dec: "i think npcs max height should be 6'6 too". One number for players and NPCs: `GrowthSpurts.MaxHeightInches` (78). `NpcService` (`Build` and `ApplyBody`) cuts everything above it; Trainers read the same number.
- **The cause nobody had seen:** a trainer grew 3% with every evolution stage. 16 trainers went over 6'6", an evolved Solaris stood at 7'3" (87 in). `Trainers.StageScale` now stops at the cap. A trainer who is 6'6" already gets no taller by evolving; the glow and the tag stay.
- The old giants of the gym-goer list were 7'10" to 9'6"; now 67 to 78 in. They stay parked.
- Statues are left out (the Frost Titan stays 12 ft).

| Measured in Play (server, sole to top of head) | inches |
|---|---|
| Player at the last growth spurt | 77.7 |
| Solaris, Goliath, Apollo, Heracles and Aeon fully evolved, standing in a row | 77.7 each |
| Every other trainer fully evolved, Atlas too (by calculation from the model) | 77.8 or less |
| Parked Vince (asked for 114) and Bruno (asked for 104) | 77.7 each |
| Tallest of 40 people in the gym | 77.8 |
| Bosses | 65 to 71, Coach Dex 71.8 |

On the player's own screen the finished body shape draws every big body about 1.5 in taller, players too: player 79.2, Solaris 79.3. A player's relaxed pose is about 1.6 in lower than standing straight. The approved body was not touched.

## 2. First arrow
The strip went to a spot beside the bench: 86 degrees off at the spawn. Now: no strip when you stand at the machine, straight to the machine when the way is free (30 studs), otherwise the old path that turns straight to it at the end. Checked by the separate checker on v5197: from the east it still ran past the bench, because a bench with its loaded bar is 11 studs wide and the benches stand 9 apart. Now only the solid parts count.

On v5201 the strip still ran through a neighbour bench from 3 of 12 spots: Roblox's path finder steps over a low bench pad. Now every machine has an invisible block on the player's own device that only the path finder walks round (no player, NPC, ray or tap touches it), and the finished line is pushed 1 stud clear of every machine. 51 spots all over the hall: 0 through a machine, all end within 5 studs of the bench, 3 without a strip because the bench is right there; longest way round 1.36 times the straight line.

**Tried and dropped:** PathfindingModifier with a high cost. The same place obeyed it in one Play and ignored it in the next.

## 3. Phone floor on graphics 5 and higher (a fault of v5187)
v5187 was measured on graphics level 1 only. From level 5 up the real lamps shone on top of the painted light: floor brightness 31, 70, 120. In the phone look the hall's lamps now give 10%. Bench floor on levels 1 / 7 / 10: 30 / 31 / 31, PC 50 as before.

## Tested
- `start` (arrow at 9 spots, near and far, and never through another machine), `heights`, `phonefloor` (lamps): each FAILED before (86 degrees; through ProFlatBench; 87 in; lamps 0.45), all pass now. SHORT 16 of 16, no script errors.
- **Separate checker on v5210:** SHORT 16 of 16, phone flags pass, 0 script errors. Arrow from 16 spots: no machine crossed, ends 3.3 to 4.5 studs from the bench. The invisible blocks stop no player, ray, camera or prompt.
- **One exception:** from inside the Members Club the path finder finds no way (it didn't before either), so a straight line is drawn through the glass.
- **`speech`** fails now and then in a full run and passes alone: its helper searches the whole map on every look and misses a short line. Not repaired.

**Not proven:** a real phone. Once in five Plays the painted tile at the benches stayed black for a minute, probably a picture that had not downloaded; not seen again.
