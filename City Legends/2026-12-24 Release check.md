# Release check (started 24 Dec 2026, release about 31 Dec)

## Now (overwrite these three lines, never add one; older text: [[2026-12-26 Versions - log]])
- **LIVE: version 2954**, since 26 Dec, 16:07 UTC. NOT good: an unfinished save from the middle of the road work, car jobs still on. Nobody's progress is in danger (live save store). Replace it with the READY one.
- **READY: version 2987**, saved 26 Dec. FULL 29 of 32 (three explained), SHORT 12 of 12. Tonight also SHORT with the guns off as in the live game: 12 of 12 on the second run (in the first the menu took over 75 s because the PC was busy). A robbery, an arrest and the release by hand with guns off: no errors. Its scripts are the same as Studio's, letter for letter. Cloud check: GOOD. **Newer save: 3016** (27 Dec, 03:55; the checks ran on 3014, nothing changed after. Not 3012, 3013, 3015: automatic saves in the middle of tests) = 3001 (robberies by hand, [[2026-12-26 Guns and robberies - the design]]) plus insides that wait until somebody is near (3010) plus the police station with the jail and a base for every job ([[2026-12-26 Police station, jail and job bases]]). SHORT 13 of 13, cloud check GOOD. Run FULL on it (or on the save after it) before a publish.
- **HOW:** ask which session has Studio, wait for the word "ready", press Publish (it sends what is in Studio at that moment). "Restore" does not publish.

## Done
- **Version 3010** (27 Dec, 03:26, saved, NOT for a publish yet): insides of the halls wait on the server, light benches, piano without empty Models ([[2026-12-26 High FPS - same look]]). SHORT 13 of 13. Still to do: the drives in a fresh Studio, every room on foot, FULL.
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
