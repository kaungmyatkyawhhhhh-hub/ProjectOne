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
