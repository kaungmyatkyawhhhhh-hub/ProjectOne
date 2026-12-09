# Station markers: floor outline + diamond (10 Dec 2026, worker lift-fx)

Owner (Incline Bench screenshots): "on some machines or exercises, it doesnt show up. and also there should be double white outline, the inner outline must be less transparent and the outer outline must be more transparent. and they have to glow too."

**Script:** `StarterPlayer.StarterPlayerScripts.MachineSignsClient` builds both: one set of sign parts moved to the nearest station (≤15 studs).
- the floor outline: 4 Neon strips;
- the diamond: dark glass + 4 Neon edges + a SurfaceGui with the muscle card;
- the name and the E TRAIN prompt: BillboardGuis.

**Patch:** `patch_markers.luau` (run in Edit; plain find/replace, idempotent, compile-checks before writing).

## Station inventory (214 tagged `Machine`, all with a valid Config.Machines id)
| Gym | Stations |
|---|---|
| Starter (Gym.Machines + Props.Cardio) | 21 machines (2-3 of each: BarbellRow, CrunchBench, Deadlift, FlatBench, HackSquat, InclineBench, LegPress, OverheadPress, PullUpBar, SquatRack ×3), 6 DumbbellSpots, 3 Treadmills |
| Powerlifting | 20 PL machines, 4 HeavyDumbbellSpots |
| Strongman Yard | 21 stations (Atlas ×3, Farmers, Keg ×2, Log Bench ×2, Log Press ×2, Sandbag ×2, Calf ×2, Rear Fly ×2, Stone Row ×2, Tire, Truck ×2, Yoke) |
| Pro Gym | 11 Machines + 18 ProMachines, 8 ProDumbbellSpots, 4 ProTreadmills |
| Beach Gym (+ North Deck) | 27 stations incl. 6 DumbbellSpots, bodyweight spots (PushUps, Planche, Muscle-Up, Wall/Hanging Leg Raise, Dips) |
| Gem Mine | 25 machines, 4 DumbbellSpots |
| Golden Era | 12 machines, 4 DumbbellSpots |
| Members | 6 machines, 2 DumbbellSpots |
| VIP | 13 machines, 4 DumbbellSpots |
| Arm wrestling tables | 2 (tag ArmWrestleTable) |

No station was missing a tag or config. The gaps came from three rules in the script.

## Why markers were missing, and the fix
1. **All 36 dumbbell spots: no diamond, by design** (the simple "DUMBBELLS" label only).
   - Where: Starter 6, Pro 8, Beach 6, Gem 4, Golden Era 4, Powerlifting 4, Members 2, VIP 4.
   - Fix: they get the full diamond (their config's main muscle), still named DUMBBELLS, TRAIN, no "!".
2. **Any machine, often tall ones (incline bench, racks, pull-up bars): the whole sign hid** when the machine NAME projected into the top 16% of the screen or the outer 20% columns (6 Dec HUD rule).
   - Fix: only the name steps aside; the diamond hides only when its own centre is in that band.
3. **Floor outline buried under non-collidable mats.** It was laid on the collidable floor only. Seen at the starter DumbbellSpot1/2 under `RackMatTrim` (+0.35).
   - Fix: it now lies on the top visible surface (not see-through, ≤0.6 above the machine's bottom), measured at the centre and the 4 outline corners.
4. Also fixed: the corner pieces of the inner lines (diamond and floor) overlapped in one plane, which flickers. The side pieces are now shortened.

Still by design:
- Arm wrestling tables keep the simple label (owner 14 Oct: not lifting machines).
- The diamond hides while you're on a machine, during cutscenes/moments, or with the camera within 4 studs.
- The strongman lanes (Truck ×2, Tire, Farmers, Yoke) have their pivot 10-18 studs from the box centre: the outline covers the whole lane and the diamond floats over the lane's middle.

## Restyle
- **Diamond:**
  - inner Neon edge at transparency 0.15;
  - outer Neon square 0.16 studs outside it, 0.045 wide, transparency 0.6;
  - soft white glow = the kit's ReadyGlow 9-slice (Config/UI.ReadyGlow) on a plate just behind the glass, 0.5 studs past the edge, image transparency 0.55.
- **Floor:**
  - inner Neon line at 0.15;
  - outer line 0.24 studs outside it, 0.06 wide, at 0.6;
  - a 0.8-stud soft white glow band (white fading to both sides) between the lines, on a plate 0.02-0.04 above the floor, below the lines (nothing coplanar);
  - a bit dimmer (×0.85) while you stand outside it.
- Unchanged: sizes, the card content and colours, the E TRAIN prompt.
