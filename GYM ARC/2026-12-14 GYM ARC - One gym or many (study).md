---
tags: [gymarc, map, design, study, retention]
created: 2026-12-14
---
# One gym or many? (14 Dec 2026)

**Owner asked:** "is having too many gyms ruining our game? look at other games, they have one gym only and all of them train together"

## Short answer
The number of gyms isn't the problem. **The problem is how many gyms we have for how few players.** The big gym games have *many* gyms, not one. But they have thousands of players, so every gym is busy. We have about 4-11 players online, spread over about 9 training places, and the game pulls every player away to their newest gym. So most players train alone, and new players almost never see a big player. In a gym game, seeing big players is the main reason to keep going.

## What the other games do
| Game | Players (when we looked) | Gyms | How you move on | Source |
|---|---|---|---|---|
| Muscle Legends | 3.1K (30 Nov) | **7 gyms**, plus "Gym Mastery" per gym (+50% for mastering all 7) | open world with a central plaza, statue and boards; PvP everywhere | our play, [[2026-11-30 GYM ARC - Rivals study (Silver's Gym, Gym Star, Muscle Legends)]] |
| Gym Star Simulator | 5.3K (30 Nov) | **several gyms/worlds** (Modern Gym 630k, Space Gym 2B, World 4 = 1.2T cash, World 6 via teleporter) | bought with cash at a teleport area | our play + [Sportskeeda beginner's guide](https://www.sportskeeda.com/roblox-news/gym-star-simulator-a-beginner-s-guide), [Update 8](https://www.sportskeeda.com/roblox-news/gym-star-simulator-update-8-world-6-halloween-pets), [Update 1](https://www.sportskeeda.com/roblox-news/gym-star-simulator-update-1-new-world-4-aura-system-more) |
| Gym League | 408 (30 Nov; was much bigger in 2024) | **5+ gyms** (Beach, Underground, The GYM, Golden, Cyber, later Pirate / Hidden / Prison / Divine) | each gym needs a Body Alter | [Gameleap](https://gameleap.com/articles/gym-league-how-to-unlock-new-gyms), [Sportskeeda](https://www.sportskeeda.com/roblox-news/how-unlock-underground-gym-gym-league), [Pro Game Guides](https://progameguides.com/roblox/how-to-unlock-all-gyms-in-gym-league/) |
| Silver's Gym | 93 (30 Nov) | **one gym**; the only other place is the event field you get teleported to every 15 min | ranks by lb total, all in the same room | our play |

So "they have one gym only" is true of Silver's Gym (small), not of the hits. The hits pair many gyms with:
1. **Thousands of players**, so every room is full.
2. **One shared hub** where everyone passes through: Muscle Legends' plaza with its statue and boards, Gym Star's main aisle and competition stage, Silver's single room.
3. **Big players visible from far away:** overhead rank logos, 3-4x bodies, auras.
4. **Timed events that pull the whole server together:** Silver's every 15 min, Muscle Legends' brawl about every 5 min.

## GYM ARC today
- **Players:** about 4-11 CCU ([[2026-12-10 Boredom + 1k CCU study]]). Server max 20, so almost everyone online is in one server.
- **Training places: 9** (Starter, Beach, Pro, Powerlifting, Strongman Yard, Members (pass), VIP (pass), Golden Era, Gem Mine). The Hall of Fame and town add more places to be.
- **Every new gym is an upgrade.** Beach at Growth Spurt 1 (~2 min), Pro at GS3, Powerlifting at GS5, Strongman Yard at Alter 2, Golden Era at Alter 8, Gem Mine at Alter 15 ([[2026-11-30 GYM ARC - Late game map from code]]). Players move to the best gym they own, so the strong ones leave the Starter Gym within minutes.
- **Result:** with ~8 players over 9 rooms, the average room holds **under 1 player**. A new player in the Starter Gym usually sees NPCs, not a big real player. The 24 Nov note already called this out: "At 2 CCU almost every player joins an empty server. In a gym sim that's a bounce reason by itself."
- **What already helps:** Starter, Pro and Powerlifting are one building with glass walls between them, and Members/VIP sit on the same street front. The far-off ones are Beach, Strongman Yard, Golden Era and Gem Mine.

## Recommendation: one main gym, the rest as rooms off it (hybrid)
Keep progression and the themed spaces, but make **everyone train on one floor** until CCU is in the hundreds.
1. **One main hall = Starter + Pro + Powerlifting as one open floor.** The glass walls between them come out or become open arches; the spawn is in the middle. This is where every player trains by default.
2. **Machines scale with the player, not the room.** A machine gives you your own tier's plates and EXP wherever it stands, so a strong player has no reason to leave the main floor. Unlocks stay: alters unlock *machine tiers, plates and skins*, not a far-away building.
3. **Themed gyms become rooms that open off the main floor, with glass fronts:**
   - Golden Era and Gem Mine become a "Golden Era wing" and a "Gem Mine pit" next to the main hall, so they're seen from it.
   - Members and VIP stay as glass-front premium rooms on the same floor. They were already the best-converting look: you see what paying gets you.
   - Beach and Strongman Yard become event spaces (outdoor meet, Showdown) rather than daily training spots.
4. **Pull the server together:** the Powerlifting meet (every 10 min) and the Hall of Fame ceremony run on the main floor. Big-player boards and the all-server records hang in the main hall.
5. **Grow back out later:** once CCU is steadily above ~150 (several full servers), separate gyms become a strength again, as in Muscle Legends and Gym Star. Bring them back as "worlds" then.

### What must not break
- **Paid passes (Members, VIP):** keep their rooms, perks and machines. Only their position changes (on the main floor, glass front).
- **Saves:** the "gym unlocked" flags stay; they now unlock the room or machine tier instead of a teleport.
- **Quests, tutorial, guide arrows, NPC bully fights and GymMood/lighting boxes** reference gym names and positions. Each needs a pass.
- **Christmas decor and the ad push:** don't move buildings in the last days before the Christmas ad spend. Do this as the first update after it, or do step 2 (machines scale with the player) first: it is code-only, cheap, and already keeps players together.

### Order (smallest first)
1. **(S, code)** Machines scale to the player's tier anywhere, so there's no reason to leave the main floor. The Starter/Pro/Powerlifting floor becomes the default. Teleport buttons to far gyms are kept but not pushed.
2. **(S)** Spawn and the meet in the middle of the main building. Boards and records in the main hall.
3. **(M, map)** Open the walls between Starter, Pro and Powerlifting into one hall.
4. **(L, map)** Rebuild Golden Era and Gem Mine as wings off the hall; Beach and the Yard become event spaces.
5. Measure: % of play-minutes in the main hall, D1, minutes per player, like ratio. Compare with the week before.

Not measured: real per-gym play-minutes (we have no zone analytics). Adding a "minutes per gym" event is worth doing in step 1 so the effect can be read.
