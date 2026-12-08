-- CLIMB KIT PASS (8 Dec 2026). Owner on the Climb redesign: "u see the STEP 1, STEP 2, it still uses the placeholder look
-- that i mentioned so many times" + "use roblox studio glow with outline ... only outline looks bad". Rule: no code-drawn
-- pill / panel (Frame + UIGradient + UIStroke + UICorner) anywhere; kit art only. Also the 4 Christmas rows of ui-polish's
-- placeholder sweep (GYM ARC/Progress/2026-12-08 Placeholder sweep.md rows 1-4).
--   STEP tags      -> Kit.SlantTag (the Blade Ball slanted tag art), BlueHalf for the ice steps, GoldHalf for the top
--   selected card  -> thin outline + the kit's HeroSoftGlow 9-slice (rbxassetid://81131895241307) in the step colour,
--                     pulsing 0.15 <-> 0.45 over 1.4 s (still when Theme.ReducedMotion())
--   page backing   -> Theme.Panel hud_box (no coded gradient frame); the coded snowflake dots go
--   snow pedestal  -> a white SoftGlow light pool under the prize (image art, no coded mound)
--   altitude nodes -> flat kit tile (tile5_body) diamonds with an ink tile behind, no coded circles
--   sweep 4  Saturday iron panel  -> Theme.Panel hud_box / hud_box_gold
--   sweep 3  mini calendar page   -> flat kit tile5_body page + bar5_body red month band; "mine" = a gold kit tile behind
--   sweep 1  gift dot             -> the kit's drawn gift icon (Kit.GiftArt12.icon), no coded circle
--   sweep 2  calendar hint glyph  -> Config.UI.Icon3D drawn icon (coin / cup-soda / trophy / sparkles / gift)
local SES = game:GetService("ScriptEditorService")
local m = game.StarterPlayer.StarterPlayerScripts.AdventClient
local src = m.Source
local function rep(a, b)
	local s, e = string.find(src, a, 1, true)
	assert(s, "not found: " .. a:sub(1, 80))
	assert(not string.find(src, a, e + 1, true), "twice: " .. a:sub(1, 80))
	src = string.sub(src, 1, s - 1) .. b .. string.sub(src, e + 1)
end

-- kit art handles used below (one place)
rep("local CLIMB_GOLD = Color3.fromHex(\"#F2B51F\")\n", [[local CLIMB_GOLD = Color3.fromHex("#F2B51F")
-- (8 Dec kit pass) the kit's own art, never coded pills: the selected-card soft glow (store-design's HeroSoftGlow 9-slice),
-- the flat kit tile + bar (GYM ARC/Art/UIKit/flat_8dec/ids.md)
local KIT_GLOW = { id = "rbxassetid://81131895241307", rect = Rect.new(72, 72, 184, 184), extra = 78, slice = 0.7 }
local KIT_TILE = { id = "rbxassetid://130962253255554", rect = Rect.new(100, 100, 156, 156) }
local KIT_BAR = { id = "rbxassetid://77405234312948", rect = Rect.new(300, 127, 724, 129) }
local function kitImage(art, props)
	props.BackgroundTransparency = 1
	props.Image = art.id
	props.ScaleType = Enum.ScaleType.Slice
	props.SliceCenter = art.rect
	return New("ImageLabel", props)
end
local function reducedMotion(): boolean
	local ok, on = pcall(function() return Theme.ReducedMotion and Theme.ReducedMotion() end)
	return ok and on == true
end
]])

-- page backing: the kit panel, no coded gradient frame + stroke; no coded snowflake dots
rep([[New("Frame", { Name = "Backing", BackgroundColor3 = Color3.fromHex("#0F1D30"), BackgroundTransparency = 0.04, Position = UDim2.fromOffset(-4, -4),
	Size = UDim2.new(1, 8, 1, 6), ZIndex = 0, Parent = climbPage }, {
	New("UICorner", { CornerRadius = UDim.new(0, 12) }),
	New("UIStroke", { Color = ICE, Transparency = 0.7, Thickness = 1.5 }),
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#BFE9FF"), Color3.new(0.55, 0.55, 0.6)) }),
})
do -- a few snowflakes in the header band, right of the title (quiet, never under text)
	for i = 1, 7 do
		local sz = 3 + (i % 3) * 2
		New("Frame", { Name = "Flake" .. i, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.35 + (i % 2) * 0.2, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.62 + 0.36 * ((i * 0.37) % 1), 0, 0, 8 + ((i * 13) % 30)), Size = UDim2.fromOffset(sz, sz), ZIndex = 0, Parent = climbPage },
			{ New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	end
end
]], [[Theme.Panel({ Name = "Backing", Piece = "hud_box", Position = UDim2.fromOffset(-4, -4), Size = UDim2.new(1, 8, 1, 6), ZIndex = 0, Parent = climbPage })
]])

-- selected card: a thin outline + the kit soft glow behind the card, pulsing (still with reduced motion)
rep([[	local focus = New("Frame", { Name = "Focus", BackgroundTransparency = 1, Position = UDim2.fromOffset(-3, -3), Size = UDim2.new(1, 6, 1, 6), ZIndex = 1, Visible = false, Parent = col }, {
		New("UICorner", { CornerRadius = UDim.new(0, 16) }),
		New("UIStroke", { Name = "Edge", Color = if item.top then CLIMB_GOLD else ICE, Thickness = 3 }),
	})
	New("ImageLabel", { Name = "Halo", Image = UIConfig.SoftGlow, ImageColor3 = if item.top then CLIMB_GOLD else ICE, ImageTransparency = 0.55, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.35, 1.2), ZIndex = 0, Parent = focus })]],
[[	local focusColor = if item.top then CLIMB_GOLD else ICE
	local focus = New("Frame", { Name = "Focus", BackgroundTransparency = 1, Position = UDim2.fromOffset(-2, -2), Size = UDim2.new(1, 4, 1, 4), ZIndex = 1, Visible = false, Parent = col }, {
		New("UICorner", { CornerRadius = UDim.new(0, 14) }),
		New("UIStroke", { Name = "Edge", Color = focusColor, Thickness = 2 }),
	})
	local halo = kitImage(KIT_GLOW, { Name = "Halo", ImageColor3 = focusColor, ImageTransparency = 0.3, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, KIT_GLOW.extra, 1, KIT_GLOW.extra), SliceScale = KIT_GLOW.slice, ZIndex = 0, Parent = focus })
	local pulse = TweenService:Create(halo, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { ImageTransparency = 0.45 })
	focus:GetPropertyChangedSignal("Visible"):Connect(function()
		if focus.Visible and not reducedMotion() then
			halo.ImageTransparency = 0.15
			pulse:Play()
		else
			pulse:Cancel()
			halo.ImageTransparency = 0.3
		end
	end)]])

-- the prize stands in a pool of white light (image art), not on a coded mound
rep([[	New("Frame", { Name = "Pedestal", BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.new(0.9, 0, 0, 34), ZIndex = 4, Parent = stage }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.35, Thickness = 1.5 }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.45, Color3.fromHex("#E4F4FF")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#6FA9D0")) }) }),
	})]],
[[	New("ImageLabel", { Name = "Pedestal", Image = UIConfig.SoftGlow, ImageColor3 = Color3.new(1, 1, 1), ImageTransparency = 0.15, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, 0, 0, 40), ZIndex = 4, Parent = stage })]])

-- STEP tags: the kit's slanted tag art (Blade Ball LIMITED tag)
rep([[	Kit.RarityTag("STEP " .. i, if item.top then CLIMB_GOLD else color, { Name = "StepTag", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(0, 22), ZIndex = 8, Parent = col }, { textSize = 14, pad = 12, star = item.top, top = item.top })]],
[[	Kit.SlantTag("STEP " .. i, if item.top then "GoldHalf" else "BlueHalf", { Name = "StepTag", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(92, 26), ZIndex = 8, Parent = col })]])

-- altitude nodes: flat kit tiles turned to diamonds (an ink tile behind = the outline), not coded circles + strokes
rep([[	altNodes[i] = New("Frame", { Name = "Node" .. i, BackgroundColor3 = Color3.fromHex("#1B2A3E"), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new((i - 0.5) / CLIMB_N, 0, 1, -13), Size = UDim2.fromOffset(18, 18), ZIndex = 20, Parent = altRow }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = c, Thickness = 2.5 }),
	})]],
[[	-- (8 Dec, owner on thin-ring nodes: "very placeholder") each step's own prize, small, on the track: grey until reached
	altNodes[i] = New("ImageLabel", { Name = "Node" .. i, Image = it.image or UIConfig.Icon3D.gift, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new((i - 0.5) / CLIMB_N, 0, 1, -14), Size = UDim2.fromOffset(32, 32), ZIndex = 20, Parent = altRow })
	altNodes[i]:SetAttribute("KeepColor", true)]])
rep([[		if node then node.BackgroundColor3 = if lit then (if item.top then CLIMB_GOLD else ICE) else Color3.fromHex("#1B2A3E") end]],
	[[		if node then
			node.ImageColor3 = if lit then Color3.new(1, 1, 1) else Color3.fromHex("#5C6878")
			node.ImageTransparency = if lit then 0 else 0.25
		end]])

-- SWEEP 4: the Saturday iron panel = the kit panel
rep([[local function ironPanel(props, rim: Color3)
	local holder = New("Frame", props)
	holder.BackgroundTransparency = 1]], [[local function ironPanel(props, rim: Color3)
	-- (8 Dec, placeholder sweep row 4) the kit panel, not a coded steel card (gradient + stroke rim + inner ring)
	props.Piece = "hud_box"
	local panel = Theme.Panel(props)
	if true then return panel, panel end
	local holder = New("Frame", props)
	holder.BackgroundTransparency = 1]])

-- SWEEP 3: the mini calendar page = flat kit tile + bar art
rep([[	local pg = New("Frame", props, {
		New("UICorner", { CornerRadius = UDim.new(0, 7) }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#FFFFFF"), Color3.fromHex("#DCD6CA")) }),
	})
	pg.BackgroundColor3 = Color3.new(1, 1, 1)
	pg:SetAttribute("Glass", false)
	local rim = New("UIStroke", { Name = "Rim", Color = Color3.fromHex("#080A0E"), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = pg })
	local top = New("Frame", { Name = "Month", BackgroundColor3 = Color3.fromHex("#C8202B"), Size = UDim2.new(1, 0, 0, 17), ZIndex = (props.ZIndex or 1) + 1, Parent = pg },
		{ New("UICorner", { CornerRadius = UDim.new(0, 7) }) })
	New("Frame", { Name = "Square", BackgroundColor3 = Color3.fromHex("#C8202B"), BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -7), Size = UDim2.new(1, 0, 0, 7),
		ZIndex = (props.ZIndex or 1) + 1, Parent = top })]],
[[	-- (8 Dec, placeholder sweep row 3) flat kit art: an ink tile (the rim), the paper tile on it, a red kit bar for the month
	local z = props.ZIndex or 1
	local pg = New("Frame", props)
	pg.BackgroundTransparency = 1
	local rim = kitImage(KIT_TILE, { Name = "Rim", ImageColor3 = Color3.fromHex("#080A0E"), Position = UDim2.fromOffset(-2, -2), Size = UDim2.new(1, 4, 1, 4),
		SliceScale = 0.12, ZIndex = z, Parent = pg })
	rim:SetAttribute("KeepColor", true)
	local paper = kitImage(KIT_TILE, { Name = "Paper", ImageColor3 = Color3.fromHex("#F4EFE6"), Size = UDim2.fromScale(1, 1), SliceScale = 0.1, ZIndex = z + 1, Parent = pg })
	paper:SetAttribute("KeepColor", true)
	local top = kitImage(KIT_BAR, { Name = "Month", ImageColor3 = Color3.fromHex("#C8202B"), Size = UDim2.new(1, 0, 0, 17), SliceScale = 0.08, ZIndex = z + 1, Parent = pg })
	top:SetAttribute("KeepColor", true)]])
-- "mine" was rim.Color/Thickness on a UIStroke: now the ink tile turns gold
rep([[			rim.Color, rim.Thickness = GOLD, 3]], [[			rim.ImageColor3, rim.Position, rim.Size = GOLD, UDim2.fromOffset(-3, -3), UDim2.new(1, 6, 1, 6)]])

-- SWEEP 1: the gift dot = the kit's drawn gift icon (no coded circle)
rep([[			local q = Pieces.Icon("gift", Color3.new(1, 1, 1), { Name = "Mystery", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -2, 1, -2), Size = UDim2.fromOffset(14, 14),
				ZIndex = 11, Parent = pg })
			New("Frame", { Name = "Dot", BackgroundColor3 = XMAS_GREEN, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -2, 1, -2), Size = UDim2.fromOffset(22, 22),
				ZIndex = 10, Parent = pg }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }), New("UIStroke", { Color = Color3.fromHex("#080A0E"), Thickness = 1.5 }) })]],
[[			-- (8 Dec, placeholder sweep row 1) the kit's drawn gift (Kit.GiftArt12), not a coded dot + line glyph
			New("ImageLabel", { Name = "Mystery", Image = (Kit.GiftArt12 and Kit.GiftArt12.icon) or UIConfig.Icon3D.gift, BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -3, 1, -3), Size = UDim2.fromOffset(22, 22), ZIndex = 11, Parent = pg })]])

-- SWEEP 2: the calendar tile's "inside" hint = a drawn Icon3D object (pale line glyph before)
rep([[		else Pieces.Icon(rewardIcon(r), if r.unlock then GOLD else Color3.fromHex("#E8E6EE"), { Name = "Inside", AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -5, 1, -4), Size = UDim2.fromOffset(18, 18), ZIndex = 5, Parent = tile })]],
[[		elseif UIConfig.Icon3D and UIConfig.Icon3D[rewardIcon(r)] then New("ImageLabel", { Name = "Inside", Image = UIConfig.Icon3D[rewardIcon(r)], BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -3), Size = UDim2.fromOffset(22, 22), ZIndex = 5, Parent = tile })
		else Pieces.Icon(rewardIcon(r), if r.unlock then GOLD else Color3.fromHex("#E8E6EE"), { Name = "Inside", AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -5, 1, -4), Size = UDim2.fromOffset(18, 18), ZIndex = 5, Parent = tile })]])

SES:UpdateSourceAsync(m, function() return src end)
return "kit pass applied"
