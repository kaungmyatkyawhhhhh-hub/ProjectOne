---
tags: [gymarc, ui, progress]
---
# Calm phone screen (25 Dec, v5011, saved, not published)

Owner: "Yes, build it". Off switch: `Config.GlowUI` `Switch.IconCalm` (false = the old screen, trash goes back to the PICK UP key).

## What changed while you walk around
- Shop, Body, Items and More are small tiles in one column on the left (45 px on a phone, words under them).
- One slim bar at the top: face, grow bar, percent, height. At 100% it is green and says TAP TO GROW!, and a tap grows you.
- The boosts are one button with a number. A tap opens the list; it closes by itself after 6 s.
- Coach Dex's later hints are one line for 4 s ("Crews are open! Tap More."), then only the arrow stays.
- Trash is picked up by walking over it, 40 coins as before. MOP UP and the other chores hide while TRAIN shows or while you lift.
- The Xmas tile is there only while a present is ready; else it is in More. The sound button is in More.
- Not changed: the first tutorial minutes (their big green button stays) and the lifting screen.

## Checks (Play on temporary data)
| Check | Result |
|---|---|
| Phone 667x375, smallest phone 568x320, PC window | nothing of ours overlaps; every walking button is at least 44 px |
| Shop, Body, Items, More, Xmas, the bar, Boosts | each opens and closes; Boosts 4 taps out of 4 |
| E at the flat bench with a puddle beside it | only TRAIN shows and E sits you down (before: E did the chore's prompt, TRAIN did nothing) |
| Trash | standing on it: 0 coins; walking over it: paid once, piece gone |
| Bar at 100% | green, a tap plays Growth Spurt 1, the tutorial goes on |
| Growth gets ready while lifting | lifting screen unchanged; green bar after STOP |
| All presents opened | the Xmas tile leaves |
| Sound in More | all five sound groups go to 0 and back |
| Switch off | the old screen, trash has its key again |

A separate checker looked at the pictures and read the code: server code passed. It failed the pictures on three points: (1) menu words bigger with the switch off = a test effect (the game makes them bigger when the phone size is set before loading); (2) a new player sees the E TRAIN key and the tutorial's green TRAIN button together = as before, left for onboarding; (3) grey text "Mike O'Hurn · Daily Workout" near the entrance = not written by any of our scripts, not seen in the next Play, open. It also found two lines that forgot the lifting screen (fixed, played again; not looked at again by the checker).

Not checked: a real phone. The thumbstick and jump button were compared by position only.

Open, small: at the hourly limit TRAIN waits while you stand within 3 studs of a puddle; trash that appears 4 to 7 studs away needs a few steps back first; "Tap to grow!" shows twice in the first minutes (bar and green button).

## Scripts changed since v5003
Shared: Config.GlowUI, UI.SideMenu, UI.RightColumn, UI.IconMenus.Calm (new), UI.IconMenus.Walk. Client: ProgressClient, TopBarClient, MusicPlayerClient, ActiveBoostsClient, MachineKeyClient, GuideClient, StoryClient, AdventClient. Server: ChoreService. TutorialClient was not touched.
Source copies: `Patches/after Christmas/bought icon menus` (parts 22 and 23, modules/IconMenus). The live HUD scripts are the parents (SideMenu, RightColumn ...), not their `Round2` children.
v5003 = Trainer Agency only (TrainerClient): since 14 Dec the header was made taller but the body kept its old height, so the chances hung out of the window.

## v5016: the bar says what to train next
Onboarding's check failed v5011: after the first bench a new player stood at 50% and nothing said LEGS (the old card did: "Tap to train legs"). Now:
- The bar says "Train legs" instead of "Grow" whenever the game knows the next muscle. If the words are long, the percent makes room.
- Before the first growth the bar pulses, and "Tap the bar to train LEGS!" comes after 5 s and stays until the tap.
- Played with their steps (PLAY, TRAIN, reps, CHANGE, +10, LIFT, reps, STOP): the words are there 1.6 s after STOP; a tap sits you at the squat rack. Also seen: smallest phone, PC, returning player (hint gone after 4.0 s).
- Changed: only IconMenus.Calm and IconMenus.Walk.

## v5017: MORE off the thumbstick
Onboarding's check failed v5016: with four buttons MORE lay on Roblox's thumbstick (27 x 22 px on a 705x338 phone).
- SideMenu: when the column would end on the thumbstick, the buttons stand two by two (SHOP BODY / ITEMS MORE), 45 px each.
- Measured with the real device simulator on 705x338, 667x375 and 568x320, three and four buttons: none touches the thumbstick. The arrow points at MORE.
- GuideClient (patch 24) is in: with its button hidden for 5 s the hint waits instead of ending. Its own time limit still ends it.
- Clicks land in the wrong place while the device simulator is on: stop it, click, turn it on again.

## v5018: two words out of the tutorial line
TutorialClient growthGoalLine no longer says "(top right)" (asked by onboarding): the calm bar stands at the top in the middle. The live scripts had the words in these two lines only. Neither line came up in the short Play; the code was read back.

## v5020 / v5021: gear tab and Trainer Agency on phones
Put in by onboarding from my offline patches (`Patches/2026-12-26 gear tab scrolls`, `Patches/2026-12-26 agency on a flat phone`). v5021 = the READY version, FreshPlayer OFF: no Play until the owner has published.
- Seen in Play by onboarding: all five gear levels reachable (a06 and PC); the agency with whole names and chances on a06 (Rookie, Hall of Fame), PC as before.
- **Not checked:** agency on 844x390; Iron and Elite pools; bin on and off; "x2"; names after a roll; real size of the small words in both windows; the rest of the gear tour (BUY, wraps, BUY, and without coins).
- **Known, open:** 568x320 hides the chances in the agency.

## v5026: chances on the smallest phone, Shop words on a big PC
Put in and played by onboarding: agency chances on 568x320 (all pools, 12 px); Shop on 1920x1080 and 1366x768 (four pages, DNA chances, item page). Small PC and Galaxy A06 look as before. So the 568x320 line above is closed.
**After Christmas, small:**
- Trainer Agency on 1920x1080: the chance sits half above its grey pill.
- Trainer Agency on 1920x1080: the words under X3 and AUTO are small (likely the same fixed largest size as the Shop's words).
- Trainer Agency on the small PC window: the title touches the coins when they have 6 digits.
