--[[
	Punch (client, 27 Dec 2026): F on foot, the right trigger, or the phone's main button (server/Punch decides
	who is hit; numbers: shared/PunchData). F still gets you in a car while its GET IN / RIDE shows (client/OnFoot).
	  * the move is drawn on top of whatever the body does (walk, run, stand), left and right in turn, R15 and R6, for everybody
	    near; no animation file
	  * the street answers without the server: people near the fist run as they do from a car, a bin tips over, a wall or a pole
	    sounds like what it is made of
	  * hit yourself: this game pushes its own body (attribute Punched), never over an edge; Sprint makes it slow meanwhile
	Nothing runs while nobody punches.
]]

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local P = require(Shared:WaitForChild("PunchData"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local RobCards = require(script.Parent:WaitForChild("RobCards"))
local Poses = require(script.Parent:WaitForChild("Poses")) :: any -- (1 Jan 2027) what the body does
local StreetLife = require(script.Parent:WaitForChild("YangonStreetLife"))

local Punch = {}

local player = Players.LocalPlayer
local remote: UnreliableRemoteEvent

local function bodyOf(who: Player): (Humanoid?, BasePart?)
	local character = who.Character
	if not character then
		return nil, nil
	end
	return character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function flatLook(root: BasePart): Vector3
	local d = root.CFrame.LookVector
	d = Vector3.new(d.X, 0, d.Z)
	return if d.Magnitude > 0.01 then d.Unit else Vector3.zAxis
end

---------------------------------------------------------------------
-- sounds (Config.Sounds: PunchSwing, PunchHit, PunchMetal, PunchWood)
---------------------------------------------------------------------
-- volume (the recordings are not equally loud), pitch (a whip slowed down is an arm), and what plays until they have loaded
local SOUNDS: { [string]: { any } } = {
	PunchSwing = { 2.2, 0.8, "swoosh", 0.3, 1.8 },
	PunchHit = { 0.9, 0.9, "thud", 0.35, 1.2 },
	PunchMetal = { 0.6, 1, "thud", 0.4, 1.6 },
	PunchWood = { 3, 1, "thud", 0.4, 1.3 },
}
local function sound(key: string, who: Player, k: number?)
	local s = SOUNDS[key]
	local _, root = bodyOf(who)
	local where = if who == player then nil else root
	if SoundPlay.has(key) then
		Audio.play(key, k or 1, 1, where)
	elseif Audio.pickCustom(key) then
		Audio.play(key, s[1] * (k or 1), s[2] * SoundPlay.pitch(key), where) -- (0.92 to 1.08, never the same twice)
	else
		Audio.play(s[3], s[4] * (k or 1), s[5], where)
	end
end

---------------------------------------------------------------------
-- the move
---------------------------------------------------------------------
-- { time, body turn, lean, step, punching arm up, its elbow, other arm up, its elbow, how much the arms leave the walk }; radians,
-- studs. The turn is to the left for a right fist; the left fist is the mirror
local KEYS = {
	{ 0, 0, 0, 0, 0, 0, 0, 0, 0 },
	{ 0.06, -0.38, 0.04, -0.1, -0.35, 2.0, 0.75, 1.7, 1 },
	{ P.Contact, 0.62, -0.16, 0.6, 1.57, 0.05, -0.2, 1.8, 1 },
	{ 0.2, 0.55, -0.13, 0.5, 1.5, 0.12, -0.1, 1.75, 1 },
	{ P.Time, 0, 0, 0, 0.2, 0.3, 0.1, 0.3, 0 },
}
local now: { number } = table.create(9, 0)
local function keysAt(t: number)
	local i = 1
	while i < #KEYS - 1 and t >= KEYS[i + 1][1] do
		i += 1
	end
	local a, b = KEYS[i], KEYS[i + 1]
	local k = math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1)
	k = if i == 2 then k * k else k * k * (3 - 2 * k) -- (the strike speeds up until it lands)
	for c = 2, 9 do
		now[c] = a[c] + (b[c] - a[c]) * k
	end
end

-- a joint's name, R15 or R6 -> what it is here
local JOINT = {
	Root = "root", RootJoint = "root", Waist = "waist", Neck = "neck",
	LeftShoulder = "shoulderL", RightShoulder = "shoulderR", ["Left Shoulder"] = "shoulderL", ["Right Shoulder"] = "shoulderR",
	LeftElbow = "elbowL", RightElbow = "elbowR",
	LeftHip = "hipL", RightHip = "hipR", ["Left Hip"] = "hipL", ["Right Hip"] = "hipR",
}
type Joint = { j: any, turn: CFrame, base: CFrame?, wrote: CFrame? }
type Rig = { j: { [string]: Joint }, root: BasePart, t: number, right: boolean }
local rigs: { [Model]: Rig } = {}
local running: RBXScriptConnection? = nil

-- what the walk animation wants for this joint now. (It writes every frame, except for bodies far away: then our own last pose
-- is still there, and must not be added to itself)
local function baseOf(q: Joint): CFrame
	local t = q.j.Transform
	if not q.base or t ~= q.wrote then
		q.base = t
	end
	return q.base :: CFrame
end
local function write(q: Joint, t: CFrame)
	q.j.Transform = t
	q.wrote = q.j.Transform
end
-- a turn (and a shift) in the axes of the part it hangs on, on top of the walk
local function add(q: Joint?, turn: CFrame)
	if q then
		write(q, q.turn:Inverse() * turn * q.turn * baseOf(q))
	end
end
-- ...and instead of the walk, by the share k
local function set(q: Joint?, turn: CFrame, k: number)
	if q then
		write(q, baseOf(q):Lerp(q.turn:Inverse() * turn * q.turn, k))
	end
end

local function rest(rig: Rig)
	for _, q in rig.j do
		if q.base and q.j.Transform == q.wrote then
			q.j.Transform = q.base
		end
	end
end

local function draw(rig: Rig)
	keysAt(rig.t)
	local side = if rig.right then 1 else -1
	local turn, lean, step, up, elbow, up2, elbow2, k = now[2] * side, now[3], now[4], now[5], now[6], now[7], now[8], now[9]
	local v = rig.root.AssemblyLinearVelocity
	local still = 1 - math.clamp(Vector3.new(v.X, 0, v.Z).Magnitude / 4, 0, 1) -- (somebody who walks has his own steps)
	local j = rig.j
	local body = CFrame.Angles(0, turn, 0) * CFrame.Angles(lean, 0, 0)
	local back = body:Inverse()
	local forward = CFrame.new(0, 0, -step * still)
	local fist, other = if rig.right then "R" else "L", if rig.right then "L" else "R"
	if j.waist then
		add(j.root, forward)
		add(j.waist, body)
		add(j["hip" .. other], CFrame.Angles(0.5 * step * still, 0, 0))
		add(j["hip" .. fist], CFrame.Angles(-0.4 * step * still, 0, 0))
	else -- (R6: one body, the legs turn back under it)
		add(j.root, forward * body)
		add(j["hip" .. other], back * CFrame.Angles(0.5 * step * still, 0, 0))
		add(j["hip" .. fist], back * CFrame.Angles(-0.4 * step * still, 0, 0))
	end
	add(j.neck, back) -- (the head keeps looking at him)
	set(j["shoulder" .. fist], back * CFrame.Angles(up, 0, 0), k)
	set(j["shoulder" .. other], back * CFrame.Angles(up2, 0, 0), k)
	set(j["elbow" .. fist], CFrame.Angles(elbow, 0, 0), k)
	set(j["elbow" .. other], CFrame.Angles(elbow2, 0, 0), k)
end

-- after the animations, before the physics
local function frame(dt: number)
	for character, rig in rigs do
		rig.t += dt
		if rig.t >= P.Time or not character.Parent then
			rest(rig)
			rigs[character] = nil
		else
			draw(rig)
		end
	end
	if next(rigs) == nil and running then
		running:Disconnect()
		running = nil
	end
end

Poses.endPunch = function(character: Model)
	local rig = rigs[character]
	if rig then
		rest(rig)
		rigs[character] = nil
	end
end

local hand: { [Player]: boolean } = {} -- (the last fist was the right one)
local swungAt: { [Player]: number } = {}
local function move(who: Player)
	hand[who] = not hand[who]
	swungAt[who] = os.clock()
	Poses.cut(who)
	sound("PunchSwing", who)
	local character = who.Character
	local _, root = bodyOf(who)
	if not character or not root then
		return
	end
	if rigs[character] then
		rest(rigs[character])
	end
	local rig: Rig = { j = {}, root = root, t = 0, right = hand[who] }
	for _, d in character:GetDescendants() do
		local name = JOINT[d.Name]
		-- (Motor6D, or the newer AnimationConstraint: both have the Transform that an Animator writes)
		if name and d:IsA("Motor6D") then
			rig.j[name] = { j = d, turn = d.C0.Rotation }
		elseif name and d:IsA("AnimationConstraint") and d.Attachment0 then
			rig.j[name] = { j = d, turn = d.Attachment0.CFrame.Rotation }
		end
	end
	rigs[character] = rig
	if not running then
		running = RunService.PreSimulation:Connect(frame)
	end
end

---------------------------------------------------------------------
-- where it lands
---------------------------------------------------------------------
local dust: Attachment? = nil
local function puff(at: Vector3)
	local a = dust
	if not a then
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(226, 220, 208))
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1.3) })
		e.Lifetime = NumberRange.new(0.18, 0.32)
		e.Speed = NumberRange.new(4, 8)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Drag = 6
		e.Rate = 0
		a = Instance.new("Attachment")
		e.Parent = a
		a.Parent = workspace.Terrain
		dust = a
	end
	local it = a :: Attachment
	it.WorldPosition = at
	local e = it:FindFirstChildOfClass("ParticleEmitter")
	if e then
		e:Emit(6)
	end
end

-- people near the fist run, the nearest bin tips over; with your own fist a wall or a pole sounds
local function street(who: Player)
	local _, root = bodyOf(who)
	if not root then
		return
	end
	local from, dir = root.Position, flatLook(root)
	StreetLife.scare(from + dir * 3, P.Scare, dir)
	local bin = StreetLife.punchBin(from, dir, P.Reach)
	if bin then
		sound(P.sound(bin.Material), who)
		puff(from + dir * 3)
	elseif who == player then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { player.Character :: Instance }
		params.RespectCanCollide = true
		local hit = workspace:Raycast(from, dir * P.Reach, params)
		local thing = hit and hit.Instance
		while thing and thing ~= workspace do
			-- (a person: never hit. A Punchable thing: the server's answer sounds)
			if thing:HasTag("Punchable") or thing:FindFirstChildOfClass("Humanoid") or thing.Name == "People" then
				return
			end
			thing = thing.Parent
		end
		if hit then
			sound(P.sound(hit.Material), who, 0.7)
			puff(hit.Position)
		end
	end
end

local function partOf(thing: Instance): BasePart?
	if thing:IsA("BasePart") then
		return thing
	end
	return if thing:IsA("Model") then thing.PrimaryPart or thing:FindFirstChildWhichIsA("BasePart", true) else nil
end

-- a thing that stands still gives a little and comes back (on this screen only)
local nudged: { [Instance]: boolean } = {}
local function nudge(thing: any, part: BasePart, dir: Vector3)
	local need = thing:GetAttribute("Need")
	if nudged[thing] or not part.Anchored or (need and (thing:GetAttribute("Hits") or 0) >= need) then
		return
	end
	nudged[thing] = true
	local home = thing:GetPivot()
	thing:PivotTo(home + dir * 0.22)
	local out = thing:GetPivot()
	task.delay(0.07, function()
		nudged[thing] = nil
		if thing.Parent and thing:GetPivot() == out then -- (else the server has opened it meanwhile)
			thing:PivotTo(home)
		end
	end)
end

-- the server says what `who` hit
local function landed(who: Player, what: Instance)
	local _, root = bodyOf(who)
	if not root then
		return
	end
	local dir = flatLook(root)
	if what:IsA("Player") then
		local _, his = bodyOf(what)
		if his then
			sound("PunchHit", who)
			puff(his.Position:Lerp(root.Position, 0.3) + Vector3.new(0, 0.8, 0))
		end
		return
	end
	local part = partOf(what)
	if part then
		sound(P.sound(part.Material), who)
		puff(root.Position + dir * 2.6 + Vector3.new(0, 0.6, 0))
		nudge(what, part, dir)
	end
end

---------------------------------------------------------------------
-- your own fist
---------------------------------------------------------------------
local nextAt, toldAt = 0, -1e9

-- turned to whoever he may hit, if somebody is there
local function face(root: BasePart)
	local look, best, bestD = flatLook(root), nil :: Vector3?, P.Range + 2
	for _, p in Players:GetPlayers() do
		if P.foes(player, p) then
			local _, r = bodyOf(p)
			local d = if r then r.Position - root.Position else nil
			local flat = if d then Vector3.new(d.X, 0, d.Z) else nil
			if d and flat and math.abs(d.Y) < P.Height and flat.Magnitude > 0.5 and flat.Magnitude < bestD and look:Dot(flat.Unit) > math.cos(math.rad(P.Face)) then
				best, bestD = flat, flat.Magnitude
			end
		end
	end
	if best then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + best)
	end
end

function Punch.go()
	local hum, root = bodyOf(player)
	local t = os.clock()
	if t < nextAt or not OnFoot.active or not hum or not root or hum.Health <= 0 or hum.SeatPart or hum.WalkSpeed <= 0 or root.Anchored then
		return
	end
	if player:GetAttribute("Gun") or RobCards.covered() or RobCards.isLock() then
		return
	end
	if HolyPlaces.at(root.Position) then
		if t - toldAt > 4 then
			toldAt = t
			UI.toast("Not near a holy place", Config.Theme.Warning)
		end
		return
	end
	nextAt = t + P.Gap
	face(root)
	remote:FireServer()
	move(player)
	task.delay(P.Contact, street, player)
end

---------------------------------------------------------------------
-- hit yourself: pushed back, on your feet, never over an edge
---------------------------------------------------------------------
local function pushed()
	local push = player:GetAttribute("Punched")
	local hum, root = bodyOf(player)
	if typeof(push) ~= "Vector3" or push.Magnitude < 0.1 or not hum or not root or hum.SeatPart then
		return
	end
	local dir, far = push.Unit, push.Magnitude
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character :: Instance }
	params.RespectCanCollide = true
	local states = { Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll }
	local was = {}
	for i, s in states do
		was[i] = hum:GetStateEnabled(s)
		hum:SetStateEnabled(s, false)
	end
	local at = Instance.new("Attachment")
	at.Parent = root
	local force = Instance.new("LinearVelocity")
	force.Attachment0 = at
	force.RelativeTo = Enum.ActuatorRelativeTo.World
	force.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	force.MaxAxesForce = Vector3.new(1, 0, 1) * root.AssemblyMass * 2500 -- (nothing up or down: he stays on the ground)
	force.VectorVelocity = Vector3.zero
	force.Parent = at
	local t = 0
	while t < P.PushTime and root.Parent and not hum.SeatPart do
		-- (floor under the next step, at most 4 studs lower)
		if not workspace:Raycast(root.Position + dir * 2.5, Vector3.new(0, -7, 0), params) then
			break
		end
		force.VectorVelocity = dir * (2 * far / P.PushTime * (1 - t / P.PushTime)) -- (fast, then slower: `far` studs in all)
		t += RunService.PreSimulation:Wait()
	end
	at:Destroy()
	for i, s in states do
		hum:SetStateEnabled(s, was[i])
	end
end

---------------------------------------------------------------------
-- the phone's main button while nothing is in the hand (its place: UI's buildFoot; with a gun out FIRE stands there)
---------------------------------------------------------------------
local function button()
	local pads = player.PlayerGui:WaitForChild("TouchDrive", 30)
	local spot: any = pads and pads:FindFirstChild("Holder", true)
	if not spot then
		return
	end
	local b: any = Pack.new("ImageButton", { Name = "PunchButton", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = spot })
	local face = UI.round and UI.round(b, "tile") -- (tools/round/test_punch.lua has no drawings)
	Pack.new("ImageLabel", { Name = "Icon", BackgroundTransparency = 1, Image = P.Art, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(42, 42), ZIndex = 2, Parent = b })
	Pack.text("PUNCH", 14, 4, { Name = "Word", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -11), Size = UDim2.new(1, 0, 0, 20), ZIndex = 2, Parent = b })
	-- (it hits as the finger comes down; the same finger, dragged on, turns the camera)
	local held: InputObject?, last: Vector2? = nil, nil
	b.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			held, last = input, nil
			if face then
				face.press(true)
			end
			Punch.go()
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if held and input == held then
			local p = Vector2.new(input.Position.X, input.Position.Y)
			if last then
				UI.turnCamera(p - last)
			end
			last = p
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if held and (input == held or (input.UserInputType == Enum.UserInputType.MouseButton1 and held.UserInputType == Enum.UserInputType.MouseButton1)) then
			held = nil
			if face then
				face.press(false)
			end
		end
	end)
	-- Studio hook, as the other buttons': attribute TestPress = a finger down
	if RunService:IsStudio() then
		b:GetAttributeChangedSignal("TestPress"):Connect(function()
			if b:GetAttribute("TestPress") then
				Punch.go()
			end
		end)
	end
	local function show() -- (a gun out: FIRE has that thumb)
		b.Visible = player:GetAttribute("Gun") == nil
	end
	player:GetAttributeChangedSignal("Gun"):Connect(show)
	show()
end

local function start()
	local r = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Punch", 30)
	if not r then
		return
	end
	remote = r :: UnreliableRemoteEvent
	remote.OnClientEvent:Connect(function(who: any, what: any)
		if typeof(who) ~= "Instance" or not who:IsA("Player") then
			return
		end
		if who ~= player then
			move(who)
			task.delay(P.Contact, street, who)
		end
		if typeof(what) == "Instance" then
			task.delay(math.max(0, (swungAt[who] or 0) + P.Contact - os.clock()), landed, who, what)
		end
	end)
	player:GetAttributeChangedSignal("Punched"):Connect(pushed)
	Players.PlayerRemoving:Connect(function(who)
		hand[who], swungAt[who] = nil, nil
	end)

	-- F: OnFoot asks here when there is no car to get in. A prompt that wants F has it (a penthouse's "Buy")
	local wantsF: { [Instance]: boolean } = {}
	ProximityPromptService.PromptShown:Connect(function(prompt)
		if prompt.KeyboardKeyCode == Enum.KeyCode.F then
			wantsF[prompt] = true
		end
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt)
		wantsF[prompt] = nil
	end)
	OnFoot.punch = function()
		if next(wantsF) == nil then
			Punch.go()
		end
	end
	-- (the right trigger is free on foot while no gun is out; X belongs to the prompts)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.ButtonR2 then
			Punch.go()
		end
	end)
	if UI.isTouch then
		task.spawn(button)
	end
end

function Punch.init()
	if Config.Punch then
		task.spawn(start) -- (a server that is still starting holds nothing else up)
	end
end

return Punch
