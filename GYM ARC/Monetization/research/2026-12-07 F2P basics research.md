# F2P monetization basics: research notes (7 Dec 2026)

Tags: [V] = I read the source page or a direct search summary of it. [U] = unverified: a secondary or vendor claim, or a source I couldn't open.

## 1. First purchase conversion
1. Only 1.83% of mobile players ever pay. 28.8% of first-time payers buy again, and about 92% of repeat payers make their 2nd buy within 30 days. So the first buy is the gate, and the repeat window is short. (Unity Mobile Growth & Monetisation Report 2024, via PocketGamer) [V] https://www.pocketgamer.biz/less-than-2-of-mobile-gamers-make-an-in-app-purchase
2. Google Play / Kongregate say first-buyer conversion matters most because churn drops sharply after a first purchase. Show the starter pack within sessions 3-5 and keep it up for 3-5 days. In one case more than 50% of buyers picked the starter pack over the normal gem packs. [V] https://android-developers.googleblog.com/2016/08/5-tips-to-help-you-improve-game-as-a-service-monetization.html
3. Kongregate: a New Buyer Pack raised conversion without lowering spend per payer. In one game, 74% of NBP buyers bought again. A bigger first buy predicts repeat spending. [U: page now 404, numbers taken from a search summary] https://blog.kongregate.com/new-buyer-packs
4. Roblox's own guidance: show the starter pack from first spawn (hiding it behind a tutorial cuts how many players see it). Put in 2-5 items that speed up the start (currency, boost, exclusive cosmetic) and make it read as one of the best-value offers. [U: page fetch failed, taken from a search snippet] https://create.roblox.com/docs/production/game-design/starter-pack-design
5. Deconstructor of Fun survey (54 F2P professionals): 96% price starter packs under $10 and 59% under $5. The author warns that pricing too low anchors future willingness to pay, and recommends testing long-term LTV, not just early conversion. [V] https://www.deconstructoroffun.com/blog/2024/4/8/free-to-play-starter-pack-pricing-when-conversion-is-king-we-may-price-too-low
6. Typical payer rates: about 1% daily payer conversion. Top-15% games run 0.8-1.2% daily, and RPGs about 3%. Lifetime rates of 2-5% are commonly quoted. [U: vendor blogs citing GameAnalytics] https://blog.playio.co/arppu-mobile-games

## 2. Value ladder, anchoring, bundles
7. Common ladder: cheap entry, then mid, then high, with each step giving better value per unit (e.g. 1.99 / 4.99 / 9.99 / 19.99 / 49.99). A high anchor ($99) makes the mid packs feel cheap, and in a 3-tier layout the middle option steers buyers. [U: vendor blogs, no controlled data] https://bravebitsglobal.com/blog/pricing-psychology-iap-prices-that-convert ; https://adriancrook.com/5-psychological-pricing-tactics-for-freemium-games/
8. Real games are inconsistent. One analysis found base packs ranging $1-8 and top packs $50-200, with no consistent bundle discount. Test rather than copy. [V-snippet] https://www.gamedeveloper.com/business/in-app-purchase-pricing-strategy-do-bundle-discounts-work-
9. Value labels like "2x VALUE" or "5x value" are standard on targeted offers (Wordscapes, Golf Clash). Roblox requires that discount and savings maths be honest. [V] https://www.gamerefinery.com/best-practice-and-strategies-for-targeted-iap-offers-in-mobile-games/

## 3. Consumables vs permanent
10. Meta's developer guidance: consumables usually convert better inside gameplay and drive repeat buys. Durables belong in a curated store. [V-snippet] https://developers.meta.com/horizon/resources/monetization-tips-iap/
11. Permanent items mean you have to keep making new effects to keep selling, and players resent consumables that vanish if they're prompted every few minutes. Advice: a mix of both. [V-snippet] https://www.gamedeveloper.com/business/second-sight-q-a-series-8202-8202-monetisation-and-game-longevity
12. My synthesis, not from any one source: permanent passes sell when the benefit lasts and is visible (identity, multipliers). Consumables sell at a moment of need (revive, extra moves, time skip).

## 4. Need-moment / pain-point design
13. GameRefinery: offers convert at trigger moments: just after a fail, near a goal, at a near-complete collection, after a milestone. Royal Match shows a cheap extra-moves bundle right on fail. [V] (same URL as #9)
14. Google warns: if an offer shows before the player understands the item's value, nobody buys. If it shows too late, it isn't compelling. [V] (URL #2)
15. Roblox "Contextual purchases": place offers at natural pauses (between rounds, before a run). Don't interrupt play, never stack modals, don't prompt for every related item, and make the value clear. [V] https://create.roblox.com/docs/production/game-design/contextual-purchases
16. Line between fair and dark: surfacing a fix when the player actually feels the problem is fine. Deliberately throttling progress so they buy, or hiding the long-term cost, is "predatory" (King & Delfabbro 2018, Addiction 113(11)). [V] https://researchnow.flinders.edu.au/en/publications/predatory-monetization-schemes-in-video-games-eg-loot-boxes-and-i/
17. I found no published data showing that fail-moment offers convert better than the store. The practice is common, but the uplift is unquantified. [U]

## 5. Catalogue size / choice overload
18. The evidence is mixed. Scheibehenne et al. 2010 (50 studies) found an average effect of about zero. Chernev et al. 2015 (99 observations) found overload is real when the choice is complex, preferences are unclear, or the buyer wants low effort. That describes new kids in a shop. [V] https://abcwest.cogs.indiana.edu/pmwiki/pdf/scheibehenne.options.2010.pdf ; https://www.kellogg.northwestern.edu/faculty/research/detail/2015/when-product-assortment-leads-to-choice-overload-a-conceptual
19. Game examples: new players facing 30 options defer the choice or quit. Pokemon GO sells just 3 pokeball pack sizes. [V-snippet, anecdotal] https://www.gamedeveloper.com/design/spoiled-for-choice-the-psychology-of-choice-overload-in-games-and-how-to-avoid-it
20. Top-grossing games rely on limited-time and rotating content (Sensor Tower live-ops). Appfigures notes LTOs are baseline and not effective on their own. Pattern: a small featured slot up front, the full catalogue behind it. [V-snippet] https://sensortower.com/blog/top-grossing-mobile-games-live-ops-strategies-2025-report

## 6. Conversion vs ARPPU levers
21. ARPU = payer % x ARPPU. Conversion moves with the first-purchase experience and entry price. ARPPU moves with the price ladder and repeat-purchase design. Diagnose which one is low first. [U: vendor framing] https://mwm.ai/glossary/arppu
22. Revenue follows a power law (1-5% of payers bring 50%+ of revenue) [U]. Moloco: only 15% of future whales buy in the launch month, while 38% first buy in month 6 or later. So a cheap entry offer is not the whole story, and retention feeds ARPPU. [U] https://gamedevreports.substack.com/p/moloco-how-the-best-mobile-games

## 7. Kid-safe guardrails
23. FTC v. Epic (Dec 2022): $245M refunds for dark patterns (confusing button layouts, charges without card-holder consent, purchases triggered by accident) plus $275M under COPPA. Epic now has to get express consent before charging. [V] https://www.npr.org/2022/12/19/1144119348/fortnite-epic-games-ftc-child-privacy-dark-patterns-deceptive-design
24. UK Children's Code, standard 13: no nudges against children's interests. The ICO audit toolkit flags dark nudges toward in-game purchases, overuse of badges and notifications, and loot boxes without odds. [V] https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/age-appropriate-design-a-code-of-practice-for-online-services/13-nudge-techniques/
25. EU CPC Key Principles on virtual currencies (Mar 2025, non-binding): show real-money prices, don't force leftover currency through pack sizes, no multi-currency conversion chains, no pressure on children. The Star Stable case named time-limited offers aimed at kids as "pressuring." [V-snippet] https://www.lewissilkin.com/insights/2025/03/26/eu-bodies-act-against-gaming-companies-to-protect-children-from-in-game-purchase-102k658
26. Roblox rules: users must never be "misled, confused, or pressured" into purchases. Paid random items must show odds, and PolicyService gates them by region. [V] https://create.roblox.com/docs/production/monetization
27. Academic dark-pattern taxonomy: Zagal, Bjork & Lewis, FDG 2013. Its monetary/temporal/social categories are [U, full text not read]. Critique: Deterding et al., DiGRA 2020. https://research.chalmers.se/en/publication/177148

## Practical takeaways for a kids' Roblox game
- One clear, honest best-value starter pack, visible early, only once the player understands what it does.
- A short ladder (about 3-5 price points) and a small featured slot, with the full store behind it.
- Sell fixes at natural pauses right after the player feels the problem. No pop-ups mid-action, no stacked modals, no fake countdowns.
- Honest savings maths, odds shown on anything random, no artificial progress walls.
