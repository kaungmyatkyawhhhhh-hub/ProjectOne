# Flame tunes: what real cars do (28 Dec 2026)

Numbers per car: `Games/CityLegends/tools/exhaust/flame_table.lua` (65 cars). In the game since 28 Dec: [[2026-12-28 Car sounds - R35, R8 V8, Gallardo, burble, flames]].

## Short answer
- You are right: a flame is **not** the same as pops and bangs. They are two settings. On a tuner forum one owner asks for exactly that, flames without bangs; the advice there is **much more fuel** when you lift, which makes softer bangs and a flame at the tip ([HP Academy](https://www.hpacademy.com/forum/general-tuning-discussion/show/flames-yes-pops-and-bangs-nono/)).
- Our flames come too early. We start at 40 % rpm with 6 to 9 bangs. The table starts at about 58 to 77 % of the redline (the anti-lag Evo VI champion at 47 %), with one big flame on most cars, on a hot exhaust, then a pause.
- Every Japanese car in the list can take one (your rule). Most by software; the AE86 and the LX 570 with a spark-plug kit.

## What is sourced and what is my estimate
- **Sourced:** how flames form, the tools, and the reports on single cars listed below.
- **Estimated: every number in the table** (rpm, gear, heat, wait, size, blue). I found no page that gives the flame rpm or gear of one of these cars. I set them from engine type and redline.
- Many forum pages blocked me. Those marked * I know only from the search summary, not the full page. Forum posts are one person's word.

## How a flame forms
1. You lift off. A normal car **cuts the fuel**, so there is no flame. A flame map keeps fuel coming and fires the spark very late, so it burns in the pipe. A tuner's example: about -20 degrees, up to -40 on some engines, only between **3,500 and 7,000 rpm** ([HP Academy](https://hpacademy.com/forum/practical-dyno-tuning/show/flames-out-of-the-exhaust-1)).
2. **No catalyst.** The catalyst burns the fuel first, and breaks if this happens often ([Car Throttle](https://www.carthrottle.com/news/what-causes-flames-cars-exhaust)).
3. **Rev limiter or gear change that cuts the spark, not the fuel:** raw fuel goes into the pipe and lights ([HP Academy](https://www.hpacademy.com/forum/general-tuning-discussion/show/supercar-redlining/)). MG Flasher says the same: spark cut makes flames, fuel cut does not ([MG Flasher](https://mgflasher.atlassian.net/wiki/spaces/MGFLASHER/pages/614760467/Antilag+Launch+Control)).
4. **Anti-lag** keeps a turbo spinning after you lift, with spark at 35 to 45 degrees after top. It switches off when the engine gets too hot ([Wikipedia](https://en.wikipedia.org/wiki/Antilag_system)). Haltech's standard settings: not under **3,000 rpm**, not under **60 °C** water, at most 5 (probably seconds) ([Haltech](https://support.haltech.com/portal/en/kb/articles/anti-lag-elite)).
5. **Spark-plug kit:** a plug in the tailpipe and a box that cuts the ignition for a moment. You rev, then hold a button. One seller says it is not for fuel-injected cars ([Hot Licks manual*](https://www.scribd.com/document/828738693/HotLicksBasicInstructions), [Speedway*](https://www.speedwaymotors.com/Dual-Exhaust-Flame-Thrower-Kit%2C23209.html)). On an injected AE86 or LX 570 the kit is therefore a game liberty; a stand-alone ECU is the real way.

## The questions
| Question | Answer | From |
|---|---|---|
| Lift-off rpm | Tuners set a lowest and highest rpm, and a lowest speed | [MHD](https://mhd-tuning.atlassian.net/wiki/spaces/MFS2/pages/10813500) |
| How long | One BMW owner: about 0.5 s normal, 1 s sport | [forum search*](https://g42.bimmerpost.com/forums/showthread.php?p=24839377) |
| One or many | Both exist. No page counts them; "one" is your rule | estimate |
| Full-throttle upshift | Yes on a 458 without catalysts: big flames | [FerrariChat*](https://www.ferrarichat.com/forum/threads/how-many-458-italias-with-original-ecu-and-exhaust-crackles.544337/page-11) |
| Launch | Aventador SVJ, only when the engine is warm | [Carscoops](https://www.carscoops.com/2019/07/watch-a-lamborghini-aventador-svj-spit-flames-with-launch-control/) |
| Which gears | Nothing found. Short gears 2 to 4 reach high rpm often; long gears rarely do | estimate |
| Wait between flames | Nothing found. The pipe must fill with fuel again | estimate |
| Turbo or not | No direct comparison found. A turbo engine runs richer and hotter, so it starts lower and bigger | estimate |
| Gearbox | A double clutch or robot box can cut the spark on each shift. By hand you lift, so it is a small lift-off flame. A soft automatic does it least | estimate, apart from the McLaren |
| Colour | Yellow or orange = a lot of fuel, blue = a cleaner burn (measured in cylinders, not pipes) | [Colortune*](https://minimania.com/How_Colortune_Works) |
| Length | Over 2 feet with a very rich map; "six foot" for a McLaren 12C | [HP Academy](https://hpacademy.com/forum/general-tuning-discussion/show/big-flames), [CarBuzz](https://carbuzz.com/news/how-to-shoot-the-best-flames-in-a-mclaren) |

## Cars where I found something real
| Car | What was found |
|---|---|
| Supra Mk4 | A custom one with ProEFI anti-lag spits flames ([autoevolution*](https://www.autoevolution.com/news/custom-toyota-supra-spits-flames-video-73091.html)) |
| Evo X | Rolling anti-lag from 3,000 rpm, flames named ([EvoScan](https://evoscan.com/product/rolling-anti-lag-for-sst-mr-and-gsr-on-tephraxmodv3/)) |
| Evo 6 and 9 | Evo 4 to 9 can get anti-lag through their own air system ([Wikipedia](https://en.wikipedia.org/wiki/Antilag_system)) |
| Chaser | Link G4X plug-in ECU; a drift car runs anti-lag with it ([Link seller*](https://torque-gt.co.uk/products/link-g4x-plug-in-ecu-jzx100), [Motor Fan*](https://motor-fan.jp/?p=782355)) |
| Impreza GDB | Burble maps are sold ([Import Image*](https://www.importimageracing.com/products/ctt-cobb-custom-protune-w-burble-map-map-only-single-fuel-subaru-wrx-02-24-sti-04-21-legacy-gt-05-12)) |
| BRZ | A tuner says he has done flames on these with EcuTek ([HP Academy](https://www.hpacademy.com/forum/general-tuning-discussion/show/ecutek-racerom-gt86brzfrs-flame-map-tune/)) |
| 350Z | Extra fuel before the cut gives flames, UpRev ([My350Z*](https://my350z.com/forum/tuning/596681-two-step-using-uprev-on-a-boosted-and-na-350z.html)) |
| M3 F80, M4 | Burble length and strength can be set ([EcuTek](https://ecutek.atlassian.net/wiki/spaces/SUPPORT/pages/16252935/BMW+RaceROM+Burble+Control)) |
| M5 F90 | Burble off, mild or aggressive ([Weistec*](https://www.turnermotorsport.com/p-22690724-weistec-bmw-m5-f90-s63tu-w1-ecu-tune/)) |
| CLS 63 | A tuned one pops on lift-off and downshift ([MBWorld*](https://mbworld.org/forums/c218/612098-m157-tune-downpipes.html)) |
| CLA 45 | Pops and bangs flash is sold ([VR Tuned*](https://www.vividracing.com/blog/mercedes-cla45-ecu-flash-with-pops-and-bangs)) |
| R8 V10 | Burble map, only with a full race exhaust ([VR Tuned*](https://www.vividracing.com/blog/audi-r8-v10-ecu-tune-high-revving-power)) |
| 911 GT3 | A valved exhaust is sold for flames on upshifts ([NGP*](https://store.ngpracing.com/products/valvetronic-valved-sport-exhaust-system-for-porsche-gt3-991-1-991-2)) |
| McLaren 12C | Its exhaust melted its own bumper after heavy revving ([Car Throttle](https://www.carthrottle.com/news/watch-flaming-aftermarket-exhaust-melt-12cs-bumper)). The sister 650S cuts the spark on upshifts ([Autocar*](https://www.autocar.co.uk/node/60911)) |
| Murcielago | No catalysts: yellow flames with the cracks on lift and downshift ([evo*](https://www.evo.co.uk/lamborghini/murcielago/8398/lamborghini-murcielago)) |
| Gallardo | Blue flames on shifts with bypass pipes ([6SpeedOnline*](https://www.6speedonline.com/forums/648688-post1.html)) |
| Revuelto | Flames on the dyno with a Gintani exhaust ([Italpassion*](https://www.italpassion.fr/en/lamborghini/preparer-sets-new-lamborghini-revuelto-v12-on-fire/)) |
| Chiron Pur Sport | Steady **blue** flames at full throttle ([Supercar Blog](https://www.thesupercarblog.com/watch-the-bugatti-chiron-pur-sport-spit-flames-at-full-throttle/)) |
| Continental GT W12 | Pops and bangs, off-road use only ([Viezu*](https://viezu.com/blog/bentley-continental-gt-performance-upgrades-styling/)) |

**No real flame tune found (`can = false`):** Maybach GLS 600, Maybach S 680, Bentayga W12, Veyron and its two trims. "Not found" is not proof that nobody has done it.

**Weak ones:** GT-R R35 and R34. The tools exist (EcuTek, Cobb, Haltech, Link), but I found no page about their flame map. LFA, 599, California, M3 E92, M5 E60, SL 65, DBX, 22B, AE86, LX 570 and Countach: nothing on flames, engine type only.

## How the game could use it
1. Lift-off: a flame only above `lift`, after hard throttle, in `gears`, with the exhaust hot (`heat`), and `wait` seconds after the last one.
2. `kind = "one"`: one deep pop and one big flame. No crackles. Pops and bangs stay a separate part.
3. Upshift: only above `shift` at full throttle, with the same `wait`, so not on every gear.
4. Only the Evo VI champion has `chain`. The Anti-Lag part could give it to the other turbo cars.
5. `lift` and `shift` are real rpm. A Rev Limiter part or engine swap should move them by the same share.

Differences to know: the table uses the 2015 CLA 45 and G 63 (7 gears); `CarPhysicsData` still has the newer ones (8 and 9 gears). The LX 570 is not in the game data yet. The CLA 45 and CLS 63 are the new cars coming, not the put-away old models.
