-- patch v12n (store-design, 8 Dec 2026, saved v3109). Applied in Studio by multi_edit; this file records each change.
-- LimitedShop's full source is the vault copy Art/LimitedShop/LimitedShop.luau (byte-identical to Studio at v3109).

-- 1. Kit.Slab size(): Content is centred (a UIScale on Content now shrinks about the middle).
--    WAS: row.Position = UDim2.fromOffset(dx, -1)            (Art12: fromOffset(dx2, -h*0.04))
--    NOW: row.AnchorPoint = Vector2.new(0.5, 0.5) row.Position = UDim2.new(0.5, dx, 0.5, -1)
--         (Art12: UDim2.new(0.5, dx2, 0.5, -math.floor(h * 0.04)))
--    Why: v12m set the anchor from AdventClient, but size() rewrote Position to (0,0) on every resize, so at 844x390
--    every slab's words sat half a slab up-left, over the plates.

-- 2. AdventClient fitRow: removed the v12m anchor line (Kit owns it); Shrink12 reserve h*0.36 -> h*0.46 (air before
--    the slanted ends).

-- 3. Kit.TakeScreen: count the screen (screenHolds += 1; setBlur(true)) BEFORE closing the old window.
--    Why: Store -> NORTH STAR tile closed the Store first, the open count touched 0, the HUD's fade-back-in won over its
--    fade-out and RightColumn (Growth Spurt slot) stayed on top of the LimitedShop header.

-- 4. Kit.FancyTitle fit(): band count follows the words: clamp(round(chars * 0.9), 7, 9).
--    9 is the hard max: a ColorSequence takes 20 keypoints, the sliding stripes need 2 per band for n + 1 bands.
--    (15 bands threw "ColorSequence.new(): table is too long" every frame and froze every slide; caught and fixed.)
--    NorthStarTitle.Apply: bands = opts.bands (nil = Kit's count) instead of opts.bands or 7.

-- 5. LimitedShop booth (owner: "the lighting at the north star preview is awful"):
--    Ceiling + Walls CastShadow = true (the daytime sun lit the booth through them); Floor Reflectance 0.25 -> 0.08,
--    Podium 0.22 -> 0.06, Lip 0.3 -> 0.1 (they mirrored the bright sky); saveCamera() sets Lighting.Ambient and
--    OutdoorAmbient to #2A2C36 while the screen is open, restoreCamera() puts the world's values back.

-- 6. LimitedShop stat list: statRow halves wrap and grow (AutomaticSize Y, 0.5 each, no overlap, no 20/36 px rows);
--    fitStats() cuts the list at a row edge (never half a row) inside the room Kit.OnTopbar measures; StatsMore = a soft
--    fade on the cut edge while more rows are below (Glass = false so GlassClient adds no rim).
