-- GYM ARC patch, 9 Dec 2026 (founder, on v3389 shot 2): (1) a LEGEND never reads TINY: the lift rank (TOTAL of lift
-- records; the Hall of Fame never reset those) is at least HEAVY HITTER (rank 4 = 755 lb, what Growth Spurt 6 / 7'0" needs)
-- for a save with a Hall of Fame star. (2) the overhead plate in three lines with gaps: name + ★ title / rank wordmark /
-- ALTER n · crew (the rank art and ALTER shared one row and overlapped). Run in execute_luau (Edit) holding the lock.
local SES = game:GetService("ScriptEditorService")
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

patch(C.HallOfFame, {
	{ [[HallOfFame.LegendBarStars = 1]], [[HallOfFame.LegendBarStars = 1
-- (9 Dec, founder: "a LEGEND must never read TINY") a save with a star shows at least this lift rank (LiftRankService)
HallOfFame.LegendRankFloor = 4 -- HEAVY HITTER (755 lb = Growth Spurt 6, the 7'0" body)]] },
})

patch(SV.LiftRankService, {
	{ [[	local index, rank = LiftRanks.RankFor(total)]], [[	local index, rank = LiftRanks.RankFor(total)
	-- (9 Dec, founder) a legend never reads TINY: a Hall of Fame star = at least the 7'0" body's rank
	local HallOfFame = require(Config.HallOfFame)
	if HallOfFame.StarsOf(data) >= 1 and index < HallOfFame.LegendRankFloor and LiftRanks.Ranks[HallOfFame.LegendRankFloor] then
		index = HallOfFame.LegendRankFloor
		rank = LiftRanks.Ranks[index]
	end]] },
})

patch(SPS.NameplateClient, {
	-- refresh: ALTER · crew on its own line (no leading dot, no width trick)
	{ [[	local restText = table.concat(parts, sep)
	if restText ~= "" and rankLabel.Visible then restText = sep .. restText end
	entry.rest.Text = restText
	entry.rest.Visible = restText ~= ""
	local plain = string.gsub(restText, "<[^>]+>", "")
	-- (rest keeps the old 0.38-stud text: half of the doubled rank row; the row is 9 studs = ~23.7 rest heights; a char averages ~0.45 of a height with the spaces, so the box hugs the text and the line stays centred)
	entry.rest.Size = UDim2.fromScale(math.min(1, (utf8.len(plain) or #plain) * 0.45 / 23.7), 0.5)
	entry.sub.Visible = rankLabel.Visible or restText ~= ""]], [[	local restText = table.concat(parts, sep)
	entry.rest.Text = restText
	entry.rest.Visible = restText ~= ""
	entry.sub.Visible = rankLabel.Visible]] },
	-- build: three rows with gaps (0.63 name, 0.08, 0.76 rank, 0.1, 0.4 alter); the bottom edge stays where it was
	{ [[	local W, H = 9, 1.42]], [[	-- (9 Dec, founder: the rank art covered ALTER 15) three lines: name + ★ title / the rank / ALTER n · crew
	local W, H = 9, 1.97]] },
	{ [[Position = UDim2.fromScale(0, 0.65 / H), Size = UDim2.fromScale(1, 0.76 / H), Parent = gui }, {]],
	  [[Position = UDim2.fromScale(0, 0.71 / H), Size = UDim2.fromScale(1, 0.76 / H), Parent = gui }, {]] },
	{ [[	local rest = New("TextLabel", { Name = "Rest", LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.fromScale(0.4, 0.5), TextScaled = true, RichText = true,
		FontFace = Theme.Fonts.Heading, TextColor3 = MUTED, Text = "", TextTransparency = fade, Parent = sub }, {]],
	  [[	local rest = New("TextLabel", { Name = "Rest", BackgroundTransparency = 1, Position = UDim2.fromScale(0, 1.57 / H), Size = UDim2.fromScale(1, 0.4 / H), TextScaled = true, RichText = true,
		FontFace = Theme.Fonts.Heading, TextColor3 = MUTED, Text = "", TextTransparency = fade, Parent = gui }, {]] },
})

for scr, src in pairs(edits) do assert(loadstring(src), scr.Name .. " does not compile") end
local backup = game.ServerStorage:FindFirstChild("LegendBar_Before9Dec")
for scr in pairs(edits) do
	local copy = scr:Clone()
	copy.Name = "Before_nameplate_" .. scr.Name
	if copy:IsA("Script") or copy:IsA("LocalScript") then copy.Disabled = true end
	copy.Parent = backup
end
local done = {}
for scr, src in pairs(edits) do SES:UpdateSourceAsync(scr, function() return src end) table.insert(done, scr.Name) end
table.sort(done)
return "patched: " .. table.concat(done, ", ")
