# First minute: the tutorial is now a drive (25-26 Dec 2026)

Owner, 25 Dec: "Redesign the tutorial to be interactive and fun instead of relying on boring instructions. Teach players through actual gameplay. Analyze the beginner experience and remove anything confusing, overwhelming or unnecessarily complicated for new players. Make the player's first interaction with the main gameplay mechanic incredibly satisfying, responsive and memorable."
Owner, same evening: "when they first join game, i think there should be option for like language, Myanmar or English. and it should be right after the loading screen and it has to be on the priority. and u should also tell them that they can change language back in the settings later"

![[2026-12-25 First minute - the eight steps (Play, phone).jpg]]

## What was wrong (watched as a brand new player)
- About 30 words and numbers on the car page, and two presses to get a car.
- X on that page dropped a new player into the full menu.
- About 25 things on the screen at once while driving.
- The arrow pointed BACKWARDS, to a job point behind the car. A gift message lay over the road at 20 s.
- Nothing showed where GAS or steering is. The main thing of the game, passing close between cars, was never taught.
- No big moment. 45 mph only after 5 s, then the car drove into something.

## What a new player gets now
1. **Language** page, straight after loading: မြန်မာ or English, one tap. Under each: you can change it later in Settings. Shown once. Players with an old save who never chose see it once too.
2. **First car:** three cars, one tap on DRIVE.
3. **HOLD GAS** lights up, nothing else on the screen. The first parcel is already in the car.
4. After 3 s the first close pass, after 7 s **two cars side by side with a gap in the middle: THREAD THE NEEDLE**, in slow motion, with the biggest pay so far. Traffic is staged so that the pass always works, also with hands off the steering.
5. **STEER** lights up, then one more pass, then **BRAKE** at the drop. The car stops by itself if nobody brakes.
6. **DELIVERED**, 16 s after GAS. Then the full driving screen.
7. **The next parcel starts by itself** about 7 s later, 1,400 studs straight on down the same road, with the normal arrow and clock. (Not under an open menu, and not when another job was picked: then one line shows the next goal.) After it the Delivery job stays on and its next pickup point also lies straight ahead.

SKIP is always there (B on a controller). It takes the parcel back and gives the normal game.

## Measured in Studio Play
| | |
|---|---|
| Car | Z33 and AE86, phone layout, English and Burmese, about 60 and about 12 frames a second |
| Passes | 5, each paid once ($60, 78, 99, THREAD 287, 120) |
| BRAKE | lights once, 4.6 s to a stop, within 10 studs of the drop |
| Delivered to next parcel | 7 s, also when the player floors it at once (1,184 studs still to go) |
| Errors | 0 |

**Not tested:** a real phone, two real players starting at the same second, Reduced Motion (only read in the code).

## Kid sim (`tools/kidsim_first5.py`): the step that was missing
Share of kids (patience 11 s) still there after 5 minutes. A model, not real players: the real check is the onboarding funnel.

| version | 60 s | 120 s | 5 min |
|---|---|---|---|
| no guide at all (A) | 41% | 7% | 4% |
| old guide, live until v2808 (G) | 93% | 91% | 69% |
| new drive, then nothing on (H) | 90% | 40% | 20% |
| new drive + Delivery job, pickup 1.1 km ahead (I) | 90% | 65% | 55% |
| new drive + next parcel straight ahead, job stays on (K, built) | 90% | 81% | 68% |

The first build ended in free driving, and the sim showed kids leaving in the second minute. The sim does not count that the drive is more fun than the old hints, and the language page costs 2 to 3% in it.

## Faults found on the way (all fixed)
- Braking flipped between BRAKE and HOLD GAS for 16 s when a player obeyed at once: one even braking curve now.
- THREAD paid three times for one pair of cars. The same could happen in normal driving: a passed car now counts once until it is ahead again.
- An independent reviewer read the code and found eight more: locked car after overshooting the drop, SKIP leaving an unseen delivery running, two new players spawning inside each other, a failed delivery call never asked again, duels breaking into the first drive, a lost answer trapping the player on the car page, the low-end mode deleting the staged cars, no controller button for SKIP.
- A second review of the follow-up parcel found four: it came too late for a player who drove on, it could start under an open menu, it could replace a job just picked, and a duel accepted in the same moment lost its state.

## Where it lives
`client/Guide.lua` (the drive), `shared/FirstDrive.lua` (road points, drops, numbers), `server/Guide.lua` (step, saved), `server/Activities.lua` (`firstJob`, `nextJob`), `client/MenuPages.lua` + `MainMenu.lua` (language, car). Test: `tools/first_drive_test.luau`.
Studied for it: [Forza Horizon's opening](https://www.thatgamesux.com/forza-horizon-one-amazing-tutorial), Roblox's own pages on [onboarding](https://create.roblox.com/docs/production/game-design/onboarding) and [its techniques](https://create.roblox.com/docs/production/game-design/onboarding-techniques).
Older version: [[2026-11-24 First 5 minutes for new players]].
