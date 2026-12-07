# Store target: ChatGPT build recipe (7 Dec 2026)
Image: `store_target_chatgpt.png` (ChatGPT, owner's Plus; Gemini was at its limit). Direction: "Premium Iron Arcade": heavy gym, colour only as light + rim, the art sells.

- **Palette:** window #101319, header #1C2029, card body #222832 -> #101217, steel frame #77859A, inner edge #B8C4D4, depth #080A0E, text #FFFFFF / #D2D7E0.
- **Per pass (rim / glow):** 2X EXP #3DAFFF / #007BFF; 2X COINS #72D97D / #249D45; VIP #FFD66B / #D99A16; AURA PACK #C879FF / #842DE0; AUTO REP #FF6357 / #E52B22; HOLIDAY #91DBFF / #2388BD; EXTRA TRAINER #FFB765 / #C97A23; 4TH TRAINER #E6BA60 / #BA801C. Ordinary rims ~35% dimmer than the concept; only the picked/hero card is strongly lit.
- **Card anatomy:** separate rows for art, name, benefit, price (text never over art). Corners 8, border 1.5-2 (picked 2.5), 4 px depth, art 55-60% of the card, glow 20-35% (picked 45-55%), gap 10-12, padding 8.
- **Price plate:** top edge #B0FF92, face #58D63C -> #39B82C -> #279A21, lip #104B18 (5 px lower), text outline #153315, corner 8, no dome, no full pill. Press: down 3 px, 0.97.
- **Ribbons (flat, on the top edge, never rotated, never over art):** BEST SELLER face #33240D text #FFD76A rim #E9AC32; MOST BOUGHT #881F1B / #FFE08A / #FF6653; 1ST BUY +2 ROLLS #A52920 / #FFFFFF / #FF785B; +1 SLOT, 4TH SLOT #1A1C22 / #FFD76A / #C49036.
- **Hero (AUTO REP):** backlight #FFB42D, spotlight #FFE6AF 18%, radial glow 40%, pedestal #292D35 top #454B55 gold rim #FFD25B, rays 8-12%, sparkles #FFF1BC. Icon ~80% of the panel width. Light stays above the title; benefits sit on dark.
- **Type:** upright heavy for names/benefits; metallic only for STORE and the hero title. Names >= 12 px, benefits >= 11 px on 844x390.
- **Motion:** hero icon bob 4-5 px / 3.2 s sine; 2-3 sparkles; hero price shine 0.7 s every 6 s at 20%; picked card scale 1.025 + rim brightens; don't animate all 8 cards.
- **Layout on 844x390:** hero 34%, grid 66%, price plates 32-36 tall, X >= 44.
- **Refine vs the concept:** thinner outer frame, ordinary rims dimmer, no rays on ordinary cards, keep the hero spotlight, upright lettering, other-shop buttons 25% darker.
