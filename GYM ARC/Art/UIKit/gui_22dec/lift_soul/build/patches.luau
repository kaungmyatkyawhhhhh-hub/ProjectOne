-- The hooks for LiftSoul (the lifting screen with a face, owner's yes 24 Dec). Run in Edit, once, after LiftSoul.luau is in Shared/UI.
-- All or nothing: every piece must be found exactly once and every script must still compile, or nothing is written.
local Shared = game.ReplicatedStorage.Shared
local UI = Shared.UI
local C = game.StarterPlayer.StarterPlayerScripts
local HUD = { { "\treturn hud\nend\n", "\trequire(LIFTSOUL).Attach(hud) -- (24 Dec) the lifting screen with a face draws over this one (Config/GlowUI Switch.Lift)\n\treturn hud\nend\n" } }
local RACK = {
	{ "\nreturn PlateRack", [[

-- (24 Dec) what the lifting screen with a face (LiftSoul) shows and taps: the same functions as this rack's own buttons
PlateRack.Soul = {
	state = state, plates = platesFor, lockedTap = lockedTap,
	need = function(plate) return (needOf(plate)) end,
	counts = function() return counts end,
	order = function() return loadOrder end,
	fits = function(s, list, plate) return fitsWith(list, loadOrder, plate.key, s.barK) end,
	change = function(plate, delta) change(plate, delta) end,
	undo = function()
		local s = state()
		local outer = s and outerPlate(platesFor(s))
		if not outer then Audio.PlayUI("Denied") return end
		Audio.PlayUI("Click")
		change(outer, -1)
	end,
	best = function()
		Audio.PlayUI("Click")
		ctx.loadBest()
		shownKey = nil
		task.defer(PlateRack.Refresh)
	end,
	-- a weight stack / a speed: the words now, what the next locked one needs, at the end?, at the start?
	steps = function(s)
		local tiers = s.machine.tiers
		local at, atEnd, atStart, need = tiers[s.view], true, true, nil
		for t = 1, #tiers do
			if Machines.IsReal(s.machine, t) then
				if t < s.view then atStart = false end
				if t > s.view and t <= s.over then atEnd = false end
				if t > s.over and t > s.view and not need then need = Muscles.FormatSmall(Muscles.Shown(tiers[t].unlockLevel), 3) .. " EXP" end
			end
		end
		local own = at.label and string.sub(at.label, 1, 1) ~= "+"
		return if own then at.label else tostring(at.weight) .. " " .. string.lower(at.unit or "lb"), need, atEnd, atStart
	end,
	step = function(dir)
		local s = state()
		if not s then return end
		local t = s.view + dir
		while t >= 1 and t <= #s.machine.tiers and not Machines.IsReal(s.machine, t) do t += dir end
		if t < 1 or t > #s.machine.tiers or (dir > 0 and t > s.over) then Audio.PlayUI("Denied") return end
		Audio.PlayUI("TabTick", { volume = 0.6 })
		ctx.select(t)
		task.defer(PlateRack.Refresh)
	end,
}

return PlateRack]] },
	{ "return best.lb, if open and ui and", "return best.lb, if open and require(LIFTSOUL).On() then require(LIFTSOUL).Control(best.key) elseif open and ui and" },
}
-- the timing bar and the push meter: the new-look versions, for this screen too
local SWITCH = { { 'WaitForChild("GlowUI")).On("Hud") then return', 'WaitForChild("GlowUI")).On(if require(game:GetService("ReplicatedStorage").Shared.Config.GlowUI).On("Lift") then "Lift" else "Hud") then return' } }
local TUTORIAL = {
	{ 'weight .. " lb loaded. Tap Done." else', 'weight .. " lb loaded. Tap " .. (if require(Shared.UI.LiftSoul).On() then "LIFT!" else "Done.") else' },
	{ "\t\tlocal function control(name)\n", "\t\tlocal soul = require(Shared.UI.LiftSoul)\n\t\tlocal function control(name)\n\t\t\tif soul.On() then return soul.Control(name) end\n" },
	{ [[if rackOpen then "Tap Done" else "Leave bench"]], [[if rackOpen then (if soul.On() then "Tap LIFT!" else "Tap Done") else (if soul.On() then "Tap Stop" else "Leave bench")]] },
	{ [[then return control("PlatesOpen"), "Tap Done" end]], [[then return control("PlatesOpen"), if soul.On() then "Tap LIFT!" else "Tap Done" end]] },
}
local function with(list, find, put) local out = table.clone(list) table.insert(out, { find, put }) return out end
local PATCH = {
	{ Shared.Config.GlowUI, {
		{ "\tWindows = false,", "\tLift = false, -- (24 Dec) the lifting screen with a face (Shared/UI/LiftSoul), apart from the rest: works with the old look round it. Studio: TestLift\n\tWindows = false," },
		{ [[GetAttribute("TestGlow") == true]], [[GetAttribute(if screen == "Lift" then "TestLift" else "TestGlow") == true]] },
	} },
	{ UI.MachineHud, HUD, "script.Parent.LiftSoul" },
	{ UI.MachineHud.Round2, HUD, "script.Parent.Parent.LiftSoul" },
	{ UI.PlateRack, RACK, "Shared.UI.LiftSoul" },
	{ UI.PlateRack.Round2, RACK, "Shared.UI.LiftSoul" },
	{ UI.ActiveRep, SWITCH },
	{ UI.RepFeel, SWITCH },
	{ UI.ActiveRep.Round2, {
		{ "sweet = sweet, tick = tick, word = word, stroke = stroke }\n\ttrack.Visible = false\n", "sweet = sweet, tick = tick, word = word, stroke = stroke }\n\ttrack.Visible = false\n\trequire(Shared.UI.LiftSoul).Rhythm(ui) -- (24 Dec) drawn there as a loaded barbell\n" },
		{ "local function say(text: string, color: Color3)\n\tif not ui then return end\n", "local function say(text: string, color: Color3)\n\tif not ui then return end\n\tif require(Shared.UI.LiftSoul).Say(text) then return end\n" },
	} },
	{ UI.TopBar, {
		{ "local on = not UIBus.MenuOpen and not geneticsOpen and not SideMenu.IsHidden(false)\n", "local on = not UIBus.MenuOpen and not geneticsOpen and not SideMenu.IsHidden(false) and game:GetService(\"Players\").LocalPlayer:GetAttribute(\"LiftHud\") ~= true -- (24 Dec: only LiftSoul sets it in this look)\n" },
		{ "UIBus.MenuClosed.Event:Connect(refreshVisible)\n", "UIBus.MenuClosed.Event:Connect(refreshVisible)\ngame:GetService(\"Players\").LocalPlayer:GetAttributeChangedSignal(\"LiftHud\"):Connect(function() refreshVisible() end)\n" },
	} },
	{ C.MusicPlayerClient, { { "\tmain:setEnabled(true) -- (10 Dec", "\tmain:setEnabled(game:GetService(\"Players\").LocalPlayer:GetAttribute(\"LiftHud\") ~= true) -- (10 Dec" } } },
	{ C.ActiveBoostsClient, { { [[and player:GetAttribute("WindowOpen") ~= true]], [[and player:GetAttribute("WindowOpen") ~= true and player:GetAttribute("LiftHud") ~= true]] } } },
	{ C.GoldenPlateClient, { { "\t\tchip.Position = UDim2.new(0.5, 0, 0, 6)\n", "\t\t-- (24 Dec) under the big weight of the new lifting screen (LiftSoul), not on it\n\t\tlocal low = player:GetAttribute(\"LiftHud\") == true and require(Shared.UI.LiftSoul).On()\n\t\tchip.Position = UDim2.new(0.5, 0, 0, if low then 88 else 6)\n" } } },
	-- old look, phone (first-ten-minutes check of v4793): the BLIZZARD chip and its X lay on the growth card
	{ C.BlizzardClient, { { "\tchip.Size = UDim2.fromOffset(40 + math.ceil(tw) + 8 + math.ceil(sw) + 10 + 46 + 12, 34)\n", [[
	chip.Size = UDim2.fromOffset(40 + math.ceil(tw) + 8 + math.ceil(sw) + 10 + 46 + 12, 34)
	-- (24 Dec, first-ten-minutes check: the chip and its X lay on the growth card on a phone) it stops left of that card
	local strip = playerGui:FindFirstChild("RightColumn")
	strip = strip and strip.Enabled and strip:FindFirstChild("Strip", true)
	local shift, k = 0, chip.AbsoluteSize.X / math.max(chip.Size.X.Offset * chipScale.Scale, 1)
	if strip and k > 0 and strip.AbsoluteSize.X > 0 and strip.AbsolutePosition.X > gui.AbsoluteSize.X / 2 then
		shift = math.min(0, (strip.AbsolutePosition.X - gui.AbsoluteSize.X / 2) / k - chip.Size.X.Offset / 2 - 19)
	end
	chip.Position = UDim2.new(0.5, math.floor(shift), 0, 10 + Kit.TopReservePx())
]] } } },
	-- the tutorial's tapping hand: left of the new rep number, not on it
	{ C.TutorialTapsClient, { { "Vector2.new(0.9, 0.3) else", "Vector2.new(if require(Shared.UI.LiftSoul).On() then 0.8 else 0.9, 0.3) else" } } },
	{ C.TutorialClient, TUTORIAL },
	{ C.TutorialClient.Round2, TUTORIAL },
	{ C.IntensityClient, { { "local lastMachine, shown = nil, nil\n", "local lastMachine, shown = nil, nil\nrequire(Shared.UI.LiftSoul).Intensity = { pick = pick, level = function() return shown end } -- (24 Dec) the four faces\n" } } },
	{ C.MachineClient, {
		{ "exitButton.Activated:Connect(requestLeave)\n", "exitButton.Activated:Connect(requestLeave)\nhud.doStop = requestLeave -- (24 Dec: LiftSoul's buttons call these three)\n" },
		{ [[	hud.autoButton.Activated:Connect(function()
		if player:GetAttribute("Pass_AutoLift") == true then]], [[	hud.doAuto = function()
		if player:GetAttribute("Pass_AutoLift") == true then]] },
		{ [[PromptGamePassPurchase(player, Monetization.PassByKey.AutoLift.id)
		end
	end)
	player:GetAttributeChangedSignal("Pass_AutoLift"):Connect(refreshAuto)]], [[PromptGamePassPurchase(player, Monetization.PassByKey.AutoLift.id)
		end
	end
	hud.autoButton.Activated:Connect(hud.doAuto)
	player:GetAttributeChangedSignal("Pass_AutoLift"):Connect(refreshAuto)]] },
		{ [[hud.changeButton.Activated:Connect(function()
	if current and current.machine.dumbbell then pickFor(current.model) end
end)]], [[hud.doExercise = function()
	if current and current.machine.dumbbell then pickFor(current.model) end
end
hud.changeButton.Activated:Connect(hud.doExercise)]] },
	} },
}
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local put = if item[3] then (string.gsub(p[2], "LIFTSOUL", item[3])) else p[2]
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. put .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (MachineClient is over the 200,000 letters .Source may be set to)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
