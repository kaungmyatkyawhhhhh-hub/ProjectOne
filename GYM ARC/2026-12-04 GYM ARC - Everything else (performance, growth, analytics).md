---
date: 2026-12-04
tags: [gymarc, performance, errors, analytics, growth, marketing, ads, localization]
---
# GYM ARC: everything else (performance, errors, growth, analytics), 4 Dec

The "everything else" workstream, outside monetization, systems, Christmas and retention. Read-only: Studio (Edit, place 80031260599632) and Creator Hub (HEINHEIN1922, universe 10769199336, read 4 Dec). Nothing was changed. Data from [[Progress/2026-12-04 GYM ARC - Analytics snapshot (system audit)]] and [[2026-11-16 GYM ARC - Why the CCU fell (ads stopped, rec boost faded)]].

## 1. Performance (86% phone + tablet)
**Live, last 1 day (Creator Hub > Performance; live build V2376 from 1 Dec):**
| Metric | Value |
|---|---|
| Client frame rate, P10 (the slowest 10%) | **44 FPS** (phone and tablet lines ~30-50) |
| Client memory | 1.66 GB average, 27% of the device (tablet up to ~47% at night) |
| Crash rate | 0.41% (0 crashes in most half-hours; spikes are PC with few players) |
| Out-of-memory exits | ~0 (one phone line at 1 for half a day) |
| Client CPU | 7.1 ms average; spikes to 20-28 ms are **Scripts + Networking** |
| Session time | 6.9 min (down 29%) |
Verdict: performance is OK, not the main quit reason. The earlier FPS passes (27 Oct - 30 Nov: NpcCulling, WorldLod, LightArea, LowEnd, MuscleRig throttling, MegaLift, shadow pass) worked.

**Studio census (today's build, Workspace):** 46,239 objects, **28,240 parts** (7,677 MeshParts), 3,700 cast shadows, 2,081 Neon, 42 Glass, 713 lights (17 with shadows; GoldenEraGym 107, StarterGym 78, GemMine 54), 407 SurfaceGuis (**15 with no MaxDistance**: the Christmas yard signposts `Workspace.Gym.StarterGym.Xmas.Yard.Decor.Signpost.Label.SurfaceGui`), 23 BillboardGuis (all with a MaxDistance), 94 particle emitters, 24 Humanoids. Biggest: Town 16,144 parts, Gym 4,820, ProGym 2,701, PowerliftingGym 2,682, Backdrops 1,388.
- Streaming ON, MinRadius 64, TargetRadius 160, ModelStreamingMode Default.
- Lighting: GlobalShadows on; Bloom, SunRays, Atmosphere, ColorCorrection (LowEnd turns the heavy ones off on phones).
- Scripts: 124 client scripts. About 50 `RenderStepped` + 45 `Heartbeat` + 12 `BindToRenderStep` connections; most are gated (cutscenes, on-screen checks, distance). Always-on every frame: `GuiGuard` (walks every watched GUI each frame while a menu / cutscene is up), `NoHalfFadeClient`, `CameraFocusClient` (a raycast each frame, only with a Scriptable camera), `MuscleRig` (throttled), `MachineSignsClient`, `NpcLookClient`, `HotbarClient`, `SocialClient`, `TourClient`, `TutorialTapsClient`, `RunwayClient:321`, `AdventClient`, `CourtClient` (the court is hidden but its loop still runs), `PlateForgeClient`, `PlateForgeUI`, `AlterLookClient`, `SkateClient`.
- The 22 NPC `Animate` LocalScripts in Workspace never run (LocalScripts don't run in Workspace): harmless.

## 2. Error report (live V2376, last 1 day: 4,944 errors + warnings)
| Count / day | What | Status / fix |
|---|---|---|
| **1,069** | Server: "DataStore request was added to queue" | too many DataStore calls at once (saves, leaderboards, invites). Find the burst and space it out. **Claude, M** |
| **798** | Server: "ConfigService: Config value not found for key" | `LiveConfig` reads keys that don't exist in Creator Hub > Configs. Owner adds the keys (names in `Shared.LiveSwitches`), or Claude reads only keys that exist. **S** |
| 273 | Client: "Infinite yield possible on WaitForChild" | find the WaitForChild without a timeout. **Claude, S-M** |
| 199 / 123 / 137+33 | Failed to load PBR textures / meshes / sounds (ConnectFail, Timedout, no permission) | mostly network; the 14 "Requester does not have permission" sounds are real: re-upload or swap. **Claude, S** |
| 197 | Client: `[IntroCutscene]` "The Parent property of IntroBarbell is locked" | the barbell is destroyed, then re-parented to IntroSet. **Claude, S** (`Shared.VFX.IntroCutscene`, makeBarbell use) |
| 90 | Server: `[PosingCompService]` "show failed: player is not a valid member of Player" | a player left mid-show. **Claude, S** |
| 42 + 42 | "No ShakeMachine in Workspace", "Missing PosePrompt in Workspace.Town" | stale warnings, delete the warn or the check. **S** |
| 34 / 31 | "Stroke is not a valid member of Frame Glow", "Image is not a valid member of ... AlterReady ... Overlay" | not found in today's code: probably already fixed in the unpublished build. Re-check after publish. |
| 28 | Remote event discarded (no OnClientEvent) | a server fires a remote no client listens to. **S** |
| 10 | "The player cannot be prompted" (notifications) | call `CanPromptOptIn` first. **S** |
After the Sat publish: read Error report with "New errors since" = the new version.

## 3. Analytics gaps
1. **The new offer cards are NOT logged (bug).** `ServerScriptService.Server.Analytics` only logs offer names in its `OFFERS` list. Missing: `AutoRepTrialEnd`, `AfterSpurt2x`, `TitanMaxOutFail`, `TitanLiftOff`, `PremiumPack`, `StarterSticky` / `VipSticky` (StarterPackClient), maybe `StaminaOut`. Today's monetization cards would show 0 on the dashboard. **Claude, S: add them to OFFERS before the publish.**
2. MaxOut / LiftOff / Crew_Joined: in code (`MaxOutService:105, 145`, `CrewService:164`); they appear on the dashboard only after the publish.
3. No FPS-by-area event: the Performance page gives FPS per device, not per gym. Optional `Perf_LowFps` (once a session, value = FPS, field = gym / area) to see which gym lags on phones. **Claude, S**
4. Onboarding funnel steps 5, 6, 9, 10, 12 show "no name" on the dashboard although `FUNNEL` names them: probably the names Roblox kept from the first version. Nothing to fix in code; read the step numbers against the list in `Analytics` lines 23-39 (5 stamina low, 9 opened Stats, 12 skate tip).
5. No event for the clippable moment being SEEN by others (the fall in front of other players): `MaxOut` field 3 already says liftoff / normal; enough for now.

## 4. Bugs and polish still open (from 3-4 Dec notes)
- Not tested: a real phone, 2 players (others seeing the MAX OUT fall / pop), a real controller.
- Seen, not fixed (3 Dec): Coach Dex stands inside the player at the pull-up bar; big ornaments hang in front of the camera at the pull-up bar; the GROWTH SPURT card blinks behind the muscle picker; a pine trunk in the Strongman Yard gateway (no collision); 6 trainers crowd round you at spawn (partly fixed by the camera fade).
- 15 Christmas signpost SurfaceGuis have no MaxDistance (draw from any distance).
- The court is hidden but `CourtClient` still runs two per-frame loops.

## 5. Growth and marketing (the real lever: revenue = players)
Facts: ads brought 43% of new players in Oct-Nov, but **ad players' D7 is 0.23% vs Home 1.97% (~9x worse)** and their 7-day playtime 6.8 vs 18.9 min. Every 50-100 CCU stretch was an ad burst. Thumbnails: qPTR 1.30% (best 1.28%; target 4-7% CTR, Tap). Like ratio 68%. Creator Rewards fell from ~2,000 to ~100 Robux/day with the active users.

**Game page today (read 4 Dec):** title "[🏅] GYM ARC"; description line 1 "Lift to grow taller, from 4 feet to 7 feet, and enter the Hall of Fame!"; codes RELEASE, GYMARC, STRONGMAN, HALLOFFAME; social links: YouTube + Discord (2 of 3 slots); private servers 100 R$ / month; server size 12; genre Simulation > Incremental Simulator. **No game-page video, no Christmas wording, no translated name / description.**

Plan, in order:
1. **Publish Sat 15:00 UTC first** (the retention fixes); no ads before.
2. **Game-page video (≤30 s, real gameplay):** tiny -> pump -> Growth Spurt -> a **failed MAX OUT throw-off** -> LIFT-OFF podium -> snow gym. Skill: roblox-game-video-pipeline. The video goes up BEFORE any ad (Tap: a page with a video turned ~half the clicks into plays).
3. **Christmas page refresh at publish:** title "[🎄] GYM ARC" (the icon in brackets only, never rename the name), line 1 "🎄 CHRISTMAS! Lift to grow from tiny to a 7-foot giant!", a code `XMAS` (only if the Christmas build has it), a Christmas icon + 2 Christmas thumbnails next to the gold-burst winner.
4. **Thumbnails:** make ~20 (not 100: simple), 5 at a time in Thumbnail Personalization, 7 days each, keep anything ≥2% qPTR. Every one shows ONE moment: tiny vs giant, the fail fall, the podium.
5. **Ads, only after 3-5 days of the new build's D1:** one campaign, objective Plays, New Players, ages 9-17, US + UK + CA + PH first (English), $30-50/day, 3 days, then kill creatives under 1.2% CTR. Judge on cost per play AND D1 of ad players. Bursts (Fri-Sun) not always-on: each burst lifts Home recommendations after it ends. Stop if ad D7 stays under 0.5%.
6. **Clippable moment:** the failed MAX OUT. Post 3 short TikTok/Shorts clips of it before the ads (skill roblox-organic-marketing for creators; pay 1-2 small Roblox recommendation creators instead of a second ad week).
7. **Discovery levers (what Roblox ranks on):** first-play bounce (37% gone in 3 min), D1 (7% vs a 9-16% band), playtime (9 min/day), co-play (0.03 days). Co-play is the cheapest to move: the invite canes + friend boost already exist; make the invite button visible in the first 10 minutes (Christmas workstream owns the canes).
8. **Group:** one Group announcement on publish day + an Update Announcement (60 chars, the only one that reaches under-13s): "🎄 CHRISTMAS: snow gym, Frost Titan, MAX OUT!".
9. **Third social link:** a TikTok (or Roblox group) link in the free 3rd slot.

## 6. Localization
- Players: US 31.8%, Russia 6.1%, Brazil 6.1%, Indonesia 5.0%. Languages: English 58.1%, **Spanish 8.1%, Russian 8.0%, Portuguese 6.3%, Indonesian 4.6%** (= 27% non-English).
- Today: no game LocalizationTable; in-game text uses Roblox auto-translation. That is enough for now (simple).
- **Do (owner, 20 min):** Creator Hub > Localization: manual name + description in Spanish, Russian, Portuguese (BR), Indonesian. Text for each from ChatGPT; keep "GYM ARC" untranslated.
- Ages: 9-12 18.3%, 13-15 12.5%, not checked 38.9%: the "for 9-year-olds" rule stays.

## RANKED LIST
| # | What | Effect | Effort | Where | Who |
|---|---|---|---|---|---|
| 1 | Add the new offer names to Analytics `OFFERS` | without it, today's cards can't be judged | S | `ServerScriptService.Server.Analytics` line 236 | Claude |
| 2 | Game-page video (fail-fall clip) | ~2x plays per ad click (Tap) | M | Creator Hub > Places > video | Claude edits, owner uploads |
| 3 | Christmas page refresh (title emoji, line 1, icon, 2 thumbs) | CTR during the season | S | Creator Hub > Game details / Thumbnails | owner (Claude makes art + text) |
| 4 | Fix the DataStore queue burst | 1,069 warnings/day; dropped saves = lost progress | M | DataStore calls (PlayerData, leaderboards, FriendService invites) | Claude |
| 5 | Fix IntroBarbell re-parent | 197 errors/day in the first 15 s | S | `Shared.VFX.IntroCutscene` | Claude |
| 6 | Create the missing Config keys (or stop reading them) | 798 warnings/day | S | Creator Hub > Configs / `LiveConfig` | owner or Claude |
| 7 | Translated name + description (es, ru, pt-BR, id) | 27% of players read another language | S | Creator Hub > Localization | owner |
| 8 | Thumbnail test round (5 at a time, 7 days) | qPTR 1.3% -> target 2%+ | M | Thumbnail Personalization | owner (Claude makes art) |
| 9 | Ads burst after 3-5 days of good D1 | new players x2 = ~2x revenue (sim) | M | Ads Manager | owner |
| 10 | PosingCompService left-player guard | 90 warnings/day | S | `PosingCompService` show | Claude |
| 11 | MaxDistance on 15 Xmas signposts; stop `CourtClient` loops while the court is hidden | small FPS gain on phones | S | Xmas.Yard.Decor, `CourtClient` | Claude |
| 12 | Fix Coach Dex inside the player + ornaments in the camera at the pull-up bar | first-minute look | S | NPC position, Xmas decor | Claude |
| 13 | Infinite-yield WaitForChild + discarded remote + notification CanPromptOptIn | 311 errors/day | S | grep the names | Claude |
| 14 | `Perf_LowFps` event by area | tells which gym lags on phones | S | client -> Analytics.Event | Claude |
| 15 | Phone + 2-player test of the MAX OUT fall | the clip must work for viewers | S | Studio device emulator, 2-player test | Claude |
| 16 | 3 TikTok/Shorts clips + 1-2 paid small creators | cheap new players, better than ad players | M | TikTok | owner |
| 17 | Group announcement + Update Announcement on publish | brings back lapsed players | S | Group / Creator Hub > Updates | owner |
| 18 | 3rd social link (TikTok) | small | S | Social links | owner |

## TOP 10 for Claude (safe before Sat 15:00 UTC; each small, no new systems)
1. Add `AutoRepTrialEnd`, `AfterSpurt2x`, `TitanMaxOutFail`, `TitanLiftOff`, `PremiumPack`, the `*Sticky` names to `Analytics.OFFERS`.
2. IntroCutscene: don't re-parent a destroyed IntroBarbell (197/day).
3. PosingCompService: skip a player who left (90/day).
4. LiveConfig: read only keys that exist / no warning for a missing key (798/day) (or the owner adds them).
5. Find the DataStore queue burst and space it (1,069/day) — only if the fix is a timing change; otherwise after launch.
6. Remove the stale "No ShakeMachine" / "Missing PosePrompt" warnings; `CanPromptOptIn` before the notification prompt; give the discarded remote a listener.
7. MaxDistance on the 15 Christmas signpost SurfaceGuis; `CourtClient` loops off while the court is hidden.
8. Coach Dex out of the player at the pull-up bar; move the ornaments out of the camera there.
9. Phone-size + 2-player Play test of the MAX OUT fail (others see the fall and the pop); fix what breaks.
10. Cut the ≤30 s game-page video from Studio captures (skill roblox-game-video-pipeline), ready for the owner to upload.

## TOP 10 for the owner (marketing / ads / page)
1. Publish Sat 15:00 UTC; no ads before.
2. Upload the game-page video (Creator Hub > Places > Media).
3. Christmas page: title "[🎄] GYM ARC", line 1 "🎄 CHRISTMAS! Lift to grow from tiny to a 7-foot giant!", Christmas icon.
4. Thumbnails: 2 Christmas + the gold-burst winner + 2 new (tiny-vs-giant, fail fall) in Personalization; judge after 7 days.
5. Localization: name + description in Spanish, Russian, Portuguese (BR), Indonesian.
6. Group announcement + Update Announcement on publish day.
7. 3 short clips of the failed MAX OUT on TikTok/Shorts before any ad.
8. After 3-5 days, if D1 ≥ 9%: one ads burst (Plays, New Players, 9-17, US/UK/CA/PH, $30-50/day, Fri-Sun); kill creatives < 1.2% CTR; stop if ad D7 < 0.5%.
9. Pay 1-2 small Roblox game-recommendation creators instead of a second ad week.
10. 1 week after publish: read Error report ("new errors since" the new version), Performance (P10 FPS on phone), Progression GS2-4, offer tap rates; send Claude the numbers.
