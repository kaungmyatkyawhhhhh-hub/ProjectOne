-- GYM ARC patch, 9 Dec 2026 (founder picks after LEGEND v3372): (1) the LEGEND BAR from star 1: every bar a legend lifts
-- has a gold shaft, black steel sleeves and gold collars / end caps (PlateClient, this screen only, recolours: no new
-- parts, no flicker); a legend's held dumbbells get a gold handle (heads stay black steel, owner 9 Dec); the ceremony's
-- card says "NEW: LEGEND BAR". (2) legend titles over the head: LEGEND at star 5, ICON at 10, IMMORTAL at 20, as plain
-- outlined words after the stars, the star in its tier colour (bronze / silver / gold / diamond). (3) Studio test hooks
-- "TestQuiet" (guides seen) and "TestResetPeak" (with TestHallOfFame + TestStars: a save that reset before LEGEND).
-- Run in execute_luau (Edit) while holding the lock. Backup: ServerStorage.LegendBar_Before9Dec.
local SES = game:GetService("ScriptEditorService")
local SS = game:GetService("ServerStorage")
local C = game.ReplicatedStorage.Shared.Config
local SV = game.ServerScriptService.Server
local SPS = game.StarterPlayer.StarterPlayerScripts

local edits = {}
local function patch(scr, list)
	local src = edits[scr] or scr.Source
	for _, p in ipairs(list) do
		local a, b = src:find(p[1], 1, true)
		assert(a, scr.Name .. " not found: " .. p[1]:sub(1, 80))
		assert(not src:find(p[1], b + 1, true), scr.Name .. " twice: " .. p[1]:sub(1, 80))
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
	end
	edits[scr] = src
end

-- 1) Config/HallOfFame: the title steps, the bar colours, the track rows
patch(C.HallOfFame, {
	{ [[HallOfFame.TrackLength = 30 -- (9 Dec, LEGEND: old saves keep their stars and add progress stars)]], [[-- (9 Dec, founder pick) the words after a legend's stars over the head (NameplateClient): plain outlined text
HallOfFame.TitleSteps = {
	{ from = 5, text = "LEGEND" },
	{ from = 10, text = "ICON" },
	{ from = 20, text = "IMMORTAL" },
}
function HallOfFame.TitleOf(stars: number): string?
	local pick = nil
	for _, s in ipairs(HallOfFame.TitleSteps) do
		if (stars or 0) >= s.from then pick = s.text end
	end
	return pick
end
-- (9 Dec, founder pick) the LEGEND BAR from star 1: a legend's bars and held dumbbells (PlateClient, MachineService)
HallOfFame.LegendBarStars = 1
HallOfFame.LegendBar = { shaft = "#E3B341", sleeve = "#1E1F24", collar = "#F2C75C", cap = "#C9982E" }
HallOfFame.TrackLength = 30 -- (9 Dec, LEGEND: old saves keep their stars and add progress stars)]] },
	{ [[[1] = { { icon = "medal", text = "Bronze star tag" },]], [[[1] = { { icon = "dumbbell", text = "LEGEND BAR: gold bars + handles" }, { icon = "medal", text = "Bronze star tag" },]] },
	{ [[[5] = { { icon = "medal", text = "Gold star tag" }, { icon = "sparkles", text = "Gold Star aura" } },]],
	  [[[5] = { { icon = "medal", text = "Gold star tag" }, { icon = "sparkles", text = "Gold Star aura" }, { icon = "star", text = "LEGEND over your head" } },]] },
	{ [[[10] = { { icon = "medal", text = "Diamond star tag" }, { icon = "sparkles", text = "Diamond Star aura" } },]],
	  [[[10] = { { icon = "medal", text = "Diamond star tag" }, { icon = "sparkles", text = "Diamond Star aura" }, { icon = "star", text = "ICON over your head" } },
	[20] = { { icon = "star", text = "IMMORTAL over your head" } },]] },
})

-- 2) NameplateClient: the star in its tier colour + the title word
patch(SPS.NameplateClient, {
	{ [[local LiftRanks = require(Shared.Config.LiftRanks)]], [[local LiftRanks = require(Shared.Config.LiftRanks)
local HallOfFame = require(Shared.Config.HallOfFame)]] },
	{ [[name = string.format('%s <font color="#FFCA42">★%d</font>', name, stars)]],
	  [[-- (9 Dec, founder) the star in its tier's colour (bronze 1, silver 2-4, gold 5-9, diamond 10+) and, from star 5, the
		-- legend word in that colour (LEGEND / ICON / IMMORTAL, Config/HallOfFame.TitleSteps)
		local tierHex = rgb(HallOfFame.TierOf(stars).color)
		local word = HallOfFame.TitleOf(stars)
		name = string.format('%s <font color="%s">★%d%s</font>', name, tierHex, stars, if word then " " .. word else "")]] },
})

-- 3) PlateClient: the LEGEND BAR (a legend on the machine: gold shaft, black sleeves, gold collars / caps)
patch(SPS.PlateClient, {
	{ [[local PlateLook = require(Shared.PlateLook)]], [[local PlateLook = require(Shared.PlateLook)
local HallOfFame = require(Shared.Config.HallOfFame)
local Players = game:GetService("Players")
local LEGEND = HallOfFame.LegendBar
-- (9 Dec, founder pick) the lifter on this machine is a legend (star 1+): their bar is the LEGEND BAR
local function legendOn(model): boolean
	local userId = model:GetAttribute("UserId")
	local who = type(userId) == "number" and Players:GetPlayerByUserId(userId)
	return who ~= nil and who ~= false and (tonumber(who:GetAttribute("FameStars")) or 0) >= HallOfFame.LegendBarStars
end
-- the machine's own shaft part, gold while a legend lifts (its own colour kept in PreLegendColor)
local function tintShaft(model, machine, on: boolean)
	local bar = model:FindFirstChild((machine and machine.load) or "Bar")
	if not (bar and bar:IsA("BasePart")) then return end
	local saved = bar:GetAttribute("PreLegendColor")
	if on then
		if saved == nil then bar:SetAttribute("PreLegendColor", bar.Color) end
		bar.Color = Color3.fromHex(LEGEND.shaft)
	elseif typeof(saved) == "Color3" then
		bar.Color = saved
		bar:SetAttribute("PreLegendColor", nil)
	end
end]] },
	{ [[	local sleeveStart = model:GetAttribute("SleeveStart")
	sleeveStart = if type(sleeveStart) == "number" then sleeveStart else SLEEVE_START
	local diameters, width, biggest = {}, 0, 0]], [[	local sleeveStart = model:GetAttribute("SleeveStart")
	sleeveStart = if type(sleeveStart) == "number" then sleeveStart else SLEEVE_START
	local legend = legendOn(model) -- (9 Dec: the LEGEND BAR's colours)
	local diameters, width, biggest = {}, 0, 0]] },
	{ [[local sleeve = cylinder("Sleeve", SLEEVE.length, SLEEVE.diameter, SLEEVE.color, 0)]], [[local sleeve = cylinder("Sleeve", SLEEVE.length, SLEEVE.diameter, if legend then LEGEND.sleeve else SLEEVE.color, 0)]] },
	{ [[local collar = cylinder("Collar", 0.12, SLEEVE.diameter * 1.45, "#C9CED6", 0)]], [[local collar = cylinder("Collar", 0.12, SLEEVE.diameter * 1.45, if legend then LEGEND.collar else "#C9CED6", 0)]] },
	{ [[local cap = cylinder("EndCap", 0.05, SLEEVE.diameter * 1.08, "#8E949C", 0)]], [[local cap = cylinder("EndCap", 0.05, SLEEVE.diameter * 1.08, if legend then LEGEND.cap else "#8E949C", 0)]] },
	{ [[place(cylinder("FarSleeve", SLEEVE.length, SLEEVE.diameter, SLEEVE.color, 0),]], [[place(cylinder("FarSleeve", SLEEVE.length, SLEEVE.diameter, if legend then LEGEND.sleeve else SLEEVE.color, 0),]] },
	-- the look key: a legend sitting down / leaving redraws the bar; the shaft follows every pass
	{ [[key = table.concat({ if type(load) == "string" then "L" .. load else tostring(model:GetAttribute("Tier")), mode, tostring(mesh), tostring(rest.Position) }, "|")]],
	  [[local legend = machine.plateKind == "Bar" and legendOn(model)
				key = table.concat({ if type(load) == "string" then "L" .. load else tostring(model:GetAttribute("Tier")), mode, tostring(mesh), tostring(rest.Position), if legend then "LEGEND" else "" }, "|")]] },
	{ [[local b = built[model]
		-- (6 Dec, studio-queue) someone just sat on a bar]], [[if machine and machine.plateKind == "Bar" then tintShaft(model, machine, key ~= nil and string.find(key, "LEGEND", 1, true) ~= nil) end
		local b = built[model]
		-- (6 Dec, studio-queue) someone just sat on a bar]] },
})

-- 4) MachineService: a legend's held dumbbells get a gold handle (heads stay polished black steel)
patch(SV.MachineService, {
	{ [[local model = dumbbellModel(tier.weight, scale, tier.plateTier)]], [[local model = dumbbellModel(tier.weight, scale, tier.plateTier)
		-- (9 Dec, founder pick) the LEGEND BAR: a legend's dumbbell handle is gold (heads stay black steel: owner 9 Dec)
		local HoF = require(ReplicatedStorage.Shared.Config.HallOfFame)
		if (tonumber(player:GetAttribute("FameStars")) or 0) >= HoF.LegendBarStars and model.PrimaryPart then
			model.PrimaryPart.Color = Color3.fromHex(HoF.LegendBar.shaft)
		end]] },
})

-- 5) HallOfFameClient: the ceremony card names the new thing
patch(SPS.HallOfFameClient, {
	{ [[Notify.Reward(HallOfFame.StarText(stars) .. " HALL OF FAME", tostring(info.text or ""), "trophy", GOLD, "TitleUnlocked", "hallwoke")]],
	  [[-- (9 Dec, founder pick) something new to use right away: the LEGEND BAR
	local extra = if HallOfFame.Legend then " · NEW: LEGEND BAR (gold bars + handles)" else ""
	Notify.Reward(HallOfFame.StarText(stars) .. " HALL OF FAME", tostring(info.text or "") .. extra, "trophy", GOLD, "TitleUnlocked", "hallwoke")]] },
})

-- 6) PlayerData: Studio test hooks (temporary data only)
patch(SV.PlayerData, {
	{ [[if stars and stars > 0 then data.fame = { stars = math.floor(stars) } end]], [[if stars and stars > 0 then data.fame = { stars = math.floor(stars) } end
			-- (9 Dec) "TestResetPeak" (true, with TestStars): a save that reset BEFORE LEGEND: body back to 5'0" / Alter 2 /
			-- level 60 muscles, its peak (Alter 15, the last spurt, these levels) kept in fame.peak: MakeLegend gives it back
			if stars and stars > 0 and workspace:GetAttribute("TestResetPeak") == true then
				local peak = {}
				for id, entry in pairs(data.muscles) do peak[id] = entry.level end
				data.fame = { stars = math.floor(stars), runs = math.floor(stars), enteredAt = os.time() - 3600,
					peak = { spurts = data.growthSpurts, alter = 15, equipped = 15, muscles = peak } }
				for id in pairs(data.muscles) do data.muscles[id] = { level = 60, xp = 0 } end
				data.stats.levelBase = level * math.floor(stars)
				data.growthSpurts = 3
				data.alter = { highest = 2, equipped = 15 }
			end
			-- (9 Dec) "TestQuiet" (true): every unlock guide counts as seen (fewer cards in the way of a screenshot)
			if workspace:GetAttribute("TestQuiet") == true then pcall(PlayerData.MarkOpenGuidesSeen, data) end]] },
})

-- 7) StarTrackClient: the title ladder on top (founder approved 9 Dec, from Power Lifters' title ladder): ★1 HALL OF
-- FAME · ★5 LEGEND · ★10 ICON · ★20 IMMORTAL in tier colours (outlined kit text), each with the kit's Kit.Bar: reached
-- = full, the next one = your stars toward it, later = empty + dimmed. The window grows by the ladder's height.
patch(SPS.StarTrackClient, {
	{ [[local W, H = 770, 290]], [[local LADDER_H = 40 -- (9 Dec) the title ladder above the track
local W, H = 770, 290 + LADDER_H]] },
	{ [[Size = UDim2.new(1, 0, 1, -(STRIP_H + 4)),]], [[Position = UDim2.fromOffset(0, LADDER_H), Size = UDim2.new(1, 0, 1, -(STRIP_H + 4 + LADDER_H)),]] },
	{ "-- the tiles\n", [[-- the title ladder (9 Dec)
------------------------------------------------------------------------
local LADDER = { { from = 1, text = "HALL OF FAME" } }
for _, s in ipairs(HallOfFame.TitleSteps or {}) do table.insert(LADDER, s) end
local ladder = New("Frame", { Name = "Ladder", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, LADDER_H - 4), Parent = modal.body }, {
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center }),
})
local rungs = {}
for k, step in ipairs(LADDER) do
	local color = HallOfFame.TierOf(step.from).color
	local cell = New("Frame", { Name = "Step" .. k, LayoutOrder = k, BackgroundTransparency = 1, Size = UDim2.new(1 / #LADDER, -10, 1, 0), Parent = ladder })
	local word = Kit.Text({ Name = "Word", Text = HallOfFame.StarText(step.from) .. " " .. step.text, Font = "Chunky", TextSize = 15, TextColor3 = color,
		Size = UDim2.new(1, 0, 0, 19), Parent = cell })
	word:SetAttribute("KeepColor", true)
	Kit.Fit(word, 15, 9)
	local bar, set = Kit.Bar(color, { Name = "Bar", Position = UDim2.fromOffset(6, 23), Size = UDim2.new(1, -12, 0, 10), Parent = cell }, { outline = 1.5 })
	rungs[k] = { from = step.from, color = color, word = word, bar = bar, set = set }
end
local function paintLadder(stars: number)
	local prev = 0
	for k, r in ipairs(rungs) do
		local reached = stars >= r.from
		local isNext = not reached and (k == 1 or stars >= rungs[k - 1].from)
		r.word.TextColor3 = if reached or isNext then r.color else Color3.fromHex(MUTED_HEX)
		r.word.TextTransparency = if reached or isNext then 0 else 0.3
		r.set(if reached then 1 elseif isNext then math.clamp((stars - prev) / math.max(1, r.from - prev), 0, 1) else 0)
		prev = r.from
	end
end

------------------------------------------------------------------------
-- the tiles
]] },
	{ "local stars = HallOfFame.StarsOf(data)\n\tfor n, entry in ipairs(tiles) do", "local stars = HallOfFame.StarsOf(data)\n\tpaintLadder(stars)\n\tfor n, entry in ipairs(tiles) do" },
})

for scr, src in pairs(edits) do
	local fn, err = loadstring(src)
	assert(fn, scr.Name .. " does not compile: " .. tostring(err))
end
assert(not SS:FindFirstChild("LegendBar_Before9Dec"), "already patched? ServerStorage.LegendBar_Before9Dec exists")
local backup = Instance.new("Folder")
backup.Name = "LegendBar_Before9Dec"
for scr in pairs(edits) do
	local copy = scr:Clone()
	if copy:IsA("Script") or copy:IsA("LocalScript") then copy.Disabled = true end
	copy:ClearAllChildren()
	copy.Name = (scr:GetFullName():gsub("%.", "_"))
	copy.Parent = backup
end
backup.Parent = SS
local done = {}
for scr, src in pairs(edits) do
	SES:UpdateSourceAsync(scr, function() return src end)
	table.insert(done, scr.Name)
end
table.sort(done)
return "LEGEND BAR + titles patched: " .. table.concat(done, ", ")
