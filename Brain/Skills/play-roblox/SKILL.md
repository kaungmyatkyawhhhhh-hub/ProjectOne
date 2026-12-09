---
name: play-roblox
description: Play a Roblox game in the Roblox PLAYER on this Windows PC (not Studio) - see the game, walk, turn the camera, click buttons and 3D boards, open menus - with our own rbx.exe (real scan-code keys, holds, right-drag camera, game-only screenshots). Use for researching other games, playtesting live games, or any "play this Roblox game" task.
---

# play-roblox

The tool: `C:\Users\kaung\.claude\skills\play-roblox\rbx.exe` (source `rbx.cs` next to it; rebuild with
`C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe /nologo /optimize /out:rbx.exe /r:System.Drawing.dll rbx.cs`).
Built 1 Nov 2026 because the public Windows computer-use MCP servers can't hold keys or turn a Roblox camera.

## Before you start
- The Roblox player must already be open in the game (RobloxPlayerBeta). The owner opens it.
- Every command focuses the Roblox window itself. While you play, the owner can't use the mouse/keyboard.
- NEVER press anything on a Robux purchase prompt. If a prompt with a Robux price appears: `key esc`, or click its Cancel / X. Don't open shop items.

## Commands (chain with `;` in ONE call, it's much faster)
| Command | What it does |
|---|---|
| `shot PATH [maxWidth]` | screenshot of the game only (default 1280 wide). Then `Read` the PNG. |
| `zoom X Y W H PATH` | full-detail crop of part of the LAST shot (read small labels) |
| `key K [ms]` | tap or hold a key (`key w 800` = walk 0.8 s). `w+a`, `w+space` = together |
| `down K` / `up K` | press / release separately (e.g. hold W while doing other things) |
| `click X Y [left/right] [ms]` | click at last-shot pixel X,Y |
| `move X Y` | move the mouse there (hover) |
| `turn DX [DY] [ms]` | right-drag camera (300 = ~90 degrees) |
| `scroll N` | wheel; +N = zoom in, -N = zoom out (also scrolls a list under the mouse) |
| `rel DX DY [ms]` | raw relative mouse move |
| `wait MS` | pause |
| `type TEXT` | type letters/digits/spaces |
| `release` | let go of every key/button (safety) |

Example (PowerShell): `& "C:\Users\kaung\.claude\skills\play-roblox\rbx.exe" "key w 600; wait 300; shot C:\...\a.png 1280"`

## How to play well (learned the hard way)
1. **Look first:** `shot`, Read it. Zoom out (`move 640 380; scroll -6`) to see more.
2. **Camera: arrow keys** (`key left 330` = ~90 degrees). W walks where the camera faces; A/D strafe. Turn first, then W in 0.5-1.5 s bursts, shot after each.
3. **Follow the game's guide arrow/beam:** turn until it points straight up the screen, then W.
4. **3D boards (screens in the world)** are clicked like a phone screen: stand ~8 studs in front, face them, zoom in, click their buttons. Floating labels in front can block clicks.
5. **Stuck / camera jammed against a wall:** `key s 800` and arrow keys; or the game's teleport menu back to spawn.
6. **Read tiny text with `zoom`**, not by guessing.
7. Log the real clock (`Get-Date`), not your own sense of time: it drifts badly.
8. A UI window: close with its X (top right). Scroll lists with the wheel over them.

## Studying many games in a row (30 Nov 2026, 15-game study)
- **`click X Y` uses the scale of the LAST `shot`.** After a 640-wide shot, coordinates read off an earlier 1280 image land in the wrong place. Take a 1280 shot right before clicking, and keep helper scripts to one width.
- **Joining a game:** `roblox://` links are not registered on this PC. Use the app: click the search box (665,24 on a 1280 shot), `type` the name, `key enter`, wait 6 s, shot, then click the big blue Play (326,458).
- **Leaving:** `key esc; wait 1000; key l; wait 800; key enter; wait 7500`. Some games swallow the first Esc (Dress To Impress): shot and check the Leave menu is up before pressing L. After leaving you may land on the game's page: close it with the X (90,33).
- **Timing a loading screen:** click Play, then loop `shot f<NN>_<seconds>.png 640` every ~0.45 s for 45 frames and paste them into one contact sheet (5 per row, the name over each). One Read shows the whole timeline.
- **"Join Error ... HTTP 529"** is Roblox, not the game. Retry once, then pick another game.
- **Stop at any Play button that also accepts Terms of Service** (Adopt Me): that is the owner's call.
- Be honest about minutes: log `Get-Date` at each join and leave, and report the real time per game.

## Frame-by-frame study (9 Dec 2026, 6 gym games)
- **Click-spam loops can open a Robux prompt by themselves.** Strongman Simulator pops "Energy pack" (49 R$) when energy hits 0 mid-loop. Check the currency first and loop only as many clicks as it can pay for. Click at the same spot as the game's own workout area, never where a centred prompt's Buy button would be (centre ~640,420). After any loop, check the last frame for a prompt, and close it with Esc / X.
- **Rep frames:** loop `click; shot` (3-5 shots per click, no wait) at 1280, then crop the same box from every frame into one grid. The camera often can't zoom while on a machine, so crop instead.
- **Teleport buttons can kick you** (Gym League error 267, twice). Walk instead.
- **Paths with spaces** ("GYM ARC") break `shot`. Shoot to the scratchpad, copy into the vault later.
- Game-page Play button is at ~604,171 on a 1280 shot (Dec 2026 app); clicking a search tile opens that page.

## Game notes
Per-game controls live in the vault, e.g. `Celestial Incremental/Research/2026-11-01 Regrowth Incremental - play log and how to play.md` (HOW TO PLAY section). Read it before playing that game, and add what you learn.

## Recording game sound (9 Dec 2026)
rbx.exe only takes pictures. To hear a game, record what the PC speakers play (WASAPI loopback):
- one-time: `python -m pip install pyaudiowpatch` (this PC has no Stereo Mix, so ffmpeg dshow can't do it)
- `python rec_loop.py OUT.wav SECONDS` (script in this folder) records the default output device. Run it in the background while rbx.exe plays, ~3 min per game.
- The Roblox volume must be up, and nothing else (music, videos) should play at the same time.
