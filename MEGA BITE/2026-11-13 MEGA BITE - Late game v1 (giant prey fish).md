# MEGA BITE - Late game: giant and colossal prey fish (13 Nov 2026)

Status: built and tested in Studio (Play, one player, PC). **Not published.** Backups in ServerStorage end in `_preGiantFish_13Nov`, `GameConfig_preColossal_13Nov`, `MB_GrindFx_preColossal_13Nov`, `MB_GrindFx_preWords_13Nov`.

Owner (13 Nov, 03:40 work order): "when u become great white / megalodon, the game becomes easy because theres not much to eat afterwards" and "if its tanky ... the exp must be equal to the effort". At 11:14: "put even further ones for megalodon cuz megalodon have no point rn".

## Why
Every fish had been 12 studs or shorter (the tuna); far rings only made schools bigger. A Megalodon swallows anything up to 32 studs, so it was all one bite for 16 EXP (tuna 8 x Open Sea x2); only hunters were worth a fight (Ancient Titan 5,684 EXP). After the first giants, the biggest (Titan Tuna, 38.6 studs) still took a Megalodon 1.5 bites and a Great White 3, so reaching Megalodon changed nothing.

## Fish now (16 species; approved models scaled up and tinted, nothing uploaded)
HP = length squared; EXP per HP same as the tuna (0.055), paid on every bite (Combat v1); x2 in the Open Sea, x4 in the Trench.

### Giants (far rings)
| Fish | Model | Length | HP | Base EXP | Swallowed whole by | Bites Hammerhead / Great White / Megalodon | Lives in |
|---|---|---|---|---|---|---|---|
| King Mackerel (gold) | Mackerel x2.3 | 19.6 | 384 | 21 | Great White | 2 / 1 / 1 | The Wilds, Deep Sea, Far Deep |
| Colossal Squid (crimson, inks) | Squid x4.8 | 26.7 | 713 | 39 | Megalodon | 3 / 2 / 1 | Deep Sea, Far Deep, Trench |
| Monster Puffer (slow tank) | Puffer x8.5 | 35.6 | 1,267 | 70 | nobody | 5 / 3 / 2 | Far Deep |
| Titan Tuna (fast, dark steel) | Tuna x3.3 | 38.6 | 1,490 | 82 | nobody | 5 / 3 / 2 | Far Deep, Trench |

Fish Index rarities: King Mackerel Rare, Colossal Squid and Monster Puffer Epic, Titan Tuna Legendary. They swim higher over the seabed and under the surface (band `giant`, `clear` per species); bigger HP bar above the body.

### Colossal (Megalodon only; THE FAR DEEP r 930-1200; Abyss Squid and Elder Tuna also in the Red Trench)
A Great White would need 7-10 bites, more than `Combat.MaxBites` = 6, so it sees a padlock.
| Fish | Length | Base EXP | Megalodon bites | Rarity | Made from |
|---|---|---|---|---|---|
| Emperor Prawn | 60 | 200 | 3.5 | Epic | Shrimp, gold |
| Abyss Squid | 66 | 240 | 4.3 | Epic | Squid, violet (inks) |
| Elder Tuna | 69 | 270 | 4.7 | Legendary | Tuna, jade |
| Thunder Mackerel | 72 | 290 | 5.1 | Legendary | Mackerel, ice blue |

About 3x Titan Tuna. In a test one Elder Tuna paid +2,160 with x2 Open Sea, x2 Fossil, x2 pass.

## Where the numbers live
`GameConfig.Fish.Species`, `Fish.Order`, `Fish.Bands.giant`, `Fish.Pop.Tiers` (per ring; `sea4` has one share of each colossal, `trench` has Abyss Squid and Elder Tuna), `Trench.Fish` (Abyss Squid, Elder Tuna), templates in `ReplicatedStorage.MegaBite.Fish`, feat words in `MB_GrindFx`. Fish Index window is 476 tall (four rows of four).

## Feat words and the big multiplier
From [[2026-11-13 Video watch - HSE all sharks + Astaroth (NextGen Gaming)]] items 2 and 5 (mechanics only, words ours; end of `MB_GrindFx`).
- A short word pops by your shark: always for a first-time kind and for giant prey (gold: "TITANIC BITE!", "CALAMARI PARTY!", "BALLOON POPPED!", "ROYAL FEAST!"), ~1 bite in 7 otherwise ("HOLY MACKEREL!", "INK-REDIBLE!"), 6 bites in 2.5 s ("WHOLE SCHOOL!"), beating a hunter ("HUNTER HUNTED!"), in a Gold Rush ("GOLDEN GULP!"). At most one every 1.6 s.
- While a Gold Rush runs, "x3" ("x6" with a Feeding Frenzy) is the biggest text on screen, top centre under the quest card and toast; every bite kicks it.
- Not done from that study: kill feed with portraits (Trench PvP), tier rooms in the Shop, hunters only for big sharks.

## Honest limits / not checked
- The Megalodon still has the same goal (Fossilize); these fish speed the climb and give it its own hunt, not a new goal. Real Megalodon-only creatures need design sheets.
- (Before the Titan Sea was built, later on 13 Nov: r 1800-2480, x3, all four colossals; [[2026-11-13 MEGA BITE - The Titan Sea (bigger map)]]) They are in the furthest water that exists; a new zone beyond the Red Trench means regenerating terrain, borders, minimap and bake.
- Pace by the numbers, not played (giants): Far Deep school 216 EXP on average (108 before), 16 schools ~3,460 (1,730); Great White to Megalodon (30,000 EXP) ~9 full sweeps instead of 17. Tune `Fish.Pop.Tiers` after a real playtest (colossals not in these numbers).
- Phones (real devices); the taller Index window on a phone.
- Audit "predGround 120 / stuck" lines are the four sleeping red hunters parked under the map, not a fault.

## Next (as planned; the giants and the Kraken were built later on 13 Nov)
Friendly turtle and blue whale, eel ambush, Kraken event: [[2026-11-13 MEGA BITE - Giants (whale, turtle, eel, Kraken) models and plan]].
