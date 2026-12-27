-- The parts of a car that move (27 Dec 2026): active wings and air brakes, pop-up lamps, wipers, and in front of the driver the
-- paddles, stalks, pedals, gear lever and handbrake. Only the parts move: the driver's block hands stay on the wheel.
-- The pieces come cut from the car's own model (tools/cars/CutMoves.luau); each knows what it is and where its hinge sits by its
-- attributes Move, MovePivot, MoveAxes. How far it goes stands in CarMovesData, one row a part; when it goes in MoveState.
-- A car whose pieces aren't cut has nothing here and stays as it was.
-- Cost: your own car sets a joint only when its value changes; other cars only their wing (within NEAR studs) and pop-up lamps
-- (within POP), looked at four times a second; with nobody in a car nothing runs but that look.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars")) :: any
local Config = require(Shared:WaitForChild("Config")) :: any
local Data = require(script.Parent:WaitForChild("CarMovesData")) :: any
local Frame = require(script.Parent:WaitForChild("Frame")) :: any
local LampLife = require(script.Parent:WaitForChild("LampLife")) :: any
local MoveState = require(script.Parent:WaitForChild("MoveState")) :: any

local CarMoves = {}
-- the glass picture without wiper arcs, and one wiper's arc (tools/moves/arc_art.py). 0 = not there yet: the old picture stays
CarMoves.IMAGES = { Film = "rbxassetid://109247390303017", Arc = "rbxassetid://107530853454775" }
local NEAR = 80 -- studs: other cars' wings
local POP = 400 -- pop-up lamps: a car with its lamps on under a shut lid would be dark at night (two models have them)

type Piece = { part: BasePart, h: CFrame, motor: Motor6D?, steer: any?, base: CFrame? }
type Group = { row: any, list: { Piece }, at: { number } }
type Rig = { model: Model, root: BasePart, skin: Instance, groups: { [string]: Group }, val: { [string]: number }, wing: string, from: any, k: number, time: number, wipe: any, gear: string?, steer: any? }
local rigs: { [Model]: Rig } = setmetatable({}, { __mode = "k" }) :: any

local function rigOf(model: Model, steer: { any }?): Rig?
	local root, skin = model.PrimaryPart, model:FindFirstChild("Skin")
	if not root or not skin then
		return nil
	end
	local r = rigs[model]
	if r and r.skin == skin and (not steer or r.steer == steer) then
		return r
	end
	local id = model:GetAttribute("CarId") :: string?
	local rows = id and Data[Cars.modelOf(id)]
	if not rows then
		return nil
	end
	local known = r ~= nil and r.skin == skin -- (you sat down again: only the pieces on the wheel are new)
	local rig: Rig = if known then r :: Rig else { model = model, root = root, skin = skin, groups = {}, val = {}, wing = "rest", from = {}, k = 1, time = 1, wipe = { p = 0 }, gear = nil }
	rig.steer = steer
	if known then
		for what, g in rig.groups do
			if g.list[1].steer then
				rig.groups[what] = nil
				rig.val[what] = nil
			end
		end
	end
	local function add(d: BasePart, ls: any?)
		local what = d:GetAttribute("Move") :: string?
		local row = what and rows[what]
		local piv, axes = d:GetAttribute("MovePivot"), d:GetAttribute("MoveAxes")
		if not row or typeof(piv) ~= "Vector3" or typeof(axes) ~= "CFrame" then
			return
		end
		local g = rig.groups[what :: string]
		if not g then
			g = { row = row, list = {}, at = { 0, 0, 0 } }
			rig.groups[what :: string] = g
		end
		table.insert(g.list, { part = d, h = CFrame.new(piv * d.Size) * axes, steer = ls, base = if ls then ls.offset else nil })
	end
	for _, d in if known then {} else skin:GetChildren() do
		if d:IsA("BasePart") and d:GetAttribute("Move") and not d:GetAttribute("SteerOffset") then
			add(d)
		end
	end
	for _, ls in steer or {} do
		add(ls.part, ls) -- (the paddles that turn with the wheel: Driving poses those, here only their place on it changes)
	end
	rigs[model] = rig
	return rig
end

-- the piece's pose, from its place at rest, in the car's directions at the hinge
local function pose(r: Rig, g: Group, cf: CFrame)
	for _, e in g.list do
		if e.steer then
			e.steer.offset = (e.base :: CFrame) * e.h * cf * e.h:Inverse()
			continue
		end
		local m = e.motor
		if not m or not m.Parent then
			-- the first time it moves: a joint in place of the weld the skin gave it
			local rel = r.root.CFrame:ToObjectSpace(e.part.CFrame)
			for _, w in e.part:GetChildren() do
				if w:IsA("WeldConstraint") or w:IsA("Weld") then
					w:Destroy()
				end
			end
			m = Instance.new("Motor6D")
			m.Name = "Move"
			m.Part0, m.Part1 = r.root, e.part
			m.C0, m.C1 = rel * e.h, e.h
			m.Parent = e.part
			e.motor = m
		end
		(m :: Motor6D).Transform = cf
	end
end

-- a value on its way (a second for the whole way = time); true while it moves
local function go(r: Rig, key: string, want: number, dt: number, time: number): (number, boolean)
	local was = r.val[key] or 0
	local new = MoveState.toward(was, want, dt / time)
	r.val[key] = new
	return new, new ~= was
end
local function turn(axis: any, deg: number): CFrame
	return CFrame.fromAxisAngle(Vector3.new(axis[1], axis[2], axis[3]), math.rad(deg))
end
local function soft(k: number): number
	return k * k * (3 - 2 * k)
end

local function wings(r: Rig, kmh: number, brake: number, dt: number, mine: boolean)
	local g = r.groups.Wing
	if not g then
		return
	end
	local want = MoveState.wing(g.row.at, r.wing, kmh, brake)
	if want ~= r.wing then
		if mine then -- (the air brake is up in 0.4 s: its motor runs faster)
			LampLife.sound(if want == "rest" then "WingDown" else "WingUp", 0.35, if want == "brake" then 1.4 else 1)
		end
		r.wing, r.k, r.time = want, 0, MoveState.WING_TIME[want]
		for _, name in { "Wing", "WingStrut" } do
			local w = r.groups[name]
			r.from[name] = if w then table.clone(w.at) else nil
		end
	end
	if r.k >= 1 then
		return
	end
	r.k = math.min(1, r.k + dt / r.time)
	local e = soft(r.k)
	for _, name in { "Wing", "WingStrut" } do
		local w = r.groups[name]
		if w then
			local to, from = w.row.pose[r.wing] or { 0, 0, 0 }, r.from[name] or { 0, 0, 0 }
			for i = 1, 3 do
				w.at[i] = from[i] + (to[i] - from[i]) * e
			end
			pose(r, w, CFrame.new(0, w.at[2], w.at[3]) * CFrame.Angles(math.rad(w.at[1]), 0, 0))
		end
	end
end

local function pops(r: Rig, lit: boolean, dt: number, mine: boolean)
	if r.groups.PopL then
		local want, was = if lit then 1 else 0, r.val.popWant
		if was and was ~= want then -- (not when a car with its lamps up is first seen)
			LampLife.sound("LampPop", if mine then 0.4 else 0.25, if lit then 1 else 0.94, if mine then nil else r.root)
		end
		r.val.popWant = want
	end
	for _, name in { "PopL", "PopR" } do
		local g = r.groups[name]
		if g then
			local k, moved = go(r, name, if lit then 1 else 0, dt, 0.9)
			if moved then
				pose(r, g, CFrame.Angles(math.rad(g.row.deg * soft(k)), 0, 0))
			end
			LampLife.raised[r.model] = k -- (its lamps light when it is nearly up)
		end
	end
end

local function wipers(r: Rig, wet: number, dt: number, inside: boolean?)
	if not r.groups.Wiper1 or (r.wipe.p == 0 and wet <= 0.04) then
		return
	end
	local was = r.wipe.f or 0
	local f, stroke = MoveState.wiper(r.wipe, wet, dt)
	if stroke and inside then
		LampLife.sound("WiperSweep", 0.22, 1)
	end
	if f ~= was then
		r.wipe.f = f
		for _, name in { "Wiper1", "Wiper2" } do
			local g = r.groups[name]
			if g then
				pose(r, g, turn(g.row.axis, g.row.sweep * f) * turn(g.row.rockAxis, MoveState.read(g.row.rock, f)))
			end
		end
	end
end

local paddleUntil = { PaddleL = 0, PaddleR = 0 }
local function controls(r: Rig, s: any, dt: number)
	local G = r.groups
	local now = os.clock()
	local function one(name: string, want: number, time: number, how: (any, number) -> CFrame)
		local g = G[name]
		if g then
			local k, moved = go(r, name, want, dt, time)
			if moved then
				pose(r, g, how(g.row, k))
			end
		end
	end
	local function hinge(row: any, k: number): CFrame
		return CFrame.Angles(math.rad(row.deg * k), 0, 0)
	end
	one("PedalGas", math.clamp(s.throttleIn or 0, 0, 1), 0.12, hinge)
	one("PedalBrake", math.clamp(s.brakeIn or 0, 0, 1), 0.12, hinge)
	one("PedalClutch", if s.clutch or (s.shiftT or 0) > 0 then 1 else 0, 0.1, hinge)
	if G.Handbrake then
		local want = if s.parkBrake then 1 else 0
		local was = r.val.Handbrake or 0
		if want ~= r.val.hand then
			if r.val.hand then
				LampLife.sound(if want == 1 then "HandbrakeUp" else "HandbrakeDown", 0.4, 1)
			end
			r.val.hand = want
		end
		if was ~= want then
			one("Handbrake", want, 0.22, hinge)
		end
	end
	-- a gear up pulls the right paddle, a gear down the left one (only when the driver shifts by hand, as in a real car)
	local gear = s.gear
	if gear ~= r.gear then
		local a, b = tonumber(r.gear) or 0, tonumber(gear) or (if gear == "R" then -1 else 0)
		if r.gear and s.manual and G.PaddleR then
			local side = if b > a then "PaddleR" else "PaddleL"
			paddleUntil[side] = now + 0.14
			LampLife.sound("PaddleClick", 0.3, if b > a then 1.03 else 0.97)
		end
		r.gear = gear
	end
	for _, side in { "PaddleL", "PaddleR" } do
		one(side, if now < paddleUntil[side] then 1 else 0, 0.06, function(row, k)
			return turn(row.axis, row.deg * k)
		end)
	end
	local lever = G.Lever
	if lever then
		local side, way
		if lever.row.drv == "shift" then
			side, way = MoveState.gate(gear)
		else
			-- (P is where the model has it: R, N and D lie one after the other towards you)
			side, way = 0, if not s.engineOn or s.parkBrake then 0 elseif gear == "R" then -0.35 elseif gear == "N" then -0.6 else -0.9
		end
		local place = side * 10 + way -- (an automatic's lever stays in D while the gears change: no sound then)
		if r.val.leverPlace and r.val.leverPlace ~= place then
			LampLife.sound("LeverShift", 0.3, 1)
		end
		r.val.leverPlace = place
		local a, m1 = go(r, "leverSide", side, dt, 0.09)
		local b, m2 = go(r, "leverWay", way, dt, 0.09)
		if m1 or m2 then
			pose(r, lever, CFrame.Angles(math.rad(-8 * b), 0, math.rad(-6 * a)))
		end
	end
	local st = G.StalkTurn
	if st then
		local a, m1 = go(r, "stalk", if s.blinker == "R" then 1 elseif s.blinker == "L" then -1 else 0, dt, 0.09)
		local b, m2 = go(r, "stalkBeam", if s.beam == "high" then -1 else 0, dt, 0.09)
		if m1 or m2 then
			pose(r, st, turn(st.row.axis, 6 * a) * turn(st.row.axis2, 4 * b))
		end
	end
	one("StalkWipe", if (r.val.wet or 0) > 0.04 then 1 else 0, 0.1, function(row, k)
		return turn(row.axis, 5 * k)
	end)
end

local function kmhOf(root: BasePart): number
	return Config.spsToMph(root.AssemblyLinearVelocity.Magnitude) * 1.609
end

local mine: Model? = nil
local mineAt = 0

local function drive(s: any, dt: number, wet: number, inside: boolean?)
	LampLife.brake(s.model, s.tailBrake == true)
	local r = rigOf(s.model, s.localSteer)
	if not r then
		return
	end
	if s.inTunnel then
		wet = 0
	end
	r.val.wet = wet
	wings(r, kmhOf(r.root), s.brakeIn or 0, dt, true)
	pops(r, s.beam == "low" or s.beam == "high", dt, true)
	wipers(r, wet, dt, inside)
	controls(r, s, dt)
end

-- every frame from Driving.render: the car you drive. wet = Driving.wet, inside = the camera sits in the driver's seat (the wipers
-- are heard only there). A fault here is said once and never stops the car
local broken: Model? = nil
function CarMoves.drive(s: any, dt: number, wet: number?, inside: boolean?)
	mine, mineAt = s.model, os.clock()
	if broken ~= s.model then
		local ok, why = pcall(drive, s, dt, wet or 0, inside)
		if not ok then
			broken = s.model
			warn("[CarMoves] " .. tostring(why))
		end
	end
end

-- everybody else's car, and yours when you are out of it
local acc, near = 0, {} :: { Rig }
local function others(dt: number)
	local own = if os.clock() - mineAt < 0.3 then mine else nil
	acc += dt
	if acc >= 0.25 then
		acc = 0
		table.clear(near)
		local folder, cam = workspace:FindFirstChild("PlayerCars"), workspace.CurrentCamera
		if folder and cam then
			for _, model in folder:GetChildren() do
				local root = if model:IsA("Model") and model ~= own then model.PrimaryPart else nil
				local far = if root then (root.Position - cam.CFrame.Position).Magnitude else math.huge
				if far < POP then
					local r = rigOf(model)
					if r and (r.groups.Wing and far < NEAR or r.groups.PopL) then
						table.insert(near, r)
					end
				end
			end
		end
	end
	for _, r in near do
		if r.model ~= own and r.skin.Parent then
			wings(r, kmhOf(r.root), if r.model:GetAttribute("Brake") then 1 else 0, dt, false)
			local beam = r.model:GetAttribute("Beam")
			pops(r, beam == "low" or beam == "high", dt, false)
		end
	end
end
Frame.Connect(others)

---------------------------------------------------------------------
-- the wiper arcs on the glass picture (GlassFilm): where this car's own wipers turn, as wide as its own blades
---------------------------------------------------------------------
function CarMoves.film(car: Model, plate: BasePart, gui: SurfaceGui, picture: ImageLabel)
	if CarMoves.IMAGES.Film == "rbxassetid://0" or CarMoves.IMAGES.Arc == "rbxassetid://0" then
		return
	end
	local r = rigOf(car)
	if not r or not r.groups.Wiper1 then
		return
	end
	local px = 1024 / plate.Size.X
	gui.CanvasSize = Vector2.new(1024, math.floor(plate.Size.Y * px + 0.5))
	picture.Image = CarMoves.IMAGES.Film
	local at = r.root.CFrame:ToObjectSpace(plate.CFrame)
	for _, name in { "Wiper1", "Wiper2" } do
		local g = r.groups[name]
		local e = g and g.list[1]
		if not e then
			continue
		end
		local row = g.row
		local h = r.root.CFrame:ToObjectSpace(e.part.CFrame) * e.h -- the hinge from the car's root, in the car's directions
		if e.motor then
			h = e.motor.C0
		end
		local tip = Vector3.new(row.tip[1], row.tip[2], row.tip[3]) -- (the end of the blade, from its hinge)
		local a = at:PointToObjectSpace(h.Position)
		local b = at:PointToObjectSpace(h:PointToWorldSpace(tip))
		local deg = math.deg(math.atan2(b.Y - a.Y, b.X - a.X))
		local reach = math.sqrt((b.X - a.X) ^ 2 + (b.Y - a.Y) ^ 2)
		local i = Instance.new("ImageLabel")
		i.Name = "WiperArc"
		i.BackgroundTransparency = 1
		i.AnchorPoint = Vector2.new(0.5, 0.5)
		i.Position = UDim2.fromOffset(512 + a.X * px, gui.CanvasSize.Y / 2 - a.Y * px)
		i.Size = UDim2.fromOffset(2 * reach * px, 2 * reach * px)
		i.Image = CarMoves.IMAGES.Arc
		i.ImageTransparency = picture.ImageTransparency
		-- (drawn for a blade that lies to the right and turns up to the left; the other way round it is mirrored)
		if row.sweep < 0 then
			i.Rotation = -deg
		else
			i.ImageRectSize, i.ImageRectOffset = Vector2.new(-512, 512), Vector2.new(512, 0) -- (the picture is 512 wide)
			i.Rotation = 180 - deg
		end
		i:AddTag("GlassFilm")
		i.Parent = gui
	end
end

return CarMoves
