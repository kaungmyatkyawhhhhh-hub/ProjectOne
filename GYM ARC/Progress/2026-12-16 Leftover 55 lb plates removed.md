# Leftover 55 lb plates removed (16 Dec 2026), v4141 (saved, not published)

The owner saw a red "GYM-ARC 55 LB" plate on a squat rack's storage peg. 55 lb plates were dropped from the plate set on 15 Dec, but the rack decor plates (`Plate55` models with `Peg` / `Weight=55` attributes) were left behind.

- **Found: 19.**
  - 7 live: Gym SquatRack 2, ProGym ProSquatRack 2, Members SquatRack 1, VIP SquatRack 1, VIP SquatRack2 1.
  - 12 in stored worlds (`ServerStorage.FutureWorlds`): Beach 2, Gem Mine 3, Golden Era 3, Powerlifting 4.
  - The new pit racks (v4109) had none.
- **Fixed:** each was swapped for a clone of the same rack's own Plate45 (satin dark-grey #2B2E35), at the same peg position with `Weight=45`.
- **Source:** both `Plate55` templates (`ServerStorage.PlateTemplates`, `ReplicatedStorage.GymAssets.Plates`) were moved out. No script names Plate55 (script_grep), so nothing can rebuild it.
- **Backup:** the old plates and templates are in `ServerStorage.Plate55Sweep_Before16Dec`.
- **Left alone:**
  - the 55 lb hex dumbbells (a real dumbbell weight);
  - `GymAssets.PlateLooks.std_55`, a look PlateLook may still read for old loadouts; it is not a rack plate.
- **Check:** a re-scan finds 0 pegged 55s. Checked in Edit only.
