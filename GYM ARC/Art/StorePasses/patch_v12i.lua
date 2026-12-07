-- 8 Dec 2026, store-design worker, v12i: the cane row to the owner's v2 target (Research/shop_buttons_2026-12-07/
-- owner_cane_row_TARGET_v2_bottom.webp, the BOTTOM row): no snow, value labels on coloured slanted plates (+10% BONUS gold
-- words on green, +30% BEST VALUE rainbow conveyor on purple), a soft neon line under each button in its colour, coloured
-- Robux hexes, the row on a navy panel with a thin glowing blue border.
local SES = game:GetService("ScriptEditorService")
local function patch(scr, pairs_)
	local src = scr.Source
	for _, p in ipairs(pairs_) do
		local a, b = string.find(src, p[1], 1, true)
		if not (a and not string.find(src, p[1], b + 1, true)) then error(scr.Name .. " not once: " .. p[1]:sub(1, 70)) end
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
	end
	local f, e = loadstring(src)
	if not f then error(scr.Name .. ": " .. tostring(e)) end
	return function() SES:UpdateSourceAsync(scr, function() return src end) end
end
local w = {}
table.insert(w, patch(game.ReplicatedStorage.Shared.UI.Kit, {
	{ [=[gift = "rbxassetid://137201280687163" }]=], [=[gift = "rbxassetid://137201280687163",
	-- (v12i, owner's v2 target) coloured label plates, the neon line under a button (white, tinted), the navy row panel
	plateGreen = "rbxassetid://108638840518730", platePurple = "rbxassetid://122600196960797", plateRect2 = Rect.new(90, 88, 934, 92), plateH2 = 181,
	glowLine = "rbxassetid://111528915090123", panel = "rbxassetid://116983247375888", panelRect = Rect.new(40, 40, 216, 216) }]=] },
}))
table.insert(w, patch(game.StarterPlayer.StarterPlayerScripts.AdventClient, {
	{ [=[137201280687163 }) do add(]=], [=[137201280687163, 108638840518730, 122600196960797, 111528915090123, 116983247375888 }) do add(]=] },
	-- the navy panel behind the row
	{ [=[	local CA = Kit.CaneArt12
	local function caneDress(slab, tint, snow)]=], [=[	local CA = Kit.CaneArt12
	-- (v12i, owner's v2 target) the row sits on a dark navy panel with a thin glowing blue border
	if CA and CA.panel then
		New("ImageLabel", { Name = "PacksPanel12", BackgroundTransparency = 1, Image = CA.panel, ScaleType = Enum.ScaleType.Slice,
			SliceCenter = CA.panelRect, SliceScale = 0.42, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 7),
			Size = UDim2.new(1, 14, 0, 50), ZIndex = 0, Parent = rewardsPage })
	end
	local function caneDress(slab, tint, glow)]=] },
	-- no snow: a neon line under the button instead
	{ [=[		if snow and CA then
			local right = snow == "R"
			New("ImageLabel", { Name = "Snow12", BackgroundTransparency = 1, Image = if right then CA.snowR else CA.snowL, ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(if right then 0.82 else 0.12, 0.3), Position = UDim2.fromScale(if right then 0.9 else 0.1, 0),
				Size = UDim2.fromScale(0.3, 0.62), ZIndex = 21, Parent = slab })
		end]=], [=[		-- (v12i, owner's v2 target: no snow) a soft neon line along the bottom edge, in the button's own colour
		if glow and CA and CA.glowLine then
			New("ImageLabel", { Name = "Glow12", BackgroundTransparency = 1, Image = CA.glowLine, ImageColor3 = glow, ScaleType = Enum.ScaleType.Stretch,
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(0.82, 0, 0, 12),
				ZIndex = (slab.ZIndex or 1) + 3, Parent = slab })
		end]=] },
	{ [=[			caneDress(button, ({ Canes150 = Color3.fromHex("#E2F2FF"), Canes500 = Color3.fromHex("#F2E4FF"), Canes1600 = Color3.fromHex("#FFE4F2") })[key],
				({ Canes150 = "L", Canes1600 = "L" })[key])]=],
	  [=[			caneDress(button, ({ Canes150 = Color3.fromHex("#6FD2FF"), Canes500 = Color3.fromHex("#D9A6FF"), Canes1600 = Color3.fromHex("#FF9AD2") })[key],
				({ Canes150 = Color3.fromHex("#7FDBFF"), Canes500 = Color3.fromHex("#E1A2FF"), Canes1600 = Color3.fromHex("#FF8AD0") })[key])]=] },
	{ [=[		caneDress(holiday, Color3.fromHex("#FFF8D8"), "R")]=], [=[		caneDress(holiday, Color3.fromHex("#FFB52E"), Color3.fromHex("#FFE58A"))]=] },
	{ [=[		caneDress(giftPacks, nil, nil)]=], [=[		caneDress(giftPacks, nil, Color3.fromHex("#7FDBFF"))]=] },
	-- the value labels: a coloured plate whose bottom tucks just above the button's top edge
	{ [=[					local vbox = New("Frame", { Name = "ValueBox", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.75), Position = UDim2.fromScale(if best then 0.76 else 0.62, 0),
						Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 20, Parent = holder })]=],
	  [=[					-- (v12i, owner's v2 target) a solid coloured slanted plate (green +10%, purple +30%) above the button, its bottom
					-- tucked just over the button's top edge
					local vbox = New("Frame", { Name = "ValueBox", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.44, 0, 0, -4),
						Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 20, Parent = holder })]=] },
	{ [=[						local plate = New("ImageLabel", { Name = "Plate12", BackgroundTransparency = 1, Image = CA.plate, ScaleType = Enum.ScaleType.Slice,
							SliceCenter = CA.plateRect, SliceScale = 26 / CA.plateH, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(if best then 0.76 else 0.62, 0, 0, -4),
							Size = UDim2.fromOffset(40, 26), ZIndex = 19, Parent = holder })]=],
	  [=[						local plate = New("ImageLabel", { Name = "Plate12", BackgroundTransparency = 1, Image = if best then (CA.platePurple or CA.plate) else (CA.plateGreen or CA.plate),
							ScaleType = Enum.ScaleType.Slice, SliceCenter = CA.plateRect2 or CA.plateRect, SliceScale = 27 / (CA.plateH2 or CA.plateH),
							AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.44, 0, 0, -1), Size = UDim2.fromOffset(40, 27), ZIndex = 19, Parent = holder })]=] },
	{ [=[							plate.Size = UDim2.fromOffset(math.floor(vbox.AbsoluteSize.X / math.max(sc, 0.01)) + 26, 26)]=],
	  [=[							plate.Size = UDim2.fromOffset(math.floor(vbox.AbsoluteSize.X / math.max(sc, 0.01)) + 34, 27)]=] },
	{ [=[					glowCopy:SetAttribute("KeepColor", true)]=], [=[					glowCopy:SetAttribute("KeepColor", true)
					glowCopy.Visible = false -- (v12i: the words sit on a plate now, no glow behind them)]=] },
	{ [=[					if Kit.ConveyorText then Kit.ConveyorText(vtag) end]=],
	  [=[					-- (v12i, owner 8 Dec: "make the +30% BEST VALUE rainbow conveyor effect animation") +30% runs the Kit rainbow
					-- (the same as CUSTOM LIFT VFX; still under Reduced Motion); +10% BONUS is bold yellow-gold on its green plate
					if best and Kit.ConveyorText then Kit.ConveyorText(vtag) else vtag.TextColor3 = Color3.fromHex("#FFE14A") end
					vtag.TextStroke.Thickness = 2.4]=] },
}))
for _, f in ipairs(w) do f() end
return "v12i applied"
