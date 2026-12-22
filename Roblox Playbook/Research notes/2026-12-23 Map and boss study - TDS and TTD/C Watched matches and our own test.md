# C. What the matches show, and what our own code can already do

Watched 23 Dec 2026 as frames and transcripts (no sound by ear). **SAW** = frame, **SAID** = transcript, **MEASURED** = our own test.

## TDS: the boss belongs to the difficulty, the map is something else
| | Necropolis | U-Turn |
|---|---|---|
| video | [FZ21jtStlVw](https://www.youtube.com/watch?v=FZ21jtStlVw), PufferSquishy, 8 Nov 2026 | [2oAngVfFua0](https://www.youtube.com/watch?v=2oAngVfFua0), PufferSquishy, Dec 2026 |
| look | dark green graveyard, zigzag road | bright grass, one asphalt bend |
| mode | Fallen, 40 waves | Fallen, 40 waves |
| last boss (SAW) | **Fallen King, 250,000 health, wave 40** | **Fallen King, 250,000 health, wave 40** |
| paid (SAW) | +371 XP | +371 XP |

Pictures: `pictures/tds_fallen_king_necropolis.jpg`, `pictures/tds_fallen_king_uturn.jpg`.
- The menu asks for the **difficulty** first (Easy, Casual, Intermediate, Molten, Fallen, Frost, Hardcore as picture tiles, locked ones with a level), then the squad size (SAW, `pictures/tds_mode_menu.jpg`). I did not see the map vote on screen.
- One fresh account meets the same few bosses on about ten differently coloured maps in 17 minutes of video (SAW, `pictures/tds_one_account_many_maps.jpg`).
- [ART2whXgpF0](https://www.youtube.com/watch?v=ART2whXgpF0) (OmegaBlade, about Jan 2026): 87 maps, of these 76 for survival. Longest 295.8 studs, shortest survival map well under half of that. Difficulty of a map = road length, space for units, bends, more than one road.
- **His warning:** "the illusion of choice". Every map paid the same, so everyone always picked Crossroads.
- [alln4pIrrpo](https://www.youtube.com/watch?v=alln4pIrrpo) (QuickLolobino, 22 Dec 2026): harder maps now pay extra, and he plays harder maps because of it.

## TTD: pick a map in the lobby, then vote the difficulty in the match
From [icNEaSKaejc](https://www.youtube.com/watch?v=icNEaSKaejc) (MaxGrind, Dec 2026) and [SyFL4913YDo](https://www.youtube.com/watch?v=SyFL4913YDo) (Melon and Sunny, 6 Nov 2026).
1. Lobby: each map has its own building with a huge sign (Toilet City, Desert, Palm Paradise, Cameraman HQ) and a row of pads. Stand on one: "Toilet City, starting in 17, START, players 1/5" (SAW, `pictures/ttd_lobby_pad_and_map_signs.jpg`).
2. In the match, before wave 1, four cards for about 15 s (SAW, `pictures/ttd_difficulty_vote_toilet_city.jpg`):

| card | waves | coins | words on it |
|---|---|---|---|
| Easy | 20 | 50 | starter units recommended |
| Medium | 30 | 200 | better units |
| Hard | 50 | 400 | |
| Nightmare | 50 | 600 | legendary units |

3. The same player and the same map, over days: wins Easy, loses Medium on wave 27, comes back much later and wins Nightmare (SAW, 17:08 long). **One map, four goals.**
4. Easy ends with "Boss Toilet", 38,500 health. The Thanksgiving map ends Easy with "Turkey Boss Toilet", 42,350 health, wave 20: **the same boss in a costume** (SAW). Hard or Nightmare there ends with "Upgraded Giant Turkey Toilet", 5,427,500 health.
5. Result card names both: "Map: Toilet City. Mode: Easy".
6. The event map is entered from a table in the lobby with one pad per difficulty.

## Our own game, tested on a copy
What ties a boss to a map today:
- `Config.Legends.<name>` holds road, start point, light, enemies, waves, boss, music name, all together.
- `LTDServer.choose` swaps the map by the legend's name.
- Four film scenes (entrance and win) have the place typed in as numbers.
- Home puts the legends beside that map's start point. A legend can only be picked at home.

What is already free: the rules (`Sim`) read the road as plain data. **MEASURED** with the bot, 12 games a line, a middle team (Llanero 2 stars, Abuela 2, Capybara 1), nothing changed in the game:

| boss | road, length | careful wins | casual wins | base left (careful) |
|---|---|---|---|---|
| El Silbón | snow, 456 | 12/12 | 12/12 | 40 |
| El Silbón | plains, 345 | 12/12 | 11/12 | 39 |
| El Silbón | U shape, 288 | 12/12 | 10/12 | 39 |
| El Silbón | straight, 185 | 12/12 | 9/12 | 33 |
| Baba Yaga | snow, 456 | 11/12 | 6/12 | 36 |
| Baba Yaga | plains, 345 | 8/12 | 5/12 | 25 |
| Baba Yaga | U shape, 288 | 5/12 | 3/12 | 15 |
| Baba Yaga | straight, 185 | 0/12 | 0/12 | 0 |

- **Any boss runs on any road, no crash, and road length alone is a clean difficulty dial.**
- Below about 290 it gets unfair for the stronger boss: straight roads are out.
- A bot is not a person. U shape and straight are only lines of numbers, no such maps exist.
- How it looks: `pictures/ours_bosses_swapped_maps.jpg`. El Silbón in the snow and the hut on the plains both read well (still models, not a running match).
