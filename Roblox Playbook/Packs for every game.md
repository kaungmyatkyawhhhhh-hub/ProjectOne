# Packs for every game

Owner, 24 Dec 2026: "Not just that pack, we can use any packs like i sent so many files like 30+ and we can use for any games including gym arc and myanmar city". And the day's lesson: the tower defense game used a pack **as it is** "and it still outperforms the guis".

**So, before drawing or coding any screen, icon or effect: look here first.** Use the pack as it is, change only what the game needs. It is faster and it looks better.
**The game's promise picks the pack** (owner, the same evening: "the colorful gui's dont fit a realistic game"): a simulator may be bright everywhere, a realistic game takes the dark packs. Show ONE picture of the look before dressing every screen.
Pictures of everything: [[GYM ARC/Art/Bought packs/README|first 4 packs]], [[GYM ARC/Art/Bought packs/New packs 24 Dec|the 18 new ones]]. 22 GUI and icon packs are on record, and since the evening of 24 Dec one effects pack: [[GYM ARC/Art/Bought packs/VFX Pack TU|VFX Pack - TU, with pictures of every effect]].

## Which pack for what
| Need | Take | Notes |
|---|---|---|
| Whole menus: shop, rewards, missions, index, settings, buttons | **Studspack** | Ready as code with picture numbers: `City Legends/Pack UI kit 24 Dec/Studs.luau` |
| Motion: tilting window, springs, coins that fly, cards one by one | **3D Ui Pack** and the tower defense game | Our own code: same folder, `Studs.luau` and `Motion pieces ...`. Keep the credit line (SLICE, shared by CYBER) |
| Crate shop, limited offers | **CRATES GUI** | Arrow title, buy 1 / buy 5, an eye to see what is inside, a strip that can say where crates are not sold |
| Dealer, night market, stock that changes | **MERCHANT GUI** | Time to the next stock, a wide bar at the foot. Take out its product numbers: they belong to another game |
| Simulator buttons and money bars | **Hud** | Buttons with the key letter in the corner |
| Player card: level, time played | **Player Profile Card UI** | Its level is not saved; connect ours |
| Update news | **Button and gui new** (Mr_Wyzoxx) | The layout only |
| Pick a face, skin, hair, name | **CHARACTERCREATIONR6** | The idea only |
| Icons, big choice | **Free Icon Pack v3.1**, then 2.0 | 129 kinds in many colours; commercial use allowed |
| Icons, menus | **3D Ui Pack icons** (by number), Cartoon_Icon_Pack, FreeIconPackV14, Pack Random Icons (by number) | Gifts, keys, gems, cash, gears, baskets, arrows |
| Ranks, leagues, police and job badges | **Rank icons** | 363 badges in 10 colours, free for everything |
| "Press F" hints | **Keyboard keys** | 1,216 keys, free for everything |
| Faces for reactions, moods, chat | **vector-emojis** | 112 |
| Pets, hatching | **Eggs Icon Pack!** | 58 eggs |
| Money lands, something is upgraded, a pick-up | **VFX Pack - TU** (bought 24 Dec): `MoneyCollect`, `Upgrade`, `Effect/Collect, Speed, Rebirth` | Short particle bursts (attributes `EmitCount`, `EmitDelay` on each emitter). Checked 24 Dec: 879 objects, 0 scripts, Defender clean. Build them from the numbers in our own code |
| Auras on a character | **VFX Pack - TU**, folder `Auras` | 16: Celestial, Rainbow, Cursed, Diamond, Solar, Disco, Ruby, Party, Developer, Golden, Rain, Candy, Hacked, Void, Magical, Soccer. 8 to 28 emitters each: too heavy for weak phones as they are, take the 3-4 best layers. `Developer` = 144 beams, never |
| Halloween | **Seasonal Icon Pack** | 10, nothing for Christmas |
| Small extras | Donation (coffee, certificate), rpg tileset (bushes, trees, stones in 2D) | |

## For each game
- **GYM ARC:** VFX Pack - TU's auras are ideas for the aura rolls (our own mesh auras stay the main thing). The approved steel look stays the surface. Window, motions, letters and icons from the packs. Rank icons for leagues, keys for "press F", emojis for NPC moods, CRATES GUI as layout for aura rolls. Uploads only after the Christmas publish, except what the steel menus need.
- **Myanmar City** (owner, 24 Dec: "Pack GUI's beat yours"; no studs: "we are a jailbreak-type of game"). The look: [[2026-12-24 The look - smoked glass, carbon weave, photos]]. From the packs it uses now:
    - **CRATES GUI** and **MERCHANT GUI:** the layouts of the import crates and the Night Market, and their dark glass as the look of every window. Two of the CRATES pictures are used by number: the glass with soft light spots and the dotted light rays.
    - **How the plain look got rich** (owner: "in our gui, it looks super plain and looks nothing compared to the very great stud gui"): put your screen beside the pack's picture and count the layers. The packs have light spots in the glass, rays on the cards, a black and a white edge round each button, light behind the product and a shadow under the letters. A dark colour with a texture alone has none of that.
    - **Studspack:** only its strong button colours (green, red, gold), and only on what you press or must notice. Not its studs, not its coloured windows. Owner: "Ngl the studgui pack colors are good, its just that its colorful everywhere".
    - **3D Ui Pack:** the windows (and the main menu) that stand in 3D and turn, the motions, Montserrat letters. Not its cartoon icons: ours are plain white.
    - Our own on top: a carbon weave on every piece, studio photos of cars and parts.
    - **VFX Pack - TU:** values only, written again in our own code (checked clean, no scripts inside). Built 24 Dec in `client/RewardFx.lua`: money landing (after `MoneyCollect`) and part fitted (after `Upgrade`). Trap: an emitter with TimeScale under 1 shows nothing of a short burst. The crate opening has its own scene. Its 16 auras suit GYM ARC, not this game.
    - Free to use later: rank icons for police and job ranks, keys for the PC hints.
- **Tower defense (LegendsTD):** already in the Studspack. Free: rank icons for the best list, emojis, CRATES GUI layout for chests.

## Rules
1. **One look in one game.** Take many packs, but dress them alike: same letters, same outline, same corners. Two styles side by side is slop.
2. **Pictures and layouts, never the packs' files or scripts** in a place. We write the code.
3. **Three stay out completely:** F2APButton (opens an admin window), the scripts of CHARACTERCREATIONR6 (they send players to someone else's game) and the Pack Random Icons place (6,274 advert scripts). Single icons from that last one are fine.
4. **anime gui pack:** learn from the layout only. It carries the logo of a real game, and using it can get ours taken down. Also no YouTube, Discord, X or Twitch logos.
5. A pack without a licence inside: look at its shop page before its pictures go into a game.
6. Check in a Play that every picture loads. It may belong to another account; then upload our own copy, plain objects only.
7. The pack files are on the owner's PC only (`GYM ARC/Art/Bought packs/files/`), because this vault is public. Exception: Rank icons and Keyboard keys are free for everyone and lie in `Roblox Playbook/Free packs/`. A session that is not on that PC works with picture numbers, or asks the owner to attach the file.
8. New pack from the owner: scan it for viruses first, read it as data, never open it in a Studio with a game. Then add it to the table.
