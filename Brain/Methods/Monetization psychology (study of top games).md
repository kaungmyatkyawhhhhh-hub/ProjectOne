---
tags: [brain, method, monetization]
created: 2026-12-07
---
# Monetization psychology (study of top games)

**Owner's words:** "how is the monetization of gym league so good and so tempting and their gamepass icons look so complex too and i think it uses so many psychological and marketing tricks. we need to study those" (7 Dec 2026)
**Use when:**
- "their shop is so tempting, ours isn't";
- before designing a store, offer, pass or icon set;
- a new genre (study the top 1-3 games of that genre first).

**Skill:** none yet. It uses ytdlp-video-watch, roblox-chatgpt-art-pipeline and robux-revenue-sim.

## Steps
1. **Pull the real catalogue.** Every pass and product with its price, description and icon, from Roblox's public APIs.
   - The universe id comes from `apis.roblox.com/search-api/omni-search?searchQuery=<name>`.
   - Passes: `apis.roblox.com/game-passes/v1/universes/{id}/game-passes?passView=Full&pageSize=100`.
   - Products: `apis.roblox.com/developer-products/v2/universes/{id}/developerproducts?limit=400`.
   - Icons: `thumbnails.roblox.com/v1/game-passes?gamePassIds=...` and `/v1/assets?assetIds=...`.
   - Descriptions hide the facts: global stock ("limited to 3,500"), per-account limits, launch windows.
2. **Watch the shop in use.** Watch 2-4 "I spent X robux" / "I bought <pack>" videos with yt-dlp (480p, frame sheets every 12 s).
   - Log: where each offer lives (world, HUD, menu, pop-up), what triggers it, the countdowns and counters, how owned items are displayed.
   - If the Roblox player is open, also play 10 minutes with play-roblox and log every pop-up with its time.
3. **Map the price ladder.**
   - the entry item (cheapest permanent thing);
   - the anchor (most expensive);
   - decoys and twins;
   - bundles (compare with the real sum of the items);
   - bulk ladders (value per Robux);
   - limits.
4. **Name every trick and where it appears** (table: trick | where). Standard list:
   - foot-in-the-door, anchoring, decoy, bundling;
   - scarcity, urgency, social proof, status display;
   - commitment ladder, endowed progress / collection;
   - variable reward + near-miss;
   - sunk cost, loss aversion, price framing;
   - humour framing, free sample, physical placement, gifting.
5. **Break down the icon art by layers:** frame, back glow, subject + rim light, wordmark, tier colours. Then test at 60 px on dark and light. Write a recipe in OUR style (our frame, our character, the FROST GIFT bar), not a copy.
6. **Ethics filter:** sort every trick into USE / USE CAREFULLY (with our honest version) / NEVER, against the game's kid rules. Default rules:
   - no fake timers, fake stock or never-real old prices;
   - paid random only with odds + PolicyService;
   - never block free play;
   - no paid power in competitions;
   - no spending leaderboards.
7. **Apply:** a ranked change table: item | change | trick | expected effect | effort | which session builds it. Put the first-purchase levers first (our problem is few payers, not low spend).
8. **Save and send:** the study note in the game's Monetization folder, images in its Research folder, and messages to the sessions that build offers and art.

## Tools
- curl / Python on Roblox public APIs
- yt-dlp + ffmpeg (YouTube can bot-block some videos: skip them, 3 videos are enough)
- PIL contact sheets
- play-roblox (optional)

## Output
- `<Game>/Monetization/<date> <Game> - <Competitor> monetization study.md`
- `<Game>/Research/<competitor>_<date>/`

## Used on
- 2026-12-07 GYM ARC: Gym League (25 passes, 225 products). → [[2026-12-07 GYM ARC - Gym League monetization study]]
  - The tempting parts: a 30 R$ permanent entry pass; stacking muscle passes; "A + B" bundles; a real global sold-counter on the showpiece packs; a pack stand at spawn; passes that change your body and title so others see them.

## Learned
- **Read product descriptions before calling something fake.** Gym League's "2,100/3,500" is a real global stock limit, written in the product description.
- **Discount "twins" are a trap for us.** Their [DISCOUNT] packs are anchored to a real full-price twin product. That is technically real but made to anchor: we only cross out the real sum of a bundle's items.
- **"Complex" icons are mostly MORE LIGHT on a DARK field** (rim light, energy glow, glowing eyes) inside one fixed frame, not more detail.
