-- IconMenus.First (26 Dec 2026, owner: "Yes, build it"; plan: Progress/2026-12-25 New first minute (design).md). Goes to ReplicatedStorage.Shared.UI.IconMenus.First.
-- What a new child sees in the first minute: one big LIFT that never moves, the number, the bar, GROW in the same place, and the other buttons one by one.
-- It only draws and passes taps on. Reps, saves, order and money are the callers'. Without the LocalPlayer attribute FirstMinute = true every call does nothing.
-- The buttons a player has met stand in the attribute FirstButtons ("Store,Muscles"), so any script can ask First.Allowed(id).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local Glow = require(script.Parent.Parent.Glow)
local player = Players.LocalPlayer
local First = {}

-- px of the 844 x 390 drawing (a PC draws it 1.5 times bigger, because its drawing is 1220 wide)
local LIFT = { w = 190, h = 84, up = 18, right = 26, least = 66 } -- up, right: from the corner; least: real px high on the smallest phone
local GOLD, WHITE = M.Color.Coin, M.Color.White
local HAND = "rbxassetid://134483091426088" -- (Config.UI "hand": the finger the game already shows)
local TILES = { Store = { "Shop" }, Muscles = { "Body" }, Inventory = { "Items" }, Menu = { "More" } }

function First.On(): boolean return player:GetAttribute("FirstMinute") == true end
function First.Allowed(id: string): boolean
	return not First.On() or string.find("," .. (player:GetAttribute("FirstButtons") or "") .. ",", "," .. id .. ",", 1, true) ~= nil
end
local function allow(id: string)
	if First.Allowed(id) then return end
	local have = player:GetAttribute("FirstButtons") or ""
	player:SetAttribute("FirstButtons", if have == "" then id else have .. "," .. id)
end
local function still(): boolean return require(script.Parent.Parent.Theme).ReducedMotion() == true end
local function sound(name: string) pcall(function() require(Shared.Audio).PlayUI(name) end) end
local function go(item: Instance, seconds: number, goal, style: Enum.EasingStyle?, wait: number?)
	local tween = TweenService:Create(item, TweenInfo.new(if still() then 0 else seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, if still() then 0 else wait or 0), goal)
	tween:Play()
	return tween
end

------------------------------------------------------------------------ the stage
local gui, root, screenKey, box = nil, nil, "", nil -- box: LIFT's place in the drawing { x, y, w, h, k }
-- LIFT's place: counted once per screen size and used for LIFT and GROW, sitting, standing, always
local function place(s)
	local wide, high = s.size.X - s.left - s.right, s.size.Y
	local big = if s.phone then 1 else 1.5
	big = math.max(big, LIFT.least / (LIFT.h * s.scale))
	local w, h = LIFT.w * big, LIFT.h * big
	local right = LIFT.right
	if UserInputService.TouchEnabled then
		-- (left of Roblox's jump button, which comes back when you stand up: 70 px wide on a phone, 120 on a tablet)
		local short = math.min(s.size.X, s.size.Y) * s.scale
		right = math.max(right, ((if short <= 500 then 95 else 170) + 12) / s.scale)
	end
	return { x = wide - right - w, y = high - LIFT.up - h, w = w, h = h, k = big, wide = wide, high = high }
end
local parts = {} -- { button, count, bar }: what is drawn now; `state` is what it should show, so a turned or resized screen can draw it anew
local state = { mode = nil, fn = nil, busy = false, kept = false, deaf = 0, good = false, count = nil, gold = false, share = nil, touched = false }
local draw
local function stage(): boolean
	if not First.On() then return false end
	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "FirstMinute", false, true, 23 -- (under every window)
		gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling
		gui.Parent = player:WaitForChild("PlayerGui")
		local function seen() gui.Enabled = First.On() and player:GetAttribute("WindowOpen") ~= true end
		for _, name in ipairs({ "FirstMinute", "WindowOpen" }) do player:GetAttributeChangedSignal(name):Connect(seen) end
		require(script.Parent.Parent.Layout).OnViewport(function() if root then draw() end end)
		seen()
	end
	return true
end

------------------------------------------------------------------------ taps
-- a tap while the bar still moves is kept, one at most: the next rep starts by itself. A tap in First.Hold is lost on purpose (a new scene)
local function tap()
	if state.mode == nil or not gui or not gui.Enabled or os.clock() < state.deaf then return end
	state.touched = true
	if parts.hand then parts.hand.Visible = false end
	if state.busy then state.kept = true return end
	local fn = state.fn
	if state.mode == "grow" then First.LiftAway() end -- (once)
	if fn then task.spawn(fn) end
end
First.Tap = tap -- (for the tests)
-- PC: E, Space and the pad's A lift. They are ours only on the machine: walking, Space jumps and E is the prompt's
local KEYS = "FirstLift"
local function keys()
	ContextActionService:UnbindAction(KEYS)
	if state.mode == nil or not First.On() or player:GetAttribute("OnMachine") ~= true then return end
	ContextActionService:BindActionAtPriority(KEYS, function(_, input)
		if player:GetAttribute("WindowOpen") == true then return Enum.ContextActionResult.Pass end
		if input == Enum.UserInputState.Begin then tap() end
		return Enum.ContextActionResult.Sink -- (else Space gets off the bench)
	end, false, 3000, Enum.KeyCode.Space, Enum.KeyCode.E, Enum.KeyCode.ButtonA)
end
player:GetAttributeChangedSignal("OnMachine"):Connect(keys)
player:GetAttributeChangedSignal("FirstMinute"):Connect(function() if not First.On() then First.Clear() end end)

------------------------------------------------------------------------ drawing
-- (a word's largest size is in screen px, UIScale leaves it alone: on a big PC it has to grow by hand, seen in the Shop on 26 Dec)
local function grown(holder: Instance)
	local k = Glow.Screen().scale
	if k <= 1 then return end
	for _, limit in ipairs(holder:GetDescendants()) do
		if limit:IsA("UITextSizeConstraint") then limit.MaxTextSize = math.floor(limit.MaxTextSize * k + 0.5) end
	end
end
local beat = nil -- (the button breathes)
local function button()
	if beat then beat:Cancel() beat = nil end
	if parts.button then parts.button:Destroy() end
	parts.button, parts.hand, parts.halo = nil, nil, nil
	if state.mode == nil then return end
	local grow = state.mode == "grow"
	local holder = Glow.New("Frame", { Name = "Lift", Position = UDim2.fromOffset(box.x + box.w / 2, box.y + box.h / 2), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(box.w, box.h) }, root)
	parts.button = holder
	-- the soft light behind it: always on GROW, on LIFT at the best moment
	parts.halo = Glow.Image(holder, "soft", { Name = "Halo", ImageColor3 = if grow then GOLD else M.Color.Green, ImageTransparency = if grow then 0.15 elseif state.good then 0.1 else 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.6, 2.1) })
	local b, face = M.Tap(holder, if grow then "Grow" else "LiftButton", 0, 0, box.w, box.h, tap)
	M.Plate(face, if grow then "gold" else "green", box.h)
	M.Text(face, if grow then "GROW!" else "LIFT!", 46 * box.k, 0, 0, 10, nil, nil, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -16, 0, math.ceil(46 * box.k) + 1) })
	b.Selectable = true
	grown(holder)
	if not state.touched then -- (a finger beside it until the first tap; it needs no words)
		parts.hand = Glow.New("ImageLabel", { Name = "Hand", Image = HAND, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.93, 0, 0.66, 0), Size = UDim2.fromOffset(50 * box.k, 50 * box.k), ZIndex = 30000 }, holder)
	end
	if grow or not state.touched then
		local scale = Glow.New("UIScale", { Name = "Breath" }, holder)
		if not still() then
			beat = TweenService:Create(scale, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = if grow then 1.08 else 1.05 })
			beat:Play()
		end
	end
end
-- the number, top middle: yellow and with a "!" when it is a big one
local function number(pop: boolean?)
	if parts.count then parts.count:Destroy() parts.count = nil end
	if not state.count then return end
	local size = (if state.gold then 92 else 72) * box.k
	parts.count = Glow.New("Frame", { Name = "Count", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(box.wide / 2, 8), Size = UDim2.fromOffset(200 * box.k, size + 6) }, root)
	M.Text(parts.count, state.count .. (if state.gold then "!" else ""), size, 0, 0, 200 * box.k, if state.gold then GOLD else WHITE, nil, { Name = "Number" })
	grown(parts.count)
	if pop and not still() then
		local scale = Glow.New("UIScale", { Name = "Pop", Scale = 1.5 }, parts.count)
		go(scale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end
local setBar = nil
local function bar()
	if parts.bar then parts.bar:Destroy() parts.bar = nil end
	if not state.share then return end
	local h = 26 * box.k
	local from = if UserInputService.TouchEnabled then 118 / Glow.Screen().scale else 20 -- (Roblox's thumbstick ends 103 px from the left)
	local w = math.min(250 * box.k, box.x - 22 - from)
	local track, set = M.Bar(root, state.share >= 1, box.x - 22 - w, box.y + box.h - h, w, h)
	parts.bar, setBar = track, set
	set(state.share)
end
draw = function()
	local s = Glow.Screen()
	local key = `{s.size.X}|{s.size.Y}|{s.scale}|{s.left}|{s.right}`
	if root and key == screenKey then return end
	if root then root:Destroy() end
	screenKey, box, parts = key, place(s), {}
	root = Glow.Root(gui, s, "Stage")
	root.Size = UDim2.fromOffset(box.wide, box.high)
	button() number() bar()
end

------------------------------------------------------------------------ for the other scripts
-- LIFT, until LiftAway. fn runs on every tap. Calling it again only changes fn: nothing is drawn anew, nothing jumps
function First.Lift(fn: () -> ())
	if not stage() then return end
	draw()
	state.fn = fn
	if state.mode ~= "lift" then state.mode = "lift" button() end
	keys()
end
-- GROW, in LIFT's place; fn runs once. The child is still tapping LIFT: those taps are lost for half a second
function First.Grow(fn: () -> ())
	if not stage() then return end
	draw()
	state.fn, state.mode, state.busy, state.touched = fn, "grow", false, false
	First.Hold(0.5)
	button() keys()
	if not still() then
		local scale = parts.button:FindFirstChild("Breath")
		if scale and beat then
			local breath = beat
			breath:Cancel()
			scale.Scale = 1.35
			go(scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back).Completed:Connect(function() if beat == breath and scale.Parent then breath:Play() end end)
		end
	end
	sound("QuestClaim")
end
function First.LiftAway()
	state.mode, state.fn, state.busy, state.kept = nil, nil, false, false
	if root then button() end
	keys()
end
-- the bar is moving (true) / the next rep may start (false: a kept tap comes now)
function First.Busy(on: boolean)
	state.busy = on
	if not on and state.kept then
		state.kept = false
		tap()
	end
end
-- a new scene: taps are lost for this long, so nobody skips it by accident
function First.Hold(seconds: number) state.deaf, state.kept = math.max(state.deaf, os.clock() + seconds), false end
-- the best moment to tap: LIFT glows
function First.Good(on: boolean)
	state.good = on
	if parts.halo and state.mode == "lift" then go(parts.halo, 0.1, { ImageTransparency = if on then 0.1 else 1 }) end
end
function First.Count(n: number?, big: boolean?)
	if not stage() then return end
	draw()
	state.count, state.gold = n, big == true
	number(true)
end
-- how full the first bar is, 0 to 1 (nil = no bar)
function First.Fill(share: number?)
	if not stage() then return end
	draw()
	local full = share ~= nil and share >= 1
	local new = state.share == nil or share == nil or full ~= (state.share >= 1)
	state.share = share
	if new then bar() elseif setBar then setBar(share) end
end
-- YOU WIN! and the like, big, for a moment
function First.Shout(text: string, seconds: number?)
	if not stage() then return end
	draw()
	local size = 70 * box.k
	local w = math.min(520 * box.k, box.wide - 40)
	local holder = Glow.New("Frame", { Name = "Shout", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(box.wide / 2, 14), Size = UDim2.fromOffset(w, size + 6), ZIndex = 20000 }, root)
	M.Text(holder, text, size, 0, 0, w, GOLD, nil, { Name = "Words" })
	grown(holder)
	local scale = Glow.New("UIScale", { Name = "Pop", Scale = if still() then 1 else 0.4 }, holder)
	go(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(seconds or 1.8, function() holder:Destroy() end)
end
-- the child meets a button: it pops up big in the middle, flies to its place and is pointed at until it is tapped. done(tapped) comes exactly once
function First.Pop(id: string, done: ((boolean) -> ())?)
	local ended = false
	local function finish(tapped: boolean)
		if ended then return end
		ended = true
		if done then task.spawn(done, tapped) end
	end
	local tile = TILES[id]
	if not stage() or not tile then allow(id) finish(false) return end
	if First.Allowed(id) then finish(false) return end -- (met before)
	draw()
	First.Hold(1.4)
	sound("Whoosh")
	local size = 124 * box.k
	local art = require(Shared.Config.IconArt).Button[tile[1]]
	local holder = Glow.New("Frame", { Name = "Pop" .. id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(box.wide / 2, box.high * 0.46), Size = UDim2.fromOffset(size, size), ZIndex = 20000 }, root)
	Glow.Image(holder, "soft", { Name = "Halo", ImageColor3 = GOLD, ImageTransparency = 0.2, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(2, 2) })
	local face = Glow.New("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1) }, holder)
	M.Tint(face, M.Of(id), size / 92, size, size)
	M.Icon(face, art, size * 0.1, -size * 0.12, size * 0.8)
	M.Text(face, tile[1], size * 0.26, 0, size * 0.7, size, nil, nil, { Name = "Word" })
	grown(holder)
	local scale = Glow.New("UIScale", { Name = "Pop", Scale = if still() then 1 else 0.3 }, holder)
	go(scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	task.spawn(function()
		task.wait(0.9)
		allow(id) -- (the menu makes room for it now)
		local real, untilT = nil, os.clock() + 2
		repeat
			task.wait(0.05)
			local hud = gui.Parent:FindFirstChild("MainHud")
			real = hud and hud:FindFirstChild(id, true)
		until (real and real:IsA("GuiObject") and real.Visible and real.AbsoluteSize.X > 4) or os.clock() > untilT
		if not (real and real:IsA("GuiObject") and real.AbsoluteSize.X > 4) then holder:Destroy() finish(false) return end -- (no such tile: never stand in the way)
		local own = real:FindFirstChild("Face")
		if own then own.Visible = false end
		task.wait(0.12) -- (the menu's own layout)
		local k = Glow.Screen().scale
		local at = (real.AbsolutePosition + real.AbsoluteSize / 2 - root.AbsolutePosition) / k
		go(holder, 0.35, { Position = UDim2.fromOffset(at.X, at.Y) })
		go(scale, 0.35, { Scale = real.AbsoluteSize.X / k / size })
		task.wait(if still() then 0 else 0.36)
		if own then own.Visible = true end
		holder:Destroy()
		sound("Click")
		local Spotlight = require(script.Parent.Parent.Spotlight)
		if not real.Parent or not First.On() then finish(false) return end
		Spotlight.Point(real)
		local tapped = false
		local link = (real :: any).Activated:Once(function() tapped = true end)
		while not tapped and real.Parent and First.On() and player:GetAttribute("WindowOpen") ~= true do task.wait(0.1) end
		link:Disconnect()
		if Spotlight.Pointed() == real then Spotlight.Point(nil) end
		finish(tapped or player:GetAttribute("WindowOpen") == true)
	end)
end
-- walked off for good, or the first minute is over
function First.Clear()
	state.count, state.share, state.good, state.touched, state.deaf = nil, nil, false, false, 0
	First.LiftAway()
	if root then root:Destroy() end
	root, parts, screenKey = nil, {}, ""
end
return First
