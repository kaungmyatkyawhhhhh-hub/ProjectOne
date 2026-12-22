# Maps and bosses: how TDS and TTD do it, and our plan (23 Dec 2026)
Owner: "our one rn is messy. we got a seperate map for each boss and in TDS and TTD, they dont have seperate map for each boss."

**The owner is right.** Details: [[A TDS structure]], [[B TTD structure]], [[C Watched matches and our own test]].

## What they do
| | TDS | TTD | Us now |
|---|---|---|---|
| What you pick | difficulty, then vote 1 of 4 maps | map pad, then vote difficulty | a legend, which is also the map |
| What the boss hangs on | the difficulty | the difficulty | the map |
| What the map changes | road, look, pay (x0.5 to x1.5) | road, look | everything |
| Normal maps | 66 | 6 | 2 |
| Exceptions | a few special maps, events | event maps | none |

- **TTD started like us.** From June to September 2023 one map was one difficulty with one boss. They split it on 15 Sep 2023 (confirmed at the source: [Episode 62 update](https://tryhardguides.com/toilet-tower-defense-ep-62-update-log/)).
- TDS Fallen mode: 40 waves, Fallen King at the end, playable on many maps (waves and boss confirmed at [the wiki](https://tds.wiki/w/Fallen_Mode); the map vote we saw ourselves in the videos, the page does not name it).
- Old bosses come back as normal strong enemies in later modes. Both games.
- In neither game do you win a unit by beating its boss. **"Beat it, own it" is ours. Keep it.**
- If every map pays the same, everybody plays one map (a TDS player's complaint). Harder map = more pay.

## What our own test says
Any of our two bosses works on any road. Road length is a clean difficulty dial: 290 to 460 is fine, a straight 185 is unfair. El Silbón in snow and Baba Yaga on the plains both look right.

## The plan
1. **Pick a legend.** He is the difficulty: his waves, his boss, his prize. Easy to hard: El Silbón, Baba Yaga, then new ones. "Hard" is a second version of a legend.
2. **Pick a map.** Any opened map, for any legend. A map is only a road and a look; harder roads pay more gold.
3. **One shared pool of enemies.** A legend you have beaten comes back later as a mid-boss in a harder legend's waves.
4. **Our twist: the legend brings his own weather.** El Silbón turns any map to dusk and wind, Baba Yaga brings snow. So he still feels at home on every map, and two maps with two legends already give four different matches.

**Why this way round (legend first):** the legend is what people collect. TTD picks the map first, but there the boss is not the prize.

## Order of work
1. Split map and legend in the code; both maps work with both legends; a pick screen with legend, then map. (Smallest step that ends the mess.)
2. The weather.
3. Hard El Silbón, finished in the new shape.
4. The lobby: one gate, a legend and a map on it.
5. A third map (road about 290 to 350), then a third legend.

## Not known
Most of A and B comes from wikis and was read by one researcher; two key claims were checked at the source. Nobody has played our mixed matches yet, only a bot.
