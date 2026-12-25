-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- ONE ROAD (25 Dec, owner on the drawing: "Yes, build it"; switch IconRoad, needs IconSkin): Star Track goes into Your Road (Shared/UI/IconMenus/Road).
-- With the switch on the Hall of Fame stands after the last Growth Spurt, and nobody sees it, Star Track or a star as a goal before that spurt (who has a star keeps them). Rewards, star rules and saves do not change. Off = both old windows.
local PATCH = {
	{ S.Config.GlowUI, {
		{ "	IconShop = ", "	IconRoad = false, -- (25 Dec) one road: the Growth Spurts, then the Hall of Fame and its stars (Shared/UI/IconMenus/Road)\n	IconShop = " },
	} },
	{ S.Config.Progression, {
		{ "local function build()\n", "local function oneRoad(): boolean return require(script.Parent.GlowUI).On(\"IconRoad\") end -- (25 Dec) the Hall of Fame comes after the last Growth Spurt, not after the 17th\nlocal function build()\n" },
		{ "local at = table.find(stops, bySpurt[alterSpurt(HallOfFame.RequiredAlter)])", "local at = table.find(stops, bySpurt[if oneRoad() then maxSpurts else alterSpurt(HallOfFame.RequiredAlter)])" },
		{ [[	put(stopForAlter(HallOfFame.RequiredAlter), { id = "HofGoal", text = "Hall of Fame", icon = Icons.hof, done = function(data) return HallOfFame.Unlocked(data) end })]],
			[[	if not (ALTERS_OFF and oneRoad()) then put(stopForAlter(HallOfFame.RequiredAlter), { id = "HofGoal", text = "Hall of Fame", icon = Icons.hof, done = function(data) return HallOfFame.Unlocked(data) end }) end]] },
		{ "	if stop.kind == \"hof\" then return famed(data)", "	if stop.kind == \"hof\" and req(\"Alters\").Enabled == false and oneRoad() then return famed(data) end\n	if stop.kind == \"hof\" then return famed(data)" },
	} },
	{ C.RoadClient, {
		{ "local New, Colors = Theme.New, Theme.Colors\n", [[
-- (25 Dec, switch IconRoad) the one road. The old window under this is then never built
local GlowUI = require(Config.GlowUI)
if GlowUI.On("IconRoad") and GlowUI.On("IconSkin") then
	local page
	local ctx = {
		data = ClientData.Get,
		share = function(spurt) -- (the growth card's own sum)
			local data = ClientData.Get()
			if not data or not data.muscles or GrowthSpurts.IsMaxed(data.growthSpurts) or data.growthSpurts + 1 ~= spurt then return 0 end
			local progress = GrowthSpurts.Progress(data, Muscles.Groups, Machines.TrainableMuscles(data.growthSpurts))
			return if progress.ready then 1 else math.min(GrowthSpurts.Share(progress, Muscles.Groups), 0.99)
		end,
		train = function() UIBus.OpenNeeds:Fire() end,
		hall = function() UIBus.OpenHallChoice:Fire() end,
	}
	local function open(stars)
		page = page or require(Shared.UI.IconMenus.Road).Start(ctx)
		if page.modal.isOpen() then return end
		page.open(stars)
		FutureYou.Log("Road_Opened")
		Audio.PlayUI("Whoosh")
	end
	UIBus.OpenRoad.Event:Connect(function() open(false) end)
	UIBus.OpenStarTrack.Event:Connect(function() open(true) end)
	return
end

local New, Colors = Theme.New, Theme.Colors
]] },
	} },
	{ C.StarTrackClient, { -- (its other half, the Hall's board, stays)
		{ "UIBus.OpenStarTrack.Event:Connect(open)\n", "if not (require(Config.GlowUI).On(\"IconRoad\") and require(Config.GlowUI).On(\"IconSkin\")) then UIBus.OpenStarTrack.Event:Connect(open) end -- (25 Dec: else RoadClient opens the one road at the stars)\n" },
	} },
	{ C.HallOfFameClient, {
		{ "	trackButton.Visible = require(Shared.Config.LiveEvents).Unlocked(\"StarTrack\")\n", "	trackButton.Visible = require(Shared.Config.LiveEvents).Unlocked(\"StarTrack\")\n		and (not require(Shared.Config.GlowUI).On(\"IconRoad\") or HallOfFame.StarsOf(d) > 0 or HallOfFame.Qualified(d)) -- (25 Dec: no star goal before the last Growth Spurt)\n" },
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
