--!strict
--[[
	WorkPad (client, 1 Jan 2027; 2 Jan, owner: "borrow some references from southwest florida for the jobs guis"): one sentence at
	the top of the screen (what to do now, a thin line under it that fills) and, only when the hands play something on it, a small
	plate at the foot. client/WorkPads draws each job's own; this has the pieces they share: pictures
	of the real things (ReplicatedStorage.WorkKit), the needle, the glass that fills, the keys.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rules = require(Shared:WaitForChild("WorkRules"))
local Config = require(Shared:WaitForChild("Config")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any
local Audio = require(script.Parent:WaitForChild("Audio")) :: any

local Pad = {}

local new = Pack.new
local touch = UI.isTouch
function Pad.q(pc: number, ph: number): number
	return if touch then ph else pc
end
local q = Pad.q
Pad.W, Pad.H = q(700, 436), q(214, 124) -- drawing px
Pad.HEAD = q(44, 24)
Pad.GREEN, Pad.RED, Pad.AMBER = Color3.fromRGB(96, 220, 128), Color3.fromRGB(232, 74, 62), Color3.fromRGB(255, 190, 84)

local frame: any, body: any, head: any, bg: any = nil, nil, nil, nil
local line: any, track: any, fill: any = nil, nil, nil
local shown, lineShown, plateOn = false, false, true
local OWN = q(0.76, 0.9) -- the plate beside the drawings it was made with
local PAD = q(12, 7) -- over and under what lies on the plate
local function apply()
	if frame then
		frame.Visible = shown and plateOn
		line.Visible = lineShown
		if UI.liftAction then
			UI.liftAction(if frame.Visible then math.max(0, math.ceil(frame.Size.Y.Offset * frame.UIScale.Scale) - 24) else 0)
		end
		UI.jobLine = lineShown -- (the rank line and the goal wait: client/JobsClient, GoalsClient)
	end
end
local moving: { (number) -> () } = {} -- what moves every frame: fn(server time)
local keys: { [Enum.KeyCode]: { down: () -> (), up: (() -> ())? } } = {}

local function build()
	local hud = UI.screen():FindFirstChild("HUD")
	if not hud then
		return false
	end
	frame = Pack.scaled({ Name = "WorkPad", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(24, 8)), Size = UDim2.fromOffset(Pad.W, Pad.H - Pad.HEAD + PAD), ZIndex = 12, Visible = false, Parent = hud }, OWN)
	bg = Pack.strip({ Name = "Plate", Size = UDim2.fromScale(1, 1), ZIndex = 12, Parent = frame })
	local mid, w = Pack.mid(q(560, 300))
	line = Pack.scaled({ Name = "JobLine", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, mid, 0, q(14, 7)), Size = UDim2.fromOffset(w, q(58, 38)), ZIndex = 12, Visible = false, Parent = hud })
	Pack.strip({ Name = "Ground", Size = UDim2.fromScale(1, 1), ZIndex = 11, Parent = line }) -- (what to do now is the first thing to find)
	head = Pack.text("", q(34, 20), q(8, 5), { Name = "Say", AnchorPoint = Vector2.zero, Position = UDim2.new(), Size = UDim2.new(1, 0, 0, q(52, 33)), ZIndex = 14, Parent = line })
	Pack.fitLine(head, function()
		return Pack.textSize(q(34, 20))
	end, 9)
	track, fill = Pack.thin({ Name = "Steps", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(0.7, 0, 0, q(5, 3)), ZIndex = 13, Visible = false, Parent = line })
	fill.BackgroundColor3, fill.ZIndex = Pad.GREEN, 14
	return true
end

-- hits and pickups: never twice the same pitch (0.92 to 1.08)
local lastPitch = 1
function Pad.hit(key: string, volume: number)
	local p
	repeat
		p = 0.92 + math.random() * 0.16
	until math.abs(p - lastPitch) > 0.02
	lastPitch = p
	Audio.play(key, volume, p)
end
function Pad.ui(name: string)
	Audio.ui(name)
end
-- a sound that goes on until Pad.stop. Without a parent it belongs to the plate: gone with it
local plate: { Sound } = {}
function Pad.stop(s: Sound?)
	if s then
		s:Stop()
		s:Destroy()
	end
end
function Pad.loop(key: string, volume: number, parent: Instance?): Sound
	local id = Config.Sounds[key]
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Looped, s.Volume = key, if type(id) == "table" then id[1] else id, true, volume
	s.RollOffMaxDistance = 260
	s.Parent = parent or game:GetService("SoundService")
	if not parent then
		table.insert(plate, s)
	end
	s:Play()
	return s
end

-- an empty plate; returns where the things go (drawing px: Pad.W x Pad.H - HEAD)
function Pad.clear(): any
	if (not frame or not frame.Parent) and not build() then
		return nil
	end
	table.clear(moving)
	for _, s in plate do
		Pad.stop(s)
	end
	table.clear(plate)
	for _, k in keys do
		if k.up then
			k.up() -- (a held button lets go)
		end
	end
	table.clear(keys)
	if body then
		body:Destroy()
	end
	body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, PAD), Size = UDim2.fromOffset(Pad.W, Pad.H - Pad.HEAD), ZIndex = 13, Parent = frame })
	return body
end

function Pad.say(key: string, color: Color3?, ...: any)
	if head then
		local words = Strings.get(key, ...)
		if head:GetAttribute("Said") ~= words then
			head:SetAttribute("Said", words)
			head.Text = words
			Pack.hop(head)
		end
		head.TextColor3 = if color == Pad.AMBER then Pack.WHITE else color or Pack.WHITE
	end
end

-- the line of a task done at the wheel (the valet, the test drive): under the top edge, out of the way of road and pedals
-- lift = the item bar stands under it (the firefighter's tools)
function Pad.top(on: boolean, lift: boolean?)
	local where = if on then "top" elseif lift then "lift" else "foot"
	if frame and frame:GetAttribute("Where") ~= where then
		frame:SetAttribute("Where", where)
		frame.AnchorPoint = Vector2.new(0.5, if on then 0 else 1)
		Pack.place(frame, if on then UDim2.new(0.5, 0, 0, q(96, 118)) else UDim2.new(0.5, 0, 1, -q(24, 8) - (if lift then q(84, 66) else 0)))
	end
end
-- (the sentence can stay while the plate is away: at the wheel, on the way)
function Pad.visible(on: boolean, sentence: boolean?)
	shown, lineShown = on, if sentence == nil then on else sentence
	apply()
end
function Pad.shown(): boolean
	return frame ~= nil and shown
end
-- how far the task is, 0..1 (nil: no line under the sentence)
function Pad.progress(share: number?)
	if track then
		track.Visible = share ~= nil
		if share then
			Pack.fill(fill, math.clamp(share, 0, 1), 0.3)
		end
	end
end
-- low: only the sentence, a thin plate (while walking or driving to a place)
function Pad.low(on: boolean, tall: number?)
	if frame then
		plateOn = tall ~= nil or not on
		frame.Size = UDim2.fromOffset(Pad.W, (tall or Pad.H) - Pad.HEAD + PAD)
		apply()
	end
end

function Pad.shake()
	local f = if plateOn then frame else line
	if f then
		Pack.hop(f, 0.96)
	end
end

-- a picture of a thing of the kit (the same mesh that stands in the world), or nothing when the kit isn't there
local function kitPart(name: string): BasePart?
	local kit = ReplicatedStorage:FindFirstChild("WorkKit")
	local p = kit and kit:FindFirstChild(name)
	return if p and p:IsA("BasePart") then p else nil
end
Pad.kitPart = kitPart
function Pad.picture(parent: any, name: string, props: { [string]: any }): any
	local view = new("ViewportFrame", { Name = "Pic_" .. name, BackgroundTransparency = 1, Ambient = Color3.fromRGB(176, 180, 190), LightColor = Color3.fromRGB(255, 248, 236), LightDirection = Vector3.new(-0.5, -1, -0.7), ZIndex = 15 })
	local src = kitPart(name)
	if src then
		local p = src:Clone()
		p.CFrame = CFrame.Angles(0, math.rad(28), 0)
		p.Parent = view
		local cam = Instance.new("Camera")
		local r = p.Size.Magnitude / 2
		cam.FieldOfView = 24
		cam.CFrame = CFrame.lookAt(p.Position + Vector3.new(0, 0.34, 1).Unit * r / math.sin(math.rad(12)) * 0.86, p.Position)
		cam.Parent = view
		view.CurrentCamera = cam
	end
	for k, v in props do
		view[k] = v
	end
	view.Parent = parent
	return view
end

-- a big button. style as PackKit.button; key = a keyboard key that presses it
function Pad.button(parent: any, style: string, words: string, size: number, props: { [string]: any }, press: () -> (), key: Enum.KeyCode?): (any, any)
	props.ZIndex = 14
	props.Parent = parent
	local b: any, word: any = nil, nil
	if style == "flat" then -- (a choice, not the one green button: a light pane that brightens under the finger)
		b = Instance.new("ImageButton") :: any
		b.BackgroundColor3, b.BackgroundTransparency, b.BorderSizePixel, b.AutoButtonColor, b.ImageTransparency = Pack.WHITE, 0.9, 0, false, 1
		for k, v in props do
			if k ~= "Parent" then
				b[k] = v
			end
		end
		word = Pack.text(words, size, size * 0.2, { Name = "Word", ZIndex = 15, Parent = b })
		b.Parent = parent
		local function lit(on: boolean)
			b.BackgroundTransparency = if on then 0.76 else 0.9
		end
		b.MouseEnter:Connect(function()
			lit(true)
		end)
		b.MouseLeave:Connect(function()
			lit(false)
		end)
	else
		b, word = Pack.button(style, words, size, props)
	end
	word.Size = UDim2.new(1, -q(16, 8), 1, 0)
	word.Position = UDim2.fromOffset(q(8, 4), 0)
	Pack.fit(word, Pack.textSize(size), 7)
	local function go()
		if Pad.shown() then
			press()
		end
	end
	b.Activated:Connect(go)
	if key then
		keys[key] = { down = go }
		if not touch then
			local words2 = if key == Enum.KeyCode.R then "R" else tostring(key.Value - Enum.KeyCode.Zero.Value)
			Pack.text(words2, 17, 4, { Name = "Key", TextColor3 = Pad.AMBER, AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(6, 3), Size = UDim2.fromOffset(22, 22), ZIndex = 17, Parent = b })
		end
	end
	return b, word
end
-- a button that is held (the hose)
function Pad.hold(b: any, down: () -> (), up: () -> ())
	local on = false
	local function start()
		if not on and Pad.shown() then
			on = true
			down()
		end
	end
	local function stop()
		if on then
			on = false
			up()
		end
	end
	b.InputBegan:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			start()
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then
					stop()
				end
			end)
		end
	end)
	keys[Enum.KeyCode.R] = { down = start, up = stop }
end

-- a needle that runs over a band of colour: mid, half = the green part (0..1). Returns nothing, it moves by itself
function Pad.needle(parent: any, props: { [string]: any }, began: number, time: number, mid: number, half: number)
	local f = Pack.bar(props)
	f.ZIndex = 14
	f.Parent = parent
	new("Frame", { Name = "Green", BackgroundColor3 = Pad.GREEN, BorderSizePixel = 0, Position = UDim2.fromScale(math.max(0, mid - half), 0), Size = UDim2.fromScale(math.min(1, mid + half) - math.max(0, mid - half), 1), ZIndex = 15, Parent = f })
	local n = new("Frame", { Name = "Needle", BackgroundColor3 = Pack.WHITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, q(8, 5), 1, q(18, 10)), ZIndex = 16, Parent = f })
	new("UIStroke", { Color = Pack.INK, Thickness = q(2, 1.2), Parent = n })
	table.insert(moving, function(now: number)
		n.Position = UDim2.fromScale(Rules.swing(math.max(0, now - began), time), 0.5)
	end)
end

function Pad.every(fn: (number) -> ())
	table.insert(moving, fn)
end
function Pad.step()
	if Pad.shown() then
		local now = workspace:GetServerTimeNow()
		for _, fn in moving do
			fn(now)
		end
	end
end

-- (R = the one thing to press, 1 to 6 = the tiles; the right trigger on a pad)
UserInputService.InputBegan:Connect(function(input, processed)
	local k = if input.KeyCode == Enum.KeyCode.ButtonR2 then Enum.KeyCode.R else input.KeyCode
	local have = keys[k]
	if have and not processed and Pad.shown() and not UserInputService:GetFocusedTextBox() then
		have.down()
	end
end)
UserInputService.InputEnded:Connect(function(input)
	local k = if input.KeyCode == Enum.KeyCode.ButtonR2 then Enum.KeyCode.R else input.KeyCode
	local have = keys[k]
	if have and have.up then
		have.up()
	end
end)

return Pad
