-- Two small blocks outside `modules/`, already in the place (27 Dec). Kept here so the look can be put back by hand.
-- 1) Shared/Config/LiftRanks, just before `return LiftRanks`: every rank wears its own real badge
if require(script.Parent.GlowUI).On("IconLookA") then
	local Real = require(script.Parent.IconArt).Real
	for _, rank in ipairs(LiftRanks.Ranks) do
		local badge = Real["rank_" .. rank.id]
		if badge and badge ~= "" then rank.image = badge end
	end
end
-- 2) Shared/UI/GlowStore, in robuxRow, after `local w = widthOf(text, size) + 4` (and the Robux sign stands at -(seen + gap) / 2):
local seen = if skin and M.A and robux then w * 0.74 else w -- (look A: narrower letters, the sign stands close to its number)
