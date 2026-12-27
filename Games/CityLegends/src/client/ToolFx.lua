--[[
	ToolFx (client, 27 Dec 2026): what everybody sees and hears of the police's tools (server/Guns.lua decides, attributes on the player):
	  * a pump or a bolt slides back and forward with the shot
	  * the stun gun's two darts: thin wires from its nose to where they landed
	  * Stunned: small blue sparks and a buzz on him; his own screen gets a blue edge that fades (steady: nothing flashes)
	  * Cuffed: his arms come forward together, with a copy of the handcuffs between them
	Nothing runs while nobody is stunned or cuffed.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))

local ToolFx = {}

local player = Players.LocalPlayer
local BLUE = Color3.fromRGB(120, 205, 255)

local function rootOf(p: Player): BasePart?
	local character = p.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

---------------------------------------------------------------------
-- the darts
---------------------------------------------------------------------
-- somebody the darts are in: the wires stay on him while he walks
local function bodyAt(at: Vector3): BasePart?
	for _, p in Players:GetPlayers() do
		local r = rootOf(p)
		if r and (r.Position - at).Magnitude < 3.5 then
			return r
		end
	end
	return nil
end

function ToolFx.wires(muzzle: Attachment, to: Vector3)
	local body = bodyAt(to)
	local gone: { Instance } = {}
	for side = -1, 1, 2 do
		local a, b, beam = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
		a.CFrame = muzzle.CFrame * CFrame.new(0, side * 0.07, 0)
		a.Parent = muzzle.Parent
		if body then
			b.Position = Vector3.new(side * 0.35, side * 0.45, 0)
			b.Parent = body
		else
			b.Parent = workspace.Terrain
			b.WorldPosition = to + Vector3.new(0, side * 0.3, 0)
		end
		beam.Attachment0, beam.Attachment1 = a, b
		beam.Width0, beam.Width1 = 0.035, 0.035
		beam.FaceCamera, beam.Segments = true, 8
		beam.CurveSize0, beam.CurveSize1 = 0.5 * side, -0.5 * side
		beam.Color = ColorSequence.new(Color3.fromRGB(225, 235, 245))
		beam.LightEmission, beam.LightInfluence = 0.4, 0.3
		beam.Transparency = NumberSequence.new(0.1)
		beam.Parent = a
		table.insert(gone, a)
		table.insert(gone, b)
	end
	task.delay(if body then 0.7 else 0.3, function()
		for _, x in gone do
			x:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- a pump, a bolt (setting a welded part's CFrame moves only that part: Roblox makes the weld fit again)
---------------------------------------------------------------------
local sliding: { [BasePart]: boolean } = {}
function ToolFx.slide(tool: Tool, name: string, travel: number, seconds: number)
	local handle, part = tool:FindFirstChild("Handle") :: BasePart?, tool:FindFirstChild(name, true) :: BasePart?
	if not handle or not part or sliding[part] or (handle.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 80 then
		return
	end
	sliding[part] = true
	local rest = handle.CFrame:ToObjectSpace(part.CFrame)
	local back = tool.Grip.ZVector * travel -- (the kit's muzzle looks along -Z, the grip is its origin)
	task.spawn(function()
		local t = 0
		while t < seconds and part.Parent and tool.Parent do
			t += RunService.PreRender:Wait()
			local k = math.sin(math.min(1, t / seconds) * math.pi)
			part.CFrame = handle.CFrame * CFrame.new(back * k) * rest
		end
		sliding[part] = nil
		if part.Parent and tool.Parent then
			part.CFrame = handle.CFrame * rest
		end
	end)
end

---------------------------------------------------------------------
-- stunned
---------------------------------------------------------------------
local edge: { Frame }? = nil
local function blueEdge(seconds: number)
	if not edge then
		edge = {}
		for i, at in { UDim2.fromScale(0, 0), UDim2.fromScale(0.86, 0) } do
			local f = Pack.new("Frame", { Name = "StunEdge", BackgroundColor3 = BLUE, BorderSizePixel = 0, Position = at, Size = UDim2.fromScale(0.14, 1), BackgroundTransparency = 1, ZIndex = 0, Parent = UI.screen() })
			Pack.new("UIGradient", { Rotation = if i == 1 then 0 else 180, Transparency = NumberSequence.new(0, 1), Parent = f })
			table.insert(edge :: any, f)
		end
	end
	for _, f in edge :: { Frame } do
		f.BackgroundTransparency = 0.35
		UI.kit.tween(f, seconds, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
	end
end

local function sparksOn(who: Player, seconds: number)
	local root = rootOf(who)
	if not root or (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 200 then
		return
	end
	local a = Instance.new("Attachment")
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(Color3.fromRGB(215, 240, 255), BLUE)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0) })
	e.Lifetime = NumberRange.new(0.12, 0.3)
	e.Speed = NumberRange.new(4, 9)
	e.SpreadAngle = Vector2.new(180, 180)
	e.LightEmission = 1
	e.Rate = 26
	e.Parent = a
	a.Parent = root
	local buzz = Audio.play("StunSparks", 0.45, 1, if who == player then nil else root)
	buzz.Looped = true
	task.delay(seconds, function()
		e.Enabled = false
		buzz:Stop()
		task.wait(0.4)
		a:Destroy()
	end)
	if who == player then
		blueEdge(seconds)
	end
end

---------------------------------------------------------------------
-- cuffed: after the animations, before the physics
---------------------------------------------------------------------
type Held = { arms: { { j: any, turn: CFrame, side: number } }, cuffs: BasePart?, t: number }
local held: { [Player]: Held } = {}
local running: RBXScriptConnection? = nil

local function drop(who: Player)
	local h = held[who]
	if h then
		held[who] = nil
		if h.cuffs then
			h.cuffs:Destroy()
		end
	end
end

local function frame(dt: number)
	for who, h in held do
		h.t += dt
		local k = math.min(1, h.t / 0.18)
		for _, arm in h.arms do
			-- (up to the front, and in towards each other)
			local turn = CFrame.Angles(math.rad(62), 0, 0) * CFrame.Angles(0, 0, math.rad(-24) * arm.side)
			arm.j.Transform = arm.j.Transform:Lerp(arm.turn:Inverse() * turn * arm.turn, k)
		end
	end
	if next(held) == nil and running then
		running:Disconnect()
		running = nil
	end
end

local function cuffed(who: Player)
	local character, root = who.Character, rootOf(who)
	if held[who] or not character or not root then
		return
	end
	local h: Held = { arms = {}, cuffs = nil, t = 0 }
	for _, d in character:GetDescendants() do
		local n = d.Name:gsub(" ", "")
		if n == "LeftShoulder" or n == "RightShoulder" then
			local side = if n == "LeftShoulder" then -1 else 1
			if d:IsA("Motor6D") then
				table.insert(h.arms, { j = d, turn = d.C0.Rotation, side = side })
			elseif d:IsA("AnimationConstraint") and d.Attachment0 then
				table.insert(h.arms, { j = d, turn = d.Attachment0.CFrame.Rotation, side = side })
			end
		end
	end
	-- the pair the officer holds, once more: at his hands
	local hand = (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")) :: BasePart?
	for _, p in Players:GetPlayers() do
		local r = if p:GetAttribute("Gun") == "cuffs" then rootOf(p) else nil
		local tool = if r and (r.Position - root.Position).Magnitude < 20 then (p.Character :: Model):FindFirstChildOfClass("Tool") else nil
		local handle = tool and tool:FindFirstChild("Handle")
		if hand and handle and handle:IsA("BasePart") then
			local copy = handle:Clone()
			for _, d in copy:GetDescendants() do
				if d:IsA("BasePart") then
					d.CanCollide, d.CanQuery, d.CanTouch, d.Massless = false, false, false, true
				end
			end
			copy.CanCollide, copy.CanQuery, copy.CanTouch, copy.Massless, copy.Anchored = false, false, false, true, false
			local jaw = copy:FindFirstChild("CuffJaw", true)
			local pivot = jaw and jaw:FindFirstChild("Pivot")
			if jaw and jaw:IsA("BasePart") and pivot and pivot:IsA("Attachment") then -- shut (tools/guns/ladder/LadderPlace)
				local turn = (pivot:GetAttribute("ShutDeg") or jaw:GetAttribute("ShutDeg") or 30) :: number
				jaw.CFrame *= pivot.CFrame * CFrame.Angles(math.rad(turn), 0, 0) * pivot.CFrame:Inverse()
			end
			copy:PivotTo(hand.CFrame * CFrame.new(-0.6, -hand.Size.Y / 2, 0) * CFrame.Angles(0, math.rad(90), 0)) -- (its loose parts come along)
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = hand, copy, copy
			copy.Parent = character
			h.cuffs = copy
			break
		end
	end
	held[who] = h
	if not running then
		running = RunService.PreSimulation:Connect(frame)
	end
	if who ~= player then -- (his own: GunsClient)
		Audio.play("CuffsClick", 0.7, 1, root)
	end
end

---------------------------------------------------------------------
function ToolFx.init()
	local function watch(p: Player)
		p:GetAttributeChangedSignal("Stunned"):Connect(function()
			local till = p:GetAttribute("Stunned")
			if type(till) == "number" then
				sparksOn(p, math.clamp(till - workspace:GetServerTimeNow(), 0.3, 3))
			end
		end)
		p:GetAttributeChangedSignal("Cuffed"):Connect(function()
			if p:GetAttribute("Cuffed") then
				cuffed(p)
			else
				drop(p)
			end
		end)
	end
	for _, p in Players:GetPlayers() do
		watch(p)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(drop)
end

return ToolFx
