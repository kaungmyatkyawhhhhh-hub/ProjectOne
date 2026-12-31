--[[
	ToolFx (client, 27 Dec 2026): what everybody sees and hears of the police's tools (server/Guns.lua decides, attributes on the player):
	  * a pump or a bolt slides back and forward with the shot
	  * the stun gun's two darts: thin wires from its nose to where they landed
	  * Stunned: small blue sparks and a buzz on him; his own screen gets a blue edge that fades (steady: nothing flashes)
	  * Cuffed: his arms come forward together, with a copy of the handcuffs between them
	  * a long gun is held at the shoulder with both hands; it jumps with a shot and dips while it is loaded
	Nothing runs while nobody is stunned, cuffed or holds a long gun.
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

-- the small pieces of the real-looking guns (28 Dec, tools/guns/real28/GunReal28.luau wrote their attributes): trigger, slide, hammer,
-- bolt and pump with the shot; the magazine out and in while it is loaded. Pivot stands in the gun's own directions
local function piece(tool: Tool, handle: BasePart, part: BasePart, seconds: number, ramp: number)
	local pivot = part:FindFirstChild("Pivot") :: Attachment?
	local joint = part:FindFirstChild("Slide") :: Weld?
	if not pivot or not joint or sliding[part] then
		return
	end
	sliding[part] = true
	local rest, p = joint.C0, pivot.CFrame
	local back, down = part:GetAttribute("Back") or 0, part:GetAttribute("Down") or 0
	local turn = math.rad(part:GetAttribute("Turn") or 0)
	local t = 0
	while t < seconds and part.Parent and tool.Parent do
		t += RunService.PreRender:Wait()
		local k = math.clamp(math.min(t, seconds - t) / ramp, 0, 1)
		k = k * k * (3 - 2 * k)
		-- (it turns out first, then goes down)
		joint.C0 = rest * p * CFrame.new(0, -down * k * k, back * k) * CFrame.Angles(turn * k, 0, 0) * p:Inverse()
	end
	sliding[part] = nil
	joint.C0 = rest
end
-- on = "shot" or "load" (then seconds = how long loading takes); true if this gun has such pieces
function ToolFx.pieces(tool: Tool, on: string, seconds: number?): boolean
	local handle = tool:FindFirstChild("Handle") :: BasePart?
	if not handle then
		return false
	end
	local any = false
	local near = (handle.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 60
	for _, part in handle:GetChildren() do
		if part:IsA("BasePart") and part:GetAttribute("On") == on then
			any = true
			if near then
				local s = if seconds then seconds * 0.6 else part:GetAttribute("Secs") or 0.1
				task.delay(if seconds then seconds * 0.12 else part:GetAttribute("Wait") or 0, piece, tool, handle, part, s, if seconds then s * 0.3 else s / 2)
			end
		end
	end
	return any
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
-- a long gun: at the shoulder, both hands on it (27 Dec, seen in a Play: it hung from one hand, the stock went through his hair)
---------------------------------------------------------------------
-- at = the gun's middle seen from the chest's middle before it turns (right, up, back; studs, for arms ARM long), yaw = how far the
-- chest turns away, in degrees: found by trying 24 to 48 of them on a standing avatar (barrel level, both hands on it)
local HOLD: { [string]: { at: Vector3, yaw: number } } = {
	Shotgun = { at = Vector3.new(0.42, 0.94, -1.55), yaw = 50 },
	Smg = { at = Vector3.new(0.55, 0.95, -1.2), yaw = 40 },
	Rifle = { at = Vector3.new(0.35, 0.95, -1.3), yaw = 50 },
}
local SHOULDER, ARM = Vector3.new(0.916, 0.603, 0.019), 2.373 -- (that avatar's)
local BELLY = Vector3.new(0, -0.75, 0.35) -- (where the left hand goes to load)
type Turn = { j: any, turn: CFrame, base: CFrame?, wrote: CFrame? }
type Long = { t: number, kick: number, from: number, till: number, turns: { Turn }, right: Attachment, left: Attachment, ik: { IKControl }, chest: CFrame, at: Vector3, hand: CFrame, front: Vector3, mine: RBXScriptConnection, root: BasePart, body: BasePart, palm: BasePart, grip: any, weld: Weld }
local longs: { [Tool]: Long } = {}
local aiming: RBXScriptConnection? = nil

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

-- after the animations, before the physics (the hands follow their marks by IKControl, the chest turns here)
local function aim(dt: number)
	local t = workspace:GetServerTimeNow()
	for _, h in longs do
		h.t += dt
		h.kick = math.max(0, h.kick - dt / 0.13)
		local up = smooth(h.t / 0.16)
		for _, q in h.turns do
			-- (a body far away isn't written every frame: our own last pose must not be added to itself)
			if not q.base or q.j.Transform ~= q.wrote then
				q.base = q.j.Transform
			end
			q.j.Transform = CFrame.identity:Lerp(q.turn, up) * (q.base :: CFrame)
			q.wrote = q.j.Transform
		end
		local k = if h.till > h.from then (t - h.from) / (h.till - h.from) else 1
		local dip = smooth(math.min(k, 1 - k) / 0.15)
		-- (level whatever the body does: standing he leans 11 degrees forward, running more)
		local level = h.body.CFrame:ToObjectSpace(h.root.CFrame).Rotation
		local gun = CFrame.new((h.chest * CFrame.new(h.at)).Position) * level * CFrame.new(0, -0.3 * dip, 0.34 * h.kick) * CFrame.Angles(0.09 * h.kick - 0.35 * dip, 0, 0.3 * dip) * CFrame.Angles(0, math.pi, 0)
		h.right.CFrame = gun * h.hand
		-- (held by the chest while it is up: a wrist bends too little, in the hand it pointed 9 degrees down standing, 30 running)
		h.weld.C0 = if up < 1 then (h.body.CFrame:ToObjectSpace(h.palm.CFrame) * h.grip.C0 * h.grip.C1:Inverse()):Lerp(gun, up) else gun
		-- (loading: from the front to the magazine, a tug, and back)
		local reach = smooth(math.min(k - 0.12, 0.88 - k) / 0.14)
		local tug = Vector3.new(0, -0.3 * math.max(0, math.sin((k - 0.26) / 0.48 * math.pi * 2)) * reach, 0)
		h.left.CFrame = gun * CFrame.new(h.front:Lerp(BELLY, reach) + tug) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(90), 0, 0)
		for _, ik in h.ik do
			ik.Weight = up
		end
	end
	if next(longs) == nil and aiming then
		aiming:Disconnect()
		aiming = nil
	end
end

local function lower(tool: Tool)
	local h = longs[tool]
	longs[tool] = nil
	if h then
		h.mine:Disconnect()
		for _, q in h.turns do
			if q.base and q.j.Transform == q.wrote then
				q.j.Transform = q.base
			end
		end
		if h.grip.Parent then
			h.grip.Enabled = true -- (back in the hand)
		end
		for _, x in { h.right, h.left, h.weld, h.ik[1], h.ik[2] } :: { Instance } do
			x:Destroy()
		end
	end
end

local function shoulder(tool: Tool)
	local character = tool.Parent :: Model
	local where = HOLD[tool.Name]
	if not where or longs[tool] then
		return
	end
	local part: { [string]: any } = {}
	for _, n in { "Humanoid", "HumanoidRootPart", "UpperTorso", "Head", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftHand" } do
		part[n] = character:WaitForChild(n, 3)
		if not part[n] then
			return -- (an R6 body: one hand, as before)
		end
	end
	local grip = part.RightHand:WaitForChild("RightGrip", 3) :: any
	local front = tool:WaitForChild("Handle"):WaitForChild("OffHand", 3) :: Attachment?
	local mark = part.UpperTorso:FindFirstChild("RightShoulderRigAttachment") :: Attachment?
	if not grip or not front or tool.Parent ~= character or longs[tool] then
		return
	end
	local size = (part.RightUpperArm.Size.Y + part.RightLowerArm.Size.Y) / ARM
	local turn = CFrame.Angles(0, -math.rad(where.yaw), 0)
	local turns: { Turn } = {}
	for n, q in { Waist = { part.UpperTorso, turn }, Neck = { part.Head, turn:Inverse() } } :: { [string]: { any } } do
		local j = q[1]:FindFirstChild(n)
		if j then
			table.insert(turns, { j = j, turn = q[2] }) -- (the head keeps looking ahead)
		end
	end
	local marks: { Attachment }, ik: { IKControl } = {}, {}
	for i, side in { "Right", "Left" } do
		local a = Instance.new("Attachment")
		a.Name = "Hold" .. side
		a.Parent = part.UpperTorso
		local k = Instance.new("IKControl")
		k.Name = a.Name
		k.Type = if side == "Right" then Enum.IKControlType.Position else Enum.IKControlType.Transform -- (the right wrist can't bend that far: the hand came 0.6 short)
		k.ChainRoot, k.EndEffector, k.Target = part[side .. "UpperArm"], part[side .. "Hand"], a
		k.SmoothTime, k.Weight = 0, 0
		marks[i], ik[i] = a, k
	end
	local weld = Instance.new("Weld")
	weld.Name = "Shoulder"
	weld.Part0, weld.Part1 = part.UpperTorso, tool:FindFirstChild("Handle") :: BasePart
	weld.C0 = part.UpperTorso.CFrame:ToObjectSpace((weld.Part1 :: BasePart).CFrame)
	grip.Enabled = false
	weld.Parent = part.UpperTorso
	-- (his own game equips it first and makes a grip of its own; the server's takes that one's place a moment later)
	local later
	later = part.RightHand.ChildAdded:Connect(function(g: any)
		if tool.Parent ~= character then
			later:Disconnect()
		elseif g.Name == "RightGrip" and longs[tool] then
			g.Enabled = false
			longs[tool].grip = g
		end
	end)
	-- (the server's own grip: let go of only here)
	local handle = tool:FindFirstChild("Handle") :: BasePart
	local function free(g: Instance)
		if g.Name == "ServerGrip" and longs[tool] then
			local w = g :: Weld
			w.Enabled = false
		end
	end
	local mine = handle.ChildAdded:Connect(free)
	longs[tool] = {
		mine = mine,
		t = 0, kick = 0, from = 0, till = 0, turns = turns, right = marks[1], left = marks[2], ik = ik,
		chest = turn:Inverse(),
		at = (if mark then mark.Position else SHOULDER * size) + (where.at - SHOULDER) * size,
		hand = grip.C1 * grip.C0:Inverse(),
		front = front.Position - Vector3.new(0, 0.25, 0), -- (from below)
		root = part.HumanoidRootPart, body = part.UpperTorso, palm = part.RightHand, grip = grip, weld = weld,
	}
	tool:GetAttributeChangedSignal("LoadTill"):Connect(function()
		local h, till = longs[tool], tool:GetAttribute("LoadTill")
		if h and type(till) == "number" then
			h.from, h.till = workspace:GetServerTimeNow(), till
		end
	end)
	for _, g in handle:GetChildren() do
		free(g)
	end
	aiming = aiming or RunService.PreSimulation:Connect(aim)
	for _, k in ik do
		k.Parent = part.Humanoid
	end
end

-- a shot: the gun jumps back into the shoulder
function ToolFx.kick(tool: Tool)
	local h = longs[tool]
	if h then
		h.kick = 1
	end
end

---------------------------------------------------------------------
function ToolFx.init()
	local function body(character: Model)
		local function out(tool: Tool)
			task.spawn(shoulder, tool)
			tool:GetAttributeChangedSignal("LoadTill"):Connect(function()
				local till = tool:GetAttribute("LoadTill")
				if type(till) == "number" then
					ToolFx.pieces(tool, "load", math.clamp(till - workspace:GetServerTimeNow(), 0.3, 4))
				end
			end)
		end
		character.ChildAdded:Connect(function(tool)
			if tool:IsA("Tool") then
				out(tool)
			end
		end)
		character.ChildRemoved:Connect(function(tool)
			if tool:IsA("Tool") then
				lower(tool)
			end
		end)
		local tool = character:FindFirstChildOfClass("Tool")
		if tool then
			out(tool)
		end
	end
	local function watch(p: Player)
		p.CharacterAdded:Connect(body)
		if p.Character then
			body(p.Character)
		end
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
