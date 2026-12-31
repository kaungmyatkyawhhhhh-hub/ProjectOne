# Living map for GYM ARC (world designer, 27 Dec 2026). Nothing in the place was touched.

## Findings
- **[Read] Roblox docs, particles:** max 400/s per emitter, 100/s on mobile; keep rate low; big and overlapping particles cost the GPU. [source](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/effects/particle-emitters.md)
- **[Read] Roblox docs, performance:** tween on the client, never the server; animate only near NPCs; particles add draw calls, don't keep changing their properties; load audio only where needed. [source](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/performance-optimization/improve.md)
- **[Read] Roblox docs, sound:** a Sound on an Attachment plays from that point; set RollOffMin/MaxDistance. [source](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/sound/objects.md)
- **[Snippet] Duvall Drive (Roblox's showcase):** movement (swaying trees, reacting doors) makes a space feel alive [source](https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/develop-a-moving-world); ambience was a priority throughout, and a single rain loop was replaced by layers [source](https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/design-dark-soundscapes).
- **[Snippet] The Last of Us Part II:** own ambient NPC routines per location. [source](https://gdconf.com/news/learn-about-character-technology-last-us-part-ii%E2%80%99s-npcs-gdc-2021)
- **[Snippet] Horizon Forbidden West:** townspeople must fit their place; in Zero Dawn they "didn't feel like they belonged". [source](https://www.gamedeveloper.com/marketing/adding-texture-to-the-people-and-places-of-horizon-forbidden-west)
- **[Snippet, third-party opinion] Doors:** flickering lights warn of a monster: a world detail that carries information. [source](https://endsights.com/horror-game-design)
- **[Opinion, devlog] Many small reactions beat one big one.** [source](https://itch.io/devlog/273202/running-through-plants-for-an-excessive-amount-of-time)
- **Gaps:** no developer source found for how top Roblox hits (Grow a Garden, Fisch, Doors, Gym League) dress their maps. create.roblox.com and devforum pages could not be opened; "Snippet" = search result text only. Our own Silver's study (owner, 14 Dec): gym sounds from people training stop it feeling empty.

## Already there (don't rebuild)
Set-end and spotter sounds from real lifters, murmur bed; 14 walking NPC regulars; gym cat (tail, look around, pet); Coach Dex's head follows you; your own head turns; chalk puff on getting on a machine; sweat, set-done steam; sliding entrance door; plate clank and knock, plate jiggle graphic; court effects in a match; day/night lamps and windows; Golden Era forge; Blizzard snow. Mirrors are deliberately plain (live reflection removed for speed): don't bring it back.

**Conflict for the sound agent:** the hall ambience (14 Dec) and the treadmill clips are our own synthesis / generated voices. The new brief says no sound made by code or AI: they need real recordings.

## The 12, best first (R = reacts to the player)
Shared build for all: **one LocalScript `LivingClient`**, your screen only. Things carry a tag `Living` + `Kind`. One loop at 10 Hz picks what is within 40 studs; motion by TweenService (no script per object, nothing from the server, no new lights). **Low-end phone (`LowEnd.IsLowEnd`): no ambient motion or particles, only reactions 1, 2, 4.** Sounds: real recordings from the Pro Sound Effects library by ID (sound agent picks; handpicked ones stay), pitch 0.92-1.08. Costs are **estimates**, not measured.

| # | What, where, when | Sound | Build | Cost | Check |
|---|---|---|---|---|---|
| 1 R | **Regulars notice you**: within 12 studs a resting NPC turns head to you, one nod. Hall, beach. Bigger body = holds the look longer | none | reuse HeadLook angles on Neck.Transform; max 3 NPCs; not while they lift | very low | walk past: heads turn, turn back past 16 studs |
| 2 R | **Floor answers your feet**: rubber, concrete, deck wood, sand, snow, each its own step; tiny puff only on sand and snow | footstep per surface | floor material under you, pooled 4 Sounds; other players stay default | low | walk one route over all five floors |
| 3 R | **Heavy set-down** (deadlift, row, squat rack): low dust puff at the floor, bar plates and nearby chalk bowl/plate tree give one small shake. Yours and NPCs' | existing clank/drop only | 8 pooled particles by `Emit`; 0.25 s tween on loose props | low | light set: nothing; heavy set: one jolt |
| 4 R | **The room sees your record**: NEW PR, up to 3 regulars within 25 studs turn and clap once | one short real clap | client only, on the PR event; 30 s cooldown; trainer claps already exist, don't double | very low | force a PR: claps once, no scream |
| 5 R | **Chalk bowls**: walk into the bowl spot, a hand-clap puff; hands stay white 20 s | real chalk clap | `Emit(10)`, two tinted hand parts; 10 s cooldown | low | walk up twice: second time waits |
| 6 R | **Water fountain** (entrance): stand at it, a thin stream runs, you lean and sip; stops when you leave | water stream + one gulp | one Beam on; no prompt, no buff | very low | stream off when 5 studs away |
| 7 R | **Gym cat hears the gym**: near a heavy drop it lifts its head and flicks ears; near you it watches you | soft meow only when petted | head tween on the existing cat | very low | drop a heavy bar beside it |
| 8 R | **Mirror glint**: stop in front of the mirror wall, one light sweep runs across your section and your PHOTO button stands out. A flex moment without a reflection | none | one Beam or Frame sweep, 0.6 s, once per visit | very low | stand: one sweep, not repeating |
| 9 | **Beach breathes**: shore laps, 6 palm crowns sway 2-3 degrees, 3 gulls by day only | shore loop, rare gull | one sine per palm in the shared loop; gulls 3 meshes on one path | low-medium | night: no gulls; far away: all still |
| 10 | **Street has a night**: a car passes beyond the walkways every 30-60 s with headlight meshes (first check no traffic runs there already) | real car pass-by | 1 pooled car, anchored tween, off indoors | low-medium | never crosses a walk path |
| 11 | **Big slow ceiling fans** over hall ends; a few dust motes in the window light by cardio | quiet fan air near it | 3 fans rotated in the loop; 1 emitter, rate 2 | low (motes off on phones) | draw calls at spawn before/after |
| 12 | **Court when empty**: one regular shoots hoops; leaves when a match starts | bounce and net (existing, he really makes them) | reuse court ball arc, only within 60 studs | medium | join 1v1: he is gone |

**Order to build:** 1, 2, 3 first (seen every minute), then 4-8, then 9-12 only after the phone test. Calm rule: at most one reaction popping at a time near you, nothing on screen, no text.

**Proof for the lot:** same spawn, same 20 s walk, `TestLowEnd` on and off, draw calls and ms per frame before and after (the phone ran about 15 fps: low-end must show no added draw calls while nothing is reacting). Then the owner's phone.

## Recipe for any of our Roblox games
1. Walk the map and list what already moves or sounds; build nothing twice.
2. Pick where the player stands most; do those spots first.
3. Half or more of the details react to the player.
4. A sound plays only when someone or something really does it; real recordings, random pitch 0.92-1.08.
5. Details must fit the place and the hour (no day birds at night, no toys in a serious room).
6. Walkways stay clear; calm beats busy: one reaction at a time, cooldown on each.
7. Client only; server sends events it already has.
8. One tagged shared loop, distance-gated; pool sounds and particles; `Emit` bursts over always-on emitters.
9. Ambient particles: low rate, under about 300 alive in total (our rule of thumb), never changed per frame.
10. A low-end switch removes all ambient extras first.
11. Measure draw calls and frame time on a fixed route before and after.
12. Check each with a way to fail it (walk away, night, low-end, two players), then a real phone.

## Second study + first build (31 Dec 2026)
- [Read] **Beyond the Dark:** one quiet sound bed plus about 50 sounds tied to objects; the bed dips as you come close; two loops of different length hide the repeat. [source](https://create.roblox.com/docs/resources/beyond-the-dark/sound-design)
- [Read] **Duvall Drive:** one local script for all tagged moving props, moving trees only near the player, weather off indoors. [source](https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/develop-a-moving-world)
- [Read] **99 Nights developer:** the reaction shows on your own screen at once, the server checks after (combat, not scenery). [source](https://devforum.roblox.com/t/4036940)
- [Read, one expert's opinion] about 500 draw calls and 500,000 triangles for phones; each particle emitter on screen costs one draw call however few specks. [source](https://devforum.roblox.com/t/3127146)
- Still no developer source for Grow a Garden, Doors, Brookhaven, Dress to Impress and most other hits.
- **Built in GYM ARC:** no. 1 and part of no. 4 (v5494).
- **Lessons:** after a map change, check every box and position that sounds and lights use. An empty text "" counts as true in Luau: test `(x or "") ~= ""`. Two scripts must not both turn one joint: give the wish to the one that owns it. Test on someone standing still, not walking. An effect nobody can see in a picture goes out again.
