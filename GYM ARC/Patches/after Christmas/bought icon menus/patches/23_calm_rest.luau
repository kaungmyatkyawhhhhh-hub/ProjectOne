-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- (25 Dec) the calm walking screen, part two (same switch, IconCalm): trash by walking over it, one key at a time, Coach Dex's guides in one line.
local PATCH = {
	{ game:GetService("ServerScriptService").Server.ChoreService, {
		{ "local hour = {} -- [player] = { start = os.clock(), count = n }\n", "local hour = {} -- [player] = { start = os.clock(), count = n }\n-- (25 Dec, calm walking screen) TRASH IS PICKED UP BY WALKING OVER IT, no key. The server measures: you must have been OUT studs away from this piece since it\n-- appeared (standing still pays nothing, it never appears within 4 studs of you) and have walked here (a jump across the map starts over). Same coins, pause and hourly limit\nlocal WALK = require(Config.GlowUI).On(\"IconCalm\")\nlocal REACH, OUT, FASTEST = 3.5, 7, 60 -- studs, studs, studs a second\nlocal walkable = {} -- [model] = { claim = fn, out = { [player] = true } }\nlocal steps = {} -- [player] = { pos, at }\n" },
		{ "	local prompt = Instance.new(\"ProximityPrompt\")\n", "	local claimed = false\n	local function claim(player)\n		if claimed or not PlayerData.Get(player) or not canClaim(player) then return end\n		claimed = true\n		local coins = math.floor(kind.coins * boost(player) + 0.5)\n		PlayerData.AddCoins(player, coins, \"Gameplay:Chores\")\n		Remotes.PlayerEvent:FireClient(player, \"Reracked\", { coins = coins, kind = kind.id, text = kind.done, pos = model:GetPivot().Position })\n		GameEvents.Fire(\"Chore\", player, 1, { kind = kind.id })\n		live[model], walkable[model] = nil, nil\n		model:Destroy()\n	end\n	if WALK and kind.id == \"Trash\" then\n		walkable[model] = { claim = claim, out = {} }\n		model.Parent = folder()\n		live[model] = os.clock()\n		return\n	end\n	local prompt = Instance.new(\"ProximityPrompt\")\n" },
		{ "	local claimed = false\n	Guard.OnTriggered(prompt, function(player)\n		task.delay(0.15, setPose, player, false)\n		if claimed or not PlayerData.Get(player) or not canClaim(player) then return end\n		claimed = true\n		local coins = math.floor(kind.coins * boost(player) + 0.5)\n		PlayerData.AddCoins(player, coins, \"Gameplay:Chores\")\n		Remotes.PlayerEvent:FireClient(player, \"Reracked\", { coins = coins, kind = kind.id, text = kind.done, pos = model:GetPivot().Position })\n		GameEvents.Fire(\"Chore\", player, 1, { kind = kind.id })\n		live[model] = nil\n		model:Destroy()\n	end)\n", "	Guard.OnTriggered(prompt, function(player)\n		task.delay(0.15, setPose, player, false)\n		claim(player)\n	end)\n" },
		{ "function ChoreService.Start()\n", "local function walkOver()\n	local now = os.clock()\n	for model in pairs(walkable) do if not model.Parent then walkable[model] = nil end end\n	for _, player in ipairs(Players:GetPlayers()) do\n		local character = player.Character\n		local root = character and character:FindFirstChild(\"HumanoidRootPart\")\n		local humanoid = character and character:FindFirstChildOfClass(\"Humanoid\")\n		local last = steps[player]\n		local pos = root and root.Position\n		local walking = pos and humanoid and humanoid.Health > 0 and not humanoid.SeatPart and not root.Anchored and player:GetAttribute(\"OnMachine\") ~= true\n		local walked = walking and last ~= nil and (pos - last.pos).Magnitude <= FASTEST * (now - last.at) + 4\n		steps[player] = if walking then { pos = pos, at = now } else nil\n		for model, w in pairs(walkable) do\n			if not walked then\n				w.out[player] = nil\n			else\n				local d = model:GetPivot().Position - pos\n				local flat = Vector3.new(d.X, 0, d.Z).Magnitude\n				if flat > OUT then w.out[player] = true elseif flat < REACH and math.abs(d.Y) < 8 and w.out[player] then w.claim(player) end\n			end\n		end\n	end\nend\n\nfunction ChoreService.Start()\n	if WALK then task.spawn(function() while true do task.wait(0.2) pcall(walkOver) end end) end\n" },
		{ "lastClaim[p] = nil; hour[p] = nil end)", "lastClaim[p] = nil; hour[p] = nil; steps[p] = nil; for _, w in pairs(walkable) do w.out[p] = nil end end)" },
	} },
	{ C.MachineKeyClient, {
		{ "local pick, pickModel = nil, nil\nlocal function choose()\n", "local pick, pickModel = nil, nil\nlocal CALM = require(Shared.Config.GlowUI).On(\"IconCalm\")\nlocal function choose()\n" },
		{ "			if seen(eye, f.pos + Vector3.new(0, 0.5, 0)) then pick, pickModel = f.p, f.m break end\n		end\n	end\n", "			if seen(eye, f.pos + Vector3.new(0, 0.5, 0)) then pick, pickModel = f.p, f.m break end\n		end\n	end\n	-- (25 Dec, calm walking screen) one key at a time: MOP UP / RE-RACK only while no machine key shows, or while you stand on it (then the machine waits)\n	if CALM then\n		local chores, jobs = workspace:FindFirstChild(\"Chores\"), {}\n		for _, d in ipairs(if chores then chores:GetDescendants() else {}) do\n			if d:IsA(\"ProximityPrompt\") then\n				table.insert(jobs, d)\n				local at = promptPos(d)\n				if root and at and (Vector3.new(at.X, root.Position.Y, at.Z) - root.Position).Magnitude < 3 and math.abs(at.Y - root.Position.Y) < 8 then pick, pickModel = nil, nil end\n			end\n		end\n		local spot = pick and promptPos(pick)\n		local free = player:GetAttribute(\"OnMachine\") ~= true and (spot == nil or not select(2, workspace.CurrentCamera:WorldToViewportPoint(spot))) -- (a machine behind the camera shows no key)\n		for _, d in ipairs(jobs) do if d.Enabled ~= free then d.Enabled = free end end\n	end\n" },
	} },
	{ C.GuideClient, {
		{ "local function tileButton(tile: string): GuiObject?\n	if tile == \"GrowthSpurt\" then\n", "local calm = if require(Shared.Config.GlowUI).On(\"IconCalm\") then require(Shared.UI.IconMenus.Calm) else nil -- (25 Dec) walking: Coach Dex says one line, gone after 4 s; the arrow stays\nlocal calmLine = false\nlocal function tileButton(tile: string): GuiObject?\n	if calm and tile == \"GrowthSpurt\" then return UIBus.SpurtStrip end\n	if tile == \"GrowthSpurt\" then\n" },
		{ "	skip.SetShown(true)\n	Audio.PlayUI(\"Whoosh\")\n	dialog.Show(", "	calmLine = calm ~= nil and calm.Walking()\n	if calmLine then\n		Audio.PlayUI(\"Whoosh\")\n		calm.Line(calm.Words[guide.id] or guide.lines[#guide.lines])\n		task.delay(if guide.tile or guide.place then 0 else 4, function() if running == run then point(run) end end)\n	else\n	skip.SetShown(true)\n	Audio.PlayUI(\"Whoosh\")\n	dialog.Show(" },
		{ "		if running == run then point(run) end\n	end)\n	-- (4 Dec, early-game rework #14", "		if running == run then point(run) end\n	end)\n	end\n	-- (4 Dec, early-game rework #14" },
		{ "			skip.SetShown(not hide) --", "			skip.SetShown(not hide and not calmLine) --" },
	} },
	{ C.StoryClient, {
		{ "if bandBottom > 0 then bandBottom + 6 else Notify.Top)\n", "if bandBottom > 0 then bandBottom + 6 else Notify.Top + (if require(ReplicatedStorage.Shared.Config.GlowUI).On(\"IconCalm\") then 10 else 0)) -- (25 Dec: clear of the slim growth bar)\n" },
	} },
	{ C.AdventClient, {
		{ "	pill:SetDot(Advent.ReadyCount(claimed) > 0 or canTrade)\n", "	if pill.button then pill.button:SetAttribute(\"Present\", Advent.ReadyCount(claimed) > 0) end -- (25 Dec, calm walking screen: the tile stays on the screen only for a present)\n	pill:SetDot(Advent.ReadyCount(claimed) > 0 or canTrade)\n" },
	} },
}
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[2], 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": already in")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (a script over 200,000 letters cannot be set through .Source)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
