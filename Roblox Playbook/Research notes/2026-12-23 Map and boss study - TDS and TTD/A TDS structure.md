# A. How TDS is built: maps, modes, waves, enemies, bosses

Read on 23 Dec 2026. Game version at that time: v2.24 (18 Dec 2026).

**Labels.** SOURCE = a page says it (link code in brackets). COUNTED = I counted or averaged it myself from the source pages. INFERRED = my conclusion.
Unless another code is given, SOURCE facts come from the official TDS wiki, tds.wiki. It is written by players, so small numbers can be old.

---

## 1. Is the owner right?

**Mostly yes. In the normal game a boss belongs to a DIFFICULTY, not to a map.**

- 66 regular maps share 6 survival difficulties. (COUNTED [M])
- Each difficulty is one wave list with one final boss. (SOURCE [mode pages])
- 65 of the 66 map pages list a reward for all six difficulties. The 66th (The Heights) has an empty reward box. So any map can be played on any difficulty. (COUNTED; "any" is INFERRED from it)
- That gives 66 x 6 = 396 combinations from 66 maps + 6 wave lists.

**But TDS also has "one map + one boss" packages. They sit in separate menus:**

- 3 special maps, each with its own waves, enemies and boss.
- Every event map.
- Story missions: fixed map + fixed waves. But most reuse an old map and an old boss.

So the honest version is: **TDS does not make a map per boss in its main mode. It does so for a few special and event maps.** Our game today is built like a TDS special map, without the main mode under it (INFERRED).

```
                         PLAY
      ___________________|______________________________________
     |              |              |             |              |
  SURVIVAL       HARDCORE        STORY         ARCADE         EVENT
  pick mode      pick mode       pick mission  pick a map     pick the map
     |              |              |             |              |
  6 modes        2 modes        fixed map +   3 special      own map + own
  (6 wave lists, (2 wave lists, fixed waves   maps: own      waves + own
   6 bosses)      1 boss +                    waves, enemies, boss, for a
     |            1 extra)      6 of 8 in     boss            few weeks
  vote 1 of 4       |           chapter 1
  random maps    vote 1 of 4    REUSE old     Trials: 1 wave
     |              |           maps          list, 13 maps
  66 shared      4 shared
  maps           maps
```

---

## 2. Maps

### How many (COUNTED from [M])

| Group | Maps | Used for |
|---|---|---|
| Regular | **66** | all six survival difficulties |
| Hardcore | 4 | Hardcore and Voidcore (1 of them, Wrecked Battlefield, is also regular) |
| Special | 3 | one own mode each |
| Story-only | 2 new + 1 changed copy | story |
| Community (made by players) | 8 | private servers, survival |
| PVP | 7 | PVP |
| Event, all years | 47 | mostly gone |
| Removed for good | 32 | gone |
| Broken by mistake | 7 "Legacy" maps | should be playable, are not |

A fan site says "139 maps". It mixes all groups. [H]

### Map tiers

| Tier | Regular maps | Coins and XP | Average walk time | Range |
|---|---|---|---|---|
| Very Easy | 1 | x0.5 | 84 s | 84 |
| Easy | 19 | x0.85 | 56 s | 38 to 76 |
| Normal | 26 | x1 | 57 s | 40 to 80 |
| Hard | 11 | x1.25 | 52 s | 32 to 72 |
| Insane | 9 | x1.5 | 40 s | 31 to 48 |

- Multipliers: SOURCE [M]. Counts and times: COUNTED. All 66 maps: average 54 s, shortest 31 s, longest 84 s.
- "Walk time" is the length the wiki gives for each path. It does not say which enemy was timed.
- The bonus for Hard and Insane starts only **after you have beaten that map once**. (SOURCE [M])
- **A hard map means: shorter path, or more paths at once. It does not mean stronger enemies.** (INFERRED from the numbers.) The fan site says hard maps have longer paths [H]. The measured times say the opposite.

### How a map is picked (public game)

| Step | What happens | Source |
|---|---|---|
| 1 | You choose the **difficulty** first, by menu or elevator | [EL] |
| 2 | You choose party size, 1 to 4 (Hardcore 1 to 3) | [MM], [EL] |
| 3 | You land in a small waiting island with **4 random maps** on boards | [SI] |
| 4 | Everybody votes for one | [SI] |
| 5 | **Veto** button: if enough players press it, all four maps are replaced | [SI] |
| 6 | **Ready** button: starts at once | [SI] |
| 7 | Paying VIP players can put a map of their choice on the board | [SI], [V1.5] |

- Voting came on 21 Nov 2022 with 3 maps, soon 4. Before that, only four fixed maps a day were offered. (SOURCE [V1.5])
- Private server: free map choice, unlimited vetoes, a 25 s timer after each. (SOURCE [SI])
- Until 31 July 2026 elevators worked the other way: the map was on the elevator and players voted the difficulty inside. Now it is difficulty first, map second, everywhere. (SOURCE [EL], [V2.4])
- **Not found:** how long the vote lasts in a public game, how many votes a veto needs.

### What differs between maps

| Thing | How common | Source |
|---|---|---|
| Path length and bends | every map | COUNTED |
| Path crosses itself | very rare (Crossroads, Rocket Arena) | [Crossroads page] |
| Two paths | 7 regular maps | COUNTED |
| Three paths | 2 regular maps | COUNTED |
| Four paths | none in the regular set, only events (Krampus) | [KF] |
| "Cliff" spots for long-range towers: many, few, far away | most maps | map pages |
| Theme and light | every map | map pages |

57 of the 66 maps have one single path (COUNTED).

### Does the map change enemies, HP or reward?

| | Answer |
|---|---|
| Wave list | **No.** Same list on every normal map |
| Enemy HP | **No**, except Gilded Path (Mutation: HP grows as waves go on, +20% reward) |
| Number of enemies | **Yes on 8 maps** with "All Paths": each path gets the full number of enemies, for +10% reward. On Candy Valley (2 paths, no such rule) enemies take turns between paths |
| Enemy look | A few maps: space helmets, diving gear, pirate hats. Looks only |
| Coins and XP | **Yes**, by tier, see above |

All SOURCE [MO], [AP], [Candy Valley page]. Until 5 June 2026 many maps swapped in other enemies ("Enemies Beta"). **TDS removed that** in v2.0.0. (SOURCE [V2.0]) So they moved further towards "one list for all maps". (INFERRED) The Farm Lands page still shows it; probably an old page.

### 16 maps side by side (SOURCE: each map's page on tds.wiki)

Win coins are for Fallen, the fifth difficulty. Same waves, same boss on each row.

| Map | Tier | Paths | Walk time | What makes it special | Fallen win | Added |
|---|---|---|---|---|---|---|
| Summer Castle | Very Easy | 1 | 84 s | beach, longest path | 675 | Jul 2025 |
| Fungi Island | Easy | 1 | 75 s | two mushroom islands | 1,147 | Oct 2020 |
| Grass Isle | Easy | 1 | 49 s | small green island | 1,147 | Oct 2019 |
| Crossroads | Easy | 1 | 48 s | path crosses itself, many cliffs | 1,147 | Aug 2019 |
| Simplicity | Easy (Normal until 4 Dec 2026) | 1 | 45 s | many U-turns close together | 1,147 | Dec 2024 |
| Rocket Arena | Easy | 1 | 64 s | crosses itself, cliffs far away | 1,147 | Jul 2019 |
| Moon Base | Normal | 1 | 80 s | enemies wear space helmets | 1,350 | Jul 2019 |
| Winter Bridges | Normal | 1 | 52 s | islands joined by bridges | 1,350 | Jan 2020 |
| Farm Lands | Normal | 1 | 40 s | farm | 1,350 | Nov 2019 |
| Winter Abyss | Hard | 1 | 70 s | dark, few cliffs, far apart | 1,687 | Oct 2020 |
| Construction Crazy | Hard | 1 | 47 s | very little space | 1,687 | May 2020 |
| Candy Valley | Hard | 2 | 53 / 62 s | enemies take turns between paths | 1,687 | Oct 2019 |
| Dead Ahead | Insane | 1 | 32 s | very short bridge | 2,025 | Aug 2019 |
| Lay By | Insane | 1 | 40 s | dead straight, no bend | 2,025 | May 2021 |
| Mason Arch | Insane | 2 | 45 s | full waves on both paths | 2,227 | Oct 2022 |
| Gilded Path | Insane | 2 | 29 / 32 s | both paths, HP grows | 2,632 | Jul 2022 |

Every pay number is on that map's own page. It is always 1,350 x the tier, plus 10% for both paths and 20% for growing HP.

### New, rebuilt and retired maps (COUNTED from the maps' history lists)

| Year first added | 2019 | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 | 2026 |
|---|---|---|---|---|---|---|---|---|
| Regular maps still in the game | 27 | 9 | 4 | 7 | 4 | 4 | 11 | **0** |

- 2026: no new regular map. New maps went to Hardcore (2), Story (2), events and sandbox.
- **About 40 of the 66 were rebuilt at least once.** Four Seasons most often. TDS repairs old maps more than it adds new ones.
- Retired: 32 listed, most in the two big overhauls (13 Oct 2019 and 29 Oct 2020).
- Tiers are corrected later: 23 regular maps changed tier on one day, 25 Oct 2024.
- Simplicity, the map players farm most, was moved from Normal to Easy on 4 Dec 2026. That cuts its pay by 15%. The reason is not given; my guess is that it was farmed too much (INFERRED).

---

## 3. Modes and difficulties

### Survival: the ladder (SOURCE: mode pages; pay is for a Normal-tier map)

| Mode | Level | Waves | Start cash | Final boss | Boss HP (solo) | Win coins | XP | Listed time |
|---|---|---|---|---|---|---|---|---|
| Easy | 0 | 20 | $500 | Brute | 10,000 | 300 | 50 | 7 min |
| Casual | 0 | 25 | $500 | Grave Digger | 40,000 | 450 | 90 | 10 min |
| Intermediate | 5 | 30 | $500 | Patient Zero | 100,000 | 600 | 120 | 18 min |
| Molten | 15 | 35 | $500 | Molten Warlord | 150,000 | 950 | 185 | 20 min |
| Fallen | 30 | 40 (+2 secret) | $500 | Fallen King | 250,000 | 1,350 | 250 | 25 min |
| Frost | 60 | 40 | $500 | Frost Spirit | 350,000 | 2,000 + 45 gems | 300 | 30 min |

### Above the ladder

| Mode | Level | Waves | Start cash (solo) | Final boss | Boss HP | Win | Listed time |
|---|---|---|---|---|---|---|---|
| Hardcore | 50 | 45 | $900 | Void Reaver | 1,200,000 | 400 gems, 400 XP | 40 min |
| Voidcore | 50 + Hardcore beaten | 50 | $900 | Void Reaver, then Void Caster | 1,200,000 + 650,000 | 700 gems, 1,000 coins | 55 min |
| Challenge Trials | 40 | 40 | $500 | Champion Templar | 400,000 | 945 to 1,300 coins + 1 to 3 trial prizes | not given |

- Group members get +$100 start cash in all modes.
- **Base health:** Fallen page says at most 200. Special maps: 100 or 200. The other mode pages give no number. A Korean wiki also gives 200 for Molten and 100 for Voidcore [N2].
- More players = more enemy HP. Molten and Fallen: +15 / +25 / +40% for 2 / 3 / 4 players. Frost: +30 / +45 / +60%. Easy, Casual and Intermediate list none.

### Mini-bosses and their waves (SOURCE: wave tables, "Boss" tag)

| Mode | Wave: mini-boss |
|---|---|
| Easy | 6 Normal Boss, 12 Necromancer, 16 Slow Boss, **20 Brute** |
| Casual | 7 Normal Boss, 14 Necromancer, 19 Slow Boss, 23 Speedy Boss, **25 Grave Digger** |
| Intermediate | 9 Elite Abnormal, 16 Ghoul, 18 Living Experiment, 20 Speedy Boss, 23 Hidden Boss, 25 Failed Experiment, 28 Giant Boss, **30 Patient Zero** |
| Molten | 7 Elite Abnormal, 16 Molten Golem, 25 Bulwark, 30 Molten Executioner, 32 Molten Summoner, **35 Molten Warlord** |
| Fallen | 9 Fallen Squire, 16 Fallen Giant, 25 Fallen Jester, 30 Fallen Shield, 33 Fallen Angel, 35 Fallen Honor Guard, **40 Fallen King** |
| Frost | 25 Frost Hunter, 28 Frost Ravager, 33 Frost Champion, 35 Jack Frost, 37 Frost Hero, **40 Frost Spirit** |
| Hardcore | 19 Blighted, 26 Mandragora, 30 Void Titan, 33 Void Brute, 40 Vindicator, **45 Void Reaver** (also single Void Keeper 36, Void Swordmaster 43) |

Pattern: a first mini-boss around wave 6 to 9 in the five easier modes, then one every 5 to 8 waves, closer together near the end (INFERRED).

### Can any difficulty be played on any map?

- **Survival: yes** (65 of 66 pages show it, the last page is blank).
- Another site says Frost has its own map pool [B]. The official wiki's map pages list Frost pay on the same maps, so I trust the wiki.
- **Hardcore and Voidcore: no.** They have their own 4 maps. Before 5 June 2026 at least 15 more maps were allowed. (SOURCE [V2.0])

---

## 4. Bosses

### What a boss is tied to

| Boss | Tied to | Maps it appears on |
|---|---|---|
| Brute, Grave Digger, Patient Zero, Molten Warlord, Fallen King, Frost Spirit | a survival difficulty | 66 |
| Void Reaver, Void Caster | Hardcore, Voidcore | 4 |
| Champion Templar | Challenge Trials | 13, a new one every 3 hours |
| **Gunslinger (600,000 HP)** | **one map: Badlands II** | 1 |
| **Wox the Fox (450,000 HP)** | **one map: Pizza Party** | 1 |
| **Nuclear Monster (2,000,000 HP)** | **one map: Polluted Wasteland II** | 1 |
| Krampus | one event map with three stages | 1 |
| Solar Requiem bosses | one event map per night | 1 each |

### The exceptions

| Map | Level | Waves | Paths | Pay | Own enemies (COUNTED) |
|---|---|---|---|---|---|
| Badlands II | 25 | 30 | 3 | 1,400 coins, 250 XP, **Cowboy tower free** | 7 own, 14 from survival |
| Pizza Party | 25 | 40 | 1 | 1,150 coins, 200 XP, **right to buy Warden** | 20 own, 8 from survival |
| Polluted Wasteland II | 50 | 25 | 1, very long (82 s) | 1,450 coins, 312 XP, 125 gems, **right to buy Saboteur** | 22 own, 7 from survival |

- They are never in the map vote. You reach them only through the Arcade part of the Play menu. (SOURCE [MM])
- **Even these reuse enemies.** (COUNTED)
- **Krampus' Revenge** (21 Dec 2023, back since 18 Dec 2026): one map, 3 stages, 20 waves, 4 paths, easy and hard. Own elves plus some snow enemies from earlier. (SOURCE [KF], [V2.24])
- **Solar Requiem** (9 Oct to 20 Nov 2026): 4 nights = 4 maps = 4 bosses, 15 / 20 / 25 / 30 waves, easy and hard. The nights share most of one enemy set. (SOURCE [SR])
- **Story Mode** (31 July 2026): 4 lessons on the tutorial map, then 8 missions:

| Mission | Map | Waves | Boss at the end |
|---|---|---|---|
| Ghost Town | Abandoned City (old) | 6 | Normal Boss |
| Radio Silence | Forest Camp (old) | 8 | Necromancer |
| Off The Rails | U-Turn (old) | 10 | Slow Boss |
| Burning Bridges | Severing Connection (**new**) | 10 | Speedy Boss |
| Derailed | Night Station (old) | 10 | Hidden Boss |
| Rock Bottom | Crystal Cave (old) | 12 | Giant Skeleton |
| Surface Tension | Excavation Point (**new**) | 15 | Brute, 30,000 HP |
| Lights Out | Cyber City (old) | 20 | Grave Digger, 50,000 HP |

**Eight missions cost two new maps. Every final boss is an enemy that existed before.** (COUNTED)

### How one boss works on all map shapes

1. **It just walks the path.** Speed is one number per boss. (SOURCE: boss pages)
2. **Its attacks aim at towers, not at places on the map.** Grave Digger: stomp around itself, thrown dirt, calling helpers. Fallen King: sword circle around itself, spikes from the sky at any range, calling helpers. So no map needs special marks. (SOURCE for the attacks, INFERRED for the reason)
3. **Final bosses ignore the "every path" rule. Only one comes.** When it once came double, TDS called it a bug and fixed it (Brute, Patient Zero, Molten Warlord). (SOURCE [AP], boss pages)
4. **A few bosses use the paths as an attack:** Frost Spirit and Krampus jump to the next path. (SOURCE: Frost Spirit page; Krampus [K])
5. Gunslinger always takes the middle of three paths. (SOURCE: Badlands II page)

INFERRED: on a short map the boss gives you less time, on a long map more. That is why one boss feels different on 66 maps at no extra work.

### Do bosses come back?

**Yes, in two ways.**

**A. Mini-bosses come back as normal enemies later in the SAME match** (COUNTED from the wave tables):

| Mode | First time as "boss" | How many more after that |
|---|---|---|
| Easy | Normal Boss, wave 6 | 16 |
| Casual | Normal Boss, wave 7 | 91 |
| Intermediate | Ghoul, wave 16 | 73 |
| Molten | Bulwark, wave 25 | 24 |
| Fallen | Fallen Giant, wave 16 | 36 |

**B. Final bosses come back in OTHER modes with new HP** (SOURCE: boss pages):

| Boss | Home | Again in |
|---|---|---|
| Brute | Easy, 10,000 | Trials wave 33, 120,000. Story, 5,000 and 30,000 |
| Grave Digger | Casual, 40,000 | Trials wave 35, 200,000. Story, 50,000 |
| Fallen King | Fallen, 250,000 | Challenge maps, 60,000 to 150,000 |

**But not in the main ladder:** the Brute is not a normal enemy in Molten or Fallen. Each step up has its own final boss. (COUNTED)

---

## 5. Enemies

### One pool, or a new set per mode? A bit of both.

| Mode | Enemy types | Shared with the mode before |
|---|---|---|
| Easy | 14 | - |
| Casual | 19 | **13** |
| Intermediate | 26 | **13** |
| Molten | 25 | 10 |
| Fallen | 29 | 7 |
| Frost | 28 | **0** |
| Hardcore | 41 | **0** |
| Voidcore | 44 | **41** |

COUNTED from the enemy lists; helpers that only get summoned are included. All six survival modes together: 98 types.

- **The first three modes share a lot. From Molten on, each mode gets its own look.** Frost and Hardcore are fully new.
- The step up is made with more waves, tougher types and **stickers on old enemies**.

### Stickers on enemies (SOURCE: wave tables, attribute text)

| Sticker | Does |
|---|---|
| Bloated | double HP |
| Nimble | double speed |
| Hidden | only some towers see it |
| Flying | only some towers reach it |
| Lead | bullets do almost nothing |
| Defense | takes less damage |
| Ghost | your own soldiers walk through it |
| Shield | extra HP in front |
| Corpse / Breaker | something comes out when it dies |
| Slime, Health Regen, Aggro, stun / burn / freeze immune | rarer |

(Double HP, double speed and the short meanings: [N3].)

- Example, Easy wave 7: 8 Speedy **with Bloated**. No new model needed.
- **Hidden** first comes in Easy wave 8, Casual wave 9, Intermediate wave 10. A commander warns you two waves before in Easy.
- One new type about every 1 to 3 waves in Easy: 1 Normal, 2 Speedy, 4 Slow, 6 Boss, 8 Hidden, 10 Breaker, 12 Necromancer, 13 Armored, 16 Slow Boss, 17 Enraged, 19 Breaker3, 20 Brute.
- Easy sends 380 enemies in 20 waves, Casual 601 in 25.

---

## 6. What a new player plays, in order (SOURCE [LV], [ST])

| Step | Opens | Gate |
|---|---|---|
| 1 | Opening scene, then Boot Camp: 4 short lessons (3, 5, 5, 7 waves), last one is the Brute | starts by itself |
| 2 | Easy and Casual, on any voted map. Story mission 1 | nothing |
| 3 | Next story missions | the mission before |
| 4 | Intermediate | level 5 |
| 5 | Molten, fifth tower slot, skills | level 15 |
| 6 | Badlands II, Pizza Party, PVP | level 25 |
| 7 | Fallen, Crook Boss tower free | level 30 |
| 8 | Challenge Trials | level 40 |
| 9 | Hardcore, Polluted Wasteland II, Turret free, Hardcore towers on sale | level 50 |
| 10 | Frost | level 60 |
| 11 | Voidcore | level 50 **and** Hardcore beaten |
| 12 | Free towers at 75 and 150, Sandbox at 250 | level |

- **Maps are never locked.** Only modes are.
- **The gate is your level, not beating the boss before.** Only Voidcore and Story need a win.

How far players get (Roblox badge counts, SOURCE: mode pages; the badges are of very different age, so only a rough picture):

| Badge | Players |
|---|---|
| Molten Warlord | 17.6 million |
| Grave Digger | 13.5 million |
| Fallen King (current one) | 2.9 million |
| Pizza Party | 3.0 million |
| Badlands II | 2.3 million |
| Frost Spirit (since Dec 2025) | 1.3 million |
| Hardcore (since June 2026) | 330,000 |
| Voidcore, Soul Stealer (wave 45) | 40,000 |

---

## 7. Where the prizes come from

| Prize | From | Not from |
|---|---|---|
| Coins, XP | every match, by **mode x waves survived x map tier** | the boss itself |
| Gems | Hardcore, Voidcore, Frost, Polluted Wasteland II | the easy modes |
| Random crate or item | every win, guaranteed. Better list in harder modes | |
| Badge + one-time coins | first win of a mode. Example: Fallen 500 coins | |
| Extra one-time coins | Molten or Fallen **alone on a Hard or Insane map**: 750 to 1,250 | |
| Tower, free | Badlands II (Cowboy), Krampus on hard (Cryomancer) | |
| Tower, right to buy | Pizza Party (Warden), Polluted Wasteland II (Saboteur) | |
| Accelerator 2,500 and Engineer 4,500 gems | **shop, with gems from Hardcore.** Level 50 | not a boss drop |
| Skin | secret task on special maps, event on hard | |

- **The six ladder bosses drop no tower.** Exclusive towers sit on the special maps. (SOURCE for the lists, COUNTED)
- That gives each side map a reason to exist (INFERRED).
- "Trophies" as a prize: I found none.
- Dying late pays well, sometimes better per minute than winning. Already measured in our earlier study, note C.

---

## 8. What players think of the map system

**Weak evidence.** I could not open the forum threads or reddit. These are short extracts from a search engine, single voices, partly years old.

| Opinion | Where, how old | Label |
|---|---|---|
| Nearly every public match ends in a vote for **Simplicity**; people leave when their map loses | fandom map forum [F1], date not seen | SOURCE, extract |
| VIP players mostly put Simplicity on the board; one finds that dull | comments, date not seen | SOURCE, extract |
| **Crossroads** was the usual pick for Hardcore and Fallen; some call it overrated | fandom post [F2], about Feb 2025 | SOURCE, extract |
| When maps hung on elevators, crowds fought over Crossroads and left the rest empty. Matchmaking calmed it | Korean wiki [N4] | SOURCE |
| Rebuilt maps lose the old path and tower spots | fandom posts [F3] | SOURCE, extract |
| Others defend the rebuilds as better | same | SOURCE, extract |
| Would rather have old maps fixed than new ones | one poll answer [F1] | SOURCE, extract |
| "Why can't I just choose my map and mode?" (my words) | veteran's review [F4] | SOURCE, extract |

**Harder evidence, from our own earlier study (note C):** one player used **27 of 86 maps** in 78 hours, because one short map paid best. Simplicity shows up again and again in both players' result lists.

**INFERRED lesson: 66 maps do not mean 66 played maps.** If all maps pay about the same per minute, people pick the quickest. TDS fights it with: tier pay, random four, quests ("win on 3 different maps", note C), Trials that force a map, one-time prizes for Hard and Insane.

---

## 9. What changed in 2025 and 2026

| Date | Change | Source |
|---|---|---|
| 11 Dec 2024 | Casual added. Molten now needs level 15 | mode pages |
| Jan to Mar 2025 | Pizza Party, Badlands II, Polluted Wasteland II reworked. Easy reworked | [N5] |
| 12 Mar 2025 | Intermediate now needs level 5 | mode page |
| Apr to Dec 2025 | 11 new regular maps, 6 of them on 9 July | COUNTED |
| 24 Sep 2025 | Challenge Trials | [H2] |
| 3 Dec 2025 | **Frost added as sixth difficulty** | mode page |
| 28 Jan 2026 | Waves changed in Easy, Intermediate, Molten, Fallen, Frost | mode pages |
| 5 June 2026 | **Hardcore rebuilt, Voidcore added.** Own small map set. "Enemies Beta" removed from maps | [V2.0] |
| 2 July 2026 | Casual gets new waves, listed time 16 to 10 min | mode page |
| 17 July 2026 | Easy listed as 7 min (was 11), Fallen 25 (was 18) | mode pages |
| 31 July 2026 | **Story Mode, new Play menu, new lobby, weekly updates.** Difficulty first, map vote second | [V2.4] |
| 28 Aug 2026 | Frost waves changed, new mini-boss at wave 33 | [V2.8] |
| 9 Oct to 20 Nov 2026 | Solar Requiem | [SR] |
| 18 Dec 2026 | Krampus' Revenge back | [V2.24] |

Direction (INFERRED): **shorter easy modes, clearer ladder, one shared wave list, new content as modes, missions and events, not as regular maps.**

---

## 10. What this could mean for us (INFERRED, for the planning talk)

1. Split our glued package into four lists: **maps, difficulties (waves + boss), enemies, rewards.** A match = one map + one difficulty.
2. Our two maps and two bosses would give 4 matches instead of 2 at once, if any boss can walk any of our paths.
3. For that a boss must aim at towers and itself, never at fixed spots on one map. Check ours first.
4. Keep one or two "special" matches where map and boss belong together. That is fair TDS practice, and it is where TDS puts exclusive towers.
5. Two maps are too few for a vote. Let the player choose.
6. Make new enemies cheap: stickers such as double HP, double speed, hidden.
7. Reuse mini-bosses as normal enemies later in the same match.
8. Against copying: TDS has theme per difficulty (fire, fallen knights, ice). If our boss is tied to its land by its story, a free mix can look odd. Test one mix before rebuilding.

---

## 11. Not found, and where sources disagree

**Not found:** length of the public map vote, votes needed for a veto, share of players per map, any official player numbers per mode, base health in Easy, Casual, Intermediate and Frost, reddit threads.

**Not opened:**
- tds.fandom.com refuses automated readers (error 402). breezewiki shows a bot check. thewiki.kr and en.namu.wiki refuse (403).
- I did **not** use Chrome to get around these blocks. The official wiki tds.wiki allows reading, so all numbers come from there.

| Question | Says one | Says other | I used |
|---|---|---|---|
| Waves in Easy / Casual | 25 / 30 [N2] | 20 / 25 [wiki] | 20 / 25; our video study also saw 20 in Easy |
| Fallen time | 18 min (wiki box) | 25 min (wiki history, game card in note C) | 25 |
| Hardcore gems | 300 [N2] | 400 (wiki, game card in note C) | 400 |
| Frost Spirit HP | 500,000 (video, note B) | 350,000 solo (wiki) | 350,000. Both were true: the wiki history says it was lowered from 500,000 (28 August 2026 - v2.8.0) |
| Date of v2.0.0 | 12 June 2026 [H2] | 5 June 2026 (wiki) | 5 June |
| Bosses in Fallen | dungeonpath puts Void Reaver in wave 20 | not in the wiki's wave table | wiki. **Do not trust dungeonpath.com** for TDS |

---

## Sources (all read 23 Dec 2026)

| Code | Page |
|---|---|
| M | https://tds.wiki/w/Maps, and each map under https://tds.wiki/w/ + map name (for example /Crossroads, /Simplicity, /Dead_Ahead, /Gilded_Path, /Candy_Valley) |
| mode pages | https://tds.wiki/w/Easy_Mode, /Casual_Mode, /Intermediate_Mode, /Molten_Mode, /Fallen_Mode, /Frost_Mode, /Hardcore_Mode, /Voidcore_Mode, /Challenge_Trials, /Badlands_II, /Pizza_Party, /Polluted_Wasteland_II |
| boss pages | https://tds.wiki/w/Brute, /Grave_Digger, /Patient_Zero, /Molten_Warlord, /Fallen_King, /Frost_Spirit, /Void_Reaver, /Void_Caster, /Champion_Templar, /Gunslinger, /Wox_the_Fox, /Nuclear_Monster |
| MM, EL, SI | https://tds.wiki/w/Matchmaking, /Elevators, /Survival_Intermission_Lobby |
| MO, AP | https://tds.wiki/w/Modifiers, /All_Paths |
| ST, LV | https://tds.wiki/w/Story_Mode and each mission page (/Ghost_Town, /Lights_Out ...), /Levels |
| KF, SR | https://tds.wiki/w/Krampus_Frosthold, /Solar_Requiem_Event |
| V1.5, V2.0, V2.4, V2.8, V2.24 | https://tds.wiki/w/V1.5.0 (21 Nov 2022), /V2.0.0 (5 June 2026), /V2.4.0 (31 July 2026), /V2.8.0 (28 Aug 2026), /V2.24.0 (18 Dec 2026) |
| B | https://bloxodes.com/wiki/tower-defense-simulator/modes (18 Nov 2026) |
| K | https://bloxodes.com/articles/tds-krampus-revenges-revenge-guide (Dec 2026) |
| H, H2 | https://www.towerdefensesimulator.com/maps/ (3 Aug 2026), /updates/. A fan site, not official |
| N2, N3, N4, N5 | https://namu.moe/w/Tower%20Defense%20Simulator, sub-pages game modes, enemies, problems, update log 2025 (Korean) |
| F1 | https://tds.fandom.com/f/t/Maps (extract only) |
| F2 | https://tds.fandom.com/f/p/4400000000000274630 (extract only) |
| F3 | https://tds.fandom.com/f/p/4400000000000236527 (extract only) |
| F4 | https://tds.fandom.com/f/p/4400000000000248811 (extract only) |
| note B, note C | our own: Research notes\2026-12-23 Watch study - TDS 2026 in detail\ |
