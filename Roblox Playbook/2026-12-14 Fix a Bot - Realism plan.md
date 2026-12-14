# Fix a Bot - Realism plan (14 Dec)

Owner: "make our game has the highest realism ... realistic processes like irl mechanics since they are easy to understand and ... we can learn". The model is the realism sims that are popular now: Build a REAL House (19M visits since 21 Oct), Ground UP! (formwork, rebar, pour, vibrate), Concrete Simulator, Fix It Up! (154M: strip the engine, repair, wash, refit, sell).

## What makes those games work
1. **Every job is the real procedure, in the real order.** Each step is one easy action, so it's simple, and you learn the real thing.
2. **Order has a reason, and the game shows it.** A wrong order goes wrong where you can see it (sparks, a crooked wheel). It never shows a text box.
3. **Machines remove steps.** You buy a machine and a chore disappears (a mixer, a lift, an impact gun). That is the money loop: work, buy a machine, do harder jobs faster.
4. **Workers do jobs while you work on others.** Hiring is the second money sink.
5. **Harder jobs pay more** because they have more steps.

## Done (v113)
- **Wheel change, real procedure:**
  1. Loosen the lug nuts while the wheel is on the ground (lifted, it would just spin).
  2. Pump the floor jack.
  3. Unscrew the nuts into the magnetic tray.
  4. Pull the old wheel off.
  5. Fit the new wheel; the nuts go back on finger-tight.
  6. Lower the jack.
  7. Tighten in a **star pattern** (opposite nuts). Out of order: sparks and a wobble, and it counts as a mistake.
  - Pays 1.6x; FAST under 45 s.
  - With the **Fast lift** upgrade the jack disappears: lift up, nuts off, ..., lift down. That's 12 clicks instead of 16, so the machine you bought really saves work.
- **Battery swap, real procedure:**
  1. Black (−) clamp off **first** (a wrench touching + and the frame would spark).
  2. Red clamp off.
  3. Unstrap the hold-down.
  4. Pull the old battery out.
  5. Put the new one in.
  6. Strap it down.
  7. Red on **first**, black on **last**. Red first when taking off: sparks, and it counts as a mistake.
  - Clamps hang on real rope cables. Pays 1.3x; FAST under 30 s.
- Helper drones still finish a half-done job: the bot is put back whole.
- Code: `ServerScriptService.RepairRigs` (Wheel, Battery), `RepairQueue` (tools, pay and par per job), AimInteraction (actions).

## Next, in order
1. **Art through the sheet skill:** the floor jack, lug nuts, battery strap and terminal posts are placeholder blocks or reused wire-kit parts (same backlog as bolts and the Tester clamps).
2. **Machines that remove steps:**
   - ~~Impact wrench~~ DONE v115 ($600 on BotMart, open in the small shop): each nut stage and the bolts job take one click for all nuts, star order done by the gun.
   - Battery tester: shows the old battery as dead (needle in the red) before the job.
   - Tire machine: the old tire comes off the rim (a new job stage).
3. **Workers:** ~~helpers do the real steps~~ DONE v115 (the drone flies to each next part and does the same procedure, picking up where you left off). Still to do: turn the helper drones into hired mechanics. Each one takes a bay and does a whole procedure, step by step and visibly, at its own speed, and gets paid per job. Hire more, faster, better.
4. **Harder bots, more steps:** motor rebuild and brakes DONE v118 (see the handoff). Still to do: tire machine, paint prep.
   - Motor rebuild: drain the oil, unbolt the cover, swap the bearing, new gasket, bolts in a star pattern.
   - Brake pads: caliper off, pads out, push the piston back, new pads, caliper on, pump the pedal.
   - Paint: sand, primer, paint coats, clear coat (the paint booth already exists).
5. **Learning payoff:** after each new procedure, a one-time picture card ("Real mechanics do it this way") with the reason drawn, not written.
