-- IconMenus.First (26 Dec 2026, owner: "Yes, build it"; plan: Progress/2026-12-25 New first minute (design).md). Goes to ReplicatedStorage.Shared.UI.IconMenus.First.
-- What a new child sees in the first minute: one big LIFT that never moves, the number, the bar, GROW in the same place, the fight bar against Ned, the POWER BAR
-- card, and the other buttons one by one. It only draws and passes taps on. Reps, keys, the kept tap and the green moment are lifting's (Shared.FirstLift). Without the LocalPlayer attribute FirstMinute = true every call does nothing.
-- The buttons a player has met: the attribute FirstButtons ("Store,Muscles"), written by the server only, and what was met since (First.Met fires, onboarding saves it).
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
local met = {} -- (met on this screen; the server's FirstButtons follows)
First.Met = Instance.new("BindableEvent") -- (id)
function First.Allowed(id: string): boolean
	return not First.On() or met[id] == true or string.find("," .. (player:GetAttribute("FirstButtons") or "") .. ",", "," .. id .. ",", 1, true) ~= nil
end
local function allow(id: string)
	if First.Allowed(id) then return end
	met[id] = true
	First.Met:Fire(id)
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
local state = { mode = nil, fn = nil, deaf = 0, good = false, count = nil, gold = false, share = nil, touched = false, race = nil, card = nil }
local draw
local function lifting(fn) -- (their module; without it LIFT is still drawn and calls what it was given)
	local module = Shared:FindFirstChild("FirstLift")
	if module then fn(require(module)) end
end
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
local function paused(): boolean return player:GetAttribute("FirstMinutePause") == true end -- (onboarding: a scene is changing)
local function tap()
	if state.mode == nil or not gui or not gui.Enabled or os.clock() < state.deaf or (state.mode == "lift" and paused()) then return end
	if not state.touched then
		state.touched = true
		if parts.hand then parts.hand.Visible = false end
	end
	local fn = state.fn
	if state.mode == "grow" then First.LiftAway() end -- (once)
	if fn then task.spawn(fn) end
end
First.Tap = tap -- (for the tests)
-- LIFT's keys are lifting's. GROW needs its own: E, Space and the pad's A, above theirs, only while GROW is there
local KEYS = "FirstGrow"
local function keys()
	ContextActionService:UnbindAction(KEYS)
	if state.mode ~= "grow" or not First.On() then return end
	ContextActionService:BindActionAtPriority(KEYS, function(_, input)
		if player:GetAttribute("WindowOpen") == true then return Enum.ContextActionResult.Pass end
		if input == Enum.UserInputState.Begin then tap() end
		return Enum.ContextActionResult.Sink
	end, false, 9000, Enum.KeyCode.Space, Enum.KeyCode.E, Enum.KeyCode.ButtonA)
end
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
	-- the soft light behind it: always on GROW, on LIFT in the green moment
	parts.halo = Glow.Image(holder, "soft", { Name = "Halo", ImageColor3 = if grow then GOLD else M.Color.Green, ImageTransparency = if grow or state.good then 0.1 else 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.6, 2.1) })
	local b, face = M.Tap(holder, if grow then "Grow" else "LiftButton", 0, 0, box.w, box.h, function() end)
	-- (it answers when the finger comes down, not when it goes up; the pad has no finger)
	;(b :: any).InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then tap() end
	end)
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
-- A STILL PORTRAIT from the game's own character: head, hair and the top of the shirt in a ViewportFrame (coordinator, 26 Dec: no upload). One copy, nothing
-- in it moves, so Roblox draws it once and keeps the picture. It stands upright, also when the character lies on the bench. false = the picture under it stays
local LIMBS = { Head = "Neck", UpperTorso = "", LeftUpperArm = "LeftShoulder", RightUpperArm = "RightShoulder" }
local MOST = 24 -- (parts: hair, muscles; a copy with more is not made)
local SEEN = { "BasePart", "DataModelMesh", "SurfaceAppearance", "Decal", "Texture", "Clothing", "BodyColors", "Humanoid", "Accessory" }
local function still3D(view: ViewportFrame, from: Model, turn: number): boolean
	local was = from.Archivable
	from.Archivable = true
	local copy = from:Clone()
	from.Archivable = was
	if not copy then return false end
	local function fail(): boolean copy:Destroy() return false end
	local torso, head = copy:FindFirstChild("UpperTorso"), copy:FindFirstChild("Head")
	if not (torso and head) then return fail() end
	-- where each kept part stands when he stands: from the joints' own rest places
	local to = { [torso] = CFrame.identity }
	for name, joint in pairs(LIMBS) do
		local part = copy:FindFirstChild(name)
		local motor = part and joint ~= "" and part:FindFirstChild(joint)
		if motor and motor:IsA("Motor6D") then to[part] = motor.C0 * motor.C1:Inverse()
		elseif motor and motor:IsA("AnimationConstraint") and motor.Attachment0 and motor.Attachment1 then to[part] = motor.Attachment0.CFrame * motor.Attachment1.CFrame:Inverse() end -- (26 Dec: Roblox's new joints, all of ours)
	end
	if not to[head] then return fail() end
	-- what is fixed to them (hair, muscle shapes) keeps its place on them
	local main = {}
	for part in pairs(to) do main[part] = true end
	local list = copy:GetDescendants()
	for _ = 1, 2 do -- (twice: a piece can hang on a piece)
		for _, d in ipairs(list) do
			local rigid = d:IsA("RigidConstraint") -- (hair and hats hang on these now)
			if rigid or (d:IsA("JointInstance") and not d:IsA("Motor6D")) or d:IsA("WeldConstraint") then
				local a, b
				if rigid then a, b = d.Attachment0 and d.Attachment0.Parent, d.Attachment1 and d.Attachment1.Parent else a, b = d.Part0, d.Part1 end
				if a and b and (to[a] == nil) ~= (to[b] == nil) then
					local host, piece = if to[a] then a else b, if to[a] then b else a
					if piece.Parent ~= copy or not (piece:FindFirstChildOfClass("Motor6D") or piece:FindFirstChildOfClass("AnimationConstraint")) then to[piece] = to[host] * host.CFrame:ToObjectSpace(piece.CFrame) end
				end
			end
		end
	end
	local count = 0
	for _, d in ipairs(list) do
		if d.Parent == nil then continue end
		local keep = false
		for _, class in ipairs(SEEN) do keep = keep or d:IsA(class) end
		if d:IsA("BasePart") then
			keep = to[d] ~= nil and d.Transparency < 1
			if keep then count += 1 end
		end
		if d:IsA("Decal") then d.LocalTransparencyModifier = 0 end -- (lifting hides the real Ned while his copy lifts, his face too)
		if not keep and not (d:IsA("Model") or d:IsA("Folder")) then d.Parent = nil end
	end
	if count > MOST or not head:IsDescendantOf(copy) then return fail() end
	for part, place in pairs(to) do
		if part:IsDescendantOf(copy) then
			part.Anchored, part.LocalTransparencyModifier = true, 0
			part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
			part.CFrame = place
		end
	end
	local human = copy:FindFirstChildOfClass("Humanoid")
	if human then
		human.RequiresNeck, human.BreakJointsOnDeath, human.EvaluateStateMachine = false, false, false
		human.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	-- from the hair to the chest; a tall hair makes him smaller, never cut
	local at, h = to[head].Position, head.Size.Y
	local top = at.Y + h * 0.6
	for part, place in pairs(to) do
		if not main[part] and part:IsDescendantOf(copy) and place.Position.Y > at.Y - h * 0.5 and part.Size.Y < h * 3 then
			local e = part.Size / 2
			top = math.max(top, place.Position.Y + math.abs(place.RightVector.Y) * e.X + math.abs(place.UpVector.Y) * e.Y + math.abs(place.LookVector.Y) * e.Z)
		end
	end
	local tall = (top - (at.Y - h * 1.15)) * 1.06
	local middle = Vector3.new(at.X, top + tall * 0.03 - tall / 2, at.Z)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 18
	camera.CFrame = CFrame.lookAt(middle + CFrame.Angles(0, math.rad(turn), 0) * Vector3.new(0, 0, -tall / 2 / math.tan(math.rad(9))), middle)
	camera.Parent = view
	view.CurrentCamera = camera
	view.Ambient, view.LightColor = Color3.fromRGB(150, 150, 164), Color3.fromRGB(255, 240, 222)
	view.LightDirection = (camera.CFrame.RightVector * 0.7 - Vector3.yAxis + camera.CFrame.LookVector * 0.9).Unit
	local world = Instance.new("WorldModel")
	copy.Parent = world
	world.Parent = view
	return true
end
-- the two portraits of this race: made once, kept when the screen turns, gone with the race
local heads = {} -- [name] = { view = ViewportFrame?, tried = true }
local function noHeads()
	for _, one in pairs(heads) do if one.view then one.view:Destroy() end end
	table.clear(heads)
end
local function weak(): boolean
	local ok, low = pcall(function() return require(Shared.LowEnd).IsLowEnd() end)
	return ok and low == true
end
local function portrait(name: string, face: GuiObject, turn: number)
	local one = heads[name]
	if one then
		if one.view then one.view.Parent = face end
		return
	end
	one = {}
	heads[name] = one
	if weak() then return end -- (a phone that already struggles keeps the plain pictures)
	task.spawn(function()
		for _ = 1, 20 do -- (his clothes, or he himself, may come a moment later; 5 s, then the plain picture stays)
			if heads[name] ~= one then return end
			local npcs = workspace:FindFirstChild("NPCs")
			local from = if name == "You" then player.Character else npcs and npcs:FindFirstChild("NoodleNed")
			if from and from:FindFirstChild("Head") and from:FindFirstChildOfClass("Shirt") and (name ~= "You" or player:HasAppearanceLoaded()) then
				local view = Glow.New("ViewportFrame", { Name = "Head", Size = UDim2.fromScale(1, 1) }, nil)
				local ok, made = pcall(still3D, view, from, turn)
				local now = parts.race and parts.race:FindFirstChild(name)
				if ok and made and now then
					one.view = view
					view.Parent = now:FindFirstChild("Face")
					local plain = view.Parent and view.Parent:FindFirstChild("Plain")
					if plain then plain.Visible = false end
				else
					view:Destroy()
				end
				return
			end
			task.wait(0.25)
		end
	end)
end
-- the fight bar: two faces, your gold against Ned's green, no names. Right of Roblox's own buttons, left of STOP
local setRace = nil
local GREEN = Color3.fromHex("#2FA84F") -- (his shirt)
local function side(yours: number, his: number, goal: number): number -- how much of the bar is yours; full only when you have won
	if yours >= goal then return 1 end
	return math.clamp(0.5 + 0.12 * yours / goal + 0.36 * (yours - his) / goal, 0.1, 0.94)
end
First.Share = side -- (for the tests)
local function race()
	if parts.race then
		for _, one in pairs(heads) do if one.view then one.view.Parent = nil end end -- (kept for the new drawing)
		parts.race:Destroy()
		parts.race = nil
	end
	if not state.race then noHeads() return end
	local s = Glow.Screen()
	-- (lifting's STOP begins 107 px of the drawing before the right edge on a phone, 123 on a PC, and some air)
	local from, to = math.max(s.barLeft - s.left, 0) + 10, box.wide - math.max((if s.phone then 107 else 123) + 12, 104 / s.scale)
	local w, h = math.min(to - from, 440 * box.k), 50 * math.min(box.k, 1.5)
	local holder = Glow.New("Frame", { Name = "Race", Position = UDim2.fromOffset((from + to - w) / 2, 8), Size = UDim2.fromOffset(w, h) }, root)
	parts.race = holder
	local tall = h * 0.46
	local track = Glow.New("Frame", { Name = "Track", Position = UDim2.fromOffset(h * 0.7, (h - tall) / 2), Size = UDim2.fromOffset(w - h * 1.4, tall), BackgroundTransparency = 0, BackgroundColor3 = GREEN, ClipsDescendants = true }, holder)
	Glow.New("UIStroke", { Name = "Edge", Color = Color3.fromHex("#0A0C12"), Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, track)
	local shade = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 0.65) })
	local mine = Glow.New("Frame", { Name = "Mine", Size = UDim2.fromScale(side(state.race[1], state.race[2], state.race[3]), 1), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#FFB21E") }, track)
	local dark = Glow.New("Frame", { Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = Color3.new() }, track)
	Glow.New("UIGradient", { Rotation = 90, Transparency = shade }, dark)
	Glow.New("Frame", { Name = "Front", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 6, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = WHITE }, mine)
	local function plate2(name: string, at: number, color: Color3, turn: number, picture: string?)
		local plate = Glow.New("Frame", { Name = name, Position = UDim2.fromOffset(at, 0), Size = UDim2.fromOffset(h, h), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#0A0C12") }, holder)
		Glow.New("Frame", { Name = "Rim", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), BackgroundTransparency = 0, BackgroundColor3 = color }, plate)
		local face = Glow.New("Frame", { Name = "Face", Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 0, BackgroundColor3 = color:Lerp(Color3.fromHex("#0A0C12"), 0.6), ClipsDescendants = true }, plate)
		if picture then Glow.New("ImageLabel", { Name = "Plain", Image = picture, Size = UDim2.fromScale(1, 1) }, face)
		else M.Icon(face, "flag", h * 0.12, h * 0.1, h * 0.54, { Name = "Plain" }) end
		portrait(name, face, turn)
		local one = heads[name]
		if one and one.view then face.Plain.Visible = false end
	end
	plate2("You", 0, Color3.fromHex("#FFB21E"), -16, "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150")
	plate2("Ned", w - h, GREEN, 16) -- (they look at each other)
	setRace = function(share: number) go(mine, 0.18, { Size = UDim2.fromScale(share, 1) }, Enum.EasingStyle.Back) end
end
-- your coins (26 Dec): the game's own counter is away while you lie on a machine, so the flying coins land on this one. Under YOU WIN!, at the top beside the card
local setPurse = nil
local function purse()
	if parts.purse then parts.purse:Destroy() parts.purse = nil end
	setPurse = nil
	if not state.purse then return end
	local k, format = box.k, require(script.Parent.Parent.Kit).Format
	local w, h = 168 * k, 46 * k
	local holder = Glow.New("Frame", { Name = "Purse", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(box.wide / 2, if state.card then 8 else 94 * k), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#0A0C12") }, root)
	parts.purse = holder
	Glow.New("Frame", { Name = "Rim", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#FFB21E") }, holder)
	Glow.New("Frame", { Name = "Room", Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#1B1E27") }, holder)
	M.Icon(holder, "coins", 10 * k, 6 * k, 34 * k, { Name = "Coin" })
	local amount = M.Text(holder, format(state.purse), 28 * k, 48 * k, 10 * k, w - 58 * k, GOLD, nil, { Name = "Amount" })
	grown(holder)
	local scale = Glow.New("UIScale", { Name = "Pop" }, holder)
	setPurse = function(n: number)
		amount.Text = format(n)
		if still() then return end
		scale.Scale = 1.14
		go(scale, 0.12, { Scale = 1 })
	end
end
-- one thing to buy: its picture, its price in coins, one BUY button. buy() says if it worked: true = the card goes, false = BUY can be tapped again
local function card()
	if parts.card then parts.card:Destroy() parts.card = nil end
	local c = state.card
	if not c then return end
	local on = Glow.Screen().scale
	local k = math.max(math.min(box.k, 1.5), 44.5 / 46 / on) -- (BUY is never under 44 px)
	local w, h = 208 * k, 176 * k
	local holder = Glow.New("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(box.wide - 26 - w / 2, math.max(66, 60 / on)), Size = UDim2.fromOffset(w, h) }, root)
	parts.card = holder
	M.Tile(holder, M.Of("Bars"), w, h, { k = k, ready = true })
	M.Icon(holder, c.art, w / 2 - 44 * k, 2 * k, 88 * k, { Name = "Picture" })
	M.Text(holder, c.name, 23 * k, 6, 88 * k, w - 12, nil, nil, { Name = "Name" })
	local b, face = M.Tap(holder, "Buy", 12 * k, 118 * k, w - 24 * k, 46 * k, function()
		if c.busy or os.clock() < state.deaf then return end
		c.busy = true
		sound("Click")
		task.spawn(function()
			local ok, bought = pcall(c.buy)
			c.busy = false
			if ok and bought == true and state.card == c then
				state.card = nil
				card()
				sound("QuestClaim")
			end
		end)
	end)
	M.Plate(face, "green", 46 * k)
	M.Text(face, "Buy", 24 * k, 12 * k, 12 * k, 56 * k, nil, nil, { Name = "Word" })
	M.Icon(face, "coins", 78 * k, 7 * k, 30 * k, { Name = "Coin" })
	M.Text(face, c.price, 24 * k, 110 * k, 12 * k, w - 24 * k - 118 * k, GOLD, Enum.TextXAlignment.Left, { Name = "Price" })
	grown(holder)
	return b
end
draw = function()
	local s = Glow.Screen()
	local key = `{s.size.X}|{s.size.Y}|{s.scale}|{s.left}|{s.right}`
	if root and key == screenKey then return end
	for _, one in pairs(heads) do if one.view then one.view.Parent = nil end end
	if root then root:Destroy() end
	screenKey, box, parts = key, place(s), {}
	root = Glow.Root(gui, s, "Stage")
	root.Size = UDim2.fromOffset(box.wide, box.high)
	button() number() bar() race() card() purse()
end

------------------------------------------------------------------------ for the other scripts
-- LIFT, until LiftAway. Its tap is FirstLift.Lift (or fn). Calling it again draws nothing anew: nothing jumps
function First.Lift(fn: (() -> ())?)
	if not stage() then return end
	draw()
	state.fn = fn or function() lifting(function(L) L.Lift() end) end
	if state.mode ~= "lift" then state.mode = "lift" button() end
	keys()
end
-- GROW, in LIFT's place; fn runs once. The child is still tapping LIFT: those taps are lost for half a second
function First.Grow(fn: () -> ())
	if not stage() then return end
	draw()
	state.fn, state.mode, state.touched, state.deaf = fn, "grow", false, os.clock() + 0.5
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
	state.mode, state.fn = nil, nil
	if root then button() end
	keys()
end
-- the green moment (lifting's attribute FirstMinuteGlow; onboarding connects it)
function First.Good(on: boolean)
	state.good = on
	if parts.halo and state.mode == "lift" then go(parts.halo, 0.08, { ImageTransparency = if on then 0.1 else 1 }) end
end
-- a new scene: taps on LIFT, GROW and BUY are lost for this long, so nobody skips it by accident. (Lifting's keys: FirstMinutePause)
function First.Hold(seconds: number) state.deaf = math.max(state.deaf, os.clock() + seconds) end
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
-- the fight against Ned: reps so far (lifting's FirstRace.Progress gives exactly these three). nil = away
function First.Race(yours: number?, his: number?, goal: number?)
	if not stage() then return end
	draw()
	local was = state.race
	state.race = if yours then { yours, his or 0, math.max(goal or 1, 1) } else nil
	if not yours or not was then race() elseif setRace then setRace(side(yours, his or 0, math.max(goal or 1, 1))) end
end
-- the one thing to buy. price = a number from the config; buy() may wait for the server and returns true when it is really bought. nil = away
function First.Card(what: { name: string, art: string, price: number, buy: () -> boolean }?)
	if not stage() then return end
	draw()
	if what and parts.shout then parts.shout:Destroy() parts.shout = nil end -- (YOU WIN! never lies on it)
	state.card = if what then { name = what.name, art = what.art, price = require(script.Parent.Parent.Kit).Format(what.price), buy = what.buy, busy = false } else nil
	state.deaf = math.max(state.deaf, os.clock() + (if what then 0.4 else 0))
	card()
	purse()
	if what and parts.card and not still() then
		local scale = Glow.New("UIScale", { Name = "Pop", Scale = 0.5 }, parts.card)
		go(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end
-- the coins you have: a number shows it or counts on, nil = away. Gives the plate the coins fly to
function First.Purse(n: number?): GuiObject?
	if not stage() then return nil end
	draw()
	local was = state.purse
	state.purse = n
	if n == nil or was == nil or not setPurse then purse() else setPurse(n) end
	return parts.purse
end
-- YOU WIN! and the like, big, for a moment
function First.Shout(text: string, seconds: number?)
	if not stage() then return end
	draw()
	if parts.shout then parts.shout:Destroy() end
	local size = 70 * box.k
	local w = math.min(520 * box.k, box.wide - 40)
	local holder = Glow.New("Frame", { Name = "Shout", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(box.wide / 2, 14), Size = UDim2.fromOffset(w, size + 6), ZIndex = 20000 }, root)
	parts.shout = holder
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
	state.deaf = os.clock() + 1.4 -- (nobody taps LIFT or GROW by accident while it flies)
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
	state.good = false
	state.count, state.share, state.touched, state.deaf, state.race, state.card, state.purse = nil, nil, false, 0, nil, nil, nil
	First.LiftAway()
	noHeads()
	if root then root:Destroy() end
	root, parts, screenKey = nil, {}, ""
end
return First
