# 2026-11-29 GYM ARC: boss gear remodel, hair, idle and head fixes

Saved in Studio (not published).

What the owner said:
- "i think its the belt, they need remodeling and u see how the belt looks bad compared to their body"
- "and also flint's accessories"
- "its the wristbands too"
- "i think those characters need some idle animation because they look very stiff"
- "i think ur forgetting something.. its still doing 9+ and not 10/10"

## Gear remodel (made with the roblox-3d-model-from-sheet skill)
Each piece is a faceted low-tri Blender mesh, built by script from a Gemini sheet. Scripts and sheets are in `GYM ARC/Art/BossGear/` (`build_belt.py`, `build_wrap.py`, `build_hat.py`, `render_views.py`).

**Belt** (`ReplicatedStorage.GearMeshes.Belt`)

| Part | Mesh id |
|---|---|
| Leather | 119064500139030 |
| Buckle | 125676799634825 |
| Prong | 125826426003449 |
| Keeper | 106592406979252 |
| Rivet | 119472344813375 |
| Stitch | 128976815672859 |
| Tail | 122641838659342 |

**Wrist wraps** (`GearMeshes.Wraps`)

| Part | Mesh id |
|---|---|
| Band | 118422660485814 |
| Stripe | 89186228844619 |
| Tab | 75900230532612 |
| Patch | 90943370499607 |
| ThumbLoop | 85983138931239 |

**Flint's hard hat** (`FlintHeadgear`). It replaces the old Part-built hat.

| Part | Mesh id |
|---|---|
| HatShell | 129703865680848 |
| HatBlack | 89295719598393 |
| HatLens | 126038299213443 |
| HatSticker | 79250127559339 |

The hat sits at `head * (0, 0.595, 0.135)`, tipped back 18°. Roblox classic faces put the eyes high on the head, so a level brim hides them.

`Shared.Gear` changes:
- The thin waistband hugs the hips at 1.02 × 1.06, like the shorts' own waistband. The chest depth had made it a floating hoop.
- A belt that matches its boss's top colour is drawn at 0.6 × V. Hank's red and Ruby's pink belts had disappeared into their tops.

## Fixes found on the way

| Problem | Fix |
|---|---|
| Story copies of the bosses lost their hair (`AddAccessory` finds no matching attachment on these heads) | `StoryClient.syncAccessories` welds the hair by hand at the template's offset |
| Some bosses kept the default MessyHair: their hair avatar loads late | `GymGoerService.bossHair` now waits up to 3 minutes |
| Flint sometimes stood 2.6 studs into the floor (the story stash copied him mid-settle) | `StoryService.stash` waits until every AnimationConstraint's two attachments meet (within 0.05) |
| Dante's bald head read small | `GIANT.headBoost = 1.10` on top of `GrowthSpurts.HeadScaleFor` |

## Boss idle (`StarterPlayerScripts.BossIdleClient`)
- **Layers:**
  - a breath with an overshoot and a settle (2.9 s);
  - lats flare, with arm swing of 12.5° and 10.5° (the two sides differ);
  - a weight shift (5.5 s): the hips travel 0.17 studs, and the legs lean under them by `atan(travel / leg)` so the feet stay planted. Measured foot drift is ≤ 0.06 studs (it was 0.20);
  - the head looks around (8 s) and follows the body 0.15 s late, with a 3° tilt.
- **Winding fix:** with no animation track playing, nothing resets Transform. The script now keeps each joint's base pose and compares it fuzzily, because AnimationConstraint returns float noise.

## Review (ChatGPT / Gemini)

| Image | Rounds | Final |
|---|---|---|
| Gear (`Review/2026-11-29 gear/gear_r1-5.jpg`) | r1 9.3/7.5 → r5 | **10 / 10** |
| Heads (`Review/2026-11-29 bosses/heads_r10-11.jpg`) | r10 ChatGPT 10, Gemini 9.5 (Dante +3–4%) → r11 Dante +10% | ChatGPT **10**, Gemini r11: see below |
| Idle (`idle_r10-11.jpg`) | r10 9.7 / 9 → r11 | ChatGPT **10**, Gemini r11: see below |
