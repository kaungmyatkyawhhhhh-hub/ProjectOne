# Calm menus: dark steel + gold, v4912 (gui-modern, 25 Dec 2026)
**v4912, saved, not published**, on top of the auras' v4904. Owner: "Use A" (colour style), and about the VIP crown "it looks like u just put a 2d crown on a 3d characters head".

Pictures from the game: `Art/UIKit/calm_steel_25dec/` (v4912 smallest phone, v4912 PC, v4912 VIP card close-ups). The drawing beside them: `COLOUR STYLE A or B.jpg`, left side.

## What changed
- **One table for every colour** (`IconMenus/Paint`): steel, gold, green, red. Every card is steel with a thin gold rim, every title bar gold. In a window only the best thing is gold.
- **Surface:** brushed steel (id 105731980167091) instead of the tread plate, everywhere.
- **Ready / done / locked:** ready = bright gold rim + green button. Done = dimmed + tick. Locked = dimmed + lock. Your Road keeps the word "Reached" and has no ticks (owner, 4 Nov).
- **Rarity:** its colour is the rim and the word, on a steel card.
- **VIP card:** crown on the V of "VIP". Your character is bigger, the whole face shows, and a tall hat makes it smaller instead of being cut. The arms run on behind the button to the card's edge.
- **Christmas:** title bars and the Xmas button stay red until the event ends.

## Seen in Play (temporary data)
- Smallest phone: walking, Shop, Daily (Workout), Christmas (Prizes), Poses, Pass, Your Road, Star Track, Trainers, lifting. PC: Shop, More, Daily (Gifts), Christmas (Days with one day opened, Present), lifting, and 16 windows on sheets.
- VIP card: small body, middle body, big body, tall hat. The arm fix (v4912) was seen with the big body and the hat, on PC.
- 0 script errors on phone and PC.

## Not seen
- More, Daily (Gifts) and the Christmas calendar on the phone (clicks did not reach them there); they use the same layout as on PC. A real phone. A claimed Daily gift.
- The check does not open More by itself. More was only checked by eye on PC.

## Still open (older, not from this change)
- Words under 12 px on the smallest phone: Pass 8 to 10, one task tag in Daily 10, Your Road 10, Trainers 9, Star Track 11. These windows need a new layout, not a new colour.
- The brushed picture can take a few seconds to load the first time; the cards show plain steel until then.
- Fairy Lights Aura's prize picture is an old one.

Goal: menus as calm as the map in one colour style (dark steel + gold), and no flat crown on a real character | Check: `test/calm_look.luau` 22 of 22 windows FAIL on v4904, 22 PASS after (small phone and PC); `test/one_table.py` 67 faults on v4902, 0 now | Verified by: NOT YET, coordinator looks at the pictures, then onboarding | Buffer: two lines | 3D gate: no 3D
