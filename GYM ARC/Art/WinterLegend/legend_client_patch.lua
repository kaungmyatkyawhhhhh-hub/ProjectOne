-- WINTER LEGEND track, the client side (8 Dec 2026): the Climb tab's small progress line, the HOW? card's 4th row, the
-- popup when a stage is reached. Kit only (Kit.Text / Kit.Bar / Kit.IconTile / Notify.Reward). Run after legend_patch.lua.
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

patch(SP.AdventClient, {
	-- the Climb tab: WINTER LEGEND + a thin bar, top right (the header keeps the left 60%)
	{ "local steps = New(\"Frame\", { Name = \"Steps\", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -46), Parent = climbPage })\n",
	  "-- (8 Dec, WINTER LEGEND track) the canes you've LIFTED this Christmas (never goes down when you buy) toward the Legend\n"
	  .. "-- aura's next stage: one small line + a thin bar, top right. Config/Advent.Legend.\n"
	  .. "local ROMAN = { \"I\", \"II\", \"III\" }\n"
	  .. "local legendHead = Kit.Text({ Name = \"Legend\", Text = \"WINTER LEGEND\", Font = \"Title\", TextSize = 13, TextColor3 = ICE,\n"
	  .. "	TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 4), Size = UDim2.new(0.38, 0, 0, 16), Parent = climbPage })\n"
	  .. "local _, setLegend = Kit.Bar(ICE, { Name = \"LegendBar\", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 23), Size = UDim2.new(0.3, 0, 0, 15),\n"
	  .. "	Parent = climbPage }, { text = true, textSize = 10, outline = 1.5 })\n"
	  .. "local function paintLegend()\n"
	  .. "	local L = Advent.Legend\n"
	  .. "	if not L then return end\n"
	  .. "	local lifted = tonumber((xmas()).lifted) or 0\n"
	  .. "	local stage, nextNeed = 0, nil\n"
	  .. "	for i, need in ipairs(L.Steps) do\n"
	  .. "		if lifted >= need then stage = i elseif not nextNeed then nextNeed = need end\n"
	  .. "	end\n"
	  .. "	legendHead.Text = if stage > 0 then \"WINTER LEGEND \" .. ROMAN[stage] .. \"  ·  +\" .. stage .. \"% EXP\" else \"WINTER LEGEND AURA\"\n"
	  .. "	if nextNeed then\n"
	  .. "		setLegend(lifted / nextNeed, Kit.Format(lifted) .. \" / \" .. Kit.Format(nextNeed) .. \" LIFTED\")\n"
	  .. "	else\n"
	  .. "		setLegend(1, Kit.Format(lifted) .. \" LIFTED · MAX\")\n"
	  .. "	end\n"
	  .. "end\n"
	  .. "local steps = New(\"Frame\", { Name = \"Steps\", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -46), Parent = climbPage })\n" },
	{ "local function paintClimb()\n	local have, climbed = canesNow(), 0\n",
	  "local function paintClimb()\n	paintLegend()\n	local have, climbed = canesNow(), 0\n" },
	-- the popup when a stage is reached in play (never on join)
	{ "	elseif kind == \"Canes\" then\n		task.defer(function() paintTop() paintShop() end)\n",
	  "	elseif kind == \"Legend\" then\n"
	  .. "		-- (8 Dec, WINTER LEGEND) a stage reached: one reward toast (the aura grows on you at the same moment)\n"
	  .. "		local stage = type(info) == \"table\" and tonumber(info.stage) or 1\n"
	  .. "		local LINES = { \"New aura: Winter Legend! +1% EXP forever\", \"Your Winter Legend aura grew! +2% EXP forever\",\n"
	  .. "			\"Gold-ice storm! +3% EXP forever + a badge\" }\n"
	  .. "		Notify.Reward(\"WINTER LEGEND \" .. ({ \"I\", \"II\", \"III\" })[stage] .. \"!\", LINES[stage] or LINES[1], \"sparkles\", Color3.fromHex(\"#9FE3FF\"))\n"
	  .. "		task.defer(paintClimb)\n"
	  .. "	elseif kind == \"Canes\" then\n		task.defer(function() paintTop() paintShop() end)\n" },
})

-- the HOW? card: a 4th row with the live lifted count (the card grows 60 px)
patch(SP.WinterLiftsClient, {
	{ "width = 600, height = 286, displayOrder = 28 })", "width = 600, height = 346, displayOrder = 28 }) -- (8 Dec: 4 rows, was 286)" },
	{ "		Position = UDim2.fromOffset(66, 31), Size = UDim2.new(1, -68, 0, 18), Parent = r })\nend\n",
	  "		Position = UDim2.fromOffset(66, 31), Size = UDim2.new(1, -68, 0, 18), Parent = r })\n	return r\nend\n" },
	{ "row(3, \"gift\", Color3.fromHex(\"#E8343C\"), \"MEGA GIFT + DAILY GIFT\", \"Lift together · open the calendar\")\n",
	  "row(3, \"gift\", Color3.fromHex(\"#E8343C\"), \"MEGA GIFT + DAILY GIFT\", \"Lift together · open the calendar\")\n"
	  .. "-- (8 Dec, WINTER LEGEND track) every cane you lift counts, spending never takes it back: 5k / 10k / 20k\n"
	  .. "local legendRow = row(4, \"trophy\", ICE, \"WINTER LEGEND\", \"\")\n" },
	{ "	local days = math.max(0, math.ceil((Advent.EndsAt - workspace:GetServerTimeNow()) / 86400))\n",
	  "	local L = Advent.Legend\n"
	  .. "	if L then\n"
	  .. "		local lifted, nextNeed, stage = tonumber(x.lifted) or 0, nil, 0\n"
	  .. "		for i, need in ipairs(L.Steps) do if lifted >= need then stage = i elseif not nextNeed then nextNeed = need end end\n"
	  .. "		legendRow.Line.Text = if nextNeed then \"Lifted \" .. Kit.Format(lifted) .. \" / \" .. Kit.Format(nextNeed) .. \" · aura grows + 1% EXP\"\n"
	  .. "			else \"Lifted \" .. Kit.Format(lifted) .. \" · MAX: +3% EXP forever\"\n"
	  .. "		legendRow.Head.Text = if stage > 0 then \"WINTER LEGEND \" .. ({ \"I\", \"II\", \"III\" })[stage] else \"WINTER LEGEND\"\n"
	  .. "	end\n"
	  .. "	local days = math.max(0, math.ceil((Advent.EndsAt - workspace:GetServerTimeNow()) / 86400))\n" },
})

return table.concat(out, "\n")
