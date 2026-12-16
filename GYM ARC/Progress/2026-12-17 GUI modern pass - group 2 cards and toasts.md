# GUI modern pass, group 2: cards and toasts (17 Dec 2026)

Pieces: the toast (ShowResultCard.Toast), the win/lose card (ResultCard), the growth spurt card (ProgressClient strip).
Target: ChatGPT concept `Art/UIKit/gui_16dec/group2/concepts/g2_concept_chatgpt_1.png`, recipe `g2_recipe.md`.
Backups: `ServerStorage.GuiGroup2_Before17Dec` (ShowResultCard, ResultCard, ProgressClient).

## Blind scores (fresh temp chats, "a game I found", win card PC + toast PC + toast phone)
| Round | ChatGPT | Gemini |
|---|---|---|
| before | 4.5 (win 5.4, toast 4.0/3.5, growth 4.5) | 5.0 (win 6.5, toast 4.0, growth 4.5) |
| r1 (unsaved) | 6.6 (win 7.3, toast 7.0/5.8, growth 6.4) | 4.8 (win 6.0, toast 4.5, growth 4.0) |

## r1 (17 Dec)
- **Toast:** own banner, top centre under the top bar (it sat ON the growth card in the right column, a real bug). HUD plate, 3D trophy, divider, bold Montserrat line + muted line, width from the words (240-440), 0.16 s slide + pop, quiet TopClaim("ResultToast", 2). Drops under the tutorial hint band when the band shows (Notify.BandBottom), added after the phone shot showed the overlap; not yet re-shot.
- **Win card:** 400 wide, HUD plate, the 3D trophy (100 px) breaks out of the top on a soft ember glow (`soft_glow.png`, id 72804382609935, two layers), title 34, rewards as two big tiles (HUD plate, icon + Montserrat number), CONTINUE 260x50. The card moves down so the trophy always clears the top bar (phones).
- **Growth card:** "GROWTH SPURT 4" (no % in the title), a big % at the bar's left, bar from x 60, height 70/56.

## Round 2 list (both reviewers agree, most damaging first)
1. Phone toast vs hint band: verify the BandBottom fix.
2. Growth card: % shows white, not teal (something re-colours it); empty bar low contrast; the fold "›"/"−" buttons float detached to the left of the card.
3. Win card: close X small; the coin icon reads washed out (Kit.Coin); coin number gold.
4. Toast: detail line gold (#FFD579) instead of grey.
Kept on purpose: the HUD plate (one clipped corner, ember edge) and the house colours; ChatGPT's "remove text outlines" conflicts with the kit's outline rule, so not taken yet.

## Studio notes
- save_place keeps failing ("Saving to Roblox failed", Team Create); the edits are live unsaved, like the HUD r6 edits.
- Lock lesson: release the lock by matching MY line's text, never "line 5" (another session had put its line above mine).
