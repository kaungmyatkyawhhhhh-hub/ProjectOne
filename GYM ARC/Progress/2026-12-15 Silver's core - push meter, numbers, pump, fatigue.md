# Silver's Gym core changes (15 Dec 2026), v4087 (saved, not published)

Source: `GYM ARC/Research/2026-12-15 Silver's Gym full study (1 hour).md`, items 1-4. Built on v4076. Checked in Edit only (all 9 scripts compile, Gains/Stamina require), no playtest. Backup: `ServerStorage.Silvers_Before15Dec`.

1. **PUSH meter** (new `Shared.UI.RepFeel`, hooked in MachineClient `registerTap` and `beginRep`).
   - Slim vertical meter right of the lifter: a tap adds 14%, it drains 55%/s once you stop. Brass in the top quarter, ember when it drains below 40%.
   - Word under it: READY > CLICK! > CLICK!! > NICE! (meter title PUSH, REP! at lockout). Top line "REP n · DON'T LET THE BAR DROP".
   - Shows only while you tap (2.5 s), never for AUTO reps or in the tutorial. Nothing fails.
   - Each lockout: a 0.24 s chalk fill + ember rim Highlight on the machine's muscle parts. Dumbbell moves: pale smear Trails on both hands (off with reduced motion).
2. **Numbers before the set** (`PlateRack.Numbers`, one line above the intensity tabs in IntensityClient):
   - "1RM n LB" (= Machines.OverTier, the TOO HEAVY line), "≈ N REPS" (stamina / the cost canAffordRep charges), green "RECOMMENDED ✓" at Working, else brass "RECOMMENDED n LB".
   - Over the 1RM: ember "TOO HEAVY · MAX n LB"; lifting it was already blocked (existing TOO HEAVY).
   - Silver's "8-12 reps" hint doesn't fit our stamina (~45-70 reps a tank), so the hint names the working weight instead.
   - Plates already update live on the bar.
3. **PUMP from reps** (Gains.Pump, MachineService `lift`/`tap`, MachineHud text):
   - Taps no longer fill PUMP. Each rep adds 8% x the intensity rate (Light 0.7, Working 1, Heavy 1.4, PR 1.8).
   - Full = "MAX PUMP! 1.5x GAINS" automatically (was a tap for PUMPED x2 for 8 s). Every rep while pumped restarts the 6 s hold; rest drains it (3 s delay, 4%/s). Pumped reps are no longer faster (Speed 1).
   - Tutorial keeps its old tap-to-pump flow.
   - **FATIGUE** (Gains.Fatigue): lifting past 8 min lowers gains up to -15% at 30 min; 5 min rest clears it. Not saved. Shown as "FATIGUE n%" on the numbers line from 2%.
   - **Stamina**: off the machine (Racked attribute, set in leave) stamina is full again in 3 s (Stamina.RackRefillSeconds).
4. **Coloured plate tiers**: already in (PlateTiers.List Bronze..Diamond colours, PlateLoad copies everyone's plates to every client). No change.

PR attempt with fanfare (v4076) is unchanged.

## Watch
- Pay a minute changes: PUMP x2 (8 s every ~16 taps) became x1.5 held through a long set, and fatigue cuts long sessions. Pacing should re-sim.
- The 3 s refill off the machine makes stamina refill products weaker (told the money session).
- The fatigue % on the numbers line refreshes on the next rep after a rest, not while sitting.
