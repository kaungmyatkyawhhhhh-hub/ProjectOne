# Screens: full check before release (24 Dec 2026)

Goal: every window, card and message a player can open looks like one game, is simple, fits a phone in English and Burmese, and nothing is cut or broken. Look: [[2026-12-24 The look - smoked glass, carbon weave, photos]]. Kit and screens: [[2026-12-24 Myanmar City GUI - built]]. Release list: [[2026-12-24 Release check]].

**State:** 19 client files moved onto the kit (`PackKit`) and checked in the offline preview. **Not seen in Studio or on a real phone yet.** `TrailerClient` needed no change.

> **The colours in this note and its pictures are from the afternoon and are replaced:** no colour per window, no blue outline for "picked", gold only for a featured card or a legendary. The faults, the list of screens and what was not checked still count.

## What changed
- One dark window style with thick black outlines, one colour per window: rewards and goals cyan, houses and garage green, plates and chauffeur blue, fuel / charger / service grey, market orange.
- Green = buy, yes, claim. Red = X, no, remove, sell a house. Blue outline = picked. Gold only for legendary wins, chests, medals and crates; money is green.
- 97 + 5 new texts and 5 better Burmese texts (`build/swarm/screens_needs.md`; all of them are in `Strings.lua`).
- No button does anything else than before: no price, remote or server code changed.

## Before and after (phone, 812x375)
![[2026-12-24 Screens - before after 1.jpg]]
![[2026-12-24 Screens - before after 2.jpg]]
Small phone (667x375), before and after:
![[2026-12-24 Screens - before after small phone.jpg]]

## Faults found and fixed
| Where | Fault | Now |
|---|---|---|
| Loot card (bank) | the green arrow crossed its words; on a small phone the card lay over the MENU tile; Burmese line 8.7 px | arrow lower, card moves right on a small phone, shorter Burmese |
| Job bar + shift card | both asked "still on shift?" | the bar says "Off duty", the card asks |
| Guide pill | a long "Next goal" ran under the X on a small phone | the words shrink a little more |
| GOALS, path | the money covered the count ("3 / 9") | each has its own room |
| 2x link (offers) | the script stopped with an error on a phone (a width limit lower than its minimum) | fixed width, no error |
| Car market | own old style (purple, plain boxes), tiny BUY | kit look, big green BUY, hold 0.7 s for a lowball as before |
| Car market, small phone | long car names ran into the price | wider list, name has its own room |
| Car market, Burmese | PASS, FILL and the delivery line stayed English | translated |
| Window titles | NUMBER PLATES, LEGENDS CHAUFFEUR ran under the X on PC | shrink to fit (main session put it in `PackKit`) |
| Rewards, a win | the message lay over the reels' words | dark back while a window is open (main session, in `UI`) |
| House FOR SALE board | said LEGENDS PROPERTIES, everything else LEGENDS REALTY | LEGENDS REALTY (main session) |
| All my screens | gold used for "picked", headings and plain values | picked = blue outline, words white or grey |

**Old names:** no text in the code that a player can read says City Legends, Legends Motors or Monaco. "Riviera Fuel" (`Config.lua` 1889-1897) and "Riviera Highway" only show on the old map. The word Riviera is left only in one car's name, Rosso Rampante F149 Riviera.

## Every screen
Kit = drawn with `PackKit`. Seen = I looked at a picture of the final version. "Draws itself" = lines with their own corners, gradients, outlines or old fonts.

### Mine (checked)
| Screen | File, function | Opens by | Kit | Seen | Draws itself |
|---|---|---|---|---|---|
| REWARDS: daily, gifts, levels, friends, codes, property, achievements, spin, super spin, odds | `RewardsClient` `Pack.open` 800 | Legends Rewards building, HUD rewards card, menu | yes | yes | none |
| Rewards ready card on the HUD | `RewardsClient` | by itself when something is ready | yes | yes | none |
| GOALS: path, daily, streak (+ GG QUEST, event over since 23 Nov) | `GoalsClient` 286 | GOALS in the menu, HUD tracker | yes | yes | none |
| HOUSES catalogue, CLAIM LOT, YOUR HOUSE, house menu, ROOMMATES, DOORBELL | `HousingClient` 205, 255 | Legends Realty, a FOR SALE sign, your mailbox, a visitor who rings at your mailbox | yes | yes | 303 (shade on the 3D preview) |
| GARAGE (which car stands where) | `HouseClient` 159 | the garage panel in your house | yes | yes | 191 (outline of the kit row) |
| NUMBER PLATES | `PlateClient` 92 | Plate Office counter, PLATES in the car menu | yes | yes | none |
| LIFT floor picker | `MallLift.client` 19 | standing in the mall lift | yes | yes | none |
| CAR ON SHOW, telescope, helicopter tour | `Penthouse.client` 286, 87 | prompts in the penthouse | yes | yes | 112, 115 (the round telescope view) |
| Penthouse TV (news, car stocks, radio) | `Penthouse.client` 403-465 | by itself on the TV | in the world, not a window | no | 431, 448, 450, 455, 465 (old font) |
| LEGENDS CHAUFFEUR (fleet, contract, places, status) + ride card | `ChauffeurClient` 429, 467 | chauffeur stand, during a ride | yes | yes | none |
| FUEL STATION, CHARGER, ROADSIDE HELP, LEGENDS SERVICE | `CareClient` 104 | a pump, a charger, an empty tank, the service building | yes | yes | none |
| Starter Pack card, 2x link | `OffersClient` 87, 161 | by itself (once a session), after a paycheck | yes | yes | none |
| New player guide pill | `Guide` 74 | by itself for a new player | yes | yes | none |
| Drift score, speed trap, big air | `ChallengesClient` 80, 89 | by itself while driving | yes | yes | none |
| Delivery / race card, 3-2-1, duel question, duel pill | `Activities` 175, 218, 613 | a job or race, another player nearby | yes | yes | none |
| Loot card + arrow | `BankClient` 45 | after robbing the bank | yes | yes | none |
| Job bar, "Still on shift?" card | `JobsClient` 77, 307 | while you have a job | yes | yes | none |
| PHOTO bar, "bar hidden" line | `PhotoMode` 121 | PHOTO in the car menu, O key | yes | yes | none |
| LOCKUP card | `CrimeClient` 38 | after an arrest | yes | yes | none |
| Hotel valet messages | `HotelClient` 63, 69, 183 | giving or calling your car at the hotel | messages only (`UI.toast`) | no | none |
| CAR MARKET + requests, stalls, flip-off, sell, help | `MarketUI` 351, 185 | K key; **off for players** (`Config.Market.Enabled = false`) | yes | yes | none |
| Trailer messages | `TrailerClient` 548 | towing a trailer | messages only (`UI.toast`) | no | none |

### The main session's (listed, not changed and not judged here)
| Screen | File, function | Opens by | Draws itself: lines |
|---|---|---|---|
| Phone driving buttons, dial, car strip, wallet, side tiles, daily card, combo, messages, loading, title, skip, start menu, garage, action pill | `UI` 400, 874, 929, 965, 1113, 1347, 1440, 1450, 1585, 1720, 1931, 1956, 2026, 2460 | the HUD and the start of the game | corner 93 94 735 2209 2531; gradient 537 923 1556 1599 1739 1799 1894 1904 1961 1973 2214 2527; outline 98 309 366 753 795 824 833 837 848 864 992 1747 1779 1902 2428 2611 2704 2714; old font 109 167 1083 1178-1199 1728 1751 1828 1829 1877 1905 1971-1977 2703 2705 |
| Main menu pages, map, settings, first car, photo | `MainMenu` 479, 733, 1293, 1359, 1385; `MenuPages` | MENU tile | MainMenu outline 198 201 436; MenuPages gradient 108 708, outline 166 684 704 |
| SHOP | `MenuShop` 79 | SHOP tile | none |
| MY CARS | `CarsPage` 56 | CARS tile | outline 201 |
| Gem shop, VIP | `LuxeClient` 152, 218, 353 | Gems Museum, VIP desk | corner 73 74 414; outline 77 396; old font 82 98 281 289 |
| CUSTOMS | `CustomsClient` 456, 536 | Legends Customs | corner 443; outline 646 759 762 765; old font 559 570 622 639 681 719 770 779 921 |
| Car dealer | `DealerMenu` 1556 | dealer, CARS | gradient 744 1650; outline 154 737 739 746 911 |
| Crate shop, odds, crate opening | `CrateShopUI` 353, `OddsPage` 21, `CrateOpening` | dealer, shop | CrateOpening gradient 233 |
| NIGHT MARKET | `NightMarketUI` 359, `MarketKit` 319 | dealer | NightMarketUI outline 208; MarketKit outline 117 139 |
| Workshop | `Workshop` 1571 | Optima Werkz | gradient 1351 1353; outline 576 599 817 1032 |
| Police stars, clock, BUSTED banner | `Police` 57, 173 | when wanted | outline 46 86 101 113 163; old font 80 98 122 137 145 |
| Minimap, full map | `Minimap` 607, 946 | always, tap | corner 118 501 628 845 926 969; outline 129 504 827 848 929 972 1042; old font 444 514 824 922 1003 1039 1058 |
| Speed dial | `HudSpeedo` 188 | in a car on PC | corner 121; gradient 129 |

A line in "draws itself" is not always a fault: the map, the dial and the 3D previews need their own shapes. The old-font lines are the ones to look at first.

## What was not checked, and why
- **Studio and a real phone:** Studio belonged to the main session and was not free. The preview draws the same code but guesses letter widths, and real 3D views (cars, houses) are empty in it.
- **Touch and motion:** pictures stand still; presses, the hold-to-lowball and the sounds were not tried.
- **1280x720 in Burmese:** not drawn (1600x900 in Burmese and 1280x720 in English were, and both are clean).
- **GG QUEST tab:** with four tabs the GOALS bar is too tight in Burmese (8.7 px, and on a 667-wide phone the first tab touches the title). Left alone: the event ended on 23 Nov, so players never see it. Fix it before the next event uses that tab.
- **The main session's screens** above, signs in the 3D map, and the penthouse TV.
- **Longest car name** (Velocité Noir Éclair Super Sport) is 8.7 px in the market on a 667-wide phone. The market is off for players.

## Do next
1. Copy the 19 files into Studio, `PackKit` and `UIStyle` first; `Strings.lua`, `UI.lua` and `server/Houses.lua` carry the rest.
2. Play once on a phone: rewards, houses, plates, fuel, a delivery job, the bank loot card. Look for cut words.
