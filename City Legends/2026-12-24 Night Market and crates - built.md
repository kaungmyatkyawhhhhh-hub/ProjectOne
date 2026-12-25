# Night Market and crates: built (24 Dec 2026)

Built from the approved drawings: [[2026-12-24 Crate shop and dealer - drawings]]. **It is in Studio (place version 2761), opened and used in Play on 24 Dec in the evening. Not published yet.**

![[Game - to go card over the Night Market (phone).jpg]]
The Night Market in the game, with the card that comes when the cash is too little.

The first drawing, before the new look:
![[2026-12-24 Night Market and crates - layout check phone.jpg]]

## For the owner to know
1. **Cars from crates sell for 30%, not 60%.** With 60%, a player could open Premium crates, sell every car and get $1,142,343 back for each $750,000 crate (152%). With 30% they get $571,172 back (76%). Basic: 56% back (it was 112%). Crate prices and chances are not changed. The sell screen shows the real amount first, and the ODDS page says it.
2. **Basic crates give the same car 70% of the time.** Only one car is Common: the Apex AE86, which is also a free first car. More Common cars would fix it.
3. **The sure cars change the real Premium numbers.** Because a Legendary is sure every 8 crates and a Hypercar every 20, players really get 12.5% Legendary (shown 6%) and 5.2% Hypercar (shown 0.5%). The ODDS page says the shown chances are for one crate and the sure cars come on top.
4. **No crates in some countries.** Cash can come from Robux (Starter Pack, cash packs), so crates are hidden where Roblox doesn't allow paid random items. They are also hidden until Roblox has answered.
5. **There is no airport on the map yet.** New cars are picked up at the north end of Kabar Aye Pagoda Road, the road to the airport.

## Night Market (dealer menu, button over the car list)
- Layout of the bought MERCHANT GUI: big cards side by side, the time to the next stock, a wide bar at the foot. Crates use the layout of the CRATES GUI.
- 1 car, 1 number plate, 1 set of wheels, 1 other part. Only Local cars. New every 3 hours, 10% off.
- The car, wheels and part are the same in every server. Each server picks its own plate.
- **"1 left" is true for the server you are in.** The number goes down for everybody at once when somebody buys. A count for the whole game would need a save on every purchase, so it is per server. Car 1, plate 1, wheels 3, part 3.
- BUY asks "SURE?" once, then buys. Two fast presses take the money once, then the card says OWNED.
- The sale tag is hidden on a card that is owned or sold out.
- Too little cash: "You need $179,000 more", and from the third time a card with the smallest cash pack that covers it ([[2026-12-24 Money plan - passes, products, prices]], part 2). **Never on crates:** there it stays one red line.

## Crates (STORE, tile "Import Crates")
- Basic $90,000, Premium $750,000. **Open 1x, 3x or 10x** (owner, 25 Dec 2026: "i think u should make it so that players can open crates 1x , 3x , 10x"; before it was 1 or 5). No discount on cash crates. All numbers come from `CrateRules.lua`.
- 10 results stand in two columns beside the best car.

![[Game - import crates 1x 3x 10x (phone).jpg]]
![[Game - 10 crates opened (phone).jpg]]

- The server takes the money, picks the cars and saves before the opening starts. After a lost connection the results are shown the next time the shop opens.
- A new car waits at the airport road. A car you have pays back 30%.
- The opening takes 2.1 seconds (Common) to 5.7 seconds (Hypercar) and has SKIP. Low-end phones and Reduced Motion get a short version: the closed container, then the car. See [[2026-12-24 Crate opening - cutscene]].

## Skyfreight (Robux): on since 25 Dec
Owner, 25 Dec: "Yes i allow crate for robux".
- 1x 399, 3x 1,099, 10x 3,499 Robux. Epic 58%, Legendary 32%, Mythic 7%, Hypercar 3%. A Legendary at least every 10, a Hypercar at least every 100.
- Never a car you have, until you have every car of that rarity. Then it pays cash back.
- Its cars can't be sold or traded. Hidden by itself where Roblox doesn't allow paid random items.
- The game saves the cars before it shows them. After a lost connection, or a purchase from outside the crate screen, the results wait and play the next time the crates open.
- `SkyfreightRules.Enabled = false` takes it off the screen; crates already paid are still given.
- **A car that waits at the airport road must not be given a second time by anything else.** Code that gives a car asks `Crates.isWaiting(profile, id)` first (Market, Rewards, Goals, the first-car pick do).

**Tested in Play on 25 Dec** (test save): 3x and 10x with test receipts, each sent twice, gave 13 crates, 13 different cars, all 13 shown on the next opening. An independent check found six faults in the first version; all fixed: a Skyfreight car could be turned into cash, a result was visible before the save, two openings could play at once, a paid result could disappear unseen, the end of the wheel's list was cut off, one Burmese line said the wrong thing.
**Second check, 25 Dec (not the author): no serious fault, five small ones, all fixed and tested.** A paid crate that arrived while another one was opening stayed hidden; undoing a failed save could take away the wrong line of the results; two small hints before the save; the Starter Pack could offer a car that already waits at the airport; more than 20 results ran over each other. Now the server says when a paid crate is ready and the screen shows it, at most 20 results at a time.

![[Game - 20 crate results (phone).jpg]]

**Also fixed:** two dark squares hung in the air when a crate was opened within 12 seconds of entering the shop (our own helper pieces that load the floor picture).

**Leaving in the middle of an opening:** tested, the results play when the player comes back.

**Not tested:** a real purchase.

## In Studio since 24 Dec
All 18 files are in (they compile), the crate picture is uploaded (now 74059688495978; the first one was 105114144892309). `BuyCar` now refuses a car that already waits at the airport road. Burmese texts are new and marked for checking in `Strings.lua` (keys `nm.`, `crate.`, `odds.`).

## Checks
- `python tools/market/run.py`: 1,000,000 Premium crates and 114 checks (double taps, two players for the last one, a full or slow store, pity, refunds, selling, a broken save).
- `python tools/market/preview.py <folder>`: draws every screen from the real code, phone and PC, English and Burmese.
- `python tools/market/crate_art.py`: makes the crate picture.
- A second reviewer read the code and found 6 problems. 5 are fixed, the last one is under "Still open".

## Tested in Play, 24 Dec
- `tools/market/play_test.luau`: 33 of 33 pass (double taps, stock, pity, duplicate pay-back, new stock).
- Phone and PC, English and Burmese. A crate opened, SKIP shows the result in under a second, a duplicate paid $129,000 back, the pity line counted down to "The next one is Legendary or better".
- Airport pick-up: 7 cars waiting, all 7 handed over.
- **Good to know:** crate cars sell for 30%. There is only one Common car (Apex AE86), so 70% of Basic crates give that same car. The "at least every 8" rule lifts the real Legendary chance in Premium to 12.5% and Hypercar to 5.2%.
- **Not tested:** two real players on the last car (only offline and on one PC), leaving in the middle of an opening.
