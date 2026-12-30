# The Sedona Drop (30 Dec 2026)

Owner: "how about like a something to get money from sedona. like jailbreak and southwest florida stuff." Then: "if u drive it off, u get free car which ruins our economy" (the valet idea is dropped: no guest cars, cash only) and "it needs to be as interesting and exciting as jailbreak".

**In one line:** a rope up the front of the hotel, jewels in the dark rooms, lights that go on and off, the star of the house that wakes the hotel, then down and away.

## How a round goes (alone, about 50 s and the drive)
1. The orange rope hangs beside the arches. One press: the winch pulls you up ten floors.
2. Stick or WASD = along the wall, jump = kick off (past a lit window, 8.5 studs out, nobody sees you there).
3. Eight blue stones, one gold star. A room flickers before its light goes on. In the light for 0.3 s = seen.
4. The star is held for 0.9 s; taking it, being seen or 75 s on the clock sets off the alarm: two stars, police players are told.
5. The floors light up from the top and come down after you. In that light the bag gets lighter (never under 40%).
6. On the ground: run to the car, bring the bag to the drop-off. The hotel is shut for five minutes.

## Numbers (`shared/SedonaData.lua`)
Full round $6,176 at level 20 = about $3,500 a minute with the drive (the bank: 3,350); an hour of only this = $1,440 a minute. Test: `tools/market/money_holes/t13_sedona.lua` (22 checks, cheats included). Off switch: `Config.Robberies.Sedona`.

## Found by playing it
- The rooms' light was a solid block: now two soft sheets that fade out.
- The watchdog put the driving buttons back after 6 s; the start height was inside the bay window; the star was taken by passing it.
- The roof over the walk to the door runs up to the wall: the rope slides you round it.
- A test player that only sees lit windows and stones took three stones in 8 s and was seen after 12 s. Hard enough, fair enough; the owner has not tried it yet.
- Edit pictures do not show prompts; `require` in a test call gives another copy of the module, so tests read the screen.

## Sounds
All Pro Sound Effects recordings by ID (`ConfigSounds`, names `Sedona…`): seat belt latch (clip), cordless drill (winch), rope slide, foot stomp, hotel light switches (real ones), bell tree for the star. Not heard by the owner yet.
