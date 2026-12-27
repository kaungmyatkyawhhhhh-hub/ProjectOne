# Owner's play test, morning of 27 Dec 2026

He played the **live** version (2954, an old unfinished save) for about an hour. Every line below is his. **None of it is live yet**: it goes live with the next publish.

| He said | Cause | Done | Where |
|---|---|---|---|
| "the jail looks so small ... like jailbreak" | a lockup of 4 cells behind the police | a prison 7 times as big, four ways out alone, the round starts there | [[2026-12-27 The big prison and the start of the round]], [[2026-12-27 Start of the round - flow]] |
| "u can punch by pressing f" | nothing there | F on foot, PUNCH button on phones | `client/Punch`, `server/Punch`, `shared/PunchData` |
| "police have handcuffs, pistol, electrocuters as default ... buy ak47" | one gun for everybody | police start with cuffs, stun gun and pistol; both sides buy a pump gun, a small fast one and the rifle | `GunData`, [[2026-12-26 Guns and robberies - the design]] |
| "i can steal like one car every 2 mins" | every parked car could be taken, the car job was still on | only simple starter cars in the basements, one theft every 10 minutes, the car job is off | `Config.Parking.Tiers`, `StealEvery` |
| "gtr r34 wheels look bugged", "dont have tyres" | the wheel pieces of imported models stood a few degrees off their axle and were drawn coarse from afar; the R34's tyre was missing | 36 wheels straightened, 426 pieces sharp from afar, the R34 got a real tyre (a copy of kit piece `R2_Tyre75`, mark `Tyres27` on `CarModels.nisun_r34` and `@doors`) | version 3059, prison save |
| "the brakelights look fake" | flat red plates | round lamps with a reflector: two pictures for off and two for on | `tools/cars/r34_lamps.py`, `R34Lamps27.luau`, `CarSkin` (part name `LampOn`) |
| "when i steer and i press A or D, it turns alot but when ... going fast ... so slow" | one steering speed for all | small taps turn a little, more at speed | [[2026-12-26 Cars turn faster]] |
| "the launch control doesnt even launch" | it only held the revs | it launches | same note |
| "the car doesnt slope down ... levitates" | over a crest the front wheels found no road and the body went level | the body follows all four wheels | same note |
| "see players on map" | | shield = police, star = wanted, lock = in prison, person = player, yellow = friend; a tap shows the name and FOLLOW | `client/PlayerDots`, `server/PlayerDots`, `shared/DotData` |
| "run over poles ... and trees" | | lamps, poles, signs and street trees fall over, the car drives on as before | `client/Knock`, `shared/KnockData` |
| "remove legends chip" | | gone, with their goal | `ActivityData.chips = {}` |
| "for mobile controls ... pubg" | | see [[2026-12-27 Phone controls - like PUBG]] | |

| "We need to fix license plate", "flat paper", "its different in comparison to real life", "it depends on the year too" | flat picture, floating | real pressed plate, measured from photos, in the right place on all 58 cars, format by the car's year | [[2026-12-27 Number plate - real one against ours]] |
| "our lamborghini doesnt have those so it looks fake", "it must look identical" | no glass drawn on 22 models, flat paint, plain wheels, cabin of flat colours | glass back, own skies the paint mirrors, wheels from photos, new inside | [[2026-12-27 Real SV against ours - study]] |
| "all the things that are able to move in real life should move" | painted dials, blank screens and mirrors | dials, screens, mirrors, lamps; wings, wipers, pedals car by car | [[2026-12-27 Everything that moves on a car - list and plan]] |
| "only be like 4 times ... weathers cant be changed" | a free clock and weather switch | morning, noon, evening, night or AUTO; the weather is the server's, the same for everybody | `Config.Look.Times`, `client/LookFx`, `client/Weather` |
| "side of the urus have some auras" | being looked at | | |
| "some of the cars top color cant be changed ... svj 63" | the carbon picture got lost on the body (white roof), and the paint shop does not know the roof parts | being repaired | [[2026-12-27 Car roofs - which can be painted]] |
| CLS 63, CLA 45, G 63, LX 570 for the dealership | only old rough models existed | new models being looked for | [[2026-12-27 Four dealership cars - CLS 63, CLA 45, G 63, LX 570]] |

**Later, maybe:** 50 other cars still have flat cut-out brake lamps; the R34's way works for them too.

## Sounds switched on the same morning
59 moments now play real recordings (Pro Sound Effects). A second AI (Gemini) listened blind, old against new, in both orders. New won: both horns, reload, robbery begins, seen, bolt, dyed note, caught, heavy crash. Undecided ones got the real recording by the owner's rule. **Six stay on the old sound because it won:** `RobCash`, `RobNote`, `RobTruckHit`, `Scrape`, `CrashMedium`, `UICash`. The car sounds are untouched (354 test drives with 59 cars: identical). **The owner has not listened yet.**

## Tools
`tools/patch_studio.py` asked git once per script (over 2 minutes); now once for all: 0.6 s.

## Learned while testing (27 Dec)
- Whole test cars go under `workspace.CurrentCamera` in Edit, never into the shared workspace: Studio lost its connection twice.
- The test tool resets the camera type at every call; put it back half a second later.
- Studio gives no data out over the web: print in pieces and read the log. Data in: through the tool pack.
- `TestHandbrake` holds a car for pictures, `TestLowEnd = false` keeps the full look when the PC is busy (3D jobs of helpers make the game fall back to its low-end look).
- The tests had filled drive C with 31 GB of browser profiles and converted scripts; they tidy up after themselves now.
- The server start took 9.3 s because the cash truck worked out its roads inside it; 2.9 s now.
