# Release check (started 24 Dec 2026, release about 31 Dec)

## Now (overwrite these three lines, never add one; older text: [[2026-12-26 Versions - log]])
- **LIVE: version 3661**, published 2 Jan 01:09 UTC (= 3658). Looked at inside: GOOD, live store, nothing left over, guns off, 438 of 438 scripts equal. Go back to 3621 only while nobody has bought one of the new homes (the old code deletes them from the save).
- **READY: version 3709** (saved 2 Jan, 20:16, the same as 3706): FULL 37 of 37, cloud check GOOD, 449 of 449 scripts equal. New for players since 3661: guns, team jobs and team cars, rank always on screen, emergency lights, tilt wheel, wet road, The Central open, police uniform and police cars, evening sky, free side roads under the flyovers, merge at Myanmar Plaza, short routes, no more stuck in the car. Something wrong: back to 3661, and **once somebody bought a home never to 3621 or older** (the old code deletes the new homes from the save). **Never 3385, 3447, 3452 or 3641** (car windows out of place), never 3696 to 3705, 3707 or 3708 (automatic saves during tests), and no number that is not in `tools/releases.txt`.
- **HOW:** ask which session has Studio, wait for the word "ready", press Publish (it sends what is in Studio at that moment). "Restore" does not publish.

## Done
- Before that READY was version 3029, saved 27 Dec, 05:33. FULL 34 of 35 (the one red row is five new scripts that were only on disk, not in the version), SHORT 14 of 14, cloud check GOOD: live store, nothing left over, guns off, car jobs off. New since 3016: police station repairs, living map (crows, leaves, wind, puddles), clearer light, the light that leads the eye, new sounds built in but switched OFF until a person has listened. Not 3012, 3013, 3015, 3017-3024, 3026-3028: automatic saves and tests. Before it: 3025, 3016 (GOOD). **Newer save: 3049** (27 Dec, 07:07), **not for publishing**, like 3040 to 3047: work of study still being changed (sound engine, first customer, crows, alarms, The Central's new corner, new materials on 21 famous places) + soft search lamp in the jail yard; SHORT 14 of 14, cloud check GOOD, FULL not run on it.
- **Version 3010** (27 Dec, 03:26, saved, NOT for a publish yet): insides of the halls wait on the server, light benches, piano without empty Models ([[2026-12-26 High FPS - same look]]). SHORT 13 of 13. Its work is in 3016: every room entered on foot, right; the drives show no shorter freezes from the rooms.
- Every script in Studio equals the repo: 247 of 248 (25 Dec, `tools/repo_vs_studio.py` + `.luau`; the four changed after that were compared one by one). The one difference, `LamboClusterArt`, is on purpose.
- Second copy of `SVJClusterArt` removed.
- Save store name is the live one, no test settings left on the place (checked at version 2808).

- **Audit of the server code:** the points that had to be fixed before release are fixed. [[2026-12-24 Audit before release - results]]
- **Ways to get money for nothing** closed and tested: [[2026-12-24 Money plan - passes, products, prices]], part 7.
- **Shop, passes, small purchases, funnels:** built and tested in Studio with test ids.
- **All main screens** seen in Play, phone and PC size, English and most in Burmese.
- **The store:** an independent review found three faults; fixed and tested. Every kind of purchase sent twice was given once.
- **Three independent judges** of the screens: phone 7.5, PC 7.4 out of 10 in the last round. [[2026-12-25 Polish before release - second judge, rewards, delivery]]
- **Low-end phones:** half the parts and draw calls, the same picture; street lamps and poles now really appear on phones. [[2026-12-24 Low-end phones - optimisation]]
- **Shop products:** all 14 exist on Roblox, ids in the game (25 Dec). Crates 1x / 3x / 10x and the Robux crate tested in Play.
- **The engine starts by itself** when the player sits down, phone and PC (owner, 25 Dec). It stops only when the tank is empty; with fuel again the gas pedal starts it.
- **Which versions may be published:** only those in `Games/CityLegends/tools/releases.txt`. A number that is not in that file is never published.

## Before the publish (Claude)
- **First the one-button check, FULL: all PASS** ([[2026-12-26 One-button check]]). It covers the next two lines, crates, robbery, low-end mode and Burmese.
- After the save: `python tools/cloud_check.py <version>` prints two calls that look inside the saved version, `judge <version>` then says GOOD or NOT GOOD in one line (scripts, save store, test leftovers, switches, roads). GOOD = add a line to `releases.txt`.
- Store name `CityLegends_v1`, every test switch and false shop id off, `_PlayKit` out ([[2026-12-24 How to test in Studio]]).
- `ServerStorage.Billboards_old21Nov` stays: 60 small pieces on the server only, players never load them.
- ~~Change the three pass prices, the VIP text and "5 Spins" on Roblox~~ done 25 Dec, read back right. The game that gives 5 spins (2808) is live too.

## Still to test in Studio
- A gamepad in the menu. Reduced Motion.
- Not opened yet in the new look: the other settings tabs, the odds page of the Premium crate, the workshop's LOOKS page, some customs tabs, the chauffeur window.

## Only the owner can test
- **Two players:** police catching a robber, **a police player and a wanted player shooting at each other**, both buying the last Night Market car, a gift, the race pot.
- **A real purchase** of one cheap thing.
- **A real phone** (Samsung A51 or iPhone): speed, memory, thumbs reaching every button.

## Owner's own clicks
- **Before the guns are switched on for players** (in 2987 they are off, so 2987 can go live before this): answer the Content Ratings Questionnaire again; the answers are in [[2026-12-26 Guns and robberies - the design]], last part. Look at the Preview page (it should say Mild) before Send. Not Mild = don't send, tell Claude.
- create.roblox.com -> Creations -> City Legends -> Configure -> name "Myanmar City" -> Save. (The name can't be changed from here.)
- **Shop:** the 8 clicks in [[2026-12-24 Money plan - passes, products, prices]], part 9 (first: accept Managed Pricing once, send the questionnaire again with paid random items = yes).
- ~~**Chat:** ChatVersion > TextChatService~~ done, live in 2833.
- ~~Publish.~~ done 25 Dec (version 2808). Once more after the chat click.

## For the owner to know or decide
- Private servers are off. The rating is "Minimal, 16+".
- **Chat on PC:** a chat the player opens still covers CARS, JOBS and most of SHOP (MENU stays free). Full fix = the four buttons in a row like on the phone: your choice.
- Cars from crates sell for 30%, and 70% of Basic crates give the same car (only one Common car).
- The sure cars lift the real Premium chances to 12.5% Legendary and 5.2% Hypercar.
- The place allows 60 players, the map has 42 house lots.
- **Names of real places and firms** (CB Bank, Myanmar Gems Museum) can bring a complaint. "City Police" is made up.
- **Shwedagon Pagoda** in the icon or thumbnail: some people may not like it in an advert.
- Three judges called the hypercar "a Lamborghini" from its shape.
- About 900 Burmese lines wait for a reader.
