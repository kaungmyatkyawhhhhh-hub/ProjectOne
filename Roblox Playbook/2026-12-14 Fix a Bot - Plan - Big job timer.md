# Fix a Bot - Plan: the Big job (a timer worth coming back for)

14 Dec 2026. Why: Build an AI averages 90-minute sessions because its training keeps running while you're away, and every run ends in a test, a grade and a payout. Fix a Bot has no timer like that: once kids get bored of fixing, they leave. Reference: [[Research notes/Build an AI - Full study (Claude)]].

## What the kid sees
1. **When the shop opens** (about 2 min in), a giant broken bot rolls onto a big lift in the shop. Goal: "Start the big job!"
2. **One click starts it.** Robot arms and sparks work on the bot. A big wall screen shows "BIG JOB · DONE IN 1:58", readable from anywhere in the room. The HUD pill shows a small timer under the goal.
3. **It keeps going while you're away**, inside the game or after leaving. A one-time orange callout says so, like Build an AI's "Your model is training. It keeps going while you are away".
4. **One hiccup per job:** "A hose popped off!" The big bot smokes and the timer stops until you click it. That's a small reason to check in.
5. **Done:** a ding and the phone buzzes: "Big job done!" The big bot drives off the lift, the 3-tick test card shows, then stars and a big payout. Then the next giant bot rolls in, **a new kind each time** (Crane bot, Fire truck bot, Rocket bot...), and it's longer and pays more.
6. **Lengths:** 2, 4, 6, 10, 15 min, then 15 min jobs with bigger pay. Roblox kicks players after 20 min idle, so no job is longer than that while playing. Long jobs finish offline too: pay is waiting on return, through the existing offline claim.

## What the model says
Model: `Fix a Bot - Calc/bigjobsim.py`. It uses kidsim v59 numbers: 35% of kids (patience 11 s) reach the repair line at about 2 min, then keep fixing for a median 4.3 min. How often kids leave the game open and come back is a guess, so it's swept.

| Kids who reach the repair line | Average session |
|---|---|
| Now (no timer) | about 6 min |
| Big job; half leave it open, 70% of those come back | 17 min |
| Big job; 70% leave it open, 90% come back | 26 min (15% still in at 60 min) |
| Big job; 80% leave it open, 95% come back | 36 min (33% at 60 min) |

- A new giant bot each time matters a little (+1 to 3 min). A return that is always the same fades.
- Short jobs (1-5 min) and long ones (10-30 min) both do worse than a mixed 2 → 15 min ladder.
- The average over **all** kids stays low (6 → 13 min), because 65% quit before the repair line. The first 2 minutes still decide most of it.

## Build (Studio)
1. `ServerScriptService.BigJob` module, started from the controller when the shop opens.
   - Save: `data.bigJob = {n, endsAt, paused, hiccupAt}`.
   - Server time drives everything, so offline finishes are exact.
   - Workshop attributes for the client: `BigJobEndsAt`, `BigJobState` (Ready / Running / Hiccup / Done), `BigJobName`.
2. The lift and the big bot go in the shop annex, using a 2.5x `BotA` clone with a kind prop on the roof (same `KINDS` style as the customers). Placeholder until the art pass.
3. Wall screen: a SurfaceGui countdown, big text.
4. Goal line: "Start the big job!" when Ready; "A hose popped off!" when Hiccup; "Big job done!" when Done.
5. While Running, the normal goals continue. A small "Big job 1:58" line sits under the goal pill.
6. AimInteraction actions:
   - `bigjob_start`: "Start", on the big bot.
   - `bigjob_fix`: "Fix", on the hose.
   - `bigjob_collect`: "Check", on the big bot.
7. Phone: when the job is done, a "Big job done!" message plus the ding (reuses the phone's message screen).
8. Pay ladder: job n pays about 3x what the repair line earns in the same time (for 2 min that's about 3 x $280).
9. Offline: `WorkshopProgress` finishes `endsAt` and adds the pay to the offline claim.

## Not in this plan
Speed-ups (a faster lift on BotMart) and Robux "finish now". Decide later, with the Catalogue fix method.

## Check before calling it done
- Play test: start → leave 2 min → done ding → collect; the hiccup; rejoin mid-job (the time is right); offline finish.
- Overstimulated-kid check: the done ding must not land on top of the storm call or a new-customer pop.
