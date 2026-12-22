-- run in Edit: the coordinator's five notes (23 Dec). Every old text must match exactly once.
local S = game.ReplicatedStorage.Shared
local P = game.StarterPlayer.StarterPlayerScripts
local out = {}
local function patch(s, list)
	local src = s.Source
	for n, pair in ipairs(list) do
		local i, j = src:find(pair[1], 1, true)
		assert(i and not src:find(pair[1], j + 1, true), s:GetFullName() .. " patch " .. n .. " matches " .. (i and "twice" or "never"))
		src = src:sub(1, i - 1) .. pair[2] .. src:sub(j + 1)
	end
	local f, e = loadstring(src)
	assert(f, s.Name .. ": " .. tostring(e))
	s.Source = src
	table.insert(out, s:GetFullName() .. " " .. #src)
end
local boosts = P.ActiveBoostsClient.Round2
local b = boosts.Source
local from = b:find("-- (23 Dec, publish check) a bought EXP boost shows", 1, true)
local to = b:find("local function addMultiplier", 1, true)
patch(boosts, {
	{ b:sub(from, to - 1), [[
-- (23 Dec, publish check + look E) every bought boost shows how long it still runs: the item that ends first ("14m", then seconds)
local function clock(left: number): string
	if left <= 0 or left == math.huge then return "" end
	return if left > 60 then " (" .. math.ceil(left / 60) .. "m)" else " (" .. math.ceil(left) .. "s)"
end
local function timeLeft(...: string): string
	local soonest = math.huge
	for _, item in ipairs(require(Shared.Config.Boosts).Items) do
		for _, key in ipairs({ ... }) do
			local power = item.effects and item.effects[key]
			local ends = if type(power) == "number" and power > 1 then player:GetAttribute("Item_" .. item.id) else nil
			local left = if type(ends) == "number" then ends - Workspace:GetServerTimeNow() else 0
			if left > 0 then soonest = math.min(soonest, left) end
		end
	end
	return clock(soonest)
end
]] },
	{ '"strength", expTimeLeft())', '"strength", timeLeft("gains"))' },
	{ 'readMultiplier("CoinsBoost"), "cash")', 'readMultiplier("CoinsBoost"), "cash", timeLeft("coins"))' },
	{ 'readMultiplier("RepSpeed"), "rep speed")', 'readMultiplier("RepSpeed"), "rep speed", timeLeft("repSpeed", "repAdd"))' },
	{ 'readMultiplier("RegenBoost"), "stamina refill")', 'readMultiplier("RegenBoost"), "stamina refill", timeLeft("regen"))' },
	{ '		table.insert(labels, "infinite stamina")\n		iconOf["infinite stamina"] = "zap"', '		local label = "infinite stamina" .. clock(endless - Workspace:GetServerTimeNow())\n		table.insert(labels, label)\n		iconOf[label] = "zap"' },
	{ 'if label == "infinite stamina" then return', 'if string.find(label, "^infinite stamina") then return' },
	{ 'power = if label == "infinite stamina" then', 'time = string.match(label, "%((%d+[ms])%)$"), today = string.find(label, " today (", 1, true) ~= nil,\n				power = if string.find(label, "^infinite stamina") then' },
	{ '			if a.power ~= b.power then return a.power > b.power end', '			-- (what you paid for and is running out comes first, so it never hides in the "+1")\n			local ta, tb = a.time ~= nil and not a.today, b.time ~= nil and not b.today\n			if ta ~= tb then return ta end\n			if a.power ~= b.power then return a.power > b.power end' },
	{ [[	local inCard = strip ~= nil and strip:IsDescendantOf(playerGui) and strip.Visible and strip.AbsoluteSize.X > 0 and not RightColumn.IsCollapsed()
	do
		local p = strip and strip.Parent
		while inCard and p and p ~= playerGui do
			if p:IsA("GuiObject") and not p.Visible then inCard = false end
			p = p.Parent
		end
	end
	player:SetAttribute("BoostsInCard", inCard)
]], [[	-- (23 Dec, coordinator) the boosts stand on the foot of the card that is up: the growth card or the goal card
	local function isUp(card): boolean
		if not card or not card:IsDescendantOf(playerGui) or not card.Visible or card.AbsoluteSize.X <= 0 or RightColumn.IsCollapsed() then return false end
		local p = card.Parent
		while p and p ~= playerGui do
			if p:IsA("GuiObject") and not p.Visible then return false end
			p = p.Parent
		end
		return true
	end
	local goalCard = require(Shared.UI.GlowHud).GoalCard
	local onStrip = isUp(strip)
	local onGoal = not onStrip and isUp(goalCard)
	local inCard = onStrip or onGoal
	if onGoal then strip = goalCard end
	player:SetAttribute("BoostsInCard", onStrip)
	player:SetAttribute("BoostsInGoal", onGoal)
]] },
	{ '		player:SetAttribute("BoostsInCard", nil)\n', '		player:SetAttribute("BoostsInCard", nil)\n		player:SetAttribute("BoostsInGoal", nil)\n' },
})
patch(S.UI.GlowHud, {
	-- the time in a quieter colour after the number
	{ '		for i = 1, n do w += pic + 4 * k + widthOf(items[i].text, size) + 2 end', '		for i = 1, n do w += pic + 4 * k + widthOf(items[i].text .. (if items[i].time and not items[i].today then " " .. items[i].time else ""), size) + 2 end' },
	{ '		local w = widthOf(item.text, size) + 2\n		Glow.Text(plate, item.text, size, 0, 0, 10, { Name = "Words",', '		local time = if item.time and not item.today then " " .. item.time else ""\n		local w = widthOf(item.text .. time, size) + 2\n		Glow.Text(plate, item.text .. (if time ~= "" then \'<font color="#FFB37A">\' .. time .. "</font>" else ""), size, 0, 0, 10, { Name = "Words", RichText = true,' },
	-- the goal card keeps room for the boosts on its foot
	{ '	card:SetAttribute("GlowStrip", true)\n	local shown = {}', '	card:SetAttribute("GlowStrip", true)\n	GlowHud.GoalCard = card\n	local shown = {}' },
	{ 'UDim2.fromOffset(GlowHud.StripBox().X.Offset, (y + 50) * k)', 'UDim2.fromOffset(GlowHud.StripBox().X.Offset, (y + (if Players.LocalPlayer:GetAttribute("BoostsInGoal") == true then 88 else 50)) * k)' },
	{ '	old.picture:GetPropertyChangedSignal("Image"):Connect(layout)\n', '	old.picture:GetPropertyChangedSignal("Image"):Connect(layout)\n	Players.LocalPlayer:GetAttributeChangedSignal("BoostsInGoal"):Connect(layout)\n' },
})
patch(S.UI.GlowBody, {
	{ '		local titleX = math.max(if ph then side + 4 else side, s.barLeft + 14 - offset)\n		local size = if ph then 26 else 40\n		Glow.Text(stage, "My Body", size, titleX, if ph then 13 else 32,',
		'		-- (PC, 23 Dec coordinator: it crowded your height in the middle) at the left edge over the cards, under Roblox\'s buttons\n		local titleX = if ph then math.max(side + 4, s.barLeft + 14 - offset) else side\n		local size = if ph then 26 else 34\n		Glow.Text(stage, "My Body", size, titleX, if ph then 13 else math.clamp(s.barBottom + 3, 32, 74),' },
})
return table.concat(out, "\n")
