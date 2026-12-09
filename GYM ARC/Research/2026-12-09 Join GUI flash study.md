---
tags: [gymarc, bug, loading]
created: 2026-12-09
---
# Join GUI flash (owner live, 9 Dec): "at the start, all the GUI's load for like a second"
Status: code study done offline; the capture and fix run in batch 2 (founder lock order). MASTER list STEP 0 item.

## What can draw before the hand-off (from the code, v34xx)
1. **Roblox's own player list, toolbar and chat over our loading screen (main suspect).** CoreGui draws above every PlayerGui screen, our cover (DisplayOrder 100) included. The player list is switched off only in `LeaderboardClient` and the toolbar only in `HotbarClient`, *after* each has required Theme / Kit / TopBar / HudBottom (the biggest modules). Until then, on PC, Roblox's player list (top right), toolbar (bottom) and chat (top left) sit on top of the cover. On a phone the chat icon and toolbar show. Nothing switches them off from ReplicatedFirst.
2. **HUD shows, then hides again, when a window opens right after PLAY.** GuiGuard lets the HUD ease in as soon as the cover is gone. Its `windowFirst` hold only applies if `WindowOpen` is already true at that moment. A join window (Christmas news, daily) that opens 0.2-1 s later makes the HUD show, then hide. Check with the probe: `Attr.WindowOpen` turning true after the `Gui.*` lines turn ON.
3. **SKIP (owner detail, the real trigger): the cover leaves before the UI exists.** SKIP shows PLAY at once. PLAY → MenuPlayed → `fadeOut` with no readiness check, while the HUD scripts are still building their screens and the HUD icons are still downloading. GuiGuard releases the hold when the cover goes, so every screen made after that pops on as its script creates it. Fix (same patch): `fadeOut` waits for `uiReady()`: MenuReady, hudIconsLoaded, MainHud + RightColumn + HudBottom present, and no new screen for 0.5 s; max 6 s. Meanwhile only PLAY/SKIP hide, then ONE fade. Player attribute `LoadUiWait` = seconds held. Test with SKIP pressed at 0.5 s / 1 s / 3 s.
4. Already handled, not the cause: windows pre-drawn behind the see-through cover are a 0.01 dot (Kit.PrewarmPass). MenuClient's Heartbeat hide and GuiGuard's RenderStep-First hold cover the HUD screens. GuiGuard holds nothing until Kit loads (`isModal` returns true), but the cover is opaque until MenuReady, so that gap is hidden behind it.

## Batch 2 plan (founder lock order)
1. Lock. Run `Patches/2026-12-09 Join flash probe (Studio-only logger).luau` (adds ReplicatedFirst.JoinFlashProbe: per-frame change log `[JoinProbe] t=`, covering every ScreenGui, the CoreGui types, the cover, and the join attributes).
2. BEFORE: Play at 844x390 (TestPhoneSize) and at PC size, pressing SKIP + PLAY at 0.5 s, 1 s and 3 s. `video_capture` the first ~6 s, then read the `[JoinProbe]` log. Build a frame strip.
3. Apply `Patches/2026-12-09 Join GUI flash - CoreGui off under the cover (untested).luau` (backup ServerStorage.LoadingScreen_Before9DecFlash). If the probe shows #2: GuiGuard waits ~0.6 s after the join before releasing, so a join window gets the screen first.
4. AFTER: same captures, then a before|after strip. Remove the probe, clear Test* attributes, Edit, save, release. The founder publishes.
