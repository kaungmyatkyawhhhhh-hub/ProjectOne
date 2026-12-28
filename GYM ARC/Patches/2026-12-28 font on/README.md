# Font and gold bar on (saved v5336, 28 Dec)
Owner, 28 Dec: "Yes, do it". `Config/GlowUI` Switch: `IconFont` and `IconMaxBar` = true. **Oswald back: `IconFont = false`.** Read the switch with `GlowUI.On("IconFont")`, never `GlowUI.IconFont` (nil: my first two fixes did nothing).

Fixed for the wider letters: shop small cards' right margin, words on buttons (Settings 6'6", Genetics), coach quote in Trainers (two lines), PUMP word under the lifting screen on 568x320.

FULL 29 pass, 1 fail (`apart`, two gym people, comes and goes). Separate checker: pictures outside the vault (side-session notes, `font_on_28dec`), taken BEFORE the quote and PUMP fixes.

Seen, not fixed: 568x320 Supplements window wider than the screen (same with Oswald); 844x390 quest card over the bottom of the big "LB" number; Settings row names differ in size; Skins names tiny on 568x320; Hall of Fame window not seen by the checker.

Tools: `check_windows.luau`, `setup.luau`.

## v5338: name tags and no train-together
`NameplateClient`: rank word x0.8 (RANK_SCALE), name 0.36 to 0.5 studs, gene line 0.3 to 0.46, Montserrat Black, dark outline, gene tone brightened. Partner feature removed; `PartnerService` / `PartnerClient` / `PartnerPanel` keep only the crew weekly goal. SHORT 16/16.
