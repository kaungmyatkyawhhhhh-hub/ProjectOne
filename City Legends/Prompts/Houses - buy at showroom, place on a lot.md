# Houses, the big island and Legends Realty (design and owner decisions)

The design for the mountain island, house tiers, lots, the Summit gate and buying houses (prompts of 29 Oct 2026). **Built**; build details are in [[City Legends]] (Part 1-5 notes, Legends Realty).

## What was built on Legends Isle (29-30 Oct; removed from the played map 2 Nov)
`Config.World.OldCity = false`; the old map is kept unseen in `ServerStorage.OldMap`.
- One big mountain island (Legends Isle) with 47 lots: 22 Low along the ring by the bridge, 10 Mid on the terrace + 3 Mid on the beach, 8 High round the summit + 4 High on the beach. Waterfront lots have a private dock. Summit lots about 140-210 studs apart, own curved driveway, pines between.
- 31 designs (`Config.Houses.Designs`; mood board https://claude.ai/artifact/AYdvAfttk8rEcELnGbufgd, owner OK'd): Low 12 ($150K The Harlow - $2.4M), Mid 10 ($3M - $15M), High 9 ($20M - $100M The Pinnacle). Old villa -> The Laurel, old mansion -> Skyline Loft House. Owner reference homes: `Games/CityLegends/imports/refs/houses/owner_*.jpg`; High tier look: `imports/refs/houses/high_tier_hilltop.webp` (white mansion alone on a hilltop, curved driveway, wrap-around porch, gardens, forest, valley view).
- Buy at Legends Realty (BUY with confirm, SELL 70%), then claim a FOR SALE lot of that tier (E on the sign, see-through preview, CLAIM). **One house standing at a time**, own many, 30 s before claiming another lot. Last house returns to its lot on join if free; leaving frees it.
- Levels to buy: Low from 1, Mid from 8, High from 20 (owner: "lower, like 20").
- Summit gate "THE SUMMIT": opens for residents, their passengers and chauffeur rides; wanted players refused. Every house has its own fence / gate by tier; doorbell, Nobody / Friends / Everyone, roommates, +1 garage space $50K / $100K / $200K...
- Houses are walk-in (Part 5, 30 Oct); High tier uses 9 different Toolbox mansions (scripts removed) with a lit underground garage.
- **Later (Monaco / Riviera map):** Legends Realty is a pavilion on its own lot by the harbour on the Coast Road, no island booth, Summit gate off (Monaco's top lots are open). 2 Nov: the houses moved to Monaco. 47 lots: 22 Low on Terrace W1, 13 Mid on Terrace E2 / Hairpin W3, 12 High along the Mountain Road. New lot ids (`riv_low_1` ...), so houses placed on old island lots need placing again.

## Owner decisions (29 Oct 2026)
- One big island instead of three (Legends Key, Palm Isle, Coral Cay): mountain, beach, real roads with no grass roads, tiers by height (Low bottom near the bridge, Mid halfway, High on top, police-gated). Real estate office with 25+ designs.
- No pre-placed houses: buy at the showroom, then place; 30+ houses from $150K to $100M.
- High lots spread over the summit, never in a row (the High tier look is the hilltop photo); Mid and Low not lined up perfectly either.
- The 5 most expensive houses: 10-car garage **plus 3 cars on the driveway** (only owned cars, pick in Garage setup, E to drive one, light display models until driven; report FPS).
- No alcohol, no clubs or party mode in houses (the DJ booth stays in penthouses). Fictional names, no logos. Server checks all money; filter typed text. Never load Toolbox models by id from a script; strip every script from hand-inserted ones.
- Island roads: no studs or steps at joins, lane lines and kerbs line up, slopes no steeper than about 12% (a heavy SUV and a low supercar both climb), traffic graph with no dead ends.

## Ideas listed in the prompts (the owner could skip any; check City Legends before assuming one is built)
Housewarming (fly-in, confetti, 5% back capped $250K); per-house upgrades (bigger garage, pool, helipad High only, solar roof, garden lights, colours); furniture themes (Modern White, Warm Wood, Dark Luxury, Beach); daily mailbox gift; "Set as home" spawn; estate leaderboard; show homes; lot perks with a lot fee; CCTV and doorbell ding; summit helipad / lookout / resident board; rental income; house value up to +20%; car lift and turntable; weekly open house with votes; agent quests; HUD goal "Save for your first home: $43K / $150K"; moving truck; night lights; fog and rain; garden pets; "Take house photo"; mountain wildlife and hiking path; badges (First Home, Mid-Life, Summit Club, Tycoon); helicopter to the summit; mountain hill-climb challenge; lookout telescopes; marina; lighthouse.

## History
- 29 Oct: first plan (Part 1 island, Part 2 houses at least 25 designs: Low 9 $500K-$2.5M, Mid 9 $3M-$10M, High 7+ $15M-$60M, one house per tier; Part 3 office) was replaced the same day by buy-then-place with $150K-$100M and, at build, one standing house.
