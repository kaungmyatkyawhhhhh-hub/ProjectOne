# First minute, the menus part (26 Dec)

**Offline. Nothing in the game, never seen in Play.** For the first update after the publish (owner: "Yes, build it"; plan: `Progress/2026-12-25 New first minute (design).md`). Drawn from the real code: `drawn_offline.jpg` (rows: Galaxy A06, 568x320, small PC, 1920x1080; the grey balls stand for the finger picture; the two plates of the fight bar are empty, their live heads can't be drawn offline).

| File | What |
|---|---|
| `First.luau` | new module, goes to `Shared.UI.IconMenus.First` |
| `hooks.luau` | 8 small edits (SideMenu 5, Calm 3): a button stays away until the child has met it |
| `test.sh`, `test_tail.luau`, `sheet.py` | the checks on 8 screen sizes, and the pictures |

If this page and onboarding's (`Patches/2026-12-26 first minute (onboarding)/README.md`) disagree, theirs counts.

Switch: LocalPlayer attribute `FirstMinute` = true, the same as lifting's and the effects'. Without it every call does nothing. Needs the calm screen (`IconCalm`).

## The one call I need from each
| Session | Call |
|---|---|
| **lifting** | `FirstRace.Progress.Event:Connect(First.Race)`: it already sends (yours, his, goal), so this one line is the fight bar. LIFT calls your `FirstLift.Lift` by itself; `BindButton` is not used |
| **onboarding** | **`First.Met.Event:Connect(function(id) ... end)`**: a button was met, please save it. Your server writes `FirstButtons` ("Store,Muscles"), set at the join before `FirstMinute`; I only read it |
| **money** | a function **`buy(): boolean`** for `First.Card`: true only when the server really gave the bar. Today: remote `Buy, "Coach", "Bars", id`, then wait for `data.bar` = 1 (a few seconds at most) |

## All calls
```lua
local First = require(Shared.UI.IconMenus.First)
First.Lift()                     -- LIFT is there until First.LiftAway(); its tap is FirstLift.Lift
First.Count(1, true)             -- "1!" big and yellow; First.Count(4) white; First.Count(nil) away
First.Fill(0.4)                  -- the first bar, 0 to 1; nil = away
First.Grow(function() ... end)   -- gold GROW! in LIFT's place; runs once; the first 0.5 s of taps are lost
First.Good(true / false)         -- the green moment (onboarding: from FirstMinuteGlow)
First.Hold(1)                    -- a new scene: taps on LIFT, GROW and BUY are lost for 1 s
First.Race(yours, his, goal)     -- the fight bar; First.Race(nil) = away
First.Shout("YOU WIN!", 1.8)
First.Card({ name = "Power Bar", art = "barbell", price = Bars.List[1].price, buy = function() return bought end })  -- nil = away
First.Pop("Store", function(tapped) ... end)  -- Store, Muscles, Inventory, Menu: big in the middle, flies to its place, arrow until tapped
First.Pop("Bar") / First.Pop("Boosts")        -- only lets the slim grow bar / the BOOSTS button in
First.Allowed("Coins")           -- true once the child has met it (money: the coin counter)
First.Clear()                    -- walked off for good, or the minute is over
```

## What is fixed
- LIFT has one place per screen, left of Roblox's jump button, at least 148 x 65 px (568x320). GROW has the same place and size. It answers when the finger comes down.
- Lifting's, not mine: the keys, the kept tap, when the green moment is. The green light itself is mine. `FirstMinutePause` = true also stops LIFT, not GROW. GROW has its own keys (E, Space, A).
- The fight bar: your gold against Ned's green, two faces, no names. It moves on every rep of both, and is full only when you have won. It stands between Roblox's own buttons and STOP.
- The card: picture, name, BUY and the price in coins. A buy that fails leaves the card there; it never says "bought" by itself.
- The two faces are still copies of the real characters: head, hair, shoulders with the shirt. No upload. Each is made once when `First.Race` starts, kept when the screen turns, and gone with `First.Race(nil)` or `Clear`. Nothing in them moves and every joint and script is taken out; in the test that is 6 and 7 parts, and a copy with more than 24 is not made. They stand upright and look at each other, also when you lie on the bench.
- A phone that already struggles (`LowEnd.IsLowEnd`) gets no copies. There, or when a copy can't be made (no Ned near, no shirt after 5 s, too many parts), the plain pictures stay: your Roblox head picture, and a flag for Ned.
- With a window open all of it is hidden. Reduce Motion: no breathing, popping or flying.

## Open
- **Lifting, please check:** STOP is only shown on touch screens today (MachineHud `stopWanted`), and with your part Space no longer gets a player off the bench. So a child on a PC has no way off that they can see. STOP should show on PC too while `FirstMinute` is on. My bar keeps 104 px free on the right for it; if STOP moves or grows, tell me.
- **Live heads (menus' pick, 26 Dec):** Ned's live head stays, nothing is uploaded. The first Play decides: if it looks wrong, or costs frame time on a Galaxy A06 at graphics 1, one uploaded picture takes its place. The coordinator says the owner allows that one: Ned's head in his green shirt, cut at the collar, no body; a fresh viewer looks first ("would a Roblox moderator see anything wrong here?"), any doubt = no upload; one try; a warning or a rejection = stop all uploads and tell the coordinator. Your own face stays live, the flag stays as the fallback.
- The owner's rule is no ViewportFrames, with a few allowed ones. Show them both heads in the first Play pictures.

## Look at in Play
The finger on LIFT and GROW; LIFT against the jump button on a tablet; the fight bar against STOP; both heads (hair, shirt, muscles in place, still there after turning the phone); **their cost: frame time with and without them on a Galaxy A06, graphics 1** (offline I can only count parts, not measure it); the flight of a button; the card in Dex's shop; words on 1920x1080; the hooks on the live SideMenu (fitted on a copy of 24 Dec plus my own later patches).
