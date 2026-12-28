---
tags: [city-legends, guns]
created: 2026-12-28
---
# The six real-looking guns in the game (28 Dec 2026)

`tools/guns/real28/GunReal28.luau` puts them into `ServerStorage.GunKit` (undo inside). Seen in a Play, in the hand, at midday: Kite, Monsoon, Cicada, Padauk, stun gun, handcuffs.

- **Moving pieces:** slide, bolt, pump, trigger, hammer and magazine move (measured: slide 0.27 studs, magazine 0.90). First try did not move at all: a part held by a `WeldConstraint` drags the whole gun along. Moving pieces hang on a `Weld` called Slide, the client changes its `C0` (`client/ToolFx.lua`).
- **Hands:** the old models needed a lift, the new ones don't; without it the hands hold the grips.
- Guns are refused while the first drive runs (attribute `Guide`), by rule. For a test: clear it on the server.
- Still weak: the stun gun looks most like a model; the left forearm brushes the Padauk's magazine; the cuff's jaw does not close.
