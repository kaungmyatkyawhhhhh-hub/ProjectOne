# 14 Dec 2026: front corner hole + the graphics 1 look

**Saved v3840 (hole) and v3841 (graphics). Not published, not Play-tested.**

## "there is hole" (owner screenshot)
- **Where:** the front corner where the Starter and Pro fronts meet, x 43.5..46.2, z -3.5. The Starter wall there stops at y16, and the Pro front header only starts at x 46.2. That left a ~2.7 x 12 stud open column from y16 to the roof, with the street visible through it.
- **Fix:**
  - `ProGym.Shell.CornerFill` (concrete, y 16..28.5);
  - `Gym.Exterior14.CornerCover` (dark metal outside).
- **How it was found:** every visible gym part was made hit-testable for one sweep (restored afterwards), then rays were fired from inside every room. The other leaks were the Winter Yard doorway, which is meant to be open.

## Graphics 1 looks bad (owner: "almost every player ... uses graphics 1")
- **Cause:**
  - At graphics 1-3 Roblox draws almost none of the ~518 lamps, which make the late-night look.
  - Our low-end mode (LowEnd: phones, graphics 1-3, slow FPS) also *darkened* the gym: fill x0.9, exposure -0.28, a grey phone grade (saturation -0.08).
  - The hall is also forced to night (DayNightClient HALL_CLOCK 21.5).
  - Result: a murky navy room.
- **Fix (low-end devices only):**
  - **GymMoodClient:** inside the hall, Pro, lobby link and Starter/back hall, low end gets `phoneAmbient` (235,214,188), a warm bright fill standing in for the lamps, and `phoneExposure` +0.33 (was -0.28).
  - **MobilePerfClient PhoneGrade:** contrast 0.1, saturation +0.08, brightness 0.02, tint 255,247,236 (was 0.05 / -0.08 / 255,254,252).
  - **DayNightClient:** on PhoneGrade, the hall's night outdoor fill eases to warm (120,112,104) instead of navy.
- **Checked:** in Edit with every light switched off (the worst case for graphics 1) at the hall's night values, before vs after from the same camera. Before was murky navy; after, the walls, floor tiles and characters read and the look stays warm and late-night. The Edit lighting was restored exactly afterwards.
- **Backups:** ServerStorage.LowGfx_Before14Dec (the 3 scripts).
- **Risk:** phones that run a higher graphics level also count as low end. They still draw nearby lamps, so they may look a bit brighter than PC.
- **Owner to check:** Play at graphics 1 in the hall and in the club rooms. The club rooms (Members/VIP) have no mood box yet, so they keep the base fill.

## Retuned at real Studio graphics 1 (owner set Studio to graphics 1)
The first fill (warm 235,214,188) read brighter but turned the black machines muddy brown. Final values, chosen by comparing the same two views (hall + Pro machines):
- `phoneAmbient` 218,214,210 (near-neutral), `phoneExposure` +0.48.
- PhoneGrade: contrast 0.14, saturation 0.14, brightness 0.02, tint 255,250,244.
- Hall night outdoor fill on low end: 110,110,116.
- **New: on low end only, the gym floors get a step lighter.** That's parts with MaterialVariant GA_GymFloorTile plus the ZoneMats, ×1.3 +0.03, with the original kept in the `MobileFloor` attribute. With no lamp pools, the near-black floor and the black machines merged; this made the biggest difference. PC keeps the matte black floor.
- Scripts run only in Play, so these were tested by applying the same values in Edit at graphics 1. Edit lighting and floor colours were restored after.

## PR Bell doorway unblocked (owner: "this thing is blocking the pathways")
- Two mirror panels and a poster from the old Starter west wall (x -43.9, `StarterGym.WallDecor`) were still standing in the hall-link opening (z -53..-27) under the PR Bell, after that wall was opened.
- Moved to `ServerStorage.HallLinkDecor14Dec_Stored`, each with StoredFrom/StoredWhy attributes. The mirror and poster still on solid wall (z -23.6 / -20) stay.
