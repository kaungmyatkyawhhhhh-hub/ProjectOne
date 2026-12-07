-- RESOLUTION FIX (8 Dec 2026, owner: "everything always change when my resolution change"): the CHRISTMAS window's
-- cards (REWARDS = the Winter Shop, CLIMB, SATURDAY, PRESENT, CALENDAR) and the HOW? card hold at every size.
-- Rule (roblox-ui-pro resolution lesson): reserved rows, placed from the bottom / top of the card in its own units, the
-- picture takes what's left; text shrinks to its box (TextScaled + UITextSizeConstraint); a frame whose rows depend on
-- its real height re-lays out on every AbsoluteSize change; a row with no room is hidden (lowest value first), never
-- drawn under a button. APPLIED in Studio v3115 (8 Dec), with the ruler-in-a-layout and odds-note fixes from the test. Run BEFORE legend_client_patch.lua (it anchors on the Climb header band added here).
local SES = game:GetService("ScriptEditorService")
local SP = game.StarterPlayer.StarterPlayerScripts
local out = {}
local function patch(m, list)
	local src = m.Source
	for _, p in ipairs(list) do
		local a, b = p[1], p[2]
		local s, e = string.find(src, a, 1, true)
		assert(s, m.Name .. ": not found: " .. a:sub(1, 90))
		assert(not string.find(src, a, e + 1, true), m.Name .. ": twice: " .. a:sub(1, 90))
		src = string.sub(src, 1, s - 1) .. b .. string.sub(src, e + 1)
	end
	SES:UpdateSourceAsync(m, function() return src end)
	table.insert(out, m.Name .. " ok")
end

local HELPERS = [[
-- (8 Dec, owner: "everything always change when my resolution change") FIT HELPERS. localHeight = a frame's height in its
-- own units (a 100-unit ruler inside it measures the scale), onResize = run now and on every size change, fitText = the
-- words shrink to their box and never spill out of it.
local function localHeight(frame: GuiObject): number
	local ruler = frame:FindFirstChild("FitRuler") or (frame.Parent and frame.Parent:FindFirstChild("FitRuler"))
	if not ruler then
		ruler = Instance.new("Frame")
		ruler.Name = "FitRuler"
		ruler.BackgroundTransparency = 1
		ruler.Size = UDim2.fromOffset(0, 100)
		-- (a frame with a list / grid layout would stack the ruler as a row: it measures from the parent, same scale)
		ruler.Parent = if frame:FindFirstChildWhichIsA("UIGridStyleLayout") then frame.Parent else frame
	end
	local ppu = ruler.AbsoluteSize.Y / 100
	return if ppu > 0 then frame.AbsoluteSize.Y / ppu else 0
end
local function onResize(frame: GuiObject, fn)
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(fn) end)
	task.defer(fn)
end
local function fitText(label, max: number, min: number?, wrap: boolean?)
	if not label or not label:IsA("TextLabel") and not label:IsA("TextButton") then return end
	label.TextScaled = true
	label.TextWrapped = wrap ~= false
	local c = label:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
	c.MaxTextSize, c.MinTextSize = max, min or 9
	c.Parent = label
end
]]

patch(SP.AdventClient, {
	{ "local New, Colors = Theme.New, Theme.Colors\n", "local New, Colors = Theme.New, Theme.Colors\n\n" .. HELPERS },

	------------------------------------------------------------------ the CANDY CANES pill in the header
	-- (8 Dec, owner: "its like overlapping with something") Kit.Badge's gloss is a child sized to its frame, and the pill's
	-- UIPadding pushed it 15 px in from each end: a second, lighter bar over the middle. The padding goes on the row inside.
	{ "	New(\"UIPadding\", { PaddingLeft = UDim.new(0, 15), PaddingRight = UDim.new(0, 16) }), -- (v11: the gift / cane keeps >= 6 px from the edge on phones)\n", "" },
	{ "local haveRow, haveLabel = caneRow(\"0\", 24, { Name = \"Row\", Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, Parent = havePill })\n",
	  "local haveRow, haveLabel = caneRow(\"0\", 24, { Name = \"Row\", Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, Parent = havePill })\n"
	  .. "New(\"UIPadding\", { Name = \"Inset\", PaddingLeft = UDim.new(0, 15), PaddingRight = UDim.new(0, 16), Parent = haveRow }) -- (8 Dec: on the row, so the pill's gloss spans the whole pill)\n" },

	------------------------------------------------------------------ REWARDS (the Winter Shop) cards
	{ "	local tint = color\n	local bg = item.bg and Color3.fromHex(item.bg) or color:Lerp(Color3.new(), 0.6)\n",
	  "	local tint = color\n	local bg = item.bg and Color3.fromHex(item.bg) or color:Lerp(Color3.new(), 0.6)\n"
	  .. "	-- (8 Dec, resolution fix) RESERVED ROWS, from the card's BOTTOM: button 12-56, description / canes bar 62-80, boost\n"
	  .. "	-- 84-104, the name over it; the picture fills the rest from the top. Offsets from the bottom: no screen size can push a\n"
	  .. "	-- row under the button (they were placed from the top before, so a shorter card slid them under it).\n"
	  .. "	local hasBoost = boostText(item) ~= nil\n"
	  .. "	local nameTop = (if hasBoost then 106 else 86) + 26\n"
	  .. "	local picTop = item.top and 4 or 14\n"
	  .. "	local picBottom = nameTop - 14 -- (the name sits on the picture's foot, as before)\n" },
	{ "Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 204),",
	  "Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -(6 + picBottom - 8)),", },
	{ "Position = UDim2.new(0.5, 0, 0, item.top and 90 or 104),", "Position = UDim2.new(0.5, 0, 0.5, (picTop - picBottom) / 2)," },
	{ "Position = UDim2.new(0.5, 0, 0, item.top and 4 or 14),", "Position = UDim2.new(0.5, 0, 0, picTop)," },
	{ "Size = UDim2.new(1, -4, 0, item.top and 218 or 192), Parent = card })", "Size = UDim2.new(1, -4, 1, -(picTop + picBottom)), Parent = card })" },
	{ "	local hasBoost = boostText(item) ~= nil\n	Kit.Text({ Name = \"Name\", Text = string.upper(item.name), Font = \"Display\", TextSize = 22,",
	  "	local nameLabel = Kit.Text({ Name = \"Name\", Text = string.upper(item.name), Font = \"Display\", TextSize = 22," },
	{ "Position = UDim2.new(0.5, 0, 0, if hasBoost then 192 else 214), Size = UDim2.new(1, -10, 0, 26), ZIndex = 4, Parent = card })\n",
	  "Position = UDim2.new(0.5, 0, 1, -nameTop), Size = UDim2.new(1, -10, 0, 26), ZIndex = 4, Parent = card })\n"
	  .. "	fitText(nameLabel, 22, 13, false)\n" },
	{ "Position = UDim2.new(0.5, 0, 0, 218), Size = UDim2.fromOffset(0, 20), ZIndex = 4, Parent = card },",
	  "Position = UDim2.new(0.5, 0, 1, -104), Size = UDim2.fromOffset(0, 20), ZIndex = 4, Parent = card }," },
	{ "	local lineY = 241\n", "" },
	{ "Position = UDim2.new(0.5, 0, 0, lineY), Size = UDim2.new(1, -10, 0, 18), Parent = card })\n",
	  "Position = UDim2.new(0.5, 0, 1, -80), Size = UDim2.new(1, -10, 0, 18), Parent = card })\n"
	  .. "	fitText(lineText, 14, 9) -- (8 Dec: a long description shrinks into its row; it ran under the WEARING button)\n" },
	{ "Position = UDim2.new(0.5, 0, 0, lineY + 1),", "Position = UDim2.new(0.5, 0, 1, -80)," },

	------------------------------------------------------------------ CLIMB
	{ "local steps = New(\"Frame\", { Name = \"Steps\", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -46), Parent = climbPage })\n",
	  "-- (8 Dec, resolution fix) the header keeps its own band (title, line, Winter Legend); the steps start under it\n"
	  .. "local steps = New(\"Frame\", { Name = \"Steps\", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 1, -94), Parent = climbPage })\n" },
	{ "Position = UDim2.new((i - 1) / 3, 5, 0, 0), Size = UDim2.new(1 / 3, -10, 1, 0), Parent = steps })",
	  "Position = UDim2.new((i - 1) / #Advent.Climb, 4, 0, 0), Size = UDim2.new(1 / #Advent.Climb, -8, 1, 0), Parent = steps })" },
	{ "Size = UDim2.fromOffset(item.top and 104 or 88, item.top and 104 or 88), ZIndex = 3, Parent = show })",
	  "Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = show }) -- (8 Dec: fills its row; layClimb sizes the row)" },
	{ "	if HEIGHTS[i] >= 0.5 then\n", "	if HEIGHTS[i] then -- (8 Dec: every step has one; layClimb hides it on a step too short for it)\n" },
	{ "-- ALTITUDE: the canes you have + the steps you own, out of the whole climb; a flag at each step\n",
	  "-- (8 Dec, resolution fix) the steps from the Steps frame's REAL height, on every size change: the pictures get a share on\n"
	  .. "-- top, the steps rise in even stairs under them, and a step too short for its canes bar / boost hides them (the\n"
	  .. "-- ALTITUDE bar still shows the canes) instead of drawing them under the button\n"
	  .. "local function layClimb()\n"
	  .. "	local h = localHeight(steps)\n"
	  .. "	local list = Advent.Climb or {}\n"
	  .. "	if h <= 0 or #list == 0 then return end\n"
	  .. "	local picH = math.clamp(math.floor(h * 0.3), 52, 104)\n"
	  .. "	local tallest = h - picH - 2\n"
	  .. "	local shortest = math.min(math.max(math.floor(tallest * 0.55), 112), tallest)\n"
	  .. "	for i, item in ipairs(list) do\n"
	  .. "		local c = climbCards[item.id]\n"
	  .. "		local stepH = if #list > 1 then math.floor(shortest + (tallest - shortest) * (i - 1) / (#list - 1)) else tallest\n"
	  .. "		c.card.Size = UDim2.new(1, 0, 0, stepH)\n"
	  .. "		local show = c.card.Parent:FindFirstChild(\"Show\")\n"
	  .. "		if show then\n"
	  .. "			show.Position = UDim2.new(0.5, 0, 1, -stepH + 4)\n"
	  .. "			show.Size = UDim2.new(1, 0, 0, picH)\n"
	  .. "		end\n"
	  .. "		fitText(c.card:FindFirstChild(\"Name\"), 19, 12, false)\n"
	  .. "		fitText(c.card:FindFirstChild(\"Line\"), 12, 9, false)\n"
	  .. "		local boost = c.card:FindFirstChild(\"Boost\")\n"
	  .. "		if boost then boost.Visible = stepH >= 65 + 4 + 50 end\n"
	  .. "		if c.progress then\n"
	  .. "			local room = stepH >= 65 + 6 + 78\n"
	  .. "			c.progress:SetAttribute(\"Room\", room)\n"
	  .. "			c.progress.Visible = room and not owns(item.id)\n"
	  .. "		end\n"
	  .. "	end\n"
	  .. "end\n"
	  .. "onResize(steps, layClimb)\n"
	  .. "-- ALTITUDE: the canes you have + the steps you own, out of the whole climb; a flag at each step\n" },
	{ "			c.progress.Visible = not owns(item.id)\n", "			c.progress.Visible = not owns(item.id) and c.progress:GetAttribute(\"Room\") ~= false\n" },

	------------------------------------------------------------------ SATURDAY
	{ "	satCards[item.id] = { item = item, holder = holder, card = face,",
	  "	-- (8 Dec, resolution fix) the right column from its REAL height: the coming-Saturdays strip shows only when it fits under\n"
	  .. "	-- the lock / buy button (the date is on the badge too); shorter still, the chips go and the rest moves up\n"
	  .. "	fitText(info:FindFirstChild(\"Name\"), 26, 15, false)\n"
	  .. "	fitText(info:FindFirstChild(\"Desc\"), 15, 10, false)\n"
	  .. "	onResize(info, function()\n"
	  .. "		local h = localHeight(info)\n"
	  .. "		if h <= 0 then return end\n"
	  .. "		local tight = h < 236\n"
	  .. "		chips.Visible = not tight\n"
	  .. "		local up = if tight then 30 else 0\n"
	  .. "		progress.Position = UDim2.new(0.5, 0, 0, 108 - up)\n"
	  .. "		lock.Position = UDim2.fromOffset(0, 146 - up)\n"
	  .. "		button.Position = UDim2.new(0.5, 0, 0, 150 - up)\n"
	  .. "		strip.Visible = h >= 230 - up + 6 + 92\n"
	  .. "	end)\n"
	  .. "	satCards[item.id] = { item = item, holder = holder, card = face," },

	------------------------------------------------------------------ PRESENT
	{ "local opening = false\nopenButton.Activated:Connect(function()\n",
	  "-- (8 Dec, resolution fix) the present and the odds list from their REAL heights: the present fills the room between the\n"
	  .. "-- title and OPEN; the odds rows share the panel's height (never under the note)\n"
	  .. "local prizeFit = 1\n"
	  .. "onResize(presentStage, function()\n"
	  .. "	local h = localHeight(presentStage)\n"
	  .. "	if h <= 0 then return end\n"
	  .. "	local avail = h - 30 - 56 - 6\n"
	  .. "	local size = math.clamp(avail, 60, 170)\n"
	  .. "	local mid = 33 + avail / 2\n"
	  .. "	presentPic.Size = UDim2.fromOffset(size, size)\n"
	  .. "	presentPic.Position = UDim2.new(0.5, 0, 0, mid)\n"
	  .. "	prize.Position = UDim2.new(0.5, 0, 0, mid)\n"
	  .. "	prizeFit = math.clamp(avail / 170, 0.4, 1)\n"
	  .. "	local sc = prize:FindFirstChildOfClass(\"UIScale\")\n"
	  .. "	if sc and prize.Visible then sc.Scale = prizeFit end\n"
	  .. "	local glow = presentStage:FindFirstChild(\"Glow\")\n"
	  .. "	if glow then\n"
	  .. "		glow.Position = UDim2.new(0.5, 0, 0, mid)\n"
	  .. "		glow.Size = UDim2.fromOffset(math.floor(size * 1.47), math.floor(size * 1.35))\n"
	  .. "	end\n"
	  .. "end)\n"
	  .. "onResize(inside, function()\n"
	  .. "	local h = localHeight(inside)\n"
	  .. "	local n = #(P and P.Rewards or {})\n"
	  .. "	if h <= 0 or n == 0 then return end\n"
	  .. "	local rowH = math.clamp(math.floor((h - 40 - 34 - 4 * (n - 1)) / n), 22, ROW_H)\n"
	  .. "	local note = inside:FindFirstChild(\"Note\")\n"
	  .. "	if note then\n"
	  .. "		note.Size = UDim2.new(1, -20, 0, 24)\n"
	  .. "		fitText(note, 12, 8) -- (8 Dec: two lines on a phone; it was cut off)\n"
	  .. "		local full = note:GetAttribute(\"Full\") or note.Text\n"
	  .. "		note:SetAttribute(\"Full\", full)\n"
	  .. "		note.Text = full\n"
	  .. "		task.defer(function() if not note.TextFits then note.Text = full:match(\"^[^%.]+%.\") or full end end) -- the smallest phones keep the first sentence\n"
	  .. "	end\n"
	  .. "	for i = 1, n do\n"
	  .. "		local row = inside:FindFirstChild(\"Row\" .. i)\n"
	  .. "		if row then\n"
	  .. "			row.Position = UDim2.fromOffset(12, 40 + (i - 1) * (rowH + 4))\n"
	  .. "			row.Size = UDim2.new(1, -24, 0, rowH)\n"
	  .. "			local icon = row:FindFirstChild(\"Icon\")\n"
	  .. "			if icon then\n"
	  .. "				local fit = icon:FindFirstChild(\"RowFit\") or (not icon:FindFirstChildOfClass(\"UIScale\") and New(\"UIScale\", { Name = \"RowFit\", Parent = icon }))\n"
	  .. "				if fit then fit.Scale = math.min(1, (rowH - 6) / 30) end\n"
	  .. "			end\n"
	  .. "			fitText(row:FindFirstChild(\"Text\"), 13, 9)\n"
	  .. "			fitText(row:FindFirstChild(\"Chance\"), 18, 11, false)\n"
	  .. "		end\n"
	  .. "	end\n"
	  .. "end)\n"
	  .. "local opening = false\nopenButton.Activated:Connect(function()\n" },
	{ "	sc.Scale = 0.5\n	TweenService:Create(sc, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()\n",
	  "	sc.Scale = 0.5 * prizeFit\n	TweenService:Create(sc, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = prizeFit }):Play()\n" },

	------------------------------------------------------------------ CALENDAR: the present + glow scale with the tile
	{ "Size = UDim2.fromOffset(r.big and 96 or 80, r.big and 96 or 80), Parent = tile })",
	  "Size = UDim2.fromScale((r.big and 96 or 80) / TILE_REF, (r.big and 96 or 80) / TILE_REF), SizeConstraint = Enum.SizeConstraint.RelativeYY, Parent = tile })" },
	{ "Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(s, s), Parent = tile })",
	  "Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(s / TILE_REF, s / TILE_REF), SizeConstraint = Enum.SizeConstraint.RelativeYY, Parent = tile })" },
	{ "for day = 1, Advent.Days do\n	local r = Advent.Rewards[day]\n",
	  "-- (8 Dec, resolution fix) a day's present and glow are a share of its tile's height (TILE_REF = the tile height they were\n"
	  .. "-- drawn for), so a shorter tile never pushes the present over the day number / OPEN! tag\n"
	  .. "local TILE_REF = 84\n"
	  .. "for day = 1, Advent.Days do\n	local r = Advent.Rewards[day]\n" },
})

------------------------------------------------------------------ HOW? card (WinterLiftsClient)
patch(SP.WinterLiftsClient, {
	{ "local New, Colors = Theme.New, Theme.Colors\n", "local New, Colors = Theme.New, Theme.Colors\n\n" .. HELPERS },
	-- rows stop above the end-date line; their heights share what's there
	{ "local rows = New(\"Frame\", { Name = \"Rows\", BackgroundTransparency = 1, Size = UDim2.new(0.56, 0, 1, -6), Parent = body }, {",
	  "local rows = New(\"Frame\", { Name = \"Rows\", BackgroundTransparency = 1, Size = UDim2.new(0.56, 0, 1, -28), Parent = body }, {" },
	-- the hero: picture on top, the name + bar reserved over the button (from the bottom)
	{ "Size = UDim2.new(1, -12, 0.5, -4), Parent = hero }, {", "Size = UDim2.new(1, -12, 1, -110), Parent = hero }, {" },
	{ "Position = UDim2.new(0.5, 0, 0.27, 0), Size = UDim2.fromOffset(170, 170), Parent = hero })",
	  "Position = UDim2.new(0.5, 0, 0.5, -49), Size = UDim2.fromOffset(170, 170), Parent = hero })" },
	{ "Size = UDim2.new(1, -8, 0.52, -4), Parent = hero })", "Size = UDim2.new(1, -8, 1, -102), Parent = hero })" },
	{ "AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.52, 0),", "AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -98)," },
	{ "Position = UDim2.new(0.5, 0, 0.52, 27)", "Position = UDim2.new(0.5, 0, 1, -70)" },
	{ "local function paint()\n",
	  "-- (8 Dec, resolution fix) the rows share the column's REAL height (icon, title and line shrink with them)\n"
	  .. "onResize(rows, function()\n"
	  .. "	local h = localHeight(rows)\n"
	  .. "	local list = {}\n"
	  .. "	for _, r in ipairs(rows:GetChildren()) do if r:IsA(\"Frame\") and r.Name:match(\"^Row\") then table.insert(list, r) end end\n"
	  .. "	if h <= 0 or #list == 0 then return end\n"
	  .. "	local rowH = math.clamp(math.floor((h - 6 * (#list - 1)) / #list), 34, 56)\n"
	  .. "	local k = rowH / 56\n"
	  .. "	for _, r in ipairs(list) do\n"
	  .. "		r.Size = UDim2.new(1, 0, 0, rowH)\n"
	  .. "		local icon = r:FindFirstChild(\"Icon\")\n"
	  .. "		if icon then\n"
	  .. "			local fit = icon:FindFirstChild(\"RowFit\") or (not icon:FindFirstChildOfClass(\"UIScale\") and New(\"UIScale\", { Name = \"RowFit\", Parent = icon }))\n"
	  .. "			if fit then fit.Scale = k end\n"
	  .. "		end\n"
	  .. "		local x = math.floor(66 * k)\n"
	  .. "		local head, line = r:FindFirstChild(\"Head\"), r:FindFirstChild(\"Line\")\n"
	  .. "		if head then head.Position = UDim2.fromOffset(x, math.floor(4 * k)) head.Size = UDim2.new(1, -x - 2, 0, math.floor(26 * k)) fitText(head, 22, 12, false) end\n"
	  .. "		if line then line.Position = UDim2.fromOffset(x, math.floor(31 * k)) line.Size = UDim2.new(1, -x - 2, 0, math.max(12, math.floor(18 * k))) fitText(line, 14, 9, false) end\n"
	  .. "	end\n"
	  .. "end)\n"
	  .. "local function paint()\n" },
})

return table.concat(out, "\n")
