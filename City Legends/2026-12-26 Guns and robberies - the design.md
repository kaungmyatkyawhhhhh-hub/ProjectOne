# Guns and robberies: the design (26 Dec 2026)

Owner, 26 Dec: *"we need to add guns into this game because rn is super boring and we need more robberies like jailbreak and it need to be as addictive as jailbreak or even more addictive"*. The owner's friends found the game boring. This replaces the older "no guns" lines.

**The rule:** one player alone has the danger (a clock, a shutter, a crash that costs money), the choice (quiet or loud, one more case or out) and the goal (the bag at the drop-off, the next one straight after). Friends and police players add to it, nothing needs them.

## The round, 3 to 4 minutes
1. **Get the gun** at the drop-off by Myanmar Plaza (free, once). It is also where you cash in, so you are always at the start of the next round.
2. **Rob**: with your hands, another game in every place (see "The hand games"), or loud with the gun.
3. **Get away**: every crash costs money from the bag. After a loud one the bag also starts to lose value when you are slow. Never below 40%.
4. **Cash in** at the nearer of two drop-offs (Myanmar Plaza, and new: the grass by the river, 1,900 studs from the bank): pay card, streak (x1.1 up to x1.5), the next open robbery with one GO button.

## Guns (made up, no real makes)
| | Price | Shots | Between shots | Reload | Range | Power |
|---|---|---|---|---|---|---|
| **Kite**, small pistol | free | 8 | 0.3 s | 1.4 s | 170 studs | 1 |
| **Monsoon**, short pump gun | $30,000 game cash | 4 | 0.75 s | 2.2 s | 60 studs | 4 |
| **Cicada**, sub-machine gun (27 Dec) | $80,000 | 24 | 0.1 s | 1.9 s | 110 studs | 0.7 |
| **Padauk**, rifle with a wooden stock (27 Dec) | $220,000 | 20 | 0.2 s | 2.4 s | 300 studs | 1.5 |

- Ammo never runs out, only the magazine. Paid gun = comfort, not power over people. **No guns for Robux.**
- What they are for: ATMs, glass cases, cameras in the bank, the doors of the cash truck.
- **Who can be hit:** only police players and wanted players, and only by each other. Everybody else never, the server decides it. People on the street duck and run.
- **Nobody falls, limps or bleeds** (this keeps the age label Mild, see below). A police hit fills the catch bar by a tenth and shakes 3% of the cash out of the bag. A robber's 5 hits on an officer = that officer can't catch for 6 s.
- Put away by itself: in the car (except behind the truck), in the lockup, at work, in a race, in the first drive, and near all 575 pagodas, monasteries, churches, mosques and temples of the map (`shared/HolyPlaces.lua`).
- Phone: a GUN button on foot; then a big FIRE button. Hold it = it keeps firing, slide the thumb on it = the camera turns. The gun looks for the nearest target in the middle of the screen by itself. PC: Q, then the mouse. Pad: d-pad left, R2.

### The ladder and the police's tools (27 Dec; the owner: "police have handcuffs, pistol, electrocuters as default and they can buy ak47 and more better guns later, same for criminals too")
- **Police from the first second:** handcuffs, stun gun, Kite. **Robbers:** nothing, then the Kite from the crate. The three better guns: robbers at the crate, police at the lockers in the station. One list of owned guns for both sides: simpler, and nobody pays twice or loses a gun by changing sides.
- **Seconds to stop an officer** (gun still in the pocket / in the hand, 10 studs): Kite 1.2 / 1.2, Monsoon 1.1 / 0.7, Cicada 1.2 / 0.9, Padauk 1.3 / 0.8. At 50 studs the Monsoon needs 6 s, at 100 the Cicada 6 s, at 160 the Kite 6 s and the Padauk still 1.3 s.
- **Prices from what an hour pays** (`tools/economy/model.py`): a slow new player has the Monsoon after about 32 minutes, a middle one the Cicada after 1.6 hours and the Padauk after 4.3.
- **Alone it is fun for a robber:** an ATM opens in 8, 2, 12 or 6 shots, the cash truck's doors faster with every gun. **A police player alone has nothing to shoot at yet.**
- **Stun gun:** 28 studs, one shot, 6 s to load; a crawl for 2 s, then 6 s safe. Nothing on a car. It works on somebody who breaks out of prison too.
- **Handcuffs:** 9 studs, somebody who stands, walks into a corner or is stunned; 0.9 s, then the same arrest and pay. The old arrest (stay close 4 s) goes on beside it: it is the only one that works on cars.
- "Banyan" was the rifle's first name: a company that makes gun parts is called that. The names were searched, no trademark lawyer looked at them.
- Tests: `python tools/guns/test_guns.py` (24 s). Files: `GunData`, `Guns`, `GunsClient`, `GunBar`, `GunShop`, `ToolFx`.

## Robberies
| | Quiet | Loud | Danger alone |
|---|---|---|---|
| **ATM** (10, closed 4 min) | grab the flying notes: $1,000 to 2,000 when you catch them all, no star | a red pack or 8 shots: a quarter less, 1 star | the bag loses value on the way |
| **Bank** (bag $15,000, 5 min) | the vault's wheel, 4 numbers: 75 s inside | turned too fast: 50 s | the shutter comes down: still inside = the bag is gone. Each camera you shoot = 5 s more |
| **Gems** (20 cases, 7 min) | cut the glass along the line, narrower every case | off the line or 2 shots at the glass: 45 s | same shutter |
| **Cash truck** (new, about every 8 min, 2 min on the road) | none | 40 points at its back doors: a shot from inside the moving lane of light counts 3, any other 1. Then 8 bags fall on the road: drive over them | traffic, and it reaches its depot |

- Bank: at the cash carts you grab with fast taps while a camera turns; every handful is a choice with the clock running.
- The truck drives Kabar Aye Pagoda Road past Myanmar Plaza, one way and then the other. The game's own traffic makes room for it.
- The truck is one path worked out from the server's clock: no network traffic, each player gets his own bags.
- Cash truck pay: 8 bags of $800 to 1,300.
- What a good player makes with a streak of 3 (counted, not played): two ATMs $2,000 a minute, bank $3,350, gems $1,700, truck $3,100. A delivery: $1,370.
- After a full hour of robbing (over $180,000) robberies pay a tenth.

## The hand games (26 Dec, late evening)
Owner: *"and also u see in pickpockets, in robbing, its not just holding the proximityprompt and instead its super fun"*. And on the car jobs, the same evening: *"Not fun"*. So **no robbery has "hold the button and wait" or the tap bar any more.** Each place is its own thing for the hands: you can be good or bad at it, every hit has a sound, a movement and (where the phone can) a tick in the hand, and there is a danger while you do it.

Then the owner on the first version, which was drawn flat on the screen: *"i dont think all robberies should be in 2d"*. So **all of it now happens in the world, on the real thing**: the camera goes close, your own two arms (your skin, your shirt) reach for it, and nothing lies over the picture. On the screen are only one short hint, the bag's sum with the clock, and the red X.

| Place | What you do | Good | Bad | Danger |
|---|---|---|---|---|
| **ATM** | 12 notes fly out of its own slot towards you: tap them, your hand snatches them and puts them in the bag. PC also E | each note is money, the count and the sound climb | a missed note is lost money | 3 red packs with paint fly between them: touch one = alarm |
| **Bank vault** | turn the wheel on the real door with your thumb (mouse, mouse wheel, right stick); your hand lies on its rim. It ticks louder and the lamp on the door glows warmer near the number: let go on green. Four times, right and left | a deep clunk, the next bolt | let go too early: it runs back | turned too fast = alarm |
| **Cash cart** | tap fast: left hand, right hand, the bundles on the cart get fewer. 8 taps are a handful | the faster the more | | a camera on a pole turns to you and everything goes red: stop, or it sees you = alarm and that handful is gone |
| **Glass case** | follow the line on its own glass with your finger, the cutter hisses and sparks | a clean ring, the cut-out glass falls in, you take the stone | off the line = crack, noise | the line gets narrower with every case; the big dome has two harder rings |
| **Broken case** (shot open) | scoop the stones with fast taps, no camera | | | you made noise: the shutter's clock runs |
| **Cash truck** | keep the car in a lane of light behind it. The lane jumps from side to side | in the light each shot counts 3 (big sparks, a clunk) | beside it 1 | traffic, your own speed |

- Alone on a phone with one thumb; the server knows every note, number and line and judges what you send (a cheater is as slow as a very good player, test `t11_robberies.lua`).
- While your hands work, only the robbery is on the screen: the tiles and the map go, the stars and the shutter's clock stay at the left. Red X, B or walking away = leave, what is in the bag stays yours.
- Taken from our clip studies ([[2026-12-24 Reference study - PICKPOCKET Maybach clip]]): only the feeling (close camera, one finger, the risk of being seen).
- **How a thumb hits things in the world:** the rules (`shared/HandData.lua`) count in px of a field. That field is now a flat sheet in the world (on the glass, on the wheel); your finger is where the camera's ray through it meets the sheet. Notes fly towards you along that ray, so they get bigger but stay under the same spot. So rules, server and tests did not change.
- **The pieces:** `tools/guns/hand_kit/` (our own renders as the sheet and the texture, 15 pieces, 4,400 triangles all together, gate passed), asset 93350133981005, picture 122340231991946, put in with `HandKitPlace.luau` -> `ReplicatedStorage.HandKit`. The vault door's lock, the cash carts and the money on them stand in the bank for everybody now (they were plain gold and green blocks). The sounds: the list below.
- Code: `shared/HandData.lua` (makes and judges them), `client/HandGames.lua` (what you see and do), `server/Rob.lua` (`openLock`).

### Played in the world, on a phone-size screen: version 3001 (26 Dec, 22:30 to 23:15, test save, one player)
- **Works:** ATM twice, 12 notes, $2,088 and $3,120; vault, four numbers in 10 s, a mistake costs a star; cart with the camera on its pole (seen = red, alarm, stars), $13,650; glass case clean ($1,362) and with a slip (crack, 3 stars, $1,486); the dome with two rings, $7,500; stones from a case that was shot open; the lane of light lies on the road behind the truck. A real mouse turns the wheel, picks up stones and presses the red X. X and walking away close it: camera, buttons and body are back, the bag stays.
- **Repaired because of the Play:** his own body stood in the picture; notes grey the first time (the picture is loaded when the first prompt shows); arms too thick and without a sleeve; the vault's four lamps sat inside the door's front plate; lamps, camera eye and stones stayed white (a mesh with a picture ignores its colour); the cut line could not be seen on white cases; the open vault door stood in the second cart (cart moved 6 studs); the camera stayed stuck when something else moved it in the same moment; "Cash truck" news lay over his hands (now it waits).
- **One-button check SHORT, with guns and once as in the live game:** all rows about the game pass except two that are explained: "save" (the test gives two cars and a house, and the goals for them pay within 5 seconds, in the middle of its look: everything only went up) and once the small pay line under LEVEL. "names" is another session's new file that is not in Studio.
- **Not tried by a person:** a real phone and thumb, two real players, Burmese while playing (the words are checked), hits on the truck while driving by hand in the lane.

### Sounds: one name per moment (`Config.Sounds`, played with `Audio.play`)
The owner wants real recordings from Roblox's library behind these names. Change the id there, nothing else. Those marked * still share a sound with others until then.

| Name | Moment |
|---|---|
| RobStart | the bag opens, his hands begin (every place) |
| RobNoteOut*, RobRedOut* | ATM: a note / a red paint pack flies out |
| RobNote, RobMiss*, RobRed* | ATM: snatched (higher in a row) / got away / paint: alarm |
| RobTick*, RobGreen*, RobBolt*, RobSlip*, RobTooFast* | vault: wheel ticks / lamp turns green / bolt slides back / let go too early / turned too fast |
| RobCash*, RobWatch*, RobStare*, RobSeen* | cart: bundle into the bag / camera is about to look / it looks / it saw him |
| RobCut (loop), RobCrack*, RobGlassOut*, RobStone* | glass: cutter / off the line / cut piece comes out / stone into the bag |
| RobLane*, RobLaneIn*, RobTruckHit* | truck: lane jumps / car is in it / a shot from the lane hits |
| RobFull, RobAway, RobCaught | bag is full / out of the building with the bag / BUSTED |
| RobAlarm (loop, played by the server in the street) | an ATM's alarm |

The names Hand* stay: `client/JailClient` still uses them.

## Five minutes with friends: what to try
1. Drive to the brown crate at the drop-off by Myanmar Plaza (orange mark on the map), get out, take the Kite (free).
2. Walk to the ATM by the plaza. Grab the flying notes, not the red packs. At the next one touch a red one on purpose, or shoot it open.
3. Drive the bag to the drop-off without crashing. Press the green button on the pay card for the next one.
4. The bank: turn the wheel four times, then grab from the carts and stop when the camera looks. Get out before the shutter is down.
5. When the truck drives past the plaza: get behind it into the lane of light, FIRE, drive over the bags.
6. One friend takes the police job and hunts the robber.

Ask afterwards: "Which one do you want to do again?" and "When did you want to stop?"

## Off switches (`Config.lua`)
**`Config.Guns.On` is `RunService:IsStudio()` since 26 Dec, 21:40:** guns and the cash truck work in every Studio test and stay off in the live game until the rating form is answered. When it is: `Config.Guns = { On = true }`. Reason: the owner publishes with Studio's button, and that sends whatever is in Studio.

`Config.Guns.On`, `Config.Robberies.Locks` (the hand games; off = hold the button as before), `.Shutter`, `.Risk`, `.Streak`, `.Truck`.

## The models and sounds
- Both guns, the crate, the cash bag and the shutter are our own: design sheets from Gemini (`tools/guns/kit/sheet_guns.png`, `sheet_props.png`), built by `tools/guns/kit/build_guns.py` (4,500 triangles all together, one part per gun), asset 87466817263060, put in with `GunKitPlace.luau`. The first sheet's pistol looked like a real one and was thrown away: ours have an eight-sided block with a brass kite, and a brass funnel with a drum.
- The three gun sounds are made in code (`tools/guns/sounds/gun_sounds.py`). The free ones in Roblox's store are mostly ripped from other games.
- The new screens and prompts: `client/RobCards`, `RobClient`, `GunsClient`, `TruckClient`; the rules: `server/Rob`, `Guns`, `CashTruck`; the test: `tools/market/money_holes/t11_robberies.lua`.

## Two fresh reviewers read the code before Studio
They found 27 faults (12 on the server, 15 on the player's side, two of them the same). All repaired, the worst now have a test in `t11_robberies.lua`:
- A saved gun did nothing at the truck until you had taken it out once on foot.
- Ways round the danger: calling a car inside the bank (it carried you and the bag outside), falling over inside, emptying the truck while it still waits, holding a lock for ever, finishing a robbery as a police player, a friend in a patrol car as a cash machine (an escape now pays once in 5 minutes).
- One noise made an ATM "loud" for good. Now it is quiet again after 25 s; the bank's vault stays shut for a minute if you made a noise and gave up.
- On a shaky phone connection the two bullet counts drifted apart and shots were lost. Now a late shot counts.
- FIRE covered the car's level (phone), the cash (PC), the gift rows and the chat.

## Played in Studio, version 2982, still with the tap bar (26 Dec, evening, test save, one player)
On the phone screen (812 x 375) with the real buttons and the server's own answers; the car and the walker were put in place by the test, not driven there by hand.
- **Works:** gun from the crate and its goal; ATM by taps (a miss = alarm, 1 star) and by 8 shots; bank: 4 taps, 3 cash carts, $10,844; staying inside: the shutter comes down in the real doorway, the bag is gone, you stand outside; gems quiet and loud (3 stars, 43 s left); cash truck: 20 shots from the car, 8 bags, three crashes cost $2,512, $13,408 paid; NEXT sets the pin; the second gun bought for $30,000; the gun goes away by itself near a pagoda and in the car; flash, light and sounds. PC: Q, E for the taps, nothing overlaps.
- **Repaired because of the Play:** the daily gift lay under FIRE (`Activities` switched it on again every frame); "CASH GRABBED" lay over the loot card (now only the sound and the flying cash, the card has the sum); "goal done" shone through the pay card (now it waits); the shutter's clock was missing until the first bag.
- **One-button check:** SHORT 12 of 12 on the saved version **2982**; FULL on 2977 with a robbery, a stand-in officer, jail, low-end mode, Burmese and PC: all of it passed. One SHORT in between failed on a small text that is older than this job (the pay line of the "LEVEL" banner, 8 px on a phone).
- **Not tried by a person:** a real phone, a second player, a real police player with a gun (only with stand-ins in the tests), the drive itself with traffic.

## Where the numbers come from
Study of 26 Dec (what the best cops-and-robbers games do; rhythm only, no names, maps or art): robberies of 2 to 5 minutes with 5 to 6 minutes until they open again; always one open; a free pistol in the first minute; guns open things first; the bag fills where you see it; slow delivery costs but never everything; aim help on phones is on by default. Traps to avoid: a robbery that needs two people, 10 minute survival waits, shooting people who aren't in a crime, tyres that stay broken.
Our own yardstick: a delivery pays about $1,370 a minute, the old bank $1,800 to 2,750. Robberies stay about there before the streak (bank $2,800, truck $2,580, ATMs $1,680, gems $1,410).
No guards on the truck: they would be computer police.

## Roblox's age form (read 26 Dec on Roblox's own pages)
**The answers the owner gives are in [[2026-12-26 Get the first players in]]** (that page is the newer one; where this table differs, that page counts). The form is now the **Content Ratings Questionnaire**.
- **Guns alone change no answer:** direct violence against humans in a realistic world is already in the form because of the cars that knock people over.
- **"How they react" is Realistic for the whole game,** not because of the guns: people hit by a car say "ouch", Cortion holds where it hurts. Roblox's example for Realistic is "Characters react to pain". My first version of this table said "unrealistic": true for the guns only, so wrong for the form.
- **What that does to the label is not known.** Hoped for: Mild (today's players stay) or Moderate (5 to 8 year olds need a parent's OK). Other developers got 18+ with "Realistic". The Preview page shows it before anything is sent. **18+ there = don't send;** then the "ouch" and the pain reactions go first.

| Question | Answer |
|---|---|
| Age-restricted content (first question) | No, then the full questions |
| Violence | Yes: against humans; world realistic; style animated; reactions **Realistic** (the car hits; the guns alone would be unrealistic); often far away, rarely close up; direct |
| Blood, gore, fear, language, alcohol, drugs, crude humour | No |
| Gambling | No |
| Digital purchases / paid random items | Yes / Yes |
| Chat, block, report, moderation | Yes |
| Realistic descriptions of crimes (robbery, kidnapping) | No: ours are arcade robberies |
| Crime techniques, terrorism, hate symbols | No |
| Social hangout, sensitive issues, free creation, AI, other games' content, feeds | No |

- **What would break it:** people limping, falling or in pain, wounds, blood, shooting at people on the street, real guns or real robbery methods, a gun pointed at somebody on the icon or thumbnail. "Realistic" reactions gave other developers 18+.
- Send it again **together with** the gun update, and look at the Preview page before pressing Send. Not sure until then: the live form itself.
- Separate from the label: until the under-16 check of the game is passed, only age-checked 16+ and Trusted Friends can play.
- Sources: create.roblox.com/docs: content-ratings, kids-and-select, publish-games-and-places, paid-random-items, thumbnails; devforum t/4985897.
