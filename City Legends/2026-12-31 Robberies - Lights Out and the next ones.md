# Robberies: Lights Out and the ones after it (31 Dec 2026)

Owner: "the robberies are all so bad and lame too, go do ur studies in jailbreak / pickpocketers / tiktok videos".

## State
- **Lights Out (CB Bank) is built and in the place, Studio only** (`Config.Robberies.LightsOut`). It goes on for players after the owner played three rounds and says yes.
- Played through in Studio on 31 Dec by a test runner at normal walking speed (16): 3 trays, both locks 5 s apart, vault, 3 carts, lift, out on the street with $7,512 after 72 s, 4 stars.
- Found by playing, fixed: the hall was bright by day (the picture itself goes dark now); the waiting chairs are real seats and caught the robber (off while the power is out); **you could walk past the shut vault door** (24 wide opening, 19 wide round door: a steel leaf, two posts and a beam close it now); the lift came up under the canopy, where the game thinks you are indoors, so the day looked like night (exit 10 studs further out); two desks moved so there is a way from lock to lock.
- Not tested: two players, a real phone, by ear (7 new sounds), a police player inside. The main switch has no model of its own. The Burmese words need a Burmese reader.

One rule each, understood in one second, and the place itself does it. Nobody is hurt, no computer guards, stick and jump only, cash only, same bag limit ($15,000), same closed time, same limit an hour ($180,000).

## Order: fun for the work (my judgement, not measured)
| | Robbery | Rule | Work | Why this place in the list |
|---|---|---|---|---|
| 1 | **Bank: LIGHTS OUT** | dark = run, light = beware | done as code | biggest room we have, nothing to model |
| 2 | Gem hall: THE HUM | glass sings when you hurry | 2 days | room and cases are there |
| 3 | ATM: THE RED PACK | throw it away before it bursts | 1 day | the most played robbery, 20 s |
| 4 | Cash truck: ON THE ROOF | climb over while it drives | 3-4 days | great picture, but jumping on moving cars is risky on phones |
| 5 | Sedona Drop | keep | half a day | already good: only a second way down |
| 6 | Towers: new, WINDOW CLEANER | the lift basket sways | 4+ days | only if 1 and 2 are liked |

## 1. LIGHTS OUT (CB Bank)
**Second by second** (one night; every night is different)
| s | Room | You | Sound |
|---|---|---|---|
| 0 | you press the main switch: hall goes dark, green lamps stay | ten trays of money glitter: which first? | breaker, power dies, silence |
| 0-6 | dark | run up the right side, trays jump into the bag | note, each one higher |
| 6.4 | lamps flicker, faint beams show where they will be | get clear | generator coughs |
| 8 | **light**: beams, two or three camera circles, grille starts to close | jump a beam, wait for a circle | engine, hum |
| 10 | | touch the right lock: 7 s to reach the left one, 62 studs away | ticking, faster and faster |
| 14 | dark | second lock clicks; the door needs power, so take the rest meanwhile | bolt |
| 20-27 | light | the vault door swings; cameras sweep in front of it | heavy door |
| 27-45 | dark, cough, *dies again*, dark, light | four carts, four handfuls each, two beams between them | handfuls climb in pitch |
| about 65 | grille is shut | **choice**: leave before with less, or stay and need the lift, which only runs in the light | grille slams on |
| 92+ | the light stays, 26 s left | out | count on the screen |
| then | outside | seen: 4 stars, the bag gets lighter after a time (as today). Not seen: no stars | |

- **Two ways out:** front door (shrinks) or lift (light only, 1.4 s in front of it). **Risk:** the ATM lobby is a dead end with one tray and a beam.
- **A mistake** costs 12% of the bag, stars, and 2.5 s off the grille. Never the whole bag. Under 40% it never goes.
- **Alone or together:** the locks can be done alone; with a friend both stand ready. Each has his own money.
- **The chase** is today's drive with the melting bag. *Idea, not in the code:* the street lamps come back on behind you; stay in front of the light.

**States:** closed, open, running (dark, cough, light from the seed), vault waiting for light, vault open, last light, shut.
**Server:** `LightsOut.init(ctx, Police, bank)`, `LightsOut.isIn(player)`; the bank gives origin, look, front, back, noise, wanted, vault, over, free. No remote from the player.
**Server checks:** body position only; faster than 34 studs/s between two things pays nothing; each tray and handful once, also after going out and coming back; the door only while a person fits through; anything else that leaves the building loses the bag; police players and prisoners cannot start or take; a hit counts only if it is one at 0.05 and at 0.22 s delay.
**Client:** `LightsOutClient` (moments, words, sounds), `LightsOutRoom` (lamps, beams, trays, grille). **Parts:** existing HandKit Heap, Ring, Lamp and GunKit Shutter; the main switch has no model yet.

**Cheapest test first (10 minutes, no pretty parts):** turn it on in Studio as it is, owner plays three rounds on phone size. Ask only: "again?" and "where did you wait?". If "too dark" or "I don't know where to go": change numbers in LightsOutData, nothing else. If "no" to "again": stop here, build nothing more.

**Tests:** see `test/`. In Studio by eye: is the way free at each tray and lock, does the lift come out on free ground, grille fits the doorway, dark bright enough, frame rate on phone, two players.

## 2. Gem hall: THE HUM (75 s)
Every case is wired to a hum in the floor. Walking is quiet, running makes the hum climb; the floor lights up in rings around you. At the top: alarm and shutter.
| s | |
|---|---|
| 0-10 | in by the front (short, runs past the guard desk's sensor) or by the store room (long, quiet) |
| 10-45 | cases open with one touch of the glass cutter (1.5 s); every opened case wakes the next sensor field; a cleaning machine drives its round, its noise covers you: **run while it is near** |
| 45-60 | the dome: lifts slowly, hum climbs by itself; let go or stay |
| 60-75 | alarm by choice: out by the skylight ladder (jumps) or under the shutter |
Chance: route of the machine, which cases are live. Pay: as today, showpiece included. Sounds needed: glass cutter, glass lifted off, floor cleaner (Zamboni 9112908919 is a real loop), hum (9112889303), dome motor.

## 3. ATM: THE RED PACK (20 s, small on purpose)
Notes fly out **into the street** and you run after them; three red packs tick: kick one away or it paints you and the bag is worth less for a while. Wind direction by chance. Two ways: quiet by hand (all notes near) or loud (everything flies, 1 star). A finish that works alone: the last note always flies far, onto a roof or a car. Pay: as today. Sounds: have them (RobNote, RobRed, RobTick).

## 4. Cash truck: ON THE ROOF (90 s)
Drive beside it, jump over (big window, help pulls you on). On the roof: road signs come, duck by walking to the low half; three hatches, each opens only in a curve, a lean light shows it. Bags go off the back, your car follows by itself. Way out: jump back to your car or leave by the ladder at the next red light. No shooting needed. Pay as today: 8 bags. First test: can anyone stand on a moving truck on a phone at all? Half a day, grey box. If not, drop it.

## 5. Sedona Drop
Keep it. Add a second way down: along the balcony to the pool side (longer, darker, no star), so there is a choice at the end.

## 6. Towers, proposal
A window-cleaning basket outside a tower, two winches, left and right: lean by walking, too far and it bangs on the glass (alarm). Open windows have loot. 90 s. Only an empty flat, never a player's own home.

## Sounds for number 1 (all Pro Sound Effects; found by title, **nobody has listened to the new ones**)
breaker 9113808115, 9113807715; generator tries 9125347276 (truck, rough start), 9125609314 (scooter, failed start); generator runs 9112919271 (old engine idling, loop); beams 9112889082 (transformer, loop); lock 9114144264; vault door 9113561143 (boxcar door); grille 9117908810 (prison door). In the game already: PowerDown, PowerUp, RobTick, RobBolt, RobSlip, RobNote, RobCash, RobSeen, RobFull, RobAway, RobCaught. I found no recording of a real diesel generator: the three engine sounds are stand-ins. Longer than its moment: the vault door (7 s for a 4 s swing).
