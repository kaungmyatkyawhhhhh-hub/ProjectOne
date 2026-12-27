--[[
	Jail (server, 26 Dec 2026; owner: "our jail is like underground somewhere and people dont even know"; 27 Dec: "it should be
	like jailbreak ... the prisoners can escape"): the judge of the prison. Places, clocks and lights: shared/PrisonData.lua
	(or JailData.lua: the station's four cells, Config.BigPrison = false); what you see: client/JailClient.lua.
	Alone on the server it is a game: ways out through the real building, no computer guards.
	  * Jail.lock(player, how): on your feet in a cell; its door slides open after a few seconds (attribute CellOpen = server
	    time). Attributes: Lockup = server time of release, JailCell = the cell's number, Bail = what it costs (nil: no bail),
	    PrisonRide = server time he took the cable's handle
	      how = nil      arrested: the BUSTED banner first, bail, free after Seconds
	      how = "start"  his very first visit (server/Round): straight in, no bail, out after StartSeconds at the latest, no
	                     light sends him back, one way shown (attribute JailFirst)
	  * out: the time is up, bail, or a breakout = you stand outside the walls (or rode the supply truck to the road, or the
	    cable down): with police players on, BreakoutStars and they hear where; else free at once. Always your own car, outside the way you took
	  * Jail.onOut(player, way) = somebody is out ("drain" | "cable" | "truck" | "gate" | "breakout" | "time" | "bail"):
	    for others to put their function in
	  * Jail.call (remote CrimeCall): "bail", and what hands do: "pull" the drain's lid, a "fuse", the "cable"
	  * seen by a camera or in a lamp (SeenSeconds): back to the cell, the time runs on
	The server is the judge: the same clocks as the client, a little back in time (that player's ping), the lights a little
	smaller than drawn; a jump through a shut gate is taken back.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local JD = require(Shared:WaitForChild(if Config.BigPrison then "PrisonData" else "JailData")) :: any
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local Jail = {}

local ctx: any
local Police: any
local OnFoot: any
local event: RemoteEvent

local DT = 0.1
local LESS = 0.7 -- studs a light counts smaller than it is drawn
local RUN, JUMP = 32, 60 -- studs a second he can cover, studs a bad line may jump at once

-- last = where he was (station's frame; nil: anywhere next), room = studs he may still go now, ride = when he took the cable,
-- pulls, fuses = how many so far, handAt = when the last one was
type Inmate = {
	free: number, bail: number?, cell: number, place: number, moving: boolean, seen: number, left: boolean, start: boolean,
	last: Vector3?, room: number, ride: number?, pulls: number, fuses: number, handAt: number,
}
local inmates: { [Player]: Inmate } = {}

local walls = RaycastParams.new() -- the station's solid boxes: a camera doesn't see through a wall or a cupboard
walls.FilterType = Enum.RaycastFilterType.Include

-- the emptiest cell
local function pickCell(): number
	local count = table.create(#JD.Cells, 0)
	for _, m in inmates do
		count[m.cell] += 1
	end
	local best: number? = nil
	for i = 1, #count do
		local c = if JD.CellOrder then JD.CellOrder[i] else i
		if not best or count[c] < count[best] then
			best = c
		end
	end
	return best :: number
end

-- ...the first place in it that nobody has
local function pickPlace(cell: number): number
	local taken = {}
	for _, o in inmates do
		if o.cell == cell then
			taken[o.place] = true
		end
	end
	local n = 0
	while taken[n] do
		n += 1
	end
	return n
end

local function standIn(m: Inmate): CFrame
	return JD.standAt(m.cell, m.place)
end

-- a new beginning in the cell: nothing half done
local function fresh(player: Player, m: Inmate)
	m.seen, m.last, m.room, m.pulls, m.fuses = 0, nil, JUMP, 0, 0
	if m.ride then
		m.ride = nil
		player:SetAttribute("PrisonRide", nil)
	end
end

-- on your feet in the cell, no car; its door opens a little later
local function putIn(player: Player, m: Inmate)
	if m.moving then
		return
	end
	m.moving = true
	fresh(player, m)
	ctx.despawn(player)
	if inmates[player] == m and player.Parent then
		OnFoot.standUp(player, standIn(m))
	end
	if inmates[player] == m and player.Parent then -- (standUp waits for the character)
		if m.start then -- (his time runs from here: on a slow line the avatar took half a minute)
			m.free = workspace:GetServerTimeNow() + (JD.StartSeconds or 300)
			player:SetAttribute("Lockup", m.free)
		end
		player:SetAttribute("CellOpen", workspace:GetServerTimeNow() + (if m.start then JD.StartDoor or 2 else JD.DoorAfter))
	end
	m.moving = false
end

function Jail.lock(player: Player, how: string?)
	if inmates[player] or not JD.On then
		return
	end
	local start = how == "start"
	local profile = PlayerData.get(player)
	local bail = if start then nil else math.min(math.floor((if profile then profile.Cash else 0) * JD.BailFrac), JD.BailMost)
	local now = workspace:GetServerTimeNow()
	local cell = pickCell()
	local m: Inmate = {
		free = now + (if start then JD.StartSeconds or 300 else JD.Seconds), bail = bail, cell = cell, place = pickPlace(cell), moving = true, seen = 0, left = false, start = start,
		last = nil, room = JUMP, ride = nil, pulls = 0, fuses = 0, handAt = 0,
	}
	inmates[player] = m
	player:SetAttribute("Bail", bail)
	player:SetAttribute("JailFirst", if start then true else nil)
	player:SetAttribute("JailCell", m.cell)
	player:SetAttribute("CellOpen", now + 30)
	player:SetAttribute("Lockup", m.free)
	task.spawn(pcall, player.RequestStreamAroundAsync, player, standIn(m).Position, 5) -- (the cell is on its way while the banner is up)
	if not start then
		task.wait(1.5) -- (the BUSTED banner over the street first; the client fades out in this time)
	end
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

-- (for others: server/Round.lua puts its own function here)
Jail.onOut = function(_player: Player, _way: string) end

-- the police hear it: who, which way, where (client/JailClient)
local function tellPolice(player: Player, way: string, at: Vector3)
	for _, p in Players:GetPlayers() do
		if p ~= player and p:GetAttribute("Officer") then
			event:FireClient(p, { kind = "breakout", name = player.DisplayName, way = way, pos = at })
		end
	end
end

local function policeOn(but: Player): boolean
	for _, p in Players:GetPlayers() do
		if p ~= but and p:GetAttribute("Officer") then
			return true
		end
	end
	return false
end

-- out on the street in your own car
local function release(player: Player, how: string, way: string?)
	local m = inmates[player]
	if not m or m.left then
		return
	end
	m.left = true
	inmates[player] = nil
	for _, a in { "Lockup", "Bail", "JailCell", "CellOpen", "PrisonRide", "JailFirst" } do
		player:SetAttribute(a, nil)
	end
	-- (27 Dec) out = a civilian again. With police players on they look for him first, else he is free at once: alone a hunt
	-- would only be a clock. Never on a first visit
	local hunted = how == "breakout" and JD.BreakoutStars > 0 and not m.start and policeOn(player)
	event:FireClient(player, { kind = "free", how = how, way = way, hunted = hunted })
	local spot = Jail.freeSpot(if way and JD.CarsBy and JD.CarsBy[way] then JD.CarsBy[way] else JD.Exits)
	local profile = PlayerData.get(player)
	local id = profile and (if profile.Owned[profile.Selected] then profile.Selected else next(profile.Owned))
	if id then
		ctx.setSpawnAt(player, spot)
		ctx.spawnCar(player, id)
	end
	-- (no car came, a new player picks his first one now: never left standing inside the walls)
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if character and root and not ctx.getCar(player) and JD.zone(JD.Frame:PointToObjectSpace(root.Position)) ~= "out" then
		character:PivotTo(spot + Vector3.new(0, 3.1, 0))
	end
	if how == "breakout" and player.Parent then
		ctx.note(player, "breakouts", 1)
		if hunted then
			Police.setWanted(player, JD.BreakoutStars, "breakout")
		end
		if hunted and JD.CarsBy then -- (the big prison: its ways end in different places)
			tellPolice(player, way or how, spot.Position)
		end
	end
	Jail.onOut(player, way or how)
end

function Jail.bail(player: Player): any
	local m = inmates[player]
	local profile = PlayerData.get(player)
	if not m or m.moving or m.left or not m.bail or not profile or profile.Cash < m.bail then
		return { ok = false }
	end
	PlayerData.addCash(player, -m.bail)
	task.spawn(release, player, "bail")
	return { ok = true }
end

---------------------------------------------------------------------
-- What his hands do (only in the big prison). p = where he is, in the station's frame
---------------------------------------------------------------------
type Hand = (Player, Inmate, Vector3, number, any) -> { [string]: any }
local hand: { [string]: Hand } = {}

-- a pull at the drain's lid, at the moment t of his own screen: while the lamp was green
hand.pull = function(_player, m, p, now, t)
	local G = JD.Grate
	if JD.lidOpen(now) > 0.5 then
		return { ok = true, n = G.Pulls, open = true }
	elseif type(t) ~= "number" or not (t < now + 0.15 and t > now - 1.5) or (p - G.At).Magnitude > G.Reach then
		return { ok = false, n = m.pulls }
	end
	if t - m.handAt > 6 then
		m.pulls = 0
	end
	if t - m.handAt < G.Quickest or not JD.pullGood(t, 0.12) then
		return { ok = false, n = m.pulls }
	end
	m.pulls, m.handAt = m.pulls + 1, t
	local n = m.pulls
	if n >= G.Pulls then
		m.pulls = 0
		workspace:SetAttribute("PrisonGrate", now)
	end
	return { ok = true, n = n, open = n >= G.Pulls }
end

-- the i-th fuse handle down; the last one: everything is dark
hand.fuse = function(_player, m, p, now, i)
	local U = JD.Fuse
	if JD.fuseLeft(now) > 0 or (p - U.At).Magnitude > U.Reach then
		return { ok = false, n = 0 }
	end
	if i == 1 then -- (he let go and begins again)
		m.fuses = 0
	end
	if i ~= m.fuses + 1 or now - m.handAt < U.Quickest then
		return { ok = false, n = m.fuses }
	end
	m.fuses, m.handAt = i, now
	if i >= U.Handles then
		m.fuses = 0
		workspace:SetAttribute("PrisonDark", now)
	end
	return { ok = true, n = i, dark = i >= U.Handles }
end

-- the cable's handle: from now on the clock carries him (JD.cableAt), and lets him out at its end
hand.cable = function(player, m, p, now)
	if m.ride or JD.zone(p) ~= "roof" or (p - JD.Cable.Stand).Magnitude > JD.Cable.Reach then
		return { ok = false }
	end
	m.ride = now
	player:SetAttribute("PrisonRide", now)
	return { ok = true }
end

function Jail.call(player: Player, what: any, a: any): any
	if what == "bail" then
		return Jail.bail(player)
	end
	local m, does = inmates[player], if type(what) == "string" then hand[what] else nil
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if not (m and does and root and JD.Grate) or m.moving or m.ride then
		return { ok = false }
	end
	return does(player, m, JD.Frame:PointToObjectSpace(root.Position), workspace:GetServerTimeNow(), a)
end

-- seen: the picture goes red on their screen, then the cell again
local function caught(player: Player, m: Inmate)
	m.moving = true
	event:FireClient(player, { kind = "spotted" })
	task.wait(0.7)
	local character = player.Character
	if inmates[player] == m and character and character:FindFirstChild("HumanoidRootPart") then
		fresh(player, m)
		character:PivotTo(standIn(m))
		player:SetAttribute("CellOpen", workspace:GetServerTimeNow() + JD.DoorAgain)
	end
	task.wait(0.4)
	m.seen, m.last = 0, nil
	m.moving = false
end

local function sees(t: number, p: Vector3, world: Vector3, zone: string): boolean
	local kind, i = JD.lit(t, p, zone, LESS)
	if kind == "cam" then
		local from = JD.Frame:PointToWorldSpace(JD.Cams[i].at)
		return workspace:Raycast(from, world - from, walls) == nil
	end
	return kind ~= nil
end

-- through a shut gate, or further than legs go: back to where he was
local function cheats(m: Inmate, p: Vector3, t: number): boolean
	local last = m.last
	if last then
		local dx, dz = p.X - last.X, p.Z - last.Z
		m.room = math.min(JUMP, m.room + RUN * DT) - math.sqrt(dx * dx + dz * dz)
		if m.room < 0 or JD.blocked(last, p, t) then
			m.room = JUMP / 2
			return true
		end
	end
	m.last = p
	return false
end

local function step()
	local now = workspace:GetServerTimeNow()
	for player, m in inmates do
		if m.moving then
			continue
		end
		if now >= m.free and not m.ride then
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
		if m.ride then -- (on the cable: only the clock counts)
			if now - m.ride >= JD.Cable.Seconds then
				task.spawn(release, player, "breakout", "cable")
			end
			continue
		end
		-- (where they are now is where they were on their own screen this long ago)
		local t = now - math.clamp(player:GetNetworkPing(), 0, 0.4) - 0.1
		local p = JD.Frame:PointToObjectSpace(root.Position)
		local truck = JD.truck(t)
		if truck.riding and JD.inTruck(p, truck.z, 9) then
			m.seen, m.last = 0, nil
			continue
		end
		if truck.round >= JD.Truck.Out and truck.round < JD.Truck.Back and JD.inTruck(p, truck.z, 6) then
			task.spawn(release, player, "breakout", "truck")
			continue
		end
		if JD.blocked and cheats(m, p, t) then
			local body = character :: Model
			body:PivotTo(root.CFrame.Rotation + JD.Frame:PointToWorldSpace(m.last :: Vector3))
			continue
		end
		local zone = JD.zone(p)
		if zone == "out" and p.Y < 12 then
			-- (the big prison: only at the end of one of its ways, anything else is a hole in the wall)
			local way = if JD.wayOut then JD.wayOut(p) else nil
			if way or not JD.wayOut then
				task.spawn(release, player, "breakout", way)
			else
				task.spawn(putIn, player, m)
			end
		elseif zone == "far" then
			task.spawn(putIn, player, m)
		elseif sees(t, p, root.Position, zone) then
			m.seen += DT
			if m.seen >= JD.SeenSeconds and not m.start then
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
		local tries = 0
		while #walls.FilterDescendantsInstances == 0 do -- (the map's part of it: tools/prison_kit/PrisonPlace.luau, tools/jail_kit/StationPlace.luau)
			local map = Config.mapRoot()
			local s = map and map:FindFirstChild(JD.Model)
			local solid = s and s:FindFirstChild("Solid")
			if solid then
				walls.FilterDescendantsInstances = { solid }
			else
				tries += 1
				if tries == 6 then
					warn("[CityLegends] Jail: no " .. JD.Model .. " on the map: cameras look through walls")
				end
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
