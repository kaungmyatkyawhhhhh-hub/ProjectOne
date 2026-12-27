# Plan: more towers, better ads, a target for every stat (28 Dec 2026)
Owner: "we need more towers because there is only 8 rn", "our ads creatives cant lose to rival ads, same thing goes for thumbnails and icons", "we need exceptional stats in everything". Nothing here is built in the game yet: the four new looks wait for the owner's yes.

## How many do the others have?
| Game | Towers | Source |
|---|---|---|
| Toilet Tower Defense | about 459 (22 Nov 2026) to about 500 (Dec 2026), 12 families, 10 rarities | bloxodes.com/wiki/toilet-tower-defense/units, propelrc.com/all-units-in-toilet-tower-defense (search results, pages not opened) |
| Tower Defense Simulator | "over 50", 6 golden (May 2026) | earnaldo.com/blog/tower-defense-simulator-tier-list-2026 (same) |
| Ours | 8 | Config |

- TTD got there in years, and many of its units are the same body in another costume. We don't chase 500: we go for **towers with a job of their own**, four per update, and looks on top.
- The real gap is not only the count: our 8 only do three things (hit one, hit near it, hit all around) plus slow.
- Steps: 8 now, 12 (this update), 16, 20, 24. One update about every 2 weeks, only while the numbers below hold.

## The first four (picture: `art/first four towers.png`)
| Tower | From | Rarity | New job | Cost | How to get it |
|---|---|---|---|---|---|
| Duende | Latin America | Uncommon | finds coins every wave, at most 2 of him | 90 | chest |
| Tanuki | Japan | Rare | belly drum stuns all around | 120 | chest |
| Curupira | Brazil, feet point backwards | Epic | turns an enemy round, he walks the wrong way | 150 | chest |
| Kitsune | Japan | Legendary | fox fire jumps from one to the next, 3 to 6 | 220 | chest |

Bosses can't be stunned or turned, giants only half as long, and every enemy is safe for some seconds afterwards: nobody can be held for ever.

### Tested with matches without a screen (`run.sh`, 8 matches per box, against Baba Yaga)
Same start, then three of one kind. Score = the wave reached on average, 21 = won, over four strengths of enemies. One bot, so only big differences count.
| Tower | Score | |
|---|---|---|
| Abuela with two Duendes | 20.0 | against x1.6 enemies 75% won instead of 25% |
| Abuela | 19.8 | |
| **Kitsune** | 18.3 | |
| Capybara | 17.5 | |
| Kappa, Yaga, Silbón | 16.9, 16.8, 16.7 | |
| Rooster, repaired | 16.4 | was 11.4, the worst of all although he is Epic |
| Chupacabra | 16.3 | with two Duendes 16.2: no gain for him |
| **Tanuki** | 15.7 | |
| **Curupira** | 13.9 | he helps others more than he hits |

- First numbers were wrong: Kitsune lost every match (she was weaker than a Rare one) and the Duende paid back too late. Both changed.
- **Old fault found:** the rooster was weaker than the Uncommon Abuela. His repair (more damage, 4 more range) comes in the same update. Last fine tuning when the real models stand on the map.
- The 8 old checks (`tests/spam/check.sh`) still pass with the new code: random spam still loses, good play still wins. They play the old teams; teams with the new four need rows of their own before the update goes live.

### Chest odds with 8 kinds (must be shown in the game)
Same chance per colour as today, shared by two: Uncommon 25 + 25, Rare 15 + 15, Epic 7.5 + 7.5, Legendary 2.5 + 2.5. Stars for one certain tower then come half as fast: watch that.

### What it may cost a weak phone
- Not more triangles per tower than today's, one shared texture sheet, no lights of their own, pooled effects. Only the towers in the match are loaded (up to 5 kinds a player), not all 12.
- `speed_check` before and after; more than 5% slower on the same fight = not shipped.

### Order of work
1. Owner's yes to the picture. 2. Models one at a time by the 3D skill and `model_gate.py` (Blender is used by the other session now: waits). 3. Code from `build.py` into the real scripts, with checks that fail first. 4. Real recordings for each. 5. Owner publishes.

### Ideas for the next twelve (old tales only)
- 13 to 16: Domovoi (house spirit, makes neighbours faster), Tengu (wind through a whole line), Saci (whirlwind pushes back), Firebird (burns on).
- 17 to 20: Anansi (web across the road), Jackalope (cheap and very fast), Troll (breaks iron), Kelpie (water wave along the road).
- 21 to 24: Nian lion for Lunar New Year (6 February 2027), Dokkaebi (club, calls helpers), Griffin (far away and hard), Leshy (roots).

## Ads, thumbnails, icon against rivals (blind, fresh Claude judges, same Home page as 26 Dec with 11 rivals, 1 is best of 12)
| Ours, live | Place, 28 Dec (6 judges each) | 27 Dec |
|---|---|---|
| Chupacabra level 1 to MAX | **2.8**, in the top 3: 4 of 6 | 3.1 |
| Capybara level 1 to MAX | **2.8**, 3 of 6 | 2.8 |
| Cowboy level 1 to MAX | 3.8, 2 of 6 | 3.3 |
| Icon, three heroes | **5.5**, 0 of 6 | 4.9 |

- The three ads beat most rivals, but not all, every time. **The icon loses.** Judges like it, but one calls it "kind of messy": three heroes at once. What wins in our ads is one huge face and one promise, "level 1 to MAX".
- 45+ icon ideas were tried with the old cast. A fresh idea needs a fresh hero: **Kitsune with nine tails and blue fire** as the only one on the icon, once she is really in the game. Then rounds of ten again.
- Claude judges are a filter, not kids. Roblox's thumbnail test decides; leave the set until 3 January 2027.

## A target for every stat
Today (Creator Hub, 28 Dec): 7 visits, 0 new players, no numbers at all. Nobody can judge a stat before real players come.
| Stat | Usual in big games | Our target | Exceptional | What moves it |
|---|---|---|---|---|
| Plays per 100 times shown on Home | Roblox shows our benchmark | above the benchmark | top 10% | icon, thumbnails, name |
| Left in the first 60 seconds | same | under 25% | under 15% | loading time, first tower in 20 s |
| Still there after 5 minutes | about 45% is our own rule | 45% | 60% | first win, first chest |
| Finished the first match | none found | 60% | 75% | wave length, skip, speed |
| Back the next day (D1) | 10.3% | 12% | 22% (top 1%) | daily goals, a chest that is nearly full |
| Back after 7 days (D7) | 1.6% | 3% | 9% (top 1%) | new tower every two weeks, levels |
| Back after 30 days (D30) | 0.5% | 1% | 2% | updates, trading later |
| Minutes per visit | 9.8 | 15 | 16.6 (top 5%) | "one more match", bosses |
| Days with a friend | Roblox shows it | above the benchmark | top 10% | party, shared bosses, invite |
| Buyers a day | 0.8% (our sim's average case) | 1% | 1.7% | offer after the first win, never before |
| Thumbs up | none found | 85% | 92% | fair prices, no lag |
| Frames a second, cheap phone | - | 55+ in a late fight | 60 | our own report "Fps" |
| Memory, late fight | - | not measured on a phone | - | our own report "Memory MB" |
| Crashes | Roblox shows it | under 2% | under 1% | memory |

- D1, D7, D30 and minutes: GameAnalytics 2026, big Roblox games (`Brain/Knowledge/K02`). Targets and the first-match, crash and thumbs lines are our own choice, no source.
- What Roblox's Home looks at most (create.roblox.com/docs/discovery, updated 18 Dec 2026): play-through rate, leaving after a first short play (counts against you), days played and minutes per player (at most 60 a day count). After that: days with friends, qualified plays, spending. Players who first came from an ad don't count there.
- For 300,000 Robux a month our own sim wants about 3,400 new players a day at average numbers, about 1,300 at strong ones. So coming back is worth more than any ad.

### Order
1. Publish the fps report. 2. Friend match and one real purchase. 3. A small ad test for the first real players. 4. After about 200 new players read the table weekly and repair the **worst line first**, one change at a time. 5. The four towers are the reason to come back.
