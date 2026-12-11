# North Star stand + preview fix (9 Dec, north-star)

Owner (via founder): "the display character of north star pack is floating, his head kind of blocks the price tag. and also in the preview, the character look so bad and animations are so bad too".

## Offline notes before the Studio hold
- The preview is NOT a ViewportFrame: LimitedShop builds a hidden booth (avatar copy + real FX, own key/rim/fill lights, camera bound after the camera step). So the fix is pose, animation, light and framing, not a ViewportFrame swap.
- Reference: Blade Ball limited bundle (`Art/NorthStarDragon/study/bladeball_aura_showcase_sheet.jpg`, top row 3rd): dark backdrop, the item fills the middle, strong rim glow, the effect is always moving.
- Stand: the float is in StandV6Client (0.9 ±0.2 studs, 3 s). The price is on the stand's board/header. Fix = lower the float or cap it so the head never passes the price line from the approach side, at 3 distances. Owner pieces don't move.

## In the hold
1. Stand: shots at the top and bottom of the float from the spawn side, eye height, 3 distances. Then fix and repeat the shots.
2. Preview (phone 844x390 + PC): write down what's ugly. Then fix: a breathing idle, a flex/power beat every few seconds with DragonAura.Rep, product-shot light, framing of the full body + serpent + gauntlets. Side by side with Blade Ball / Gym League.
