--[[
	PumpHand (client, 1 Jan 2027, owner: "almost everything needs animation"): somebody fills the car. While you drive there is no
	character, so a figure with your own look gets out on this machine: to the pump, the nozzle off its hook, to the car's filler, in,
	and back again. The time is the one the FUEL card always took: nothing waits for the figure, and a car that drives off ends it.
	  PumpHand.ready()                        the card opens: your look is asked for
	  PumpHand.start(who, car, seconds, electric, onIn) -> true when somebody will be seen; onIn = the nozzle is in (the sound)
	For other players' cars: attribute Doing = "fuel|..." (server/Care). Nothing runs while nobody fills.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any
local People = require(script.Parent:WaitForChild("WorkPeople")) :: any
local Poses = require(script.Parent:WaitForChild("Poses")) :: any

local PumpHand = {}

local player = Players.LocalPlayer
local F = Config.Fuel
local MOST = 2 -- other players' cars at the same time
local V3, CF = Vector3.new, CFrame.new
local looks: { [number]: any } = {}
local asked: { [number]: boolean } = {}
local shows: { [Model]: any } = {}
local link: RBXScriptConnection? = nil

-- an avatar's look, asked once (yields): hair, face and clothes, nothing big on the back
local function lookOf(id: number): any
	if asked[id] then -- (asked a moment ago and still on its way: a second and a half at most, then an ordinary person)
		local till = os.clock() + 1.5
		while asked[id] and looks[id] == nil and os.clock() < till do
			task.wait(0.05)
		end
		return looks[id]
	end
	asked[id] = true
	local ok, d = pcall(function()
		return Players:GetHumanoidDescriptionFromUserId(id)
	end)
	if ok and d then
		d.BackAccessory, d.ShouldersAccessory, d.FrontAccessory, d.WaistAccessory = "", "", "", ""
		looks[id] = d
	else
		asked[id] = nil -- (the next time it is asked again)
	end
	return looks[id]
end

function PumpHand.ready()
	task.spawn(lookOf, player.UserId)
end

local function piece(name: string, size: Vector3, color: Color3, to: BasePart, at: CFrame, parent: Instance): BasePart
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = name, size, color, Enum.Material.Metal
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, false, true
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = to, p, at
	w.Parent = p
	p.Parent = parent
	return p
end

-- the nozzle in his right hand (grip, spout along the arm) and the hose back to the pump
local function nozzle(s: any)
	local hand = s.p.model:FindFirstChild("RightHand")
	if not hand or s.hose then
		return
	end
	local dark = Color3.fromRGB(34, 36, 40)
	local grip = piece("PumpGrip", V3(0.28, 0.75, 0.42), if s.electric then Color3.fromRGB(34, 120, 92) else Color3.fromRGB(176, 40, 34), hand, CF(0, -0.35, -0.06) * CFrame.Angles(math.rad(42), 0, 0), s.p.model)
	piece("PumpSpout", V3(0.15, 0.6, 0.15), Color3.fromRGB(190, 194, 200), hand, CF(0, -0.35, -0.06) * CFrame.Angles(math.rad(42), 0, 0) * CF(0, -0.65, 0), s.p.model)
	local a = Instance.new("Attachment")
	a.Position = V3(0, 0.3, 0.15)
	a.Parent = grip
	local b = Instance.new("Attachment")
	b.Parent = workspace.Terrain
	b.WorldPosition = s.hook
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = b, a
	beam.Width0, beam.Width1, beam.Segments, beam.FaceCamera = 0.2, 0.2, 12, true
	beam.Color, beam.Transparency, beam.LightInfluence = ColorSequence.new(dark), NumberSequence.new(0), 1
	b.Axis, a.Axis = V3(0, -1, 0), V3(0, 1, 0)
	beam.CurveSize0, beam.CurveSize1 = 2.5, -1.5
	beam.Parent = grip
	s.hose, s.hoseEnd = beam, b
end
local function hang(s: any)
	for _, name in { "PumpGrip", "PumpSpout" } do
		local p = s.p and s.p.model:FindFirstChild(name)
		if p then
			p:Destroy()
		end
	end
	if s.hoseEnd then
		s.hoseEnd:Destroy()
	end
	s.hose, s.hoseEnd = nil, nil
end

local function stop(car: Model)
	local s = shows[car]
	shows[car] = nil
	if s then
		car:SetAttribute("DriverOut", nil)
		if not s.told and s.onIn then
			s.told = true
			s.onIn()
		end
		if s.p then
			hang(s)
			Poses.forget(s.body)
			People.drop(s.p)
		end
	end
	if next(shows) == nil and link then
		link:Disconnect()
		link = nil
	end
end

local function flat(v: Vector3): Vector3
	return V3(v.X, 0, v.Z)
end

-- the ground he walks on, and where he has to stand: beside the door, at the pump, at the filler
local function plan(car: Model, pump: Vector3): any
	local root = car.PrimaryPart :: BasePart
	local eye = car:GetAttribute("Eye")
	local e = if typeof(eye) == "Vector3" then eye else V3(-1, 1.4, 0)
	local half = ((car:GetAttribute("Length") :: number?) or 15) / 2
	local rel = root.CFrame:PointToObjectSpace(pump)
	local side = if rel.X >= 0 then 1 else -1 -- (filler and door on the pump's side: nobody walks round the car in 3 s)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { workspace:FindFirstChild("PlayerCars") :: any, workspace.CurrentCamera :: any }
	params.RespectCanCollide = true
	local hit = workspace:Raycast(root.Position + root.CFrame.RightVector * side * 4 + V3(0, 1, 0), V3(0, -9, 0), params)
	local ground = if hit then hit.Position.Y else root.Position.Y - ((car:GetAttribute("Height") :: number?) or 4.4) / 2
	local function at(x: number, z: number): Vector3
		local p = root.CFrame:PointToWorldSpace(V3(x, 0, z))
		return V3(p.X, ground, p.Z)
	end
	local fillZ = half * 0.55
	local filler = root.CFrame:PointToWorldSpace(V3(side * 2.7, math.clamp(e.Y - 1, 0, 1), fillZ))
	local stand = at(side * 4.7, fillZ)
	local toPump = flat(pump - stand)
	local near = if toPump.Magnitude > 2.2 then stand + toPump.Unit * (toPump.Magnitude - 2) else stand
	return {
		door = at(side * 4.1, e.Z + 0.6), ground = ground, filler = filler, stand = stand, pump = near,
		hook = V3(pump.X, ground + 3.4, pump.Z), body = root.Position,
	}
end

-- what he does, one after the other: { walk = place } or { act, at, seconds, when the hand is there }
local function steps(s: any): { any }
	local g = s.plan
	local out: { any } = {}
	table.insert(out, { wait = 0.3, act = "getout", at = g.body })
	table.insert(out, { walk = g.pump, see = g.hook })
	table.insert(out, { wait = 0.26, act = "press", at = g.hook, done = function()
		nozzle(s)
	end })
	table.insert(out, { walk = g.stand, see = g.filler, carry = true })
	table.insert(out, { fill = true, act = "fill", at = g.filler })
	table.insert(out, { walk = g.pump, see = g.hook, carry = true })
	table.insert(out, { wait = 0.26, act = "press", at = g.hook, done = function()
		hang(s)
	end })
	table.insert(out, { walk = g.door })
	table.insert(out, { wait = 0.5, act = "getin", at = g.body + flat(g.door - g.body) * 0.5 })
	return out
end

local function frame(dt: number)
	for car, s in shows do
		local root = car.PrimaryPart
		s.t += dt
		if not car.Parent or not root or (root.Position - s.plan.body).Magnitude > 2 or s.t > s.seconds + 7 then
			stop(car)
			continue
		end
		local p = s.p
		if not p then
			continue
		end
		if not s.told and s.onIn and s.t > math.min(1.9, s.seconds * 0.6) then -- (the sound never waits for a figure that is late)
			s.told = true
			s.onIn()
		end
		local st = s.list[s.i]
		if not st then
			stop(car)
			continue
		end
		if s.i ~= s.was then
			s.was, s.at = s.i, s.t
			if st.act then
				Poses.stop(s.body)
				Poses.play(s.body, st.act, st.at)
			end
			Poses.hold(s.body, if st.carry then "Pump" else nil)
			if st.walk then
				p.go(st.walk)
				if st.see then
					p.look(st.see)
				end
			end
			if st.fill and not s.told and s.onIn then
				s.told = true
				s.onIn()
			end
		end
		People.move(p, dt)
		s.body.speed = p.walk * (p.pace or 9)
		if st.walk then
			if flat(st.walk - p.at).Magnitude < 0.5 then
				s.i += 1
			end
		elseif st.fill then
			if s.t >= s.seconds then
				Poses.stop(s.body)
				s.i += 1
			end
		elseif s.t - s.at >= st.wait then
			if st.done then
				st.done()
			end
			s.i += 1
		end
	end
end

function PumpHand.start(who: Player, car: Model?, pump: Vector3?, seconds: number, electric: boolean, onIn: (() -> ())?): boolean
	local root = car and car.PrimaryPart
	local cam = workspace.CurrentCamera
	if not car or not root or not pump or shows[car] or not cam or not Poses.near(root.Position) then
		return false
	end
	if who ~= player then
		local n = 0
		for c in shows do
			n += if c:GetAttribute("Owner") == player.UserId then 0 else 1
		end
		if Poses.low or n >= MOST then
			return false
		end
	end
	local g = plan(car, pump)
	local s: any = { t = 0, i = 1, was = 0, at = 0, seconds = seconds, electric = electric, onIn = onIn, plan = g, hook = g.hook }
	shows[car] = s
	if not link then
		link = RunService.Heartbeat:Connect(frame)
	end
	task.spawn(function()
		local look = lookOf(who.UserId)
		if shows[car] ~= s or s.t > seconds * 0.5 then
			return
		end
		local from = g.door
		local p = People.new(who.UserId, CFrame.lookAt(from, from + flat(root.CFrame.LookVector)), look, true)
		if not p then
			return
		end
		if shows[car] ~= s then
			People.drop(p)
			return
		end
		-- (the whole way there takes at most a third of the time the card takes)
		local far = flat(g.pump - from).Magnitude + flat(g.stand - g.pump).Magnitude
		p.pace = math.clamp(far / (seconds * 0.3), 9, 20)
		s.p = p
		s.body = Poses.figure(p.model, p.up, who == player)
		s.list = steps(s)
		car:SetAttribute("DriverOut", true) -- (only here: client/DriverBody leaves the seat empty)
	end)
	return true
end

-- the pump nearest to the car
function PumpHand.pumpFor(car: Model): Vector3?
	local root = car.PrimaryPart
	local best, bestD = nil :: Vector3?, F.PumpRange + 8
	for _, st in F.Stations do
		for _, at in if car:GetAttribute("Electric") == true then st.chargers else st.pumps do
			local d = if root then (at - root.Position).Magnitude else math.huge
			if d < bestD then
				best, bestD = at, d
			end
		end
	end
	return best
end

function PumpHand.init()
	Poses.also.fuel = function(who: Player)
		local cars = workspace:FindFirstChild("PlayerCars")
		local car = cars and cars:FindFirstChild(who.Name)
		if car and car:IsA("Model") and car.PrimaryPart then
			local electric = car:GetAttribute("Electric") == true
			PumpHand.start(who, car, PumpHand.pumpFor(car), if electric then F.ChargeSeconds else F.FillSeconds, electric)
		end
	end
end

return PumpHand
