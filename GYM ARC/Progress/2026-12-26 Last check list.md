# Last check list, step 7 (onboarding)

Starts when auras hands over (coordinator, later on 25 Dec: lifting, then money and menus in one shared slot, bodies, auras with the skins, then this). If the bodies don't pass Roblox's check, Play 4 drops out, except that the old bodies must still be right. Order and rules: [[2026-12-25 Everything before the publish]]. The full check of v4931 to v4935 is the base: [[2026-12-25 Last check v4931]].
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

## Play 4: new bodies and three skins (owner, 25 Dec: "Yes, upload them")
Numbers from `Art/BodyAI/r54_sculpt3/v19/ladder/README.md`. Switch old and new in the same Play, same camera, so both are measured alike.
- [ ] **New player:** body at stage 0 (stock) and after the first growth. Pictures at 0.3 s, 2 s and 4 s after PLAY.
- [ ] **Old save:** `old_save.server.luau` starts at stage 17 (middle). Then stage 25. 12 of 12 PASS both times.
- [ ] **All 25 stages measured on the drawn body:** head 1.160 x 1.181 studs on every one; tall 5.50 (1), 5.74 (5), 6.02 (10), 6.29 (15), 6.55 (20), 6.81 (25), the rest from the README table. Limit 0.03 stud. If stage 25 reads 7.13, the size correction (`rig30.fit`) is missing.
- [ ] No stage smaller than the one before. Mixed training: big arms on a small trunk, big trunk on small legs.
- [ ] **Every machine:** start, one full rep, get off, at stages 1, 10 and 25. Fists on the bar, no arm through the body, no gap at the shoulder, elbow or knee. Walk and sit too: nothing comes out of the trousers.
- [ ] **Clothes:** dark outfit, a player's own shirt with a picture, light grey trousers (known: a fine hem line there).
- [ ] **North Star set, 15 auras, all skins** on stages 1, 10 and 25. Inferno, Frostbite and Black Marble: front, back, close, and each switch off once.
- [ ] **Respawn five times** at stages 1 and 25, and once in a skin: dressed, right stage, right skin.
- [ ] Trainers, bosses, visitors, statues, the North Star stand and the shop pictures still have a whole body.
- [ ] **Speed:** 12 bodies close together, smallest phone, graphics 1. 60 seconds each: switch old, new, old again. Frames per second, slowest 1 %, memory. New may be at most 5 % slower than old.
- [ ] v4935 itself was never measured this way. "Old" here is its bodies inside the new version; the report says so.
- [ ] **Way back:** switch to old during a Play and at a new join. Bodies, clothes, grips and skins as in v4935, 0 errors. Then back to new.
- [ ] Two players see each other's body, skin and respawn: only if the two-player test may run (below).

**If it isn't clean:** READY goes out with the body switch on old and the three skins' switches off, tested in that state. A skin made for the new bodies must not show on the old ones.
**Known small faults the owner has seen** (no FAIL): block hands, softer forearm front on 1 to 6, ruffled inner elbow on 6 to 9, jump from stage 0 to 1.

## Two players
Possible: Roblox's `StudioTestService:ExecuteMultiplayerTestAsync(2)`; Studio shows the call to our tool (checked 25 Dec by reading only, never started). It opens three extra Studio windows (one server, two players).
- Not started, two reasons: opening Studio windows is the owner's rule to lift, and this PC had 1.1 GB of 15.2 GB memory free. GYM ARC alone uses about 1.5 GB, so three more could stop Studio for everyone.
- The coordinator wants it in (25 Dec): Studio's local server only, two test players, temporary data, no live join, no second real account, no real payment. The owner's own yes to opening the windows is asked, not given yet.
- Needed: the owner's yes, other programs closed, no session working in Studio, everything saved.
- Then: a gift sent and received, skin and respawn seen by the other player, one leaves and the other stays.
- Without it: money's offline tests cover the gift code; the rest stays "never tested with two players" on the publish sheet.

## Off switches, by session
**Money (v4940)**, Creator Hub > Configs. In a Studio Play: attribute `Live_<name>` on ReplicatedStorage, set from the Server.
- `Offers_Off` (text, commas between): item keys ("VIP, CoinsLarge"), aura packs ("AuraRolls3, AuraRolls10, AuraRolls50"), "Quiet", "Funnels", "all". Test each kind once.
- `Gifts_Enabled`: stays off. Gifts are OFF in v4940: no gift button or gift text anywhere. A gift already paid must still arrive.
- The Analytics copy fix has no switch: if it fails, money repairs it or the way back is v4935.

**Gift test** (Server, FreshPlayer ON, `TestNoPrompt = true` first so no Robux window opens): `TestGiftPick = "<friend id>:product:CoinsLarge"`, then `TestReceipt = "<product id>:<new id>"`. It arrives in about 1 s; the same receipt again pays nothing. The first player to join is the buyer.
- Use CoinsLarge only. A VIP pass gift can write to the real owner count: read the code first. Same for ":away", which writes to the real inbox.
- Money tested with one player. Clear every Test flag before a save.

## Not used, on purpose
- `TestGiftInbox` writes to the real gift inbox, and temporary data never empties it: the test account would get a real free gift later.
- Buy buttons, prices, Auto Rep, the skins tab of Coach Dex: never tapped.

## Last
- [ ] Doctor, 0 script errors on server and client. Update the publish sheet (codes, packs, texts).
- [ ] FreshPlayer OFF, wait for the new version number, `TestFlags` PASS, READY with that number.

## Done ahead (25 Dec)
The save upgrade ran on a made-up version 0 save (stars, 3 skins, saved gift, limited copies, an unknown field): nothing lost, version 3, 2 legacy picks. Outside Play; the full load comes in Play 2.
