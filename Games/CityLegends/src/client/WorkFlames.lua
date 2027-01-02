--!strict
--[[
	WorkFlames (client, 1 Jan 2027): the burning stall, bin or cable of the firefighter's job and the jet from his hose: pictures
	and sound only, server/WorkFire decides. One emitter a flame, one for the smoke, one lamp, one for the jet. It asks where
	he aims from the middle of the screen: where that line meets the fire's own height.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any
local Pads = require(script.Parent:WaitForChild("WorkPads2")) :: any
local Poses = require(script.Parent:WaitForChild("Poses")) :: any -- (1 Jan 2027) what the body does

local Flames = { pos = nil :: Vector3? } -- (pos: the one drawn here, client/CityFires leaves it alone)
local player = Players.LocalPlayer
local new = Pack.new
type Flame = { fire: ParticleEmitter, hp: number }
local box: BasePart? = nil
local key: Vector3? = nil
local list: { Flame } = {}
local lamp: PointLight? = nil
local smoke: ParticleEmitter? = nil
local roar: Sound? = nil
local jetPart: BasePart? = nil
local jet: ParticleEmitter? = nil
local hiss: Sound? = nil
local aim: any = nil
local gas: BasePart? = nil
local hose: { Instance } = {}
local sendAt, flareAt, lastHp = 0, 0, {} :: { number }

-- (2 Jan 2027, set by eye in the daylight: thick, orange, tall; at LightEmission 0.9 the sun washed them out)
local function seq(list: { { number } }): NumberSequence
	local k = {}
	for i, p in list do
		k[i] = NumberSequenceKeypoint.new(p[1], p[2])
	end
	return NumberSequence.new(k)
end
Flames.HOT = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 196, 70)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 120, 24)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 40, 10)),
})
Flames.THIN = seq({ { 0, 1 }, { 0.08, 0.05 }, { 0.6, 0.25 }, { 1, 1 } })
Flames.TALL = seq({ { 0, 0.2 }, { 0.5, 0.9 }, { 1, 1.4 } })
function Flames.size(k: number): NumberSequence
	return seq({ { 0, 3.6 * k }, { 0.35, 3 * k }, { 1, 0.5 * k } })
end

local function emitter(at: Attachment, picture: string, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/" .. picture
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = at
	return e
end

local function part(name: string, at: CFrame): BasePart
	local p = Instance.new("Part")
	p.Name, p.Transparency, p.Size, p.CFrame = name, 1, Vector3.new(0.2, 0.2, 0.2), at
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = workspace
	return p
end

local function dry()
	if jetPart then
		jetPart:Destroy()
	end
	if hiss then
		Pad.stop(hiss)
	end
	jetPart, jet, hiss = nil, nil, nil
end

-- the hose: from the van to his hands, as long as he has the water (a beam that hangs to the ground)
local function hoseAway()
	for _, x in hose do
		x:Destroy()
	end
	table.clear(hose)
end
local function hoseTo(r: BasePart)
	if #hose > 0 then
		return
	end
	local car: Model? = nil
	local cars = workspace:FindFirstChild("PlayerCars")
	for _, m in if cars then cars:GetChildren() else {} do
		if m:IsA("Model") and m:GetAttribute("Owner") == player.UserId and m:GetAttribute("JobCar") == "fire" then
			car = m
		end
	end
	local from = car and car.PrimaryPart
	if not from or (from.Position - r.Position).Magnitude > 120 then
		return
	end
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.CFrame, b.CFrame = CFrame.new(0, 0.2, from.Size.Z / 2) * CFrame.Angles(0, 0, math.rad(-90)), CFrame.new(0.9, -0.3, 0.6) * CFrame.Angles(0, 0, math.rad(-90))
	a.Parent, b.Parent = from, r
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a, b
	beam.Width0, beam.Width1, beam.FaceCamera, beam.Segments = 0.3, 0.3, true, 24
	beam.CurveSize0, beam.CurveSize1 = 4, -4
	beam.Color, beam.LightInfluence, beam.Transparency = ColorSequence.new(Color3.fromRGB(196, 168, 112)), 1, NumberSequence.new(0)
	beam.Parent = r
	hose = { beam, a, b }
end

-- the gas bottle went off: a flash, smoke, no harm to anybody
function Flames.bang()
	local g = gas
	gas = nil
	if g then
		local e = Instance.new("Explosion")
		e.Position, e.BlastPressure, e.BlastRadius, e.DestroyJointRadiusPercent, e.ExplosionType = g.Position, 0, 6, 0, Enum.ExplosionType.NoCraters
		e.Parent = workspace
		g:Destroy()
	end
	Pad.hit("WorkGasBang", 1)
end

function Flames.clear()
	Flames.pos = nil
	dry()
	if roar then
		Pad.stop(roar)
	end
	if box then
		box:Destroy()
	end
	if aim then
		aim:Destroy()
	end
	hoseAway()
	if gas then
		gas:Destroy()
		gas = nil
	end
	box, key, lamp, smoke, roar, aim = nil, nil, nil, nil, nil, nil
	table.clear(list)
	table.clear(lastHp)
end

local BLUE = ColorSequence.new(Color3.fromRGB(150, 205, 255), Color3.fromRGB(40, 110, 255))
local function light(places: { Vector3 }, what: string, big: boolean?)
	local p = part("WorkFire", CFrame.new(places[1]))
	box = p
	for i, at in places do
		local a = Instance.new("Attachment")
		a.Parent = p
		a.WorldPosition = at + Vector3.new(0, 0.3, 0)
		local cable = what == "cable"
		list[i] = { hp = 1, fire = emitter(a, "fire_main.dds", {
			Color = if big then (if i % 2 == 1 then Flames.HOT else BLUE) elseif cable then ColorSequence.new(Color3.fromRGB(160, 210, 255), Color3.fromRGB(255, 140, 40)) else Flames.HOT,
			LightEmission = 0.45, LightInfluence = 0, Brightness = 2.2, Rate = 34, Lifetime = NumberRange.new(0.45, 0.8), Speed = NumberRange.new(6, 11),
			SpreadAngle = Vector2.new(14, 14), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60), Size = Flames.size(1), Squash = Flames.TALL, Transparency = Flames.THIN,
		}) }
	end
	local top = Instance.new("Attachment")
	top.Position = Vector3.new(0, 4, 0)
	top.Parent = p
	smoke = emitter(top, "smoke_main.dds", {
		Color = ColorSequence.new(Color3.fromRGB(56, 54, 52)), LightEmission = 0, Rate = 7, Lifetime = NumberRange.new(2.5, 4), Speed = NumberRange.new(5, 8),
		SpreadAngle = Vector2.new(12, 12), Size = NumberSequence.new(3, 10), Rotation = NumberRange.new(0, 360),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.6), NumberSequenceKeypoint.new(1, 1) }),
	})
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = Color3.fromRGB(255, 150, 70), 34, 3, false
	l.Parent = top
	lamp = l
	roar = Pad.loop("WorkFire", 0.9, p)
end

-- (drive: it burns already, you see it from the road)
local function around(pos: Vector3): { Vector3 }
	local at = { pos }
	for i = 1, Data.fire.Flames - 1 do
		local a = i * 2 * math.pi / (Data.fire.Flames - 1)
		table.insert(at, pos + Vector3.new(math.cos(a), 0, math.sin(a)) * Data.fire.Ring * (if i % 2 == 0 then 0.7 else 1))
	end
	return at
end

function Flames.show(v: any)
	if v.phase ~= "drive" and v.phase ~= "fight" then
		if box then -- (out: the last smoke goes up)
			for _, f in list do
				f.fire.Enabled = false
			end
			local b = box
			box = nil
			if roar then
				Pad.stop(roar)
				roar = nil
			end
			task.delay(2.5, b.Destroy, b)
		end
		Flames.clear()
		return
	end
	local at = if v.phase == "fight" then v.at else v.far or around(v.pos)
	local k = at[2]
	if key ~= k then
		Flames.clear()
		key = k
		light(at, v.what, v.big)
		Flames.pos = v.pos
	end
	if v.gas and not gas then
		local src = if v.gas then Pad.kitPart("Bottle") else nil
		if src then
			local p = src:Clone()
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
			p.CFrame = CFrame.new(v.gas + Vector3.new(0, p.Size.Y / 2, 0))
			p.Parent = workspace
			gas = p
		end
	end
	if v.tool ~= "water" then
		hoseAway()
	end
end

-- five times a second from the server
function Flames.hear(m: any)
	local sum = 0
	for i, hp in m.hp do
		local f = list[i]
		if f then
			f.hp = hp / 100
			f.fire.Rate = if hp > 0 then 12 + 22 * f.hp else 0
			f.fire.Size = Flames.size(0.3 + 0.7 * f.hp)
			if hp <= 0 and (lastHp[i] or 1) > 0 then
				Pad.hit("WorkEmpty", 0.7)
			end
			lastHp[i] = hp
		end
		sum += math.min(hp, 100) / 100
	end
	local k = sum / math.max(1, #m.hp)
	if lamp then
		lamp.Brightness = 0.25 + 1.3 * k
	end
	if roar then
		roar.Volume = 0.2 + 0.8 * k
	end
	if gas and m.heat then -- (blue, then glowing red)
		gas.Color = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 90, 60), m.heat / 100)
		gas.Material = if m.heat > 55 and os.clock() % 0.5 < 0.25 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	if m.wrong and os.clock() > flareAt then
		flareAt = os.clock() + 0.5
		Pad.hit("WorkFlare", 1)
	end
	Pads.flames(m)
end

-- where the middle of the screen meets the fire's height (or a place 30 studs along)
local function target(view: any, foot: number): Vector3 -- (foot = the ground under him, until there is a fire)
	local cam = workspace.CurrentCamera.CFrame
	local y = (if view.phase == "fight" then view.pos.Y else foot) + 1.2
	local d = cam.LookVector
	if d.Y < -0.03 then
		local t = (y - cam.Position.Y) / d.Y
		if t > 2 and t < 90 then
			return cam.Position + d * t
		end
	end
	return cam.Position + d * 40
end

function Flames.step(_dt: number, view: any, spray: (Vector3?) -> ())
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not view or not r or not view.tool then
		dry()
		if aim then
			aim.Visible = false
		end
		return
	end
	if not aim then
		local hud = UI.screen():FindFirstChild("HUD")
		if hud then -- (a small cross of four short strokes, in the middle)
			aim = new("Frame", { Name = "WorkAim", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(30, 30), Parent = hud })
			for i = 0, 3 do
				local flat = i % 2 == 0
				local s = new("Frame", { BackgroundColor3 = Pack.WHITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(if flat then i / 2 else 0.5, if flat then 0.5 else (i - 1) / 2), Size = UDim2.fromOffset(if flat then 9 else 3, if flat then 3 else 9), Parent = aim })
				new("UIStroke", { Color = Pack.INK, Thickness = 1, Parent = s })
			end
		end
	elseif not aim.Visible then
		aim.Visible = true
	end
	if view.tool == "water" then
		hoseTo(r)
	end
	local goal = target(view, r.Position.Y - 3)
	Poses.aim(player, goal)
	if not Pads.hose then
		dry()
		return
	end
	local from = r.Position + Vector3.new(0, 1.5, 0)
	local dir = (goal - from).Unit
	if os.clock() > sendAt and view.phase == "fight" then
		sendAt = os.clock() + 0.2
		spray(dir)
	end
	if not jet then
		local p = part("WorkJet", CFrame.new(from))
		local a = Instance.new("Attachment")
		a.Parent = p
		local water = view.tool == "water"
		jet = emitter(a, if water then "sparkles_main.dds" else "smoke_main.dds", {
			EmissionDirection = Enum.NormalId.Front, Rate = if water then 90 else 50, Lifetime = NumberRange.new(0.45, 0.6), Speed = NumberRange.new(58, 66), SpreadAngle = Vector2.new(2.5, 2.5),
			Color = ColorSequence.new(if water then Color3.fromRGB(196, 226, 250) else Color3.fromRGB(240, 238, 228)), LightEmission = if water then 0.25 else 0, LightInfluence = 1,
			Size = NumberSequence.new(if water then 0.5 else 0.7, if water then 1.5 else 4), Acceleration = Vector3.new(0, -14, 0),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.8, 0.5), NumberSequenceKeypoint.new(1, 1) }),
		})
		jetPart = p
		hiss = Pad.loop(if water then "WorkHose" else "WorkPowder", 0.8, p)
	end
	if jetPart then
		local tip = Poses.tip(player) or from + dir * 2.4 -- (out of the nozzle in his hands)
		jetPart.CFrame = CFrame.lookAt(tip, tip + dir * 10)
	end
end

return Flames
