---
name: roblox-vfx-reveal
description: "Use for Roblox VFX and big-moment effects: combat hit VFX (impact frames, screen shake, FOV punch, shockwaves, debris, flashes), RNG/egg/gacha rarity reveals with escalating tiers and a final cutscene, and reward title cards. Gives a tested client VFX kit (scripts/VFXKit.luau), the tier-ladder design, timing numbers, and a Studio loop to screenshot each effect. Use it even when the user only says 'make hits feel better', 'add VFX', 'the roll is boring', 'make the legendary drop hype', or shows a TikTok of someone's VFX."
---

# Roblox VFX + rarity reveals

Big moments sell the game in play and in TikToks. The two most-watched Roblox dev clips in the 16 Nov watch study were both VFX: a Claude-made combat VFX clip (324K views, 8 s) and a Roll a Ball RNG reveal ladder (628K views). Research note: vault `Roblox Playbook\Research notes\2026-11-16 Watch study - Claude Roblox VFX, exploded-diagram 3D, RNG reveal, UI design hacks.md`. The 16 Nov TikTok search rounds (vault `Brain/Training inbox.md`, "roblox vfx game feel tips" and others; creators' claims, unverified) added sections 2b, the frequent-moment rule in 1, pooling in 2, and the WIP clip format in 7.

| File | Use |
|---|---|
| `scripts/VFXKit.luau` | Copy into ReplicatedStorage. Client-only effects: `impactFrame`, `shake`, `fovPunch`, `flash` (with a `peak` for gentle washes), `uiBurst` (soft glow + ring + motes over menus/ViewportFrames), `shockwave`, `glowBurst` (soft halo + light pulse + motes; `starburst` is an alias), `debris`, `titleCard` (optional centre), `heavyHit`, `Tiers`, `reveal`, `overlay()`, plus `oklch` colours. Tested 16 Nov in Studio Play (glowBurst/uiBurst re-tested 17 Nov); live in MM Outfit Catalog. |

## 1. Plan the moment first
Write one line per moment: **event | what the player must feel | length | who sees it (self / everyone) | how often**.
- **Frequent** (every hit, every common roll): ≤ 0.3 s, no screen flash, no shake above 0.3, and never block input.
- **Rare** (heavy hit, legendary+): 0.5–1.5 s, flash + shake + title card.
- **Rarest** (top tier, first-ever, boss kill): its own cutscene, 3–6 s, **skippable by tap after the first time**.

Repeating a big effect too often kills it. Budget it like currency.

**Small moments are where the feel lives** ("make simple actions satisfying", a TikTok clip with about 8.6K likes on Nintendo-style timing). Every tap, jump, pickup and hit gets three things: a timing curve (quick anticipation, snappy action, soft settle), a short sound, and a small reaction (a squash, pop or puff). Big reveals don't make up for basic actions that feel dead.

## 2. Architecture (the rules)
- **The server decides, every client plays.** The server rolls or validates the hit, then fires a RemoteEvent (`VFX:FireAllClients("HeavyHit", attacker, victim)`) or `FireClient` for self-only reveals. VFX are built on the client (local parts in `workspace.ClientVFX`), so the server never replicates hundreds of parts.
- **Never trust the client** for the result. The client only shows what the server sent.
- **Everything cleans itself up** (`Debris:AddItem`, `task.delay`). A leaked ColorCorrection or Highlight is a stuck screen.
- Impact frames add their **own** named ColorCorrectionEffect and destroy it. Never edit the game's grade (see `roblox-game-lighting`).
- **Max 31 Highlights render at once**: impact frames only highlight the fighters, never every NPC.
- Honour `GuiService.ReducedMotionEnabled`: no shake, no FOV punch, flashes become ≤ 0.1 s fades. The kit does this.
- Shake runs at `RenderPriority.Camera + 1` (after the camera scripts), or the camera module overwrites it.
- **Pool frequent effects** (every hit, coin and footstep puff). Keep a small stash of hidden parts and emitters and reuse them instead of `Instance.new` + `Debris` each time. Constant create/destroy makes Roblox allocate and clean up memory over and over (TikTok dev tip, 16 Nov). Use `Emit(n)` on a parked emitter for bursts. Rare moments (reveals, cutscenes) can still build and destroy.

## 2b. Don't look AI-made
Viewers call out obvious AI output fast: "soulless AI slop" on an AI map clip, "using AI for animations is so lazy" on an AI-cutscene skills video, and "the UI is NOT good" on an AI shop. The top comment on a popular VFX tutorial (about 15K likes) says people prompt Claude to "make awesome VFX and make it not look like AI". TikTok rounds, 16 Nov; creators' and commenters' claims.

What reads as AI-made, from our own vault rules (Lessons: Galaxy to +1 SHRINK; K06):
- the same effect on every event, with no tier budget;
- default Roblox `Sparkles`/`Fire`/`Smoke` or plain neon blocks as the whole effect;
- a spiky sunburst ring (owner rule: never; use a soft radial glow, light shafts or a themed ring);
- effects with no sound;
- linear tweens with no anticipation or settle;
- a cutscene with no camera intent.

Instead:
- **One grammar for everything** (anticipation, then a white-hot impact, then a short fade), sized to how much the moment matters.
- **The game's own art** in the effect (custom flipbook/texture sprites from `roblox-chatgpt-art-pipeline`, themed shapes: bubbles for an ocean game, sparks for a forge).
- **Timing with intent:** hold on the impact frame, ease out of it.
- **A sound on frame 0** for every effect.
- **Before calling it done, ask:** could this exact effect be dropped into ten other games unchanged? If yes, add the game's art or theme.

## 3. Combat hit recipe (the "pro dev" clip look)
Order matters. The hit lands on frame 0:
1. **Impact frame** (`impactFrame(models, "red"|"white"|"invert", 0.06–0.1)`): the world goes one flat colour, the fighters become black silhouettes with a white rim. It's built from ColorCorrection (Saturation −1, Contrast 1, tint) and AlwaysOnTop Highlights. Longer than ~0.15 s and it stops reading as a "frame". For a combo finisher, use two impact frames 0.2 s apart with different styles (red then invert).
2. **Then, at the same instant:** shockwave on the floor + debris + shake 0.6–0.9 for 0.35 s + FOV punch +6.
3. **Then the residue:** sparks or particles fading over 0.5–1 s.
4. **Sound** on frame 0: a layered hit, transient + body + tail (`roblox-game-sounds`). The impact frame without a sound feels like a glitch.

`VFXKit.heavyHit(attacker, victim)` does steps 1–2.

## 4. Rarity reveal ladder (the RNG clip look)
- **Escalate on one axis per tier** so players feel the climb. In `VFXKit.Tiers`:
  - Common: colour only.
  - Rare: + a small soft glow (`glowBurst`).
  - Epic: + a bigger burst and a little shake.
  - Legendary: + a flash.
  - Secret: + a stronger flash/shake and a darker background.
  - Top tier: a full cutscene.
- **Tier colours from OKLCH** at the same lightness (L 0.70–0.85, C 0.12–0.20), so every tier reads equally bright and only the effects get louder. Keep the same colours in the shop, index and chat messages.
- **Before the result:** a short build-up (0.6–1.2 s), e.g. an orb with "???" over the head, rising pitch, a slow pulse. Rarer results can hold the build-up longer (players learn "longer = better"), but never more than 2 s for common rolls.
- **The title card:**
  - the TIER word big, with depth text;
  - `[ SUBTITLE ]` in brackets;
  - the item name;
  - the odds line ("1 in 1,000").

  The odds make it a brag. Use `VFXKit.titleCard`.
- **Top-tier cutscene** (what made the RNG clip):
  - hide the HUD;
  - swap the scene: a dedicated stage, built in a ViewportFrame or a far-away lit room, or the sky turning;
  - **one line of story text** in a different font (serif/italic), e.g. "Every roll you ever made led here.";
  - a white flash;
  - the title card.

  3–6 s, and skippable after the first view.
- **Announce rare drops to the server:** a chat/system line plus a small toast for others. That's social proof and a reason to keep rolling.

## 4b. Store and shop moments (MM Outfit Catalog, 16 Nov: shipped and tested)
- **"Random" is a roll.** Turn a plain random pick into a ~0.85 s name spin that slows like a wheel (tick on each step), lands with `uiBurst` + the pick's ID, then goes. Tap anywhere skips it; with reduced motion it lands instantly. Keep the whole thing under ~1.4 s: it's a shortcut, not a gamble.
- **Purchase celebration:**
  - a gentle wash (`flash(color, 0.05, 0, 0.4, 0.84)`, so peak 0.84, not solid white);
  - `uiBurst` over the product;
  - `titleCard("Purchased", …)`.

  In a shop the **product stays the focal point**:
  - the card sits over the product's middle, not over its title;
  - **size it in pixels** (height ≈ 26% of the screen, clamped 130–190 px). A scale-only card made its small lines ~11 px on a 338 px tall phone.
- **Celebrate only real purchases.** Check the server's purchase signal:
  - it may also fire for "already owned" taps; tag those and skip them;
  - `PromptBulkPurchase` checkouts may not fire it at all; fire it from wherever the purchase is recorded;
  - de-duplicate on the client (one celebration per 2 s): single purchases often arrive twice (PromptPurchaseFinished + the record step).
- **Over UI, use UI effects.** World parts (glowBurst, shockwave) are hidden behind a full-screen ViewportFrame stage or a menu. Use `uiBurst` (glow + ring in the overlay ScreenGui) there.

## 4c. Screen-VFX lessons (GYM ARC Christmas, 28 Nov: reviewed to ChatGPT 9.2 / Gemini 9.1 in 3 rounds)
Module: GYM ARC `ReplicatedStorage.Shared.VFX.XmasFX`, with Burst, Fly, Bump, Twinkle and Showcase.

**Layering**
- **The VFX ScreenGui must be `ZIndexBehavior.Sibling`.** With Global, burst parts went behind a full-screen backdrop.
- **Give the burst a `parent`.** Pass a full-screen holder Frame inside the reveal's own gui, with a ZIndex under the reward. Drawn in its own top layer, the legendary gold glow and wash hid the reward icon completely.
- **Big moments sit above the HUD.** Use a DisplayOrder above tutorial hints and toasts (GYM ARC: 84, over TapHint 61). Both reviewers marked "the HUD bleeds through the scrim" as the top flaw.

**Look**
- **The soft-glow texture is faint on dark.** Stack 2–3 copies at ImageTransparency 0: colour, colour, then a paler smaller core.
- **Use a filled 4-point sparkle sprite, not an outline icon.** The outline "sparkles" icon read as clip-art. `make_sparkle.py` (vault GYM ARC/Scripts) draws a 256 px white glow sprite; tint it per use.
- **Use a tier ladder in one Burst(tier).** Rings = tier (0.12 s apart). Tier 3 adds a 0.45 gold wash, plus 5 big white glints flaring one after another. Those glints are the legendary "signature" that stands in for rays, which are never allowed.
- **Put the rarity word in a solid pill in its colour** (dark text), so it reads through the wash.

**Timing**
- Anticipation: shake with rising ticks, then a 0.1 s squash, then a white flash and the burst.
- Currency flies into the counter **only after the name has landed** (about 0.9 s). Lift the scrim (to ~0.6) as the currency flies, so the counter's bump shows.

**Showcase and screen sizes**
- **Unlock showcase for shop buys:**
  - scrim at 0.18;
  - stacked glow, then the item pops to 250 px with a wobble;
  - "<RARITY> UNLOCKED!" and the name slam in (UIScale 2 → 1);
  - a "TAP TO CONTINUE" hint after 0.8 s;
  - 2.2 s, or a tap to skip.
- **Kit.Text adds a `TextStroke`:** destroy it on any text that fades in from transparent, or the outline shows alone.
- **Scale big moments to the screen height:** `k = clamp(viewY / 640, 0.5–0.6, 1)` on offsets and sizes, with text never below 0.7–0.75×. Anchor hints under the text stack, never to the screen bottom (they landed on the stamina bar).

**Art and testing**
- **Don't invent reward art** for an item that has no in-game look yet. Both reviewers accepted an honest placeholder icon once told why.
- **Capture timing:** the reward pops after the flash, so screenshot about 0.4 s after the pop, or it looks missing. Before calling something missing, check the live gui tree (`GetChildren`, sizes, UIScale).

## 4d. Toon flipbook burst lessons (GYM ARC DrinkFX, 29 Nov: ChatGPT + Gemini 10/10 in 5 rounds)
Module: `ReplicatedStorage.Shared.VFX.DrinkFX`. Sheets come from vault `GYM ARC/Art/VFX/toon_flipbooks.py` and `make_sheets.py`.

**Flipbook art**
- **Render white cel sheets in Blender and tint them per item in Roblox.** Use two hard bands (a constant ramp on N·L from the Geometry normal; no lights needed) and a Layer Weight inner rim.
- **Add the outer ink line in PIL**, not in Blender: dilate the alpha (MaxFilter), fill it with a dark ink colour, then paste the frame on top. Use 4 px for puffs and 2 px for thin rings. Reviewers called the un-inked version "soft cloudy gradient".
- **Make puff lobes uneven** (radius 0.22–0.40, distance 0.30–0.65), or the puff reads as "stamped".

**Colour**
- Keep the item's hue: `light = color:Lerp(white, 0.2)`. At 0.45 every item read as plain white.
- The brightest thing on screen must be the puff, never a white ring.
- Puff transparency about 0.38, so the body stays readable.

**Sparkles**
- Spawn them on a Sphere **Surface** shell round the chest, at a speed of about 7–11 × the body scale with Drag 3.
- If they are slow or big, they bunch into a white star on the chest, which breaks the no-flash rule.

**Testing**
- Screenshot a copy of the module with `TimeScale` about 0.05 and a long Debris life. The real effect is gone in 0.6 s.
- `Debris` removes the slowed effect early, so the copy needs its own Debris life.

**Code safety**
- **Never insert a `--` comment mid-line before `end` or `},`.** It comments out the closer, and the module fails with "Requested module experienced an error while loading".
- After every source edit, run `pcall(require, module)`.

## 4e. Hero test lessons (GYM ARC Living Legend, 22 Dec 2026: the new one did NOT beat the old one)
- **Don't remove the energy to escape "generic glow".** A strong 3D back piece with little light scored below plain swirls and a bright burst (worn 6.25 vs 6.75). Keep both: an own silhouette, and light that comes out of that object.
- **A mesh that opens and slams shut is the part raters remember.** Flame sprites round the feet and a flat full-screen white flash were called the cheapest parts, by both raters.
- **Billboard sprites sink:** the lower half goes under the floor and looks cut flat. Raise the emitter by half the sprite's size.
- **Metal goes brown in a ViewportFrame** (nothing to reflect). Use SmoothPlastic and a lighter colour there.
- **Hide welded aura parts with the body:** copy the torso's LocalTransparencyModifier, or they float in first person and on the title screen.
- **Compare with video:** `video_capture` + ffmpeg frame strips catch 0.1 s beats. Same spot, camera and moments for old and new. Check that the "old" clip really shows the old effect (list the instance names).
- **Mouse input uses viewport pixels, screenshots can be scaled up** (976 vs 1220 wide). Use `instance_path`, or convert.
- **Write the win rule before scoring, and score your own work before reading the raters.** Mine was 2 points too kind.

**Second version WON (same day, Gemini x4 blind: worn 6.25 vs 5.0, roll 6.25 vs 3.5).** What changed: one solid back plate, and flame-shaped light that comes out of its rim; the burst first sucks the light in, then blasts it out.
- **Put the main light sheet inside the object** (z = 0) with only weak copies in front and behind. In front, it washes out the object's detail. Make the detail darker than the light, not the same gold.
- **A flat light sheet = a Beam.** Its length runs along the attachments' X axis and its width along their Y (tested; Z gives an edge-on, invisible sheet).
- **A Beam draws solid white squares for about 2 s the first time its texture is used.** `PreloadAsync` alone didn't fix it. Draw each texture once as a tiny, nearly clear beam in front of the camera for 4 s, and keep the light off until then.
- **Light in a ViewportFrame looks muddy as decals.** Stack instead: glow ImageLabel, viewport with the plate, glow ImageLabel, viewport with the body.
- **One rater complaint is a lead, not a cause.** Round 2 blamed the dark build-up; a brighter, rebuilt one only tied. Test a cheap mock-up before rebuilding.
- **Record every version cold (its own fresh Play, first roll).** A first-time ViewportFrame body and its pictures appear about 0.4 s late: ours was headless for 0.25 s, and a second, already-loaded recording hid it. Fix: draw the whole scene, light included, behind a black cover during the story line, then uncover it.
- **A clipped, growing picture needs a fade at its edge** (CanvasGroup + UIGradient), or it ends in a hard line. Neon in a ViewportFrame goes lime from orange-yellow: use a darker orange (#C2500E).
- **Two raters in opposite orders who each prefer the second one = a tie.** The old one stays.
- **After a hero scene, a batch summary only shows cards:** no second name, landing sound or flash. Update the item's card picture together with its effect.
- **Both clips from one Play:** remove the item from the test save inside a temporary roll override, so both rolls show the first-time "NEW".
- **Compare a checksum of the live source with your backup before overwriting,** and again before saving.

- **Who rates (owner, 23 Dec 2026): Claude, unbiased. Not Gemini, not ChatGPT.** Look at large close-ups of every moment, old and new. List the faults of your own version first. Then have two fresh Claude raters judge the same pictures under neutral names, in opposite orders, without saying which is new.

## 4f. Two-element aura lessons (GYM ARC Elemental, 23 Dec 2026: worn 7.15 vs 5.25, roll 6.3 vs 3.8)
- **Give the aura its own object.** Raters called the old glow + ribbons "generic fire"; a real mesh silhouette that shows the name (half lava rock, half ice) won at every distance and on graphics 1.
- **Check left and right from the back AND the front in the world.** A Beam's picture can land mirrored or a quarter turned against the mesh; a symmetric look hides that, a two-sided one doesn't. Roblox also turned the imported model half round: turn it in the export.
- **PreloadAsync lies after a failure.** Once a picture failed it answers Failure for the rest of the visit, even when the picture has arrived. Judge pictures with a tiny ImageLabel's `IsLoaded`; retry meshes with PreloadAsync.
- **Never play a big scene half downloaded.** Start the downloads when the roll window opens, wait a few seconds behind the story line, then fall back to the simple card. Test it by forcing "not here".
- **Rate each version with its own raters** (two fresh ones per version, one version each): no order bias, and the pairs agreed within 0.3. Record again if one version's pictures didn't load.
- Fire light over a bright gym blows out to cream: keep Beam Brightness near 1.1.
- **Photos of a worn aura:** keep the camera on a clear side and turn the character. Gym props have CanQuery off, so spatial queries miss them.

## 4g. A 3D piece in an effect goes through the 3D skill (owner, 23 Dec 2026: "are u using the new 3D rules")
I built two aura back pieces (GYM ARC Forged, Gemstone) straight in Blender code: no sheet, no trace, about 3k flat-faceted triangles, light drawn in Python. Before the FIRST mesh of any aura or effect:
- Open `roblox-3d-model-from-sheet` and follow it: one-page sheet (1e), build spec (1d), traced parts with gates (4), two polish passes, soft baked shadows.
- Rare worn pieces are high detail (up to about 10-20k triangles), never low-poly.
- Glow, falls, floor light and sparks are Blender renders, never Python gradients.
- No upload and no card picture before the gates pass.
- **Measure the sheet, don't eyeball it** (GYM ARC `Art/VFX/trace.py` + `fit.py`): a second magenta picture (finished piece + parts laid out) gives sizes; fit the assembly to it (Forged 0.96, gems 0.95+). To change a size, ask Gemini in plain words ("make the ring band HALF as wide"); percentages were ignored.
- **An outline match isn't a look match.** The first build matched 0.96 and still looked soft. Compare SHEET | RENDER side by side and list surfaces: hammered plates, chips, cut stones, wound leather.
- **Open the exported file, not the source.** Blender wrote the baked shading as COLOR_1 with a white COLOR_0. `aura_shade.py` exports and checks; run `model_gate.py` and `check_backfaces.py` after every build (it caught an inside-out surface).
- **Glow in Blender = thin folded sheets** (`light3d.py`): additive emission divided by how squarely you look at the sheet, so folds draw their own bright licks. Streams are many separate strands swaying together; one folded sheet only gave fog. Sparks and glitter are small real shapes. Tiling strips: draw 1.5x tall, cut the middle.
- A rarer aura's new light must beat its own old light side by side before it is swapped in.

## 4h. Fight effects for a tower defense (LegendsTD, 23 Dec 2026: old 2.5, new 6 to 6.5, TDS 7 to 8)
Owner's goal: "not just like TDS. Even BETTER than TDS". Not reached yet; these moved it most:
- **The punch belongs on the enemy, not round the unit.** A big ring round the shooter was the first fault of all four raters: it covers the lawn and hides who was hit. Small ring at the unit, streak to each target, ring and star at the target's feet.
- **A hit is three things on the body:** 0.05 s bright, pressed flat (about 26% lower, 18% wider), pushed away from the shooter and back. A red tint alone reads as nothing.
- **Kills near the road and soon:** thrown about 2 studs, burst within 0.25 s. Higher and later felt detached.
- **No light above power 3 or reach 26** with a bright Lighting setup. The last hit on the boss had 8 and 44 and turned the whole screen white-yellow. Film the boss's death too, not only the waves.
- **Ground and enemy need different colours first.** Tan sacks on a tan field ate every effect; a green field helped more than more particles.
- One coin total for kills close together, above the kill, never on the health bars.
- Clean thin rings from Blender. Torn edges and wind streaks inside a ring looked like a broken picture.
- Coin and health signs that are always on top don't show in Studio's captures: film the window (ffmpeg `gfxcapture`).
- **Judge again after every fix round,** new against the version before, not only against the oldest one.

## 4h. An ordinary fight is calm (owner, 26 Dec 2026, Creature Tower Defense: "it gets overstimulated with vfx")
Every hit had been judged alone, in a close-up, and made "better than TDS". Sixteen units together were a wall of stars. Rules:
- **Judge effects in the fullest normal fight,** at normal speed, never one shot alone.
- **Measure it.** Count pictures sent and size x size x lifetime per second in the one emit function (Studio only). Before 161 on average, after 45, and it looked calm.
- **One budget for the whole screen, not per unit.** A token bucket decides which hits may be loud (2.5 a second, two at once, heavy hits only). Everything else is one small puff and one spark.
- **The fuller the screen, the smaller each new effect.** Few damage numbers: a new one replaces a fresh one only when it is clearly harder.
- No light, no shake and no star on ordinary shots. Keep them for the boss, the first kill and the heavy hit: calm is what makes those big.
- **Too calm is a fault too:** a fresh rater found it harder to see who shoots whom. Keep the bright middle on every hit.

## 4h. Real hits for physical weapons (Creature Tower Defense, 27 Dec 2026, owner: "the tower attack vfx should be reworked to a realistic one")
- Drawn "pow" shapes and clean glowing balls read as cartoon. Show what the thing itself would do: a stone gives a short spark of light, a dust burst (4x4 film), chips that fall with gravity, a few hot bits that fly away from the shooter, thin smoke. A sling has no muzzle fire.
- Dust in the road's own colour disappears on the road: make it clearly lighter. Chips in dark brown look like sticks: use stone grey. Rough stone = Slate, not smooth plastic.
- Death puffs must match too, or bubbles give the old look away.
- Still calm: about 0.6 s at most, a light version for fast shooters, no screen flash. Models and pictures stay toy-like; only the effects are real.
- One weapon first, a clip to the owner, then the rest. (Done the same day: the owner said "Yes, all towers".)
- **All eight weapons, what each one does:** slipper = a small clap of light, dust beaten out of the target, and the slipper jumps off him; fruit = juice in one splash, drops, peel; crow or whistle = moving air (a wind film), dust running off over the ground, no notes and no rings; claws = thin pale cuts with a dark brown mark under them, torn bits; a heavy pestle = broken ground, big dust, the pestle stands in the ground for a moment; water = one solid splash, drops, wet ground.
- **Pale on pale disappears.** White claw cuts were nearly invisible on white sacks: put a dark mark under them. Dark brown, never red: red marks look like blood in a kids' game.
- **Dust has the colour of the map's ground,** not of the boss (ours was snow-white on a brown road). Read the map, and make it a check.
- **Drawn streaks to the target look like grey spikes.** Send two soft fast puffs instead. Snowflake pictures look like stickers: use small ice specks.
- Seen on film, not in the code: feathers and rocks twice too big, water like fog. Film every weapon close, 8 frames at 15 a second from just before the hit, old and new at the same moment; then all weapons at once from the player's distance.
- **An outline (Highlight) is drawn on top of particles,** so solid rocks look see-through in front of an enemy. That isn't a fault of the rock.
- Judging: two fresh Claude agents, neutral names, order swapped, one secret same pair. Round 2: new 46 to old 30, and 47 to 23. What they still missed was the strength of the hit (claws, slipper); the last small changes for that were not judged again.
- **Old checks that demand the old look** (rings, notes, bolts) fail after a new look: rewrite them to test the same purpose, don't delete them.

## 5. Verify in Studio (the loop)
1. Start Play. In the Client datamodel, put the kit in ReplicatedStorage, `require` it, and call each effect on the local character.
   - Over MCP, create a ModuleScript and set its `Source`. `loadstring` is disabled in the client.
   - Studio's HttpService can't fetch from localhost (the MCP allowlist blocks it), so paste the file through `multi_edit`. Then compare `#Source` with the local file's byte size.
   - To test a purchase without buying, fire the purchase RemoteEvent from the **Server** datamodel to the player (`FireClient(player, id, true, "recorded", 2, 120)`).
   - **Real end-to-end purchase test (tested 16 Nov):**
     - In Studio, `PromptPurchase` shows "This is a test purchase. Your account will not be charged." Pressing Buy is safe.
     - **`PromptBulkPurchase` shows no such line: never press its Pay.** Close it with x, which also tests the cancel path.
     - Roblox prompts live in CoreGui and **don't show in `screen_capture`**. Read their text from `game.CoreGui` descendants (`FoundationOverlay` = single purchase, `BulkPurchaseApp` = bulk) and click with `instance_path` `game.CoreGui...BuyButton`.
     - `PromptPurchaseFinished` fires only after the player presses **OK** on "Purchase completed", so wait for that before checking the celebration.
   - **Panels opened from a full-screen view must draw above it.** Check that a panel opened from inside a viewer/stage really shows (DisplayOrder). MM's Buy all opened its checkout *behind* the viewer, unnoticed through two passes.
   - To run the UI audit on many devices in one Play session, put it in a temporary `ReplicatedStorage.ZZ_UIAudit` module that returns a function. Switch devices mid-Play with `StudioDeviceSimulatorService:SetDeviceAsync` from the **Client** datamodel (the Edit datamodel isn't available in Play), and delete the module afterwards.
2. To screenshot short effects, call them with long durations (impact 4 s, glowBurst time 5, title hold 5), then `screen_capture`. Real durations are too short to catch.
3. Check:
   - silhouettes read;
   - the title is readable on a phone (Device Simulator, `samsung_galaxy_a06`);
   - Lighting has no leftover `VFXImpactCC` afterwards;
   - FOV is back to its base value;
   - no errors in the console.
4. Stop Play. Nothing in the place changes; do not save or publish without the owner's OK.

## 6. Known limits of the kit (16 Nov)
- The shockwave is a filled neon disc. For a ring, use a torus MeshPart or a circle of Beams.
- Starburst spikes are world parts, so an active impact-frame tint colours them too. Play them after the frame, as `heavyHit` does.
- **17 Nov: the spike `starburst` and the rays in `uiBurst` were removed** (owner rule, section 2b). `glowBurst` is three stacked camera-facing discs (BillboardGui, no texture), a PointLight pulse and drifting motes; `reveal()` calls it. Motes get random angles and distances so they never line up as spokes. A real soft-gradient texture would look softer than stacked discs: upgrade if the halo edges read as rings up close.
- No flipbook or texture VFX (slashes, smoke, energy swirls) yet. Make the sprites with the `roblox-chatgpt-art-pipeline` skill (flipbook sheets), then use `ParticleEmitter` with `FlipbookLayout`.
- Not tested on a real phone. Many neon parts at once can cost frames on low-end phones: glowBurst clamps motes to 24, use fewer on phones.

## 7. Report + save
- A table: moment | tier/frequency | effects used | length | sound | screenshot.
- Save screenshots and the change log in the game's vault notes. If the effect is TikTok-worthy, hand an 8-second Studio capture idea to `roblox-game-video-pipeline`. A claim caption over a raw Studio capture is the format that worked.
- **Post work in progress too, not only the polished result.** On the 16 Nov For You scroll, Roblox VFX process clips captioned like "work in progress, not proud of the end" drew thousands of likes and hundreds of comments, and "Claude + Blender makes you tuff aura" VFX clips were a trend with this audience. Save a raw before/after capture while iterating (first version, then fixed), so there's a clip ready.

## Lesson (owner, 23 Dec 2026, GYM ARC): worn body skins are a PERSON first
One seamless glowing crack tile over the whole body, head included, got "These skins look absolutely horrifying", after 60 AI judges liked the drawing it copied. The owner's eye beats judges.
- Keep the player's own face, hair and skin tone on the head, neck and shoulders. Normal gym clothes, never a black bodysuit.
- Grow the material from the hands and feet upward and stop at a crisp broken edge on the shoulder. An airbrushed fade looks cheap.
- Place 2-4 details per limb by hand (shoulder, forearm, calf). Leave the rest calm so the muscles read. Never one net at one size and brightness.
- Read as a real material: roughness, small relief, uneven tone. Glow only where it makes sense (knuckles, a split).
- Show ONE picture to the owner before writing any game code. Scripts: vault `GYM ARC/Art/BodySkins` (unwrap.py, paint.py, scene.py).

**Worn auras are light only, no props (26 Dec 2026, GYM ARC, owner: "the auras shouldnt be with those like extra props and stuff and should just be auras because it gets annoying when theres a prop").**
- An aura is glow, flames, sparks, smoke, light ribbons, lightning. No solid thing floats round the player or sits on their back: no dragon, wreath, star, back plate, candy, bulb or ice piece. Particle pictures of things (coins, cubes) count as props too.
- Rarer = taller, wider, more colours, its own shape of light and movement. Never more objects.
- Every aura needs its OWN shape of light, or taking the prop away makes it worse. Round one (the same spiral in two colours) got 5 of 10 from a fresh viewer, the props 7. Round two: northern lights with a star of light, one fire wing and one ice wing made of flame, a red-white swirl of light.
- Draw the light BEHIND the body in both views. Face, back and clothes stay clear, and flames start at the shoulders: a flame on top of the head reads as hair on fire.
- Sparks are few: 13 looked calm where 20 looked busy.
- Before removing a prop that people paid for, plan where it goes (its own show/hide item).

**Light auras, what the game showed and the drawing hid (27 Dec 2026, GYM ARC ABSOLUTE ZERO):**
- Draw offline only to throw ideas out. In the game everything was thinner and dimmer: go straight to about 1.5 times the size and twice the brightness.
- A shape that everybody can name wins with judges (wings), and the owner still rejected it, see below. Streaks upward are "a sprinkler", two arcs beside the head are rabbit ears.
- A light wing = per feather one flowing strand Beam plus one bright core Beam (a spindle picture, TextureMode Stretch, so both ends are pointed), all on the same curve. White root, ice, violet tip. Fade the first fifth, or the neck becomes a white blob.
- Draw it behind with ZOffset on the Beam: one curve then works from the front and the back.
- Look at the smallest body too: wings scaled by body width turn into a fountain.
- Send the look as JSON in an attribute to one test script: a new version costs one call and no new Play.

**The player looks at their own aura all day (27 Dec 2026, owner on the wings four judges had put first: "Another one, because the one rn will be annoying for the player").**
- The first picture to make and to show is the player's own camera from behind, not the front view. Judges never asked "would this be in your way for an hour?". Ask them.
- A worn aura stays close to the body: nothing wide or high behind the head, nothing between camera and body, slow, quiet while lifting, strong for a moment on a big rep.
- Measure it: same spot, own camera, without and with the aura, share of the picture that changed, and the same for the free view ahead (`GYM ARC/Art/NorthStar/light_27dec/cover.py`). A rejected aura is the limit it must stay well under.

**Calm auras for the player's own camera (27 Dec 2026, GYM ARC).**
- Light that isn't locked to the body (`LockedToPart = true`) trails behind and blows into the camera while walking. Standing pictures don't show it: take a walking picture too.
- Upright licks look like loose spears on the bench: turn them off while lying.
- Calm is not enough. A pale fringe that hugs the body got "free starter glow" from both blind judges. It needs one clear idea (what does the light DO?) and one strong solid colour under a thin bright core; pure additive light washes out over a lit floor, and red into green turns muddy.
- Measure the free view against an empty picture from the same Play, and measure empty against empty too.
- Before comparing old and new, check that both pictures have the same extras (outline, floor light, HUD). GYM ARC's own white player outline showed only in the new pictures, and every viewer blamed the new aura for it.
- Swapping an effect: search every way in, not only its own module (27 Dec, GYM ARC). The old dragon came back through a loop that looks at who OWNS the aura; the old floor rings lived in the lift effects. Test with a really owned item and real reps; a try-on shows neither.
