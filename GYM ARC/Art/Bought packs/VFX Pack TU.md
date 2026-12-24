---
tags: [gymarc, vfx, roblox-ideas]
created: 2026-12-25
---
# VFX Pack TU (bought by the owner, 25 Dec 2026)

For any of our games. The file and its pictures lie in `files/VFX Pack TU/`, **on the owner's PC only** (this vault is public; paid work of someone else). All packs: [[Packs for every game]].

## Safety check (25 Dec)
- Windows Defender, definitions of 24 Dec: nothing found.
- Read as data, never opened in Studio: **no scripts**, no remotes, no web addresses. 291 particle effects, 148 beams, 12 surface pictures.
- "Clean" means nothing was found, not a promise.
- **No licence or maker's name inside.** The owner bought it; keep the receipt or the shop page. Its 151 pictures belong to other accounts: check in a Play that each one loads.

## What is inside
**16 auras** made to go around a character (boxes of 3 to 6 studs wide, up to 7.5 high). "Normal" is empty.
![[VFX Pack TU auras.jpg]]
**Bursts and small effects:** Collect, Rebirth, Speed, MoneyCollect, Upgrade, ElectricShock, Smoke. Plus gold and galaxy pictures for the six sides of a block.
![[VFX Pack TU effects.jpg]]
Drawn by us from the file's own numbers, one still moment each. Not a Studio picture: the beams of Developer and Magical are missing, and real motion looks fuller. My opinion from the drawings: Golden, Celestial, Rainbow, Solar and Diamond are the strongest. Void, Soccer, Magical and Rain are thin.

## How heavy (particles per second while on)
Golden 571, Celestial 416, Developer 294 + 144 beams, Ruby 256, Diamond 240, Solar 231, Disco 230, Party 211, Cursed 166, Hacked 135, Rainbow 112, Void 112, Candy 82, Rain 62, Soccer 18, Magical 16. Developer is too heavy, never use it. Golden on ten players is about 5,700 a second. For phones: about a third of the rate, less for other players, off when far away.

## What for
| Game | Use | Rules |
|---|---|---|
| GYM ARC, after the Christmas publish | Upgrade arrows when a stat goes up, Collect burst for rewards, MoneyCollect for coins, Rebirth burst for a Growth Spurt, ElectricShock for a PR. Golden, Diamond, Solar, Celestial as a base for new auras | Face, clothes and calm areas stay visible (Celestial and Cursed cover the body: thin them out). Our own mesh auras stay the main thing. Rarer looks better. Every aura gives a perk. One picture and the owner's yes before an aura is built |
| Myanmar City | Money landing (MoneyCollect), part fitted (Upgrade), crate opened (Collect) | **No auras on people**, the game is the realistic one |
| Tower defense (LegendsTD) | Auras as looks for special towers, ElectricShock for hits, Upgrade for a tower level, Collect for chests | Many towers at once: low rates |

## How to use it
1. Our own code builds the effect from the numbers in the file (`VFX Pack TU reader/full.py` reads every value; run it on the owner's PC). The file itself does not go into a game.
2. Change colour, rate and size so it belongs to the game. The names Golden, Diamond, Rainbow, Celestial are used by many games: give ours their own names.
3. The bursts have rate 0 or are off: they need `:Emit(n)`. The numbers are in the attributes `EmitCount`, `EmitDelay`, `EmitDuration`.
4. Look at it in a Play on a phone at graphics 1 and on PC before calling it done.
