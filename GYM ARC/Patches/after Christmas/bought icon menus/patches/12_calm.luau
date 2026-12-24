-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- (25 Dec, the owner: "the guis are colorful but our map isnt so we can evenly balance it out") the lifting screen and the last scripts with colours of their own ask IconMenus.Paint too: one table for the whole game
local PATCH = {
	{ S.UI.LiftSoul, {
		{ 'local BUTTON = { green = { "#5BF09C", "#16A957", "#0A6E35" }, red = { "#FF7A70", "#DC2F40", "#8C1322" }, dark = { "#59617A", "#2B303D", "#0E1016" } }',
			'local LOOK = require(script.Parent:WaitForChild("IconMenus"):WaitForChild("Paint")).Look -- (every colour of the menus is in that table)\nlocal BUTTON = { green = LOOK.Buttons.green, red = LOOK.Buttons.red, dark = { "#59617A", "#2B303D", "#0E1016" } }' },
		{ 'ImageColor3 = hex("#2FD47A"), ImageTransparency = 0.45', 'ImageColor3 = hex(LOOK.Colors.Green[1]), ImageTransparency = 0.45' },
		{ 'x = 78, up = 408, a = "#8DF0B4", b = "#28B566" }', 'x = 78, up = 408, a = LOOK.Hard.Light[1], b = LOOK.Hard.Light[2] }' },
		{ 'x = 238, up = 408, a = "#8FD0FF", b = "#2F86EA" }', 'x = 238, up = 408, a = LOOK.Hard.Working[1], b = LOOK.Hard.Working[2] }' },
		{ 'x = 80, up = 268, a = "#FFD05A", b = "#F58A1C" }', 'x = 80, up = 268, a = LOOK.Hard.Heavy[1], b = LOOK.Hard.Heavy[2] }' },
		{ 'x = 238, up = 270, a = "#FF9A8C", b = "#E0343F" }', 'x = 238, up = 270, a = LOOK.Hard.PR[1], b = LOOK.Hard.PR[2] }' },
		{ 'Glow.Solid(track, hex("#FFC23D"), 3, { Name = "Good"', 'Glow.Solid(track, hex(LOOK.Colors.Gold[2]), 3, { Name = "Good"' },
		{ 'Glow.Solid(track, hex("#3DEA8E"), 3, { Name = "Perfect"', 'Glow.Solid(track, hex(LOOK.Colors.Green[1]), 3, { Name = "Perfect"' },
	} },
	{ C.ActiveBoostsClient, {
		{ '{ "EXP", "Blue", "star_blue" }, coin = { "Coins", "Gold", "coins" }, timer = { "Speed", "Orange", "bolt" }, zap = { "Stamina", "Green", "treadmill" }, ["heart-pulse"] = { "Cardio", "Green", "treadmill" }', '{ "EXP", "star_blue" }, coin = { "Coins", "coins" }, timer = { "Speed", "bolt" }, zap = { "Stamina", "treadmill" }, ["heart-pulse"] = { "Cardio", "treadmill" }' },
		{ 'flame = { "Pump", "Red", "flame" }, dumbbell = { nil, "Purple", "dumbbell" }', 'flame = { "Pump", "flame" }, dumbbell = { nil, "dumbbell" }' },
		{ 'or { nil, "Blue", "star_blue" }', 'or { nil, "star_blue" }' },
		{ 'skin.Color[look[2] ]', 'skin.Of("Boost")' },
		{ 'skin.Icon(badge, look[3],', 'skin.Icon(badge, look[2],' },
	} },
	{ C.LeaderboardClient, {
		{ 'Paint.Band(band, bright.Color.Orange)', 'Paint.Band(band, Paint.Of("title"))' },
		{ 'if mine then bright.Color.Gold else bright.Color.Blue', 'bright.Of(if mine then "Me" else "Row")' },
	} },
	{ C.SkateClient, { { '.Behind(button, Color3.fromHex("#FF8A3A"), BUTTON.PcSize)', '.Behind(button, require(Shared.UI.IconMenus).Of("Skate"), BUTTON.PcSize)' } } },
	-- (the Christmas Pass: the free row is steel like every card, the premium row stays gold; what you cannot open yet has a lock)
	{ C.XmasPassClient, {
		{ 'local color = if row == "free" then XMAS_GREEN else GOLD', 'local color = if row == "free" then Color3.fromHex("#AEB6C8") else GOLD' },
		{ 'Font = "Chunky", TextSize = 13, TextColor3 = XMAS_GREEN,', 'Font = "Chunky", TextSize = 13, TextColor3 = Color3.new(1, 1, 1),' },
		{ 't.lock.Visible = row == "prem" and not prem', 't.lock.Visible = not claimed and (not reached or row == "prem" and not prem)' },
		{ '(if row == "free" then XMAS_GREEN else GOLD) else nil, if canClaim', 'GOLD else nil, if canClaim' },
	} },
	{ S.UI.GlowStore, { { '.Button.Shop, color = "Orange", tabs', '.Button.Shop, tabs' } } },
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
