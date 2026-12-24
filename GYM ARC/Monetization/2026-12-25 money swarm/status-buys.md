# Status buys: purchases other players see (25 Dec 2026)

## Short answer
- Worth having, but not the road to 1M Robux a month on their own. We have few payers, and no source showed how much revenue server-wide or status products bring a Roblox game.
- Best order: (1) show what people already own, (2) one server boost that names the buyer, (3) gifting on every pass, (4) numbered or seasonal looks.
- "Server boost leads to more buys" is **not proven**. The nearest evidence is about gifting between adults on other platforms.

## Evidence

| Finding | Numbers | Strength | Limits |
|---|---|---|---|
| Friends' purchases raise your own, more for visible "for fun" items than for useful ones ([Park et al., Journal of Marketing](https://www.csulb.edu/sites/default/files/document/eunho_park_2019_jm_social_dollar.pdf)) | 1% more friend spending: +0.078% own spending (fun items), +0.051% (useful items), among people who already buy | measured | One Korean MMORPG, observational. The effect is small |
| People given a gift on Twitch are more likely to give one later ([Kim et al.](https://arxiv.org/html/2501.09235v1)) | Odds 2.73x. Stronger when you are the only receiver. Weaker when the giver is a very frequent gifter | measured (natural experiment) | Twitch adults; the starting chance of gifting is tiny |
| Money gifts in chat groups are partly paid forward ([red packet study](https://arxiv.org/abs/1906.09698)) | $1 received: $0.18 sent back within 24 h | measured | Not a game, adults, real money |

The paper's own advice: make purchases clearly visible to the people a player plays with.

## What other games charge

| Product | Price (Robux) | How it is shown | Source and strength |
|---|---|---|---|
| Steal a Brainrot server luck, 15 min | 2x 249, 4x 499, 8x 2,999. Higher tier only while the lower one runs | Robux shop stall; "Gift Player" mode applies any shop buy to someone in the server | [Luck](https://stealabrainrot.fandom.com/wiki/Luck), [shop](https://stealabrainrot.fandom.com/wiki/Robux_Shop), fan wiki |
| Fisch "Double Server's Luck", 15 min | 2x 99, 4x 179, 8x 399; extra time 199 to 799 | Stacks in steps | [Fisch wiki](https://fisch.fandom.com/wiki/Gamepasses), fan wiki, page may be months old |
| Fisch Supporter pass | 229 | Title, halo, emote, bobber | same |
| Throw Food For Animals server luck, 15 min | 19 / 39 / 79 / 159 | Four tiers | [guide](https://bloxodes.com/articles/throw-food-for-animals-luck-guide), search result only, not opened |
| Gym League passes with titles | 30 to 750; Collector 1,499 (cape, aura, title) | Title over the head, bigger body | Our 7 Dec study (our-data, a rival read) |
| Gym League numbered packs | 1,350 and 2,199 | Global cap, aura plus gauntlets | same |

Gifting is also built into TDS, Dress to Impress and Adopt Me (our 7 Dec top-games research).

## Rules that matter
- A **luck boost bought with Robux is a "probability modifier"**: its effect must be given as numbers before buying, and shown odds must update while it is active ([Roblox paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items), official). Players flagged by PolicyService must not use paid random items. The page says nothing about server-wide boosts.
- So: keep our Server Boost to **muscle and coins, not roll luck**. That avoids changing the odds of paid aura rolls for everyone, including restricted players.
- Gift passes only as a developer product inside our own game. Cross-game pass and product sales ended in May 2026 ([DevForum thread](https://devforum.roblox.com/t/update-on-roblox-plus-transfers-and-community-gifting/4637912), official). That thread's Transfers API is for sending Robux, not for gifting passes. No official page on in-game pass gifting was found.

## What we already have (vault)
Server Boost 99, gift copies of the passes (Aura Pack gift OFF), Create Crew 99, a limited aura 499. The catalogue note also lists a numbered North Star aura as OFF. Titles were removed on 7 Dec. Actual sales of these items: not found in the notes. The earlier sim gave Server Boost about 0 to +2% and gifting about +1%, and could not model social effects (our-data, a model, not sales).

## What to do

1. **Log first.** Server Boost bought, gift sent, then: did anyone else in that server open the shop or buy within 30 minutes? Compare with servers without a boost. This is the only way to answer "do they lead to more buys" for us.
2. **Server boost moment (keep 99).** When bought: one calm banner for everyone, "Server boost: 2x for 30 min, thanks to <name>", a countdown chip with the name, and a free "say thanks" emote button. No Buy button on the banner, and no banner at all for a player in their first minutes. Extra buys add real time.
3. **Visible ownership.** Auras and body effects must read at normal camera distance. Tapping another player could show what they wear and where it comes from, with no pop-up.
4. **Gift button on each pass card**, with a "gifted by <name>" line to the receiver and the server. A one-to-one gift fits the Twitch finding better than a gift to a crowd.
5. **A thank-you title or look for gifting and boosting** (say what they did, never what they spent). Titles were removed, so this would be a small aura or nameplate icon.
6. **One numbered or seasonal look at a time**, with a true server-side count (already built).
7. **Gift-to-server pack** (everyone online gets a small present, "thanks to <name>"): test only after 1 to 4 have data. No evidence found for this exact product.
8. **Spawnable event** (buyer starts a snow or confetti event where all players collect coins): a fun test idea; no price or revenue evidence found. Keep the drops non-random in value, or show odds.

Not recommended now: a 4x/8x ladder. It needs many payers per server, and our payer share is about 0.2%.

## Do not use
- **Paying to take from another player** (Grow a Garden sells stealing a crop for 37 R$, [wiki, search result only](https://growagarden.fandom.com/wiki/Take_Player%E2%80%99s_Fruit)). Paid harm.
- **Very expensive top luck tiers on a short timer** (2,999 R$ for 15 minutes). Pushes big spends from kids under time pressure.
- **First-10-minutes expiring starter pack** (Fisch, 99 R$). Breaks our rule on timers and first-visit selling.
- **"X gifted, now it is your turn"** wording, gift-back reminders, or lucky-draw splits that make one child feel obliged.
- **Spending leaderboards or money titles.**
- Announcements so frequent they become spam.

## Not found
- Any developer figure for revenue from server boosts, server announcements, gift-the-server products or spawnable events.
- Any study of whether "thanks to X" banners raise later purchases.
- Any study on children aged 8 to 13.
- Sales data or price evidence for crews as a paid item.
- Current official prices (game wikis are fan-written; no game was opened and no Robux prompt used).
