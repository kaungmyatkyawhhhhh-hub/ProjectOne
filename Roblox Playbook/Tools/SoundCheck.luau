-- SoundCheck (27 Dec 2026): reads the sound list and every script, changes nothing. Run in Edit with execute_luau.
-- For a game with ReplicatedStorage.Shared.Config.Sounds: Name = { ids = { ... }, ... } on one line each.
-- OFTEN = sounds a player hears hundreds of times: they need 3 clips or more. Change the list per game.
local OFTEN = { "Clank", "PlateKnock", "BarRattle", "PlateSlide", "FloorThud", "Breath", "LiftGrunt", "RepTick", "SetComplete", "BigRep", "ArmTap", "TreadmillStep" }
local NEED = 3
local module = game.ReplicatedStorage.Shared.Config.Sounds
local clips, order = {}, {}
for line in module.Source:gmatch("[^\n]+") do
	local name, ids = line:match("^%s*([%w_]+)%s*=%s*{%s*ids%s*=%s*{(.-)}")
	if name and not clips[name] then clips[name] = select(2, ids:gsub("%d%d%d%d%d+", "")) order[#order + 1] = name end
end
local used, n = {}, 0
for _, root in { game.ReplicatedStorage, game.ServerScriptService, game.StarterPlayer, game.StarterGui } do
	for _, s in root:GetDescendants() do
		if s:IsA("LuaSourceContainer") and s ~= module and not s:GetFullName():find("MuscleData") then
			n += 1 if n % 60 == 0 then task.wait() end
			for word in s.Source:gmatch("[%a][%w_]+") do if clips[word] then used[word] = true end end
		end
	end
end
local out, bad = {}, 0
for _, name in OFTEN do
	local c = clips[name] or 0
	if c < NEED then bad += 1 out[#out + 1] = ("FAIL often heard, %d clip(s), needs %d: %s"):format(c, NEED, name) end
end
local empty, idle = {}, {}
for _, name in order do
	if clips[name] == 0 then empty[#empty + 1] = name end
	if not used[name] then idle[#idle + 1] = name end
end
if #empty > 0 then out[#out + 1] = "WARN no clip yet: " .. table.concat(empty, ", ") end
if #idle > 0 then out[#out + 1] = ("WARN %d never named in a script (or the name is put together from parts): %s"):format(#idle, table.concat(idle, ", ")) end
out[#out + 1] = ("%s | %d sounds, %d scripts read, %d often-heard sounds with too few clips"):format(if bad == 0 then "PASS" else "FAIL", #order, n, bad)
return table.concat(out, "\n")
