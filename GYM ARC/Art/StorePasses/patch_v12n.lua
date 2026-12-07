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

-- v12o (same day, saved v3118): the pack tile (NorthStarGauntlets + NorthStarPack live from north-star-pack, v3112)
-- 7. LimitedShop frameCamera: the body is framed into the free part of the screen (right of the buy/stat column,
--    under the header, above the tile row when the tiles reach under it), re-aimed on every resize (reframe, from
--    Kit.OnTopbar and root AbsoluteSize). Was: a fixed shot, so on a phone the 3-tile row covered the body.
-- 8. Tile names: 21 px, shrink just enough when the words are wider than the tile (fitName); was "NORTH STAR
--    GAUNTLETS" running off its tile. SAVE tag moved up to the PACK line (1, -6, 1, -31), off the name.
-- 9. Kit.FancyTitle fit(): a TextScaled label's stripes copy takes the words' real height (was: the copy kept the
--    label's nominal TextSize and drew a second, wrong-sized NORTH STAR).

-- v12p (saved v3121): founder review of the v12o shot: "the preview avatar is blown out ... no aura is visible"
-- 10. Booth lights: Key 9 -> 3, Rim 10 -> 4, RimRed 4 -> 2.5, Fill 0.9 -> 0.5 (warm key, cool rim, dark floor kept).
-- 11. The studio look is HELD every frame in the LimitedShopCam render step (Ambient + OutdoorAmbient #2A2C36,
--     ExposureCompensation 0, EnvironmentDiffuseScale 0.2): GymMoodClient tweens Ambient/exposure per zone and
--     DayNightClient writes OutdoorAmbient, so the one-time set in saveCamera() was back to daylight (#8794AE) seconds later.
--     saveCamera() stores exposure + env diffuse too; restoreCamera() puts all four back.
-- 12. frameCamera frames body + aura: hh = h * 1.3 from the podium (the North Star pair orbits round and above the head;
--     framing the body alone put the stars behind the header).
-- Note: the "empty bottom third" in the v12o phone shot is Studio's 1354x801 viewport below the 844x390 test rect
-- (LimitedShop Root = 1354x626 there); on a real phone the tile row sits at the bottom. Shots are cropped to the Root rect.
