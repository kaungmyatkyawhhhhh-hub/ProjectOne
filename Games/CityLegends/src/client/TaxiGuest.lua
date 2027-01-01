--[[
	TaxiGuest (client, 1 Jan 2027, owner: "almost everything needs animation"): the taxi job's guest. He stands at the pick-up, comes to
	the car as it stops, opens the rear door on his side, gets in, rides in the back; at the end the same the other way round. Everybody's
	own machine draws it (attribute Doing = "board|..." / "alight|...", server/Jobs); the driver is never held: a car that drives off has
	him in it already. Pay and arrival stay where they were (server/Jobs).
	  TaxiGuest.task(task?)     the job's task changed (client/JobsClient)
	Nothing runs without a taxi task near you.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared", 60) :: Folder
local Config = require(Shared:WaitForChild("Config")) :: any
local Cars = require(Shared:WaitForChild("Cars")) :: any
local CabinSeats = require(Shared:WaitForChild("CabinSeats")) :: any
local People = require(script.Parent:WaitForChild("WorkPeople")) :: any
local Poses = require(script.Parent:WaitForChild("Poses")) :: any

local TaxiGuest = {}

local player = Players.LocalPlayer
local FEEL = Config.DoorFeel
local SHOW, GONE = 220, 320 -- studs from the car: he stands there from here on
local V3 = Vector3.new
type Show = { p: any, body: any, car: Model?, kind: string, pos: Vector3, i: number, t: number, handle: Vector3?, side: string?, who: Player, started: boolean, from: Vector3? }
local mine: Show? = nil -- the own guest
local others: { [Player]: Show } = {}
local link: RBXScriptConnection? = nil
local task_: { kind: string, pos: Vector3 }? = nil
local seed = 1

local function carOf(who: Player): Model?
	local cars = workspace:FindFirstChild("PlayerCars")
	local car = cars and cars:FindFirstChild(who.Name)
	return if car and car:IsA("Model") and car.PrimaryPart then car else nil
end
local function flat(v: Vector3): Vector3
	return V3(v.X, 0, v.Z)
end
local function speedOf(car: Model): number
	return flat((car.PrimaryPart :: BasePart).AssemblyLinearVelocity).Magnitude
end

-- the eyes of somebody in the back, in the car's own space
local function seatOf(car: Model, x: number): Vector3
	local eye = car:GetAttribute("Eye")
	local e = if typeof(eye) == "Vector3" then eye else V3(-1, 1.4, 0)
	local id, mount = car:GetAttribute("CarId"), car:GetAttribute("SteerMount")
	local row = if type(id) == "string" then CabinSeats.Rows[Cars.modelOf(id)] else nil
	if row and row.rear and typeof(mount) == "CFrame" then
		return V3(x * row.rear.X, mount.Position.Y + row.rear.Y, mount.Position.Z + row.rear.Z)
	end
	return V3(x * math.abs(e.X) * 0.9, e.Y + 0.15, e.Z + 2.7)
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = true
local function ground(at: Vector3): Vector3
	params.FilterDescendantsInstances = { workspace:FindFirstChild("PlayerCars") :: any, workspace.CurrentCamera :: any, player.Character :: any }
	local hit = workspace:Raycast(at + V3(0, 4, 0), V3(0, -14, 0), params)
	return if hit then hit.Position else at
end

-- the door, drawn and heard by client/CarDoors where the car has one (the attribute is set on this machine only)
local function door(s: Show, open: boolean)
	local car = s.car
	if not car or not s.side then
		return
	end
	local root = car.PrimaryPart
	local has = root and root:FindFirstChild("SkinDoor" .. s.side)
	if has then
		car:SetAttribute("DoorOpen" .. s.side, open)
	elseif root then -- (no cut door: only the sound)
		local snd = Instance.new("Sound")
		snd.SoundId, snd.Volume = if open then FEEL.OpenSound else FEEL.CloseSound, FEEL.Volume
		snd.RollOffMinDistance, snd.RollOffMaxDistance = 6, 70
		snd.Parent = root
		snd:Play()
		task.delay(3, function()
			snd:Destroy()
		end)
	end
end

local function drop(s: Show?)
	if s then
		Poses.forget(s.body)
		People.drop(s.p)
		s.p = nil
	end
end

local function make(who: Player, kind: string, pos: Vector3, at: CFrame, number: number): Show?
	local p = People.new(number, at, nil, true)
	if not p then
		return nil
	end
	p.pace = 12
	return { p = p, body = Poses.figure(p.model, p.up, who == player), car = nil, kind = kind, pos = pos, i = 0, t = 0, who = who, started = false } :: any
end

-- the rear door on his side of the car, and the place beside it
local function choose(s: Show, car: Model)
	local root = car.PrimaryPart :: BasePart
	local x = if root.CFrame:PointToObjectSpace(s.pos).X >= 0 then 1 else -1
	local seat = seatOf(car, x)
	local two = root:FindFirstChild("SkinDoor" .. (if x > 0 then "R2" else "L2"))
	s.car = car
	s.side = (if x > 0 then "R" else "L") .. (if two or not root:FindFirstChild("SkinDoorL") then "2" else "")
	local z = if s.side and #s.side == 2 then seat.Z - 0.2 else seat.Z - 2
	s.handle = root.CFrame:PointToWorldSpace(V3(x * 2.7, seat.Y - 1.1, z))
	s.from = root.Position
end
local function beside(s: Show): Vector3
	local root = (s.car :: Model).PrimaryPart :: BasePart
	local h = root.CFrame:PointToObjectSpace(s.handle :: Vector3)
	local p = root.CFrame:PointToWorldSpace(V3(h.X + math.sign(h.X) * 1.35, 0, h.Z))
	return V3(p.X, s.p.at.Y, p.Z)
end

-- sits in the back from now on (the own guest; on a weak phone and in other cars he is just in it)
local function ride(s: Show)
	Poses.forget(s.body)
	if s.who ~= player or Poses.low or not s.car then
		drop(s)
		return
	end
	s.i, s.kind = 10, "ride"
	s.p.model:ScaleTo(0.8)
	local x = (s.car.PrimaryPart :: BasePart).CFrame:PointToObjectSpace(s.pos).X
	local seat = seatOf(s.car, if x >= 0 then 1 else -1)
	s.p.seatAt = CFrame.new(seat - V3(0, 1.5, -0.1))
	s.p.ride(s.car)
end

-- false = this show is over
local function step(s: Show, dt: number): boolean
	local p = s.p
	if not p or p.gone then
		return false
	end
	s.t += dt
	local car = s.car
	if s.kind == "ride" then
		if not car or not car.Parent or not car.PrimaryPart then
			return false
		end
		if Poses.seen(car.PrimaryPart.Position) then
			People.move(p, dt)
		end
		return true
	end
	if (car and (not car.Parent or not car.PrimaryPart)) then
		return false
	end
	-- (the driver does not wait: then the guest is in, or out, at once)
	if car and s.started and s.i < 5 and (car.PrimaryPart.Position - (s.from :: Vector3)).Magnitude > 3 then
		door(s, false)
		if s.kind == "board" then
			ride(s)
			return s.p ~= nil
		end
		s.i = 5
	end
	local was = s.i
	if s.kind == "board" and car then
		if s.i == 1 then -- to the door
			if p.to == nil and s.t > 0.05 and flat(beside(s) - p.at).Magnitude < 0.6 or s.t > 3.5 then
				p.at = beside(s)
				p.face = car.PrimaryPart.CFrame.LookVector
				s.i = 2
				Poses.play(s.body, "handle", s.handle)
			end
		elseif s.i == 2 and s.t > 0.13 then
			door(s, true)
			s.i = 3
		elseif s.i == 3 and s.t > 0.45 then
			s.i = 4
			Poses.play(s.body, "getin", car.PrimaryPart.CFrame:PointToWorldSpace(V3(0, 0, car.PrimaryPart.CFrame:PointToObjectSpace(s.handle :: Vector3).Z)))
		elseif s.i == 4 and s.t > 0.52 then
			task.delay(0.1, door, s, false)
			ride(s)
			return s.p ~= nil
		end
	elseif s.kind == "alight" and car then
		if s.i == 1 and s.t > 0.55 then
			s.i = 2
		elseif s.i == 2 and s.t > 0.2 then -- (a step away, a hand on the door)
			Poses.play(s.body, "handle", s.handle)
			s.i = 3
		elseif s.i == 3 and s.t > 0.13 then
			door(s, false)
			s.i = 4
		elseif s.i == 4 and s.t > 0.3 then
			s.i = 5
		elseif s.i == 5 then
			p.pace = 9
			local away = flat(p.at - car.PrimaryPart.Position)
			away = if away.Magnitude > 0.1 then away.Unit else Vector3.xAxis
			local back = -flat(car.PrimaryPart.CFrame.LookVector)
			p.leave(ground(p.at + away * 9 + back * 14))
			s.i = 6
		end
	end
	if s.i ~= was then
		s.t = 0
	end
	People.move(p, dt)
	s.body.speed = p.walk * (p.pace or 9)
	return not p.gone
end

local function board(s: Show, car: Model)
	choose(s, car)
	s.kind, s.started, s.i, s.t = "board", true, 1, 0
	s.p.go(beside(s))
end
local function alight(who: Player, pos: Vector3, car: Model, number: number): Show?
	local s: any = { pos = pos }
	choose(s, car)
	local root = car.PrimaryPart :: BasePart
	local h = root.CFrame:PointToObjectSpace(s.handle)
	local at = ground(root.CFrame:PointToWorldSpace(V3(h.X + math.sign(h.X) * 1.35, 0, h.Z)))
	local new = make(who, "alight", pos, CFrame.lookAt(at, at + flat(root.CFrame.LookVector)), number)
	if new then
		choose(new, car)
		new.started, new.i = true, 1
		door(new, true)
		Poses.play(new.body, "getout", root.CFrame:PointToWorldSpace(V3(0, 0, h.Z)))
	end
	return new
end

local function frame(dt: number)
	local s = mine
	if s then
		if s.kind == "wait" then
			People.move(s.p, dt)
			s.body.speed = s.p.walk * (s.p.pace or 9)
			local car = carOf(player)
			if car then
				local root = car.PrimaryPart :: BasePart
				s.p.look(root.Position)
				local d = flat(root.Position - s.pos).Magnitude
				-- (he waves when he sees his taxi)
				if d < 90 and speedOf(car) > 4 and s.p.t - s.p.waveAt > 5 then
					s.p.wave()
				end
				-- (and comes towards it as it stops)
				s.t += dt
				if s.t > 0.4 then
					s.t = 0
					if d < 32 and speedOf(car) < 14 then
						choose(s, car)
						s.p.go(beside(s))
					elseif d > 45 and flat(s.p.at - s.pos).Magnitude > 2 then
						s.p.go(ground(s.pos))
					end
				end
			end
		elseif not step(s, dt) then
			drop(s)
			mine = nil
		end
	end
	for who, o in others do
		if not step(o, dt) then
			drop(o)
			others[who] = nil
		end
	end
	if not mine and next(others) == nil and link then
		link:Disconnect()
		link = nil
	end
end
local function run()
	if not link then
		link = RunService.Heartbeat:Connect(frame)
	end
end

-- twice a second while there is a task: is the pick-up near enough for somebody to stand there?
local watching = 0
local function watch()
	watching += 1
	local my = watching
	while my == watching and task_ do
		local t = task_
		local car = carOf(player)
		local at = if car then (car.PrimaryPart :: BasePart).Position else nil
		if t.kind == "pickup" and at then
			local d = flat(at - t.pos).Magnitude
			if not mine and d < SHOW then
				seed += 1
				local foot = ground(t.pos)
				mine = make(player, "wait", t.pos, CFrame.lookAt(foot, foot + flat(at - foot)), player.UserId % 1000 + seed)
				if mine then
					run()
				end
			elseif mine and mine.kind == "wait" and d > GONE then
				drop(mine)
				mine = nil
			end
		end
		task.wait(0.5)
	end
end

function TaxiGuest.task(t: any)
	local new = if type(t) == "table" and (t.kind == "pickup" or t.kind == "fare") and typeof(t.pos) == "Vector3" then { kind = t.kind, pos = t.pos } else nil
	local was = task_
	if was and new and was.kind == new.kind and was.pos == new.pos then
		return
	end
	task_ = new
	local car = carOf(player)
	if was and new and was.kind == "pickup" and new.kind == "fare" and car then
		if mine and mine.kind == "wait" then
			board(mine, car)
		end
	elseif was and new and was.kind == "fare" and new.kind == "pickup" and car then
		local number = player.UserId % 1000 + seed
		drop(mine)
		mine = alight(player, was.pos, car, number)
		if mine then
			run()
		end
	else -- (the job has ended, or another one: nobody waits any more)
		drop(mine)
		mine = nil
	end
	if new and not was then
		task.spawn(watch)
	end
end

function TaxiGuest.init()
	local function other(kind: string)
		return function(who: Player, pos: Vector3)
			local car = carOf(who)
			local n = 0
			for _ in others do
				n += 1
			end
			if not car or others[who] or n >= 2 or Poses.low or not Poses.near((car.PrimaryPart :: BasePart).Position) then
				return
			end
			if kind == "alight" then
				others[who] = alight(who, pos, car, who.UserId % 1000) :: any
			else
				local foot = ground(pos)
				local s = make(who, "wait", pos, CFrame.lookAt(foot, foot + flat((car.PrimaryPart :: BasePart).Position - foot)), who.UserId % 1000)
				if s then
					board(s, car)
					others[who] = s
				end
			end
			if others[who] then
				run()
			end
		end
	end
	Poses.also.board = other("board")
	Poses.also.alight = other("alight")
	Players.PlayerRemoving:Connect(function(who)
		drop(others[who])
		others[who] = nil
	end)
end

return TaxiGuest
