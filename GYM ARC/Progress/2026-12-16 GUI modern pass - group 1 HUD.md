# GUI modern pass: group 1, HUD (16 Dec, v4258, saved, not published)

Owner, via the parent session: "our GUI needs to look modern with ultra creativity unbiased". Group 1 = the HUD.

## Method
- **Before shots:** `Art/UIKit/gui_16dec/before/`, from a screenshot-only Play on temporary data.
- **Concept 1 (ChatGPT, picked):** `Art/UIKit/gui_16dec/concepts/hud_chatgpt_1.png` + `hud_chatgpt_1_recipe.md`. It shows graphite plates with ONE clipped bottom-right corner, an ember edge glint, the boosts as icon badges, and a segmented growth gauge.
- **Concept 2:** asked for (powder-coated gym steel, tape labels, a barbell gauge), but the image never finished in that chat.
- **Gemini concept:** it errors on image requests in temporary chats, so it was used for blind scores only.
- **Blind reviews:** each round in a fresh temporary chat, "a game I found", phone + PC shots.

## Scores (HUD)
| Round | ChatGPT | Gemini |
|---|---|---|
| Before | 5.4 | 4.2 |
| r1 (plates + badges) | 5.5 | 4.2 |
| r2 (bigger tiles, compact gauge, bigger badges) | 6.4 | 4.5 |
| r3 (v4263: ember-free badges, badges 34 tall, full existing-player HUD shown; reviewers told what is kept on purpose) | 7.5 (PC 7.8, phone 7.2) | 5.5 |
| r4 (v4278: phone badges 30 tall + low, gauge 18 tall + 12 segments + reward arrow, fold tab and pager on the HUD plate, top row gap 10, ! dots on the tile corners) | 7.8 (PC 8.0, phone 7.6) | 5.5 |
| r5 (v4281: boosts in a right column, owner's call) | 7.4 (PC 7.6, phone 7.2) | 6.2 |
| r6 (plate v2: grey outline, crisp ember, lighter face) | **7.7** (PC 7.9, phone 7.5) | **5.4** |

Not at 8 yet.

**Round 4 (done in v4278), from the r3 reviews:**
- Badges: 36 tall on phones, 10 px padding, 6 px gaps, the multiplier bolder.
- Growth gauge: 20 tall, 12 clear segments, a brighter fill, a reward icon at the end. The 0% stub stays (owner, 6 Dec).
- The round › and – buttons beside the growth card become clipped graphite plates.
- Top-right row: more spacing, and the red ! dots moved outside the icons.

**What r4 reviewers still want:**
- ChatGPT: plate face a touch lighter (#30353B → #191D21) with a 1 px #444A51 outline and a crisper 1 px ember edge; icons at a matched 52% of tile height; a stronger growth card.
- Gemini (flat at 5.5 for 2 rounds): its fixes clash with settled rules (boosts into a right column, lower-opacity glass plates, counts in the dots) or are already true (scale-based layout). Its scores are not moving with the work, so ChatGPT is the useful signal.

**v4281 (owner, 16 Dec: "the boosts in middle arent good ... it has to not bother mobile players"):** the boosts moved to a right-aligned column under the growth card (under the fold tab when folded). Phones show icon + number only (28 tall); PC keeps the words (32 tall); a second column starts before 2/3 of the screen height. Checked PC, phone and folded in a screenshot-only Play. Backup: `ServerStorage.HudModern_Before16Dec.ActiveBoostsClient_BeforeColumn16Dec`.

**r5 notes:** Gemini went up (5.5 → 6.2) with the boosts off the middle. ChatGPT's 0.4 drop is within run-to-run noise (fresh chat each time); its #1 is still the plate face ("muddy"), not the boost column. Next HUD fix if one more round is wanted: plate face #30353B → #23272C → #191C20, 1 px #444A51 outline, a crisper 1 px ember edge.

**r6 (built, not yet reviewed or saved):** plate v2 (`V2=1 make_hud_plate.py`): a grey 1 px inner outline (#4A5058) inside a thin dark edge, a softer shadow (0.42), a crisper ember (glow blur 5, 0.9), a white top bevel at 16%; trims 76967501397938 (ember) / 120218946588630 (plain); the HUD face gradient #353A40 → #262A2F → #1A1D21. Shots: `after/hud_pc_r6.jpg`, `after/hud_phone_r6.jpg`. save_place failed three times with Roblox "Internal server error" (edits sit in Team Create). Reviewed after Chrome came back: ChatGPT 7.7, Gemini 5.4.

**Owner, 16 Dec:** keep the round ends on the top-bar pills (Decisions.md).

## What changed
**HUD plate:** `Loadline.HudPlate(frame)`.
- Two 9-slice images: face 106439945321811 and trim 114452555381522. Generator: `Art/UIKit/gui_16dec/hud_plate/make_hud_plate.py`.
- Graphite gradient #393D41 → #101214, one clipped bottom-right corner (~15% of the height), a dark outline, a light inner rim, a lit top bevel, a dark bottom lip, a drop shadow, and an ember edge on the clipped corner that fades along both edges.
- `Theme.SetPiece` routes `calm_hud` and `hud_box` to it. That covers side and top tiles, the hotbar, NEXT GOAL, HudBottom and the boost/event cards.

**Side tiles (`SideMenu`):**
- TileSize 52 → 60.
- Icon and word now sit INSIDE the plate (Shape Icon 0.7, IconTop 0.03, LabelBottom 0.07; was the TDS break-out).
- The old round Lip is hidden, because it showed past the clipped corner.

**Boosts (`ActiveBoostsClient`):**
- The plain white text line (both reviewers' #1 weakness) is now HUD-plate badges: 34 tall, a 3D icon (coin, zap, biceps, timer, heart, flame, dumbbell), the multiplier in white and the words in #ADB3BC.
- On phones the row sits 30 from the bottom instead of 58 when there is no item bar.

**Growth card (`ProgressClient` strip):**
- Title 14 px, bar 14 tall with 11 notches (a segmented gauge).
- The height fits the words (49, or 62 with a Needs line) instead of the quest card height, which left an empty band.
- The 0% stub stays (owner, 6 Dec).

**Other:**
- `RightColumn.Tracker` bars are 11 tall with 9 notches.
- TopBar coin/EXP pills have the same graphite gradient. Their round ends stay (owner, 4 Dec).

**Backups:** `ServerStorage.HudModern_Before16Dec` (Loadline, Theme, RightColumn, TopBar, SideMenu, ActiveBoostsClient, ProgressClient).

**Checked:** every module compiles, and two screenshot-only Plays ran on temporary data (IsPersistent false). Test switches were cleared and Studio left in Edit. No gameplay test.

## What still holds the score down (both reviewers, both rounds)
1. **Mixed shapes:** round top-bar pills next to clipped-corner plates. The round ends are the owner's rule (4 Dec: "same corners with the roblox menu ones"), so they were kept. ChatGPT names this #1 every round.
2. **Icons** "look like different sets". These are the owner-approved 3D clay icons, so they were kept.
3. **Gemini wants colour:** rounded corners and saturated accents per badge. That conflicts with LOADLINE (graphite, ember only for actions).
4. ChatGPT also wants the ember glint only on tappable tiles, not on passive cards.

Phone shots: the phone layout is 2.16:1, so the r2 phone shot was cropped to the top 1220x564 of Studio's view (what a phone really shows).

## HUD closed for now (16 Dec): the gap to 8
Not at 8 from both after 6 rounds: ChatGPT 5.4 → 7.7 (PC 7.9), Gemini 4.2 → 5.4-6.2 (it swings about 0.8 between fresh chats).
What stands between us and 8, for when we come back:
- **Growth card importance** (ChatGPT's #1 in r6, severity 9): it reads like a settings widget. Try a bigger, warmer card: a big % number, the next height as the reward, a short pulse on gains.
- **Notification dots:** one size and one anchor across the left and top tiles (Gemini).
- **Gemini misreads:** its r6 #1 (a stray "!") was the yellow quest marker over an NPC in the world, not the HUD. Its EXP · height split clashes with the owner's combined pill.
- **Save:** the r6 edits are in Team Create; save_place failed with Roblox "Internal server error". The next save from any session carries them.
Next: group 2 (cards, toasts, the growth-spurt card), then group 3 (windows). Return to the HUD with what those teach.
