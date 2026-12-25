# Small fixes of 24 Dec 2026: words, units, colours, map pieces

Things too small for a note of their own. All are in Studio (place version 2761), none is published yet.

## Words
- The words were split into two files because Studio refuses a script over 200,000 bytes: `Strings.lua` (about 138,000) and `StringsMore.lua` (about 104,000). New words go into the second one.
- Phones get their own wording where a key was named (TAP, never PRESS E).
- **About 900 Burmese lines are marked for the owner's eye.** They were written by Claude and nobody else has read them.

## One number, one value on every screen
Speeds and 0-60 / 0-100 times follow the player's unit everywhere (`UI.speedText`, `UI.sprintText`). Still in one fixed unit: the cards at speed traps, the police camera's banner, the message "clocked you".

## Car colours
- A car's picture has the colour of the car you get. The colour is the model's own real paint (`Cars.Color`).
- Six imported models came without paint and are painted by the game: Ronin CT9A and CZ4A, Pleiad GC8, GDB and ZC6, and the Horizon R35 Zenith.
- **For the owner:** three judges called the hypercar "a Lamborghini" just from its shape.

## Driving
- CAR menu: the tiles lay themselves out for what is shown and stand beside the dial.
- An empty tank stopped the engine and phones had no way back. Now the gas pedal starts it when there is fuel again.
- The menu's map is the only map. A second one was taken out (owner: "simple is better than complex btw.").

## Map pieces
- **Empty ghost building by the spawn:** a building shell stood there with nothing in it. It is gone, and a keep-out box `kabaraye_lake_ghost` keeps it away. Trap: the tool `KabarAyeLakeside.luau` deletes every box whose name starts with `kabaraye_lake` when it is undone or rebuilt, and doesn't make this one again.
- **Old billboards:** the six of 21 Nov wait in `ServerStorage.Billboards_old21Nov`. Delete them before the final save ([[2026-12-24 Billboards - real prints, off the roads]]).
- **Plaza edge:** [[2026-11-27 Myanmar Plaza front - current design, off the road]], last part.
- **Palms:** [[2026-12-24 Trees - realistic]], part "Palms".
- **Gems hall:** [[2026-12-24 Gems Museum inside - real photos and rebuild]].

## Chat window over the left buttons
The owner switched the place to Roblox's new chat (live in 2833). **That alone did not help:** the new window opens in the same corner, over CARS, JOBS, SHOP and the cash, and takes their taps. Measured 26 Dec in Play: a click on JOBS with the chat open did nothing. On PC the chat even starts open.
Fixed in `client/Main` (saved in 2837):
- **Phone:** the window opens in the empty space under the buttons (`VerticalAlignment = Center`), between the cash and the steering. JOBS opens with the chat open.
- **PC:** the chat starts closed; its icon or `/` opens it. Open, it still lies over CARS, JOBS and most of SHOP; MENU stays free. A full fix = the four buttons in a row like on the phone, which changes the approved drawing: the owner's choice.
- **Both:** the chat is away while a menu or window is open.
Not checked on a real phone (the size of Roblox's window there is an estimate).
