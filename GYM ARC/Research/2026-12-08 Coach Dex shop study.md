---
tags: [gymarc, research]
---
# Coach Dex shop study (8 Dec 2026)

Goal: turn Dex's small "PLATE SHOP" counter into a big, full storefront that reads at a glance from ~30 studs. It sells plates, supplements and gear.

## 1. Real gym pro-shops and supplement stores

**What is on the walls**
- Classic GNC / Vitamin Shoppe: the walls are lined floor to ceiling with giant whey tubs. That wall of tubs IS the image people have of a supplement shop. (GNC's 2023 flagship dropped it for an "apothecary" look, and press called that out as unusual.)
- Tubs are colour-blocked: one brand or flavour per block, many identical facings side by side. Colour signals flavour. Blocks let shoppers decide fast in a crowded wall.
- Shaker wall: dozens of shakers in rows on pegs, one colour per row.
- Drink fridge: glass-door cooler with lit shelves of bright cans (pre-workout / energy drinks). It always reads as "shop" and it glows.
- Gear: bumper plates on wall pegs or a plate tree (coloured 10/15/20/25 kg = green/yellow/blue/red), dumbbell racks in 2-3 tiers, barbells in a vertical "gun rack", belts and straps hanging on hooks.
- Grocers are adding "destination" zones with bottles, mats and apparel next to the protein. Mixed goods make a section look bigger.

**What makes it look stocked and big**
- Vertical use of the wall: goods go up to the ceiling, not just to eye level.
- Repetition: the same item many times in a row (full facings). Gaps look like a closing-down sale.
- Bright shelf lighting: every shelf has its own light strip, so products glow and the back wall is the brightest thing.
- A lit menu / price board over the counter (like a smoothie bar). Rule of thumb from sign makers: 1 inch of letter per 10 ft of distance, double that for headlines.
- Counter up front with a register, a tasting tray / shaker samples and impulse items (bars, gum) on top.

## 2. Roblox simulator shops

Observations from playing / wiki images plus DevForum advice. Proportions are approximate.

- **Bee Swarm Simulator (Noob Shop, Pro Shop):** a separate small building per shop with a bear NPC owner. The roof shape and colour mark the shop. Items sit on pedestals inside, each lit, so you see the goods before you read anything.
- **Grow a Garden (Sam's Seed Shop, Gear Shop):** open stalls with a big flat sign board on top, an NPC behind a counter, and a wall of stock behind. Stalls are simple boxes, but the sign is huge (roughly 2x the avatar's width per word) and stock is visible from the plot.
- **Pet Simulator 99 / Muscle Legends / Gym League:** shops are framed by one strong colour block plus a big sign with thick outlined text, often neon or lit. The NPC stands right at the counter, facing the path. Gym League's shop sells power-ups (protein powder, bar, shake), which are drawn as oversized tubs and bottles.
- **Common tricks that read from far away:**
  - Sign wider than the counter, high above head height, straight (not tilted), thick text with a dark outline.
  - Awning or roof edge in a stripe or a solid bright colour. It frames the opening and gives a silhouette.
  - Oversized props: tubs and plates 1.5-3x real size relative to the avatar.
  - Repeated stock in rows. The eye reads "full" from rhythm, not detail.
  - Warm lights pointing at the stock and the sign.
- **SurfaceGui text gets blurry far away** (reports of trouble reading at ~50 studs). Fix: bigger text, TextStroke outline, high contrast, or real 3D / image letters.
- **What feels cheap (DevForum feedback):**
  - Generic "every simulator shop" box with no theme. Match the game's own style.
  - Empty shelves, one item per shelf, flat grey parts.
  - A sign that is just a coloured part with small SurfaceGui text.
  - Tilted signs, no NPC, no visible products.

## 3. Low-poly stylised prop tips

- Silhouette first: a prop must be recognisable as a black shape. Tub = cylinder with a lid lip. Plate = flat disc with a hub. Shaker = cone cap on a cylinder.
- Few big shapes, flat colour. Colour and light carry more than geometry.
- Limited palette with clear light, mid and shadow tones. Saturated for a kid audience.
- Slightly oversized props read as "stylised" and friendly (WoW-style).
- Repetition: build a small kit (3-5 tub types, 4 plate colours, shaker), then repeat. One artist built 160 props but used 50. Reuse beats variety.
- Focal points come from contrast: one brightest, most saturated area (the sign and the lit back wall) inside a calmer frame (brick wall).

## What we build (rules)

Assumes a 5-stud avatar, counter ~3.5 studs high, storefront 24-28 studs wide on the brick wall.

1. **Footprint:** 26 studs wide x 8-10 studs deep. Counter runs ~16 studs wide, 3.5 high, 2.5 deep, 3 studs in front of the back wall. Dex stands behind it, centred.
2. **Back wall = floor to ~13 studs of stock.** Three zones left to right: supplement tub wall (centre-left, biggest), shaker wall + drink fridge (right), plates and dumbbells (left). No empty shelf space.
3. **Tub wall:** 4-5 shelves, each ~2.2 studs apart. Tubs 1.2-1.6 studs tall (oversized). Colour-block by "flavour": each shelf run is 5-8 identical tubs in one colour. Palette: red, blue, gold, green, purple, then repeat.
4. **Plate wall:** a plate tree or wall pegs with 4 colours of bumper plates (red/blue/yellow/green), the largest 3-3.5 studs across. One 2-3 tier dumbbell rack below. A vertical rack of 3-4 barbells. These are the gym signature, so put them on the side players walk past first.
5. **Drink fridge:** 1-2 glass-door coolers, ~6 studs tall x 3 wide, interior lit (Neon strip or SurfaceLight), rows of bright cans. It acts as a lamp too.
6. **Main sign:** "COACH DEX" (or the shop name) across the top, at least 20 studs wide, mounted ~11-14 studs high, straight. Letters at least 2.5 studs tall (headline = double the 1-stud minimum), thick outline, warm light on it. Use kit art or 3D / image letters, never a plain part with small SurfaceGui text, never a code-drawn plate.
7. **Price / menu board:** a lit board behind Dex, centre ~7-8 studs up (just above his head, per the map rules), with 3 big lines (PLATES / PROTEIN / GEAR) plus icons. Each line at least 1 stud tall, readable at 30 studs.
8. **Awning / frame:** a 26-stud awning or roof edge over the front in the game's brand colour (stripes or solid), 1.5-2 studs deep, bottom edge at least 8 studs up (headroom rule). Place sign and boards with BoardPlacer. Two side pillars close the frame. It gives the shop a silhouette against the brick wall.
9. **Counter top:** register, a stack of 3 tubs, a shaker tray, a plate on a stand as the "hero" item. Counter front gets a lit panel or logo, not bare wood.
10. **Lights:** warm (~3000K look, light orange) spot or strip lights on every shelf and on the sign. The back wall and sign must be the brightest spot in the hall. Keep light counts low: Neon strips plus 2-4 real lights. No z-fighting, no overlapping parts.
11. **Christmas touch:** green garland along the awning edge with small warm bulbs (alternating red/gold), a bow over the sign centre, 3-5 wrapped presents (1-2 studs) stacked at one end of the counter or floor. Seasonal pieces stay in a separate model so they can be removed after the event.
12. **Check at player view:** screenshot on a phone-size view from 30 studs. It must read as "big full shop" in 1 second: sign readable, three stock zones visible, Dex visible. If any area looks empty or grey, add repeated stock, not detail.

## Sources

- [Beauty Independent: new supplement store concepts vs GNC / Vitamin Shoppe](https://www.beautyindependent.com/new-supplement-store-concepts-the-vitamin-shoppe-gnc/)
- [Store Brands: GNC debuts new flagship](https://storebrands.com/gnc-debuts-new-flagship-store)
- [Modern Retail: GNC Pittsburgh flagship](https://www.modernretail.co/operations/gnc-unveils-new-pittsburgh-flagship-store-as-it-seeks-to-establish-a-new-retail-identity/)
- [Shopify: retail store layouts](https://www.shopify.com/id/blog/the-ultimate-guide-to-retail-store-layouts)
- [SmashBrand: protein powder packaging (colour blocking)](https://www.smashbrand.com/articles/packaging-design-for-protein-powder/)
- [Progressive Grocer: sports nutrition merchandising](https://www.progressivegrocer.com/grocers-improve-sports-nutrition-consumer-needs-products-evolve)
- [Titan Fitness wall plate rack](https://titan.fitness/products/wall-mounted-4-peg-olympic-bumper-plate-weight-rack)
- [Life Fitness storage racks](https://www.lifefitness.com/en-us/catalog/strength-training/storage-racks)
- [Howard Company: menu board best practices](https://www.howardcompany.com/blog/menu-board-best-practices)
- [Digital signage: typography and viewing distance](https://digitalsignage.com/digital_signage/docs/guides/typography-viewing-distance)
- [Clover: in-store signage best practices](https://blog.clover.com/its-a-sign-best-practices-for-in-store-signage)
- [Bee Swarm wiki: Pro Shop](https://bee-swarm-simulator.fandom.com/wiki/Pro_Shop) and [Map: Noob Shop](https://bee-swarm-simulator.fandom.com/wiki/Map:Noob_Shop)
- [Sportskeeda: Grow a Garden merchants](https://www.sportskeeda.com/roblox-news/all-merchants-in-grow-a-garden)
- [Pro Game Guides: Gym League power-ups](https://progameguides.com/roblox/all-powerup-items-in-gym-league-roblox/)
- [DevForum: Simulator shop help](https://devforum.roblox.com/t/simulator-shop-help/1621834), [Simulator shop ideas](https://devforum.roblox.com/t/simulator-shop-ideas/2421930), [Suggestions for my low poly shop](https://devforum.roblox.com/t/suggestions-for-my-low-poly-shop/371063)
- [DevForum: SurfaceGui unclear at distance](https://devforum.roblox.com/t/surfacegui-not-being-able-to-be-seen-clearly-in-far-distancestuds/1891319)
- [Game Developer: how to make low poly look good](https://gamedeveloper.com/design/how-to-make-low-poly-look-good)
- [80.lv: Emek Can Ozben low poly environment](https://80.lv/articles/emek-can-ozben-low-poly-environment)
- [Rocketbrush: low poly art in games](https://rocketbrush.com/blog/low-poly-art-in-games)

## Sign study (8 Dec, owner: the flat dark rectangle + gold border + text sign is "very placeholder")
Real shop signs:
- **Channel letters:** each letter is its own 3D box, with a coloured face, a deeper "return" side in a darker tone and a trim cap round the face edge. Usually lit from the front (or a backlit halo). Mounted on a raceway or backer panel.
- **Backer panels:** shaped aluminium with visible fixings, never a plain slab.
- **Marquee signs:** a row of exposed bulbs round the edge (the classic theatre / old-school iron-gym look). LED bulbs today.
- **Gym and fitness storefronts:** chunky front-lit letters plus a smaller secondary line for the services.

Sources:
- [FASTSIGNS channel letters](https://www.fastsigns.com/products/exterior-signage/channel-letter/)
- [Yellowpop channel letter tips](https://www.yellowpop.com/blogs/news/design-tips-for-creating-stand-out-channel-letter-storefront-signs)
- [Frontsigns marquee signs](https://www.frontsigns.com/?p=72965)
- [Signs of the Times, marquee bulbs inside channel letters](https://www.nxtbook.com/nxtbooks/STMG/sott_201708/index.php?startid=52)

Roblox:
- Roblox's own [neon sign tutorial](https://create.roblox.com/docs/tutorials/use-case-tutorials/modeling/create-neon-signs) builds a shaped backboard + border and imports **3D text as a mesh**. Studio has no 3D text, so the good sims model it outside Studio.
- A SurfaceGui on a flat plate is the tell of a placeholder.

**Rules for our sign:**
1. Letters are a real extruded mesh: gold face, darker orange return, dark outline layer behind them (our outlined-text look in 3D).
2. Shaped steel backer with a chamfered edge in a lighter steel and hex bolts. The silhouette is a banner with pointed ends and a weight-plate emblem breaking the left edge.
3. Marquee bulbs along the straight top and bottom edges: Neon, one soft PointLight for the whole sign.
4. It hangs for real: ceiling rods with plates, clamps on the backer.
5. The services line is a separate smaller plate hung under it, with raised cream letters.
6. Grey-box test: with the colours removed, the silhouette, depth, bulbs, bolts and emblem must still read as a made object.
