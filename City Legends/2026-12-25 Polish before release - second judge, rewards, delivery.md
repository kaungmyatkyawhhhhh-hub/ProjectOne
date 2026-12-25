# Polish before the release: second judge, rewards anywhere, delivery fixes (25 Dec 2026)

Follows [[2026-12-24 Screens - full check]] and [[2026-12-24 Money plan - passes, products, prices]].

**State:** everything here is in the place, saved (version 2800) and seen in Play with no script errors. The code is in the repo.

## 1. The store, after an independent review
A helper that built nothing read the whole store and tried to break it. Three faults were found and fixed, each with a test (`tools/market/money_holes/t8_store.lua`, `t9_receipts.lua`):
- **A purchase that arrives while the save is still loading** now waits up to 60 seconds for it.
- **A gift whose delivery fails** is kept as a spare for the buyer and is used first the next time.
- **A Starter Pack bought by somebody who already owns all three cars** pays cash instead, once.

Every kind of purchase was sent twice with the same receipt in Play: each was given once.

## 2. Calmer offers, after the kid check
2,000 simulated kids of 9 to 16 played the first hour. The shop itself was calm; the offers that open by themselves were not. Changed: no offer in the first minutes, never two cards together, never during a job, and a card leaves after 15 seconds. This is a model, not real kids.

**Pop-ups come in two kinds now** (`UI.popup(text, amount, color, rank)`): news (pay, level, goal done) waits in a line, 1.6 s apart; cut-ups give way to news.

## 3. Rewards and spins from the menu, anywhere
Before, daily rewards and wheel spins only worked at a desk in the REWARDS building. A spin bought in the shop could then not be used where it was bought. They work from the menu now. The building and its desks stay. (The desk rule was Claude's own from 3 Nov, not the owner's.)

**The wheel could show another prize than the one paid.** The page was drawn again after the spin with a new random picture in the winning place. **Lesson: a page that is drawn again after a random draw must show what was won.**

What a spin is worth (from the running game): SPIN $1,911 on average, the weekly SUPER SPIN $13,860.

## 4. Jobs
- **A delivery is no longer lost on a slow connection:** the game asks up to 5 times, half a second apart, and says so if it still doesn't count.
- The DELIVERY JOBS signs are hidden while a parcel is carried (one lay under the way arrow).
- **A big word stayed on the screen in Burmese.** The code compared a label's text with its English words, but the text had been translated. **Lesson: never compare `label.Text`; use a turn counter or the attribute `En`.**
- Signs in the world are translated only if their label has the tag `LangText`.
- The first house (The Harlow, $150,000) had a roof that hung in the air on one side. Fixed.

## 5. The second judge's list (27 pictures; it built nothing)
Phone **7.4**, PC **7.0** out of 10. "One game? Yes."

| What it said | What was done |
|---|---|
| Map, Goals, Settings, More were bare words 18 points high | Four dark buttons beside the big bars, 44 points high |
| HOUSES cards nearly empty | Photos: blueprint with a model house, keys, FOR SALE sign |
| Daily tasks: flat icons and empty areas | A photo for each task |
| Pass photos showed cars | New photos: only what the pass gives |
| All engines had one picture | 15 engine pictures, no two neighbours alike |
| "450 hp" on an engine that gives 180 | "180 hp. Fully upgraded: 450 hp", and "Slower than your engine now" when it is |
| "$100 a paycheck + per task" | "$100 a minute + pay per task" |
| One car had three different 0-60 bars | One formula for all car screens (`UI.speedShare`, `UI.sprintShare`) |
| A white triangle without words on a delivery | The distance stands under it |
| Red X too small on the job card and the starter card | Bigger, and inside the card |
| "17% LESS", "One by one" | "SAVE 17%", "Separately" |
| The clock slider looked live while the server's clock runs | Grey, no knob |
| Block engines and a plank bench behind the car | Gone: tool chests and tyre racks |
| A broken white line under the shop's cards | Most likely the scroll bar: at 0 thickness a turned window seems to still draw it. Made invisible: gone, seen in Play |
| The picked car's name cut in half (PC) | The list is put in place again while the window grows |

![[Menu, houses, jobs (drawn outside Studio).jpg]]
![[Shop and daily tasks (drawn outside Studio).jpg]]
![[Daily tasks - photos (drawn outside Studio).jpg]]

Tools: `tools/ui_pack/menu_photos.py` (the seven photos), `tools/ui_pack/engine_covers.py` (one engine photo in other cover colours).
![[Seven new studio photos.jpg]]
![[Engine covers.jpg]]

**Rule: a car on a pass's photo reads as a car you get. Show only what the pass gives.**

## 6. The third judge (27 new pictures; it built nothing)
Phone **7.5**, PC **7.4** out of 10 (second judge: 7.4 and 7.0). "One game? Yes." Its five must-fix points are built and were seen in Play. Smaller things after it:
- The unused "Set the hour" bar is gone while the server's clock runs. It comes back when you pick a time.
- The fuel window has no empty space when filling up is free.
- A new player's way arrow stands clear of the guide's text.
- "Bank a drift" is "Land a drift" now.
- Closing the delivery card says "The delivery goes on: follow the arrow".

![[In game - main menu, jobs, houses, shop.jpg]]
![[In game - phone screens after the fixes.jpg]]
![[In game - Burmese and PC.jpg]]

**Its wishes, not done:** better engines first in the list, photo icons in the Workshop, clearer words for "R1/5" and "Claim a FOR SALE lot of its tier", say that a SUPER SPIN pays all three prizes.

## 7. For the owner to know: engine swaps are a very good deal
An Apex AE86 ($110,000) with a $35,000 engine reaches class A 741. The $940,000 GT-R has 696. Every upgrade stage on the AE86's own engine costs $702,700 and gives 710. The prices follow the owner's rule of 7 Nov (real prices of real parts), so nothing was changed. On most dearer cars the cheap engines make the car slower, and the card says so now.
