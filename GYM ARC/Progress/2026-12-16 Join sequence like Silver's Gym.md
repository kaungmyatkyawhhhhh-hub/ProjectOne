---
tags: [gymarc, progress, ui, loading]
date: 2026-12-16
---
# GYM ARC: join sequence like Silver's Gym (v2 of the loading screen)

Owner: "for loading screen, we should do like silvers gym". Then, during the build: "In silvers gym ... it is in first person view and he walks in the gym ... the camera shakes like real life person view when it takes a step and the head looks around too, it have good realism".

Study: `GYM ARC/Research/2026-12-16 Silver's loading screen/` (Notes.md + sheets). v4217's grey bench-press figure was based on the wrong screen (the teleport screen), so it is retired.

## The sequence (ours, our own art)
| # | Who | What | Length |
|---|---|---|---|
| 1 | everyone | **Loading:** pure black, the chrome GYM ARC wordmark in the middle, small spaced caps "L O A D I N G . . ." and a thin white line bar under it. Nothing else apart from a quiet "Skip ▸" bottom right after 2 s (owner rule, 28 Oct). At the end: "READY!" | as long as it loads |
| 2 | new players (AutoPlay) | straight in, as before: their own intro / tutorial plays. **No walk-in, so nothing doubles up.** | 0 s |
| 3 | returning players | **Walk-in:** the gym fades in behind the logo; a first-person walk from the street, across the crosswalk, through the front doors and down the GYM ARC runway. Eye height 5.4, a dip on every step (2.7 studs a stride, by distance walked, so it slows as you stop), a little sway and roll, the head looking down at the mat, then left at the free weights and right at the machines. Letterbox bars and "Skip ▸". | 11 s, skippable |
| 4 | returning players | **Hold:** standing in the hall (a slow breath and a small look drift), the chrome logo fades in, then a thin "Play" (Montserrat Light, a thin underline; gold on hover or gamepad focus; Enter / A work). | until Play |
| 5 | returning players | **Play:** a quick black cut, then the usual handoff (the camera pushes in behind you, the HUD fades in, the black lifts). | ~1.5 s |

- **Skip while loading:** goes straight to the hold, with no walk.
- **Reduced Motion:** no walk and no breathing; fades only (the hold stands still).
- **Never stuck:** if MenuClient never reports the hold, the logo and Play show after 16 s.
- **No stacking:** the HUD, tutorial and post-PLAY popups come after Play exactly as before. Nothing new pops up.

## Where (Studio)
- `ReplicatedFirst.LoadingScreen`: the logo, spaced status, white line bar, Skip, READY!, letterbox, hold, Play, the black cut. The bench figure code and the red PLAY button are gone.
- `StarterPlayerScripts.MenuClient`: on the LocalPlayer attribute `TitleStage` ("fly" / "skip"), it stops the flyover, hides your character and runs the walk; it sets "hold" when you stand. `play()` stops it.
- `ReplicatedStorage.Shared.UI.TitleFly` (new): the walk camera (Catmull-Rom path, step bob, glances), the hold, and hiding other characters, their name tags and `Gym.ArcHalo` on this screen only.
- `ReplicatedStorage.Shared.Config.TitleFly` (new): the path keys, glances, step numbers, hold, stream points and hide list. Tune it here.
- **Backups:** `ServerStorage.Backup_16Dec_JoinSequence` (LoadingScreen and MenuClient as they were at v4217+).

## Art
- `Art/ChromeLogo_16dec/chrome_logo.py` makes our own logo (`Downloads/gym_arc_ui_3d_icons/logo.png`) into chrome:
  - a bevelled height field from a distance transform;
  - a studio environment reflected (bright sky, hard dark horizon, lit floor, two light strips);
  - brushed streaks.
  - GYM is silver, ARC is deep red chrome.
- **Asset:** rbxassetid://98497600412475 (group 33151111, Approved), 1024 x 197.
- **Code, not ChatGPT:** the art-pipeline rules forbid baked text and logos in ChatGPT images, and code keeps our letters exact. Chrome in the owner's browser was also unreachable at the time.

## Checked (Edit only; no Play run)
- 769 scripts compile. Fresh requires of Config.TitleFly and UI.TitleFly work. The walk poses were sampled: t = 0, 0.25, 0.5, 0.75 and 1, at eye height ~5.3-5.4.
- Edit screenshots:
  - the walk start (street, crosswalk, doors) and the doors: `Art/ChromeLogo_16dec/walk_start.jpg`, `walk_doors.jpg`;
  - mock-ups of the loading screen and the hold, with the exact layout values: `edit_loading.jpg`, `edit_hold.jpg`.
- **Fixed from the screenshots:**
  - the hold logo was 62% of the width: now ~47%, a bit higher;
  - the hall's hanging GYM ARC halo read "GYM ARC" twice behind the logo: hidden on this screen during the title;
  - the NPC rivals and their name tags stood on the runway: hidden on this screen during the title.
- Blind reviews (a fresh agent, images only, no context), 4 rounds:
  | Round | Loading | Title | Overall | Fixed after |
  |---|---|---|---|---|
  | 1 | 6 | 4 | 5 | LOADING 12 → 15 px, bar 2 → 3 px, a light sweep over the logo (white mask 80531762578389), a dark soft halo behind the title, bigger Play |
  | 2 | 7 | 5 | 6 | the hall blurred behind the title (own DepthOfField, removed on Play), "P L A Y" in the LOADING type, SemiBold with a soft shadow |
  | 3 | 7 | 6 | 6.5 | the hold camera pitched down (the logo over the dark back wall, not the ceiling lights), PLAY 36 px, 260 x 70 tap area |
  | 4 | 7 | 6 | 6.5 | stopped: the rest is the owner's logo style (bevel and points), a hall light strip and a request for a bigger button (Silver's minimal Play is the target) |
  - **Below the 8/10 target.** The owner decides on the logo style.
  - Screens: `Art/ChromeLogo_16dec/edit_loading_r2.jpg`, `edit_hold_r4.jpg`.

## Not saved
Studio's save to Roblox fails with "Internal server error" (twice, Team Create). The edits are live in the open Team Create session, but there is no saved version yet. Save it once Roblox's save works again.

## Only a Play run can confirm (the owner decides)
- The walk's feel: step bob size and timing, the glances, the 11 s length.
- Streaming: the street and the doors are in when the walk starts (TitleFly.Prepare asks while loading).
- The black cut into the HUD feels quick, and the tutorial / popups come after it as before.
- Phone: the logo, spaced LOADING and Play sizes; Skip clears the safe area.

## 17 Dec: logo v2 (owner: "we can change our logo style, game is in beta")
- **Why:** the v1 chrome logo read as "a stock Photoshop chrome bevel with a hard horizon-line reflection" (3/10).
- **New:** `logo_v2.py`, the owner's letterforms in brushed steel + red: one key light top-left, a narrow flat chamfer, no horizon band, a 1-px top edge. ARC is #E0201B with a #8A0F0C shaded chamfer.
- **Assets:** 85823692034846 (logo), 133936904931895 (shine mask). Both Approved, group 33151111.
- **Blind 4-way pick:**
  | Option | Score |
  |---|---|
  | steel on the owner's letters | **7/10** |
  | steel on Bahnschrift Condensed | 6/10 ("spidery on a phone") |
  | flat white/red | 4/10 ("Canva") |
  | v1 chrome | 3/10 |
  - Its fixes are in (`v2/A2_owner_metal.png`).
- **In Studio:**
  - LoadingScreen uses the new ids.
  - TitleFly.HidePaths also hides `Gym.StarterGym.Feature_Leaderboards` (its top edge drew a stray grey line off "ARC", flagged twice).
- **Final blind review of the screens:** 7 / 6 / 6.5. The reviewer now calls the logo itself "premium and cinematic". What's left is the hall behind the title (ceiling lights, the red FREE WEIGHTS sign) and a request for a heavier PLAY.
- **Screens:** `v2/edit_loading_v2.jpg`, `v2/edit_hold_v2.jpg`.
- **Still not saved:** save to Roblox fails 3 more times (Internal server error, Team Create).
