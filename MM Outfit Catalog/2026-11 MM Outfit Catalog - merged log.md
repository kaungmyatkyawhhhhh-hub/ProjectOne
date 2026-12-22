---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 MM Outfit Catalog - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-16 Audit fixes

### Audit fixes (all 10 + 1 small one)

- **Source:** the ponytail-audit of the game scripts (16 Nov). Not saved or published by Claude.
- **Backups:**
  - `ServerStorage.ScriptBackups.pre_AuditFixes_16Nov` (OutfitShowcaseServer, OutfitViewer, PhotoBooth, Config).
  - Retired scripts are in `ServerStorage.ScriptBackups.retired_AuditFixes_16Nov`.

| # | Fix | Where |
|---|---|---|
| 1 | The per-piece **Buy** now goes through `ShowroomAction "Checkout"`, so the sale is recorded (stats, history, notice) | OutfitViewer |
| 2 | Profile load retries 4 times (1 / 2 / 4 s); a single DataStore hiccup no longer skips saving the whole session | OutfitShowcaseServer `playerAdded` |
| 3 | The Photo Booth hides other players twice a second, not every frame | PhotoBooth |
| 4 | Removed the old `RequestPurchase` / `RequestBuyAll` purchase remotes (they skipped recording) and the rate limiter only they used | OutfitShowcaseServer, OutfitViewer |
| 5 | Moved two disabled scripts out of the game: a free-model rain `Settings` script and `PenthouseWayfinding` | → retired backup folder |
| 6 | Removed the Buy-all glow rings, 3D base and shine that were always hidden (one flat face now) | OutfitViewer |
| 7 | Removed the unused layered-clothing code (`LAYER_ORDER`, the `IsLayered` branches) | OutfitShowcaseServer |
| 8 | New `ServerScriptService.SelfChecks`: Studio-only asserts that a repeated donation receipt counts once, weekly totals match, and old weeks get pruned | new |
| 9 | "Not owned" answers expire after 60 s (an item bought on the website mid-session stops showing a price) | OutfitShowcaseServer `owns` |
| 10 | The rate-limit list that never emptied went away with fix 4 | — |
| 11 | Removed the unused `Config.StageOrigin` | Config |

**Lines:** about −190 net (the SelfChecks script adds 21).

#### Tested (Studio Play)
- **SelfChecks:** prints "donation receipts OK"; 0 console errors.
- **Viewer:** Buy all looks and reads the same ("Buy 2 items · R$ 120").
- **Per-piece Buy (real clicks):**
  - It opened a Checkout. Proof: a second request was refused with "Finish the open checkout first."
  - The prompt was cancelled with Esc; nothing was bought.
- **Remotes now:** ShowroomAction, PurchaseUpdated, GetOutfitInfo, ShowroomNotice.
- **Photo Booth:** opens and closes; the camera is restored.

#### Not tested
- The profile-load retry and real purchase recording: both need the published game.
- The flush (profile save) maths still has no check: it lives inside the server script and isn't testable without splitting it out.

## 2026-11-16 Fix pass - UI, lighting, sounds, TikTok match

### Fix pass: UI, lighting, sounds, and the TikTok 1:1 match

- **Date:** 2026-11-16
- **Place:** MM Outfit Catalog (placeId 76354528618741)
- **Skills used:** roblox-ui-pro, roblox-game-lighting, roblox-game-sounds
- Codex had built most of the game; these fixes go on top of its work.
- **Backups:** `ServerStorage.ScriptBackups.pre_UIfix_16Nov` (7 scripts, as they were before this pass) and `ServerStorage.LightingBackups.pre_contrast_16Nov`.
- Nothing saved or published by Claude.

![[Screenshots/2026-11-16 tiktok_vs_ours.jpg]]

#### UI (roblox-ui-pro)
Before, on the phone (Galaxy A06): **17 errors, 9 warnings**.
- The side docks shrank to 32 px buttons with 11 px captions.
- "Random" sat on the jump button and the left dock was in the thumbstick zone.
- The Outfit ID panel covered the left dock.
- The viewer's Outfit actions / Wishlist buttons covered the outfit title.
- "Preview only" was clipped.
- The catalog Close button was 39 px; emote names were 13 px and prices 11 px.
- The ★ ♥ # icons were font glyphs at low contrast.
- Two font families (GothamSSm + BuilderSans), and ScreenGui had ResetOnSpawn on.

Fixes:
- **ShowroomCollection `layoutDock`:** every touch screen gets a 3-across grid at the top right and a row at the top left. Buttons are 48 px on phones and 60 px on tablets; captions are 14 px.
- **Icons:** drawn heart, # and Featured icons replace the glyphs.
- **Size fixes:** Close button 44 px; Search and Open buttons ≥ 44 px; emote name and price text 14 px.
- **Wardrobe:** Gotham → BuilderSans. On phones the Outfit ID panel sits in the top row and starts collapsed.
- **StarterGui.ScreenGui:** ResetOnSpawn off.
- **OutfitViewer:** Outfit actions / Wishlist moved to the bottom right (centred under the title in portrait). The column is at least 160 px wide; narrow cards say "Preview".

After: **0 errors, 0 warnings** on the lobby, Codes, Emotes and viewer, on all of these:

| Device | Viewport | Audit |
|---|---|---|
| Galaxy A06 | 705x338 | 0 / 0 |
| iPhone 17 Pro | 750x381 | 0 / 0 |
| iPad 10th gen | 1179x819 | 0 / 0 (after the tablet fix; dock clear of jump/thumbstick) |
| PC | 976x584 | 0 / 0 |
| Xbox One | 1919x1079 | 0 / 0, gamepad selection on Buy |

Fonts: BuilderSans everywhere, plus Oswald Bold for the viewer's "OUTFIT ID" title.

#### Lighting (roblox-game-lighting)
- **Codex's dusk look stays.** The snapshot shows no risks. The ColorCorrection contrast went from 0.07 to 0.15, the bottom of the skill's 0.15–0.3 range.
- **Light warm-up found:** after a spawn or a camera jump, the world lights take 4–12 s to come in at low graphics quality (and about 10 s on PC for the far-away stage). That left the viewer showing a dark silhouette.
- **Fix: the viewer studio now renders in a ViewportFrame.** It lights instantly, looks the same on every device and ignores the lobby's lighting. Verified: lit at 0.5–0.8 s on PC and on the phone.
- **ViewportFrame gotcha:** see-through parts blend against the ViewportFrame's BackgroundColor3 even when its background is hidden. The default grey turned the glossy floor grey, so it's set to near-black now.
- **Not fixed:** the lobby light warm-up right after spawning on low quality (about 10 s). It's engine-side. A branded loading screen could cover it.

#### Sounds (roblox-game-sounds)
- 12 of our own sounds, synthesised and uploaded to the group, all Approved. See [[Sound table - UI sounds]].
- The `Sounds` module (pooled, mute-aware) replaced the stock ping everywhere.

#### TikTok 1:1 match (vs urban_shift "CODE: 726E69")
Matched against the reference:
- **Top text:** a bold condensed line, "OUTFIT ID: 03", which is our "CODE" (players type it into the Outfit ID box).
- **Backdrop:** dark slate grey-blue with a lighter band at the horizon and a soft glow behind the outfit.
- **Floor:** near-black and glossy, with a strong mirror reflection that fades toward the bottom of the frame.
- **Framing:** the outfit at about 45% of the frame height, opening on a 3/4 angle.
- **Motion:** a slow turntable and an instant cut in.

Differences that remain:
- The reference is a vertical 9:16 video; ours is a landscape game screen with the 20% item column.
- We keep a small subtitle (name · tagline · n/N) under the title.
- Studio lighting is kept neutral, so the clothes show their true colours.

#### Noticed, not changed
- Codex made item cards in the viewer open the catalog item page instead of buying straight away. Kept as-is; the card plays a tap sound.

## 2026-11-16 Uploads into themes, 5 per theme, sort

### Uploads go into the themes, 5 looks per theme, sort
**Owner, 16 Nov:**
- "people can upload their outfit to the themes and not seperated by guest theme. they can select outfit theme when uploading. up to 5 uploads a day as a normal visitor. as a outfit creator infinite uploads a day."
- "we start off with 5 outfits to each theme"
- "people upload and there will be more outfits to the point we dont need to upload anymore. also add a sort: POPULAR, NEWEST, MOST EXPENSIVE, CHEAPEST"

Not saved or published by Claude.

**Backups:**
- `ScriptBackups.pre_ThemeUploads_16Nov` (Config, GuestLooksServer / Client, ShowroomCollection, OutfitShowcaseServer, SkyDeckServer, ShowroomGallery, ClosetClient).
- `MapBackups.pre_ThemeUploads_16Nov` (the old Guest looks booth, floor-19 bays and pads before 30, the 4 clothing racks).

#### Themes (Config.Styles, each with a Key)
- **6 themes, 5 MM looks each, every outfit in one theme only:**

  | Theme | Looks |
  |---|---|
  | emo | Midnight, Emo, Techwear, Neon Star, Stage Night |
  | soft | Soft Pink, Kawaii, Sakura, **Coquette Bow**, **Pink Set** |
  | y2k | Y2K, Baddie, Pink Galaxy, Ice Galaxy, **Red Y2K** |
  | street | Street, Varsity, Sporty, Racer Club, Frost |
  | preppy | Preppy, Denim, **School Classic**, **Black Blazer**, **White Sweater** |
  | grunge | Grunge, Urban Camo, **Flannel**, **Red Hoodie** (Korblox), **Pink Grunge** |

- The 9 new looks (outfits 22–30) are past-week bestselling classic catalog pieces with no brand copies (same method as [[2026-11-16 Drip looks from the catalog - picks]]). **30 outfits in total.**
- **The "Guest looks" theme is gone.** `Config.StyleOutfits` returns the theme's MM looks, then the uploads that picked that theme (newest first). Uploads carry `Style` (key) and `AddedAt`.

#### Uploads (GuestLooksServer + the publish card)
- **Card:** name your look, then pick a **theme** (6 chips in the theme colours). It shows "N of 5 uploads left today" or "Outfit Creator · unlimited uploads", and scales to fit phones.
- **Limits:**
  - **5 uploads per UTC day** for visitors, shared across servers (DataStore `MMGuestDaily_v1`, key `u<userId>`).
  - **Unlimited** for the admin roles "Outfit Creator" and "Admin" (`MMStaffRole`; the owner is Admin).
  - A 20 s spam guard for everyone.
  - The old "2 looks per player" cap is gone. Each theme keeps its newest **40** uploads.
- **Server:** checks the theme key, the classic-only pieces and the name filter as before. A new "Quota" action returns uploads left.
- **Tested in Studio Play:**
  - No theme → "Pick a theme".
  - An upload into Grunge appears on the Grunge page right after the 5 MM looks.
  - The quota goes 5 → 4.
  - A second upload within 20 s is refused.
  - The "Outfit Creator" role shows unlimited.

#### Where uploads show
- **Theme pages:** inside their theme.
- **Rooftop podiums:** each theme's podium ranks MM looks and uploads together by most worn.
- **New uploads podium:** the 7th rooftop podium (was "Guest looks") shows the **3 newest uploads** from any theme. Its Browse prompt opens all themes. When empty it shows silhouettes and "BE ONE OF THE FIRST 3 UP HERE".
- **Penthouse rack:** still shows the 4 newest.
- **Spawn floor:** shows the 30 MM outfits only. Uploads don't need spots, so the catalog can keep growing.

#### Sort on every theme page
- **POPULAR · NEWEST · MOST EXPENSIVE · CHEAPEST** chips above the looks. The last choice is remembered while playing.
- **Data:**
  - Popular = worn count.
  - Newest = upload time, or the MM outfit's Added date.
  - Price = new server action "Prices": the R$ total of an outfit's buyable pieces. Body parts never count; item info is cached.
  - Ties keep the theme's own order.
- **Tested:** Soft & Cute by price came out 77 / 77 / 77 / 75 / 65, and reversed for Cheapest.
- Phone cards now clear the 16 px edge fade.

#### Spawn floor: 30 roomy spots
- Stage 3, wings 12 inner + 10 outer (~7 studs apart), and 5 in the middle where the clothing racks stood (the racks are in the backup).
- All 30 outfits stand on the spawn floor. Nothing blocks a pad.

#### Also fixed
- ClosetClient connected the Sky Deck podium handler **inside** `schedule()`, so it was re-connected on every closet refresh and one tap fired several times. Moved out.

![[Screenshots/2026-11-16 publish card theme picker PC.jpg]]
![[Screenshots/2026-11-16 publish card phone.jpg]]
![[Screenshots/2026-11-16 theme page sort phone.jpg]]
