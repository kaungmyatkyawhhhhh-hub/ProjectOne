# NIGHTKEEPERS grey-box slice: build contract (22 Dec 2026)

**Goal (one line):** a 6-8 minute tower defense run on a phone that shows whether kids ask for another round. Fun and readable first; not final art, but nothing broken or ugly on purpose.
Not in this slice: saves, shop, summons, evolutions, 2nd boss, endless mode, Gear Link.

## Run
Peek (boss silhouette + roar) -> waves 1..3 -> **Clues** (walk around, touch 3 clues, 40 s) -> waves 4..7 -> wave 8 "3 AM" boss -> Result (stars + PLAY AGAIN). Clues sit before `Config.CluesBeforeWave` so the first Hunter goes down within 10 s; set it to 1 to test the design doc's order.
First minute: free Scout, a big "+" on ONE recommended pad (pad 1) -> tap -> placed.

## Crowds and boss visits
A wave entry is `{ kind, count, gap inside a bunch, delay, bunch size, pause between bunches }`. At most `Config.MaxAlive` (60) monsters are on the road plus a visitor; the rest wait at the entrance.
**Boss visits** (`Config.Visit`): in waves 3 and 5 kind "Visit" (the boss's model) runs in, takes hits, dives behind a tree at HideShare of his HP or at HideBy studs, and the normal tree tap finds him. Eyes always show after 2 s. Found: `Enemies.Visit.Coins` for every player, he yelps and runs back. Missed: he laughs and runs back, no hearts lost. He never dies, never leaks, and the wave ends without him. BossMax/BossHP stay 0 and HideCount does not move during a visit, so nothing of the wave 8 fight starts. He only uses the two trees he really uses later (order random), so clue 3 stays true.

## Rules for every agent
- Studio `studio_id = 2147ee90-7acc-4515-b38c-067418778599 (changes after a reconnect: find it by the name TDS Test)` ("TDS Test"). **Never touch any other Studio (GYM ARC is live).**
- Edit ONLY the instances you own (table below). Never press Play, save, publish or change another agent's scripts. The coordinator plays.
- Write your source to `C:\ObsidianOne\Claude+Obsidian\Games\Nightkeepers\src\<Name>.luau`, install the same text in Studio (multi_edit, datamodel Edit), then check it compiles with `loadstring(script.Source)` in Edit.
- `--!strict`-friendly Luau, `task.*`, no deprecated APIs. Never put a `--` comment in the middle of a continuing line.
- Read numbers only from Config; never hard-code them. If Config or this contract is wrong, say so in your report, do not edit it.
- No free models, no scripts from the Creator Store, no external assets needing upload. Primitives (parts, wedges, balls, SpecialMesh) are fine.
- Phones first: few parts per moving thing, pool effects, under ~300 particles, respect `GuiService.ReducedMotionEnabled`.
- Kid-safe: cartoon poofs, no blood, spooky-cute.

## Owners
| Agent | Owns |
|---|---|
| Map | `Workspace.Map` (folder), `Lighting`, `Workspace.SpawnLocation`; removes the Baseplate. Built by a re-runnable script in src/BuildMap.luau |
| Server | `ServerScriptService.NKServer` (Script) + child modules |
| World | `StarterPlayer.StarterPlayerScripts.NKWorld` (LocalScript) + child modules |
| UI | `StarterPlayer.StarterPlayerScripts.NKUI` (LocalScript) + child modules |
| Coordinator | `ReplicatedStorage.NK` (exists already): Config, State, State.Hunters, Act, Snap, Fx, Bus |

## Map instances others rely on
`Workspace.Map.Pads["1".."9"]` (Part, anchored, 6x0.6x6, centre at Config.Pads) · `Map.Trees["1".."3"]` (Model at Config.Trees, PrimaryPart = trunk, big and clearly different from background trees) · `Map.Clues["1".."3"]` (Model at Config.Clues, PrimaryPart set) · `Map.Door` (Part, the motel door at the path's end) · `Map.Bait` (Model at pointAt(BaitDist), just beside the path) · `Map.Bounds` invisible walls. Players spawn at Config.Spawn.
Camera at night: fixed, looking along -Z and down ~55 degrees, framing x -64..66, z -32..30. Keep tall things (motel, trees) from covering the path, pads or trees 1-3 from that view.

## State = attributes on `ReplicatedStorage.NK.State` (server writes, all read)
Phase: "Waiting" | "Peek" | "Break" | "Wave" | "Clues" | "Result" · PhaseEnds (workspace:GetServerTimeNow() time, 0 = none) · Wave (0..8) · BaseHP · BaseMax · FlareUntil (server time) · Clue1, Clue2, Clue3 (bool) · BossHP, BossMax (0 when no boss, also on a visit) · Visit (bool, the boss is here on a visit) · Hiding (bool, also on a visit) · HideUntil · HideCount (0, then 1 or 2 = which hide of the wave 8 boss) · ClueTree1..3 (0 until that clue is found, then the tree it shows) · HintTree (0, or the right tree's number when it is hiding and nobody tapped for Config.EyesAfter seconds; on a visit always after Config.Visit.EyesAfter) · Night (1..) · Tip (a key of Config.Tips after a loss, else "") · Result ("" | "Win" | "Lose") · Stars (0-3) · RunId (number, +1 each run) · AgainVotes.
`State.Hunters`: one Configuration per placed Hunter, named by pad number, attributes Kind, Level (1-3), OwnerId, Spent.
Player attributes: Coins, FreeScout (bool), FlareReadyAt (server time), GuessAt (server time, 0 = may tap a tree now).

## Remotes in `ReplicatedStorage.NK`
- `Act` RemoteEvent, client -> server: ("Place", pad:number, kind:string) · ("Upgrade", pad) · ("Sell", pad) · ("Flare") · ("Tree", n) (after a wrong one again from GuessAt; trees already shown wrong are ignored) · ("Skip") ends Peek/Break/Clues early (solo: at once; co-op: when all tapped) · ("Again"). Server checks type, range, phase, coins, owner, and rate-limits.
- Clues: ProximityPrompt made by the server on Map.Clues PrimaryParts, enabled only in Clues phase (HoldDuration 0, RequiresLineOfSight false).
- `Snap` UnreliableRemoteEvent, server -> all at 10 Hz while enemies are alive, plus one empty one when the last dies: a buffer: f32 runClock, u8 n, then n x { u16 id, u8 kindIndex, u16 dist*50, u8 hp 0-255, u8 flags } (7 bytes each, little-endian via buffer.*). flags: 1 slowed, 2 exposed, 4 hidden, 8 stunned/baited, 16 runs off (visit), 32 was found (visit). Kind 5 = Visit. Largest: 61 monsters = 432 bytes (limit 1000). Drop a snapshot whose runClock is older than the last one, unless RunId changed.
- `Fx` RemoteEvent, server -> all (or one player for deny): an ARRAY of event tables, batched per tick: {t="shot",pad,id,dmg,big=bool} · {t="die",id,coins} · {t="leak",id,n} · {t="place",pad} · {t="upgrade",pad} · {t="sell",pad} · {t="flare"} · {t="hide"} · {t="tree",n,right=bool} · {t="unhide"} · {t="clue",n} · {t="bait"} · {t="wave",n} · {t="deny",why}. `die` with id of the boss = the win moment. A visit sends only hide, tree and unhide; the rest is in the snapshot flags.
- `Bus` BindableEvent, client only, UI <-> World: ("Select", pad or nil, kind or nil) UI tells World to show a range ring (kind = preview of a Hunter not placed yet) · ("TreeTap", n) not needed: UI sends Act itself.

## Who draws what
- Sizes are only drawn (`GROW` and the Hunter `base` in NKWorld_Models); ranges, splash and path positions in the Sim do not know them. Bunches walk in lanes (`LANES` in NKWorld_Enemies).
- **World:** Hunters, enemies (render ~0.12 s behind and interpolate), HP bars over hurt enemies, shots, damage numbers, poofs, Flare light, tree shake + HintTree green eyes, the white mark (Config.TreeLooks) on each tree, boss peek shot, cameras (Peek / fixed night / normal walking camera in Clues), all sounds, hiding the player characters at night if they block the view.
- **UI:** all ScreenGuis and the tappable BillboardGuis ("+" on pads, tree buttons with the tree's mark), Hunter cards, upgrade card, FLARE button, hearts / coins / hour, goal text, boss bar, clue pop-up, result screen, turning touch controls on only in Clues (`GuiService.TouchControlsEnabled`).

## Nights
`Config.Nights` is data only: Name, Waves, HP share, Enemies overrides. The server keeps one Night for everybody: a win opens the next, a loss repeats it, an empty server starts at 1. After the last one, nights 2.. come round again with `NightGrowth` more HP. `Config.forNight(n)` = the Config the Sim runs on; `Config.nightName(n)` = the text at Peek and on the result screen.

## Clue puzzle
The Sim shuffles the three trees when the run starts: first hide, second hide, never. Clue 1 shows the first, clue 2 the second, clue 3 the one it never uses (crossed out). Marks: 1 circle purple, 2 triangle orange, 3 square pink. Clients get a tree number only once its clue is found.

## Test hooks (Studio only, server)
`workspace` attributes: `NK_TimeScale` (number, speeds the run), `NK_Night` (number: plays that night every run, remove it to stop), `NK_Bot` ("" | "good" | "lazy": the server plays for the first player). At run end the server prints one line starting `[NK RUN]`: night, tip, result, seconds, wave, hearts left, first kill time, flares, trees right/wrong, visits found/missed, most monsters at once, clues found.
