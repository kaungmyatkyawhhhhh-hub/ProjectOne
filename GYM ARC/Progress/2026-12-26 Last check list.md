# Last check list, step 7 (onboarding)

Starts when bodies hands over. Order and rules: [[2026-12-25 Everything before the publish]]. The full check of v4931 to v4935 is the base: [[2026-12-25 Last check v4931]].
Every line gets PASS or FAIL and a zoomed picture. A FAIL goes to its session; if it can't be fixed in time, its switch goes off and is tested off.

## Before the first Play
- [ ] Every session wrote: version, off switch, what it did NOT test. No switch named = ask first.
- [ ] Workspace has FreshPlayer ON and nothing else of ours. Doctor `TestFlags`, `Run`.

## Play 1: new player, smallest phone
- [ ] Join, PLAY, first 3 reps, Growth Spurt 1. No quiet offer in the first 10 minutes.
- [ ] No stars, Star Track or Hall goal anywhere (before spurt 25). One road, readable.
- [ ] Shop: three pages open, scroll, close. Prices readable, nothing under 12 px, no card cut off.
- [ ] Aura packs say 12 / 40 / 175 rolls. The website text is the owner's step: check that it is on the sheet.
- [ ] Menu faults: Christmas Pass, boss card, Trainers, Your Road words; locked plate names; talking bubble and growth card; music menu; FLAT BENCH card; top tiles while a window is open; Frost Titan picture in the calendar; GYM MEAL and x1; Physique 50%; "You can afford"; WRESTLE; VIP gift message; calendar end 7 Jan.
- [ ] PR ATTEMPT is never lighter than Heavy. Stand boards steel and gold. No visitor between camera and lifter.

## Play 2: old save, phone, then PC
- [ ] `GYM ARC/Patches/2026-12-26 last check/old_save.server.luau`: 12 of 12 PASS after load.
- [ ] Stars, Star Track and road show for this player. Saved VIP gift shows as ready to send (not tapped).
- [ ] Skin worn, change to Frost Titan, **five respawns**: ice each time, dressed, no bare moment at 0.3 s and 2 s. Then the 12 checks again.
- [ ] Hall of Fame: statues in the dark outfit, close picture.
- [ ] North Star aura and gauntlets on.

## Play 3: PC
- [ ] Three shop pages, road, calendar, Crew by a real tap, North Star page. 15 auras. Visitors walk.
- [ ] Quiet offers: Record card and side card show once, X closes it for good; none after a failed lift.
- [ ] Paid-random off (TestPaidRandomRestricted) and TestPolicyFails: no roll for Robux offered.
- [ ] Analytics: events of a new visit come once each, no error in the log.
- [ ] Off switches: at least `Offers_Off = all`, and every other new one, tested off once.

## Two players
Possible: Roblox's `StudioTestService:ExecuteMultiplayerTestAsync(2)`; Studio shows the call to our tool (checked 25 Dec by reading only, never started). It opens three extra Studio windows (one server, two players).
- Not started, two reasons: opening Studio windows is the owner's rule to lift, and this PC had 1.1 GB of 15.2 GB memory free. GYM ARC alone uses about 1.5 GB, so three more could stop Studio for everyone.
- Needed: the owner's yes, other programs closed, no session working in Studio, everything saved.
- Then: a gift sent and received, skin and respawn seen by the other player, one leaves and the other stays.
- Without it: money's offline tests cover the gift code; the rest stays "never tested with two players" on the publish sheet.

## Not used, on purpose
- `TestGiftInbox` writes to the real gift inbox, and temporary data never empties it: the test account would get a real free gift later.
- Buy buttons, prices, Auto Rep, the skins tab of Coach Dex: never tapped.

## Last
- [ ] Doctor, 0 script errors on server and client. Update the publish sheet (codes, packs, texts).
- [ ] FreshPlayer OFF, wait for the new version number, `TestFlags` PASS, READY with that number.

## Done ahead (25 Dec)
The save upgrade ran on a made-up version 0 save (stars, 3 skins, saved gift, limited copies, an unknown field): nothing lost, version 3, 2 legacy picks. Outside Play; the full load comes in Play 2.
