# Myanmar City GUI - built (24 Dec 2026)

> **REPLACED for the look and the car pictures (24 Dec, evening):** [[2026-12-24 The look - smoked glass, carbon weave, photos]]. What each screen holds, where the buttons went and the test list still count.

The approved drawings ([[2026-12-24 Pack tricks GUI - drawings]]) are now code: driving screen, main menu, shop. Phones first (812 x 375), then PC. English and Burmese.

**Not seen in the game by the builder.** It was checked offline: the real scripts ran in a stand-in for Roblox on this PC and were photographed. Letters, outlines and touch can differ in Studio. Studio, a real phone, a gamepad and a real purchase are still to be tested.

![[Pack tricks GUI 24 Dec/Built - offline preview.jpg]]

## What was built

| Screen | What is there |
|---|---|
| Driving | 4 buttons (Cars, Jobs, Shop, Menu), money + level, round map, one goal line, dial, fuel bar. Phone: steer, GAS, BRAKE, DRIFT, N2O, paddles, GET OUT, camera / lights / radio / ••• |
| Main menu | Logo (words only on phones), DRIVE / CARS / JOBS / HOUSES / SHOP, small Map / Goals / Settings / More, money + level, your car + class |
| More | 8 cards: the old side buttons |
| Jobs | One tall card per job: rank, pay, place, TAKE JOB / QUIT, its vehicle |
| Houses | My house, blueprints, house settings, Legends Realty |
| Map | Filters, zoom, tap a sign: FAST TRAVEL or SET WAYPOINT |
| Settings | 6 tabs: General, Graphics, Weather, Camera, Driving, Sound |
| Your car | First free car, and the Starter Pack's car |
| Shop | Starter Pack, 2x Cash, Double Pay, VIP, Garage Space. Prices come from Roblox. IMPORT CRATES beside the title |

## Where each old button went

| Old button | Now |
|---|---|
| Cars, Jobs, Shop, Menu | The 4 buttons |
| Dealer | Menu > More > Dealer. Also the gold BUY CARS in MY CARS (while driving or walking) |
| Goals, next goal, Legends Path number | Menu > Goals |
| Rewards, next-gift timer | Menu > More > Rewards |
| Daily streak | Menu > More > Daily Streak (its claim card still comes up when you stand still) |
| Chauffeur | Menu > More |
| Leaderboard (J) | Menu > More, J still works |
| Photo mode (O) | Menu > More, O still works |
| Number plates | Menu > More |
| Put car away | Menu > More, and the phone's ••• |
| House | Menu > HOUSES |
| "+" beside the cash | The Shop button |
| Hide the round map (X) | N key, or Settings > General > Mini map |
| Level numbers (XP) | Menu > More, top right |
| LOW FUEL words | Red fuel bar + icon |
| Market | Still off (`Config.Market.Enabled`), K key |

Red numbers: Menu = something to claim, Shop = something new, Jobs = the job asks if you are still there.
Dropped: player picture on the menu, the key hint row.

## Cheap on phones

- Every page is built when it is opened and destroyed when it is closed. A closed menu holds one empty frame and runs nothing.
- Instances on a phone: front 65, shop 151, jobs 162, More 168, biggest settings tab 222.
- The game's HUD and touch buttons are off under the menu.
- No CanvasGroup. Blur only behind a window, never in low-end mode.
- `MainMenu.lua` 110,411 -> 61,755 characters, `UI.lua` 144,923 -> 132,876, `HudSpeedo.lua` 17,522 -> 11,948.

## Code map

- `client/PackKit.lua`: the look (pieces, icons, buttons, slants, windows, cards, badges, weave, turning glass). New screens use this.
- `client/MenuPages.lua`: front, More, Jobs, Houses, Leaderboard, Your car. `client/MenuShop.lua`: the shop.
- `client/MainMenu.lua`: opens and closes them, map, settings.
- `tools/ui_pack/glass_art.py` and `materials.py` draw the pictures into `imports/ui_pack/` (the first version was `art.py`; `glass_art.py` still uses its icon drawings). `tools/ui_pack/preview.py <out folder> <screen> <phone,small,pc,hd> <en,my>` photographs the screens with no Studio.
- Base commit before the work: `8e4dce603`.

## Still to upload (done or replaced, 24 Dec evening: the shop has four studio photos, ids in `MenuShop.ART`)

1. `Games/CityLegends/imports/ui_pack/ui_pack.png` again (the rays on the cards had stair-step edges; only that part changed) -> `PackKit.IDS.sheet`.
2. Car pictures for the shop, see-through background, cut to the car -> `MenuShop.ART`. Until then a drawn icon stands there.

| Slot | Car | Side | Size | Ready? |
|---|---|---|---|---|
| starter | `toyoka_ae86`, white | front three-quarter, facing right | 984 x 512 | `Pack tricks GUI 24 Dec/cars/ae_c.png` |
| cash2x | `lambrini_svj`, orange | front three-quarter, facing left | 910 x 438 | `cars/svj2_c.png` |
| doublepay | the taxi, white | from behind | 668 x 440 | `cars/taxi_c.png` |
| garage | `nisun_r34`, blue | front three-quarter, facing right | 910 x 438 | no, to render |

## Test list for Studio

Phone (`PreviewPhone`, then a real phone):
1. Join: menu front, logo clear of Roblox's two buttons, DRIVE puts you in the car.
2. Open and close each page. X on Leaderboard goes back to More, X on the others to the front.
3. HUD Shop button opens the shop; its X goes straight back to driving.
4. After closing: all driving buttons are back and work. Nothing lies under the thumbs.
5. Map: drag, pinch, tap a sign, FAST TRAVEL, SET WAYPOINT.
6. Settings: every row changes and is kept after a rejoin.
7. Take a job, GET TAXI, QUIT.
8. Shop: 5 prices show, OWNED on a pass you have, NEED A HOUSE without a house, the buy window opens (do not buy).
9. New save: CLAIM CAR, pick one of 3, drive.
10. Burmese: titles and buttons not cut off.
11. Low-end mode: no blur, no lag when a page opens.

PC: the same, plus arrows / Enter / Backspace / Q / E in the menu, a gamepad (every button can be selected, B goes back), and window sizes 1280 x 720 and 1920 x 1080.

## Not like the drawing

- (Solved the same evening: windows and main menu stand on a turning sheet of glass, `PackKit.stage`.) The tilt of the PC menu bars (7 degrees) and shop window (4 degrees): Roblox's flat screens can't turn in depth.
- The shop's 4 car pictures (see above).
- MY CARS is still the old blue screen, and its letters are 7 to 10 px on a phone. It was not in the drawings. It opens from the first button on the screen, so it should be the next one.

## Tested in Studio, 24 Dec (Play, test save)
- In Studio and saved: driving screen, main menu, shop, dealer, crates, odds page, and also MY CARS and the car showroom (both restyled after this note was first written, so "still the old blue screen" above is out of date).
- **Phone size (812 x 375):** MY CARS -> DRIVE goes back into the car. Showroom: pick a brand, buy, NEW CAR card, sell card in Burmese, cancel, X.
- **PC (1354 x 810):** main menu, driving screen, MY CARS, showroom, Night Market, shop and crates in English and Burmese, an opening with SKIP, then driving on.
- **Still to test:** see the release list in [[2026-12-24 Release check]].
- **Lesson:** `UITextSizeConstraint.MaxTextSize` counts real screen pixels and ignores `UIScale`, so letters came out too small on scaled windows. Use `PackKit.fit(text, size, least)`. The preview tool now behaves like Roblox here.
- The UPGRADE screen (`Workshop.lua`) still has the old look: round corners, red pills, thin green rings.
