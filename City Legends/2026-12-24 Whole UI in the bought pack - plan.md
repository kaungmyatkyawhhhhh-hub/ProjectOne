# Myanmar City: the whole UI in the bought pack (24 Dec 2026)

> [!warning] REPLACED for the look (24 Dec, later the same evening): [[2026-12-24 The look - smoked glass, carbon weave, photos]]
> No colour per window, no pack at full strength everywhere, no studs. The owner: "the colorful gui's dont fit a realistic game". Windows do turn in 3D now.
> **Still true here:** the table of motions, the points on Burmese, weak phones, reduced motion and true words.

Owner, 24 Dec, after the tower defense game's menus: "i think city legends need the entire pack things like in the tower defense game, there is every animation and motion effects and interactive animations and every thing for GUI and the colors of it are so great too, and that session just used the entire UI Pack, it didnt even make their own one or customize and it still outperforms the guis".

> [!important] (First change, replaced too: see the box above.) Changed the same evening (24 Dec): the pack's motions yes, its stud look no
> The owner, on seeing the pack's picture again: "This is more of a simulator GUI, but we are a jailbreak-type of game", "That pack is the BEST like the TOP 1 Simulator GUI's and kids love those" and "I already advertised on social media, the game is gonna be the most realistic myanmar game and its actually gonna be fun instead of like roleplaying".
> Claude's reading: a game advertised as the most realistic one can't wear stud textures, LuckiestGuy letters and rainbow cards. So Myanmar City gets: the clean kit (dark panel, black outline, Builder Sans), **one solid colour per window** (the table below) in place of gold everywhere, green = buy / yes, red = X, gold only for money, legendary and crates, and **every motion of the table below**. Pictures inside are real renders of the game's cars and houses. The pack stays the right choice for simulators and the tower defense game.
> Not taken over: the window that turns in 3D (it needs its own 3D screen in front of the camera, which is a risk a week before release and is off on weak phones anyway); windows spring, slide and follow the cursor a little instead.

**So: use the pack as it is, at full strength. Do not redraw it, do not tone it down, do not turn it black and gold.** This replaces the look of `2026-12-24 Pack tricks GUI - drawings.md`, `Crate shop and dealer - drawings.md` and the line "studspack: does not fit" in `Bought UI packs - what is in them.md`. What each screen holds, where it is and how it works stays as built.

![[Pack UI kit 24 Dec/What it must look like.jpg]]
Top left: the pack's own picture. The rest: the tower defense game, in Studio. The owner's favourite, the chest window: `Pack UI kit 24 Dec/Owner picture - chest window.webp`. Every window of the pack: `GYM ARC/Art/Bought packs/Studspack windows.png`.

**All other packs are allowed too** (owner, same evening): [[Packs for every game]]. Here: the layouts of CRATES GUI (Import Crates) and MERCHANT GUI (Night Market) in this skin, rank icons for police and jobs, keyboard keys for the PC hints. The rank icons and keys lie in `Roblox Playbook/Free packs/`.

## What to take (folder `Pack UI kit 24 Dec`)
- **`Studs.luau`: the look and the 3D window, ready to use.** Picture numbers for 12 colours and the title bars, letters (LuckiestGuy, black outline, black copy under it, shade), plates, windows, the plane that tilts. Copy it in as a module.
- **`Motion pieces from the tower defense Hud.luau`:** the motions, to copy from.
- The pack file itself is not here: this vault is public. The picture numbers are enough.
- Keep this credit in the code: the tilting window is an idea from "3D Ui Pack", made by SLICE, shared by CYBER. The pictures: ZED, "Studspack", bought by the owner.

## How
`PackKit.lua` is already the one style file behind the menus. **Keep its function names and swap what is inside,** so the screens change together: `piece`, `button`, `slant`, `card`, `window`, `open`, `sheet`, `side`, `skin`, `badge`, `bar`, `text`, `LOOK`. Then look for screens that still draw themselves (`DealerMenu`, `MarketKit`, `UIStyle`, `CrateShopUI`, `CrateOpening`) and bring them over too. **No mixed looks:** when it goes in, every screen has it.

(Replaced: no window has a colour of its own any more.)

| Window | Colour of its bar |
|---|---|
| Shop, crates | orange |
| Cars, dealer, map | blue |
| Goals, jobs, rewards, daily streak | cyan |
| Houses | green |
| Night Market | purple |
| Settings, more | grey |

Cards: the colour of the class or rarity (common green, rare blue, epic purple, legendary orange, top one rainbow). Buy and yes = green. X and no = red. Locked or done = the same picture, dark. The car or item breaks out over the top edge of its card, a black fade at the foot holds the name.

## Every motion (all of them, not a pick)
| When | What happens |
|---|---|
| Window opens | swings up from 24 degrees in 0.42 s, springs from 88 to 100 % in 0.2 s, the world goes blurry, the title icon spins in (0.5 s) |
| Window is open | tilts to the cursor: 5 degrees sideways, 3 up and down. On a phone it sways slowly by itself |
| Cards | come one after the other, 0.05 s apart, from 80 % with a spring |
| Pictures on cards | float a little in front and move against the tilt |
| Cursor on a button | grows up to 5 % with a small spring, never into its neighbour |
| Press | sinks to 92 %, springs back in 0.12 s, click sound |
| The main button | a light runs over it every 3 seconds |
| Getting money | 7 coins fly to the money, a rising tick for each, the number counts up |
| Bars and stars | fill smoothly, never jump |
| Buying, picking | the picture hops (86 to 100 %) |
| Crate | shakes while the server answers, flash, the name lands from 170 %, ten cards pop in one by one with rising notes |
| Message | springs in from 90 %, fades after 1.6 s |
| Big news | a band opens from the middle, the words land on it |

## Myanmar City's own points
- **Burmese:** LuckiestGuy has no Burmese letters. Use the present Burmese letters with a thinner outline (thick ones run into the stacked signs) and leave the room they need. Check every window in both languages.
- **The game's name stays the drawn logo,** never typed letters. No real car names or badges.
- **While driving** the buttons wear the pack too, but flat: no tilt, no blur, nothing that moves in the way of the road. The dial stays readable.
- **Weak phones:** blur off, and no tilt if the frame rate drops; springs and colours stay. The tilt runs only while a window is open. Compare frames and memory before and after.
- **Reduced motion:** everything stands still, as in `Studs.turn`.
- **True words only:** the pack shows SALE, 50% OFF and RESETS IN. Only where it is really so.
- Money, prices, chances, saving, tap areas and hidden names (`CityLegends_v1`) do not change.

## Try first
1. **Do the pictures load?** They belong to another account's group. Put all numbers of `Studs.luau` in one test screen in a Play. If some stay empty, tell the owner which; they have copies on their PC.
2. Then ONE window, the shop, beside `What it must look like.jpg`, on a phone and a PC. If ours looks weaker, find out why before going on.
3. Then all the others.

## Done when
Every screen in one picture sheet, phone and PC, English and Burmese; no script errors; all motions seen in a Play; someone who did not build it compares it with the pack's picture. Not published: the owner decides. Report with the receipt line.
