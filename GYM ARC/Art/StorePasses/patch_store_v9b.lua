-- store-design v9b (7 Dec): after v9 in Play, the 89x142 grid cards kept only 45% for the art (strip = name + perk chip +
-- price). The owner's ask is art ~65% clear. Grid cards now show name + price under the art; the perk chip shows on the
-- hero panel when the card is tapped (the feature card keeps its showpiece). Also: NameDepth follows the name's TextSize
-- (Kit.Fit shrinks the name later, the depth copy stayed big: "NORTH STAR" showed twice).
local SSS = game:GetService("ScriptEditorService")
local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = sc.Source
local function rep(old, new)
	local a = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 80))
	assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
	src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
end
rep([=[		local priceH = if short then 20 else 26
		local pillH = 16
		local nameH = if short then 14 else 18]=], [=[		local priceH = if card.isFeature then 26 elseif short then 20 else 22
		local pillH = 16
		local nameH = if short then 14 else 16]=])
rep([=[		elseif pill and short then
			pill.Visible = false -- (a phone card is too short for 3 lines under the art; the perk shows when it's tapped)]=],
	[=[		elseif pill and not card.isFeature then
			pill.Visible = false -- (v9b: a grid card is too short for 3 lines under the art; the perk shows on the hero panel when tapped)]=])
rep([=[			name0.Size = UDim2.new(1, -12, 0, if card.isFeature then 26 else nameH)
			y += name0.Size.Y.Offset + 5]=], [=[			name0.Size = UDim2.new(1, -12, 0, if card.isFeature then 24 else nameH)
			y += name0.Size.Y.Offset + 4]=])
rep([=[			d.FontFace, d.Text, d.TextSize, d.AnchorPoint, d.Size = name.FontFace, name.Text, name.TextSize, name.AnchorPoint, name.Size
			d.Position = name.Position + UDim2.fromOffset(0, math.max(2, math.floor(name.TextSize * 0.1)))
			d.TextColor3, d.ZIndex, d.Visible = Color3.fromHex(tint[2]), 6, name.Visible
			local ds = d:FindFirstChildOfClass("UIStroke")
			if ds then ds.Color, ds.Transparency, ds.Thickness = INK, 0, s and s.Thickness or 1.6 end]=],
	[=[			local function sync()
				d.FontFace, d.Text, d.TextSize, d.AnchorPoint, d.Size = name.FontFace, name.Text, name.TextSize, name.AnchorPoint, name.Size
				d.Position = name.Position + UDim2.fromOffset(0, math.max(2, math.floor(name.TextSize * 0.1)))
				d.TextColor3, d.ZIndex, d.Visible = Color3.fromHex(tint[2]), 6, name.Visible
				local ds = d:FindFirstChildOfClass("UIStroke")
				local ns = name:FindFirstChild("TextStroke") or name:FindFirstChildOfClass("UIStroke")
				if ds then ds.Color, ds.Transparency, ds.Thickness = INK, 0, ns and ns.Thickness or 1.6 end
			end
			sync()
			if not card.depthHooked then
				card.depthHooked = true
				for _, p in ipairs({ "TextSize", "Text", "Position", "Size", "Visible" }) do
					name:GetPropertyChangedSignal(p):Connect(sync)
				end
			end]=])
assert(loadstring(src))
SSS:UpdateSourceAsync(sc, function() return src end)
return "v9b applied"
