# Everything that moves on a car: list and plan (27 Dec 2026)

Owner, 27 Dec: "all the things that are able to move in real life should move in game too like speedometer, gauges, dashboard screens, led lights, led animations and alot more that i havent describe".

Only a study: nothing in the game was changed, Studio was not opened. Checked: the code, the 58 seat, front and rear pictures (`Games/CityLegends/build/tour/pics`), the ten notes in `Cars against the real ones/`, the cars' original model files, and the web. Line numbers are of 27 Dec; other sessions are working in the same files, so look for the function name if a line has moved.

## The short answer
- **The main dials are good.** Speed is right on 54 of 58 cars, revs on 51. The four late cars (CT9A, CZ4A, GDB, ZC6) still have no dashboard of their own.
- **Everything around the dials is dead.** One car has a live temperature needle and a live second screen (R34). Two show the radio station. About 35 cars have a black, missing or painted middle screen.
- **Nothing outside moves except wheels, suspension and doors.** No wiper, no wing, no pop-up lamp. Lamps only switch on and off.
- **Good news:** the R34 already has the made-up engine (boost, oil, water, volts) and a live screen that runs 20 times a second. Most of the plan is giving that to the other cars.

## A. What already moves today

| What | On which cars | Where (`Games/CityLegends/src/client/`) |
|---|---|---|
| Speed | 54 right; GDB and ZC6 on a wrong black strip; CT9A and CZ4A nothing seen | `DashGauges/Clusters.lua:1728` liveCluster, `Driving/Render.lua:241` |
| Revs | 51 right; 2 on the wrong strip; none on 3 Chirons, CT9A, CZ4A | the same, `CarSkin.lua:231` DIAL_NEEDLES, `:347` OWN_NEEDLES |
| Fuel follows the real tank | 38: needle on 22, bar on 2 (599, 12C), only as a range number on 14 | `CareClient.lua:365` sets `DashGauges.fuelShare` |
| Water temperature | 1: R34. All others stand still at half | `Clusters.lua:1706`, `:1907` |
| Oil | R34 screen. On 3 Veyrons it only creeps up for 60 s | `R34Mfd.lua`, `Render.lua:293-299` |
| Boost, volts, intake, exhaust heat | 1: R34 | `R34Mfd.lua:41` step |
| Gear, odometer, trip, units, date | most drawn dashboards; the odometer is the car's real one | `Clusters.lua:1940-1960` |
| Clock in the main display | 26, plus the strip on GDB and ZC6 (the player's own time, not game time) | `DashGauges/init.lua:134` |
| Radio station on a screen | 2: LP750, Revuelto | `Clusters.lua:1965` |
| Middle screen | 1: R34 | `CarSkin.lua:207` MFD_RECT, `:2884`, `R34Mfd.lua:164` |
| Needle sweep at start | 58 in the code, all the same 1.6 s, also on old cars that (as far as I know) never did it | `DashGauges/init.lua:1823`, `Render.lua:255` |
| Warning lamps in the dials | CHECK ENGINE and CRUISE on every drawn dashboard; lights lamp on at least 10; traction-off on at least 7; bulb check only R34 | `DashGauges/init.lua:1836`, `Clusters.lua:1870` |
| Steering wheel and hands | all | `Render.lua:155-185` |
| Wheels, suspension, still calipers, hot discs, blurred spokes | all (glow and blur on our own wheels) | `Render.lua:57-145` |
| Body roll, dive, squat | all | `Driving/Step.lua:1070-1086` |
| Doors | 43 cars; built but off on CP9A; not built on 14 (LFA x2, SLS, GLS, S680, Countach, 6 Bugattis, DBX, Focus) | `CarDoors.lua`, `src/shared/Config.lua:1834` |
| Low and high beam, daytime LEDs, tail, brake, reverse lamps | all 58, right colour per car | `CarLamps.lua:344` applyBeam, `:400` applyRev, `Driving/init.lua:1662` |
| Indicators and hazards | all 58, plain on and off, with the relay tick. Running ones: 0 | `CarLamps.lua:384` applyTurn, `Render.lua:332` |
| Exhaust flames, smoke, pops | supercars and the 5 chosen hypercars | `Driving/init.lua:788`, `:895` |
| Cabin light | your own car, at night | `CarFinish.lua:113` |
| Driver's body, also in other players' cars | all | `DriverBody.lua` |

**Wipers: 0 cars. Moving wing or air brake: 0. Pop-up lamps: 0. Welcome lights: 0.** I searched all of `src` for them.

## B. What is dead

### Dead on every car
1. **Mirrors.** Plain grey or white glass, three pieces in every seat picture. In a real car that picture never stands still.
2. **Lamps in the dials:** indicator arrows, blue high-beam lamp, handbrake, low fuel, traction control at work. The dials don't know about them (`Clusters.lua:1870` has no such states), though the HUD does.
3. **Shift paddles, pedals, gear lever, indicator stalk.** Nothing answers your hand except the wheel.
4. **Wipers** when it rains.
5. **Lamps of their own:** third brake lamp, rear fog lamp, number plate lamp, lit buttons at night: no part for them found in the code. Bulbs switch as hard as LEDs; a real bulb fades.
6. **Unlock and lock:** no flash, no light show.
7. Windows, folding mirrors, roofs, engine fans. Small, and last.

The table below lists only what comes on top of that. "Still" = drawn, but it never changes. (?) = not sure about the real car.

### Per car: Japanese, BMW, Focus

| Car | From the driver's seat, most visible first | From outside |
|---|---|---|
| ronin_ct9a | No dashboard seen at all: the camera sits in the roof. Then: water, small clock between the vents, three extra dials, TARMAC / GRAVEL / SNOW lamps | |
| ronin_cz4a | Both needles hang still, middle display is a printed picture with fixed kilometres; middle screen | Mirror indicators are cut (`tools/doors/ronin_cz4a.json`) but nothing ever lights them |
| ronin_cp9a | Water needle still; dark blue climate display; radio | Doors built, switched off |
| ronin_cp9a_champ | Water needle still; climate display; radio | |
| pleiad_gdb | Three empty rings with a wrong black strip under them (its real dials are already drawn, only not connected); green clock above the vents; radio shows a fixed 88.5 | |
| pleiad_zc6 | Wrong black strip over its own dials; screen is broken grey pieces; fuel and water arcs | |
| pleiad_gc8 | Water needle still; dark lamp panel in the rev counter | |
| toyoka_ae86 | Green digital clock dead; water and oil pressure still | **Pop-up lamps stand up for good**; down by day in real life |
| toyoka_chaser | Double-height screen blank; climate display; green clock right of the vents; water still | |
| toyoka_supra_mk4 | Boost and water needles still; radio | Front lip lowers at 90 km/h on some versions [8]; is ours one? (?) |
| nisun_350z | Water needle missing in the left dial; three extra dials on the dash still; yellow display | |
| nisun_r34 | The best one. Its dash screen is hard to read; small torque gauge | |
| nisun_gtr | Middle screen is a still picture of gauges; small gauges beside the dials still | |
| lexis_lfa | Middle screen missing (empty hole); dial doesn't change with the mode | **Wing rises with speed** [7] |
| lexis_lfa_circuit | Middle screen missing | Fixed wing is right [7] |
| bnw_330i_g20 | Middle screen black; oil temperature; LED strips at night (?) | |
| bnw_m3_e92 | Small red-orange radio display blank; oil needle still; the rev counter's warm-up band | |
| bnw_m4_f82 | Middle screen is a still picture; oil needle, warm-up blocks and fuel-use arc still | |
| bnw_m5_e60 | Middle screen is a still picture; warm-up lamps (?) | |
| bnw_m5_f90 | Middle screen is a still picture; no lit climate display; no map between the dials | |
| dearb_focus_rs | Middle screen black; three extra dials on top still; small fuel and water dials still | |

### Per car: Mercedes, Audi, Porsche, McLaren, Bentley, Aston

| Car | From the driver's seat, most visible first | From outside |
|---|---|---|
| bentz_sl65bs | Middle screen and radio unlit; small water dial | **Wing rises 12 cm at 120 km/h** [6] |
| bentz_sls | Middle screen unlit; the 8 shift lights | Wing is set by hand on this version: fixed is right [9] |
| bentz_gls | Right half of the twin screen black; the dial's middle always shows the same music sign; LED strips at night | Mirror indicators (?) |
| bentz_s680 | Big middle screen black; LED strip along dash and doors missing; the dial's middle always the music sign | Welcome light show in the headlamps [10]; running rear indicators (?) |
| audy_r8 | Middle screen off; small water and oil gauges (?) | **Spoiler rises at 100 to 120 km/h** (Audi's own pages differ) [4] |
| audy_r8_lw | Middle screen off; small gauges still | Fixed wing is right |
| audy_r8_4s | Three climate knobs should each have a small lit display. No middle screen is right | **Running indicators, front and rear: the only car I could prove** [5] |
| porsha_gt3 | Middle screen is a still map; round clock on the dash; oil and water needles still | Fixed wing is right |
| mclaran_12c | Middle screen blank grey; climate displays in the doors (?) | **Wing rises with speed and stands up as an air brake** [3]. Ours is always half up |
| bentlee_contgt | Middle screen and radio unlit; clock on the dash still | Rear spoiler may rise (?): I found no proof |
| bentlee_bentayga | Camera was outside the car in the picture. Then: wide screen; small round clock between the vents; two climate dials | Animated indicators (?) |
| astin_dbx | Middle screen blank (real: map) | Running indicators: reviews say nothing (?) |

### Per car: Lamborghini, Ferrari, Bugatti

| Car | From the driver's seat, most visible first | From outside |
|---|---|---|
| lambrini_countach | The other dials (fuel, water, oil, volts) still | **Pop-up lamps never open** |
| lambrini_lp560 | Middle screen blank; three extra dials still; fuel | **Spoiler rises at about 120 km/h, down at 90** [2]; soft roof |
| lambrini_lp570 | Middle screen blank; three extra dials still; fuel | Fixed wing is right |
| lambrini_lp640 | Fuel and small dials; radio (?) | **Wing: flat, 50 degrees from 130, 70 degrees from about 220 km/h; side air intakes open** [1] |
| lambrini_lp670 | Fuel and small dials | Fixed wing is right for our version |
| lambrini_lp700 | Middle screen a grey smear; fuel | **Wing: 3 positions by speed and mode** [1]. Ours always stands up; parked it lies flat |
| lambrini_lp750 | Middle screen off | Wing set by hand (?): fixed is right |
| lambrini_svj | Middle screen: one still yellow line | Air flaps in nose and wing [11], hard to see |
| lambrini_svj63 | Middle screen blank | The same flaps [11] |
| lambrini_revuelto | Middle screen black; the passenger's own screen empty (real: speed and gear) | **Wing: 3 positions** [1] |
| lambrini_urusp | Both middle screens black | Mirror indicators exist [12]; running ones (?) |
| lambrini_huracan | Touch screen is a still picture | |
| lambrini_performante | Three small round gauges missing. No big screen is right. Its real main dial is round | Air flaps [11]; red fog lamp in the middle; soft roof |
| lambrini_sto | Touch screen black | Wing set by hand (?) |
| lambrini_sterrato | Touch screen black (real: map); round red and blue gauges beside the arc | Front spotlights (?) |
| ferrara_599 | Left screen doesn't change page; shift lights in the wheel rim | Two red fog lamps; third brake lamp |
| ferrara_458spider | Right display always the same picture (real: radio, map); shift lights in the rim | Hard roof folds |
| ferrara_458speciale | Right display always the same; shift lights in the rim | Front flaps open above 170 km/h, rear flaps drop [13] |
| ferrara_california | Middle map screen blank; left display still; fuel | Hard roof folds |
| bugotti_veyron | Fuel always 85%; clock on the console still; two small console displays | **Wing rises and becomes an air brake** [14] |
| bugotti_veyron_sport | The same; clock face is blank grey | **The same** |
| bugotti_veyron_top | The same; clock face is blank | **The same** |
| bugotti_chiron | No revs anywhere; both side displays still (and purple); four knob displays still and beside their knobs | **Wing: 4 positions; tips to 49 degrees when braking** [14] |
| bugotti_chiron_pursport | The same | Fixed wing is right [14] |
| bugotti_chiron_supersport | The same | **Wing and air brake** [14] |

## C. The plan
Order: what a player sees most and what fixes the most cars. **One rule for all of it: your own car only.** Needles every frame, screens and lamps at most 20 times a second and only when the value has changed, nothing for far cars. One finished car first, the owner's yes, then the rest. The block hands stay as they are. No car gets simpler. The handpicked car sounds are not touched.

Costs are my estimates, to be measured on the phone test before the second car. The R34 screen already runs this way: that is the yardstick.

### 1. Living dials (all 58 cars)
- **See:** the needle of water, oil and boost climbs as you drive hard; indicator arrows, blue high beam, handbrake and low fuel light up in the dials; the four late cars get their own dashboard; Veyron fuel goes down; Chirons get revs.
- **Hear:** the relay tick stays. New: a low-fuel chime and a handbrake chime (once, not looping).
- **How:** move `R34Mfd.step` into its own file `client/EngineSim.lua` and call it in `Driving/Render.lua:240`, just before `s.dashUpdate`. It fills `DashGauges.waterShare` and new `oilShare`, `boostShare`, `voltShare`. Give the dials `indicatorState(s)` (`Driving/init.lua:1596`: it already knows blinker, beam, handbrake, traction). In `Clusters.lua:1870` add the states left, right, high, hand, lowfuel; in `:1907` the needles oil, boost, volt. In `Render.lua:293-299` use the real tank and the sim.
- **Four late cars:** add them to `CarSkin.CLUSTER_STYLE` (`:42`) and `CLUSTER_RECT` (`:137`), styles in `DashGauges/init.lua:1634`. CT9A shares the CP9A's drawing, GDB's is already in `LamboClusterArt.lua`; CZ4A and ZC6 wait in `tools/lambo/pending_clusters/` (steps in its `MERGE.md`).
- **Data per car:** needle middle, start and end angle, from the drawing (`tools/lambo/cluster_imports.py` has them painted still: turn each into a needle). Engines without turbo get no boost.
- **Sweep per car:** a small list, so old cars (AE86, GC8, CP9A, Supra, Chaser, R34, Countach, Murcielagos) don't do a modern show. Real cars checked first.
- **Adds:** 0 parts, 1 to 6 small pictures per dashboard from the same sheets. Cost: almost nothing, a few more numbers in a loop that runs already.
- **Test:** drive alone: full throttle 20 s, all needles must have moved; blink left; pull the handbrake; set the fuel to 10%.

### 2. Middle screens that live (about 35 cars), dash clocks (10 cars)
- **See:** the screen wakes with a short fade when you sit down, then shows a running clock, the station that really plays, and the map moving under your car. In reverse it changes to a parking picture whose lines bend with the wheel. Gauge pages on GT-R and Performante, needles in the extra dials of 350Z, Focus, LP560, LP570.
- **Hear:** a soft start tone; parking beeps that get faster near a wall. No car maker's own jingle.
- **How:** new `client/CarScreens.lua`, built like `R34Mfd.build`. `CarSkin.MFD_RECT` (`:207`) becomes a list, so a car can have more than one screen; the loop at `CarSkin.lua:2884` makes the panels, `Driving/init.lua:2536` starts them, `Render.lua:245` updates them. Five looks for all cars: map, radio, gauges, small one-line display, parking. Each car gets its own frame, font and colour.
  - Map: the pictures in `YangonMapArt.lua`, one or two tiles, only moved. Station: `Audio.stationName()`. Songs have no names in `Config.Radio` (only notes beside the ids): add a name to each first.
  - Parking picture: drawn, plus one distance ray five times a second. A true camera picture would mean drawing the street twice: too heavy for a phone.
  - Clocks (CT9A, GDB, AE86, Chaser, Continental, Bentayga, GT3, 3 Veyrons): one-line look, or two needles once a minute. Decide once for all: game time fits the light outside, today's clocks show the player's own time.
- **Data per car:** middle, direction, width and height of the glass from the steering wheel's middle, as in `MFD_RECT` (measure with `tools/lambo/frame_probe.py`), and which look.
- **Adds:** 1 thin part and 5 to 12 small pictures or texts per screen, on your own car only. My guess: under 0.2 ms a frame on a phone and 1 to 2 MB.
- **No real brand signs, no real app pictures.**
- **Test:** sit still a minute, the clock must change; change station; reverse to a wall; compare with the real photo from the same angle. Weak phones: the picture stays, updates once a second.

### 3. Lamps that behave (all 58 cars)
- **See:** unlock: indicators blink twice, the daytime lights fade up, the tail follows; lock: the other way round. Old bulbs glow up and fade, LEDs snap. Third brake lamp, plate lamp, red fog lamps. R8 4S: the indicator runs from inside to outside.
- **Hear:** a short unlock and lock sound (central locking). The tick stays.
- **How:** all in `CarLamps.lua`. `applyTurn` (`:384`) switches a whole lamp now: let it also take a list of pieces (`LampFx_TurnF1L`, `TurnF2L`...) and light them one by one. The real cycle is 0.4 s; the existing loop (`:486`, 12 times a second) gives five steps, exactly enough. Fade: one half-lit step for cars marked HALOGEN in `CarLamps.TINT`. Welcome show: started from `setCarPower` (`Driving/init.lua:1775`) and on foot from `CarDoors`. CZ4A: add `MirrorTurn` to the names in `applyTurn`, the parts should be there.
- **Data per car:** new lamp pieces cut the way the others were (`tools/lamps`): 5 per corner for the R8 4S, 1 third brake lamp each. Running indicators for other cars only after proof from a video of that exact car.
- **Adds:** 1 to 3 small parts per car, 20 on the R8 4S. No new light sources, only glowing parts.
- **Test:** film at dusk from behind, next to a real video; then two cars side by side so other players see it too.

### 4. Wings, air brakes, pop-ups (13 cars surely with a moving wing, 2 with pop-ups)
- **See:** the wing comes up as you speed up and goes down when you slow. Hard braking in a Veyron, Chiron, Super Sport or 12C: it stands up as a wall. AE86 and Countach open their lamps at dusk.
- **Hear:** a small electric motor; a deeper hydraulic one for the air brake.
- **How:** new `client/CarMoves.lua`: one list of moving parts for all cars: which parts, hinge point, axis, angle or lift, and what drives it. The joint is made like the doors (`CarSkin.lua:2696`, Motor6D), moved like `CarDoors.lua:94`. It works only while something moves. Each player's game works it out from speed and the `Brake` signal every car already sends: nothing extra over the network. Other cars only within about 80 studs.
- **When:** the numbers in table B; where I have none, 120 up and 80 down.
- **Data per car:** the wing must be a part of its own. In the original files it is separate on the R8 (with its four arms) and LP560; pop-ups on the Countach (HeadLightL and R) and probably on the AE86. The others must be cut like the doors were (`tools/doors.py`), with a closed panel under the wing. **Whether our cars in Studio still have these parts apart: needs the part list from Studio.**
- **Adds:** 1 to 4 parts per car, no new triangles except the panel underneath and the struts.
- **First car:** the 12C. Its wing is up already, so only the closed position is new.
- **Test:** 0 to 150 and a full stop, from behind; no gap, no flicker, plate and tail lamps not covered.

### 5. The mirrors (all 58, seat view only)
- **See:** road, sky and the lamps of the cars behind you, in all three mirrors. No sound.
- **How:** in `CarScreens.lua`: a road picture (day and night), and up to three pairs of lamps placed by the nearest cars behind. 10 times a second. Data: the mirror glass, a flat panel per mirror.
- **Adds:** 3 thin parts. A true reflection isn't possible cheaply. **Try it on one car first: if it looks like a sticker, leave it.**

### 6. Your hands' work (all 58, seat view only)
- **See:** the paddle clicks when you change up or down, the pedals go down, the lever jumps, the stalk tips when you indicate; shift lights in the 599 and 458 wheel rims and above the SLS display.
- **Hear:** a click for the paddle, 3 to 5 clips, pitch 0.92 to 1.08, only if the handpicked gear sound doesn't have one yet.
- **How:** `CarMoves.lua` again, called from `Render.lua:155` next to the steering wheel. Only the parts move, the hands stay as they are.
- **Data:** the parts are separate only in the Countach (3 pedals, lever, handbrake), E60 (pedals) and GLS (pedals, stalk) files. Everywhere else: cut out, or a small new paddle. **Needs the Studio part list.**

### 7. Wipers (all 58)
- **See and hear:** rain starts, the arms sweep and the view clears; slow in light rain, fast in heavy; a soft rubber stroke each way.
- **How:** `CarMoves.lua`, driven by `Driving.wet` (`Weather.lua:605`). Two arms per car as one part each, hinge at the foot of the windscreen (glass corners are in `Windscreens.lua`). The arcs in `GlassFilm.lua` must match.
- **Why not earlier:** it rains 3 to 5 minutes in every 20 to 40 (`Weather.lua:41-42`), about 12% of the time. Many cars show wiper arms now (white on GDB, CZ4A), baked into the body; only the R34 file has them apart.

### 8. Night cabin and the rest
- LED strips (S680, GLS surely; G20, F90, Urus, Bentayga, DBX to check) and lit buttons: glowing thin parts, one fade at dusk (`CarLamps.night()`), no light sources.
- Then, only if the first seven are liked: windows, folding mirrors, folding roofs (458 Spider, California, LP560, Performante; big work), Ferrari and SVJ flaps, engine fans.
- The 14 cars without doors belong here too, but are already a job of their own.

### Sounds
Real recordings only: Pro Sound Effects library on Roblox, by ID, played through `Audio`. Search words (not checked): "seat belt chime", "car lock beep", "parking sensor beep", "electric motor servo", "windshield wiper", "gear shift paddle click". The owner listens for a minute before a sound counts as good.

## Not sure, or not found
- How many players drive with the seat view. If it is few, put 3 and 4 before 2. `server/Track.lua` could count it.
- Running indicators on Urus, S680, GLS, DBX, Bentayga, Revuelto and Huracans: no proof found.
- Start sweep: 350Z owners argue about it; the BRZ manual has a chapter on it. Check each car.
- LFA wing speed: the manual's table names 80 and 130 km/h, I couldn't read which mode is which.
- CT9A and Bentayga: the camera was in the roof or outside, so the seat list comes from code and real photos.

## Where the facts come from
1. LP640: [automobile wiki](https://automobile.fandom.com/wiki/File:M06.jpg), [history of the LP640](https://supercarnostalgia.com/blog/lamborghini-murcielago-lp640). LP700: [technical data](https://www.autoblog.gr/wp-content/uploads/2011/02/lamborghini_aventador_lp_700-4_-_technical_data.pdf). Revuelto: [press text](https://www.zawya.com/en/press-release/companies-news/lamborghini-revuelto-the-first-super-sports-v12-hybrid-hpev-563775)
2. LP560 Spyder: [dealer brochure](https://pictures.dealer.com/lamborghinilasvegas/8a3d4d8040463872006cffbb9450da2b.pdf) (75 mph up, 56 mph down)
3. 12C: [test drive](https://www.autoevolution.com/testdrive/mclaren-mp4-12c-test-drive-2013.html) (32 degrees, 69 when braking), [air brake](https://carmagazine.co.uk/spy-shots/mclaren/mclaren-mp4-12c-2010-the-airbrake-in-action)
4. R8 first shape: [100 km/h](https://audiworld.com/?p=2267), [120 km/h](https://www.audi-mediacenter.com/en/the-audi-r8-5-dot-2-fsi-quattro-2559/exterior-2655)
5. R8 4S: [exterior](https://www.audi-mediacenter.com/en/the-fastest-production-audi-ever-the-new-audi-r8-4421/exterior-design-4430), [headlamps](https://www.audi-technology-portal.de/en/electrics-electronics/lighting-technology/audi-r8-v10-plus-led-headlights-with-audi-laser-light), [inside to outside, 400 ms](https://www.audi-technology-portal.de/en/electrics-electronics/lighting-technology/audi-r8-spyder-v10-led-headlight-with-laser-spot)
6. SL65: [press text](https://paultan.org/2008/07/13/mercedes-benz-sl65-amg-black-series/)
7. LFA: [owner's manual](https://assets.sia.toyota.com/publications/en/om-s/OM77029U/pdf/LFA_OM77029U.pdf), [Nürburgring package](https://media.lexus.co.uk/lexus-presents-lfa-nurburgring-package/)
8. Supra: [Toyota, 1993](https://global.toyota/en/detail/7868203) (down above 90 km/h, up below 70)
9. SLS Black Series: [evo](https://www.evo.co.uk/mercedes/mercedes-sls-amg-black-series/7322/mercedes-sls-amg-black-series-2013-2014-review-amgs)
10. S-Class light show: [Mercedes shop](https://shop.mercedes-benz.com/en-nl/connect/pdp/digital-light-with-projection-function/714) (only with the special headlamps)
11. Flaps: [SVJ](https://www.lamborghini.com/en-en/news/aventador-svj-ala), [Performante](https://www.thedrive.com/news/9328/watch-lamborghini-explain-the-huracan-performantes-active-aero-system)
12. Urus: [parts list](https://club.autodoc.co.uk/manuals/electrics/turn-signal-light/lamborghini/urus)
13. 458 Speciale: [Ferrari](https://458speciale.ferrari.com)
14. Veyron: [Bugatti, 113 degrees in 0.4 seconds](https://newsroom.bugatti.com/press-releases/113-degrees-in-0-4-seconds). Chiron: [four positions](https://autozine.org/Archive/Bugatti/new/Chiron.html). Pur Sport: [fixed wing](https://newsroom.bugatti.com/api/en/press-releases/pdf/the-technology-of-the-bugatti-chiron-pur-sport-in-detail)

I read these as search results, not every page in full. What each car's screen, clock and gauges look like comes from the ten notes in `Cars against the real ones/`, with their photos.
