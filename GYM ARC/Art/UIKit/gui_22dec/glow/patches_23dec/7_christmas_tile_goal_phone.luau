-- 7. Walking screen, new look only (GlowUI switch Hud). After patches 5 and 6. Run in Edit, once. All or nothing. No uploads.
-- a) a Christmas tile on the right under the energy counter: the North Star picture, one word, a soft red glow. Opens the event.
-- b) the goal pill says the order first, big, with a verb ("Beat Sam Sulky"), the place small under it. The floor light has arrowheads again.
-- c) phone: the goal pill, the energy counter and the words and pictures on the left tiles are 15% bigger (the tiles already fill the height).
local UI = game.ReplicatedStorage.Shared.UI
local C = game.StarterPlayer.StarterPlayerScripts
local EDITS = {
	[C.AdventClient.Round2] = {
		{ 'UIBus.OpenPresents = function() openWindow("Calendar") end', 'UIBus.OpenChristmas = function() openWindow() end -- (look E: the Christmas tile, GlowWalk)\nUIBus.OpenPresents = function() openWindow("Calendar") end' },
	},
	[UI.GuidePath] = {
		{ "\tarms[i].Transparency = if GLOW then 1 else transparency\n", "\tarms[i].Transparency = transparency -- (23 Dec, 60 judges: arrows on the floor beat plain dashes)\n" },
		{ "\t\tdots[i].Size, dots[i].Color = Vector3.new(0.34, 0.05, 1.3), Color3.fromHex(\"#FFD98A\")\n",
			"\t\tfor _, bar in ipairs({ dots[i], arms[i] }) do bar.Size, bar.Color = Vector3.new(0.34, 0.05, 1.3), Color3.fromHex(\"#FFD98A\") end\n" },
		{ "\tif GLOW then return CFrame.lookAt(p, p + d), CFrame.lookAt(p, p + d) end\n", "" },
	},
	[UI.GlowHud] = {
		{ "\tlabel:SetAttribute(\"AllowSmall\", true)\n\t-- one red dot", [[
	label:SetAttribute("AllowSmall", true)
	-- (23 Dec) on a phone the picture and the word are 15% bigger in the same tile
	local function phoneSize()
		local k = if Glow.Screen().phone then 1.15 else 1
		if not pop then iconSlot.Position, iconSlot.Size = UDim2.fromScale(0.5, if k > 1 then 0.05 else 0.12), UDim2.fromScale(0.5 * k, 0.5 * k) end
		label.Size = UDim2.new(1, -6, 0, math.ceil(size * 0.25 * k))
		label:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = math.floor(size * 0.19 * 1.219 * k + 0.5)
	end
	phoneSize()
	require(script.Parent.Layout).OnViewport(phoneSize)
	workspace:GetAttributeChangedSignal("TestPhoneSize"):Connect(phoneSize)
	-- one red dot]] },
		{ "\tlocal button = New(\"TextButton\", { Name = \"BoostChip\"", "\tlocal k = if Glow.Screen().phone then 1.15 else 1 -- (23 Dec)\n\tlocal button = New(\"TextButton\", { Name = \"BoostChip\"" },
		{ "Position = UDim2.fromOffset(right, y), Size = UDim2.fromOffset(66, 44) }, holder)", "Position = UDim2.fromOffset(right, y), Size = UDim2.fromOffset(66 * k, 44) }, holder)" },
		{ "Position = UDim2.new(1, 0, 0, 3), Size = UDim2.fromOffset(62, 34) }, button)", "Position = UDim2.new(1, 0, 0, 3), Size = UDim2.fromOffset(62 * k, 34 * k) }, button)" },
		{ "Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(22, 22), ScaleType", "Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(22 * k, 22 * k), ScaleType" },
		{ "Glow.Text(face, tostring(count), 17, 0, 0, 10,", "Glow.Text(face, tostring(count), 17 * k, 0, 0, 10," },
		{ "Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(20, 21),", "Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(20 * k, 21 * k)," },
	},
	[UI.GlowWalk] = {
		-- b) the words: say = the order, where = the small line (else line and place, swapped)
		{ 'return { key = "grow", place = "Tap GROW", line = "You are ready to grow!",', 'return { key = "grow", say = "Tap GROW", where = "You are ready to grow!",' },
		{ "place = at.name, line = small or (\"Do \" .. SET .. \" reps\"),", "place = at.name, line = if small then \"Earn \" .. (string.match(small, \"of (.+)$\") or small) else \"Do \" .. SET .. \" reps\"," },
		{ 'return at("FlatBench", "Keep lifting: new plates soon")', 'return at("FlatBench", "Keep lifting")' },
		{ 'line = "Buy the Power Bar", small = commas(price),', 'line = "Buy the Power Bar", where = "Dex\'s Shop: " .. commas(price) .. " coins",' },
		{ 'return { key = "ned", place = "Noodle Ned", line = "Win 1 lift-off",', 'return { key = "ned", say = "Beat Noodle Ned", where = "Win 1 lift-off",' },
		{ 'return { key = "sam", place = "Sam Sulky", line = "Win 1 match",', 'return { key = "sam", say = "Beat Sam Sulky", where = "Win 1 arm wrestle",' },
		{ 'place = string.gsub(head, "^Beat ", ""), line = "Win 1 match",', 'say = "Beat " .. string.gsub(head, "^Beat ", ""), where = "Win 1 arm wrestle",' },
		{ 'line = if wins then "Win 3 matches" else "Win 1 match",', 'line = if wins then "Win 3 matches" elseif string.sub(head, 1, 5) == "Beat " then head else "Win 1 match",' },
		{ 'return { key = "hall", place = "Hall of Fame", line = "Go inside",', 'return { key = "hall", place = "You made it!", line = "Visit the Hall of Fame",' },
		{ 'return { key = "gym" .. head, place = head, line = "Go inside",', 'return { key = "gym" .. head, place = "New gym", line = "Go to " .. head,' },
		{ 'title.Text = if joke then "Done!" else o.place', 'title.Text = if joke then "Done!" else (o.say or o.line)' },
		{ "line.Text = joke or o.line", "line.Text = joke or o.where or o.place" },
		-- c) the pill on a phone
		{ "if screen.phone then 236 else 258, if screen.phone then 48 else 52", "if screen.phone then 271 else 258, if screen.phone then 55 else 52" },
		{ 'title = Glow.Text(pill, "", if screen.phone then 16 else 17,', 'title = Glow.Text(pill, "", if screen.phone then 18 else 17,' },
		{ 'line = Glow.Text(pill, "", if screen.phone then 13 else 13,', 'line = Glow.Text(pill, "", if screen.phone then 15 else 13,' },
		{ 'count = Glow.Text(pill, "", if screen.phone then 16 else 17,', 'count = Glow.Text(pill, "", if screen.phone then 18 else 17,' },
		-- a) the Christmas tile
		{ "-- does the pill say this tutorial step?", [[
------------------------------------------------------------------------ Christmas: one tile under the energy counter
local STAR = "rbxassetid://86847383026581" -- (the North Star, Art/StorePasses/ids.md)
local EVENT = Vector2.new(92, 74)
local eventGui, eventRoot, eventTile, eventGlow = nil, nil, nil, nil
local function buildEvent()
	local Kit = require(script.Parent.Kit)
	eventGui = New("ScreenGui", { Name = "ChristmasTile", ResetOnSpawn = false, IgnoreGuiInset = true, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, DisplayOrder = 6, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = false }, player.PlayerGui)
	eventRoot = Kit.Root(eventGui)
	eventTile = New("Frame", { Name = "Holder", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(EVENT.X, EVENT.Y) }, eventRoot)
	eventGlow = New("ImageLabel", { Name = "Glow", Image = Glow.Art.soft, ImageColor3 = Color3.fromHex("#FF4A55"), ImageTransparency = 0.6, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 56, 1, 50), ZIndex = 1 }, eventTile)
	local entry = require(script.Parent.GlowHud).Tile("TopAdvent", "Christmas", nil, { label = "Christmas" }, eventTile, EVENT.Y)
	entry.button.Size = UDim2.fromScale(1, 1)
	local picture = entry.face.Icon.Picture
	picture.Image, picture.Size, picture.AnchorPoint, picture.Position = STAR, UDim2.fromScale(1.25, 1.25), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.42)
	entry.button.Activated:Connect(function()
		pcall(function() require(Shared.Audio).PlayUI("Click") end)
		if UIBus.OpenChristmas then UIBus.OpenChristmas() end
	end)
end
local function christmas()
	local up = UIBus.OpenChristmas ~= nil and require(Shared.Config.Advent).Active(player) and not UIBus.InQuietStart() and not busy() and player:GetAttribute("LiftHud") ~= true
		and not require(script.Parent.SideMenu).IsHidden(false) and not (UIBus.HudHidden ~= nil and UIBus.HudHidden.Advent == true)
	-- (the Top Lifters board and the clothes screens are not Kit windows)
	local board = player.PlayerGui:FindFirstChild("Leaderboard")
	if up and ((board and board.Enabled) or UIBus.CoverOpen(player.PlayerGui)) then up = false end
	if not up then
		if eventGui then eventGui.Enabled = false end
		return
	end
	if not eventGui then buildEvent() end
	-- under whatever stands top right: the card (or its fold tab), then the energy counter
	local pg = player.PlayerGui
	local k = math.max(require(script.Parent.Kit).Scale(), 0.01)
	local origin = eventRoot.AbsolutePosition
	local right, bottom = origin.X + eventRoot.AbsoluteSize.X - 10 * k, origin.Y + 8 * k
	local column = pg:FindFirstChild("RightColumn")
	local drawer = column and column.Enabled and column:FindFirstChild("Drawer", true)
	local card = drawer and drawer:FindFirstChild(if require(script.Parent.RightColumn).IsCollapsed() then "Tab" else "Column")
	if card and card.Visible and card.AbsoluteSize.Y > 0 then
		right, bottom = math.min(right, card.AbsolutePosition.X + card.AbsoluteSize.X), card.AbsolutePosition.Y + card.AbsoluteSize.Y
	end
	local boosts = pg:FindFirstChild("ActiveBoosts")
	local badges = boosts and boosts.Enabled and boosts:FindFirstChild("Badges", true)
	local cardBottom = bottom
	for _, item in ipairs(badges and badges:GetChildren() or {}) do
		if item:IsA("GuiObject") then bottom = math.max(bottom, item.AbsolutePosition.Y + item.AbsoluteSize.Y) end
	end
	-- (the counter opened inside the card, which grew by 30%: the counter's 47 less that, so the tile doesn't jump)
	if player:GetAttribute("BoostsInCard") or player:GetAttribute("BoostsInGoal") then 
		local GlowHud = require(script.Parent.GlowHud)
		local size = if Glow.Screen().phone then GlowHud.StripSize.Phone else GlowHud.StripSize.PC
		bottom = math.max(bottom, cardBottom + (47 - size.Y * 0.3) * k)
	end
	local at = UDim2.fromOffset(math.floor((right - origin.X) / k), math.floor((bottom - origin.Y) / k) + 6)
	if eventTile.Position ~= at then eventTile.Position = at end
	eventGlow.ImageTransparency = if Glow.Still() then 0.6 else 0.6 + 0.14 * math.sin(os.clock() * 2)
	eventGui.Enabled = true
end

-- does the pill say this tutorial step?]] },
		{ "\t\t\tlocal ok, err = pcall(tick)\n", "\t\t\tlocal ok, err = pcall(tick)\n\t\t\tlocal okTile, tileErr = pcall(christmas)\n\t\t\tif ok and not okTile then ok, err = false, tileErr end\n" },
	},
}
local todo, out, problems = {}, {}, {}
for s, list in pairs(EDITS) do
	local src = s.Source
	for n, pair in ipairs(list) do
		local a, b = src:find(pair[1], 1, true)
		if not a or src:find(pair[1], b + 1, true) then table.insert(problems, s:GetFullName() .. " edit " .. n .. " matches " .. (if a then "twice" else "never"))
		else src = src:sub(1, a - 1) .. pair[2] .. src:sub(b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(problems, s:GetFullName() .. " does not compile: " .. tostring(err)) end
	table.insert(todo, { s, src })
end
assert(#problems == 0, "nothing was changed:\n" .. table.concat(problems, "\n"))
for _, t in ipairs(todo) do t[1].Source = t[2] table.insert(out, t[1]:GetFullName()) end
return table.concat(out, "\n")
