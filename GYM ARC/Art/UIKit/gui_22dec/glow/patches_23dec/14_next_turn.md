# Menus' 10 minutes after vfx-lead (patch 14)
Lock first (WORKING + heartbeat). v4799 or later.
1. Edit: run `14_reps_gap_and_home_on_phone.luau` with DRY = true, then for real: "5 scripts".
2. Edit attributes for the Play: TestLift, TestExisting = true, TestSpurts = 8, TestMuscleShare = 0.5, TestDataVersion = 0, TestActiveReps = true, plus the dark outfit switch DarkOutfit. HeavyLift, ColourPlates, NorthStarXmas are on in the place already.
3. Phone 844x390, deadlift picker: head and chest above the shelf? LIFT!: the view eases back. Stop while picking: tilt after = before. Turn the camera while picking: it follows, no jump. Then bench and squat rack picker (the view must stay put or move little).
   Lifting's case: walk up to the squat rack from behind, picker opens by itself: the camera ends about 25 degrees off the lifter's front (needs lifting's squat_view_patch in; without it, 100 degrees from behind). Get off with Space and by Stop: tilt as before.
   Notch phone (onboarding, what keeps the screen off): stop Play, in Edit `game:GetService("StudioDeviceSimulatorService"):SetDeviceAsync("samsung_galaxy_a06")`, no TestPhoneSize, TestLift, Play, bench: plate names, stamina number, timing bar, Change, the shout all complete and off the notch; cable machine: + clear of LIFT!, weight shows under the record banner. Then SetDeviceAsync("default").
   Cable machine (onboarding): one rep, wait until the record banner is gone: the weight is there. Also while the banner is up.
   After the save: message onboarding, they recheck on the Galaxy A06.
   Gym Buddy card and the orange "you can afford" bar at once on a phone: the bar steps aside.
4. All together on that phone: dark outfit + North Star + New best with the heavy lift words. Words, rep number, North Star and banner apart; lifter in view.
5. BLIZZARD chip while lifting: air under the weight, clear of the lifter's head and the words. Folded chip too. Off the lift: old place.
6. TestLift off: reps and weight apart in a record; HOME on phone and PC.
7. Clear Test* and DarkOutfit (back to what it was), save, version up, lock DONE, pictures to the coordinator, message the next in the lock.
Undo: LiftSoul's parts only run with Switch.Lift; the rest: the script's older version.
