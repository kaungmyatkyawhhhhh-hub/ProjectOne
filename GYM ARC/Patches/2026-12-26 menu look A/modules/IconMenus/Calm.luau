-- IconMenus.Calm (25 Dec 2026, owner's yes on the drawing walking_screen/1_before_after): the calm WALKING screen. Off switch: Config.GlowUI.Switch.IconCalm.
-- One slim bar on the top row (your face, how far to the next growth, your height), one BOOSTS button with a number (a tap opens the list), Coach Dex as one line that
-- goes away by itself. The old scripts keep every rule and every number; on a machine (Calm.Walking() = false) they get their own cards back, so lifting looks as before.
local Players = game:GetService("Players")
local Shared = script.Parent.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local IconArt = require(Shared.Config.IconArt)
local player = Players.LocalPlayer
local Calm = {}
local on = GlowUI.On("IconCalm") and GlowUI.On("IconWalk") and GlowUI.On("IconSkin")
local changed = Instance.new("BindableEvent")
Calm.Changed = changed.Event -- (you sat down / got up)
Calm.Tile, Calm.Gap = 45, 7 -- a left button on a phone: px on the glass, and the room under it in the menu's own units
function Calm.On(): boolean return on end
function Calm.Walking(): boolean return on and player:GetAttribute("OnMachine") ~= true and player:GetAttribute("LiftHud") ~= true end
if not on then
	function Calm.Away() return false end
	function Calm.Boosts() end
	return Calm
end

local M = require(script.Parent)
local Glow = require(script.Parent.Parent.Glow)
local First = require(script.Parent.First) -- (the first minute)
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local BAR_H, BAR_W, LEAST, EDGE, GAP = 44, 236, 156, 10, 8
local playerGui = player:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder, gui.Enabled = "CalmBar", false, true, 5, false
gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- which card of the right column waits while you walk: the growth card (it is the bar now) and everything that is also in MORE. A result toast still comes
function Calm.Away(card: GuiObject): boolean
	return Calm.Walking() and card.Name ~= "PosingToast"
end

------------------------------------------------------------------------ the slim bar
local strip, home, words = nil, nil, nil
local holder = Glow.New("Frame", { Name = "Bar", Size = UDim2.fromOffset(BAR_W, BAR_H) }, gui)
local face, faceKey, live = nil, "", nil
local function height(): string
	local data = require(Shared.ClientData).Get()
	if not data then return "" end
	local G = require(Shared.Config.GrowthSpurts)
	return G.FormatHeight(G.LiveHeight(data), true)
end
local function draw(w: number, ready: boolean)
	local key = w .. tostring(ready)
	if key == faceKey then return end
	faceKey = key
	if face then face:Destroy() end
	face = Glow.New("Frame", { Name = "CalmFace", Size = UDim2.fromOffset(w, BAR_H), Visible = Calm.Walking() }, strip) -- (ready while lifting: the old card stays)
	M.Tile(face, M.Of("Grow"), w, BAR_H, { k = 0.62, bare = true })
	local round = Glow.New("ImageLabel", { Name = "You", Image = Glow.Art.pill, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(34, 34) }, face)
	local you = Glow.New("ImageLabel", { Name = "Face", Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150", BackgroundColor3 = Color3.fromHex("#20242E"), BackgroundTransparency = 0, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4) }, round)
	Glow.New("UICorner", { CornerRadius = UDim.new(1, 0) }, you)
	local tall = 50 -- (room for the height at the right)
	local bw = w - 44 - tall - 8
	local _, set = M.Bar(face, ready, 43, if M.A then 9 else 12, bw, if M.A then 26 else 20)
	local over = Glow.New("Frame", { Name = "Words", Position = UDim2.fromOffset(43, 0), Size = UDim2.fromOffset(bw, BAR_H) }, face)
	local word = M.Text(over, "", if M.A then 20 else 14, 8, if M.A then 11 else 14, bw - 16, nil, if ready then Enum.TextXAlignment.Center else LEFT, { Name = "Word" })
	local pct = M.Text(over, "", if M.A then 21 else 15, 8, if M.A then 11 else 14, bw - 15, M.Color.Coin, RIGHT, { Name = "Pct" })
	local feet = M.Text(face, "", if M.A then 23 else 16, w - tall - 6, if M.A then 10 else 14, tall, Color3.fromHex("#9FD8FF"), RIGHT, { Name = "Height" })
	live = { wide = bw, thin = bw < 90, word = word, pct = pct, feet = feet, set = set }
end
local function said(): string return string.upper(words.title.Text) end -- (the kit writes TAP TO GROW as Tap To Grow)
local function isReady(): boolean return words ~= nil and (said() == "TAP TO GROW" or said() == "ALTER NOW") end
-- what to train next ("Tap to train legs", "Needs LEGS, CHEST"): the words that send a child from the full muscle to the next machine
local function nextUp(): string?
	local say = string.lower(words.needs.Text)
	local name = string.match(say, "train (%a+)$") or string.match(say, "^needs (%a+)")
	return name and "Train " .. name
end
-- before the first growth: "Tap to train legs" is a step, not a hint. The bar pulses, and the line under it stays until the bar is tapped
local asked, askedAt, tapped, saying, pulse = nil, 0, nil, false, nil
local function step(ready: boolean)
	local data = require(Shared.ClientData).Get()
	local early = data and ((data.growthSpurts or 0) == 0 or (data.growthSpurts == 1 and player:GetAttribute("StartGroup") == "new" and player:GetAttribute("FirstMinute") ~= true and not require(script.Parent.Parent.UIBus).TutorialRunning())) -- (26 Dec: after the new first minute nothing said where to go)
	local name = not ready and Calm.Walking() and early and (string.match(string.lower(words.needs.Text), "^tap to train (%a+)$") or (data.growthSpurts == 1 and (string.match(string.lower(words.needs.Text), "^needs (%a+)") or "now"))) or nil
	if name ~= asked then asked, askedAt, tapped = name, os.clock(), nil end
	local wants = name ~= nil and tapped ~= name
	if wants ~= (pulse ~= nil) then
		local scale = holder:FindFirstChildOfClass("UIScale") or Glow.New("UIScale", {}, holder)
		if pulse then pulse:Cancel() pulse, scale.Scale = nil, 1 else
			pulse = game:GetService("TweenService"):Create(scale, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.03 })
			if not require(script.Parent.Parent.Theme).ReducedMotion() then pulse:Play() end
		end
	end
	-- (5 s later: the tutorial's own line stands there first)
	if wants and not saying and os.clock() - askedAt > 5 then saying = true 		local after = data.growthSpurts == 1 -- (they have just bought a POWER BAR and stand among barbells: "the bar" says nothing. The line itself is the button)
		Calm.Line((if name == "now" then "Tap here to train" else (if after then "Tap here to train " else "Tap the bar to train ") .. string.upper(name)) .. "!", math.huge, if after then function() tapped = asked require(script.Parent.Parent.UIBus).OpenNeeds:Fire() end else nil)
	elseif saying and not wants then saying = false Calm.Line("", 0) end
end
local function write()
	if not (strip and words and live) then return end
	local text, ready = said(), isReady()
	local todo = if ready or text == "HALL OF FAME" or live.thin then nil else nextUp()
	local long = todo ~= nil and #todo * (if M.A then 10 else 8) + 50 > live.wide -- (no room for both: the bar itself shows how far)
	live.word.Text = if todo then todo elseif ready then (if live.thin then "Grow!" else "Tap to grow!") elseif live.thin then "" elseif text == "HALL OF FAME" then "Fame" else "Grow"
	live.pct.Text = if ready or long then "" else words.pct.Text
	live.feet.Text = height()
	step(ready)
	live.set(if ready then 1 else (tonumber((string.gsub(words.pct.Text, "%D", ""))) or 0) / 100)
end
-- Walk.Strip hands over the growth card's button (its tap, its rules and its words stay ProgressClient's)
function Calm.Strip(button: GuiObject, card: GuiObject, title: TextLabel, pct: TextLabel, needs: TextLabel)
	strip, home, words = button, button.Parent, { title = title, pct = pct, card = card, needs = needs }
	for _, label in ipairs({ title, pct, needs }) do label:GetPropertyChangedSignal("Text"):Connect(function() draw(holder.Size.X.Offset, isReady()) write() end) end
	;(button :: any).Activated:Connect(function() tapped = asked end)
	draw(BAR_W, isReady())
	write()
	changed:Fire()
end
local function seat()
	if not strip then return end
	local walk = Calm.Walking()
	words.card.Visible = not walk
	if face then face.Visible = walk end
	strip:SetAttribute("CalmAway", walk or nil)
	if walk then
		strip.AnchorPoint, strip.Position, strip.Size, strip.Parent = Vector2.zero, UDim2.new(), UDim2.fromScale(1, 1), holder
	else
		strip.AnchorPoint, strip.Position, strip.Size, strip.Parent = Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromOffset(268, 78), home
	end
end

------------------------------------------------------------------------ BOOSTS: one button, the list under it
local BW, BH, ROW_W, ROW_H = 54, 44, 176, 32
local boost = Glow.New("TextButton", { Name = "Boosts", Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(BW, BH), Visible = false }, gui)
M.Tile(Glow.New("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1) }, boost), M.Of("Boost"), BW, BH, { k = 0.62, bare = true })
M.Icon(boost, IconArt.Small("bolt"), 3, if M.A then 0 else 1, if M.A then 25 else 27)
local count = M.Text(boost, "", if M.A then 22 else 19, 28, if M.A then 3 else 5, 21, M.Color.Coin, nil, { Name = "Count" })
M.Text(boost, "Boosts", if M.A then 14.5 else 12, 0, if M.A then 25 else 28, BW, nil, nil, { Name = "Word" })
Glow.Press(boost)
local list = Glow.New("Frame", { Name = "List", Size = UDim2.fromOffset(ROW_W, 0), Visible = false }, gui)
local rowsKey, rowCount, closeAt = "", 0, 0
function Calm.Boosts(rows)
	rows = rows or {}
	rowCount = #rows
	local key = ""
	for _, r in ipairs(rows) do key ..= r.art .. r.word .. r.value .. (r.time or "") .. "|" end
	if key == rowsKey then return end
	rowsKey = key
	count.Text = tostring(#rows)
	list:ClearAllChildren()
	for i, r in ipairs(rows) do
		local row = Glow.New("Frame", { Name = "Row", Position = UDim2.fromOffset(0, (i - 1) * (ROW_H + 5)), Size = UDim2.fromOffset(ROW_W, ROW_H) }, list)
		M.Tile(M.Under(row), M.Of("Boost"), ROW_W, ROW_H, { k = 0.62, bare = true })
		M.Icon(row, r.art, 4, 1, 30)
		M.Text(row, r.word .. (if r.time then "  " .. r.time else ""), if M.A then 18 else 14, 40, if M.A then 6 else 8, 86, nil, LEFT)
		M.Text(row, r.value, if M.A then 19 else 15, ROW_W - 62, if M.A then 6 else 8, 54, M.Color.Coin, RIGHT)
	end
end
boost.Activated:Connect(function()
	pcall(function() require(Shared.Audio).PlayUI("Click") end)
	list.Visible = not list.Visible
	closeAt = os.clock() + 6
end)

------------------------------------------------------------------------ Coach Dex in one line
Calm.Words = { Emotes = "Poses are open! Tap More.", Crew = "Crews are open! Tap More.", Genetics = "Genes are open! Tap More.", Trainers = "Trainers are open! Tap More.", Inventory = "Items are open! Tap Items.",
	SpurtReady = "You can grow! Tap the bar.", SpurtReadyAgain = "You can grow! Tap the bar.", Auras = "Your first aura! Tap Items." }
local lineGui = Instance.new("ScreenGui")
lineGui.Name, lineGui.ResetOnSpawn, lineGui.IgnoreGuiInset, lineGui.DisplayOrder = "CalmLine", false, true, 24
lineGui.ScreenInsets, lineGui.ZIndexBehavior = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling
lineGui.Parent = playerGui
local line, lineToken, rowBottom = nil, 0, 58
function Calm.Line(text: string, seconds: number?, tap: (() -> ())?)
	lineToken += 1
	local mine = lineToken
	if line then line:Destroy() end
	if text == "" then line = nil return end
	local wide = math.ceil(game:GetService("TextService"):GetTextSize(text, 15, Enum.Font.GothamBold, Vector2.new(9999, 99)).X * 1.12) + 56
	line = Glow.New("Frame", { Name = "Line", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, rowBottom + 10), Size = UDim2.fromOffset(wide, 34) }, lineGui)
	M.Tile(M.Under(line), M.Of("Boost"), wide, 34, { k = 0.62, bare = true })
	M.Icon(line, "whistle", 6, 0, 33)
	M.Text(line, text, if M.A then 19 else 15, 44, if M.A then 7 else 9, wide - 50, nil, LEFT)
	if tap then
		local b = Glow.New("TextButton", { Name = "Tap", Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset(-6, -6), Size = UDim2.new(1, 12, 1, 12), ZIndex = 50 }, line)
		;(b :: any).Activated:Connect(tap)
	end
	local this = line
	local _, count = string.gsub(text, "%S+", "")
	task.spawn(function()
		local left = seconds or math.max(4, count * 0.7) -- (time to read it; a window over it stops the clock)
		while left > 0 and mine == lineToken do left -= task.wait(0.1) * (if lineGui.Enabled then 1 else 0) end
		if mine == lineToken and this.Parent then this:Destroy() end
	end)
end

------------------------------------------------------------------------ where they stand: right of the coins, left of the calendar
local function place()
	local rc, board = playerGui:FindFirstChild("RightColumn"), playerGui:FindFirstChild("Leaderboard")
	local show = Calm.Walking() and First.Allowed("Bar") and rc ~= nil and rc.Enabled and player:GetAttribute("WindowOpen") ~= true and player:GetAttribute("MenuTilted") ~= true and not (board and board.Enabled)
	if gui.Enabled ~= show then gui.Enabled = show end
	lineGui.Enabled = show
	if not show then list.Visible = false return end
	local origin, screen = gui.AbsolutePosition, gui.AbsoluteSize
	local pills = playerGui:FindFirstChild("TopbarStandard")
	pills = pills and pills:FindFirstChild("Holders")
	pills = pills and pills:FindFirstChild("Left")
	local from, top, tall = EDGE, 6, 44
	for _, c in ipairs(if pills then pills:GetChildren() else {}) do
		if c:IsA("GuiObject") and c.Visible and c.AbsoluteSize.X > 0 and c.AbsoluteSize.X < 260 and c:FindFirstChild("IconButton", true) then
			local x1 = c.AbsolutePosition.X + c.AbsoluteSize.X - origin.X
			if x1 < screen.X and x1 > from then from, top, tall = x1, c.AbsolutePosition.Y - origin.Y, c.AbsoluteSize.Y end
		end
	end
	local test = game:GetService("RunService"):IsStudio() and workspace:GetAttribute("TestPhoneSize")
	local to = (if typeof(test) == "Vector2" then math.min(test.X, screen.X) else screen.X) - EDGE
	local tiles = playerGui:FindFirstChild("TopTiles")
	local row = tiles and tiles.Enabled and tiles:FindFirstChild("Row")
	for _, t in ipairs(if row and row.Visible then row:GetChildren() else {}) do
		if t:IsA("GuiObject") and t.Visible and t.AbsoluteSize.X > 10 then to = math.min(to, t.AbsolutePosition.X - origin.X - GAP) end
	end
	local boosts = rowCount > 0 and First.Allowed("Boosts")
	boost.Visible = boosts
	if boosts then
		boost.Position = UDim2.fromOffset(to - BW, top + (tall - BH) / 2)
		list.Position = UDim2.fromOffset(to - ROW_W, top + tall + 8)
		to -= BW + GAP
	elseif list.Visible then
		list.Visible = false
	end
	if list.Visible and os.clock() > closeAt then list.Visible = false end
	local room = to - from - GAP
	local data = require(Shared.ClientData).Get()
	local under = room < (if data and (data.growthSpurts or 0) == 0 then 200 else LEAST) -- (before the first growth the bar must have room for "Train legs")
	-- (a very narrow screen: the bar goes under the row)
	local w = if under then 200 else math.min(BAR_W, room // 4 * 4)
	rowBottom = top + tall + (if under then BAR_H + 6 else 0)
	if line then line.Position = UDim2.new(0.5, 0, 0, rowBottom + 10) end
	holder.Position = UDim2.fromOffset(if under then from - w else from + GAP, if under then top + tall + 6 else top + (tall - BAR_H) / 2)
	holder.Size = UDim2.fromOffset(w, BAR_H)
	if strip then draw(w, isReady()) write() end
end
local was = nil
task.spawn(function()
	while gui.Parent do
		if Calm.Walking() ~= was then was = Calm.Walking() seat() changed:Fire() end
		local ok, err = pcall(place)
		if not ok and not Calm.Told then Calm.Told = true warn("[Calm] " .. tostring(err)) end
		task.wait(0.15)
	end
end)
changed.Event:Connect(seat)
return Calm
