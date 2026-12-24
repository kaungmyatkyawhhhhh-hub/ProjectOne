# Night Market and crates: built (24 Dec 2026)

Built from the approved drawings: [[2026-12-24 Crate shop and dealer - drawings]]. **The code is done. It is not in Studio yet and nobody has played it.** The picture below is a drawing made from the real code; the 3D car and the part pictures are blank in it.

![[2026-12-24 Night Market and crates - layout check phone.jpg]]

## For the owner to know
1. **Cars from crates sell for 30%, not 60%.** With 60%, a player could open Premium crates, sell every car and get $1,142,343 back for each $750,000 crate (152%). With 30% they get $571,172 back (76%). Basic: 56% back (it was 112%). Crate prices and chances are not changed. The sell screen shows the real amount first, and the ODDS page says it.
2. **Basic crates give the same car 70% of the time.** Only one car is Common: the Apex AE86, which is also a free first car. More Common cars would fix it.
3. **The sure cars change the real Premium numbers.** Because a Legendary is sure every 8 crates and a Hypercar every 20, players really get 12.5% Legendary (shown 6%) and 5.2% Hypercar (shown 0.5%). The ODDS page says the shown chances are for one crate and the sure cars come on top.
4. **No crates in some countries.** Cash can come from the Robux Starter Pack, so crates are hidden where Roblox doesn't allow paid random items. They are also hidden until Roblox has answered.
5. **There is no airport on the map yet.** New cars are picked up at the north end of Kabar Aye Pagoda Road, the road to the airport.

## Night Market (dealer menu, button over the car list)
- 1 car, 1 number plate, 1 set of wheels, 1 other part. Only Local cars. New every 3 hours, 10% off.
- The car, wheels and part are the same in every server. Each server picks its own plate.
- **"1 left" is true for the server you are in.** The number goes down for everybody at once when somebody buys. A count for the whole game would need a save on every purchase, so it is per server. Car 1, plate 1, wheels 3, part 3.
- BUY asks "SURE?" once, then buys.

## Crates (STORE, tile "Import Crates")
- Basic $90,000, Premium $750,000, OPEN 1 or OPEN 5. All numbers come from `CrateRules.lua`.
- The server takes the money, picks the cars and saves before the opening starts. After a lost connection the results are shown the next time the shop opens.
- A new car waits at the airport road. A car you have pays back 30%.
- The opening takes about 2 seconds and has SKIP. Low-end phones and Reduced Motion go straight to the result.

## Skyfreight (Robux): built, switched off, not shown
To switch it on, with the owner's own yes:
1. Make the product on Roblox and choose the price.
2. In `SkyfreightRules.lua` set `ProductId`, `Robux` and `Enabled = true`.
3. In `Store.lua` add a grant that calls `Crates.giveSkyfreight(player)`.
4. Decide what a duplicate pays back: the code pays 30%, the 17 Nov design says about 50%.

## Before the test
- **Upload `Games/CityLegends/tools/market/crates_sheet.png`** and put its id in `client/CrateArt.lua` (`sheet`). Without it the cards show a simpler container.
- Burmese texts are new and marked for checking in `Strings.lua` (keys `nm.`, `crate.`, `odds.`).

## Still open
- The normal dealer sells you a car that already waits for you at the airport road. You pay the full price and get 30% back at the pick-up. `BuyCar` in `Main.server.lua` should refuse it, as the Night Market does.

## Checks
- `python tools/market/run.py`: 1,000,000 Premium crates and 114 checks (double taps, two players for the last one, a full or slow store, pity, refunds, selling, a broken save).
- `python tools/market/preview.py <folder>`: draws every screen from the real code, phone and PC, English and Burmese.
- `python tools/market/crate_art.py`: makes the crate picture.
- A second reviewer read the code and found 6 problems. 5 are fixed, the last one is under "Still open".
