-- CLIMB TAB REDESIGN (8 Dec 2026, owner on the Climb tab: "this look awful"). Target: climb_paintover_target_v1.png (ChatGPT
-- paintover of the owner's screenshot, kit style). Replaces the staircase (3 heights, empty dark top-left, floating prizes,
-- same-yellow buttons, ALTITUDE row cut by the hotbar) with:
--   * a solid frosty backing on the page (the window body is no longer see-through over the busy world)
--   * three EQUAL cards (the Rewards card build: Theme.Panel hud_box / hud_box_gold, a lit stage in the item's colour) with
--     a STEP n ribbon on the top edge (Kit.RarityTag), the prize big on a snow pedestal, name, perk, canes bar, button
--   * card STATES at a glance: NEXT goal = ice-blue frame glow + gold price; affordable = green BUY; later = dimmed stage +
--     dark (Flat) button with a lock; owned = WEAR / WEARING (EQUIP / EQUIPPED)
--   * chevrons between the cards (the climb reads 1 -> 2 -> 3)
--   * ONE altitude track under the cards: "ALTITUDE 111 / 6,900" over a bar whose step nodes sit under the card centres
-- Run in Edit (Studio lock held). Anchors: the Steps line (after the 8 Dec header-band comment) up to the Saturday banner.
local SES = game:GetService("ScriptEditorService")
local m = game.StarterPlayer.StarterPlayerScripts.AdventClient
local src = m.Source

local A = "local steps = New(\"Frame\", { Name = \"Steps\""
local B = "\n------------------------------------------------------------------------\n-- (7 Dec, WINTER LIFTS Saturday waves)"
local s = string.find(src, A, 1, true)
assert(s and not string.find(src, A, s + 1, true), "Steps anchor")
local e = string.find(src, B, s, true)
assert(e, "Saturday anchor")
local old = string.sub(src, s, e - 1)
assert(string.find(old, "local function paintClimb()", 1, true), "paintClimb inside the range")

local NEW = [==[
-- (8 Dec, owner on this tab: "this look awful") THE CLIMB, rebuilt to the paintover target (Art/WinterLegend/climb_redesign):
-- a solid frosty page, three EQUAL cards with the prize on a lit snow stage, STEP ribbons, states you read at a glance (next
-- goal glows, later steps are dimmed with a lock), chevrons 1 -> 2 -> 3, and one altitude track under the cards.
local CLIMB_GOLD = Color3.fromHex("#F2B51F")
New("Frame", { Name = "Backing", BackgroundColor3 = Color3.fromHex("#0F1D30"), BackgroundTransparency = 0.04, Position = UDim2.fromOffset(-4, -4),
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
local steps = New("Frame", { Name = "Steps", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 1, -96), Parent = climbPage })
local CLIMB_N = #(Advent.Climb or {})
local CUM = {} -- canes needed to reach each step on the altitude track
do
	local sum = 0
	for i, it in ipairs(Advent.Climb or {}) do sum += it.price CUM[i] = sum end
end
for i, item in ipairs(Advent.Climb or {}) do
	local color = Color3.fromHex(item.color)
	local bg = item.bg and Color3.fromHex(item.bg) or color:Lerp(Color3.new(), 0.6)
	local col = New("Frame", { Name = item.id, BackgroundTransparency = 1, Position = UDim2.new((i - 1) / CLIMB_N, 11, 0, 11),
		Size = UDim2.new(1 / CLIMB_N, -22, 1, -11), Parent = steps })
	-- the NEXT goal's frame glow (ice; gold on the top step), shown by paintClimb
	local focus = New("Frame", { Name = "Focus", BackgroundTransparency = 1, Position = UDim2.fromOffset(-3, -3), Size = UDim2.new(1, 6, 1, 6), ZIndex = 1, Visible = false, Parent = col }, {
		New("UICorner", { CornerRadius = UDim.new(0, 16) }),
		New("UIStroke", { Name = "Edge", Color = if item.top then CLIMB_GOLD else ICE, Thickness = 3 }),
	})
	New("ImageLabel", { Name = "Halo", Image = UIConfig.SoftGlow, ImageColor3 = if item.top then CLIMB_GOLD else ICE, ImageTransparency = 0.55, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.35, 1.2), ZIndex = 0, Parent = focus })
	local step = Theme.Panel({ Name = "Step", Piece = item.top and "hud_box_gold" or "hud_box", Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = col })
	-- RESERVED ROWS from the card's bottom (the 8 Dec resolution rule): button 10-54, bar 62-80, perk 84-104, name 106-132;
	-- the stage takes the rest from the top
	local stage = New("Frame", { Name = "Stage", BackgroundColor3 = bg, Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -134),
		ClipsDescendants = true, ZIndex = 3, Parent = step }, {
		New("UICorner", { CornerRadius = UDim.new(0, 10) }),
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0.25), NumberSequenceKeypoint.new(1, 1) }) }),
	})
	New("ImageLabel", { Name = "Glow", Image = UIConfig.SoftGlow, ImageColor3 = color, ImageTransparency = if item.top then 0 else 0.15, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(1.25, 1.1), ZIndex = 3, Parent = stage })
	-- the snow pedestal the prize stands on
	New("Frame", { Name = "Pedestal", BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2),
		Size = UDim2.new(0.82, 0, 0, 22), ZIndex = 4, Parent = stage }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHex("#8FC8EA")) }),
	})
	if item.top then
		for k = 1, 7 do
			local sz = 3 + (k % 3) * 2
			New("Frame", { Name = "Mote", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.25, AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(sz, sz), Position = UDim2.fromScale((k * 0.37) % 1, (k * 0.61) % 0.7), ZIndex = 4, Parent = stage },
				{ New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		end
	end
	local pic
	if item.image then
		pic = New("ImageLabel", { Name = "Picture", Image = item.image, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, -14, 1, -22), ZIndex = 5, Parent = stage })
	else
		pic = Kit.IconTile(item.icon, color, 74, { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 5, Parent = stage })
	end
	-- later steps: the stage dims (the prize still shows, the state reads at a glance)
	New("Frame", { Name = "Dim", BackgroundColor3 = Color3.fromHex("#050A12"), BackgroundTransparency = 0.45, Size = UDim2.fromScale(1, 1), ZIndex = 6, Visible = false, Parent = stage })
	-- the STEP ribbon on the card's top edge (the kit's rarity tag)
	Kit.RarityTag("STEP " .. i, if item.top then CLIMB_GOLD else color, { Name = "StepTag", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(0, 22), ZIndex = 8, Parent = col }, { textSize = 14, pad = 12, star = item.top, top = item.top })
	local nameLabel = Kit.Text({ Name = "Name", Text = string.upper(item.name), Font = "Display", TextSize = 21, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, -132), Size = UDim2.new(1, -10, 0, 26), ZIndex = 7, Parent = step })
	fitText(nameLabel, 21, 12, false)
	local stepBoost = boostText(item)
	if stepBoost then
		Kit.Tag(stepBoost, BOOST_INK, { Name = "Boost", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -104), Size = UDim2.fromOffset(0, 20), ZIndex = 7, Parent = step },
			{ textSize = 13 })
	else
		local line = Kit.Text({ Name = "Line", Text = item.line, Font = "Text", TextSize = 13, TextColor3 = Colors.Muted, AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, -103), Size = UDim2.new(1, -12, 0, 18), ZIndex = 7, Parent = step })
		fitText(line, 13, 9, false)
	end
	local progress, setProgress = Kit.Bar(color, { Name = "Progress", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -80),
		Size = UDim2.new(1, -28, 0, 18), ZIndex = 7, Parent = step }, { text = true, textSize = 12, outline = 1.5 })
	local button, label = Kit.Button("Gold", Kit.Format(item.price), { Name = "Buy", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), ZIndex = 7, Parent = step },
		{ width = 150, height = 44, textSize = 21 })
	local cane = New("ImageLabel", { Name = "Cane", Image = CANE_IMAGE, BackgroundTransparency = 1, LayoutOrder = 1, Size = UDim2.fromOffset(22, 22), Parent = button })
	local lockHolder = cane.Parent -- (the button's content row: the cane sits in it)
	local lockIcon = Pieces.Icon("lock", Color3.fromHex("#FFD36B"), { Name = "Lock", LayoutOrder = 9, Size = UDim2.fromOffset(18, 18), Visible = false, Parent = lockHolder })
	lockIcon:SetAttribute("KeepColor", true)
	-- on a short card the perk goes first, then the bar (the altitude track still shows the canes)
	onResize(step, function()
		local h = localHeight(step)
		if h <= 0 then return end
		local boost = step:FindFirstChild("Boost") or step:FindFirstChild("Line")
		if boost then boost.Visible = h >= 214 end
		progress:SetAttribute("Room", h >= 196)
		progress.Visible = h >= 196 and progress:GetAttribute("Show") ~= false
	end)
	climbCards[item.id] = { card = step, col = col, focus = focus, button = button, label = label, cane = cane, lock = lockIcon, pic = pic,
		dim = stage:FindFirstChild("Dim"), progress = progress, setProgress = setProgress }
	cards[item.id] = climbCards[item.id] -- (the Bought burst finds it)
	button.Activated:Connect(function()
		if owns(item.id) then
			Audio.PlayUI("Click")
			local on = climbWearing(item)
			if item.kind == "aura" then
				ReplicatedStorage.Remotes.PlayerAction:FireServer("AuraEquip", if on then nil else item.id)
			else
				remote:FireServer(on and "TakeOff" or "Wear", item.id)
			end
		elseif canesNow() >= item.price then
			Audio.PlayUI("Click")
			remote:FireServer("Buy", item.id)
		else
			Audio.Denied()
			shake(step)
			Notify.Reward("NEED " .. Kit.Format(item.price - canesNow()) .. " MORE", "Every lift gives Candy Canes. BLIZZARD = 3x!", "gift", Colors.Muted)
		end
	end)
	-- the chevron to the next step (1 -> 2 -> 3)
	if i < CLIMB_N then
		Kit.Text({ Name = "Chevron" .. i, Text = "»", Font = "Display", TextSize = 34, TextColor3 = ICE, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(i / CLIMB_N, 0, 0.5, 0), Size = UDim2.fromOffset(22, 40), ZIndex = 9, Parent = steps })
	end
end
-- ALTITUDE: one track under the cards. The words sit over its left end; the step nodes sit under the card centres, and the
-- fill reaches node n when your canes + owned steps reach step n (so the bar and the cards always agree)
local altRow = New("Frame", { Name = "Altitude", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 42), Parent = climbPage })
local altWord = Kit.Text({ Name = "Word", Text = "ALTITUDE", Font = "Title", TextSize = 14, TextColor3 = ICE, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0.5, 0, 0, 16), Parent = altRow })
local altBar, setAlt = Kit.Bar(ICE, { Name = "Bar", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -4), Size = UDim2.new(1, -12, 0, 18), Parent = altRow },
	{ text = false, outline = 1.5 })
local altNodes = {}
for i, it in ipairs(Advent.Climb or {}) do
	local c = if it.top then CLIMB_GOLD else ICE
	altNodes[i] = New("Frame", { Name = "Node" .. i, BackgroundColor3 = Color3.fromHex("#1B2A3E"), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new((i - 0.5) / CLIMB_N, 0, 1, -13), Size = UDim2.fromOffset(18, 18), ZIndex = 20, Parent = altRow }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = c, Thickness = 2.5 }),
	})
	altNodes[i]:SetAttribute("Lit", false)
end
local function paintClimb()
	local have, climbed = canesNow(), 0
	for _, item in ipairs(Advent.Climb or {}) do
		if owns(item.id) then climbed += item.price end
	end
	local total = math.max(CLIMB_TOTAL, 1)
	local alt = math.min(have + climbed, CLIMB_TOTAL)
	altWord.Text = "ALTITUDE  " .. Kit.Format(alt) .. " / " .. Kit.Format(CLIMB_TOTAL)
	-- the fill in the bar's own width: piecewise through the nodes (absolute x, so any screen size lines up)
	local bw, bx = altBar.AbsoluteSize.X, altBar.AbsolutePosition.X
	local f = alt / total
	if bw > 0 and #altNodes > 0 then
		local xs, cs = { bx }, { 0 }
		for i, node in ipairs(altNodes) do
			table.insert(xs, node.AbsolutePosition.X + node.AbsoluteSize.X / 2)
			table.insert(cs, CUM[i])
		end
		if alt >= CLIMB_TOTAL then
			f = 1
		else
			for k = 1, #cs - 1 do
				if alt <= cs[k + 1] then
					local t = (alt - cs[k]) / math.max(cs[k + 1] - cs[k], 1)
					f = (xs[k] + (xs[k + 1] - xs[k]) * t - bx) / bw
					break
				end
			end
		end
	end
	setAlt(math.clamp(f, 0, 1), "")
	local nextId
	for _, item in ipairs(Advent.Climb or {}) do
		if not owns(item.id) then nextId = item.id break end
	end
	for i, item in ipairs(Advent.Climb or {}) do
		local c = climbCards[item.id]
		local mine = owns(item.id)
		local ready = not mine and have >= item.price
		local isNext = item.id == nextId
		local lit = mine or alt >= CUM[i]
		local node = altNodes[i]
		if node then node.BackgroundColor3 = if lit then (if item.top then CLIMB_GOLD else ICE) else Color3.fromHex("#1B2A3E") end
		c.focus.Visible = ready or (isNext and not mine)
		c.dim.Visible = not mine and not ready and not isNext
		c.lock.Visible = not mine and not ready and not isNext
		c.progress:SetAttribute("Show", not mine)
		c.progress.Visible = not mine and c.progress:GetAttribute("Room") ~= false
		c.setProgress(math.min(have / item.price, 1), if ready then "READY!" else Kit.Format(math.min(have, item.price)) .. " / " .. Kit.Format(item.price))
		if mine then
			local on = climbWearing(item)
			local word = if item.kind ~= "aura" then (on and "WEARING" or "WEAR") else (on and "EQUIPPED" or "EQUIP")
			Kit.SetButton(c.button, on and "Flat" or "Green", word)
			if on then c.label.TextColor3 = Color3.new(1, 1, 1) end
			c.cane.Visible = false
		elseif ready then
			-- (7 Dec, owner: "40/40" with the price still on the button was confusing) enough canes = a green BUY
			Kit.SetButton(c.button, "Green", "BUY " .. Kit.Format(item.price))
			c.cane.Visible = true
		elseif isNext then
			Kit.SetButton(c.button, "Gold", Kit.Format(item.price))
			c.cane.Visible = true
		else
			Kit.SetButton(c.button, "Flat", Kit.Format(item.price))
			c.label.TextColor3 = Color3.new(1, 1, 1)
			c.cane.Visible = true
		end
	end
end
onResize(altRow, function() task.defer(paintClimb) end)
]==]

src = string.sub(src, 1, s - 1) .. NEW .. string.sub(src, e)
-- nothing outside the range may still use the old staircase names
for _, name in ipairs({ "HEIGHTS", "layClimb", "altBar" }) do
	local rest = string.sub(src, 1, s - 1) .. string.sub(src, s + #NEW)
	assert(not string.find(rest, "%f[%w_]" .. name .. "%f[^%w_]"), "still used outside: " .. name)
end
SES:UpdateSourceAsync(m, function() return src end)
return "AdventClient climb rebuilt (" .. #old .. " -> " .. #NEW .. " chars)"
