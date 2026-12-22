> **SCRAPPED 22 Dec 2026 by the owner.** Replaced by `Games/LegendsTD`. Kept only for its lessons and code.

# NIGHTKEEPERS: free roam (22 Dec 2026). Where this differs from CONTRACT.md, this file wins.

**Owner's words:** "the game looks pretty boring", "unflexible ... restricted and no freedom and fixed in one screen", "should be like tds ... best quality and performing", "creative ... standout from other boring tower defense games that fail".
**Goal:** Tower Defense Simulator's freedom, clarity and speed, plus one idea of our own.
**The idea (one line):** *the tower defense where the monsters play hide and seek, and YOU run in and find them.*
Never copy TDS's names, models, maps, icons or text. No new currencies, menus, luck-based power or shops.

## What the player does
- Walks, runs and jumps as their own avatar the whole run (Peek and boss arrival are short camera moments, always given back). Normal Roblox camera: turn, zoom, shift lock.
- Taps a Hunter card, sees a see-through preview and range ring, taps the ground, and it lands at the NEAREST LEGAL SPOT to the tap (no precise aiming; `Config.nearestSpot(pos, others)`). Taps a placed Hunter to upgrade or sell it.
- **Sneaks:** from the first wave, one ordinary monster at a time (two with 3+ players) leaves the road near a player and hide in a bush; the bush shakes and giggles. Touch it or tap it when near: BOO! the monster pops out, stunned, and EVERY player gets the extra coins. Ignored: it rejoins the road after 10 s. Nobody loses for ignoring it.
- **Boss:** visits in waves 3 and 5, real fight in wave 8. He hides behind one of five big trees, and that tree shakes and giggles AT ONCE, with green eyes. One rule for the whole game: it shakes, so touch it. HideTime 12. Run there and touch it or tap it when near (Config.FindRange).
- **No clues.** The three clues, the Clues phase, the bait and the longer Flare are cut (one rule is enough). Balance again: without clues the old sim's good bot won far less.
- FLARE as now, anywhere on the map.

## Map numbers (Config; ground top y = 0)
- `Bounds` x -100..100, z -70..70 (walls at the edge). `PathWidth` 12.
- `Path` (-100,-30) (-40,-30) (-40,30) (5,30) (5,-35) (50,-35) (50,15) (85,15); motel door at the end.
- `Trees` 1..5: (-70,-58) (-18,-2) (-62,48) (28,-4) (28,48). TreeLooks for 5: Moon purple, Leaf orange, Star pink, Drop blue, Mushroom red. Carved wooden signs, NOT the white circle/triangle/square (they read as Squid Game). Names are the stable keys; UI and World each draw the picture.
- `Bushes` (sneak spots, 10): (-80,-14) (-58,-10) (-24,-40) (-20,16) (-10,44) (18,18) (20,-22) (34,-50) (64,-14) (36,28)
- `Spawn` (-26,3,-16), beside the road close to where monsters come in, facing them; the first Hunter's arrow points at a spot near x -50. No clue models, no bait.
- Speeds: player `WalkSpeed` 24; Gloop 13, Zip 21, Chonk 9, Boss 7 to start with. Hunter ranges about 1.4x today's (the road is 1.76x longer).

## Placing
- `Act("Place", position: Vector3, kind)`. `Act("Upgrade" | "Sell", id)`. `Act("Bush", n)`, `Act("Tree", n)`: the server also checks the player's own distance (FindRange 9, plus a little slack).
- `Config.canPlace(pos, others): (boolean, string?)` in Config, used by server AND client preview: inside Bounds, at least PathWidth/2 + 3 from the road, 5.5 from other Hunters, clear of `Config.Blocks` ({x, z, r} list: trees, motel, cars, big props). Server rejects non-finite values and sets y itself.
- Hunters are named by a run-unique id, never by a pad. Attributes on each Configuration: Pos (Vector3), Kind, Level, OwnerId, Spent. `HunterCap` 14, shared like today's rule. Pads are gone.
- Fx events use `id` instead of `pad`; new: {t="sneak",n,on=bool} {t="boo",n,by}. Bus: ("Select", id or nil, kind or nil), ("Preview", kind or nil).

## Quality bar (measured, not felt)
- Phone first: thumbstick, jump, camera swipe, cards and FLARE never overlap at 705x338.
- Map under 2,500 parts after merging; no shadows on small props; moving things pooled and moved with BulkMoveTo; 60 monsters alive must stay smooth.
- First Hunter down within 15 s of joining for a new player: free Scout, preview already out, arrow to a good spot.
- An ordinary mid-wave frame must make a child stop scrolling.

## Files and owners
| Owner | Files (src\) |
|---|---|
| Core | Config, Sim, Bots, NKServer |
| Map | BuildMap2.luau (replaces BuildMap when it is installed) |
| Characters | NKWorld_Models.luau; until the swap, write NKWorld_Models_new.luau |
| Controls | NKUI and its children, NKWorld, NKWorld_Cameras, NKWorld_Hunters, NKWorld_Stage |
| Sound | NKWorld_Sounds |
Studio "TDS Test" is shared: only the coordinator and the person he names may press Play or save.

## Changed after the critic (22 Dec)
Cut clues; snap placement; spawn moved to the entrance; the boss's tree shows itself at once; shared BOO coins; sneaks from wave 1, one at a time. Test with five kids: (1) silent 3 s clip, do they say find or catch monsters? (2) waves 2-5 without hints, do 3 of 5 chase a third sneak? (3) place while moving, then find the boss.

## Interface (final)
Written from the code of Config, Sim and NKServer (22 Dec). Nothing here is a plan.

**Gone:** Config.Pads, Clues, BaitDist, BaitTime, CluesBeforeWave, CluesTime, EyesAfter, GuessAgain, FlareTimeWithClue, Visit.HideTime/EyesAfter, TreeLooks.Shape/Mark; phase "Clues"; State Clue1-3, ClueTree1-3, HideCount; player GuessAt; Fx "clue" and "bait"; wrong-tree answers; Fx field `pad`. The old NKUI and NKWorld_Stage/Hunters error on this Config, so install them together.

### Client -> server: `NK.Act:FireServer(what, a, b)` (10 a second, burst 15)
| Call | Rule |
|---|---|
| "Place", position: Vector3, kind: string | any phase but Waiting/Result. The server runs `nearestSpot` itself; send the previewed spot, it comes back unchanged. y is ignored |
| "Upgrade", id: number | anybody may upgrade any Hunter |
| "Sell", id | owner only, or anybody once the owner left |
| "Flare" | only in Wave |
| "Bush", n: 1-10 | touch or tap. Horizontal distance from the character to Bushes[n] at most FindRange + FindSlack (9 + 5) |
| "Tree", n: 1-5 | same check against Trees[n]. A tree that is not his is ignored without an answer |
| "Skip" | ends Peek or Break when everybody asked |
| "Again" | Result only |

Send Bush/Tree once when the player comes within FindRange (9), not every frame: too far answers `deny "far"`.
`deny` reasons: "night", "many" (HunterCap or own share used up), "coins", "spot" (nothing legal within 30 studs), "owner", "early", "max", "cooldown", "far".

### Server -> client: `NK.Fx` = array of tables
| t | Fields |
|---|---|
| shot | hunter (Hunter id), id (monster id), dmg, big |
| die | id, coins |
| leak | id, n |
| place, upgrade, sell | id (Hunter id), by (UserId) |
| flare | by |
| wave | n |
| sneak | n (bush), on = true: monster `id` just ran into it; on = false: nobody came, it goes back to the road |
| boo | n, by (UserId), id (monster), coins (what EVERY player got). It is stunned for Sneak.Stun. No sneak on=false follows |
| hide | n (tree) |
| tree | n, by: he was found (always the right tree). An unhide follows in the same batch |
| unhide | (none): he is back on the road, found or not |
| deny | why (only to the player who asked) |

`shot` keeps `id` for the monster, so its Hunter is `hunter`.

### `NK.Snap` (10 Hz, layout unchanged)
Kinds 1 Gloop, 2 Zip, 3 Chonk, 4 Boss, 5 Visit. Flags 1 slowed, 2 exposed, 4 hidden, 8 stunned, 16 runs off, 32 was found. **Flag 4 now also means an ordinary monster is in a bush:** its dist stands still at the spot where it left the road; the client draws the dash between road and bush. NKWorld_Enemies still draws such a monster on the road: that needs a change by whoever owns it.

### Attributes on `NK.State`
Phase "Waiting" | "Peek" | "Break" | "Wave" | "Result" · PhaseEnds · Wave · Night · RunId · BaseHP · BaseMax · FlareUntil · BossHP, BossMax (0 on a visit) · Visit (bool) · Hiding (bool, boss or visit) · HideUntil · HintTree (his tree from the first moment, 0 = not hiding) · Sneak1, Sneak2 (bush number, 0 = empty; slot 2 only with 3+ players) · SneakId1, SneakId2 (monster id) · SneakUntil1, SneakUntil2 · Tip · Result "" | "Win" | "Lose" · Stars · AgainVotes. Every ...Until and PhaseEnds is `workspace:GetServerTimeNow()` time, 0 = none.
`State.Hunters`: one Configuration per Hunter, **named by its id**; ids start at 1 each run and are never reused inside a run. Attributes Pos (Vector3, y = 0), Kind, Level 1-3, OwnerId, Spent. All five are set before it is parented.
**Player:** Coins, FreeScout (bool), FlareReadyAt. WalkSpeed 24 is set by the server.
A late joiner can rebuild everything from State, State.Hunters and the next Snap.

### `NK.Config` functions
- `canPlace(pos: Vector3, others: {Vector3}): (boolean, string?)`: why = "bounds", "close", "road", "block". `others` = Pos of every Hunter.
- `nearestSpot(pos, others, limit: number?): Vector3?`: legal spot with y = 0; nil when there is none within limit (default SnapRange 30) or pos is not finite. A legal spot returns itself. Average 0.04 ms, worst 0.4 ms on the PC.
- `pointAt(dist): (Vector3 position, Vector3 direction)` · `unlocked(kind, night): boolean` · `nightName(n): string` · `forNight(n, losses?): Config`

New values: Bounds {X, Z} (half sizes) · Bushes · Blocks {x, z, r} as plain arrays · FirstSpot (-50, 0, -14) for the first arrow and preview · HunterCap 14 (own share = ceil(14 / players)) · HunterGap, RoadGap, EdgeGap, SnapRange · WalkSpeed, FindRange, FindSlack · Sneak {First, Gap, Time, LastWait, Reach, Stun, Coins, Kinds} · TreeLooks[n] = {Name, Color}.

### Client only: `NK.Bus`
("Select", id or nil, kind or nil) · ("Preview", kind or nil). The server never uses it.

### Rules worth knowing
- A sneak starts 3 s into a wave, then 6 s after the last one ended, never while the boss hides. Bush = the reachable one nearest to a random player, more than 12 studs from them and not one of the last three used. The last monster on the road never starts a hide. A player within 27 studs when the time is up gives it 2 more seconds, once.
- A sneaking monster cannot be hit. When it is the only one left it comes out after 3 s, so a wave never hangs.
- Players are moved only when a run starts. Break before wave 1 waits for the first Hunter.
- When BuildMap2 changes, paste its new `blocks` into Config.Blocks (as {x, z, r}). The present list was worked out from its code, not from a built map.
- Studio test: with `NK_Bot` ("good" | "average" | "lazy") the bot's position is imaginary; the avatar stands still.

### Interface additions by World (22 Dec)
- **Interface addition:** Bus ("Preview", kind or nil, pos: Vector3 or nil). pos = the ground spot under the finger or mouse; World snaps it with `nearestSpot` and draws the ghost there. Without pos World picks one itself: FirstSpot before the first Hunter, else the mouse, else 11 studs in front of the player.
- **Interface addition:** Bus ("Spot", pos or nil, ok: boolean), World -> UI, each time the ghost moves or changes colour. pos = exactly where it will land (send this with Act "Place"); ok = false: ghost is red (no legal spot, too few coins, or too many Hunters).

### Interface additions by UI (22 Dec)
- **Interface addition:** UI sends Bus ("Preview", kind, pos) with pos already snapped by `nearestSpot` (the raw spot only when nothing is legal there), and sends that same pos with Act "Place". It does not listen to "Spot".

### Changes after the two blind reviews (22 Dec)
- **Rules:** a catch pays 6 + 2 per wave, and BOO! also stuns ordinary monsters within 16 studs. Fx "tree" carries `coins` when it was a visit (40). Boss health: night 1 7,000, night 2 7,800, night 3 10,000.
- **Balance (bots, 40 games each, first try):** average player wins night 1 about 3 in 4 (29/40 at 7,500, 34/40 at 6,500), night 2 20/40, night 3 23/40; after one loss nearly always. Good player: 10/10 everywhere. Lazy bot: 0. Bots, not kids: UNVERIFIED for real players.
- **Camera:** `Config.Spawn` is (-25, 3, -30). `Stage.faceGate()` turns the camera to the gate once per run, also when a phone loads after the Peek. Start zoom 28.
- **`NKWorld.Fade` (new module):** scenery between camera and player, or around the camera, fades to 0.93. Nothing over 45 studs fades. `ctx.blocks(pos, wide)` does the same for Hunters and monsters (0.8 / 0.75).
- **Finding the boss:** he turns to the player, and `Cameras.moment("found")` shows his face for 1.7 s; walking on ends it, reduced motion skips it.
- **Phone:** taps on the left work (Roblox's invisible thumbstick is ignored for short taps); while placing, PLACE and X stand where the cards were.
- **Look:** BuildMap2 ends with a "calm pass" (leaves, grass, cloth and rock are SmoothPlastic; scenery 14% less colour and 10% darker, lamps at 60%). Bloom 0.18 / 16 / 2, exposure 0.1. White outline `NKLine` on the own avatar.
- **Bus** also carries "Tap" and "Deny" (UI -> World, sounds). Player attributes MusicOff / SoundOff mute.

### Changes after the third blind look review (22 Dec)
Scores before these changes, ours / TDS: first impression 6.5/7.5, readability 4.5/7, characters 7/8, map 6/8, UI 7/7.5, finish 5/8.5. Not scored again since.
- Hide bushes are plain green and light up lime only while somebody hides in them (Stage `light`). Health bars are a fixed pixel size (58x11, phones 41x8), seen up to 110 studs.
- Scout shots twice as thick with a puff on the hit, stronger hit flash, Hunters 12% smaller, soft light under the own avatar, solid white outline.
- Start zoom 33, steeper first view. Scenery within 15 studs of the camera or on the line to the player disappears; a hide tree goes as a whole.
- **Interface addition:** Bus ("Shot", on: boolean), World -> UI: while a short camera shot runs only hearts, coins and the message stay. The goal line hides 3 s into a wave. Hunter cards are 14% smaller on touch.
- All map wood, planks and road are SmoothPlastic.
- PC full night 1 in the phone simulator: 17.8 ms median, 20.5 ms p99, up to 38 monsters.
