---
tags: [gymarc, performance]
created: 2026-12-26
---
# Phone speed: what was heavy, what changed

Owner, 26 Dec: "I tested the game with a low end phone and it was laggy like 15 fps only". He says it lags everywhere. Session gym-arc-speed. Version **v5106**, from v5061. Sheet for him: [[2026-12-26 Publish sheet, speed]].

All numbers: Studio Play on a PC, phone mode (`TestLowEnd`, `TestMobile`, `TestLodTier` 1), graphics level 2. They count what is drawn. **They don't say how many fps a phone gets**; only the Speed test on the real phone does.

## Causes, biggest first
1. **Plates:** 1.3 of 2.0 million triangles in the big hall. One bumper is about 5,000 triangles, a loaded bar 8 to 16 of them.
2. **The ground to the horizon:** the 2048-stud terrain cost about 330 draw calls everywhere, also inside the gym.
3. **Leaderboards on the street:** 7 boards, 360 draw calls (small pictures and rings).
4. **Small things far away:** contact shadows, light pictures, stickers, small parts: 60 to 260 draw calls.
5. **Scripts:** 2 to 3 ms a frame on a PC (3.3 while lifting). A cheap phone is several times slower, so this can matter there.

A **quiet corner** facing a wall (repairs on) draws only 53k triangles in 47 draw calls, scripts 1.6 ms on a PC; without HUD or own body the same. Lifting draws 231k / 136. If the phone is slow there too, it is scripts, memory or the phone itself, not the plates: the card shows it.

In the gym the client held about 33,000 things in the world (16,800 parts, 1,028 different meshes) and 31,700 in the menus. Streaming radius 64 / 160.

## Before and after (thousand triangles / draw calls)
| Spot | Before | After |
|---|---|---|
| Street | 715 / 637 to 949 | 346 / 345 |
| Gym window | 577 / 981 | 477 / 600 |
| Hall, long view | 2,005 / 983 | 1,200 / 651 |
| Benches | 1,400 / 550 | 1,076 / 430 |
| On the bench, lifting | 257 / 155 | 231 / 136 |
| Benches + 11 more bodies | not measured | 1,243 / 445 (the bodies: +172 / +43) |

"Before" for benches and lifting = repairs switched off, with the far ground already gone.

## What changed (phones, tablets and slow devices only)
- **`PhoneWorldClient`** (new): four parts, each with an off switch = attribute on `ReplicatedStorage` set to true: `PhoneOff_Cull`, `PhoneOff_Plates` (behind a wall, or past 130 studs: not drawn; never a stand-in plate), `PhoneOff_Boards` (past 16 studs: names and numbers only), `PhoneOff_Far` (the far ground goes once you stand in the gym; stays gone until you join again).
- Fewer turns a second or a shorter reach on phones: `TreeFXClient`, `MachineKeyClient`, `FrostTitanFX`, `StageBodyClient` (resting arms), `NpcLookClient`, `PlayerOutlineClient` (2 nearest), `WorldLodClient` (town pieces), `MobilePerfClient` (small signs).
- `DailyClient`: every rep rebuilt the art of 4 buttons in the shut Daily window; on phones once a second now. `SideMenu`: icons in shut screens stopped swaying (all devices, nothing to see).
- **`SpeedTestClient`** + two commands in ADMIN > World, owner only. Stores and sends nothing.
- Doctor check **SPEED** (`Tools.GymArcDoctorSpeed`).
- Menu tilt calmer for everybody (owner: "the 3d tilt is too intense rn"): 2 degrees at the far edge (1.5 up and down), was 10; flat on touch and on slow devices.

## The checker (fresh, did not build it)
Numbers confirmed. Faults found: plates came back 1.1 s late round a corner at 13 fps (now 8 of 9 after 0.1 s; the 9th stayed hidden for the 3 s I watched, perhaps behind a wall, not looked at), STOP waited up to 6 s (now 0.13 s), a cutscene could leave a part invisible (now looked over after each scene), floor light pictures popped in at 49 studs (reach raised; not walked again by a second person).

## 27 Dec: with the October body (on v5102)
| What, phone mode | Costs (thousand triangles / draw calls) |
|---|---|
| Own body, size 25, with head and clothes | 18.8 / 12 |
| 6 other people, 12 other people | 72 / 23, 145 / 47 |
| All people of the gym in the long hall view | 166 / 62 |
| North Star aura and gauntlets | 6 / 24 |

- **Phones wear the light body, also on yourself:** 9 light shapes; hands and feet have no light one. Still full: Noodle Ned, two arm wrestling opponents, the North Star stand.
- **Growing one size:** slowest frame 31 ms in the middle, 90 ms once in 20 (on this PC). Shape memory 45 to 49 MB: it no longer fills up.
- **Spots now:** street 368 / 346, window 502 / 570, hall 1,264 / 675, benches 1,073 to 1,111 / 440 to 489. The benches are just at their limit of 460: over it in two runs, under it in the last one. The limit was not raised.
- **Buttons are hit where you see them:** a real mouse on X, tabs and Buy, PC (tilted 1.98 degrees at the edge, 1.00 at a quarter) and phone size (flat).
- **Shadows:** switching off the shadows of 850 small and glass parts gave no steady saving: with/without/with was 5,901 / 5,560 / 6,059 thousand triangles in the hall and 3,036 / 5,328 / 5,904 at the benches. The count itself moves too much, so nothing was changed.
- **Speed test:** ran to the end, 50 s on this PC, card complete.
- **Curl bar:** the new fists hold at 1.14 to 1.41 studs from the middle, the bar's grips sat at 0.57. The bar now gets as wide as the hands (`MachineClient`, `bars.barWidth`). Check GRIPS: 0.48 off before, passes now.

## 27 Dec: the second checker (fresh, whole version)
Nothing that stops a publish. One real fault, ours: **on phones people's round shadows were gone, your own too**, at 6 of 12 places. The hiding script filed each shadow under the spot where it was first made. Repaired (`BlobShadows` in `SKIP_ROOTS`): 0 of 12 now, no shadow hidden within 50 studs. Measured by the author with the checker's method, not by the checker again. He walked the hall: no floor light, glass or sign pops in near you.

Small, for the next version: the coach's shadow stays while he is hidden during a lift; two bench bars 9 studs apart run 3 studs into each other; at size 25 the hands hold the very ends of the bench bar, and the machine behind can block the curl camera; a 1 px line across the screen beside the MORE arrow; the back of the board at the door is plain black; Escape doesn't close the shop; walkers' ways cut 15 of 718 points through machine boxes (nobody gets stuck).

**Black floor in the owner's picture (27 Dec):** our own test Play in phone mode, `Town.VipGym.Shell.Floor.Base` (rubber, 3d434d, `GA_GymRubberTile`) inside the VIP door. Repeated with the camera at (-122.5, 6.5, -61.5) looking at (-133, 4.8, -66): pure black at graphics level 2, very dark grey at 21. All `PhoneOff_` switches on: just as black, so not the phone hiding. Open: a lighter floor there, judged at level 2.

## Not done
- **Light plate** (one lighter real plate for phones): the mesh is drafted in `Art/Plates/light` and is not uploaded or in the game. Needs the owner's yes (rule of 14 Dec: no plate LOD). First see "No plates" on the phone's card.
- Not measured: a slowed-down client, memory on a phone, a real 12-player server.

