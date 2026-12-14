# 14 Dec 2026: one machine design, the wall hole, the exterior

Owner asked for three things:
- "make all machines have same machine designs cuz rn some are starter gym deisgn, some are pro gym design ... keep one design only"
- "there is a hole in one of the walls"
- "try to make the exterior look good too"

**Saved v3837-v3839. Not published, not Play-tested.**

## Machines: one design
- **Design used:** every machine is now the Pro design, as 100 tagged stations across the hall, Members and VIP. That's a matte black frame (1E1E22), chrome bars, black rubber and leather, and ONE brass accent (B08D57).
- **Why it was easy:** starter, Pro and club machines had the same parts. Only the colours differed (starter grey 242429, VIP red 8A0F1C, Members white E6E8EB). The Pro versions also had a "PRO" badge and a glow strip.
- **How:** each part copied the colour and material of the same part on the Pro version, matched by name and position. Prompts, attributes, rails and stats were not touched.
- **Squat racks:** the old white outline mats and wood platform meshes were swapped for the Pro frame and rubber platform meshes.
- **Removed:**
  - the PRO badges and glow strips (62);
  - the red "PRO" wall sign in the hall.
- **Recoloured:** the bright gold (E2B23E) and the red dumbbell edges are now brass (756 parts).
- **Backup:** ServerStorage.MachineDesign_Before14Dec holds a copy of all 100 machines.

## The wall hole
- **Where:** the Pro section's back wall stopped at y 18 while its ceiling is at 28.5. That left a 69 x 10 stud strip open to the Winter Yard, x 44..113, z -89.5.
- **Fix:** closed with `ProGym.Shell.BackWallUpper` (same concrete).
- **Checked:** ray-scanned every hall, back-hall and club wall; nothing else is open.

## Exterior (the gym building only)
- **Starter front:** now has the same storefront as the Pro side, in `Workspace.Gym.Exterior14`:
  - tinted glass (the interior is unchanged; the old windows show through);
  - mullions every ~4.2 studs, rails, and a dark spandrel band.
- **One brass line** runs along the whole frontage at y 18. The yellow/amber neon lines (Pro OutsideLed / LedStrip) are stored or turned brass.
- **Warm uplights** wash the facade: 20 on the front, 9 on the club.
- **Stored:** the 4 ceiling light panels that poked through the front wall (the bare white tubes outside), the old small window trims, and the facade wall lights and drainpipes. All are in ServerStorage.Exterior14Dec_Stored, with StoredFrom set.
- **Signs:**
  - "PRO GYM" now reads "OPEN 24/7";
  - the yellow facade lettering is now brass (D9B57A).
- **Club wing (VIP street face):** same storefront, brass line, uplights and a "THE CLUB · MEMBERS · VIP" brass sign.

## Checked
- MapAudit: same results as before. The dumbbell rows are flagged crowded, which is intended. The club rooms show UNREACHABLE only because their doors are closed during the test.
- Screenshots from the street: the front reads as one building.

## Sent to the build session (it holds the town lock)
These owner requests went to the build session because they're in the town:
- join the two beach skateparks into one and move the wooden hut;
- move the GYM ARC runway closer to the skatepark;
- reopen the road by the posing show that sand blocks;
- move the cars off the pavements.
