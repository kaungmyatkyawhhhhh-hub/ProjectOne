--[[
	Jail (server, 26 Dec 2026; owner: "our jail is like underground somewhere and people dont even know"): the cells of the
	City Police station (places, clocks and lights: shared/JailData.lua; what you see: client/JailClient.lua). Alone on the
	server it is a game: three ways out through the real building, no computer guards.
	  * Jail.lock(player): arrested. On your feet in a cell; its door slides open after a few seconds (attribute CellOpen =
	    server time). Attributes: Lockup = server time of release, Bail, JailCell = the cell's number
	  * out: the time is up, bail, or a breakout = you stand outside the walls (or rode the supply truck to the road):
	    2 stars. Always your own car in front of the station
	  * seen by a camera or in the tower's lamp (SeenSeconds): back to the cell, the time runs on
	The server is the judge: the same clocks as the client, a little back in time (that player's ping), the lights a little
	smaller than drawn.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local JD = require(Shared:WaitForChild("JailData"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local Jail = {}

local ctx: any
local Police: any
local OnFoot: any
local event: RemoteEvent

local DT = 0.1
local LESS = 0.7 -- studs a light counts smaller than it is drawn

type Inmate = { free: number, bail: number, cell: number, moving: boolean, seen: number, left: boolean }
local inmates: { [Player]: Inmate } = {}

local walls = RaycastParams.new() -- the station's solid boxes: a camera doesn't see through a wall or a cupboard
walls.FilterType = Enum.RaycastFilterType.Include

-- the emptiest cell, and a place in it
local function pickCell(): number
	local count = { 0, 0, 0, 0 }
	for _, m in inmates do
		count[m.cell] += 1
	end
	local best = 1
	for i = 2, #JD.Cells do
		if count[i] < count[best] then
			best = i
		end
	end
	return best
end

local function standIn(m: Inmate): CFrame
	local n = 0
	for _, o in inmates do
		if o == m then
			break
		elseif o.cell == m.cell then
			n += 1
		end
	end
	local s = JD.Cells[m.cell].stand
	return JD.spot(s.X + (n % 3) * 2.4 - 1, s.Y + 3.1, s.Z - (n % 2) * 2.4, 1, 0) -- (facing the bars: the window with the city is behind you)
end

-- on your feet in the cell, no car; its door opens a little later
local function putIn(player: Player, m: Inmate)
	if m.moving then
		return
	end
	m.moving = true
	ctx.despawn(player)
	if inmates[player] == m and player.Parent then
		OnFoot.standUp(player, standIn(m))
		player:SetAttribute("CellOpen", workspace:GetServerTimeNow() + JD.DoorAfter)
	end
	m.seen = 0
	m.moving = false
end

function Jail.lock(player: Player)
	if inmates[player] or not JD.On then
		return
	end
	local profile = PlayerData.get(player)
	local bail = math.min(math.floor((if profile then profile.Cash else 0) * JD.BailFrac), JD.BailMost)
	local now = workspace:GetServerTimeNow()
	local m: Inmate = { free = now + JD.Seconds, bail = bail, cell = pickCell(), moving = true, seen = 0, left = false }
	inmates[player] = m
	player:SetAttribute("Bail", bail)
	player:SetAttribute("JailCell", m.cell)
	player:SetAttribute("CellOpen", now + 30)
	player:SetAttribute("Lockup", m.free)
	task.spawn(pcall, player.RequestStreamAroundAsync, player, standIn(m).Position, 5) -- (the cell is on its way while the banner is up)
	task.wait(1.5) -- (the BUSTED banner over the street first; the client fades out in this time)
	m.moving = false
	putIn(player, m)
end

-- a parking spot of a list with no car on it (all taken: the first, cars don't start inside each other for long)
function Jail.freeSpot(list: { CFrame }): CFrame
	for _, cf in list do
		local free = true
		for _, car in ctx.playerCars:GetChildren() do
			if car:IsA("Model") and (car:GetPivot().Position - cf.Position).Magnitude < 10 then
				free = false
				break
			end
		end
		if free then
			return cf
		end
	end
	return list[1]
end

-- out on the street in your own car
local function release(player: Player, how: string)
	local m = inmates[player]
	if not m or m.left then
		return
	end
	m.left = true
	inmates[player] = nil
	for _, a in { "Lockup", "Bail", "JailCell", "CellOpen" } do
		player:SetAttribute(a, nil)
	end
	event:FireClient(player, { kind = "free", how = how })
	local profile = PlayerData.get(player)
	local id = profile and (if profile.Owned[profile.Selected] then profile.Selected else next(profile.Owned))
	if id then
		ctx.setSpawnAt(player, Jail.freeSpot(JD.Exits))
		ctx.spawnCar(player, id)
	end
	if how == "breakout" and player.Parent then
		Police.setWanted(player, JD.BreakoutStars, "breakout")
		ctx.note(player, "breakouts", 1)
	end
end

function Jail.bail(player: Player): any
	local m = inmates[player]
	local profile = PlayerData.get(player)
	if not m or m.moving or m.left or not profile or profile.Cash < m.bail then
		return { ok = false }
	end
	PlayerData.addCash(player, -m.bail)
	task.spawn(release, player, "bail")
	return { ok = true }
end

-- seen: the picture goes red on their screen, then the cell again
local function caught(player: Player, m: Inmate)
	m.moving = true
	event:FireClient(player, { kind = "spotted" })
	task.wait(0.7)
	local character = player.Character
	if inmates[player] == m and character and character:FindFirstChild("HumanoidRootPart") then
		character:PivotTo(standIn(m))
		player:SetAttribute("CellOpen", workspace:GetServerTimeNow() + JD.DoorAgain)
	end
	task.wait(0.4)
	m.seen = 0
	m.moving = false
end

local function sees(t: number, p: Vector3, world: Vector3, zone: string): boolean
	if zone == "yard" then
		return JD.lampSees(t, p, LESS)
	end
	for _, c in JD.Cams do
		if JD.camSees(c, t, p, LESS) then
			local from = JD.Frame:PointToWorldSpace(c.at)
			return workspace:Raycast(from, world - from, walls) == nil
		end
	end
	return false
end

local function step()
	local now = workspace:GetServerTimeNow()
	for player, m in inmates do
		if m.moving then
			continue
		end
		if now >= m.free then
			task.spawn(release, player, "time")
			continue
		end
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		-- (nobody leaves by a respawn or a car from a menu)
		if not root or ctx.getCar(player) then
			task.spawn(putIn, player, m)
			continue
		end
		-- (where they are now is where they were on their own screen this long ago)
		local t = now - math.clamp(player:GetNetworkPing(), 0, 0.4) - 0.1
		local p = JD.Frame:PointToObjectSpace(root.Position)
		local truck = JD.truck(t)
		if truck.riding and JD.inTruck(p, truck.z, 9) then
			m.seen = 0
			continue
		end
		if truck.round >= JD.Truck.Out and truck.round < JD.Truck.Back and JD.inTruck(p, truck.z, 6) then
			task.spawn(release, player, "breakout")
			continue
		end
		local zone = JD.zone(p)
		if zone == "out" and p.Y < 12 then
			task.spawn(release, player, "breakout")
		elseif zone == "far" then
			task.spawn(putIn, player, m)
		elseif sees(t, p, root.Position, zone) then
			m.seen += DT
			if m.seen >= JD.SeenSeconds then
				task.spawn(caught, player, m)
			end
		else
			m.seen = math.max(0, m.seen - DT / 2)
		end
	end
end

function Jail.init(c: any, police: any, crimeEvent: RemoteEvent)
	ctx, Police, event = c, police, crimeEvent
	OnFoot = require(script.Parent:WaitForChild("OnFoot"))
	Players.PlayerRemoving:Connect(function(player)
		inmates[player] = nil
	end)
	task.spawn(function()
		while #walls.FilterDescendantsInstances == 0 do -- (the map's part of it: tools/jail_kit/StationPlace.luau)
			local map = Config.mapRoot()
			local s = map and map:FindFirstChild("PoliceStation")
			local solid = s and s:FindFirstChild("Solid")
			if solid then
				walls.FilterDescendantsInstances = { solid }
			else
				task.wait(5)
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(DT)
			if next(inmates) then
				local ok, err = pcall(step)
				if not ok then
					warn("[CityLegends] Jail step:", err)
					task.wait(1)
				end
			end
		end
	end)
end

return Jail
