---
tags: [gymarc, research, vfx, plates]
---
# Forge / craft / upgrade moments: what top games do (8 Dec 2026, worker lift-fx)
Owner: "the plate forging animation is so bad". The ask: a short, punchy forge moment (1.5-2.5 s, tap to skip, never blocking repeat buys).

## What plays in GYM ARC now (PlateForgeUI.playMoment, read 8 Dec)
| t (s) | On screen |
|---|---|
| 0.0-0.2 | The whole screen dims to 0.12 (a full-screen button: it eats every tap, including the shop's BUY). |
| 0.0-0.32 | In a 380x260 ViewportFrame: the real plate (PlateLook) drops onto a code-built anvil. The anvil is 3 grey blocks and a wedge. ViewportFrame lighting is flat and dull. |
| 0.32 | Clank (ForgeHit). |
| 0.58 / 0.84 / 1.10 | 3 "hits": no hammer is seen. 12 round UI dots fly from the centre, the plate is tinted toward orange (1/3, 2/3, 1), and the frame jumps 4 px. |
| 1.10-1.65 | The tint fades back to the plate's colour (Neon parts were made SmoothPlastic, so nothing glows). |
| 1.65 | A plain text stamp "<TIER> PLATES UNLOCKED" scales 1.6 -> 1, with the TierUnlocked sound. |
| 1.65-2.35 | Hold. |
| 2.35-2.6 | Fade out, then the Notify toast says the same thing again. |

Also, at the same time: PumpShopClient plays ShopBuy plus a fly-to-inventory icon.

Total ~2.6 s. Tap to skip only jumps to the stamp, which still holds 0.7 s.

Why it reads badly:
- There's no hammer, so the hits are invisible.
- The sparks are flat UI dots.
- Nothing is hot: no glow and no emissive. The tint is a dull orange.
- The anvil looks like a placeholder made of blocks.
- The full-screen dim blocks repeat buys.
- The reveal is plain text, and the toast repeats it.

## References
- **The Forge (Roblox, the top forging game, frames in `f/`):**
  - Pour: molten metal glows hot orange against a dark forge. The only light is the hot metal.
  - Hammer: a top-down anvil close-up with the glowing blade. Each click target = a hit, sparks and a flash.
  - Quench: then a result CARD (item picture, name, rarity colour, stats, Accept).
  - Lesson: **hot metal must actually glow (emissive, on a dark stage), each hit needs a visible strike, the reveal is a card, not words.** ![[f/theforge_close.jpg]] ![[f/sheet_01.jpg]]
- **Pet Simulator 99 machines (Golden / Rainbow / Enchant upgrades):**
  - The pet goes in, the machine shakes and pulses, a burst, and the result pops with its rarity colour.
  - It's short, it's skippable, and a mastery perk even speeds the animation up. Repeat use is the point, so it never makes you wait.
- **Gym League / Gym Monster / UGG weight unlocks:** no animation at all, a toast at most. A short punchy moment is already more than the rivals do. It must stay out of the way of fast buying.

## Rules taken from this
1. One hot thing on a dark stage: the plate glows (Neon/emissive + an EEVEE glow sprite), everything else is dark steel.
2. Every hit shows the hammer arriving, then on the impact frame: a white flash, mesh spark streaks, a 2-3 px shake and a clank.
3. It cools to the tier colour with a hiss + steam, and a shine sweep marks the finish.
4. Reveal = a kit card with the plate, its name in the tier colour, and "+N heavier weights". No separate toast after it.
5. Non-blocking: no full-screen input catcher. Tap the stage to skip; a new buy restarts the moment on the new plate at once; 1.5-2.5 s total.
