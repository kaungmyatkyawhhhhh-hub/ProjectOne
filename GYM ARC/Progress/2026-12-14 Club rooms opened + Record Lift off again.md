# 14 Dec 2026: club rooms opened up, Record Lift off again (v3852)

Owner: "the club rooms are still dark too and also make it so that it dont feel like a prison where u cant see the normal gym and also i dont think people would know that those gyms exist" + "why is record lift back? its suppose to be permenantly removed comepletely".

## Record Lift
- `StarterPlayerScripts.MaxOutClient` was **Enabled** again, so the RECORD LIFT button showed up. MaxOutService still doesn't start, so the button was dead. Who re-enabled it is unknown; the lift-visuals session was asked.
- Disabled MaxOutClient + MaxOutWorldClient again, with a `RemovedWhy` attribute. The 10 Dec decision stands: **Record Lift is permanently removed**.

## Club rooms
- **Window band, Members ↔ main gym back hall:** cut through Members `EastWall` (x -47.5) and Starter `WestWall` (x -44.5) at z -84..-58, y 2..14.
  - New: glass (clear, tr 0.78), black sill and reveals, brass head and mullions (`Town.MembersGym.Shell.ClubWindow14Dec`).
  - A mirror on that wall was stored.
  - Each gym now sees the other, and players in the main gym can see the club.
- **VIP street window:** VIP `SouthWall` cut at x -146..-71, y 2..14, glass + brass (`VipWindow14Dec`). It lines up with the outside club glass front (Exterior14), so passers-by see in.
- **Lighter surfaces** (old colour in `Was14DecColor`):
  - club walls 3a3c40 → 6b6a67, ceilings → 34363a;
  - Members floor rubber → 8f8b84;
  - VIP floor black marble → light warm marble cbc4b8 (dark wainscot kept);
  - club glass and doors clearer (old value in `Was14DecTr`).
- **GymMoodClient:** the old Powerlifting box (exposure 0.1 only) became the club wing box with the main hall values (exposure 0.37, warm fill, thin haze, low-end phone values). A new box covers the Members east end, which had none.
- **Sign:** "THE CLUB" hanging sign (clone of the ARENA zone sign, x1.7) over the hall aisle next to the PR Bell doorway (`Gym.ClubWaySign`).
- **Backups:** ServerStorage `ClubOpen14Dec_Before` (original walls, the mirror). New parts have the `ClubOpen14Dec` attribute.
- **Checked:** Edit screenshots at Studio graphics 1 with the runtime hall values, from the hall, inside Members and inside VIP. Not Play-tested.
