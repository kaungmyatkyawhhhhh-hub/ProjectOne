# B. How Toilet Tower Defense (TTD) is built

Read on 23 Dec 2026. Game by Telanthric Development, opened 17 Jun 2023.

**Labels**
- **SOURCE** = written on a page. The code in [ ] is the page, listed at the end.
- **SAW** = seen by me in a frame of a real match on a new account (19 Nov 2026) [V].
- **EXCERPT** = only seen in a search result. The site blocked us, so the page was not read.
- **INFERRED** = my own reading.

**How far to trust it:** I did not play the game. Most numbers come from the fan wiki [F] and Bloxodes [B]. Fan wikis contain mistakes and old text. Where two pages disagree, I say so.

---

## 0. Is the owner right?

Claim: "TTD does not have a separate map for each boss."

**Yes for the main game today. But TTD started out glued like ours, and events are still partly glued.**

| When | Map and boss | Label |
|---|---|---|
| Jun to Sep 2023 | **Glued.** One map = one difficulty = one final boss. Toilet City = Easy, Desert = the old Hard, Cameraman HQ = Insane, Toilet HQ = Nightmare | SOURCE [F-City, F-Desert, F-CamHQ, F-HQ] |
| 15 Sep 2023 (Episode 62) | **Unglued.** Pick any map, then vote the difficulty. The enemies of each difficulty stayed the same | SOURCE [T62] |
| Aug 2024 to Nov 2026 | One piece still glued: Abysmal mode lived only on The Void (plus some event maps and raids) | SOURCE [F-Void, F-Clone] |
| 11 Nov 2026 | **Unglued too.** Abysmal can be played on any map. The Void was removed | SOURCE [F-Clone] |
| 21 Nov 2026 | The new hardest mode, Astro, came out on "all casual maps", with no map of its own | SOURCE [F-Astro] |
| Dec 2026 | **Events:** one special map with its own bosses, but four difficulties and seven listed bosses (four new, three shared) on that one map | SOURCE [F-Gift] |

So TTD had our problem, and fixed it three months after launch.

## 1. The structure in one picture

```
LOBBY: walk to a map's billboard, stand on one of its pads (max 5 players)
   |
   v
MAP = only the place: path shape, length, room for units, look
   |
   v
VOTE inside the match: Easy / Medium / Hard / Nightmare / Abysmal / Astro
   |
   v
DIFFICULTY = the real level. It sets waves, enemies, bosses, coins
   |
   v
SHARED ENEMY POOL (129 enemies and bosses). Health goes up by wave number
   |
   v
COINS (from the difficulty, not the map)
   |
   v
CRATES -> random UNIT -> trade -> harder difficulty
```

Three separate lists: **maps**, **difficulties** (wave list + final boss), **units**. They only meet inside a match.

## 2. Maps

### 2a. The normal maps: any map, any core difficulty
| Map | Added | Path and feel | Old fixed difficulty (before 15 Sep 2023) | Now |
|---|---|---|---|---|
| Toilet City | 17 Jun 2023 | 1 path, open, very long, good spots. Easiest | Easy, 50 coins | Any |
| Desert | 18 Jul 2023 | 1 path, open, long, buildings round it | Old Hard (now Medium), 200 coins | Any |
| Cameraman HQ | 23 Jul 2023 | 1 path, closed in, longer than Toilet HQ, worse spots | Insane (now Hard), 400 coins | Any (see conflict) |
| Toilet HQ | 1 Aug 2023 | 1 path, closed in, short, best spots | Nightmare, 600 coins | Any |
| Palm Paradise | 15 Sep 2023 | **2 spawns**, biggest, sand island where you cannot build | None: it launched together with voting | Any |
| Toilet Lab | 22 Dec 2023 | **2 paths**, long, starts outside and enters a lab. Hardest normal map | None | Any |

SOURCE: dates [F-Maps]; design [F-City, F-Desert, F-CamHQ, F-HQ, F-Palm, F-Lab, B-maps].
"1 path" for the first four is INFERRED: Palm Paradise's page contrasts itself with "other maps with 1 path".

- **Six normal maps in 3.5 years.** No permanent normal map since Dec 2023 was found. INFERRED from the map history.
- TTD **redraws** old maps instead. Toilet HQ had 3 designs, Cameraman HQ is on its 3rd. Many were reworked on 11 Nov 2026. SOURCE [F-HQ, F-CamHQ, F-Clone].
- Conflict: the Cameraman HQ page says "not Abysmal". The later 11 Nov 2026 notes say Abysmal works on any map. The later one is more likely right.
- Conflict: Palm Paradise was removed in May 2025 [F-Palm]. Its billboard is in the lobby again on 19 Nov 2026 (SAW).

### 2b. Maps tied to one mode
| Map | Mode | Waves | Reward |
|---|---|---|---|
| Toilet Fortress | Endless | No end | Coins, Endless rank XP; top 100 get a unit and gems |
| Apocalypse City | Ranked PvP | Until someone loses (INFERRED) | Ranked Coins |
| Toilet City and Desert (reused) | Raids | Easy raid = Hard difficulty. Hard raid = Abysmal | Raid Tickets, coins, gems, shards |
| Thanksgiving Table (was Time Factory) | Speed Run | Not found | 1 Speed Run Crate if under 10 minutes |

SOURCE [B-maps, F-Endless, F-Raids, F-Speed].

### 2c. Event maps: the exceptions
| Map | Event | Waves | Reward | Own boss? |
|---|---|---|---|---|
| **Gift Factory** | Christmas 2026 (live now) | Bosses listed at 20, 30, 40, 50 | Easy 100 Presents + 100 coins. Medium 200 + 250. Hard 350 + 500. Nightmare 600 + 750 | Yes, see section 4 |
| Thanksgiving Table | Thanksgiving 2024, back Nov 2026 with 4 difficulties | Not found | 60 Turkeys (2024) | 2026 event added Turkey Man, Giant Turkey 2.0, Turkey Boss. That they sit on this map is INFERRED |
| Turkey Town | Thanksgiving 2023, now in Legacy | 50 | 800 coins, Turkey Crate | Giant Turkey Toilet. 3 lanes |
| Pumpkin Patch | Halloween 2023 | 50 | 200 Candy, 800 coins | Mutant Pumpkin Toilet. 2 lanes |
| Graveyard | Halloween 2023 | 50 | Same mode as Pumpkin Patch | Same boss: **one boss, two maps**. 2 lanes |
| North Pole | Christmas 2023, now in Legacy | Not found | 200 Presents, 2,000 XP | Frost Skeleton Toilet. 2 spawns |
| Egg Island | Easter 2024 | 60 | 250 Eggs, 800 coins | Rabid Rabbit Toilet |
| Time Factory | Clock event 2024, back twice | 50 | 600 coins, later 200 | Magnet Titan Toilet (also in Drill Forest) |
| Sand Isles | Summer 2024 | 50 | 1,000 coins, Coconut Crate | Evil Toilet Crab. 4 starts |
| Drill World / Drill Forest | Drill event 2024 | Boss every 10 waves in Forest | 50 / 100 Drills | Forest: Magnet Titan |
| Halloween Graveyard | Halloween 2024 | To 50 | 300 Candy, 500 XP | The Grim Reaper is the Halloween boss (map INFERRED) |
| Santa's Workshop | Christmas 2024 | Not found | 100 or 200 Candy Canes | Krampus Toilet. Freezes random units every 5 waves on Hard |
| Dice World | RNG event 2024, removed Nov 2026 | Not found | 400 Dice | **Reused** Nightmare's Giant Smooth Toilet |
| Tech City | Tech event Jan 2025 | Not found | 50 or 100 Batteries | Computer Toilet (map INFERRED) |
| Green Light | Jan 2025 | Not found | 1,000 coins, Octopus Crate per 3 matches | Rule twist: moving on red sells a unit |
| Hearts Garden | Valentines 2025 | 50 (EXCERPT) | 1,000 coins, 200 Hearts | Not found |
| Mount Fuji | Japan, Mar 2025 | By difficulty | 75 Flowers Hard, 150 Nightmare | None found |
| Chaos Mode | Apr 2025 | 30 Easy, 60 Hard | 1 or 3 Chaotic Crates | Random events. Easy ends on Boss Toilet 2.0 (EXCERPT) |
| Frozen Clocklands | May 2025 | Not found | 200 coins, shards, crate | Not found |
| Wastelands | May 2025 | 50 (EXCERPT) | Shards, crate | Shared pool: Boss Toilet, Giant Smooth, Astro types (EXCERPT) |
| Ruined City | Jun 2025 | Not found | Shards, Ruined Crate | Not found |

Also named but no details found: Crossroads (Roblox Classic event), Carnival Chaos, Steampunk, Coconut Retreat, Tiki Tour.
SOURCE [B-maps, B-enemies, F-log, F-Gift, F-Thanks, F-Time, F-Sand, F-Santa, F-Chaos, F-Smooth, F-Halloween].

**How many maps?** Bloxodes says 30: 8 permanent, 10 event, 12 removed. It misses at least Gift Factory and Sand Isles, so the true total ever made is above 30 (INFERRED).

### 2d. How a map is picked (SAW, new account)
1. A big billboard shows each map's name and picture. A red arrow trail leads a new player there.
2. In front of the map: **several pads for the same map**, each marked "0/5". Toilet City had 4 in view.
3. Stand on one. A card shows the map name, "Starting in 19", a green Start button and "Players 1/5".
4. After loading, **the difficulty vote happens inside the match**, with a 5-second count.
5. So: **map first, by walking. Difficulty second, by voting.** Two separate choices.

## 3. Difficulties: the real levels
| Difficulty | Waves | Final boss (health) | Coins | Clan coins | Card says bring |
|---|---|---|---|---|---|
| Easy | 20 | Boss Toilet (38,500) | 50 | 3 | Starter units |
| Medium | 30 | Boss Toilet 2.0 (214,000) | 200 | 5 | Rare+ |
| Hard | 50 | Boss Toilet 3.0 (835,000) | 400 | 10 | Epic+ |
| Nightmare | 50 | Giant Smooth Toilet (2,505,000) | 600 | 25 | Legendary+ |
| Abysmal | 60 | Astro Duchess Toilet (49,250,000) | 1,000 | 50 | Mythic+ |
| Astro (new 21 Nov 2026) | 60 | Demolisher Astro Toilet (not found) | 1,500 | Not found | Godly+ |

SOURCE [F-Easy, F-Medium, F-Hard, F-Night, F-Void, F-Astro, F-Boss]. Waves, coins and "bring" for the first four: also SAW on the vote cards.
Abysmal's 60 waves and boss were read on The Void's page. INFERRED that they moved over unchanged in Nov 2026.
The Easy page also gives 28,000 health for its boss. The boss's own page says 38,500.

**The vote card is the map-select screen we should study.** Each card has: colour, **the final boss's face**, name, number of waves, win reward, Vote button, what rarity to bring (SAW). The boss is shown on the *difficulty*, never on the map.

### Example: every wave of Easy
| Wave | Enemies | Wave | Enemies |
|---|---|---|---|
| 1 | 10 Small | 11 | 10 DJ |
| 2 | 20 Small | 12 | 20 DJ |
| 3 | 10 Normal | 13 | 10 Small, 10 Normal |
| 4 | 20 Normal | 14 | 10 Normal, 10 Spider |
| 5 | 10 Spider | 15 | 10 Spider, 10 Police |
| 6 | 20 Spider | 16 | 10 Police, 10 Assassin |
| 7 | 10 Police | 17 | 10 Assassin, 10 DJ, 1 Large |
| 8 | 20 Police | 18 | 10 Assassin, 10 DJ, 2 Large |
| 9 | 10 Assassin | 19 | 10 Assassin, 15 DJ, 2 Glasses |
| 10 | 20 Assassin | 20 | 4 each of five types, 2 Large, **1 Boss Toilet** |

SOURCE [F-Easy]. Only **9 enemy types** make the whole first difficulty. The pattern is: meet a new one, meet double, then mix two.

### Other difficulties, key waves
- **Nightmare:** 5 Boss Toilet, 6 Mutant, 10 Flying Buzzsaw + 3 Boss Toilets, 35 Boss 3.0, 40 Boss 4.0, 47 Glitch, 48 Jetpack Mutant, 49 Quad Rocket Mutant, 50 Giant Smooth plus 13 other big ones. SOURCE [B-night, F-NWave]. Waves 26 to 45 are mostly blank on the wiki.
- **Astro:** 10 Destructor, 20 Juggernaut, 30 Obliterator, 40 Elite Duchess, 50 Upgraded Duchess, 55 Annihilator, 60 Demolisher. SOURCE [F-Astro].
- **Abysmal:** a boss every 10 waves, six in total (EXCERPT).

**Evil wave:** about 1 in 1,000 chance on any wave, any mode except Endless. Win it for 1,000 coins. SOURCE [F-Evil].

## 4. Bosses and enemies

**There is one shared pool.** Bloxodes counts 129: 86 enemies and the rest bosses. Its boss list did not load, so boss data here comes from the fan wiki.

### Three ways one boss is used again
**1. Last level's boss becomes this level's early enemy.** SOURCE [F-Boss]:

| | Easy | Medium | Hard | Nightmare |
|---|---|---|---|---|
| Boss Toilet first appears | Wave 20 (final boss) | Wave 15 | Wave 10 | Wave 5 |
| Boss Toilet 3.0 first appears | - | - | Wave 50 (final boss) | Wave 35 |

**2. Health follows the wave number, not the map.**
- Boss Toilet = 10,000 + 1,500 for each wave after the first. SOURCE [F-Boss].
- It has 38,500 on wave 20 in both Easy and Medium. Same boss, same wave, same health.
- Boss Toilet 3.0 goes up 15,000 a wave: 610,000 on wave 35, 835,000 on wave 50. INFERRED from the listed numbers, which fit [F-Boss3].
- Endless multiplies on top: Giant Smooth has 2.5 million in Nightmare, about 7 to 10 million on Endless wave 50.

**3. Same body, stronger version.**

| Version | Final boss of | What is new |
|---|---|---|
| Boss Toilet | Easy | Nothing. Very slow, no stun, lots of health. 250 damage to the base, so a new player can survive one leak |
| 2.0 | Medium | Lasers stun 2 units at once |
| 3.0 | Hard | Lasers stun 6 units |
| 4.0 | None (Nightmare wave 40) | Flies, 4 lasers, 5-second stuns |
| Helmet 4.0 | None (Endless) | Not found |

SOURCE [F-Boss, F-Boss3, B-enemies, F-Endless]. **Bosses differ by one ability each, mostly stuns.**

### Bosses on many maps, bosses on one map
| Type | Who | Where |
|---|---|---|
| **On every normal map** | Boss Toilet 1 to 4, Giant Smooth, the Duchess and Astro family | Come with the difficulty |
| **Started on one event map, joined Endless later** | Frost Skeleton (wave 60), Giant Turkey (70), Broken Heart (90), Mutant Pumpkin (110), Rabid Rabbit (130) | Event map, then Endless |
| **On two event maps** | Magnet Titan, Mutant Pumpkin | Time Factory + Drill Forest; Pumpkin Patch + Graveyard |
| **Only one map found** | Skibidi Krampus, Santa Boss, Caroler Trio, Jetpack Trio (Gift Factory); Krampus Toilet (Santa's Workshop); Evil Toilet Crab (Sand Isles) | One event |

SOURCE [F-Endless, F-Gift, B-enemies]. INFERRED: **an event boss is made for one map, then reused in Endless, so the work is not wasted.**

### Gift Factory shows how a 2026 event mixes both
| Difficulty | Boss waves | New for the event? |
|---|---|---|
| Easy | 20: Santa Boss Toilet | New |
| Medium | 30: Caroler Trio | New |
| Hard | 30: Destructor Astro. 40: Christmas Jetpack Trio | Shared + new |
| Nightmare | 44: Secutor Astro. 50: Giant Astro Spider + Skibidi Krampus | Shared + new |

SOURCE [F-Gift]. **One new map, four new bosses, four levels.** Not four maps.

### Endless boss order
10 Large Glasses, 20 Mutant 2.0, 30 Flying Dual Buzzsaw, 40 Glitch, 50 Giant Smooth, 60 Frost Skeleton, 70 Giant Turkey, 80 Dual Cargo, 90 Broken Heart, 100 DJ 2.0, 110 Mutant Pumpkin, 120 Astro Toilet, 130 Rabid Rabbit, 140 Secutor, 150 Juggernaut, 160 Carrier, 170 Astro Duchess, 180 Mothership (about 12 billion health), 190 Upgraded Duchess. SOURCE [F-Endless].

### What enemies can do
Stun units (most of them), fly, leave the path, turn invisible, spawn helpers, carry other enemies, burn, freeze, move your units, or be immune to one unit family. SOURCE [B-enemies, B].

## 5. Modes in 2026
| Mode | Map | What it gives | Note |
|---|---|---|---|
| Normal, 6 difficulties | Any of the 6 normal maps | Coins, clan coins | The core |
| Endless | Toilet Fortress | Rank XP; unit + gems for top 100 | 2x speed to host at rank 10, 3x at rank 16 |
| Ranked PvP | Apocalypse City | Ranked Coins for Gladiator crates | Ranks up to Heavenly |
| Raids (since May 2025) | Toilet City, Desert | Tickets, even if you lose | 3 runs per 6 hours. 99 Robux refills |
| Speed Run | Thanksgiving Table | Crate if under 10 minutes | **Game picks your 5 units**, new set each week |
| Christmas 2026 | Gift Factory | Presents for event crates | 5 Dec to about 1 Jan |
| Legacy (since 2 May 2026) | Old 2023 maps and lobby | Own units | **Separate save.** Runs 2023 events again |
| Grow a Toilet | Own world | Farm tokens | Not tower defense |
| Clans | - | Strength, quests | Starts at 10 members |

SOURCE [B, B-clans, F-Raids, F-Endless, F-Speed, F-Legacy, F-events, F-Gift]. The Lobby page also lists Chaos in the Nov 2026 lobby. The Maps page lists it as unavailable.

## 6. The lobby
- Up to 30 players in a server. SOURCE [F].
- **Middle:** an open city plaza with map billboards around it (SAW). Six old maps, plus a wing for Raids, Chaos and Speed Run. SOURCE [F-Lobby].
- **Also there:** summon building, AFK farm, Trading Plaza door, Legacy portal, event area, leaderboards for wins and speed runs, Christmas tree with quest gifts, quest characters. SOURCE [F-Lobby, B-elf]; leaderboards SAW.
- **Buttons:** Units, Shop, Trading on the left; Clans, Traits bottom left; Teleports, Quests, Codes, Update Log on top; Season Pass on the right (SAW, Nov 2026).
- **Going into a match:** pads for 5, 20-second count (19 seen after about a second), Start to skip it (SAW).
- Match, AFK area and Trading Plaza are **separate places** in the same game. SOURCE [F].
- **Lobby history:** simple plaza (2023), huge sci-fi city (2024), steampunk (Jun 2025), then back to the simple first lobby (11 Nov 2026) to cut lag. SOURCE [F-Lobby]. INFERRED: bigger lobbies were a mistake they undid.
- Units on show on stands: not found.

## 7. Units and crates

**Does beating a boss or map give you a unit? Almost never.** None of the unit pages I read lists a unit won straight from a boss. What beating things gives:

| Beat this | Get |
|---|---|
| Any difficulty | Coins, then a random crate |
| Speed Run under 10 min | 1 random crate |
| Event map | Event money or a random crate |
| Astro, 10 wins | A mount to ride, not a unit |
| Astro after Episode 83, first 100,000 players | One free Speaker Scientist Crate |
| Endless top 100 | One named unit (Sinister Titan Clockman) |
| First Nightmare win (removed) | Used to give an Exclusive Scientist Crate. Removed partly because of alt accounts |

SOURCE [F-Astro, F-Endless, F-Night, F-Speed, B-crates, R].

**But bosses do become units.** Boss Toilet is a Godly unit: 0.1% from a 500-coin crate (crate removed 21 Nov 2026). It costs 1,000 to place and has 4 levels, and each level looks like the next boss version. SOURCE [F-BossUnit, F-80, B-crates]. So players like owning a boss, but TTD sells it by luck. **"Beat a legend, then own it" was not found in TTD. It is our own hook.**

### Ways to get units
Crates with coins, crates with gems or Robux, event crates, raid crates, PvP crates, trading, marketplace, auctions (new Nov 2026), season and event passes, quests, daily and playtime gifts, codes. SOURCE [B, B-units, B-crates, F-80, F-Rebal].

### Coin crates
| Crate | Price | Odds |
|---|---|---|
| Basic | 100, or 900 for 10 | Basic 49.89%, Uncommon 30%, Rare 15%, Epic 4%, Legendary 1%, Mythic 0.1%, Godly 0.01%, Ultimate 0.0001% |
| Mythic | 1,200, or 10,800 for 10 | Rare 49.45%, Epic 39.45%, Legendary 9.45%, Mythic 1.5%, Godly 0.15% |
| Noob Toilet | 250 | Not listed |
| Godly (new 21 Nov 2026) | 500 | Not found |
| Raid | 25 tickets [B] or 100 [F] | 50 / 45 / 4.9 / 0.1% |

- Units on sale change about every hour. SOURCE [B-sum].
- Gem crates: mostly 200 to 500 gems. Top unit 0.01% to 1%. SOURCE [B-crates].
- INFERRED: a Mythic at 0.1% is about 1,000 basic crates on average, or 100,000 coins. That is about 167 Nightmare wins.

### Rarities and limits
- 459 units: Basic 4, Uncommon 11, Rare 21, Epic 42, Legendary 66, Mythic 88, Godly 54, Exclusive 137, Ultimate 25, Celestial 11. SOURCE [B-units].
- **5 unit slots** in the bar (SAW). Speed Run sets also have 5.
- **15 units placed at most** when alone: the counter shows 1/15 (SAW). With more players: not found.
- Upgrades are paid with match money. Speakerman has 3 levels, Boss Toilet 4, Titan Cinemaman 6. SOURCE [F-Speaker, F-BossUnit, F-Cinema].
- Extras that make units different: shiny (1%), traits, evolutions. SOURCE [B-sum, F-log].

## 8. A brand-new player's path
| Step | Time | Label |
|---|---|---|
| Join with a free Camerawoman or Speakerman, 0 coins, 0 gems | 0:00 | SOURCE [F-log, F-Speaker] + SAW |
| Red arrow to Toilet City, stand on a pad | 0:40 to 0:45 | SAW (edited video) |
| Vote Easy. **All four cards already had a Vote button** | 0:46 | SAW |
| First unit placed | 0:52 | SAW |
| Win Easy | **11:43** on the match clock | SAW |
| Reward: 50 coins. Cheapest crate: 100 | - | SAW + SOURCE |
| First crate | After **2 wins, about 23 minutes** (without codes, gifts or Robux) | INFERRED |

- **No lock on maps or difficulties was found.** The gate is soft: "Legendary+ recommended".
- Levels were added on 28 Nov 2026. What they unlock: not found.
- The match starts with $300 [N] (the new player had $220 left after an $80 unit, SAW). Astro starts with $500.

## 9. Coins per minute
Alone, no boosts. Coins per minute are my division (INFERRED).

| Difficulty | Coins | Minutes | Coins per minute |
|---|---|---|---|
| Easy, new player | 50 | 11.7 (SAW) | 4 |
| Easy, good units, waves skipped | 50 | 7 [F-Easy] | 7 |
| Medium, fastest | 200 | 9 to 10 [F-Medium] | 20 to 22 |
| Hard, fast run | 400 | 12.8 to 14.5 [F-Hard] | 28 to 31 |
| Nightmare | 600 | Not found | - |
| Abysmal | 1,000 | 20 [F-Void] | 50 |
| Astro | 1,500 | 30 [F-Astro] | 50 |

- **The map does not change the coins.** So farmers choose the map that makes a win easiest. The wiki recommends Toilet City (longest path) and Toilet HQ (best spots) again and again. SOURCE [F-Night, F-Astro].
- INFERRED weak point: with equal pay, the other four maps give little reason to visit.
- Friends: 1 friend +20%, 2 +40%, 3 or 4 +50%. SOURCE [F-Maps].
- Double Coins pass: 79 Robux. 2x match speed: 299 Robux. SOURCE [B].
- AFK farm: 60 coins an hour in Mar 2024 [N]. Since 21 Nov 2026 it pays more the harder the mode you have beaten [F-80].

## 10. What players say
Thin evidence: a few fan-forum threads and the comments on one video. **Reddit was not reached.** These are opinions, mostly from fans.

**What they disliked**
- A strong paid unit in nearly every update (Aug 2024, Aug 2025). SOURCE [P1, P3]
- "Trading simulator", with new random crates every update (Mar 2025). SOURCE [P2]
- Updates no longer fit the Skibidi theme (Aug 2025). SOURCE [P1]
- Units badly balanced, new ones far stronger (Aug 2025). SOURCE [P1]
- Lag and crashes, worst on phones (Aug 2025). SOURCE [P1]
- **On reused bosses:** one 2024 poster called Abysmal the worst update. He liked the map, but it had no new enemies and only reused bosses. SOURCE [P3]
- Too slow: the new-account player called it the slowest game he had seen and was let down by 50 coins (Nov 2026). SOURCE [K]. Speed options came nine days later.

**What they liked**
- The 2023 Halloween and Christmas updates: simple looks, but fun (Aug 2025). SOURCE [P1]
- Endless: praised by one poster for a new map, called a cash grab by another (Aug 2024). SOURCE [P3]
- The return: of 40 comments read on a 23 Nov 2026 comeback video, many are happy or nostalgic, many are about unit value. **None mentions maps, bosses or waves.** READ [Y]

**"All the maps are the same":** I found nobody saying this. That does not prove nobody thinks it.

### Fall and return
| Month | Average players | Peak |
|---|---|---|
| Dec 2025 | 4.4K | - |
| Feb 2026 | 2.8K | - |
| May 2026 (Legacy) | 11.7K | 15K [S], 39K (EXCERPT) or 40K [F-Legacy] |
| Sep 2026 | 3.5K | 6.3K |
| Oct 2026 | 4K | 7.8K |
| **Nov 2026** | **22.3K** | 107.6K |
| Last 30 days to 23 Dec | 56.9K | 188.1K [S] or 195K [R] |

SOURCE [S]. Playing now: 34.3K.

**Why it fell:** copyright takedown 22 Sep to 9 Oct 2023; the trend faded; complaints above; then updates stopped after 30 Aug 2025. SOURCE for events [F]; cause INFERRED.

**Why it came back:** dates line up with rebalance and codes (6 Nov), old lobby and reworked old maps (11 Nov), then an update every week plus live "Admin Abuse" shows. Cause INFERRED. **It did not come back because of new normal maps: there were none.** Same maps, new difficulty, new enemies, new units.

Warning: average players fell 10% to 29% in the two days after the 19 and 20 Dec updates. SOURCE [S].

## 11. What changed in 2026
| Date | Change |
|---|---|
| 2 May | Legacy: 2023 lobby and maps, separate save. Was meant to be the last update |
| 6 to 7 Nov | Almost every unit rebalanced. Codes back. PC keys, mobile fixes |
| 11 Nov | First lobby returns. Many maps reworked. **Abysmal on any map. The Void and Dice World removed** |
| 14 Nov | Thanksgiving: one map, 4 difficulties |
| 21 Nov | Episode 80: **Astro mode**, Godly Crate, auctions, better AFK farm, damage shown on the board |
| 28 Nov | Episode 81: levels, 1.5x and 2x speed, new Astro wave-55 boss |
| 5 Dec | Christmas: Gift Factory, 4 difficulties, 100-tier pass |
| 12 Dec | Episode 82: Christmas quests, one new unit |
| 19 Dec | Episode 83: eight new units, Speaker Scientist Crate |

SOURCE [F-Legacy, F-Rebal, F-Clone, F-Thanks, F-80, F-81, F-Xmas, F-82, F-83, X].

## 12. What this means for our game (all INFERRED)
1. **Cut the glue in the same place.** Map = path and look. Difficulty = wave list, bosses, reward. Enemies = one shared pool.
2. **Put the boss's face on the difficulty card,** as TTD does. Players still choose "which boss", without a map for each.
3. **Reuse beaten bosses.** The Easy boss comes early on Medium, and still earlier on Hard. One boss, many uses.
4. **One health rule:** start health + a fixed amount per wave.
5. **Start small.** TTD opened with 1 map. It had 5 when it added voting.
6. **Our one real difference:** TTD does not give you the boss for beating it. If each difficulty ends on its own legend, "beat it, own it" still works with shared maps.
7. **Avoid their weak points:** 23 minutes to the first crate, maps with no difference in reward, bosses that all stun.
8. **Risk of ungluing:** a legend may feel less special without a home. TTD's answer for events is one special map with four bosses on four difficulties. We could do the same for a chapter of legends.

## 13. What I could not find
- Full wave lists for Medium, Hard, Abysmal, Astro, and half of Nightmare.
- Bloxodes' boss list (it did not load). Health of the Astro final boss.
- Nightmare match time. Godly Crate odds. What Levels unlock. Unit cap with 2 to 5 players.
- What happens when a difficulty vote is a tie.
- Reddit opinions. Pro Game Guides' map list: that site blocked us, so I did not read it.
- Sportskeeda did not open. Its facts are marked EXCERPT.

## Sources (all read 23 Dec 2026)
Fan wiki pages have no visible date. Base address [F]: https://toilet-tower-defense-game.fandom.com/wiki/

| Code | Page |
|---|---|
| F | Toilet_Tower_Defense |
| F-Maps, F-Lobby, F-log, F-events | Maps, Lobby, Update_Log, Events |
| F-City, F-Desert, F-CamHQ, F-HQ, F-Palm, F-Lab | Toilet_City, Desert, Cameraman_HQ, Toilet_HQ, Palm_Paradise, Toilet_Lab |
| F-Easy, F-Medium, F-Hard, F-Night, F-NWave | Easy_Mode, Medium_Mode, Hard_Mode, Nightmare_Mode, Nightmare_Mode/Wave_Structure |
| F-Void, F-Halloween, F-Astro, F-Endless | Abysmal_Mode_(The_Void), Abysmal_Mode_(Halloween_Event), Astro_Mode, Endless_Mode |
| F-Raids, F-Speed, F-Chaos, F-Evil | Raids, Speed_Run_Mode, Chaos_Mode, Evil_Wave |
| F-Gift, F-Time, F-Sand, F-Santa | Gift_Factory, Time_Factory, Sand_Isles, Santa's_Workshop |
| F-Boss, F-Boss3, F-Smooth, F-BossUnit | Boss_Toilet, Boss_Toilet_3.0, Giant_Smooth_Toilet, Boss_Toilet_(Unit) |
| F-Speaker, F-Cinema | Speakerman, Titan_Cinemaman |
| F-Legacy, F-Rebal, F-Clone, F-Thanks | Legacy_Update, Rebalancing_Update, Clone_Crate_Update, Thanksgiving_Event_2026 |
| F-80, F-81, F-82, F-83, F-Xmas | Episode_80_Update to Episode_83_Update, Christmas_Event_2026 |

## The lobby's map selection, frame by frame (24 Dec 2026)

Seen in the YouTube videos icNEaSKaejc and Q0ZPiIYiUPA.

- No gates at all. Every map has one huge, slightly tilted picture sign high on a building, its name in big letters on the picture.
- In front of it a low solid wall with stepped blocks at the ends.
- Before the wall a straight row of four big square pads, flat on the pavement: white outer line, dark plate, a green bar on each side.
- Over every pad: the map's name and 0/5.
- A street runs along the rows. Red 3D arrows lead a new player from the start to a pad.
- On a pad: a panel with the place, "Starting in 17", START and Players 1/5.
- The only ring that looks like a portal is a real teleport.

What we took: sign, wall, straight row, name over each spot, arrows. What is ours: the look (thatch, red tiles, snow), the coloured strip and path per map, spots that lean 10 degrees towards the start.


| Code | Page | Date |
|---|---|---|
| B | https://bloxodes.com/wiki/toilet-tower-defense | 16 Dec 2026 |
| B-maps, B-enemies, B-units, B-crates | same address + /maps, /enemies, /units, /crates | Dec 2026 (INFERRED) |
| B-night | https://bloxodes.com/articles/toilet-tower-defense-nightmare-mode | 25 Nov 2026 |
| B-sum | https://bloxodes.com/articles/toilet-tower-defense-summoning | 26 Nov 2026 |
| B-clans | https://bloxodes.com/articles/toilet-tower-defense-clans-guide | 25 Nov 2026 |
| B-elf | https://bloxodes.com/articles/toilet-tower-defense-elf-camerawoman-quests | 15 Dec 2026 |
| S | https://bloxodes.com/stats/games/toilet-tower-defense-4778845442 | live, 23 Dec 2026 |
| R | https://rowatcher.com/games/4778845442 | 22 Dec 2026 |
| T62 | https://tryhardguides.com/toilet-tower-defense-ep-62-update-log/ | 15 Sep 2023 |
| N | https://thenerdstash.com/how-to-play-toilet-tower-defense-beginners-guide | 15 Mar 2024, old |
| X | https://rbxscoop.com/toilet-tower-defense/events/ | Dec 2026 |
| V | https://www.youtube.com/watch?v=Q0ZPiIYiUPA (still frames at 0:04, 0:36 to 0:52, 1:37, 2:52, 3:00) | 19 Nov 2026 |
| Y | https://www.youtube.com/watch?v=4X_-sf1wM5A (40 comments) | 23 Nov 2026 |
| K | Our note: NIGHTKEEPERS/2026-12-22 NIGHTKEEPERS - Watch other tower defenses.md, part C | 22 Dec 2026 |
| P1 | https://toilet-tower-defense-game.fandom.com/f/p/4400000000000052652 | 12 Aug 2025 |
| P2 | https://toilet-tower-defense-game.fandom.com/f/p/4400000000000046422 | 12 Mar 2025 |
| P3 | https://toilet-tower-defense-game.fandom.com/f/p/4400000000000037192 | 15 Aug 2024 |

EXCERPT facts came from search results for these Sportskeeda pages: Abysmal mode, Chaos event, Wastelands, Sand Isles, Hearts Garden. The 39K May 2026 peak came from a RoWatcher search result.
