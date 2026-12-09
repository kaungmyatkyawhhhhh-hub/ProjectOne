-- Roll heartbeat (10 Dec 2026, study "2026-12-10 Boredom + 1k CCU study" fix #2), worker dex-shop.
-- Run in the GYM ARC Studio (Edit) through execute_luau while holding the lock. Idempotent: a patch already applied is skipped.
-- Backups of every touched script: ServerStorage.ScriptBackups.RollHeartbeat_10Dec.
--   1. Config.GrowthSpurts: MilestoneRolls = a free trainer roll at 25 / 50 / 75% of every stage bar (was 50% only).
--   2. Server.SpurtMilestoneService: pays MilestoneRolls instead of the hard-coded 50% roll.
--   3. RollNowClient: a FREE card at every quarter (letting a card go only stops COIN cards; owner 8 Dec complaint was the
--      coin card), and the card says "N / 23 collected". Extra rolls on the spot = the roll card ROLL NOW opens: after the free
--      roll it sells rolls at Trainers.RollCost (150, owner's fixed-price rule; founder 10 Dec chose (a)).
--   4. PumpShopClient: Coach Dex's window shows "N / 23 COLLECTED" next to its title (plain kit text, gold, no pill).
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts

local function count(s, p)
	local n, i = 0, 1
	while true do
		local a, b = s:find(p, i, true)
		if not a then return n end
		n += 1
		i = b + 1
	end
end
local function replace(s, old, new)
	local a, b = s:find(old, 1, true)
	return s:sub(1, a - 1) .. new .. s:sub(b + 1)
end

local bk
if _G.ROLLHB_DRY ~= true then
	local backups = SS:FindFirstChild("ScriptBackups") or Instance.new("Folder")
	backups.Name = "ScriptBackups"
	backups.Parent = SS
	bk = backups:FindFirstChild("RollHeartbeat_10Dec") or Instance.new("Folder")
	bk.Name = "RollHeartbeat_10Dec"
	bk.Parent = backups
end

local DRY = _G.ROLLHB_DRY == true -- dry run: check anchors + compile, change nothing
local log = {}
-- patch(script, marker, { {old, new}, ... }): skipped when marker is already in the source; every old must occur once
local function patch(scr, marker, edits)
	local src = scr.Source
	if src:find(marker, 1, true) then table.insert(log, scr.Name .. ": already patched") return end
	for _, e in ipairs(edits) do
		local n = count(src, e[1])
		if n ~= 1 then error(scr.Name .. ": anchor found " .. n .. "x: " .. e[1]:sub(1, 60)) end
	end
	if DRY then
		for _, e in ipairs(edits) do src = replace(src, e[1], e[2]) end
		local fn, err = loadstring(src)
		table.insert(log, scr.Name .. ": dry ok, compile " .. (if fn then "OK" else ("FAIL " .. tostring(err))))
		return
	end
	if not bk:FindFirstChild(scr.Name) then
		local copy = scr:Clone()
		copy.Disabled = true
		copy.Parent = bk
	end
	for _, e in ipairs(edits) do src = replace(src, e[1], e[2]) end
	scr.Source = src
	table.insert(log, scr.Name .. ": patched (" .. #edits .. " edits)")
end

-- 1. Config.GrowthSpurts
patch(RS.Shared.Config.GrowthSpurts, "GrowthSpurts.MilestoneRolls", {
	{ "GrowthSpurts.MilestoneCoins = { 50, 100, 150, 100 }",
	  "GrowthSpurts.MilestoneCoins = { 50, 100, 150, 100 }\n"
	  .. "-- (10 Dec, Boredom study fix #2: the trainer roll is the heartbeat) a free trainer roll at every quarter of the bar\n"
	  .. "-- (was the 50% step only), so each 3-6 min gap ends in a surprise right where you stand (RollNowClient)\n"
	  .. "GrowthSpurts.MilestoneRolls = { [25] = 1, [50] = 1, [75] = 1 }" },
})

-- 2. Server.SpurtMilestoneService
patch(SSS.Server.SpurtMilestoneService, "MilestoneRolls", {
	{ "if GrowthSpurts.Milestones[i] == 50 then",
	  "local give = (GrowthSpurts.MilestoneRolls or { [50] = 1 })[GrowthSpurts.Milestones[i]] or 0 -- (10 Dec: every quarter)\n\t\tif give > 0 then" },
	{ "pcall(TrainerService.AddFreeRolls, player, 1)", "pcall(TrainerService.AddFreeRolls, player, give)" },
	{ "rolls += 1", "rolls += give" },
})

-- 3. RollNowClient
patch(SPS.RollNowClient, "local function collected(", {
	{ "local function fill(kind: string, data)",
	  "-- (10 Dec, Boredom study fix #2) the collection on the card: different trainers you own / all trainers\n"
	  .. "local function collected(data): (number, number)\n"
	  .. "\tlocal seen, n = {}, 0\n"
	  .. "\tfor _, copy in ipairs(trainersOf(data).copies or {}) do\n"
	  .. "\t\tif type(copy) == \"table\" and copy.id and Trainers.ById[copy.id] and not seen[copy.id] then seen[copy.id] = true n += 1 end\n"
	  .. "\tend\n"
	  .. "\treturn n, #Trainers.List\n"
	  .. "end\n\n"
	  .. "local function fill(kind: string, data)" },
	{ "card.SetText(\"A new trainer could be yours. Roll right here!\")",
	  "local have, all = collected(data)\n\t\tcard.SetText(\"Roll right here! \" .. have .. \" / \" .. all .. \" trainers collected.\")" },
	{ "card.SetText(\"You have \" .. Kit.Format(tonumber(data and data.coins) or 0) .. \" coins. A roll is \" .. Kit.Format(Trainers.RollCost) .. \".\")",
	  "local have, all = collected(data)\n\t\tcard.SetText(\"A roll is \" .. Kit.Format(Trainers.RollCost) .. \" coins. \" .. have .. \" / \" .. all .. \" trainers collected.\")" },
	-- (10 Dec) letting a card go stops COIN cards for the session; a new FREE roll (every bar quarter now) still shows
	{ "if dismissed or (kind == \"coins\" and coinShown) then return end",
	  "if (dismissed and kind ~= \"free\") or (kind == \"coins\" and coinShown) then return end" },
})

-- 4. PumpShopClient (Coach Dex window)
patch(SPS.PumpShopClient, "local function updateCollected()", {
	{ "local function showShopTabs()",
	  "-- (10 Dec, Boredom study fix #2) Coach Dex shows the trainer collection next to his window title: plain gold kit text\n"
	  .. "-- (no pill), only in his shop\n"
	  .. "local collectedLabel\n"
	  .. "local function updateCollected()\n"
	  .. "\tlocal holder = modal.title and modal.title.Parent\n"
	  .. "\tlocal row = holder and holder.Parent\n"
	  .. "\tif not row then return end\n"
	  .. "\tif not collectedLabel then\n"
	  .. "\t\tcollectedLabel = Kit.Text({ Name = \"Collected\", Text = \"\", Font = \"Chunky\", TextSize = 16, TextColor3 = Colors.Gold, LayoutOrder = 3,\n"
	  .. "\t\t\tSize = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, Parent = row })\n"
	  .. "\tend\n"
	  .. "\tlocal Trainers = require(Shared.Config.Trainers)\n"
	  .. "\tlocal seen, n = {}, 0\n"
	  .. "\tfor _, copy in ipairs(((data().trainers or {}).copies) or {}) do\n"
	  .. "\t\tif type(copy) == \"table\" and copy.id and Trainers.ById[copy.id] and not seen[copy.id] then seen[copy.id] = true n += 1 end\n"
	  .. "\tend\n"
	  .. "\tcollectedLabel.Text = n .. \" / \" .. #Trainers.List .. \" TRAINERS COLLECTED\"\n"
	  .. "\tcollectedLabel.Visible = shopId == \"Coach\"\n"
	  .. "end\n\n"
	  .. "local function showShopTabs()" },
	{ "modal.setTitle(shop().title)", "modal.setTitle(shop().title)\n\tpcall(updateCollected)" },
	{ "or key == \"alter\" or key == \"plateTiers\") then refresh() end",
	  "or key == \"alter\" or key == \"plateTiers\") then refresh() end\n\tif key == \"trainers\" and modal.isOpen() then pcall(updateCollected) end" },
})

return table.concat(log, "\n")
