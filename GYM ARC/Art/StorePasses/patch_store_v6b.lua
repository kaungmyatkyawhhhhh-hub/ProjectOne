-- patch_store_v6b (7 Dec 2026, store-design): small fixes after the v6 phone/PC check. APPLIED IN STUDIO already
-- (StarterPlayerScripts.StoreClient, inside the v6 do-block); this file is the record of what changed.
--
-- 1. fitTag: a perk pill never gets wider than its card. Past maxW it takes a fixed width and its words shrink
--    (TextScaled + UITextSizeConstraint 13..6). Kit.Fit cut words with "..." ("+100%..."), so it isn't used here.
local function fitTag(tag: GuiObject, maxW: number)
	task.delay(0.08, function()
		local text = tag and tag.Parent and tag:FindFirstChild("Text")
		if not text then return end
		local scale = uiScale(tag)
		if tag.AutomaticSize ~= Enum.AutomaticSize.None and tag.AbsoluteSize.X / scale <= maxW then return end
		tag.AutomaticSize = Enum.AutomaticSize.None
		tag.Size = UDim2.new(0, maxW, 0, tag.Size.Y.Offset)
		text.AutomaticSize = Enum.AutomaticSize.None
		text.Size = UDim2.fromScale(1, 1)
		text.TextWrapped = false
		text.TextTruncate = Enum.TextTruncate.None
		text.TextScaled = true
		local cap = text:FindFirstChildOfClass("UITextSizeConstraint") or New("UITextSizeConstraint", { Parent = text })
		cap.MaxTextSize, cap.MinTextSize = 13, 6
	end)
end
--    used on: the feature card's perk pills  fitTag(tag, (cellW - 20 - 4 * (n - 1)) / n)
--             each small aura card's PerkPill fitTag(pill, cellW - 12)
--
-- 2. RarityTag: hidden on a short phone card (cell height < 120; the rim colour still shows the rarity);
--    when the card is OWNED it sits at y 24, under the OWNED ribbon.
--      rt.Visible = not (card.cell.Size.Y.Offset < 120)
--      rt.Position = UDim2.fromOffset(6, if card.ownedNow then 24 else 6)
--
-- 3. AuraInfo on a short hero (phone, height < 270 after UIScale): the "Tap a card" line is hidden and the list
--    padding goes from 7 to 4, so the RARITY key isn't cut off.
--      local short = hero.AbsoluteSize.Y / uiScale(hero) < 270
--      auraInfo.Line7.Visible = not short
--      list.Padding = UDim.new(0, if short then 4 else 7)
