-- 7 Dec 2026, store-design worker, v12d (founder review of the v12c cane row):
--  1. the cane icon was a thin line: bigger (22 px in the 31 px slab), the real currency cane art (CANE_IMAGE), Fit.
--  2. the value words keep the owner's corner rule (AnchorPoint 0.75, 0.65 at Position 1, 0) but smaller (TextSize 13), so
--     the box is narrower than the button and reads as a top-right corner tag instead of a centred title.
--  3. the blue GIFT pill -> the kit gift tile (Kit.GiftTile, yellow square, the same tile as on the Store cards), 31 x 31.
--     The space it frees goes back to the cane buttons (120 / 124 / 134).
local SES = game:GetService("ScriptEditorService")
local scr = game.StarterPlayer.StarterPlayerScripts.AdventClient
local src = scr.Source
local pairs_ = {
	{ [[				Size = UDim2.fromOffset(({ Canes150 = 110, Canes500 = 114, Canes1600 = 124 })[key] or 114, 31), Parent = packRow }, -- (v12c: fits with GIFT)]],
	  [[				Size = UDim2.fromOffset(({ Canes150 = 120, Canes500 = 124, Canes1600 = 134 })[key] or 124, 31), Parent = packRow }, -- (v12d: fits with the gift tile)]] },
	{ [[				caneIcon:SetAttribute("KeepColor", true)
]], [[				caneIcon:SetAttribute("KeepColor", true)
				caneIcon.ScaleType = Enum.ScaleType.Fit
				caneIcon.Size = UDim2.fromOffset(22, 22) -- (v12d, founder: "a tiny thin line, barely readable")
]] },
	{ [[Text = vtext, Font = "Chunky", TextSize = 17, TextColor3 = glowInk,
						Size = UDim2.fromOffset(0, 19),]], [[Text = vtext, Font = "Chunky", TextSize = 13, TextColor3 = glowInk,
						Size = UDim2.fromOffset(0, 15),]] },
	{ [[					local vtag = Kit.Text({ Name = "ValueTag", Text = vtext, Font = "Chunky", TextSize = 17,
						TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(0, 19),]], [[					local vtag = Kit.Text({ Name = "ValueTag", Text = vtext, Font = "Chunky", TextSize = 13,
						TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(0, 15),]] },
	{ [[Size = UDim2.fromOffset(0, 19), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 20, Parent = holder })]],
	  [[Size = UDim2.fromOffset(0, 15), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 20, Parent = holder })]] },
	{ [[		local giftPacks = Kit.Button("Quiet", "Gift", { Name = "GiftPacks", LayoutOrder = 10, Parent = packRow }, { height = 26, width = 74, textSize = 12, icon = "gift" })]],
	  [[		-- (v12d, founder: the blue pill was a different style from the Store's gift tiles) the same kit gift tile, row height
		local giftPacks = Kit.GiftTile({ Name = "GiftPacks", LayoutOrder = 10, Size = UDim2.fromOffset(31, 31), Parent = packRow })]] },
}
for _, p in ipairs(pairs_) do
	local a, b = string.find(src, p[1], 1, true)
	assert(a and not string.find(src, p[1], b + 1, true), "not once: " .. p[1]:sub(1, 60))
	src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
end
local f, e = loadstring(src)
assert(f, e)
SES:UpdateSourceAsync(scr, function() return src end)
return "v12d applied"

--[[ Applied 7 Dec ~17:05 UTC, saved v3076. Follow-up: Kit.Slab's fit() reset the icon to 0.9 x text size, so the 22 px
  line did nothing. Kit now takes opts.iconScale (icon only; Robux mark stays 0.9) and AdventClient passes iconScale = 1.45
  (the manual Size line removed). ]]
