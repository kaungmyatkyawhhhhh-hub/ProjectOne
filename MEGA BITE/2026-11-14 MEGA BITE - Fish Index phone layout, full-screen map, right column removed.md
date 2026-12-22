---
date: 2026-11-14
tags: [mega-bite, ui, phone, settings, world-map, index, shop, hud, change-log]
---
# MEGA BITE: the phone UI pass (Settings, World Map, Fish Index, Shop, right column)

All steps of [[2026-11-14 MEGA BITE - UI pro pass (windows on phones, audit + plan)]] (14 Nov). Settings, World Map, Fish Index and Shop all have a phone layout.

## Current state
**The place was not saved** (as of 14 Nov). "Phone" = touch screen held sideways (short side ≤ 500). PC and console keep the old layouts except where noted. All checks were in Studio Play (devices emulated, windows opened through the bus).

**Not checked:** a real phone, portrait (the game allows Sensor orientation; portrait gets the one-column Settings and will be small), and anything needing a finger or button press: dropping a pin, REMOVE PIN, pinch/drag/zoom on the map, Index grid and Shop scrolling, buying, equipping, carousel swipe, the Codes box with the keyboard open.
**Still to do:** audit Fossilize, the x2 EXP offer and the 3D reveal (event-driven, need a test trigger).

## Settings
Before: the 560×390 window was shrunk to ~280 px of height (×0.58 on a Galaxy A06, ×0.67 on iPhone 17 Pro): 8.7 px words, 17 px toggles.
Phone layout: two columns (Colour-blind / UI size / Shake / Vibration left; Music / Sounds / Codes right), a 780×266 window that **fills** the screen, rows 48, words 18, short labels, UI size pills SMALL / MID / BIG. Switches live if the screen changes. Tablets get finger-sized pill tap areas.

| Device | Layout | Scale | Smallest text | Smallest tap | Audit |
|---|---|---|---|---|---|
| Galaxy A06 705×338 | phone | ×0.78 (was ×0.58) | 14 px (was 8.7) | 39–40 px (was 17) | 0 errors; taps < 44 warned |
| iPhone 17 Pro 750×381 / iPhone 13 | phone | ×0.84 | 14 px | 41–43 px | 0 errors |
| iPad 10th gen | one column | ×1.30 | 19 px | 50 px | ok |
| Xbox | one column | ×1.57 | 24 px | 45 px | 0 / 0 |
| PC 976×584 | one column | ×1.00 | 15 px | (mouse) | 0 / 0 |

Code: `MB_Settings` builds rows with `build(mode)` from `GEOM` (`desk` / `phone`) and `LAYOUT`; each row's icon wiggle uses its own icon (the old search found the other column's); 64-unit tap area on the X. `UIKit.AttachScale`: a window with the attribute `FitFill` fills the screen (up to ×1) instead of also shrinking to BaseScale; windows re-fit when their Size changes. Backups `ServerStorage.MB_Settings_prePhoneLayout_14Nov`, `UIKit_prePhoneLayout_14Nov`.
![[iPhone 17 Pro Settings - phone layout.jpg]] ![[PC Settings - desk layout (unchanged).jpg]]
(`A06 Settings - phone layout.jpg` was taken one fix earlier, before the MID label and wider pills.)

## World Map: a full-screen sea chart (every device)
Owner: "make map like fits screen like deepwoken map cuz rn the map is so small". This replaced a phone-only layout made earlier the same day, which left the map small.
- One layout everywhere: a thin navy-framed chart over the whole safe area; the world circle as tall as the screen allows, capped at 760 px; title, red X, zone chip and six landmark cards on the right (two columns when there's room, one on PC and iPad); zoom buttons in the circle's bottom corners; REMOVE PIN at the end of the zone row.
- Region names show on big maps (≥ 380 px) and when zoomed in; a landmark icon on a name pushes the name above or below. Zoom, pan, pins and chests code unchanged.
- Carried from the earlier pass: invisible 60-unit tap area on each landmark icon (top one wins where they overlap; zoom to separate), 64-unit on the X, landmark cards with name + "Chest FULL" / refill time / hint.

| Device | Circle before | Circle now |
|---|---|---|
| Galaxy A06 | 164 px | 254 px |
| iPhone 17 Pro | 174 px | 295 px |
| PC 976×584 | 321 px | 490 px |
| iPad 10th gen | 353 px | 723 px |
| Xbox 1080p | 555 px | 760 px |

Audit: 0 errors on every device; text ≥ 14 px, taps ≥ 49 px on phones (zoom 55×49). Code `MB_WorldMap` (`applyLayout(mode)`, `rowLayout`, `setPinButtons`). Backups `ServerStorage.MB_WorldMap_preFullScreen_14Nov`, `MB_WorldMap_prePhoneLayout_14Nov`.
![[PC World Map - full screen chart.jpg]] ![[A06 World Map - full screen chart.jpg]]
Earlier phone layout shots: ![[iPhone 17 Pro World Map - phone layout.jpg]] ![[A06 World Map - phone layout.jpg]]

## Fish Index
Before: the panel is anchored left, so never fitted; on the A06 it stayed ×0.67 and ran off the bottom (10–13 px words, tabs 18 px).
Phone: a 530×300 panel filling the height (×0.79 A06, ×0.88 iPhone 17 Pro); the 16 fish in rows of 6 that **scroll** (ScrollingFrame; on PC the canvas is the frame); FISH/SHARKS tabs 1.4× (37–41 px) with the found bar moved right; bigger counter and hint; 64-unit tap area on the X. Tablets keep the PC panel with finger-sized tabs. The layout re-checks when the input type changes (once during a device switch the input read as mouse and stayed in PC mode; the World Map got the same fix).

| Device | Scale | Tabs | Fish tile tap | Audit |
|---|---|---|---|---|
| Galaxy A06 | ×0.79 | 37 px | 58×63 | text ≥ 14 except the hint line (~12 px) |
| iPhone 17 Pro | ×0.88 | 41 px | 64×70 | 0 errors after fixes |
| iPad | ×1.30 | 44 px | — | 0 / 0 |
| PC | ×1.00 | — | — | 0 / 0 |

Backup `ServerStorage.MB_Index_prePhoneLayout_14Nov`.
![[iPhone 17 Pro Fish Index - phone layout.jpg]]

## Shop
Before: fitted to the short height (×0.72 on the A06): 9–12 px words, tabs and side-card price buttons 24 px, banner arrows 18×21, X 35×39.
Phone:
- **Fitted by width** (the list scrolls): ×0.86 A06, ×0.91 iPhone 17 Pro. `fit()` uses `min(v.X/820, v.Y/300)`.
- Tabs 1.55× (45 px) in a top bar of 76; X 1.15× with a 64-unit tap area (every device). Card price buttons 1.25× (44 px), cards 230 tall, side cards 96.
- Words ≥ 17 units (14.6 px on the A06) with short wording ("Pearl bubbles", "Glows bright", "Warm embers", "x2 every fish", "Fish on map"…; hints "No loot boxes", "Looks only", "No fight boosts"). A hint that doesn't fit its half of the header uses the short form (all devices).
- The featured banner and the two side cards are each one big button (side cards 83 px); the price pill is only a picture.
- Banner arrows 54 units (46 px) on a bigger pill, art moved up, on **every touch screen** (iPad had 34 px).

| Device | Layout | Scale | Smallest text | Smallest tap | Result |
|---|---|---|---|---|---|
| Galaxy A06 705×338 | phone | ×0.86 (was ×0.72) | 14.6 px (was 9.3) | 44 px (was 18) | 0 small, 0 off screen |
| iPhone 17 Pro 750×381 | phone | ×0.91 (was ×0.83) | 15.5 px | 46 px | 0 / 0 |
| iPad 10th gen | wide + touch arrows | ×1.35 | 17.6 px | 45 px (was 34) | 0 / 0 |
| Xbox | wide | ×1.88 | 24.5 px | 47 px | 0 / 0 |
| PC 976×584 | wide (unchanged) | ×1.16 | 15 px | (mouse) | 0 / 0 after the hint fix |

Code `MB_StoreUI` (`fit`, `onFit`, `applyMode("phone"|"touch"|"desk")`, `CloseHit`). Backup `ServerStorage.MB_StoreUI_prePhoneLayout_14Nov`. After closing, blur and `MB_HeroOpen` are 0.
![[A06 Shop - before phone layout.jpg]] ![[A06 Shop - phone layout.jpg]] ![[A06 Shop - phone layout, skins.jpg]] ![[A06 Shop - phone layout, side cards.jpg]] ![[iPhone 17 Pro Shop - phone layout.jpg]] ![[iPad Shop - touch arrows.jpg]] ![[PC Shop - desk layout (unchanged).jpg]]

## Right column removed (PC and mobile)
Owner: "on mobile, these are gonna be pretty annoying so just remove those 3 buttons in both pc and mobile".
- COMING NEXT tiles (next ability / FOSSILIZE / PVP) off everywhere. Bring back with `SHOW_COMING_NEXT = true` in `MB_HUD`.
- The "tile flies into its button" unlock show only runs while they're on; ability unlocks still get the HUD's other celebration. The PVP tile was only a toast ("RED TRENCH: swim past the reef edge").
- Backup `ServerStorage.MB_HUD_preNoRightCol_14Nov`.
![[A06 HUD - right column removed.jpg]]

## Lesson: the 3D hero card got blurred (fixed)
The Shop and Index hero card is a real 3D card in front of the camera and turns window blur off, but closing ANOTHER window (Map → Index, or M with the Index open) let `K.Backdrop` turn blur back on over it. Fix: `HeroCard` counts itself open with the `Lighting` attribute `MB_HeroOpen`; `K.Backdrop` keeps blur off while it's set. Backups `ServerStorage.HeroCard_preBlurFix_14Nov`, `UIKit_preBlurFix_14Nov`.

## Seen, not from this work (14 Nov)
Failed asset loads: the new Piranha skin textures in `GameConfig` (Lantern 75990353384769, Ember 135651012473635), probably still in moderation; and `rbxassetid://108714310651768`.
