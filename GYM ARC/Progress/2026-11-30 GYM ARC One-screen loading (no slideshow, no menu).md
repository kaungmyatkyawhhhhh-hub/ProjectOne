# GYM ARC: one-screen loading, no slideshow, no separate menu (30 Nov 2026)

Saved to Roblox as **version 2248** (Team Create). **Not published.**
Why: owner, "i think our loading screen system is bad". The 15-game study (`Research/Popular games study 2026-11-29`) showed nobody uses a picture slideshow and nobody has loading followed by a separate menu.

![[Assets/xmas_art/loading_one_screen_30nov.jpg]]

## What a player sees now
1. One picture (the Frost Titan tiles) with the logo, the height-ruler bar and one tip.
2. As soon as the map flyover is ready the picture fades away over the **live map** (the flyover starts on the Christmas tree, then the Frost Titan, the arch, the wide yard).
3. At 100% the bar is replaced by one red **PLAY** (Enter and gamepad A work too). SKIP now jumps to PLAY.
4. PLAY: the camera swoops behind the player in 0.65 s and the HUD eases in. A few seconds later the daily streak card with CLAIM shows (it already existed).
5. A brand-new player gets no button: loading ends and the intro story starts by itself.

## What changed in the place
- `ReplicatedFirst.LoadingScreen`: `revealWorld()` and `showPlay()`; no slideshow (`UI.LoadingArt` is no longer used, the config is left in place); PLAY 230x56, 36 px from the bottom; stronger outline on the tip and tagline; logo 5% smaller; side padding from the device safe area (notch).
- `StarterPlayerScripts.MenuClient`: its own column (logo, PLAY, SHOP, SETTINGS, NEWS, player card) is never shown; `play()` runs when the loading screen sets the LocalPlayer attribute `PlayPressed`, and answers with `MenuPlayed`. `AutoPlay` marks a brand-new player. FlyDown 1 s -> 0.65 s.
- `ReplicatedFirst.GuiGuard`: the HUD hold ends on `MenuPlayed` (the menu screen is never on any more).
- `Workspace.MenuCameraPath`: `Shot0_FrostTitan` renamed `Shot1_FrostTitan` (the statue NPC streams in a few seconds late and popped in on the first shot); the Arch and YardWide shots 10% lower.

## Checks
- Play, returning player, PC and phone size (844x390): PLAY shows, press works, HUD on, console clean.
- Play, first-time player (TestTutorialStep 1): no button, the intro starts.
- Reviews: ChatGPT 9.7 -> 9.9 -> **10/10**; Gemini 7.5 -> 9 -> **10/10** (3 rounds each).

## Not checked / open
- The SKIP button and Enter / gamepad A were not pressed in a test (code path only).
- The notch padding cannot be seen in Studio (no notch): check on a real phone.
- The menu's SHOP, SETTINGS and NEWS buttons before PLAY are gone; they are in the HUD. The NEWS window no longer has a pre-play entry point.
- Load time in Studio was about 10 s from start to PLAY; not measured on a phone.
