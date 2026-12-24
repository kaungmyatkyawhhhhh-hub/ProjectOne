-- CALM LOOK check (25 Dec, the owner: no studs in our game, menus as calm as the map, then "Use A": dark steel + gold). Run in a Play (Client). Must FAIL on the version before (v4902 and the auras' one).
-- Opens every window and looks at what is really drawn: no tread picture, none of the old bright values, no big surface louder than our own weight plates. X buttons and red dots stay bright.
local player = game.Players.LocalPlayer
local gui = player.PlayerGui
local TREAD = "110112633789142"
local OLD = {}
for h in string.gmatch("FFAE1A FF7A00 C23C00 2FB4FF 0A6CFF 0534B0 E05BFF A015E6 560A9C FF6A3D F01818 8F0412 FFE23A FFAE00 C06000 5DFF5A 0EC238 046A22 4DFF62 08B52E 067A24 5BF09C 16A957 0A6E35 28B566 2F86EA F58A1C E0343F FF7A1A 8DFFBD", "%x+") do OLD[string.lower(h)] = true end
local WINDOWS = { "", "Store", "HomeMenu", "DailyQuests", "Inventory", "Emotes", "MusclesScreen", "Christmas", "XmasPass", "Trainers", "Ranks", "Road", "StarTrack", "Profile", "Settings", "Codes", "Updates", "Crew", "PumpShop", "AuraRoll", "GeneticsScreen", "SpurtNeeds", "ArmLadder" }
-- (execute_luau has its own copy of every module, so what is open is read from the screen itself, never from Kit.Modals)
local function isOpen(name) local plate = gui:FindFirstChild("MenuPlate") return name == "" or plate and plate.Enabled or gui:FindFirstChild(name) and gui[name].Enabled end
-- a soft glow in a rarity's or trainer's colour stays: colour that carries information (coordinator, 25 Dec)
local INFO = { HeroGlow = true, Glow = true, TileGlow = true, Best = true }
local out, bad, seen = {}, 0, 0
local function shown(item)
	local at = item
	while at and at ~= gui do
		if at:IsA("GuiObject") and not at.Visible or at:IsA("LayerCollector") and not at.Enabled then return false end
		at = at.Parent
	end
	return at == gui
end
local function kept(item) -- what stays bright on purpose: X, stop and other red buttons, red dots, pictures
	local at = item
	while at and at ~= gui do
		if INFO[at.Name] or at.Name == "Dot" or at.Name == "Close" or at.Name == "GlowX" or at.Name == "X" or at.Name == "Stop" then return true end
		at = at.Parent
	end
	return false
end
local function loud(c) local _, s, v = c:ToHSV() return s > 0.62 and v > 0.96 end -- (Gold's lightest is 0.57 / 0.94)
local function look(where)
	local tread, old, bright, other = 0, {}, {}, {}
	for _, d in gui:GetDescendants() do
		if d:IsA("ImageLabel") and string.find(d.Image, TREAD, 1, true) and shown(d) then tread += 1 end
		if d:IsA("UIGradient") and d.Enabled and d.Parent:IsA("GuiObject") and shown(d.Parent) and not kept(d) then
			seen += 1
			-- a big plate in another colour than steel, gold, green or red
			local m, box = d.Color.Keypoints[math.ceil(#d.Color.Keypoints / 2)].Value, d.Parent.AbsoluteSize
			local h, sat, v = m:ToHSV()
			if box.X > 40 and box.Y > 24 and sat > 0.5 and v > 0.4 and (d.Parent.BackgroundTransparency < 0.5 or d.Parent:IsA("ImageLabel")) and not (h > 0.09 and h < 0.165 or h > 0.33 and h < 0.45 or h < 0.025 or h > 0.96) then other[d.Parent:GetFullName():gsub("^.-PlayerGui%.", "") .. " #" .. m:ToHex()] = true end
			for _, p in d.Color.Keypoints do if OLD[p.Value:ToHex()] then old[d.Parent:GetFullName():gsub("^.-PlayerGui%.", "") .. " #" .. p.Value:ToHex()] = true end end
		end
		if d:IsA("GuiObject") and not d:IsA("TextLabel") and shown(d) and not kept(d) and d.AbsoluteSize.X > 24 and d.AbsoluteSize.Y > 5 then
			local c = if d:IsA("ImageLabel") and d.Image ~= "" and d.ImageTransparency < 0.5 then d.ImageColor3 elseif d.BackgroundTransparency < 0.5 then d.BackgroundColor3 else nil
			local g = d:FindFirstChildOfClass("UIGradient")
			if c then
				local list = if g and g.Enabled then g.Color.Keypoints else { { Value = Color3.new(1, 1, 1) } }
				for _, p in list do
					local m = Color3.new(c.R * p.Value.R, c.G * p.Value.G, c.B * p.Value.B)
					if loud(m) then bright[d:GetFullName():gsub("^.-PlayerGui%.", "") .. " #" .. m:ToHex()] = true break end
				end
			end
		end
	end
	local a, b, c = {}, {}, {}
	for k in other do table.insert(c, k) end
	for k in old do table.insert(a, k) end
	for k in bright do table.insert(b, k) end
	local ok = tread == 0 and #a == 0 and #b == 0 and #c == 0
	if not ok then bad += 1 end
	table.insert(out, (if ok then "PASS " else "FAIL ") .. where .. ": tread " .. tread .. ", old values " .. #a .. ", loud " .. #b .. ", other colours " .. #c .. (if ok then "" else "\n    " .. table.concat(a, "\n    ", 1, math.min(#a, 4)) .. "\n    loud: " .. table.concat(b, "\n    loud: ", 1, math.min(#b, 5)) .. "\n    other: " .. table.concat(c, "\n    other: ", 1, math.min(#c, 6))))
end
for _, name in WINDOWS do
	workspace:SetAttribute("TestOpenWindow", name)
	task.wait(if name == "" then 0.8 else 1.5)
	if not isOpen(name) then table.insert(out, "NOT OPEN " .. name) else look(if name == "" then "walking" else name) end
	if name ~= "" then workspace:SetAttribute("TestOpenWindow", "") task.wait(0.5) end
end
return (if bad == 0 then "ALL PASS " else bad .. " FAIL ") .. "(" .. seen .. " gradients)\n" .. table.concat(out, "\n")
