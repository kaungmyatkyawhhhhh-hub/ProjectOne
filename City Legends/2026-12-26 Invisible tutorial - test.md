---
tags: [city-legends, test, first-minute]
created: 2026-12-26
---
# Invisible tutorial test (26 Dec 2026)

Owner: hide every popup, arrow and instruction, let three judges look at the spawn, then change light, paths and landmarks until all agree.

**True answer (since 27 Dec):** straight on, 832 studs, then stop at the right kerb where somebody waves: "Golden Valley Villa" (34816, 50.8, 26075). Until round 1 it was 87 studs further on. A new player starts in the car, never on foot.

## Rounds
| Round | What was there | Direction | Where they would stop |
|---|---|---|---|
| 1 (27 Dec, day, three new Sonnet judges) | nothing added | "straight" three times, but only 20, 25 and 10 sure (15, 20, 10 further on) | all three the SAME kerb: the paved opening with the round kerb and the tall white lamp, before the yellow shops. "Nothing really tells me." The real drop was 87 studs past it |
| 2 (27 Dec, six new Sonnet judges, three by day, three by night) | the waving customer with the red umbrella + the opening balloon over them | "straight" six times, 25 to 40 sure at the start, **70 to 80 further on** | all the SAME: under the balloon, by the red umbrella on the right kerb |

**Changed after round 1:** the drop goes to the kerb they chose (the place was right, our point was wrong); somebody in the one yellow shirt of the street stands there, waves and whistles (`client/FirstCustomer`, whistle = Pro Sound Effects 9120687117) and hops when the parcel comes; the show cars stand closer together so the brakes keep their room (115, 240, 365, 525 instead of 135, 275, 415, 610). Not seen in Studio yet.
Picture 5 (driver's seat) of round 1 was useless: the camera was inside the driver's head.

**Passed on 27 Dec.** What did it: one landmark that is higher than the trees and brighter than the sky, red and cream like the umbrella under it (26 studs wide, 62 up; `tools/yangon/opening_balloon`, in the game `ReplicatedStorage.PedKit.OpeningBalloon`, raised by `client/FirstCustomer`). Only the new player sees it, only in the first drive; it goes when nobody looks at it. The customer alone (umbrella, waving) was only found from 200 studs on, at night not at all.
Still said by the judges: nothing tells WHAT waits there. In the real game the parcel card does (it was hidden for this test). Pulls to the side: the Sedona wall.
Picture 5 must be taken with the game's own key V (`_G.LOOK.free()` first), else the camera sits in the driver's hair.

![[2026-12-27 Opening balloon over the first drop (start and 150 studs before, day and night).jpg]]

**Expected:** "straight" is easy, the car points that way. The hard part is **where to stop**: today only the blue column says it. So all three must also name the same stopping place in picture 9.

Tools: `Games/CityLegends/tools/invisible/hide.luau`, `look.luau`.

## What tells the player today
All in `src/client`.

| When | What | Where |
|---|---|---|
| Menu | "LANGUAGE" | MenuPages 700, MainMenu 1705 |
| Menu | "PICK YOUR FIRST CAR", green DRIVE | MenuPages 740 |
| In the car | HOLD GAS, STEER, BRAKE: gold frame, bouncing arrow, keys | Guide 295-336 |
| In the car | GAS, BRAKE, steering buttons | TouchDrive screen |
| After GAS | parcel, metres left, SKIP | Guide 385-404 |
| After GAS | **blue column over the drop**, 60 tall | Activities 182, 602-604 |
| Slow car | THREAD THE NEEDLE + cash | Guide 497 |
| Drop | DELIVERED + cash | Activities 658 |
| 7 s later | next parcel: arrow, metres, card "Drop at", DELIVER | Activities 251, 278, 393, 601-606 |
| or | "Next goal: ..." | Guide 681 |
| After SKIP | "follow the arrow" | Activities 240 |

Silent in the first drive, hidden too: goal line (GoalsClient 520-531), map and waypoint (Minimap 583, 967), offers, race and dispatch signs (Activities 133, 142), job ring (JobsClient 183), robbery signs, every "press E" prompt.

Kept: street, shop and hotel signs, road paint, lamps, traffic, the five staged cars (Guide 49; they stand still until GAS).

## What stands there (from the data)
Studs from the start; + is right of our lane.

- **Start:** Sedona wall, board and rain trees right; lake, lawn and palms left; Myanmar Plaza junction behind.
- **0 to 540:** no lamp of the street kit on the right. The night note measured a 226-stud gap by the Sedona sign.
- **All along:** planted median left; its street-kit lamps start at 676.
- **536 to 740:** lamp, poles, shophouses and a villa right (+36 to +110).
- **783 to 823:** side street right. Another at 1014.
- **876:** paved yard (+40), also the garage of the car job: keep 26 studs round (34843, 26034) free.
- **911:** pale 4-floor house (+71). **919: the goal, an empty kerb.** 1000: yellow 5-floor house with shop signs (+38), lamp.

Only Studio can tell (`_G.LOOK.street()` lists the first two): lamps that really stand, lit signs, whether trees hide the goal, how bright the yard is.

## Judges' question (the same for all three, nothing else)
> These pictures are from a game you have never seen. Nobody has told you anything about it. Picture 1 is what you see in front of you. Picture 2 is to your left, picture 3 to your right, picture 4 behind you, picture 5 is from the driver's seat.
> 1. What do you see first? And second?
> 2. Where would you go? Where exactly would you stop?
> 3. Which direction: left, straight, right or back? One word.
> 4. How sure are you, from 0 to 100?
> 5. Why? Name what in the picture made you choose.
> 6. What confuses you, or pulls you another way?
> Use only the pictures. If nothing tells you, say so.

Then pictures 6 to 9, same judge: "You went on. These are four views further along, in order. Answer the same six questions."

**Pass:** three times "straight", each 70 or more, and the same stopping place in picture 9. New judges for every round.

## First ideas, in this order
Judge first, then change one thing at a time.

1. **Goal house lit.** Two warm wall lamps (255,180,95; brightness 1.5, range 40, no shadow, night only) at (34872, 60, 26008) and (34873, 60, 26033). 2 lights, 2 glows, 4 parts. Folder `Landmarks.FirstGoal`.
2. **Van with its lights on** just past the drop, off the road: (34840, 49, 25966), nose to the road. An existing traffic van, unchanged. One model, no script.
3. **Close the lamp gap.** One white kit lamp in the middle of the 226 studs, `Config.NightLamps` values. 1 light, 1 glow, 1 post. Street kit data P1.
4. **Calmer Sedona wall.** It is nearly burnt out and pulls right. Night colour x 0.8. No cost. `Landmarks.Sedona`.
5. **Kerb that ends at the goal.** Paint on the right kerb up to (34825, 49.5, 25989), then a lowered entrance. 2 to 4 parts.
6. **String of bulbs** at the yellow house's shops, (34852, 60, 25936) to (34854, 60, 25911). 1 mesh, no lights. Needs a real photo first.

Side streets are already dim (0.4): leave them.

## Not checked
Nothing has run in Studio. Both tools compile and pass 15 checks in a mock. Heights, free ground and draw calls of the six ideas are unmeasured.

## Result, 27 Dec: the prison hall
Three judges, all hints taken away, "where would you go?". Round 1: all said left, but only 40, 35 and 40% sure. A green exit lamp over the stairs was added (`ExitSign1`). Round 2: all left, 75, 85 and 85% sure. **PASS.** Still pulling the other way: the lit doorway left of the stairs, the notice board and the pots on the right; in the first picture nothing tells the direction yet.
