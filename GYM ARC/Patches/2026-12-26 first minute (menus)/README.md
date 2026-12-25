# First minute, the menus part (26 Dec)

**Offline. Nothing in the game, never seen in Play.** For the first update after the publish (owner: "Yes, build it"; plan: `Progress/2026-12-25 New first minute (design).md`). Drawn from the real code: `drawn_offline.jpg` (rows: Galaxy A06, 568x320, small PC; the grey ball stands for the finger picture).

| File | What |
|---|---|
| `First.luau` | new module, goes to `Shared.UI.IconMenus.First` |
| `hooks.luau` | 8 small edits (SideMenu 5, Calm 3): a button stays away until the child has met it |
| `test.sh`, `test_tail.luau` | the checks on 8 screen sizes, and the pictures |

## Switch
LocalPlayer attribute `FirstMinute` = true (the same as the effects). Without it every call does nothing. Needs the calm screen (`IconCalm`). `FirstButtons` = the buttons already met, "Store,Muscles": onboarding saves it and sets it again at the join.

## Calls
```lua
local First = require(Shared.UI.IconMenus.First)
First.Lift(function() ... end)   -- LIFT is there until LiftAway; the function runs on every tap
First.Busy(true) / First.Busy(false)  -- the bar moves / is done. One tap in between is kept and comes at Busy(false)
First.Good(true / false)         -- the best moment: green light behind LIFT
First.Count(1, true)             -- "1!" big and yellow; First.Count(4) white; First.Count(nil) away
First.Fill(0.4)                  -- the first bar, 0 to 1; nil = away
First.Grow(function() ... end)   -- gold GROW! in LIFT's place; runs once; the first 0.5 s of taps are lost
First.Hold(1)                    -- a new scene: taps are lost for 1 s
First.Shout("YOU WIN!", 1.8)
First.Pop("Store", function(tapped) ... end)  -- Store, Muscles, Inventory, Menu: big in the middle, flies to its place, arrow until tapped
First.Pop("Bar") / First.Pop("Boosts")        -- only lets the slim grow bar / the BOOSTS button in
First.Clear()                    -- walked off for good, or the minute is over
```

## What is fixed
- LIFT has one place per screen, sitting or standing, left of Roblox's jump button. At least 148 x 65 px (568x320). GROW has exactly the same place and size.
- PC: click, E, Space or the pad's A lift, but only on the machine. Walking, Space jumps and E stays the prompt's key.
- With a window open everything here is hidden and takes no key.
- Reduce Motion: no breathing, no popping, no flying.
- `Pop` always answers exactly once, also when the tile never comes (after 2 s), so the child is never stuck.

## Open, with the owner of each
- **Lifting:** who hides weight, stamina, Auto, fire %, STOP and CHANGE on the machine while `FirstMinute` is on? MachineHud is not touched here. Without STOP: how does a child get off the bench on a phone?
- **Money:** the coin counter must stay away until Ned's win; it is a TopbarPlus button in TopBarClient. `First.Allowed("Coins")` can answer it, the edit is not written.
- **Onboarding:** order of the steps, saving `FirstButtons`, the tutorial's own lines and arrows off while `FirstMinute` is on.
- Not built by anyone I know of: the fight bar with the two faces (frame 8), the POWER BAR card (frame 10).

## Look at in Play
The finger on GROW and LIFT; LIFT against the jump button on a tablet; Pop's flight; E on the bench (a prompt nearby must not fire too); words on 1920x1080; the hooks on the live SideMenu (fitted on a copy of 24 Dec plus my own later patches).
