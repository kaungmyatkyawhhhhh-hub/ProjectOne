# GUI modern pass, group 2: cards and toasts (17 Dec 2026)

Pieces: the toast (ShowResultCard.Toast), the win/lose card (ResultCard), the growth spurt card (ProgressClient strip).
Target: ChatGPT concept `Art/UIKit/gui_16dec/group2/concepts/g2_concept_chatgpt_1.png`, recipe `g2_recipe.md`.
Backups: `ServerStorage.GuiGroup2_Before17Dec` (ShowResultCard, ResultCard, ProgressClient).

## Blind scores (fresh temp chats, "a game I found", win card PC + toast PC + toast phone)
| Round | ChatGPT | Gemini |
|---|---|---|
| before | 4.5 (win 5.4, toast 4.0/3.5, growth 4.5) | 5.0 (win 6.5, toast 4.0, growth 4.5) |
| r1 (saved after the Team Create restart) | 6.6 (win 7.3, toast 7.0/5.8, growth 6.4) | 4.8 (win 6.0, toast 4.5, growth 4.0) |
| r2 (v4291-4293) | 7.4 (win 7.7, toast 7.9, growth 7.1 PC / 6.8 phone) | 5.0 (win 5.5, toast 5.0, growth 4.5) |
| r3 (v4300) | 7.4 (win 7.7, toast 7.9, growth 6.6) | 5.7 (win 6.5, toast 6.0, growth 4.5) |
| r4 (v4307-4309) | 7.1 (win 7.3, toast 7.4, growth 6.6) | 4.5 (win 5.5, toast 4.5, growth 3.5) |
| r5 (v4316, card shot at 47%) | 7.5 (win 7.7, toast 7.9, growth 6.8) | 6.2 (win 6.2, toast 6.5, growth 5.8) |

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

## r2 (17 Dec, v4291-4293)
- Growth %: teal kept (KeepColor/KeepFont attributes; a theme pass had turned it white).
- Fold tab and the card pager moved 4 px to sit flush on the card.
- Win card: X 32 -> 40; the coin is the 3D coin image, the coin number gold #FFD579.
- Toast: second line gold #FFD579 (Strong); never above y 58 (on phone BandBottom gave a tiny value and the toast sat on the top bar).
- Bug I made and fixed in the same hold: KeepColor set on toastDetail before it existed (v4291 toast errored; fixed v4292).
- Studio note: in a fresh Play the intro cutscene holds the camera Scriptable = a moment, so toasts correctly wait.

## Round 3 list
1. Fold buttons still read detached (both): dock them on the card's left edge as one strip, or put the fold inside the card.
2. Win card: a dim backdrop (black ~40%) behind the modal; the X inside the card corner (12 px inset), not on the edge; a backing under the trophy (both suggest a badge plate).
3. Growth card at 0%: the lit stub reads as "misleading" (ChatGPT). The owner's 6 Dec rule wants a stub so the bar never looks broken: keep, unless the owner says otherwise.
4. Toast: a thin ember/gold accent so it reads as a win event (no coloured strip: an ember corner glint like the plate trim instead).

## r3 (17 Dec, v4300)
- Fold tab and pager docked on the growth card (11 px; the plate art sits ~6 px inside each frame).
- Win card: dim backdrop (black, 0.55 transparency, fades in 0.2 s); X inside the corner (18/16 px inset).
- Toast: a warm soft glow (soft_glow.png, #F1A452) behind the trophy as the win accent (no strip).
- Capture note: the toast's AbsolutePosition reads inside the safe-area root (y ~2 while on screen); check `ResultToast.Enabled`, not the y.

## Round 4 list: the growth card is now the whole gap (ChatGPT 6.6, Gemini 4.5; win/toast are 7.7-7.9 / 6.0-6.5)
1. Both: the separate `>` and `-` buttons beside the card still read detached. One collapse control INSIDE the card's top-left/top-right corner, or none.
2. Both: the big green up-arrow reads as a generic upgrade icon. Drop it or make it part of the gauge.
3. ChatGPT: the lit stub at 0% contradicts "0%". The owner's 6 Dec rule wants a stub so the bar never looks broken: ask the owner, or show the stub only above 0%.
4. Bigger numbers: % ~24 px, a wider continuous gauge across the card.
5. Win card (Gemini): trophy halo reads as a dark cutout; reward tiles taller (~88 px) with a bigger number.

## r4 (17 Dec, v4307-4309; Replan's decisions)
- Growth card: the fold `−` is a glyph inside the card's top-right corner (its plate shows only when folded); the pager `›` a glyph in the bottom-right corner (RightColumn: cardHeight from the shown card); the end arrow off; % 26 px; bar (72,30) width (1,-104).
- At exactly 0%: no stub, the empty outlined track (Replan's middle option for the owner's 6 Dec rule).
- Trap repeated: a `--` comment at the end of a one-line function swallowed its `end` (compile error, nothing written). Notes go on their own line.

## What r4 shows
- Both scores fell although the win card and the toast did not change at all (win 7.7 -> 7.3, 6.5 -> 5.5): run-to-run noise is about +-0.5 (ChatGPT) and +-1 (Gemini).
- The empty 0% track is the new worst thing for both ("looks like an empty placeholder", "barely registers against the dark card").
- Gemini keeps asking for a gold left accent strip on the toast (the no-coloured-strips rule) and bevelled/gradient tiles; it has never passed 6 on this group.
- Next, if Replan wants round 5: shoot the growth card mid-spurt (e.g. 45%: a fresh spurt sits at 0% only for a moment), give the empty track a lighter inset (#2A3038 notches on #14181D) so it reads as a gauge, and the next spurt's reward (+height) as text on the card.

## r5 (18 Dec, v4316; Replan: shoot mid-spurt)
- Growth card track: a lighter steel inset (#14181D -> #20262E -> #343C47, rim #4A5260, notches #0B0E12), this bar only.
- Shot at a real 47% on temp data with the game's own `TestMuscleShare = 0.45` (no faked UI). Win card unchanged since r4 (r4 shots reused).
- Both best-ever on this group, still under 8. Growth card 6.8 / 5.8 is still the lowest piece.

## Round 6 list (if wanted)
1. Win card (both): more bottom room under CONTINUE (18 px padding, 16 px gap; panel +20 px); X a little further in (12 px).
2. Win card (Gemini): reward icons crisper/bigger (32 px), numbers 20+ px bold.
3. Growth card (both): "utilitarian": title smaller and grey (#9CA3AF), % stays big teal; fewer, fatter segments (8).
4. Gemini again asks for an accent bar on the toast (top edge this time). The no-coloured-strips rule stands.

## 18 Dec: owner "Growth card is bad" -> rebuilt (v4321-4323)
Review scores were not the owner's eye: five rounds of reviewer-led fixes had stripped the card down (no icon, bare glyphs, battery bar). Rebuilt to a ChatGPT paintover target: 3D arm + up arrow, divider, title, 24 px %, barbell gauge (painted plate caps), fold/next as kit plates inside. Sheet: `GYM ARC/Art/UIKit/gui_16dec/group2/growth_r6/growth_before_after.jpg`. Not yet re-reviewed blind; owner's look first.

## 18 Dec: barbell gauge fixed (v4367; owner: "the weights are facing wrong side ... positioned wrongly")
- Old caps: biggest plate on the outside, the bar ran 12 pt into each plate set, and the 9-slice drew only the top half of the caps (dark lower halves on a dark card looked cut off).
- New art `growth_r6/make_barbell_caps_v2.py` -> `barbell_caps_v2b.png` (rbxassetid://139108129043134): from each end inward a sleeve stub, collar, small plate, BIG plate nearest the middle, inner collar; right = exact mirror (asserted); lighter plate bottoms with a lit bottom edge.
- `ProgressClient`: `BarbellCaps` is now a Frame with two plain ImageLabels (Left/Right, ImageRect 46x64 each, 23x30 pt); the fill bar (150,34) width (1,-204) starts past the inner collar and runs only between them.
- Checked in Play on temp data: PC 47%, PC 0%, phone 844x390 47%. Sheet: `growth_r6/barbell_fix_zoom.jpg`.
