---
tags: [gymarc, lifting, progress]
---
# Lifting audit items (16 Dec 2026), saved v4223, not published

From `2026-12-16 Full detail audit.md` (lifting items).

1. **Run Cards out of the rep loop.** MachineClient no longer requires `Shared.TalentInput` on each rep / tap / heartbeat, and the Unbreakable talent check in canAffordRep is gone.
2. **Muscle of the Day live.** It already gave 2x (Config.MuscleOfTheDay, Gains) and MuscleOfTheDayService writes the board at runtime and at the UTC reset. Added:
   - the HUD line in ActiveBoostsClient ("2x legs today (5h)");
   - the board's Edit text is today's group, not "coming soon".
3. **Golden plate drop.**
   - New `Server.GoldenPlateService` (in Main's OPTIONAL_SERVICES) and `StarterPlayerScripts.GoldenPlateClient`, plus `Remotes.GoldenPlate`.
   - Every 10 min (+-90 s; the first one 4 min after the server starts), one brass Plate45 drops on a random main-floor machine. It picks a machine kind first, then a spot, and never cardio.
   - Unclaimed, it leaves after 4 min.
   - The first finished set there (SetPay hook in MachineService) takes it: +150 cash and 1.5x strength + cash for 90 s (BoostService source "GoldenPlate").
   - Client: a slow turn + bob, a carbon/brass marker with a countdown, a 5 s top chip through UIBus.TopClaim (Notify toasts are muted game-wide), hidden in the tutorial.
- Edit check: all changed scripts compile; a test drop landed on OverheadPress, a set on another machine was ignored, and the claim cleared it.
- Not play-tested with real players.
- Backup: ServerStorage.LiftAudit_Before16Dec.
