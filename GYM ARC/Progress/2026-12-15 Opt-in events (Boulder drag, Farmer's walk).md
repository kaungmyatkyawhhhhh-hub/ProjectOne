# Opt-in events: Boulder drag + Farmer's walk (15 Dec 2026, v4090)
Owner: "do the silver's gym changes in our game". This is item 6 of [[Research/2026-12-15 Silver's Gym full study (1 hour)]] (section 9). Saved v4090. Checked in Edit only: it compiles, the LOADLINE parts build and the pay maths works. **Not play-tested. Not published.**

## How it works
- **Invite card.** Every 15-20 minutes (the first one comes 4-6 minutes after a server starts) a LOADLINE card pops up at the bottom centre for everyone. It shows the event name, one line, "Up to 35K coins + muscle on every muscle", "Sign-up closes in 0:30 · n joined" and JOIN. After joining it says "You're in! (tap to back out)".
- **Opt-in is remembered.** JOIN is saved in `data.stats.eventOptIn`, so the next invite already counts you. Backing out clears it.
- **Solo runs too.** Any number of joiners starts the event. Silver's cancels with 1 player.
- **Two events take turns:**
  - **Boulder drag:** a stone on a rope behind you. You can drag your deadlift max x1.8. A heavier pick means a bigger stone.
  - **Farmer's walk:** two of the gym's hex dumbbells, scaled up, in your hands. You can carry your deadlift max x0.9.
- **No teleport to another place.** The lanes are in the starter gym's Yard, behind the gym: 4 lanes running along X from x=4 to 68, at z -181 / -177.5 / -174 / -168. Chalk start and finish lines appear only while an event runs. Afterwards everyone goes back to where they were.
- **Pick your weight (12 s).**
  - A slider plus presets: 30% / 50% / 70% / 85% / MAX of your max, shown in lb.
  - The line under it reads "x% of your max · green zone y% of the bar · muscle xN".
  - "Heavier = a smaller green zone and a faster line, but more muscle."
  - The zone shrinks from 32% to 10% of the bar and the line speeds up from 1.5 s to 0.9 s per sweep. The muscle multiplier goes from x1.0 to x2.5.
- **The run.**
  - 3-2-1, then PULL! or WALK!, then a 2:00 timer and a distance bar ("n / 64 studs").
  - The timing bar has a sweeping line, a green zone and a bright centre (perfect). Step with SPACE, W or gamepad A; phones get a big STEP button.
  - A good step moves 1.6 studs and a perfect one 2.4. The zone jumps after each step.
  - A side camera follows you.
  - The server moves you with `Humanoid:MoveTo` and takes at most one step every 0.22 s.
- **Result card.**
  - Title: OVER THE LINE! or TIME UP.
  - "% of the way · steps, perfect, missed".
  - Big "+X muscle (full body)" and "+coins" lines that count up, a per-muscle list, then NICE.
- **Pay** (`Config.Events.Reward`, coins x your coin boost). Lifting pays about 370 coins a minute.

  | Run | Coins | Muscle |
  |---|---|---|
  | Light pick, 20% of the way | 4.7K | +0.26 levels on every muscle |
  | Half weight, 60% of the way | 11.9K | +0.63 levels each |
  | MAX, finished | 35.9K | +1.5 levels each |

  Someone who joins but never steps gets 25% of the coins and no muscle. `stats.eventsDone` and `stats.eventWins` are counted for a future Profile "Event wins".
- **VFX and SFX, kept calm** (the North Star note):
  - Each step: one dust puff at the stone or dumbbells, plus a StoneThud (boulder) or ChainRattle (pair).
  - A perfect step: a soft flash on the bar and one tick.
  - A miss: a small shake of the bar and the Denied sound.
  - Countdown and start: ArmCountdown, then ArmGo.
  - The crowd (CrowdOoh) is heard only at the finish line. The result card plays RecordCheer or SetComplete, plus LevelUp.

## Files (Studio)
- `ReplicatedStorage.Shared.Config.Events`: every number.
- `ServerScriptService.Server.EventService`: listed in Main's optional services. It creates `Remotes.OptEvent` and `Workspace.EventProps`.
- `StarterPlayerScripts.EventClient`: the screens, the minigame and the camera.
- To test in Studio: set the Workspace attribute `TestEventIn` = seconds to start the next invite that soon.

## Not done / risks
- **Never played.**
  - The farmer's dumbbell grip angle and the boulder size are guesses.
  - The server's `MoveTo` on player characters still needs checking in Play.
- **No NPC crowd in stands.** The Yard is fenced, but nobody is watching yet. A real crowd would need NPC regulars placed along the fence.
- Players still in the tutorial also see the invite.
- Timing is graded on the client, like MAX OUT. A cheater can only get the best grade, never faster steps than 1 per 0.22 s.
