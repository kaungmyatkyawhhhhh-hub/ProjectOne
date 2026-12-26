# Release check (started 24 Dec 2026, release about 31 Dec)

## Live now (26 Dec 2026)
- **Ready to publish: version 2987** (26 Dec, 21:46). In it: all roads and bridges rebuilt, no more falling through road edges, trees and pavements out of the overhead roads ([[2026-12-26 Roads and bridges rebuilt]]), cars turn faster ([[2026-12-26 Cars turn faster]]), no car level pop-up, the robberies with taps, insides that come in smaller bits. Car jobs off. **Guns are in it but only work in Studio** (`Config.Guns.On = RunService:IsStudio()`), so it can go live before the rating form is answered. Checks: FULL 29 of 32 on the same map just before (the three explained: `scripts` = the guns session's unfinished hand games in the repo; `load 3` = Studio needed 33 s to join a third time; `crates` = a goal reward of $2,400 in the same moment), then two scripts changed (`WorldFx`, `Config`) and SHORT 12 of 12.
- **How a version goes live:** only Studio's Publish button does it, and it sends what is in Studio at that moment. "Restore" in the version history only makes a new save. So: ask which session holds Studio, wait for "Ready to publish", then press.
- **Live is version 2954** (published 26 Dec, 16:07 UTC, with Studio's Publish button). It is an unfinished save from the middle of the road work: the new roads are in, the fix for road edges that cars fall through is not, and the car jobs are still on. Looked at inside the version itself: the save store is `CityLegends_v1`, so nobody's progress is in danger. **Replace it with 2987 or newer.**
- Version 2982 (26 Dec, 21:10) = guns and robberies ([[2026-12-26 Guns and robberies - the design]]), car jobs switched off. SHORT 12 of 12. FULL ran on 2977 (the same but one word on a button and the car jobs switch): everything that plays the game passed. **Not for a publish yet:** the owner has not tried it, and the rating form has to be answered with it. Don't publish 2977 (car jobs still on). Studio holds 2982 now, so publish 2927 from the version history, not with the Publish button.
- 2930 = 2927 plus the car jobs test ([[2026-12-26 Car jobs - the test]]). **Not for a publish: the owner said "Not fun" (26 Dec), and in 2930 the car jobs are still on.**
- Older, checked: version 2927 (26 Dec): 2913 plus no house inside another house ([[2026-12-26 Buildings inside each other]]), juice and coffee instead of bottles in the hotel bars (**"Alcohol: No" is true from 2921 on**), the lag changes, thinner-built palms at the start, big halls coming in bit by bit ([[2026-12-26 High FPS - same look]]). **One-button check FULL: 28 of 31 PASS.** The three FAILs are explained: `names` and `scripts` = the nine unfinished car-jobs files in the repo, not in this version; `load 2` = Studio needed 21 s to connect the test player, the game's own start took 7.5 s (others 6.2). 2921 and 2922 = steps on the way (SHORT).
- Before it: version 2913 (26 Dec): 2894 plus the night light at the start ([[2026-12-26 Night at the start point - lit windows, shops, road light]]), and the lag session's scripts that were in Studio by then: `UI`, `Driving`, `Strings`, `PackKit` (calmer window tilt, CUT UP / COMBO off the screen), `ChauffeurRoute`, `Goals`, `GoalsClient`, `Traffic` (the repo's `Traffic` was already newer). One-button check SHORT: 11 of 12 PASS; the one FAIL (`names`) is `CarJobsClient.lua`, an unfinished file in the repo that is not in this version. **FULL has not run on it: run it before a publish.**
- **Ready to publish: version 2894** (saved 26 Dec, one-button check FULL all PASS). New since the live 2837: the polish of 26 Dec ([[2026-12-26 Real Yangon polish - what was built]]) and two real faults that are in the live game, found by the check: **no car after jail** (since version 2833) and **Menu > More > Dealer opens nothing while driving** (since 24 Dec).
- **Live: version 2837** (published by the owner, 26 Dec). Checked inside the live version itself: 248 of 249 scripts equal the repo (`LamboClusterArt` differs on purpose), store `CityLegends_v1`, no test leftovers, new chat on. New since 2833: only the chat fix ([[2026-12-24 Small fixes - words, units, colours, map pieces]], part "Chat window").
- Before that, version 2833 (26 Dec). Checked inside the live version itself (Open Cloud Luau run on 2833): 248 of 249 scripts equal the repo (`LamboClusterArt` differs on purpose), store `CityLegends_v1`, no test leftovers, new chat system on, 0 of the 34 blocked numbers (the material maps were read in Studio, the cloud can't). New since 2808: the language page, the first drive as tutorial ([[2026-12-25 First minute - playable tutorial]]), blocked assets out ([[2026-12-25 Blocked assets removed]]), a passed car pays only once. Genre is Simulation > Vehicle Sim. 0 players, 201 visits: the live game has still not been watched with real players.
- Before that, version 2808. Checked inside the live version itself (Open Cloud Luau run on version 2808): 247 of 248 scripts equal the repo (`LamboClusterArt` differs on purpose), save store `CityLegends_v1`, no test leftovers, 5 spins, VIP +20%, shop ids right. All 3 passes and 17 products are for sale at the right prices.
- **Still wrong on the live page:** ~~the icon and thumbnail are Roblox's grey defaults~~ (done 25 Dec: icon + 3 thumbnails live, see [[2026-12-25 Icon and thumbnails - second set]]), ~~the description is empty~~ (done 25 Dec, 6 lines, live), private servers are off, rating "Minimal, 16+".
- **Open on PC:** a chat the player opens still covers CARS, JOBS and most of SHOP (MENU stays free). Full fix = the four buttons in a row like on the phone: the owner's choice.
- Icon, thumbnails and description can be set by API: image upload, then PATCH `/assets/v1/assets/<place id>?updateMask=icon` / `previews` (guide: Roblox docs "Manage experience icons and thumbnails"). Public, so only after the owner's yes.

## Done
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
- Newest good save: **place version 2987** (26 Dec, 21:46). Before it 2927 (FULL); 2930 = the same with the car jobs test (SHORT). Good older ones: 2922, 2921, 2913, 2894 (FULL), 2891, 2867, 2863, 2837, 2833, 2830, 2828, 2810, 2808. **Don't publish 2654, 2725, 2731, 2786, 2788, 2829, 2831, 2832, 2834 to 2836, 2838 to 2862, 2864 to 2866, 2868 to 2890, 2892, 2893, 2895 to 2912, 2914 to 2920, 2923 to 2926, 2928, 2929, 2931 to 2940 (these write to the TEST save), 2942 to 2971, 2973 to 2981, 2983 to 2986 (2986 may write to the TEST save), 2988 to 2992 (saved by themselves in the middle of tests)**, or any version saved by itself while a test ran.

## Before the publish (Claude)
- **First the one-button check, FULL: all PASS** ([[2026-12-26 One-button check]]). It covers the next two lines, crates, robbery, low-end mode and Burmese.
- Compare every script once more, by checksum.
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
- **Before the version with guns goes live:** answer the Content Ratings Questionnaire again; the answers are in [[2026-12-26 Guns and robberies - the design]], last part. Look at the Preview page (it should say Mild) before Send. Not Mild = don't send, tell Claude.
- create.roblox.com -> Creations -> City Legends -> Configure -> name "Myanmar City" -> Save. (The name can't be changed from here.)
- **Shop:** the 8 clicks in [[2026-12-24 Money plan - passes, products, prices]], part 9 (first: accept Managed Pricing once, send the questionnaire again with paid random items = yes).
- ~~**Chat:** ChatVersion > TextChatService~~ done, live in 2833.
- ~~Publish.~~ done 25 Dec (version 2808). Once more after the chat click.

## For the owner to know or decide
- Cars from crates sell for 30%, and 70% of Basic crates give the same car (only one Common car).
- The sure cars lift the real Premium chances to 12.5% Legendary and 5.2% Hypercar.
- The place allows 60 players, the map has 42 house lots.
- **Names of real places and firms** (CB Bank, Myanmar Gems Museum) can bring a complaint. "City Police" is made up.
- **Shwedagon Pagoda** in the icon or thumbnail: some people may not like it in an advert.
- Three judges called the hypercar "a Lamborghini" from its shape.
- About 900 Burmese lines wait for a reader.
