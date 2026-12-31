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
	  * out: the time is up, bail (straight into your own car), or a breakout = you stand outside the walls (or rode the supply
	    truck to the road, or the cable down) ON YOUR FEET, and your car stands empty a few steps away (1 Jan 2027: before, the
	    screen went black and you sat in it). With police players on, BreakoutStars and they hear where; else free at once
	  * Jail.onOut(player, way) = somebody is out ("drain" | "cable" | "truck" | "gate" | "breakout" | "time" | "bail"):
	    for others to put their function in
	  * Jail.call (remote CrimeCall): "bail", and what hands do: "pull" the drain's lid, take the "cable" or the key "card" of a
	    police player who turns his back
	  * his fists (server/Punch.onHit): the power box = dark, every gate open; the lock of the kitchen's back gate
	  * hidden in the truck's box: it leaves once (workspace attribute PrisonTruck). Nothing else in here runs on a clock
	  * seen by a camera or in a lamp (SeenSeconds): the alarm (attribute PrisonAlarm = server time it ends): a siren, the police
	    hear it, and nothing opens for him until he was out of the light for AlarmSeconds. Never back to the cell for it (only in
	    the station's small jail, which has no alarm)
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
local Punch: any
local box: BasePart?, lock: BasePart? = nil, nil -- the power box and the kitchen gate's lock: what fists can break
local toldAt = -1e9 -- (the police heard of an alarm)
local event: RemoteEvent

local DT = 0.1
local LESS = 0.7 -- studs a light counts smaller than it is drawn
local RUN, JUMP = 32, 60 -- studs a second he can cover, studs a bad line may jump at once

-- last = where he was (station's frame; nil: anywhere next), room = studs he may still go now, ride = when he took the cable,
-- pulls = how many so far, handAt = when the last one was; alarm = until when; hid = s in the truck's box; card = he has a key card
type Inmate = {
	free: number, bail: number?, cell: number, place: number, moving: boolean, seen: number, left: boolean, start: boolean,
	last: Vector3?, room: number, ride: number?, pulls: number, handAt: number, alarm: number, hid: number, card: boolean,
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
	m.seen, m.last, m.room, m.pulls, m.hid, m.alarm, m.card = 0, nil, JUMP, 0, 0, 0, false
	player:SetAttribute("PrisonAlarm", nil)
	player:SetAttribute("PrisonCard", nil)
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
		last = nil, room = JUMP, ride = nil, pulls = 0, handAt = 0, alarm = 0, hid = 0, card = false,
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

-- out: with a breakout on your own feet, your car stands there; else on the street in your own car
local function release(player: Player, how: string, way: string?)
	local m = inmates[player]
	if not m or m.left then
		return
	end
	m.left = true
	inmates[player] = nil
	for _, a in { "Lockup", "Bail", "JailCell", "CellOpen", "PrisonRide", "JailFirst", "PrisonAlarm", "PrisonCard" } do
		player:SetAttribute(a, nil)
	end
	-- (27 Dec) out = a civilian again. With police players on they look for him first, else he is free at once: alone a hunt
	-- would only be a clock. Never on a first visit
	local hunted = how == "breakout" and JD.BreakoutStars > 0 and not m.start and policeOn(player)
	event:FireClient(player, { kind = "free", how = how, way = way, hunted = hunted })
	local spot = Jail.freeSpot(if way and JD.CarsBy and JD.CarsBy[way] then JD.CarsBy[way] else JD.Exits)
	local profile = PlayerData.get(player)
	local id = profile and (if profile.Owned[profile.Selected] then profile.Selected else next(profile.Owned))
	local walks = how == "breakout" and player.Character ~= nil
	if id then
		ctx.setSpawnAt(player, spot)
		if walks then
			task.spawn(ctx.spawnCar, player, id, { wait = true })
		else
			ctx.spawnCar(player, id)
		end
	end
	-- (no car came, a new player picks his first one now; or a slow line: never left standing inside the walls)
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if character and root and (walks or not ctx.getCar(player)) and JD.zone(JD.Frame:PointToObjectSpace(root.Position)) ~= "out" then
		character:PivotTo(spot * CFrame.new(if walks then 7 else 0, 3.1, 0)) -- (beside the car, not on it)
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
type Hand = (Player, Inmate, Vector3, number) -> { [string]: any }
local hand: { [string]: Hand } = {}

-- a heave at the drain's lid
hand.pull = function(_player, m, p, now)
	local G = JD.Grate
	if JD.lidOpen(now) > 0.5 then
		return { ok = true, n = G.Pulls, open = true }
	elseif (p - G.At).Magnitude > G.Reach or now - m.handAt < G.Quickest then
		return { ok = false, n = m.pulls }
	end
	if now - m.handAt > G.Rest then
		m.pulls = 0
	end
	m.pulls, m.handAt = m.pulls + 1, now
	local n = m.pulls
	if n >= G.Pulls then
		m.pulls = 0
		workspace:SetAttribute("PrisonGrate", now)
	end
	return { ok = true, n = n, open = n >= G.Pulls }
end

-- the key card of a police player on foot, taken from right behind his back
local lostAt: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
hand.card = function(player, m, p, now)
	local C = JD.Card
	if m.card then
		return { ok = false }
	end
	for _, o in Players:GetPlayers() do
		local character = o.Character
		local root = if o:GetAttribute("Officer") and character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		if root and now - (lostAt[o] or -1e9) > C.Again then
			local d = p - JD.Frame:PointToObjectSpace(root.Position)
			local look = JD.Frame:VectorToObjectSpace(root.CFrame.LookVector)
			if d.Magnitude < C.Reach and d.X * look.X + d.Z * look.Z < -C.Behind * d.Magnitude then
				lostAt[o] = now
				m.card = true
				player:SetAttribute("PrisonCard", true)
				event:FireClient(o, { kind = "cardgone" })
				return { ok = true }
			end
		end
	end
	return { ok = false }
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

function Jail.call(player: Player, what: any): any
	if what == "bail" then
		return Jail.bail(player)
	end
	local m, does = inmates[player], if type(what) == "string" then hand[what] else nil
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if not (m and does and root and JD.Grate) or m.moving or m.ride or workspace:GetServerTimeNow() < m.alarm then
		return { ok = false }
	end
	return does(player, m, JD.Frame:PointToObjectSpace(root.Position), workspace:GetServerTimeNow())
end

-- what his fists do (server/Punch): the power box, the kitchen's lock. false = the punch doesn't count
local function punched(player: Player, thing: Instance, left: number?): boolean?
	local m = inmates[player]
	local now = workspace:GetServerTimeNow()
	if not m or m.moving or m.ride or now < m.alarm then
		return false
	end
	if thing == box then
		if JD.fuseLeft(now) > 0 then
			return false
		elseif left == 0 then
			workspace:SetAttribute("PrisonDark", now)
			task.delay(JD.Fuse.Again, thing.SetAttribute, thing, "Hits", nil)
		end
	elseif left == 0 then
		workspace:SetAttribute("PrisonKitchen", now)
		task.delay(JD.Lock.Stay, thing.SetAttribute, thing, "Hits", nil)
	end
	return nil
end

-- in the light too long: the siren; the police hear it (not more than once in 20 s). He stays where he is
local function alarm(player: Player, m: Inmate, now: number)
	if now > m.alarm then
		event:FireClient(player, { kind = "alarm" })
		if now - toldAt > 20 then
			toldAt = now
			for _, p in Players:GetPlayers() do
				if p ~= player and p:GetAttribute("Officer") then
					event:FireClient(p, { kind = "prisonalarm" })
				end
			end
		end
	elseif m.alarm - now > JD.AlarmSeconds - 0.4 then
		return -- (he still stands in it: written about twice a second)
	end
	m.alarm = now + JD.AlarmSeconds
	player:SetAttribute("PrisonAlarm", m.alarm)
end

-- everybody with a key card: the gate he is at opens (PrisonData.cardAt)
local function cards(now: number)
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("Officer") or p:GetAttribute("PrisonCard") then
			local character, car = p.Character, ctx.getCar(p)
			local at = if character then character:FindFirstChild("HumanoidRootPart") else car and car.PrimaryPart
			if at then
				JD.cardAt(JD.Frame:PointToObjectSpace(at.Position), now)
			end
		end
	end
end

-- seen in the station's small jail: the picture goes red on their screen, then the cell again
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
	if JD.cardAt then
		cards(now)
	end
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
		-- (hidden in its box: it goes, once; asked at the real time, or a slow line starts it again and again)
		m.hid = if truck.idle and JD.truckRound(JD.Truck, now) < 0 and now >= m.alarm and JD.inTruck(p, truck.z, -0.3) then m.hid + DT else 0
		if m.hid >= 0.4 then
			m.hid = 0
			workspace:SetAttribute("PrisonTruck", now)
		end
		if truck.riding and JD.inTruck(p, truck.z, 9) then
			m.seen, m.last = 0, nil
			continue
		end
		if truck.round >= JD.Truck.Out and truck.round < JD.Truck.Gone and JD.inTruck(p, truck.z, 6) then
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
			m.seen = math.min(m.seen + DT, JD.SeenSeconds + 0.2)
			if m.seen >= JD.SeenSeconds and not m.start then
				if JD.AlarmSeconds then
					alarm(player, m, now)
				else
					task.spawn(caught, player, m)
				end
			end
		else
			m.seen = math.max(0, m.seen - DT / 2)
		end
	end
end

-- what fists can break (the map has the power box's solid box already; the lock is a small unseen part at the kitchen's gate)
local function breakables(home: Instance, solid: Instance)
	local b = solid:FindFirstChild(JD.Fuse.Box) :: BasePart?
	if b then
		b.Material = Enum.Material.Metal -- (unseen: only how it sounds)
		b:SetAttribute("Need", JD.Fuse.Need)
		b:AddTag("Punchable")
		box = b
	else
		warn("[CityLegends] Jail: no " .. JD.Fuse.Box .. " in the prison: nobody can put the lights out")
	end
	local L = Instance.new("Part")
	L.Name, L.Size, L.CFrame = "KitchenLock", JD.Lock.Size, JD.Frame * CFrame.new(JD.Lock.At)
	L.Anchored, L.CanCollide, L.CanTouch, L.CanQuery, L.CastShadow, L.Transparency = true, false, false, false, false, 1
	L.Material = Enum.Material.Metal
	L:SetAttribute("Need", JD.Lock.Need)
	L:AddTag("Punchable")
	L.Parent = home
	lock = L
end

function Jail.init(c: any, police: any, crimeEvent: RemoteEvent)
	ctx, Police, event = c, police, crimeEvent
	OnFoot = require(script.Parent:WaitForChild("OnFoot"))
	Players.PlayerRemoving:Connect(function(player)
		inmates[player] = nil
	end)
	Punch = require(script.Parent:WaitForChild("Punch"))
	local before = Punch.onHit
	Punch.onHit = function(player: Player, thing: Instance, left: number?): boolean?
		if thing == box or thing == lock then
			return punched(player, thing, left)
		end
		return if before then before(player, thing, left) else nil
	end
	task.spawn(function()
		local tries = 0
		while #walls.FilterDescendantsInstances == 0 do -- (the map's part of it: tools/prison_kit/PrisonPlace.luau, tools/jail_kit/StationPlace.luau)
			local map = Config.mapRoot()
			local s = map and map:FindFirstChild(JD.Model)
			local solid = s and s:FindFirstChild("Solid")
			if solid then
				walls.FilterDescendantsInstances = { solid }
				if JD.Lock then
					breakables(s :: Instance, solid)
				end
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
