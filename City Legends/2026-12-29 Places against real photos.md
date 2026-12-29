# Places against real photos (29 Dec 2026)

Owner: "most part of central, myanmarplaza-melia transition, melia, dala bridge, novotel, sedona, lotte, optima werkz, rider auto, all the gas stations are so unrealistic ... must look realistic to the point where i post on social media and they dont suspect that its a game".
Way of working: 14 to 30 new photos of each spot first (kept off GitHub in `build/places29/`, each with NOTES.md: camera spots, sizes, colours), then our picture from the same spot, ranked differences, repair, look again. **Saved in 3275, not published, no outside judge yet.** Undo of the map work = version 3267.

## What changed
| Place | Changed |
|---|---|
| Myanmar Plaza to Meliá | raised planted beds, parasols, barriers, flagpoles without flags, warmer stone, darker glass, forecourt closed |
| Whole map | 2,084 red blossom trees became green rain trees; road paint less bright (white 178,174,166, yellow 184,140,58) |
| Meliá | most flags out, ceiling and granite as in the photos, hotel windows at night mostly dark |
| Sedona | 33 trees and 6 palms along the wall (`Sedona.Trees29`), stained plaster on the wall |
| The Central | LED ring with our own adverts, 24 bronze fins, cooler grey towers; the billboard in front is gone |
| Novotel | beige became grey, 14 palms in the row, flags out, fins on the closed box sides (one side was open), 30 big trees across the road |
| Lotte | 53 big trees along both sides of Pyay Road |
| Optima Werkz | curved canopy per bay, tiled red front, grey walls, red column feet, sloping roof (`VenueLooks.optima`) |
| Rider Auto | long low hall with white columns, ribbed sheet, black letters, white fence; sign tower gone (`VenueLooks.rider`) |
| Cars | our made-up makers' badges on front, rear and wheel hub (`BadgeSpots`, `BrandLogos`) |
| Sky at night | new pictures, still nearly black |

## Lessons
- **What made most places look wrong was missing trees, not the building.** Real Yangon roads have a wall of big trees; the hotel shows above or between them. Plant first, then judge the building.
- **Test Plays run in Low mode** because Studio is slow: no shadows, 8 cars. To see what the owner sees: on the client `LocalPlayer:SetAttribute("TestLowEnd", false)` and wait 40 s.
- Pictures in Edit are too blue and miss detail: judge the look only in a Play.
- Loose tree meshes from the asset have no picture on them: clone a finished one.
- Wait about 45 s after stopping a Play before an upload, or it fails while the next step runs with the old file.

## Still open
Dala bridge (only a flat deck in the game, no pylons), petrol stations, roundabouts and flyover joins, road markings, three steering wheels: being made. Sedona: near lane dark at night. The Central: hedge at the front, gold posts. Optima has 4 bays (owner's choice), the real one 5.
