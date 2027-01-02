--[[
	PhotoMode: the cinematic mode (owner, 2 Jan 2027: "make our cinematic mode like that", two car clips; studied in
	build/swarm36/cine/STUDY.md). O, Menu > More > Cinematic, or a phone's ••• menu. Only on your own screen.
	  * SHOTS: the camera goes round your car by itself and cuts every few seconds (client/FilmShots), or on NEXT SHOT; you keep driving.
	    A phone keeps its arrows, GAS and BRAKE: they fade out of the picture and still work where they were.
	  * FREE CAMERA: one finger (or the mouse) looks round, two fingers (or the wheel) zoom, two fingers moved together (or the right
	    mouse button) slide the view along the car; PHONE CAM: the picture turns with the phone in your hands.
	  * LOOK: the time, the lens, the tilt, the blur, black bars.
	The buttons go away after a few seconds and come back at a touch. Keys: N next, B free camera, O leave; gamepad: d-pad and B.

	One way out: PhotoMode.close(). It may run at any time, twice too, and every part of it runs whatever the others do. Which
	screens are hidden is FilmHide's business alone; the driving camera is asked for through Driving.filmCamera, never cameraHold.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Lighting = game:GetService("Lighting")

local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local CarLamps = require(script.Parent:WaitForChild("CarLamps")) :: any
local DayCycle = require(script.Parent:WaitForChild("DayCycle"))
local LookFx = require(script.Parent:WaitForChild("LookFx"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Traffic = require(script.Parent:WaitForChild("Traffic"))
local Windows = require(script.Parent:WaitForChild("Windows"))
local FilmHide = require(script.Parent:WaitForChild("FilmHide"))
local Shots = require(script.Parent:WaitForChild("FilmShots"))
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local PhotoMode = {}

local TIMES = { "Morning", "Noon", "Evening", "Night" }
local LENSES = { 20, 30, 45, 65, 85 }
local SHOW = 4 -- seconds the buttons stay after the last touch
local GAP = 1.2 -- studs between the camera and a wall
local KEYS = "FilmKeys"
local TILT = 200 -- degrees each way (owner, 2 Jan 2027: a wheel to turn the picture, "up to 200 degrees")
local WHEEL = "rbxassetid://78246443056576" -- ui_tilt_wheel.png: a lens ring, a mark every 10 degrees, orange at level

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Studio = RunService:IsStudio()
local new = Pack.new

local open = false
local opening = false -- (waiting for the menu to be gone)
local closedAt = 0
local F: any = nil -- everything of the film that runs now

local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include
ground.IgnoreWater = true
local wall = RaycastParams.new()
wall.FilterType = Enum.RaycastFilterType.Exclude
wall.RespectCanCollide = true
wall.IgnoreWater = true

---------------------------------------------------------------------
-- What is filmed
---------------------------------------------------------------------
-- the middle part, and the car it belongs to (nil = on foot)
local function subject(): (BasePart?, Model?)
	local root = Driving.getRoot()
	if root and root.Parent then
		return root, Driving.getModel()
	end
	local c = player.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if not c or not hum or hum.Health <= 0 then
		return nil, nil
	end
	local seat = hum.SeatPart -- (in somebody else's car: that car)
	local ride = if seat and seat.Name:match("^RideSeat") then seat.Parent else nil
	if ride and ride:IsA("Model") and ride.PrimaryPart then
		return ride.PrimaryPart, ride
	end
	return c:FindFirstChild("HumanoidRootPart") :: BasePart?, nil
end

-- another screen has the view: no film now
local function busy(): boolean
	return UI.modalOpen or UI.overlayOpen or Pack.isUp() or UI.startMenu or UI.isGarageOpen() or UI.loadingVisible()
		or Driving.menuHold or Driving.loadHold or Driving.cameraHold or Driving.workshopOpen or UI.screen():FindFirstChild("HandGame") ~= nil
end

-- how far the body you see reaches (looked at once per car)
local function measure(model: Model?, root: BasePart): any
	if not model then
		return table.clone(Shots.PERSON), -3
	end
	local nose, rear, half, top, floor = 0, 0, 0, 0, 0
	local base = root.CFrame
	for _, d in (model:FindFirstChild("Skin") or model):GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local cf, h = base:ToObjectSpace(d.CFrame), d.Size / 2
			local x = math.abs(cf.RightVector.X) * h.X + math.abs(cf.UpVector.X) * h.Y + math.abs(cf.LookVector.X) * h.Z
			local y = math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z
			local z = math.abs(cf.RightVector.Z) * h.X + math.abs(cf.UpVector.Z) * h.Y + math.abs(cf.LookVector.Z) * h.Z
			nose, rear = math.max(nose, z - cf.Z), math.max(rear, z + cf.Z)
			half = math.max(half, math.abs(cf.X) + x)
			top, floor = math.max(top, cf.Y + y), math.min(floor, cf.Y - y)
		end
	end
	floor = math.clamp(floor, -4, -0.8)
	return { nose = math.clamp(nose, 5, 14), rear = math.clamp(rear, 5, 14), half = math.clamp(half, 2, 5), top = math.clamp(top - floor, 3, 10), car = true }, floor
end

---------------------------------------------------------------------
-- The camera
---------------------------------------------------------------------
local function world(v: Vector3): Vector3
	local right = F.fwd:Cross(Vector3.yAxis)
	right = if right.Magnitude > 1e-3 then right.Unit else Vector3.xAxis
	return F.base + right * v.X + Vector3.yAxis * v.Y + F.fwd * v.Z
end

-- is this place inside a traffic car? (they move by themselves, a ray from your car can miss them)
local function inTraffic(at: Vector3): boolean
	for _, npc in Traffic.near(at, 14) do
		local rel = at - npc.pos
		local flat = Vector3.new(rel.X, 0, rel.Z)
		local ahead = flat:Dot(npc.fwd)
		if math.abs(ahead) < npc.halfLen + 1 and math.sqrt(math.max(0, flat.Magnitude ^ 2 - ahead ^ 2)) < npc.width / 2 + 1 and math.abs(rel.Y) < 9 then
			return true
		end
	end
	return false
end

-- how much of the way from the car to `at` is free: 1 = all of it
local function free(centre: Vector3, at: Vector3): number
	local way = at - centre
	local far = way.Magnitude
	if far < 0.1 then
		return 1
	end
	local hit = workspace:Raycast(centre, way.Unit * (far + GAP), wall)
	return if hit then math.clamp(((hit.Position - centre).Magnitude - GAP) / far, 0, 1) else 1
end

local function centreOf(): Vector3
	return F.base + Vector3.new(0, F.body.top * 0.7, 0)
end

-- never under the road
local function overGround(at: Vector3): Vector3
	local up = math.max(at.Y, F.base.Y) + 3
	local hit = workspace:Raycast(Vector3.new(at.X, up, at.Z), Vector3.new(0, -14, 0), ground)
	return if hit and at.Y < hit.Position.Y + 0.8 then Vector3.new(at.X, hit.Position.Y + 0.8, at.Z) else at
end

-- the camera may be on the inside (the game's own driver's view) or outside: one place switches it, and back
local function setInside(on: boolean, leaving: boolean?)
	if (leaving or Driving.isDriving()) and (Driving.cameraMode == "Interior") ~= on then
		Driving.toggleFirstPerson()
	end
end

-- a place at the roadside ahead, where the car will come by
local function roadside(side: number): Vector3?
	local v = Vector3.new(F.vel.X, 0, F.vel.Z)
	if v.Magnitude < 20 then
		return nil
	end
	local way = v.Unit
	local road = F.base + way * math.clamp(v.Magnitude * 1.8, 40, 170)
	local hit = workspace:Raycast(road + Vector3.new(0, 12, 0), Vector3.new(0, -30, 0), ground)
	if not hit then
		return nil
	end
	road = hit.Position + Vector3.new(0, 3, 0)
	local spot = road + way:Cross(Vector3.yAxis) * side * (F.body.half + 13)
	local foot = workspace:Raycast(spot + Vector3.new(0, 6, 0), Vector3.new(0, -16, 0), ground)
	if not foot then
		return nil
	end
	spot = foot.Position + Vector3.new(0, 2.4, 0)
	return if free(road, spot) == 1 and free(centreOf(), spot) == 1 and not inTraffic(spot) then spot else nil
end

local function canShoot(name: string, side: number): boolean
	if name == "cabin" then
		return F.part ~= nil and Driving.isDriving()
	elseif name == "pass" then
		F.spot = roadside(side)
		return F.spot ~= nil
	end
	local a = world(Shots.at(name, F.body, side, 0).from)
	return free(centreOf(), a) > 0.97 and not inTraffic(a)
end

local filmCamera: (number) -> ()

-- the next shot whose place is free. None: the game's own camera until there is one
local function cut()
	local driving = F.body.car and F.vel.Magnitude > 12
	local list = if driving then Shots.DRIVE elseif F.body.car then Shots.STAND else Shots.PEOPLE
	if F.list ~= list then
		F.list, F.at = list, 0
	end
	F.born, F.reach, F.blocked, F.fov = os.clock(), 1, 0, nil
	F.long = Shots.SECONDS[if driving then "drive" else "stand"]
	F.side = -F.side
	F.shot = "own"
	for i = 1, #list do
		local n = (F.at + i - 1) % #list + 1
		for _, side in { F.side, -F.side } do
			if canShoot(list[n], side) then
				F.at, F.side, F.shot = n, side, list[n]
				break
			end
		end
		if F.shot ~= "own" then
			break
		end
	end
	if F.shot == "own" then
		F.long = 1.5
	elseif F.shot == "pass" then
		F.long = Shots.SECONDS.pass
	end
	setInside(F.shot == "cabin")
	-- (these two are the driving camera's own work, and it must be told at once: no frame in between)
	Driving.filmCamera = if F.mode == "shots" and (F.shot == "cabin" or F.shot == "own") then nil else filmCamera
end

local function setMode(mode: string)
	F.mode = mode
	if mode == "free" then
		setInside(false)
		Driving.filmCamera = filmCamera
		F.reach = 1
	else
		cut()
	end
	-- a weak phone: full light and reflections only for a picture of a standing car, as photo mode always did
	local best = not LowEnd.on or (mode == "free" and F.vel.Magnitude < 3)
	if LookFx.photo ~= best then
		LookFx.photo = best
		LookFx.apply()
	end
	if F.paint then
		F.paint()
	end
end

-- (2 Jan 2027, owner's two videos: "our game need to match this much realism") at night every shot of theirs has one warm lamp
-- high over the car and a cold dark around it. Ours was a black car: one warm light in front of it on the camera's side, high up
-- like a street lamp, and it goes where the car goes. Only in a film, only at night, one light
local function keyLight(from: Vector3)
	local night = CarLamps.night()
	local key = F.key
	if night < 0.15 or not F.body.car or F.shot == "cabin" then
		if key then
			key.lamp.Enabled = false
		end
		return
	end
	if not key then
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency, p.Anchored = "FilmLamp", Vector3.one * 0.2, 1, true
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
		local l = Instance.new("SpotLight")
		l.Color, l.Angle, l.Range, l.Face, l.Shadows = Color3.fromRGB(255, 208, 156), 84, 46, Enum.NormalId.Front, not LowEnd.on
		l.Parent = p
		p.Parent = camera
		key = { part = p, lamp = l }
		F.key = key
	end
	local way = (from - F.base) * Vector3.new(1, 0, 1)
	way = if way.Magnitude > 1 then way.Unit else F.fwd
	local side = way:Cross(Vector3.yAxis) * F.side
	key.part.CFrame = CFrame.lookAt(F.base + way * 9 + side * 9 + Vector3.new(0, 17, 0), F.base + Vector3.new(0, 1.5, 0))
	key.lamp.Brightness = 5 * night
	key.lamp.Enabled = true
end

local function aim(from: Vector3, look: Vector3, fov: number, roll: number, dist: number, turn: any)
	camera.CameraType = Enum.CameraType.Scriptable
	local cf = CFrame.lookAt(from, look)
	if turn then
		cf = cf * turn
	end
	if roll ~= 0 then
		cf = cf * CFrame.Angles(0, 0, math.rad(roll))
	end
	camera.CFrame = cf
	camera.Focus = CFrame.new(F.base)
	camera.FieldOfView = fov
	keyLight(from)
	if F.dof then
		F.dof.FocusDistance = dist
		F.dof.InFocusRadius = if F.body.car then 12 else 5 -- (the whole car is sharp, whatever the lens)
	end
end

local function freeCamera()
	if Studio and typeof(player:GetAttribute("TestPhoto")) == "string" then -- "yaw,pitch,dist,fov", yaw 0 = the nose
		local v = string.split(player:GetAttribute("TestPhoto") :: string, ",")
		F.yaw = math.atan2(F.fwd.X, F.fwd.Z) + math.rad(tonumber(v[1]) or 0)
		F.pitch, F.dist, F.lens = math.rad(tonumber(v[2]) or 4), tonumber(v[3]) or F.dist, tonumber(v[4]) or F.lens
	end
	local pos = F.part.Position + Vector3.new(0, if F.body.car then 0 else 0.6, 0)
	local round = CFrame.Angles(0, F.yaw, 0) * CFrame.Angles(-F.pitch, 0, 0)
	local look = pos + round:VectorToWorldSpace(Vector3.new(F.slide.X, F.slide.Y, 0))
	local from = look + round:VectorToWorldSpace(Vector3.new(0, 0, F.dist))
	local centre = centreOf()
	local least = math.min(1, (F.body.half + 1) / math.max((from - centre).Magnitude, 1))
	from = overGround(centre + (from - centre) * math.max(free(centre, from), least))
	local turn = nil
	if F.gyro then
		pcall(function()
			local _, now = UserInputService:GetDeviceRotation()
			F.gyro0 = F.gyro0 or now
			turn = F.gyro0:Inverse() * now
		end)
	end
	aim(from, look, F.lens, F.tilt, (look - from).Magnitude, turn)
end

filmCamera = function(dt: number)
	if F.mode == "free" then
		freeCamera()
		return
	end
	local k = math.clamp((os.clock() - F.born) / F.long, 0, 1)
	if F.shot == "pass" then
		local look = F.base + Vector3.new(0, F.body.top * 0.5, 0)
		local dist = (look - F.spot).Magnitude
		local want = Shots.passFov(dist)
		F.fov = if F.fov then F.fov + (want - F.fov) * math.min(1, dt * 3) else want
		aim(F.spot, look, F.fov, 0, dist, nil)
		-- blocked by a house or a bus: the next shot; also when the car is well past
		F.blocked = if free(centreOf(), F.spot) < 1 then F.blocked + dt else 0
		local gone = (F.base - F.spot):Dot(F.vel) > 0 and dist > 60
		if gone or F.blocked > 0.5 or inTraffic(F.spot) then
			cut()
		end
		return
	elseif F.shot == "cabin" or F.shot == "own" then
		freeCamera() -- (only on foot: in a car the driving camera does these two)
		return
	end
	local v = Shots.at(F.shot, F.body, F.side, k)
	local centre = centreOf()
	local from, look = world(v.from), world(v.look)
	local clear = free(centre, from)
	F.reach = if clear < F.reach then clear else F.reach + (clear - F.reach) * math.min(1, dt * 3)
	F.blocked = if clear < 0.85 then F.blocked + dt else 0
	local at = centre + (from - centre) * F.reach
	-- pushed against the car, or inside another one: a film cuts there
	if (at - centre).Magnitude < F.body.half + 1.5 or F.blocked > 0.3 or inTraffic(at) then
		cut()
		if F.shot == "own" and not Driving.isDriving() then
			freeCamera()
		elseif F.shot ~= "own" and F.shot ~= "cabin" and F.shot ~= "pass" then
			local w = Shots.at(F.shot, F.body, F.side, 0)
			local p = world(w.from)
			aim(overGround(p), world(w.look), w.fov, w.roll, (p - centreOf()).Magnitude, nil)
		end
		return
	end
	at = overGround(at)
	aim(at, look, v.fov, v.roll, (at - centre).Magnitude, nil)
end

-- where the car is now, a little smoothed (the camera hangs on this)
local function follow(dt: number, part: BasePart)
	local p = part.Position
	local now = p + Vector3.new(0, F.floor, 0)
	local moved = (p - F.last) / math.max(dt, 1e-3)
	if moved.Magnitude < 900 then
		F.vel = F.vel + (moved - F.vel) * math.min(1, dt * 6)
	end
	F.jumped = F.jumped or (p - F.last).Magnitude > 90
	F.last = p
	local look = part.CFrame.LookVector
	F.fwd = (F.fwd + (look - F.fwd) * (1 - math.exp(-dt * 5)))
	F.fwd = if F.fwd.Magnitude > 0.05 then F.fwd.Unit else look
	local y = F.base.Y + (now.Y - F.base.Y) * (1 - math.exp(-dt * 12))
	F.base = Vector3.new(now.X, if math.abs(now.Y - y) > 3 then now.Y else y, now.Z)
end

---------------------------------------------------------------------
-- The way out
---------------------------------------------------------------------
function PhotoMode.isOpen(): boolean
	return open
end

function PhotoMode.close()
	opening = false
	if not open and not FilmHide.isOn() then
		return
	end
	open = false
	closedAt = os.clock()
	local f = F or { conns = {} }
	F = nil
	-- each by itself: one that fails doesn't keep the others
	for _, step in {
		function()
			for _, c in f.conns do
				c:Disconnect()
			end
		end,
		function()
			ContextActionService:UnbindAction(KEYS)
		end,
		function()
			Driving.filmCamera, Driving.photoOpen = nil, false
		end,
		function()
			if f.inside ~= nil then
				setInside(f.inside, true) -- (also when he is out of the car already: the next one opens in the view he had)
			end
		end,
		function()
			UI.touch.throttle, UI.touch.brake, UI.touch.steer = 0, 0, 0
		end,
		function()
			if f.key then
				f.key.part:Destroy()
			end
			for _, g in { f.gui, f.bars, f.dof } do
				g:Destroy()
			end
		end,
		function()
			FilmHide.off()
		end,
		function()
			player:SetAttribute("PhotoOpen", nil)
			DayCycle.override = nil
			LookFx.photo = false
			LookFx.apply()
			LowEnd.applyWorld()
		end,
		function()
			camera.FieldOfView = f.oldFov or 70
			if not Driving.isDriving() and not Driving.cameraHold then
				camera.CameraType = Enum.CameraType.Custom
			end
		end,
	} do
		local ok, why = pcall(step)
		if not ok then
			warn("[CityLegends] cinematic, leaving:", why)
		end
	end
end

-- something in the film broke: out, never a screen without buttons
local function safely(what: () -> ()): boolean
	local ok, why = pcall(what)
	if not ok then
		warn("[CityLegends] cinematic:", why)
		PhotoMode.close()
	end
	return ok
end

---------------------------------------------------------------------
-- The buttons
---------------------------------------------------------------------
local function show(seconds: number?)
	if not F or not F.bar then
		return
	end
	F.showUntil = os.clock() + (seconds or SHOW)
	if not F.bar.Visible then
		F.bar.Visible = true
		F.paint()
	end
end

local function makeBars(on: boolean)
	F.bars:ClearAllChildren()
	if not on then
		return
	end
	local vp = camera.ViewportSize
	local h = math.max(0.06, (1 - (vp.X / math.max(1, vp.Y)) / 2.35) / 2) -- (cinema's 2.35 : 1; a long phone still gets a thin one)
	for i = 0, 1 do
		new("Frame", { Name = "Bar", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, i), Position = UDim2.fromScale(0, i), Size = UDim2.fromScale(1, h), Parent = F.bars })
	end
end

-- a phone's driving buttons, where they always are (UI.buildTouchControls: same places and sizes)
local function makePads(g: any)
	F.pads = {}
	local left = Pack.scaled({ Name = "Left", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -14), Size = UDim2.fromOffset(172, 78), Parent = g })
	local right = Pack.scaled({ Name = "Right", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -14), Size = UDim2.fromOffset(300, 204), Parent = g })
	local steer = { 0, 0 }
	local function pad(parent: any, name: string, x: number, bottom: number, w: number, h: number, icon: string?, press: (boolean) -> ())
		-- (the finger's place is a button without a picture; the picture on it comes and goes)
		local b = new("ImageButton", { Name = name, BackgroundTransparency = 1, AutoButtonColor = false, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, x, 1, -bottom), Size = UDim2.fromOffset(w, h), Parent = parent })
		local art = Pack.piece("tile", nil, { Name = "Art", Size = UDim2.fromScale(1, 1), Parent = b })
		if icon then
			Pack.icon(icon, math.min(40, h * 0.55), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 2, Parent = art })
		else
			Pack.text(name, 17, 4.5, { Name = "Word", ZIndex = 2, Parent = art })
		end
		table.insert(F.pads, art)
		local held: InputObject? = nil
		b.InputBegan:Connect(function(input: InputObject)
			if not held and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				held = input
				press(true)
			end
		end)
		table.insert(F.conns, UserInputService.InputEnded:Connect(function(input)
			if held and input == held then
				held = nil
				press(false)
			end
		end))
	end
	local function turn(i: number): (boolean) -> ()
		return function(down: boolean)
			steer[i] = if down then 1 else 0
			UI.touch.steer = steer[2] - steer[1]
		end
	end
	pad(left, "SteerLeft", 0, 0, 82, 78, "left", turn(1))
	pad(left, "SteerRight", 90, 0, 82, 78, "right", turn(2))
	pad(right, "GAS", 222, 0, 78, 112, nil, function(down)
		UI.touch.throttle = if down then 1 else 0
	end)
	pad(right, "BRAKE", 130, 0, 84, 78, nil, function(down)
		UI.touch.brake = if down then 1 else 0
	end)
	if Driving.gearbox == "Manual" then
		for i, kind in { "down", "up" } do
			pad(right, kind, 222, 64 + 56 * i, 78, 48, kind, function(down)
				if down and UI.onShift then
					UI.onShift(if kind == "up" then 1 else -1)
				end
			end)
		end
	end
end

-- the tilt wheel on the right: a finger or the mouse turns it round its middle, the picture leans along. It clicks every 10
-- degrees and holds at level; two taps on the number = level again
local function makeWheel(g: any)
	local D = 168
	local hold = Pack.scaled({ Name = "Tilt", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.34, 0), Size = UDim2.fromOffset(D, D), Parent = g })
	local catch = new("ImageButton", { Name = "Catch", BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = hold })
	local ring = new("ImageLabel", { Name = "Ring", BackgroundTransparency = 1, Image = WHEEL, Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = hold })
	local mark = Pack.icon("down", 20, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 6), ZIndex = 3, ImageColor3 = Color3.fromRGB(255, 150, 40), Parent = hold })
	local number = Pack.text("0°", 24, 5, { Name = "Number", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.3), ZIndex = 2, Parent = hold })
	F.wheel, F.wheelRaw = hold, F.tilt
	local clicked = 0
	local function set(raw: number)
		F.wheelRaw = math.clamp(raw, -TILT, TILT)
		F.tilt = if math.abs(F.wheelRaw) < 3 then 0 else F.wheelRaw
		ring.Rotation = F.tilt
		number.Text = string.format("%d°", math.floor(F.tilt + 0.5))
		number.TextColor3 = if F.tilt == 0 then Pack.WHITE else Color3.fromRGB(255, 176, 84)
		local notch = math.round(F.tilt / 10)
		if notch ~= clicked then
			clicked = notch
			Audio.play("RobTick", if notch == 0 then 0.5 else 0.22, if notch == 0 then 0.8 else 1.05 + math.random() * 0.1)
		end
	end
	F.setTilt = set
	local held: InputObject? = nil
	local was, tapped = 0, 0
	local function angle(input: InputObject): (number, number)
		local d = Vector2.new(input.Position.X, input.Position.Y) - (catch.AbsolutePosition + catch.AbsoluteSize / 2)
		return math.deg(math.atan2(d.Y, d.X)), d.Magnitude
	end
	catch.InputBegan:Connect(function(input: InputObject)
		if held or (input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1) then
			return
		end
		held = input
		local off
		was, off = angle(input)
		if off < catch.AbsoluteSize.X * 0.27 then
			if os.clock() - tapped < 0.4 then
				set(0)
			end
			tapped = os.clock()
		end
		show()
	end)
	table.insert(F.conns, UserInputService.InputChanged:Connect(function(input)
		if held and F and (input == held or (input.UserInputType == Enum.UserInputType.MouseMovement and held.UserInputType == Enum.UserInputType.MouseButton1)) then
			local now, off = angle(input)
			if off > catch.AbsoluteSize.X * 0.1 then -- (right in the middle there is no direction)
				set(F.wheelRaw + (now - was + 180) % 360 - 180)
			end
			was = now
			show()
		end
	end))
	table.insert(F.conns, UserInputService.InputEnded:Connect(function(input)
		if held and input == held then
			held = nil
		end
	end))
	mark.Name = "Mark"
end

local function build()
	local touch = UI.isTouch
	local g = new("ScreenGui", { Name = "PhotoMode", ResetOnSpawn = false, DisplayOrder = 50, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	g:SetAttribute("Film", true)
	F.gui = g
	local bars = new("ScreenGui", { Name = "PhotoBars", ResetOnSpawn = false, DisplayOrder = 49, ScreenInsets = Enum.ScreenInsets.None, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	bars:SetAttribute("Film", true)
	F.bars = bars
	if touch and F.body.car and Driving.isDriving() then
		makePads(g)
	end

	local H, EDGE = 48, 8
	local function strip(name: string, w: number, up: number): (any, any)
		local b = Pack.scaled({ Name = name, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -up), Size = UDim2.fromOffset(w, H + 2 * EDGE), Parent = g })
		Pack.piece("tile", 2.5, { Name = "Tile", Size = UDim2.fromScale(1, 1), Active = true, Parent = b })
		local row = new("Frame", { Name = "Row", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = b })
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = row })
		return b, row
	end
	local function button(row: any, style: string, words: string, w: number, go: () -> (), sound: string?): (any, any)
		local b, word = Pack.button(style, words, 14, { Name = words, LayoutOrder = #row:GetChildren(), Size = UDim2.fromOffset(w, H), Parent = row })
		Pack.fitLine(word, function()
			return Pack.textSize(14)
		end, 9)
		b.Activated:Connect(function()
			Audio.ui(sound or "Tab")
			show()
			safely(go)
		end)
		return b, word
	end

	-- (a phone: between the arrows and BRAKE; over them where a small screen has no room there)
	local low = if F.pads and camera.ViewportSize.X / Pack.scaleNow() < 820 then 100 else 14
	local bar, row = strip("Bar", 440, low)
	F.bar = bar
	local look, tools = strip("Look", 560, if F.pads then math.max(134, low + 70) else 84)
	look.Visible = false
	F.lookRow = look

	local freeBtn, freeWord, lookBtn
	local nextBtn = button(row, "go", "NEXT SHOT", 118, PhotoMode.next)
	freeBtn, freeWord = button(row, "dark", "FREE CAMERA", 126, PhotoMode.free)
	lookBtn = button(row, "dark", "LOOK", 84, function()
		look.Visible = not look.Visible
		F.paint()
	end)
	button(row, "red", "EXIT", 78, PhotoMode.close, "Close")

	local autoBtn, autoWord = button(tools, "dark", "AUTO ON", 104, function()
		F.auto = not F.auto
		F.born = os.clock()
		F.paint()
	end)
	local _, timeWord = button(tools, "dark", "TIME", 104, function()
		if F.time == 0 then -- (from the game's own time: the next one that comes)
			local now = DayCycle.hour()
			F.time = if now < 8 or now >= 22 then 1 elseif now < 13 then 2 elseif now < 17.3 then 3 else 4
		else
			F.time = F.time % #TIMES + 1
		end
		DayCycle.override = Config.Look.Times[TIMES[F.time]]
		F.paint()
	end)
	local lensBtn, lensWord = button(tools, "dark", "FOV 30", 84, function()
		local at = 1
		for i, l in LENSES do
			if l <= F.lens then
				at = i
			end
		end
		F.lens = LENSES[at % #LENSES + 1]
		F.paint()
	end)
	local gyroBtn = button(tools, "dark", "PHONE CAM", 112, function()
		F.gyro, F.gyro0 = not F.gyro, nil
		F.paint()
	end)
	local blurBtn, blurWord = button(tools, "dark", "BLUR ON", 104, function()
		F.dof.Enabled = not F.dof.Enabled
		F.paint()
	end)
	local wideBtn, wideWord = button(tools, "dark", "BARS OFF", 104, function()
		F.wide = not F.wide
		makeBars(F.wide)
		F.paint()
	end)

	makeWheel(g)
	F.paint = function()
		local free = F.mode == "free"
		nextBtn.Visible = not free -- (the next button leads back to the shots)
		bar.Size = UDim2.fromOffset(if free then 322 else 440, H + 2 * EDGE)
		freeWord.Text = if free then "AUTO SHOTS" else "FREE CAMERA"
		Pack.paint(lookBtn, if look.Visible then "pick" else "dark")
		autoWord.Text = if F.auto then "AUTO ON" else "AUTO OFF"
		Pack.paint(autoBtn, if F.auto then "pick" else "dark")
		timeWord.Text = if F.time == 0 then "TIME" else TIMES[F.time]:upper()
		lensWord.Text = "FOV " .. math.floor(F.lens + 0.5)
		Pack.paint(gyroBtn, if F.gyro then "pick" else "dark")
		blurWord.Text = if F.dof.Enabled then "BLUR ON" else "BLUR OFF"
		Pack.paint(blurBtn, if F.dof.Enabled then "pick" else "dark")
		wideWord.Text = if F.wide then "BARS ON" else "BARS OFF"
		Pack.paint(wideBtn, if F.wide then "pick" else "dark")
		autoBtn.Visible, lensBtn.Visible = not free, free
		F.wheel.Visible = free and bar.Visible
		gyroBtn.Visible = free and touch and UserInputService.GyroscopeEnabled == true
		look.Size = UDim2.fromOffset(if gyroBtn.Visible then 548 elseif free then 434 else 452, H + 2 * EDGE)
		for _, art in F.pads or {} do
			art.Visible = bar.Visible
		end
	end
	F.paint()

	-- how to get back to them: said when they go away for the first time
	F.hint = Pack.scaled({ Name = "Hint", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -26), Size = UDim2.fromOffset(620, 30), Visible = false, Parent = g })
	local words = if touch then "Tap anywhere to bring the buttons back" else "N next shot  ·  B free camera  ·  O leave  ·  click for the buttons"
	Pack.text(words, if touch then 15 else 20, 4, { Name = "Words", Parent = F.hint })
	g.Parent = player.PlayerGui
	bars.Parent = player.PlayerGui
end

---------------------------------------------------------------------
-- Fingers, mouse, keys, gamepad
---------------------------------------------------------------------
local function zoomBy(k: number)
	F.dist = math.clamp(F.dist * k, 6, 90)
end
-- (the picture leans: a finger moves along what it sees)
local function level(d: Vector2): Vector2
	local t = math.rad(F.tilt)
	return Vector2.new(d.X * math.cos(t) + d.Y * math.sin(t), d.Y * math.cos(t) - d.X * math.sin(t))
end
local function slideBy(d: Vector2)
	d = level(d)
	-- (never further than the car reaches: it can't get lost)
	local k = F.dist * 0.0016
	local most = math.max(F.body.nose, 3)
	F.slide = Vector2.new(math.clamp(F.slide.X - d.X * k, -most, most), math.clamp(F.slide.Y + d.Y * k, -1.5, 4))
end
local function turnBy(d: Vector2)
	d = level(d)
	F.yaw -= d.X * 0.008
	F.pitch = math.clamp(F.pitch + d.Y * 0.006, -0.15, 1.35)
end

local function listen()
	local fingers: { [InputObject]: Vector2 } = {} -- (on free screen: a button's are "processed")
	local mouse: InputObject? = nil
	local last = Vector2.zero
	local function flat(input: InputObject): Vector2
		return Vector2.new(input.Position.X, input.Position.Y)
	end
	table.insert(F.conns, UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not F then
			return
		end
		local t = input.UserInputType
		if t == Enum.UserInputType.Touch then
			fingers[input] = flat(input)
			show()
		elseif t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 then
			mouse, last = input, flat(input)
			show()
		end
	end))
	table.insert(F.conns, UserInputService.InputChanged:Connect(function(input)
		if not F then
			return
		end
		local t = input.UserInputType
		if F.mode ~= "free" then
			return
		elseif t == Enum.UserInputType.MouseWheel then
			zoomBy(if input.Position.Z > 0 then 0.88 else 1.14)
		elseif t == Enum.UserInputType.MouseMovement and mouse then
			local p = flat(input)
			if mouse.UserInputType == Enum.UserInputType.MouseButton2 then
				slideBy(p - last)
			else
				turnBy(p - last)
			end
			last = p
		elseif fingers[input] then
			local was, p = fingers[input], flat(input)
			fingers[input] = p
			local other: Vector2? = nil
			for i, at in fingers do
				if i ~= input then
					other = at
				end
			end
			if other then
				zoomBy(math.clamp((was - other).Magnitude / math.max((p - other).Magnitude, 1), 0.7, 1.4))
				slideBy((p - was) / 2)
			else
				turnBy(p - was)
			end
		end
	end))
	table.insert(F.conns, UserInputService.InputEnded:Connect(function(input)
		fingers[input] = nil
		if mouse and input.UserInputType == mouse.UserInputType then
			mouse = nil
		end
	end))
	local K = Enum.KeyCode
	-- (caught before the car and the map get them: N, B and the d-pad mean something else outside the film)
	ContextActionService:BindActionAtPriority(KEYS, function(_, state: Enum.UserInputState, input: InputObject)
		if state == Enum.UserInputState.Begin and F then
			local k = input.KeyCode
			if k == K.N or k == K.DPadRight then
				Audio.ui("Tab")
				safely(PhotoMode.next)
			elseif k == K.B or k == K.DPadLeft then
				Audio.ui("Tab")
				safely(PhotoMode.free)
			elseif k == K.DPadUp then
				zoomBy(0.8)
			elseif k == K.DPadDown then
				zoomBy(1.25)
			else
				Audio.ui("Close")
				PhotoMode.close()
			end
		end
		return Enum.ContextActionResult.Sink
	end, false, 3000, K.N, K.B, K.O, K.DPadRight, K.DPadLeft, K.DPadUp, K.DPadDown, K.ButtonB)
end

---------------------------------------------------------------------
-- Every frame
---------------------------------------------------------------------
local function step(dt: number)
	local part, model = subject()
	if not part or busy() or (model ~= nil) ~= F.body.car then
		PhotoMode.close() -- (out of the car, dead, arrested, another screen, a new map: the game has the screen back)
		return
	end
	local jumped = F.jumped or (part.Position - F.last).Magnitude > 90
	F.jumped = false
	if jumped and not F.body.car then
		PhotoMode.close() -- (taken somewhere else)
		return
	end
	if part ~= F.part or jumped then -- (another car, or put back on the road: a new shot there)
		F.part = part
		F.body, F.floor = measure(model, part)
		F.last, F.vel = part.Position, Vector3.zero
		F.fwd, F.base = part.CFrame.LookVector, part.Position + Vector3.new(0, F.floor, 0)
		wall.FilterDescendantsInstances = { model or part, player.Character or part, camera }
		setMode(F.mode)
	end
	if not Driving.isDriving() then
		follow(dt, part)
		filmCamera(dt)
	end
	if not F then
		return
	end
	local now = os.clock()
	if F.mode == "shots" and now - F.born > F.long and (F.auto or F.shot == "own" or F.shot == "pass") then
		cut()
	elseif F.mode == "shots" and F.shot == "cabin" and Driving.cameraMode ~= "Interior" then
		cut() -- (V was pressed)
	elseif (F.mode == "free" or F.shot ~= "cabin") and Driving.isDriving() and Driving.cameraMode == "Interior" then
		setInside(false)
	end
	if F.mode == "free" and UserInputService.GamepadEnabled then
		pcall(function()
			for _, i in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
				if i.KeyCode == Enum.KeyCode.Thumbstick2 and i.Position.Magnitude > 0.18 then
					turnBy(Vector2.new(i.Position.X, -i.Position.Y) * dt * 300)
				end
			end
		end)
	end
	if now - F.looked > 0.25 then
		F.looked = now
		FilmHide.look()
	end
	if F.bar.Visible and now > F.showUntil then
		F.bar.Visible = false
		F.lookRow.Visible = false
		F.paint()
		if not PhotoMode.told then
			PhotoMode.told = true
			F.hintUntil = now + 3
			F.hint.Visible = true
		end
	elseif F.hint.Visible and (F.bar.Visible or now > F.hintUntil) then
		F.hint.Visible = false
	end
end

---------------------------------------------------------------------
-- In
---------------------------------------------------------------------
function PhotoMode.next()
	if F then
		if F.mode == "free" then
			setMode("shots")
		else
			cut()
		end
	end
end

function PhotoMode.free()
	if F then
		setMode(if F.mode == "free" then "shots" else "free")
	end
end

local function start(part: BasePart, model: Model?)
	open = true
	local look = part.CFrame.LookVector
	local body, floor = measure(model, part)
	F = {
		conns = {}, mode = "shots", auto = true, time = 0, looked = 0, showUntil = os.clock() + 6, hintUntil = 0,
		part = part, body = body, floor = floor, last = part.Position, vel = look * (if model then Driving.getSpeed() else 0), fwd = look, base = part.Position + Vector3.new(0, floor, 0),
		side = 1, at = 0, born = os.clock(), long = 1, reach = 1, blocked = 0, shot = "own",
		-- (the free camera opens as a car photographer stands: low, some way off, a long lens, three quarters from the front)
		yaw = math.atan2(look.X, look.Z) + 0.5, pitch = 0.07, dist = 21, lens = 30, tilt = 0, slide = Vector2.zero, gyro = false, wide = false,
		oldFov = camera.FieldOfView,
		inside = if model then Driving.cameraMode == "Interior" else nil,
	}
	ground.FilterDescendantsInstances = { workspace.Terrain, Config.mapRoot() }
	wall.FilterDescendantsInstances = { model or part, player.Character or part, camera }
	local d = Instance.new("DepthOfFieldEffect")
	d.Name = "PhotoDof"
	d.InFocusRadius = 12
	d.NearIntensity = 0 -- (blur in front made the nose soft)
	d.FarIntensity = 0.24 -- (0.3 drew a halo round the roof, 0.1 showed every repeated tree)
	d.Enabled = not LowEnd.on
	d.Parent = Lighting
	F.dof = d
	build()
	FilmHide.on()
	Driving.photoOpen = true -- (a standing car is filmed empty: Driving/Render photoEmpty)
	player:SetAttribute("PhotoOpen", true) -- (CarFinish: its night lamps over the car go down; the item bar stays away)
	listen()
	local character = player.Character
	for _, gone in { player.CharacterRemoving, player.CharacterAdded } do
		table.insert(F.conns, gone:Connect(PhotoMode.close))
	end
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if hum then
		table.insert(F.conns, hum.Died:Connect(PhotoMode.close))
	end
	setMode("shots")
	table.insert(F.conns, RunService.RenderStepped:Connect(function(dt)
		if F then
			safely(function()
				step(dt)
			end)
		end
	end))
end

function PhotoMode.open()
	if open or opening then
		return
	end
	opening = true
	task.spawn(function()
		-- (from the menu: its window and its hold on the keys go a moment later)
		local till = os.clock() + 1
		while opening and busy() and os.clock() < till do
			task.wait(0.05)
		end
		if not opening then
			return
		end
		opening = false
		local part, model = subject()
		if not part or busy() then
			return
		end
		if safely(function()
			start(part, model)
		end) then
			Audio.ui("Open")
		else
			UI.toast("Try again")
		end
	end)
end

function PhotoMode.toggle()
	if open then
		PhotoMode.close()
	else
		PhotoMode.open()
	end
end

-- the driving camera's turn (Driving/Render, after the car has its place for this frame)
function PhotoMode.drive(dt: number): boolean
	if not (open and F and F.part == Driving.getRoot()) then
		return false
	end
	local mine = false
	safely(function()
		follow(dt, F.part)
		if Driving.filmCamera then
			Driving.filmCamera(dt)
			mine = true
		end
	end)
	return mine and open
end

function PhotoMode.init()
	Driving.onFilm = PhotoMode.drive
	-- a window that opens ends the film first, before it looks which screens are on
	Windows.opening = PhotoMode.close
	Pack.opening = PhotoMode.close
	UserInputService.InputBegan:Connect(function(input, processed)
		-- O, or Shift + P (Driving Empire's free camera)
		local key = input.KeyCode == Enum.KeyCode.O or (input.KeyCode == Enum.KeyCode.P and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift))
		if not processed and not open and key and UserInputService:GetFocusedTextBox() == nil and os.clock() - closedAt > 0.3 and not busy() then
			PhotoMode.open()
		end
	end)
	UI.onPhotoButton = PhotoMode.open
end

return PhotoMode
