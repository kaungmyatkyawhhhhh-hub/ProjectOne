---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 Roblox Playbook Research notes - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-09 Trend re-edit speed lessons (MM Blox Shop ad)

### Trend re-edit: speed lessons (MM Blox Shop color-wheel ad, 9 Nov 2026)

Final file: `Downloads\MM Blox Shop - avatar glow up ad (3x4 2K).mp4` (1440x1920, 16 s). Owner: "these are good" but took ~5 h. Skill `roblox-game-video-pipeline` updated with these rules.

#### What wasted time
- Spec discovered by re-rendering: 16:9 box → full 9:16 → wider with bars → 3:4 full-bleed with text inside. Settle aspect + "text on the video" + local language + 2K in the first reply.
- `--concurrency=4` crashed silently → an OLD file was sent. Always `--concurrency=2`, check duration/mtime, look at frames from the final file.
- Parallel `remotion still` runs clash.
- Interrupted cleanup left a truncated clean.mp4 (8 s of 16 s).
- Wrong text style twice (Lilita, then Cinzel, then a 3D extrusion). Study the creator's lettering close-up first: it was a Didone serif (Playfair Display 700), scene-tinted, screen blend, soft glow, raindrop speckles.
- Extra captions/header/CTA over the trend = "slop". One word per shot.

#### Fixed order
clean source (OpenCV inpaint) → AI upscale (Real-ESRGAN animevideov3, 960w x4 → 2880, ~50 min on 2 CPUs; run on the RTX 4060 if possible) → layout → one preview sheet → one final render → loudnorm -14.

#### Defaults for Myanmar shop ads
Full-bleed, text on the video with soft shading, Myanmar flag + shop name top, headline in Burmese, price in ကျပ် + KPay/WavePay bottom (kept above TikTok's caption zone), intro/outro reuse the trend's own card footage.

## 2026-11-16 Lighting check - MM Outfit Catalog

### Lighting check: MM Outfit Catalog (after Codex's edits)

- **Date:** 2026-11-16
- **Place:** "MM Outfit Catalog" (placeId 76354528618741)
- **Skill:** roblox-game-lighting
- **Related:** [[2026-11-14 PLAYBOOK - TikTok-style outfit viewer system]]

Codex rebuilt the place on 14–16 Nov: After Hours tower, penthouse gallery, catalog admin, wardrobe and rain. It also retuned the lighting. Claude changed **nothing** in Edit this time; this is a verify-only pass.

#### Current look (Edit snapshot, set by Codex)
- **Lighting:** Realistic, Brightness 2, Ambient (145,132,147), OutdoorAmbient (116,127,157), ClockTime 19.2 (dusk), Latitude 25, ShadowSoftness 0.42, EnvDiffuse 0.6, EnvSpecular 0.28, Exposure +0.18
- **Atmosphere:** Density 0.24, Offset 0, Color (194,201,228), Decay (150,95,110), Haze 0.75
- **Bloom:** 0.14 / 28 / 1.65
- **SunRays:** off
- **Showcase_ColorCorrection:** Brightness 0.015, Contrast 0.07, Saturation −0.06, Tint (255,247,247)
- **Lights and Neon:** 223 lights (0 casting shadows), 3,168 Neon parts. Snapshot risks: none.
- **Scripts that touch Lighting:** only `OutfitViewer`.

#### Results
| Check | PC | Phone (Galaxy A06) |
|---|---|---|
| Penthouse lobby | warm dusk interior, readable, outfits lit | **too dark**: near-black floor, dim outfits |
| Viewer: clothes true colour | yes | yes |
| Viewer turns off grade/bloom/sunrays/haze, neutral ambient | yes | yes |
| Close restores everything | yes (values, effects, camera, walk speed) | yes |

![[2026-11-16 MM Outfit Catalog - mm_lobby_pc.jpg]]
![[2026-11-16 MM Outfit Catalog - mm_lobby_phone.jpg]]

#### Findings
- **Phone darkness isn't Ambient.** A live preview at Ambient (170,158,172) barely changed the phone view. Likely cause: phone quality drops many of the 223 local lights, so the light pools never land. Fix options, needing the owner's OK because it's Codex's design:
  - fewer, stronger lights over the gallery and walkways;
  - lighter floor and wall base colours;
  - a few big soft lights in place of many small ones.
- **LightingStyle can't be written by game scripts** (capability PluginOrOpenCloud). The viewer must not try; doing so stranded players on a black screen. The viewer now pcall-wraps every lighting write. Under Codex's Realistic setup the viewer still shows true colours.
- **UI bugs in Codex's viewer additions** (not lighting):
  - the "Outfit actions" / "Wishlist" buttons cover the outfit title on PC and phone;
  - "Preview only" is clipped in the narrow phone cards;
  - in the phone lobby, the Outfit ID panel overlaps the Avatar / Wishlist / Codes buttons.

#### Not done
- Technology (Future/ShadowMap): not readable from the plugin, so not checked.
- No real-phone test.
- Backup from the old Place1 session: `ServerStorage.LightingBackups` has 1 entry (it holds that place's pre-golden-hour look).

## 2026-11-29 Research - EKXU settings menu TikTok (+1 Hammer power)

### EKXU: "No way this took 5 min" settings menu TikTok (watched 29 Nov)

Link: https://www.tiktok.com/@ekxu2/video/7710675507129404705 (short link https://vt.tiktok.com/ZSsfHSS51/). Downloaded with yt-dlp; frames + Whisper (English, 0.92).
Frames: `refs_ekxu2_settings/` (hook 0-3 s, sheet 0-15 s, slider close-up 10 s).

#### Stats (info.json, 29 Nov)
- Posted 21 Nov 2026, **18 s**, 1080x1920, "original sound" (his own voice).
- **52.4k views, 3,855 likes (7.4%), 2,537 saves (4.8%), 609 shares, 107 comments.**
- Caption: "Name: +1 Hammer power #robloxstudio #roblox #developer #latenightworkersstudio #claude".
- Saves are very high for 18 s: devs bookmark UI they want to copy.

#### What it is
A phone filming his PC monitor, at an angle, while he clicks through his game's (+1 Hammer power, a Pet Fuse/Power simulator) **new Settings menu** in Roblox Studio. **One take, no cuts** (scene detect found 0).

#### Beats
| Time | What |
|---|---|
| 0.0-0.5 | Game view (Trophy 12.11T, Power, Pet Fuse, leaderboards). Text on top the whole video: **"No way this took 5 min"**. |
| 0.5-1.5 | Settings opens with a pop/slide-in animation. |
| 1.5-9 | Toggles flip ON/OFF (green pill vs pink "OFF"), with a small effect on each switch. Frosty blue Christmas background with snowflakes, a gift icon bottom-left. |
| 9-12 | Phone moves in close: he drags the Music slider, and **music-note particles pop off the handle** while the % counts (4% → 32% → 78%). |
| 12-17 | Pulls back, the menu closes back to the game, then reopens. |
| 0-19 voice | "What's up guys, I just upgraded my settings menu ... frost background ... effects when you turn something off and on ... the way you drag it you see the sound thingies ... what do you guys think ... if you want to learn how to make UIs like this ... discord link in bio ... I'm gonna teach you." |

**Rows:** All Sounds, Sound Effects (slider + %), Music (slider + %), Performance Mode, Screen Shake, Show Pets, Title Animation, Speed (slider).
**Look:** chunky cartoon font with outline, cyan panel with a light-blue border, dark-blue row bars, green/pink pill toggles, red X, gear icon in the title.

#### Why it works
1. **Hook = a bold claim** ("No way this took 5 min"). It is slightly unbelievable, so people watch to judge it and comment "5 min??" (comment bait).
2. **Raw phone-at-monitor footage** reads as real dev work, not an ad. It's the "dev log" style in #robloxstudio.
3. **A small, satisfying detail as the payoff**: the music notes on the slider at 9-12 s, shown in a close-up.
4. **Seasonal skin** (frost + snow + gift) on a menu everyone has, so it's timely.
5. **CTA = learn this + Discord** (he sells teaching / builds his community). "What do you think?" asks for comments.
6. **18 s, no cuts, loops cleanly** (opens back to the game) so rewatch time is high.

#### For our games
- **GYM ARC Christmas settings/UI:** give every toggle a switch effect, show particles on the slider handle (music notes / sparkles), and a frost Christmas panel background. Copy the *feel*, built with our own UI kit.
- **Dev-log TikToks for GYM ARC / City Legends:** phone filming the monitor, one take, under 20 s, a bold claim on top ("No way this took 5 min", "Roblox gave me this for free?"), and a close-up on the one satisfying detail at about 60% of the way through. Cheap to make, and the save rate shows devs and players share it.
- Hashtags that carried it: #robloxstudio #roblox #developer.

Not checked: the sound is measured and transcribed, not judged by ear; views are a snapshot from 29 Nov.
