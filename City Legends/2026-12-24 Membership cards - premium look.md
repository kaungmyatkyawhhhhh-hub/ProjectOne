# Membership cards - premium look (24 Dec 2026)

Owner, about the VIP desk in the gems museum: "These have nothing and gradients only, we should make it look like premium card".

![[2026-12-24 Membership cards - before after.jpg]]
![[2026-12-24 Membership cards - the three pictures.jpg]]

## What changed
- The three plain colour boxes are now pictures of heavy metal cards, rendered by us in Blender.
    - **Gold:** brushed gold, fine engraved line pattern, a padauk flower.
    - **Platinum:** brushed steel, a lotus on a dark disc, a frame line, one blue stone.
    - **Black:** matte black, a gold flame sun, gold frame and corner petals, a red stone in a ring of small clear stones.
- Each card is richer than the one before, so you can tell the dearest without reading.
- The player's name and a member number (last 8 digits of the Roblox user id) are live text on the card. A very long name ends in "...".
- The cards tilt and stand out over their panels, with a soft light behind. One light sweep runs over your own card (off in low-end mode and Reduced Motion).
- Your card: gold outline + YOUR CARD. Lower cards: INCLUDED. Too little cash: dark button.
- A fast double tap can no longer send the purchase twice.
- Prices, discounts and the server are unchanged.
- Our own logo and a plain chip only: no bank, card network or company marks.

## What makes real metal cards look expensive (from 10+ photos)
1. The light is one broad soft streak: the face goes dark to bright to dark. It is not an even colour fade.
2. Engraving is crisp and one depth: darker inside, a thin bright lip on one side, same colour as the metal.
3. The polished edge catches a thin, almost white line, and you can see the thickness.
4. Restraint: lots of empty metal, small letters, a small flush chip, the pattern in one place only.
5. Black is never pure black: a fine matte grain, with gold only in thin lines.

Reading: [Entrust](https://www.entrust.com/resources/learn/metal-card-innovation-types-and-materials), [Money](https://money.com/dollar-scholar-metal-credit-cards/), [ABCorp](https://abcorp.com/card-resources/metal-card-manufacturing-guide/). The photos were only looked at, none were copied.

## Three polish passes
1. The light was flat and the gold looked beige: new studio lights with one bright band.
2. Too bright, black looked grey, corner ornaments looked like leaves: darker, deeper black, new petals.
3. The flower on the gold card looked olive, and the name ran into a corner ornament: warmer flower, text moved.

## Where it is
- Picture: `rbxassetid://106772548003250` (Image, approved), file `Games/CityLegends/imports/ui_pack/cards/cards.png`, 512 x 1024, each card 512 x 341.
- Window: `openVip` in `Games/CityLegends/src/client/LuxeClient.lua`.
- Maker script: `Games/CityLegends/tools/ui_pack/cards.py` (`maps`, then `render` in Blender 3.6, then `sheet`; the commands are at its top).

## Checked, and not checked
- Preview drawings on phone, small phone and PC, in English and Burmese: nothing cut.
- Buying in the preview: double tap + a tap on another card = one server call; an upgrade after it works.
- **Not checked:** the real game. Still to look at there: the letters on the tilted card, the light sweep, and Burmese letters.

See also: [[2026-12-24 Myanmar City GUI - built]]
