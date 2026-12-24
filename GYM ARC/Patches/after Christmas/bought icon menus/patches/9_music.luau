-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- THE PHONE'S MUSIC ROW. Run after 8_skin.luau. No switch: it mends the old look too.
-- Open, the row is as wide as the tiles' whole corner: the tiles, the Xmas button and the growth card step aside until it folds. It folds by itself after 8 s without a tap. The volume card stays on the screen.
local PATCH = {
	{ C.MusicPlayerClient, {
		{ "	volCard.Position = UDim2.fromOffset(p.X, p.Y + s.Y + 8)\n", "	local right = volGui.AbsoluteSize.X - volCard.AbsoluteSize.X - 8 -- (on a phone the pill stands far right: the card stays on the screen)\n	volCard.Position = UDim2.fromOffset(math.max(8, math.min(p.X, right)), p.Y + s.Y + 8)\n" },
		{ "main:bindEvent(\"selected\", function()\n	showVolume()\n", [[
-- (a phone or a small tablet: the open row covers the tiles, Xmas and the growth card. They step aside while it is open: TopBar and RightColumn read MusicOpen)
local touches = 0
local function stayOpen()
	touches += 1
	local mine = touches
	if Players.LocalPlayer:GetAttribute("MusicOpen") ~= true then return end
	task.delay(8, function() if mine == touches and main.isSelected then main:deselect() end end) -- (forgotten open: the growth card must come back)
end
for _, icon in ipairs({ back, play, nextIcon, station }) do icon:bindEvent("selected", stayOpen) end
Audio.VolumesChanged.Event:Connect(function() if main.isSelected then stayOpen() end end)
-- (a phone: NEXT and the station stood past the screen's edge, so the coins and EXP pills give the row their room)
local function others(on: boolean)
	if on == false and not narrow() then return end
	for _, name in ipairs({ "Coins", "Level" }) do
		local icon = Icon.getIcon(name)
		if icon then icon:setEnabled(on and (name == "Level" or Players.LocalPlayer:GetAttribute("WindowOpen") ~= true)) end
	end
end
main.widget:GetPropertyChangedSignal("AbsolutePosition"):Connect(function() if volGui.Enabled then placeVolume() end end) -- (the pill slides to its new place)
main:bindEvent("selected", function()
	local cam = workspace.CurrentCamera
	if cam and cam.ViewportSize.X < 1200 then Players.LocalPlayer:SetAttribute("MusicOpen", true) end
	others(false)
	stayOpen()
	volGui.Enabled = true -- (first: a layer that is off gives a wrong screen size)
	showVolume()
]] },
		{ "main:bindEvent(\"deselected\", function()\n", "main:bindEvent(\"deselected\", function()\n	Players.LocalPlayer:SetAttribute(\"MusicOpen\", nil)\n	others(true)\n" },
	} },
	{ S.UI.TopBar, {
		{ "	if tileGui then tileGui.Enabled = on and not lift end\n", "	if tileGui then tileGui.Enabled = on and not lift and me:GetAttribute(\"MusicOpen\") ~= true end -- (the phone's music row is open)\n" },
		{ "game:GetService(\"Players\").LocalPlayer:GetAttributeChangedSignal(\"MenuTilted\")", "game:GetService(\"Players\").LocalPlayer:GetAttributeChangedSignal(\"MusicOpen\"):Connect(function() refreshVisible() end)\ngame:GetService(\"Players\").LocalPlayer:GetAttributeChangedSignal(\"MenuTilted\")" },
	} },
	{ S.UI.RightColumn, {
		{ "not coverOpen() and not liftHidden()\n", "not coverOpen() and not liftHidden() and Players.LocalPlayer:GetAttribute(\"MusicOpen\") ~= true -- (the phone's music row is open)\n" },
		{ "	UIBus.MenuClosed.Event:Connect(refreshCovered)\n", "	UIBus.MenuClosed.Event:Connect(refreshCovered)\n	Players.LocalPlayer:GetAttributeChangedSignal(\"MusicOpen\"):Connect(refreshCovered)\n" },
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
