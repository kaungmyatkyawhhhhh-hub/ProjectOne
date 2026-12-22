---
tags: [log, merged]
created: 2026-12-23
---
# 2026-10 GYM ARC Prompts - merged log

Short notes from 2026-10 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-10-23 GYM ARC Prompt - Biceps growth at high levels

> status: in progress

### Biceps growth at high levels

Back to [[00 GYM ARC Home|GYM ARC Home]]

```text
Biceps look weird when trained a lot (owner screenshot: huge bulging blob sticking out of the upper arm, overlapping the forearm/chest, stretched skin texture). Fix how the biceps grow at high levels:
1. Find the cause and report it in 3 lines: the bicep mesh's scale at high EXP vs the upper arm, which axes it scales on, and where its pivot is.
2. Grow it like a real arm: the bicep gets THICKER (front bulge + width) but not longer than the upper arm. Scale around the upper arm's centre line, so it stays on the arm and never floats out sideways.
3. Cap it: the bicep can never be more than ~1.35x the upper arm's own thickness, and never bigger than the shoulder/deltoid next to it. After the cap, extra bicep EXP grows the whole arm a little (bicep + tricep + forearm together), not just the bicep.
4. At the high stages, use the mass monster stage mesh for the arm (prompt 15 meshes) instead of scaling the small bicep mesh up, so the shape and texture stay clean.
5. Texture: keep the skin/muscle texture from stretching (adjust the texture scale with the mesh, or use the stage mesh's own UVs).
6. Check every arm pose: idle, curls, front double biceps, the posing show, the REP animation. No clipping into the forearm or chest.
```

## 2026-10-27 GYM ARC Prompt - 67 Optimization pass

> status: in progress

### 67 Optimization pass

Back to [[00 GYM ARC Home|GYM ARC Home]]

```text
Optimization pass (owner, 27 Oct). Live numbers: players' FPS 31 (down 10%), server memory 543 MB (up 218%). Known: ~24,000 parts, 421 lights, 681 SurfaceGuis, StreamingTargetRadius 256. Goal: smooth on phones WITHOUT making the game look worse. Follow CLAUDE.md Speed rules. Never undo the owner's manual Studio changes. Back up before big changes; File > Save to Roblox after each step (Studio is the only copy).

STEP 0: MEASURE FIRST (write the numbers in the note; repeat at the end)
- Phone emulator (667x375, graphics quality 1-3) + desktop, in 4 spots: Starter Gym, town plaza, Pro Gym (city view), Powerlifting Gym/Strongman Yard. For each: FPS, client memory (Dev Console > Memory: total + Graphics/Physics/Script/Sounds/Instances), Instance count, Render/Physics ms in the MicroProfiler.
- Server: memory and heartbeat with 1 player and with 4 test players, then a 30-60 min soak test (bots/test players training) to see if memory keeps climbing (a leak) or stays flat.
- List the 10 biggest costs you find, then fix them in this order (biggest win first).

STEP 1: STREAMING (biggest win)
- StreamingTargetRadius 256 -> 160 (try 128 too; pick the lowest that doesn't show pop-in on the main paths). Keep StreamingMinRadius small. ModelStreamingMode: big buildings Atomic so they appear whole; nothing Persistent unless it must be (list any).
- Make sure gyms, the city backdrop, the yard and the Pump Shop interior only load when near (already partly done; check all).

STEP 2: LIGHTS AND SURFACE GUIS
- 421 lights: every decorative light Shadows = false; lights inside closed buildings disabled when the player is outside (client-side by zone); a cap of ~40 active lights near the camera on low graphics (turn off the farthest ones, fade in/out). Neon parts instead of lights where a glow is enough.
- 681 SurfaceGuis: set MaxDistance on all of them (signs ~60-80 studs, small labels ~30); static signs that never change -> Decals/textures; disable SurfaceGuis in zones the player isn't in.

STEP 3: PARTS AND PHYSICS
- Every prop/decoration: Anchored, CanCollide false, CanTouch false, CanQuery false (unless it needs a prompt/raycast), CastShadow false for small props.
- Mesh props: CollisionFidelity Box (or Hull), RenderFidelity Automatic.
- Merge static decorations made of many parts into single meshes (like the city/plants/tubs done in Blender): list the 10 biggest part-count models and convert the worst ones (owner imports the files).
- No unanchored parts anywhere except things that must move (list them).

STEP 4: CHARACTERS (muscles, trainers, NPCs)
- Other players' muscles: far players (>60 studs) use the stage meshes, very far (>150) a simple body; update their muscle sizes at most every 0.5 s, only when changed.
- Trainers following players: update position at a low rate when far, hide others' trainers beyond ~80 studs (there's already a setting to hide them).
- NPC gym-goers: culled when far (check it works), animations paused off-screen.
- Auras/particles: other players' auras LOD (already exists: check), hard cap on total particles per client on low graphics, pause emitters off-screen.

STEP 5: SCRIPTS AND MEMORY
- Search for RenderStepped/Heartbeat/while-true loops that update UI or values every frame: throttle to only-when-changed or 5-10x a second.
- Anything created per rep (sounds, number popups, effects): pooled or destroyed with Debris; check nothing piles up after 500 reps.
- RemoteEvents fired every rep: batch/throttle; never send data the client doesn't show.
- Server: check every per-player table is cleaned on PlayerRemoving (the 26 Oct fixes) and nothing grows forever (caches capped). Re-run the soak test: memory must stay flat.

STEP 6: QUALITY LEVELS
- A "Graphics: Auto / Low / High" setting (Auto by device + FPS). Low = fewer lights, no shadows, fewer particles, smaller stream radius, no far city detail. Default Auto. Never change how the game plays, only how much it draws.

TARGETS: 45+ FPS on the phone emulator at quality 1-3 in all 4 spots (60 on desktop), client memory well under 1 GB on phones, server memory flat in the soak test, no visible pop-in on the main paths.
REPORT: before/after table for every spot and the server, what changed, and anything you need from me (Blender imports, settings). Progress note + update "GYM ARC - Performance" in the vault.
```

## 2026-10-29 GYM ARC Prompt - 100 Sound, music and VFX polish

> status: todo (9 Jan; Audio API migration here, not in December)

### 100 Sound, music and VFX polish

Back to [[00 GYM ARC Home|GYM ARC Home]] · Decisions: [[2026-10-29 GYM ARC Every decision - the whole game]] (sections 12-14) · Craft rules: [[Roblox Playbook - Game craft deep dive]] (sound + VFX sections)

```text
GYM ARC: sound, music and VFX polish. Follow CLAUDE.md and the Playbook craft guide (search the sound and VFX sections). Only the GYM ARC Studio. Licensed library audio only (no lyrics, no copyrighted music). Never undo my manual Studio changes. Ask before swapping any sound I picked myself.

MUSIC
1) Per zone 1-3 energetic, kid-friendly gym loops (not hard tekk), LoopRegion past the intro, 1-2 s crossfades, never restart on respawn. Give me a short list of candidate tracks per zone to listen to before switching.
2) Moment stingers: Growth Spurt, alter, Hall of Fame, champion beaten, gym unlock, launch countdown; music ducks -4 to -6 dB (50-100 ms attack, 0.5-1.5 s release) during them.
3) Mixer: move to the Audio API buses (Music 0.4, SFX 1.0, UI 0.8, Ambience 0.3 + a compressor) step by step; Settings sliders drive the buses; mobile loudness about -16 LUFS.
SFX
4) UI family in the music's key: tap, open/close whoosh, two-note confirm, soft error thud (never a buzzer), toggle on/off; no hover sounds on mobile.
5) Coins: pentatonic combo pitch steps + one "cash roll" for big payouts; 40-60 ms retrigger limit; pooled players.
6) Wire the picked-but-unused sounds (skate roll/grind, door slide, store purchase, mirror) and list the weak picks (CrowdOoh, RivalLose, DoorSlide, SkateGrind) with 2-3 alternatives each for me.
7) Roll reveals follow the rarity ladder (pop → chime → arpeggio → whoosh + duck → silence then a big stinger).
VFX
8) Audit on phone size: particles alive in the busiest scenes (posing show, Strongman Showdown, Hall of Fame ceremony, 8 players with auras and feats). Budget ~300 on screen, 100/s per emitter on mobile, one Highlight at a time, no white flashes faster than 3/s, everything calm with Reduced Motion. Fix anything over budget (shrink size before cutting count). Add a "Screen shake" toggle in Settings if it's missing.
TEST: before/after FPS numbers, a 1-minute screen recording list of every new sound, no console errors. Progress note + Music and Sounds note.
```

## 2026-10-29 GYM ARC Prompt - 103 Fixed coin values

> status: todo (14 Nov, with 91)

### 103 Fixed coin values (no more "minutes of coins")

Back to [[00 GYM ARC Home|GYM ARC Home]] · Table: [[2026-10-29 GYM ARC Prices - every coin and Robux item]] (section "FIXED coin values")

```text
GYM ARC: every coin price and reward becomes ONE FIXED NUMBER that never changes with the player's stage (owner: scaling numbers confuse players). Follow CLAUDE.md and the Playbook rules. Only the GYM ARC Studio. Read Config/Economy (Economy.Minutes, Rewards), Config/PumpShop, Config/Trainers (roll price), Config/Monetization (coin packs), Config/Genetics/DNA (weekly price rise) first. Never undo my manual Studio changes. Nobody loses coins or items.

1) Replace every "minutes of coins at your stage" price and reward with the fixed numbers in the table (trainer roll 150, snacks 150/500/1,500, Coach Dex boosts, gear 750/4,000/25,000/70,000/200,000, DNA token 25,000 flat with the weekly rise removed, login 100-1,500, daily quests 300/1,000, shows by division, showdown, arm wrestling, legends 500, spotting 50 (RE-RACK STAYS AS IT IS: the owner's 27 Oct formula 5 + 1 per LVL up to LVL 400 is already a fixed number per level, don't change it), spurt milestones, group gift 1,000). Coin packs are done in prompt 95 (2,000 / 9,000 / 25,000).
1b) ALSO FIXED: code rewards that use `minutes` (Config/Codes) and Playtime Gifts (Config/Playtime) become fixed coin numbers too (pick numbers that match today's value at Spurt 3 and show me).
2) EARNING still grows: rep coins by weight tier, gym bonuses, (prompt 96) +5% per alter, +10% per star. Offline coins show as one number.
3) Show me a before/after table at Spurt 0, Spurt 3, 6'0" and Alter 8 (how many minutes each price takes) so we can spot anything too cheap/expensive, then wait for my OK before publishing.
4) Remove Economy.Minutes-based scaling code paths only after nothing uses them; keep the old helper if something still needs it.
TEST: tests/pacing coins, a fresh save and an alter save buy/earn each item once, numbers match the table everywhere (shop, Coach Dex, Agency, popups, notes). Progress note + Economy note.
```

## 2026-10-29 GYM ARC Prompt - 104 Remove extra features

> status: todo (7 Nov, with 106 and 108)

### 104 Remove extra features

Back to [[00 GYM ARC Home|GYM ARC Home]] · Cut list: [[2026-10-29 GYM ARC Every decision - the whole game]] (section 21b)

```text
GYM ARC: remove features the game doesn't need (owner: "the game has too many features"). Follow CLAUDE.md. Only the GYM ARC Studio. Never undo my manual Studio changes. Nothing a player OWNS is lost (titles, items, coins). Move removed models/scripts to ServerStorage._Removed_<name>_Nov (don't delete), so they can come back.

1) BASKETBALL COURT + court competitions: off (Config switch + court model to ServerStorage), no UI, guides, sounds, music, quests or titles that point to it. COURT KING owners keep the title.
2) RUSH HOUR (2x coins 3 min every 30 min): off, its pill and clock gone.
3) MEMBERSHIP CARD (Bronze-Diamond): off; show "Lifetime reps" as a plain stat on the profile instead.
4) STYLE > aura colours: stop selling (hide the rows); owners keep wearing theirs.
5) Check nothing else breaks: daily quests that mention removed things are swapped out, analytics events for removed features stop, no console errors.
6) List every removed thing and where it went in the progress note; update the feature notes (status: removed 7 Nov).
TEST: fresh save + an old save that used the court, owned a membership tier and aura colours. No errors, nothing owned lost. Phone screenshots of the HUD (fewer pills).
```

## 2026-10-29 GYM ARC Prompt - 92 Champion Ladder

> status: todo (12 Dec)

### 92 Champion Ladder ("become THAT person")

Back to [[00 GYM ARC Home|GYM ARC Home]] · Why: [[2026-10-29 GYM ARC Why players stop grinding - research]]

```text
GYM ARC: turn the rivals and legends into ONE visible Champion Ladder. Follow CLAUDE.md and the Playbook rules. Only the GYM ARC Studio. Read first: NPC Rivals, Legend NPCs, Arm Wrestling, Strongman Yard, Titles, Aura, Wardrobe and Gear, Hall of Fame. Reuse Benny, Coral, Dante and the 8 legends; keep their looks and lines. Never undo my manual Studio changes.

1) THE LADDER: ~12 champions in order, each bigger and stronger than the last (original characters, no real people). Use the existing ones first, add a few new ones for the top (Powerlifting / Strongman / alter era). Each has: name, height, a STRENGTH number (use the existing Strength leaderstat), a challenge (a lift, an arm wrestle, a showdown placing, a pose score), and where to find him.
2) THE BOARD: a big Champion Ladder board in the town plaza + a LADDER menu screen. Portraits in order, beaten ones ticked, the next one highlighted with "NEEDS 50,000 STRENGTH · you 31,400 (63%)", locked ones as silhouettes. The NEXT champion also shows on the Progression Road.
3) REWARDS THAT SHOW: beating a champion gives something VISIBLE: his signature aura or gear piece (small stat boost, auras and gear have stats, looks don't), or his pose, plus his spot ("#7 Dante → YOU") and a server message. Coins/title only as a bonus. The final champion leads to the Hall of Fame.
4) Old progress counts: players who already beat Benny/Coral/Dante or met legends get those steps ticked and the rewards.
5) Data in Config/Champions (one table), server decides everything, saved in player data.

TEST: fresh save and an advanced save, beat 2 champions with test hooks, rewards visible on the character, board + menu on phone size. Analytics: Champion_Beaten_<id> (progression event). Progress note + feature note.
```

## 2026-10-29 GYM ARC Prompt - 93 Strongman Feats, strength objects, server crown

> status: todo (19 Dec)

### 93 Strongman Feats, strength objects, server crown

Back to [[00 GYM ARC Home|GYM ARC Home]] · Why: [[2026-10-29 GYM ARC Abilities - research]], [[2026-10-29 GYM ARC Why players stop grinding - research]]

```text
GYM ARC: give strength a USE. Follow CLAUDE.md and the Playbook rules (phones, VFX caps, Reduced Motion, server checks). Only the GYM ARC Studio. Never undo my manual Studio changes.

1) STRONGMAN FEATS (gym-themed, never magic, NEVER damage or push other players, props only). BUILD THE FIRST 3 NOW (Power Jump at Spurt 2, Ground Stomp at Spurt 4, Iron Grip Throw at Spurt 5); make the system ready for the other 3 (Sprint Charge Alter 1, Hype Roar Alter 4, Flex Shockwave Alter 6) but only build them if time allows:
- Power Jump (legs, Growth Spurt 2): hold to charge a leap; height scales with legs.
- Ground Stomp (legs + core, Spurt 4): shockwave ring, props bounce; breaks "cracked" floors/crates.
- Iron Grip Throw (arms, Spurt 5): pick up and throw tagged props (barrels, tires, boulders).
- Sprint Charge (stamina/cardio, Alter 1): short speed burst with a trail.
- Flex Shockwave (posing, Alter 6): pose + gold aura ring (cosmetic, props only).
- Hype Roar (Alter 4): nearby friends get +10% gains for 60 s.
Phones: ONE ability button (last used) + a small wheel to switch. Cooldowns. VFX pooled and capped, off with Reduced Motion. Server checks every use (cooldown, distance, jump height, speed) so exploiters gain nothing. Never sold for Robux (colours/trails can be later). Each feat shows on the Progression Road.
2) STRENGTH OBJECTS: 4 big objects in town, visible from the start, each with a sign "NEEDS X STRENGTH" and your %: a boulder blocking a secret rooftop/hidden gym door (Power Jump or Throw), a cracked floor shortcut (Stomp), a truck to pull, a giant plaza atlas stone. Doing it = a big moment (camera, cheer, server message) + something permanent (door opens, name carved on a board). Reuse the Strongman stations' code.
2b) SECRET ROOFTOP GYM (Alter 7): a small rooftop with 4-6 machines and a view, reached with Power Jump; small gains bonus. Plan + ask me before building.
3) SERVER CROWN (opens at Spurt 6): the highest Strength in the server wears a crown + aura; "<name> is now the STRONGEST in this server!" when it changes (rate-limited). Shows on the player list.

TEST: each feat on PC + phone, 2-player test (no feat moves the other player), exploit checks, FPS with 8 players using feats. Analytics: Feat_Used_<id>, Object_Done_<id>, Crown_Taken. Progress note + feature notes.
```

## 2026-10-29 GYM ARC Prompt - 96 Alter mid-game fix

> status: todo (21 Nov with 105, after reading Gate 1; the measuring part goes with 88)

### 96 Alter phase fix (players quit at Alters 1-5 AND 8-9)

Back to [[00 GYM ARC Home|GYM ARC Home]] · Plan: [[2026-10-29 GYM ARC Every decision - the whole game]] (section "The Alter 8-9 wall")

```text
GYM ARC: players quit during Alters 1-5 and again at 8-9. Fix the whole alter phase. Follow CLAUDE.md and the Playbook rules. Only the GYM ARC Studio. Read first: Body Alters, Growth Spurts, Town and Gyms, the 2026-10-20 Gameplay plan (Golden Era Gym), the master plan note. Never undo my manual Studio changes. New content builds on old progress: nobody loses anything.

0) MEASURE FIRST: a step funnel (players who reached Growth Spurt 1-6 and Alter 1-15, once per player) + confirm every alter logs a progression event and a custom event with minutes played since the last alter. Report the real numbers (how many players reached each alter, median time per alter) from the dashboard if there's data.
1) SOMETHING EVERY ALTER (the Run Card pick from prompt 105 is the reward every alter gets; the table below adds the bigger unlocks): one Config table (the same unlock map as prompt 91) with one new thing per alter, exactly as the master plan's "Full feature list" (alters 1-15). Build the small ones now (Stone Titan aura + plaza statue at 9, Hall of Fame preview at 10, aura/gear nodes, champions slots); the Golden Era Gym is prompt 98, feats are prompt 93; the Champion Arena, skill tree, rush hour and Star Perks are cancelled. Build what's small now; for big builds (Golden Era Gym) make a plan + ask me before building.
2) HEIGHT EVERY ALTER (owner OK'd 29 Oct): +0.8" per alter instead of +4" per tier, same 7'0" at Alter 15 and 8'0" at the end. Every alter's transformation shows the inches gained.
3) FLAT GOALS INSIDE A TIER: alters in the same tier have the same goal, so the +15% bonus makes each one faster. Check with tests/pacing alters and report times per alter before/after.
4) ALWAYS A NEXT BIG THING: the alter card / Progression Road says "Golden Era Gym in 2 alters". Future You shows the next alter's skin on your body.
5) SMOOTH THE CURVE: Alter 1 should take about as long as the last Growth Spurt (~17-20 min with the usual boosts, check WITHOUT trainers too), then rise gently. No sudden slow-down after 6'0".
6) NEVER LOOK SMALLER + MASS MONSTER IS THE GOAL (owner OK'd 29 Oct; replaces the 27 Oct look rule):
- Today (Muscles.AlterLook): look is measured against the NEXT alter's goal; aesthetic at 1x, "Mass Monster" label 1.5x, full mass monster 2x. Players alter at 1x, so they never see the mass monster body, and after an alter (25% EXP kept + a higher goal) the body shrinks a lot (e.g. Pumped: alter at LV 218, then LV 104 against a goal of 389).
- New rule: the alter becomes READY when the body is a full MASS MONSTER for this alter (MonsterAt = 1x the alter goal; label "Mass Monster" a bit before, aesthetic around 0.6x). The card says "Become a MASS MONSTER, then TRANSFORM".
- After an alter the body never looks smaller than the best look you reached (a floor from the best physique) while the EXP numbers reset as now; the new skin + inches are the visible change. The body only grows again past that floor.
- Re-tune alter goals so the time per alter stays as in item 5 (the look change must not make alters longer). Show me before/after screenshots at Alter 1, 5, 9 (right before and right after altering) and the pacing table.
7) CALL IT GROWTH: at 6'0" a clear moment: "You're fully grown. Now TRANSFORM: 15 new bodies, each stronger and taller." HUD/cards can say "GROWTH SPURT 7: PUMPED BODY" style (ask me before renaming).
7b) COINS KEEP GROWING: coins per minute +5% for every alter and +10% per Hall of Fame star (this is EARNING speed only: prices and rewards are fixed numbers, see prompt 103).
8) Stone skins: check Clay/Sandstone/Granite/Marble look good on a max body (no fur look); suggest improvements, don't change textures without asking.

TEST: an advanced save at Alter 6-10, every unlock fires once, nothing lost, phone screenshots. Progress note + update Body Alters note.
```

## 2026-10-29 GYM ARC Prompt - 97 Boosts merged into 3

> status: todo (16 Jan, with 99)

### 97 Boosts merged into 3

Back to [[00 GYM ARC Home|GYM ARC Home]] · Plan: [[2026-10-29 GYM ARC Every decision - the whole game]] (Decisions)

```text
GYM ARC: simplify boosts for kids. Follow CLAUDE.md and the Playbook rules. Only the GYM ARC Studio. Read first: Boosts Inventory, Energy Shakes, Pump Shop, Economy and Daily Rewards, Monetization. Never undo my manual Studio changes.

1) Today there are many boost kinds (shakes, smoothie bar, coconut water, creatine, protein powder, supplements, pre-workout...). Make 3 kinds only: STAMINA (refill / faster recovery), GAINS (more EXP for a time), LUCK (better trainer rolls). Each has 3 strengths (small / big / mega) and one timer each on the HUD (max 3 timers).
2) Nobody loses anything: every owned item is converted to the new kind at equal or better value (show me the conversion table first). Anything bought with Robux converts to at least the same time/strength. Old names can stay as the item's look/flavour.
3) Shops, daily rewards, quests, codes and products that give old boosts now give the new ones (same value). Product IDs stay the same.
4) Inventory > Boosts shows the 3 kinds clearly with what each does in one short line.

TEST: an old save with every old boost type converts correctly, timers work, products still grant. Phone screenshots. Progress note + update the feature notes.
```

## 2026-10-29 GYM ARC Prompt - 98 Golden Era Gym

> status: todo (5 Dec; mockups from 21 Nov, ask the owner before building)

### 98 Golden Era Gym (opens at Alter 8)

Back to [[00 GYM ARC Home|GYM ARC Home]] · Why: players quit at Alters 8-9 ([[2026-10-29 GYM ARC Every decision - the whole game]]). Idea from [[2026-10-20 GYM ARC Gameplay plan]] (old-school 70s bodybuilding gym).

```text
GYM ARC: build the GOLDEN ERA GYM, the big reward at Alter 8. Follow CLAUDE.md, the Playbook rules and the modelling rules (rounded edges, natural details like human modellers, Blender where useful, phones first: draw calls, triangles, streaming). Only the GYM ARC Studio. Read first: Town and Gyms, Pro Gym expansion, Powerlifting Gym, Machines, Gym Lighting, Body Alters, the master plan. Never undo my manual Studio changes.

1) LOOK: an old-school 70s bodybuilding gym (original, no real gym names/brands/people): chrome machines, warm wood and red carpet, black-and-white photo frames of our OWN characters, a posing room with mirrors and spotlights, gold accents, warm lighting. Show me a mockup/plan screenshot first and wait for my OK before building it all.
2) WHERE: a new building in town (or a door off the Pro Gym), locked with the usual "UNLOCKS AT ALTER 8" sign + your % and the Unlock Guides toast; visible from outside before it opens.
3) GAMEPLAY: copies of the key machines with the heaviest tiers so far, +gains bonus (next step after Powerlifting), its own feature: the POSING ROOM (practice poses for bonus show score) and a "Golden Era" photo board where your peak physique gets a black-and-white frame.
4) THE MOMENT: at Alter 8 a short unlock scene (doors open, warm light), a guide with GO TO, and it shows on the Progression Road ("Golden Era Gym in 2 alters" from Alter 6).
4b) GEAR: Champion belt + wraps (gold) on sale for coins here (fixed prices: Elite 25,000, Champion 70,000); Elite belt + wraps on sale at the Powerlifting Gym at the same time. Owners keep theirs.
5) Performance: streaming, culling, LOD like the other gyms; check FPS on a phone-size test.
TEST: locked below Alter 8, opens at 8 (test hook), machines + bonus work, phone screenshots, FPS numbers. Progress note + Town and Gyms note.
```

## 2026-10-29 GYM ARC Prompt - 99 Economy and store pass

> status: todo (16 Jan, with 97)

### 99 Economy and store pass

Back to [[00 GYM ARC Home|GYM ARC Home]] · Decisions: [[2026-10-29 GYM ARC Every decision - the whole game]] (sections 4-7, 20) · Review: [[2026-10-29 GYM ARC Systems review - training, economy, money, trainers]]

```text
GYM ARC: economy and store pass. Follow CLAUDE.md and the Playbook rules (fair monetization, kids, no fake timers, odds). Only the GYM ARC Studio. Read the decisions note sections 4-7 and 20 first. Never undo my manual Studio changes. Nobody loses anything they own.

1) GEAR LADDER: Basic (Starter) → Pro (Pro Gym) → Elite (Powerlifting) → Champion (Golden Era) → Legend (Hall of Fame) for coins, each at its gym; the next one shows on the Progression Road with price and your coins. Check Elite/Champion from prompt 98 are in; add Legend.
2) STORE FRONT OF 6: the first Store screen shows Starter Pack, Auto Rep, 2x EXP, VIP, Extra Trainer and the cosmetic of the week (one Config key I change each update); everything else one tab deeper. Same IDs and prices.
3) TRAINER POOLS PER GYM: plan 3-5 new trainers for the Beach and Pro Gym agencies (original characters, rarities, boosts kept small vs. growth), show me the list + art plan before building. Old trainers stay in the Starter agency.
4) DUPLICATES ALWAYS USEFUL: evolution copies 3, 3, 2, 2 (BASE→IRON-BORN→BEAST-MODE→COLOSSUS→LIMITLESS) or feeding duplicates gives trainer EXP; show me both options with numbers, I pick.
5) POLICY AUDIT: PolicyService (ArePaidRandomItemsRestricted) respected for DNA token Robux purchases and anything that turns Robux into a random result; odds shown everywhere; one source of truth for trainer rarity names (boards, odds panel, notes).
6) CLEANUP: remove dead monetization entries (Server Boost, Gene Lock, Iron Lungs, Fast Recovery, Shake Fridge) from Config if nothing uses them; list what you removed.
6b) VIP: build a small VIP lounge in the Pro Gym (mirror, smoothie cart, a VIP chest every 6 h: coins + a Stamina boost) so VIP matches its description; Aura Pack card shows each aura's exact stat; Legend gear 200,000 coins (fixed). Prices: [[2026-10-29 GYM ARC Prices - every coin and Robux item]].
7) SANITY CHECKS: leaderboards, top crews and the Hall of Fame board refuse impossible values (log for me in the Admin console).
TEST: store on phone size, a purchase test receipt per hero item, gear ladder buys, old saves keep owned items. Progress note + feature notes.
```
