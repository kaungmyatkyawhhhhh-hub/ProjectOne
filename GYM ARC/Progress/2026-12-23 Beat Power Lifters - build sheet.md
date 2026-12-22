# Beat Power Lifters: build sheet

Owner, 23 Dec: "we need to make it like powerlifters", then **"we need to be better than them, not match the level"**.

## Blind test 1 (our painted picture against their real screenshot, one judge each, sides swapped)
| Judge plays | Picks | Sure |
|---|---|---|
| 8 year old | ours | 78 |
| 15 year old | ours | 65 |

**Theirs is better at:** one clear order, open floor, calm screen, believable room, starting small so there is a journey.
**Ours looked cheap or confusing:** Ned pressed against the camera; labels on top of each other; coach + growth box + insult + signs + arrow all at once; "Go lift that bar" (which bar?), "0/3" of what; giant arrow like a free model.
**Both want what neither has:** one lift that looks insanely heavy.

## 1. Walking screen: our own (picture shown to the owner, waiting for a yes)
Owner, 23 Dec, on the first picture: "dont this look like an exact copy of powerlifters". Right: same places for everything. **Banned:** colour button column on the left, coach portrait in a gold ring at the top, stamina and money bottom left, yellow marker, green floor arrows.
Picture: `2026-12-23 Our own screen - barbell and ruler.jpg`, source `Art/UIKit/gui_22dec/own/` (scene.py = sizes, render.py = 3D plates and Dex).
- **The menu is a loaded barbell** at the bottom: each button is a coloured 3D plate with an icon and one word. The bar in the middle is your energy.
- **A height ruler** on the right: you climb it as you grow, past the bosses' faces. Passed ones get a tick; the next one is the goal. It replaces the growth card and the word spurt.
- **Coach Dex leans in** from the side in 3D with one order: place, number, pips. He leaves after a few seconds and comes back for the next goal.
- **A spotlight** falls on the goal machine. No marker, no arrows.
- One goal at a time, no overlapping labels, boss bubbles within 10 studs only and never together with Dex.
- Phone: ruler shorter, above the jump button; barbell between the thumb areas; plates 44 px or more; Dex above the thumb stick.
- Use the real boss heights.

## 2. The insane lift (lifting): our "whoa"
On a new record or a PR attempt, about 3 seconds, can be skipped after 1:
1. **Grind:** the bar bends, plates rattle, arms shake, the camera creeps in, sound drops to breathing and creaking steel.
2. **Lockout:** a boom, floor cracks, dust ring, camera kick, the trained muscles visibly swell.
3. **People:** the nearest NPCs stop, turn and cheer; players near you see it too.
4. Big words: the weight and NEW RECORD. Nothing else on screen.
Bigger records, bigger moment. First one within the first ten minutes. Reduce Motion: no shake. Cheap version for the lowest graphics. Parts that already exist (v4667 effects, swell, floor crack, banner) come first.

## 3. Plates and machines (lifting)
Coloured plates by weight, realistic satin finish, one colour per weight. Muscle picture + percentage at the machine you stand at, only that one.

## Gate: we ship it only when it wins
Real screenshots of ours against theirs, `Art/UIKit/gui_22dec/fun/duel.py`, new judge every time, sides swapped, age 8 and age 15. **Pass: both pick ours at 75 or more, and the 15 year old says ours looks better made.** Then the owner decides.
Freeze 24 Dec 12:00: what isn't ready stays switched off.
