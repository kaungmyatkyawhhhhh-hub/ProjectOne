# patch v12t plan (store-design, next hold after plates-vip + north-star v7)

Owner items (8 Dec, via founder):
1. "if the text dont fit rn, it goes to the unfitted text for like 300 millisecond"
2. "the texts here like 2x EXP and stuff keeps flickering and its annoying"
3. "there is still so many placeholders in the shop (the golden yellow frame label with gradient)"
4. "this dont look like blade ball's style" (Buy + Gift pair)
5. "i can almost not see the robux icon"

## Root causes found (read-only, v3136)
- Kit.Fit sets `TextSize = maxSize` at once, then measures in the NEXT layout step (GetTextBoundsAsync yields, so it can't be
  synchronous). A label not laid out yet retries every 0.25 s = the ~300 ms unfitted flash.
- Every Store refresh (coin ticks) calls Kit.Fit again on the same labels (StoreClient `label()` helper, the aura card
  `Kit.Fit(name, name.TextSize, 9)`), which snaps them back to full size for a frame = the flicker on 2X EXP etc.
- The AURA BOOSTS list destroys and rebuilds all rows on every refresh.
- Kit.Slab Gold/Green/Grey/Red/Navy use the ChatGPT pill art (SLAB_ART12: outline ring, lip, gloss). Kit.GiftTile is ChatGPT
  art (black ring). Blade Ball: flat slab, 15 deg, 3 px corners, no border/lip/gloss, faint stripes, white FredokaOne text
  stroked in the slab's own ink.
- The Robux icon everywhere is one image: `Config.UI["robux"]` (132174906835375), a thin outline glyph.

## Fixes
- Kit.Fit: first fit hidden (TextTransparency + UIStroke stashed, restored only if still 1) until measured; refits keep the
  fitted size (shrink-only at once); Text change on a never-fitted label re-hides; not parented / not laid out = retry, after
  20 tries show anyway. Viewport refit: immediately + again at 0.1 s. Check Layout.Set writes at once (else show after it).
- StoreClient AURA BOOSTS rows: signature (aura id + owned) -> rebuild only when it changes.
- Kit.Slab FLAT12 styles with the new art (Art/UIKit/flat_8dec/ids.md): Gold (#FFE654->#FFC000, ink #452300, slab15),
  Green price bar (#65ED32->#23B817, ink #10270B, bar5), Grey (slab15), Red tag (#FF1828, slab15, no stripes), Navy timer
  (#142F5C, bar5), Blue single (#3FA2FF->#1C6FE0, ink #06204A, slab15). Upright FredokaOne, stroke 7%.
  SetSlabStyle swaps image + colours + ink. Cane-row styles (*Cane, *Half, BlueSquare) stay (owner-approved mock).
- Kit.GiftTile: tile5 body tinted like its slab, solid gift icon (fill + ink outline), white "Gift" upright, ink stroke.
- Robux: `Config.UI["robux"]` -> robux_fill 121957453759639; Pieces.Icon("robux") gets an "Ink" child (robux_outline
  98904863126055) tinted dark; icon 90% of text height in Kit.Slab.
- Gold placeholders: inventory in Play (BEST SELLER bestTag Kit.Badge, 1/6 SET chip, hero GIFT button, Kit.Tag gold
  pills: MOST BOUGHT / Badge / LIMITED / perk pills) -> Kit.SlantTag / flat badge (tile5/bar5 art), before/after close-up grid.

## Verify
- video_capture ~10 s with coins ticking on PASSES + AURAS, every tab switch, a live resize: no frame with unfitted or
  blinking text (frame-diff per label crop).
- Mock vs Blade Ball: Art/UIKit/flat_8dec/mock_vs_bladeball.png; in-game crop beside it at 844 and 1920.

## Added 8 Dec (founder)
- Buy/Gift = flat kit v3 (Art/UIKit/flat_8dec/ids.md "v3 = INSTALL SET"). Gift word hidden when it would render under ~9 px; icon grows.
- Picked card: outline + HeroSoftGlow (81131895241307, Rect 72,72,184,184) tinted, slow pulse.
- Sweep: StoreClient ~2071 green Owned tick on pass icons, ~2197 red dot on the AURAS tab: thin-ring circles -> drawn tick / kit badge.
- Scope split with ui-polish: they own Kit.Tag/Badge/Chip/PricePill/RarityTag/Theme; I own Kit.Fit, Slab, SetSlabStyle, SlantTag, GiftTile, Config.UI robux + Pieces robux ink.

## APPLIED 8 Dec (saved v3152, not published)
- Fit flash: Kit.Fit hides a label (text + strokes transparent) until its first measured fit (FitDone), then shows it; refit on viewport runs at once + 0.1 s later. 4 frames after each of 5 tab switches: no unfitted text.
- Flicker: refresh no longer refits/rebuilds; AURA BOOSTS rows rebuild only when their signature (aura id + owned) changes. Strip frame-diff max 0.5 over 640 frames.
- Buy/Gift v3 flat: Kit.Slab Gold/Green/Grey/Blue/Red/Navy = flat slanted body (bar for Green/Navy price bars), faint stripes, flatSeq gradient, heavy italic white->grey words, Fit12 UIScale into the padded box (10% sides from the slant, 15% top/bottom, text <= 62% h). Kit.GiftTile flat, word hidden under 9 px (icon grows). LimitedShop (NORTH STAR window) uses Kit.Slab/GiftTile, so it got the same look.
- Robux: Config.UI robux = robux2_fill 74313186641555 + UI.RobuxInk 111422411342319 (outline parent, white ring child), Kit.RobuxMark + Pieces robux path.
- Picked card: outline + Glow10 tinted, Pulse12 slow pulse (0.8 s), ReducedMotion = static.
- Sweep: Owned tick = Pieces.Icon check (no ring); AURAS LimitedDot = tile art with red flatSeq (no thin ring).
- Gold chips (1/6 SET, hero GIFT) left as Kit.Button Gold (kit buttons, not code-drawn pills); Kit.Tag/Badge pills belong to ui-polish.
- Shots: Screenshots/store_v12_2026-12-07/v12t_after_{844_passes,1920_passes,1920_auras,1920_northstar}.jpg (before: v12s_after_*).

## v12u APPLIED 8 Dec (saved v3167, not published), founder review of v12t
- One Buy per window: detail panel Buy = Kit.Slab Green (Buy + price), Gift = Kit.GiftTile 42 px beside it (wide = gift + word in a row when owned). Kit.SetButton drives slabs / gift tiles (slabSet12 registry, Gift12 attribute). Feature pass card = green price bar only, gift in the top corner like the grid.
- NORTH STAR window: stats panel opaque (0.04). The v12t overlap came from opening LimitedShop from execute_luau (a separate module cache, so Kit.TakeScreen didn't see the Store); a real tap closes the Store (Kit.TakeScreen -> activeModal.close()).
- 844 labels: art shrinks to the room above the label rows; perk lines that repeat the art (2X EXP, 2X COINS, 2X CANES, AUTO REPS) removed.
- Checked: 7 sizes (667x375 .. 1920x1080) switched live with the Store open: 0 art/label overlaps, Buy/Gift never touch, no real text overflow. Shots: Screenshots/store_v12_2026-12-07/v12u_*.jpg.
- Note: StoreClient is >200k chars: edit it with multi_edit, never Source assignment (fails).

## v12v APPLIED (8 Dec, saved v3190), owner: "the preview is so small and the buttons are so big"
- Left column = 38% of the width (250-470 UI): stats on top (5 rows at 844, 7 at 1920), the Buy/Gift row (46 UI, the Store panel's size), then 3 compact tiles (kind word AURA / GAUNTLETS / PACK; the header already says NORTH STAR; the per-tile timer hides, GONE IN is in the header).
- No picture chip inside the Owned/Buy slab.
- The body gets the whole right side, header to bottom: ~2x the v12u height at 844 (~2.3x at 1920 vs the v12u body without its wings). Framing: hh = h*1.14 (was 1.3), no 4% pad, the bottom is the window's own bottom (works in the TestPhoneSize emulation too). A full 2.5x would push the stars into the header.
- Checked: 667x375, 740x360, 844x390, 932x430, 1024x768, 1366x768, 1920x1080 + live resize: 0 overlaps, 0 clipped tile text, console clean.
- Shots: Screenshots/store_v12_2026-12-07/v12v_844_side_by_side.jpg, v12v_1920_side_by_side.jpg (+ v12v_*_northstar_raw.jpg).
