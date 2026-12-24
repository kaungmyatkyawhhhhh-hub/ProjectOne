# New game name: Myanmar City (24 Dec 2026)

Owner: "also i wanna change game name to Myanmar City". Old name: City Legends. A web search found no Roblox game with exactly this name (not searched inside Roblox).
**Not renamed in the game or on Roblox yet.** The vault folder and code folder keep the old name so links go on working.

## NEVER rename (players would lose their saves)
- `server/PlayerData.lua`: `PlayerData.storeName = "CityLegends_v1"` (the number plate store is made from it too).
- Leave hidden names alone as well: `CityLegendsUI`, `CityLegendsSign`, the `[CityLegends]` log tags.

## Change: what players read (local copy of the code is from 8 Dec, so search the live place again for "LEGENDS")
| Where | Now | New |
|---|---|---|
| `client/UI.lua` ~1943 (title) | CITY LEGENDS (text) | the logo picture |
| `client/Cutscene.lua` ~518 (intro) | CITY LEGENDS | the logo picture or MYANMAR CITY |
| `client/Penthouse.client.lua` ~503 | CITY LEGENDS NEWS | MYANMAR CITY NEWS |
| `server/Challenges.lua` ~504 | CITY LEGENDS · LEADERBOARD | MYANMAR CITY · LEADERBOARD |
| `server/CityBuilder.lua` ~259, 1145, 1321 (signs) | CITY LEGENDS | MYANMAR CITY |
| `server/CityPremium.lua` ~132, `server/Mainland.lua` ~339, `server/Plazas.lua` ~181 (billboards) | CITY LEGENDS | MYANMAR CITY |
| `shared/CarBuilder.lua` ~684 (text on the car) | CITY LEGENDS | MYANMAR CITY |
| Burmese texts in `Strings.lua` | check for the old name | |

"LEGENDS LOOP" (a road) and "BECOME A LEGEND" can stay.
Check: join with an old save after the change, money and cars must still be there.

## The owner does on Roblox
Name, icon and thumbnails of the game page: change them at the same time as the update with the new logo, so the page and the game match.
