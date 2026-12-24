# Road sign GUI: the new look without slop (24 Dec 2026)

Owner: "doesnt city legends GUI look ai generated", then "it dont matter about AI, it matters if it looks slop".
**REJECTED by the owner the same day: "it look so bad now, it dont fit our game style". Do not build.** Use [[2026-12-24 The look - smoked glass, carbon weave, photos]].

![[Road sign GUI 24 Dec/Before and after.jpg]]
(Before: the driving screen is the real game on 27 Nov. The old shop picture is the real shop with my gold icons put in.)
![[Road sign GUI 24 Dec/Main menu.jpg]]
![[Road sign GUI 24 Dec/Phone - driving.jpg]]
![[Road sign GUI 24 Dec/Phone - shop.jpg]]

## What was slop
Same dark rounded card everywhere, gold glow on everything, tiny grey text, shiny icons that fit any game, mostly empty cards.

## The rule: every piece is something you see on a Yangon street
| Piece | Comes from | Colour |
|---|---|---|
| Main menu | green direction sign, Burmese over English, arrows | #0b6b45, white |
| Driving buttons | blue street-name plate, a word and no icon | #1d4f9c, white |
| Shop | painted shop boards, one flat colour each, huge number | yellow #f5c21b, blue, green, cream #f4f1e8 |
| VIP and cash | black number plate | #0d0d0e, #e9e9e6 rim |
| Level bar | red and white kerb | #b3202a, #d9d6cf |
| Goal | yellow road sign | #f5c21b, black text |

Font: Highway Gothic (`Enum.Font.Highway`), Builder Sans for small text, Noto Sans Myanmar for Burmese.
**Never:** gradients, glow, glass, gold outlines, shiny icons, text under 11 px on a phone.

## Build order (after the owner's yes)
1. Driving screen, 2. main menu, 3. shop, 4. crate shop and dealer in the same look (their black and gold drawings from this morning need redrawing first; the layout stays).
- All of it is plain Frames, UIStroke and text: only the car picture needs an image. Light on cheap phones.
- Goals, rewards, despawn, chauffeur, house and streak move into Menu. Red number = something to claim.
- Prices come from the game (GetProductInfo), never typed in. Owned items say OWNED on the price tag. Garage Space still says NEED A HOUSE.
- The Starter Pack picture must be a car from the pack (AE86), never a supercar.
- Keep "Press F to start", gear, fuel or battery and car level: these are missing in the drawing and need a place.

## Not checked
Not built or tried in the game. Gamepad, tablet, night, and long Burmese words on the boards not checked. Burmese words come from the game's own list; some there are still marked "check".
