--[[
	CashTruck (server, 26 Dec 2026): a van with cash drives down Kabar Aye Pagoda Road every few minutes (numbers:
	shared/RobData.Truck, way: shared/TruckPath, looks: client/TruckClient). Nobody sits in it to fight: the danger is the
	road at speed, the stars and the bag you carry.
	  * (1 Jan 2027, no gun needed) hook your car on from close behind (remote TruckCall) and stay behind it: the cable pulls the doors
	open, twice as fast in the lane of light that jumps over the road (RobData.Truck.Hook). With a cable on it runs; when the cable
	tears it slows down again and the doors stay as far open as they were. Attribute Hooked on the player, TruckDoors 1..0 on workspace
	  * a call somebody paid for (shared/Shop.Truck, profile.Rewards.TruckCalls) sends the next one at once, for everybody
	  * or, where guns are on, shoot at it from your car (server/Guns). The lock on its back doors jumps left, right, middle: a shot from the lane
	behind it counts three times (TruckPath.lined). Then the doors break: every couple of seconds a bag falls on the road
	  * each player who hit it has his own bags: two robbers take nothing from each other
	  * drive over a bag = it is in your loot. Bags lie there for half a minute
	Remote: TruckPush { kind = "open" | "bag" | "got" }.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local T = require(Shared:WaitForChild("RobData")).Truck
local TruckPath = require(Shared:WaitForChild("TruckPath"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))
local Luxe = require(script.Parent:WaitForChild("Luxe"))
local Rob = require(script.Parent:WaitForChild("Rob"))
local Guns = require(script.Parent:WaitForChild("Guns"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local CashTruck = {}

local rng = Random.new()
local Police: any
local push: RemoteEvent

type Bag = { id: number, pos: Vector3, ends: number, got: { [Player]: boolean } }
local bags: { Bag } = {}
local bagId = 0
local strength, lastHit = T.Shots, 0
local openAt: number? = nil
local dropped = 0
local crew: { [Player]: boolean } = {} -- who hit this truck
local lastPos: { [Player]: Vector3 } = {}

local function now(): number
	return workspace:GetServerTimeNow()
end

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- how close the way from a to b comes to p (at 100 studs/s a car moves 20 studs between two looks)
local function passed(a: Vector3, b: Vector3, p: Vector3): number
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local l = d.Magnitude
	if l < 0.1 or l > 120 then
		return flat(b, p)
	end
	local k = math.clamp(Vector3.new(p.X - a.X, 0, p.Z - a.Z):Dot(d) / (l * l), 0, 1)
	return flat(a:Lerp(b, k), p)
end

local hooked: { [Player]: number } = {} -- s the cable has been too long
local function unhook(player: Player, torn: boolean?)
	if hooked[player] then
		hooked[player] = nil
		player:SetAttribute("Hooked", nil)
		if torn then
			push:FireClient(player, { kind = "torn" })
		end
	end
end

-- sure = it is in the lane already (the cable asked)
local function hit(player: Player, power: number, sure: boolean?): (number, number, boolean)
	if openAt then
		return 0, T.Shots, false
	end
	-- (a quarter of a second ago counts too: his shot takes that long to get here)
	local car = Rob.rootOf(player)
	local good = car ~= nil and (TruckPath.lined(now(), car.Position) or TruckPath.lined(now() - 0.25, car.Position))
	if good and not sure then
		power *= T.SpotPower
	end
	local t = os.clock()
	if t - lastHit > T.Mend then
		strength = T.Shots
	end
	lastHit = t
	strength -= power
	local share = math.ceil(math.clamp(strength / T.Shots, 0, 1) * 20) / 20
	if workspace:GetAttribute("TruckDoors") ~= share then
		workspace:SetAttribute("TruckDoors", share)
	end
	if not crew[player] then
		crew[player] = true
		Police.setWanted(player, math.max(Police.getWanted(player), T.Stars), "truck")
		local root = Rob.rootOf(player);
		(Police.robbed :: any)("truck", player, "Cash truck", root and root.Position)
	end
	if strength <= 0 then
		openAt = now()
		workspace:SetAttribute("TruckOpen", openAt)
		for p in crew do
			push:FireClient(p, { kind = "open" })
			unhook(p)
		end
	end
	return math.max(0, strength), T.Shots, good
end

-- how far he is from it, and how far behind it on the road, in a car (nil: not at all)
local function behind(player: Player, t: number): (number?, number)
	local pos, dir, _, gone = TruckPath.now(t)
	local root = Rob.rootOf(player)
	if not pos or gone <= 0 or not root or player.Character or math.abs(root.Position.Y - pos.Y) > 14 then
		return nil, 0
	end
	return flat(pos, root.Position), (pos - root.Position):Dot(dir)
end

local function hook(player: Player)
	local t = now()
	local far, back = behind(player, t)
	local pos = TruckPath.now(t)
	if openAt or hooked[player] or not far or back <= 4 or far > T.Hook.Near + 14 or not pos or HolyPlaces.at(pos) or player:GetAttribute("Officer") or player:GetAttribute("Guide") or not Police.mayRob(player) then
		return
	elseif ((player:GetAttribute("Loot") :: number?) or 0) >= Rob.cap(player) then
		Luxe.fire(player, { kind = "full" })
		return
	end
	hooked[player] = 0
	player:SetAttribute("Hooked", true)
	hit(player, 0) -- (from here on it is a robbery: the stars, the police hear of it)
end

local function pull(player: Player, dt: number)
	local t = now()
	local far, back = behind(player, t)
	local slack = if far and far < T.Hook.Hold then 0 else hooked[player] + dt
	hooked[player] = slack
	if openAt or not far or far > T.Hook.Hold * 2 or slack > T.Hook.Slack or player:GetAttribute("Officer") or player:GetAttribute("Lockup") then
		unhook(player, not openAt)
		return
	end
	local root = Rob.rootOf(player)
	if root and back > 0 and far < T.Hook.Close and TruckPath.beside(t, root.Position) <= T.Hook.Side then
		local lit = TruckPath.lined(t, root.Position) or TruckPath.lined(t - 0.25, root.Position)
		hit(player, T.Shots / T.Hook.Seconds * dt * (if lit then T.Hook.Light else 1), true)
	end
end

-- a truck somebody paid for: out of his save the moment it starts
local function called(): boolean
	for _, p in Players:GetPlayers() do
		local profile = PlayerData.get(p) :: any
		local d = profile and profile.Loaded and profile.Rewards
		if d and (d.TruckCalls or 0) > 0 then
			d.TruckCalls -= 1
			PlayerData.saveSoon(p)
			return true
		end
	end
	return false
end

local function drop(pos: Vector3, dir: Vector3)
	local near = false
	for p in crew do
		local root = if p.Parent then Rob.rootOf(p) else nil
		near = near or (root ~= nil and flat(root.Position, pos) < T.Near)
	end
	if not near then
		return
	end
	dropped += 1
	bagId += 1
	local side = dir:Cross(Vector3.yAxis).Unit
	local b: Bag = { id = bagId, pos = pos - dir * 11 + side * rng:NextNumber(-5, 5), ends = now() + T.BagLife, got = {} }
	table.insert(bags, b)
	for p in crew do
		push:FireClient(p, { kind = "bag", id = b.id, pos = b.pos, ends = b.ends })
	end
end

local function collect(player: Player)
	local root = Rob.rootOf(player)
	if not root then
		lastPos[player] = nil
		return
	end
	local here = root.Position
	local before = lastPos[player] or here
	lastPos[player] = here
	for _, b in bags do
		if not b.got[player] and math.abs(b.pos.Y - here.Y) < 14 and passed(before, here, b.pos) < T.BagR and not player:GetAttribute("Officer") and Police.mayRob(player) then
			if ((player:GetAttribute("Loot") :: number?) or 0) >= Rob.cap(player) then
				b.got[player] = true -- (said once a bag)
				Luxe.fire(player, { kind = "full" })
				return
			end
			b.got[player] = true
			local total, added = Rob.addLoot(player, Luxe.levelBoost(player, rng:NextInteger(T.Min, T.Max)), Config.Bank.MaxLoot, true, "truck")
			push:FireClient(player, { kind = "got", id = b.id, amount = added, total = total })
		end
	end
end

local speed = T.Sps
-- from here on it drives that fast (every player's game works its place out from this: shared/TruckPath)
local function drive(t: number, sps: number)
	local s = TruckPath.along(t)
	local started = workspace:GetAttribute("TruckStart") :: number
	speed = sps
	workspace:SetAttribute("TruckRun", Vector3.new(s or 0, t - started, sps))
end

-- somebody who robs it is near
local function robbed(pos: Vector3): boolean
	for p in crew do
		local root = if p.Parent and not p:GetAttribute("Lockup") then Rob.rootOf(p) else nil
		if root and flat(root.Position, pos) < T.Near then
			return true
		end
	end
	return false
end

local endAt: number? = nil -- since when it stands at the end of its way
local function finish()
	endAt = nil
	workspace:SetAttribute("TruckStart", nil)
	workspace:SetAttribute("TruckRun", nil)
	workspace:SetAttribute("TruckOpen", nil)
	workspace:SetAttribute("TruckDoors", nil)
	openAt = nil
	for p in hooked do
		unhook(p)
	end
end

local route = 0
local function start(t: number)
	route = route % #T.Routes + 1
	strength, lastHit, dropped, openAt = T.Shots, 0, 0, nil
	table.clear(crew)
	workspace:SetAttribute("TruckOpen", nil)
	workspace:SetAttribute("TruckRoute", route)
	workspace:SetAttribute("TruckRun", Vector3.new(0, 0, T.Sps))
	speed = T.Sps
	workspace:SetAttribute("TruckStart", t + T.Warn)
end

function CashTruck.init(_ctx: any, police: any)
	Police = police
	if not Rob.on("Truck") or Config.activeMap() ~= "Yangon" then
		return
	end
	push = _ctx.remote("RemoteEvent", "TruckPush")
	local call: RemoteEvent = _ctx.remote("RemoteEvent", "TruckCall")
	call.OnServerEvent:Connect(hook)
	if Guns.on() then
		Guns.target("truck", {
			at = function(): Vector3?
				local pos, _, _, gone = TruckPath.now(now())
				-- (not while it still waits, and not where the road passes a pagoda)
				return if pos and gone > 0 and not openAt and not HolyPlaces.at(pos) then pos + Vector3.new(0, 4, 0) else nil
			end,
			radius = 6,
			range = T.Range,
			car = true,
			hit = hit,
			may = function(player: Player): boolean
				local pos, dir = TruckPath.now(now())
				local root = Rob.rootOf(player)
				-- (its back doors: from behind)
				return pos ~= nil and root ~= nil and (root.Position - pos):Dot(dir) < 0 and not player:GetAttribute("Officer")
			end,
		})
	end
	Players.PlayerRemoving:Connect(function(player)
		crew[player], lastPos[player], hooked[player] = nil, nil, nil
	end)
	local nextAt = now() + T.First
	workspace:SetAttribute("TruckNext", nextAt)
	task.spawn(function()
		-- (27 Dec: its road comes out of the whole city's lanes, 5 s of work on a busy machine: not inside the server's start)
		task.wait(3)
		if not TruckPath.way(1) then
			workspace:SetAttribute("TruckNext", nil)
			return
		end
		local calls = now() + 20
		while true do
			task.wait(0.15)
			local t = now()
			local ok, err = pcall(function()
				if not workspace:GetAttribute("TruckStart") and #bags == 0 and t >= calls then
					calls = t + 3
					if called() then
						nextAt = t
					end
				end
				for p in hooked do
					pull(p, 0.15)
				end
				if t >= nextAt then
					nextAt = t + T.Every
					workspace:SetAttribute("TruckNext", nextAt)
					start(t)
				end
				local pos, dir, sps, gone = TruckPath.now(t)
				if pos and sps > 0 then
					local want = if openAt then T.Open elseif next(hooked) then T.Run else T.Sps
					if want ~= speed then
						drive(t, speed + math.clamp(want - speed, -T.Turn * 0.15, T.Turn * 0.15))
					end
				elseif pos and gone > 0 then
					endAt = endAt or t
					if t - (endAt :: number) > T.Stay or (openAt and dropped >= T.Bags) or not robbed(pos) then
						finish()
						pos = nil
					end
				end
				if pos then
					if openAt and dropped < T.Bags and t >= openAt + 0.4 + dropped * T.BagEvery then
						drop(pos, dir)
					end
				end
				for i = #bags, 1, -1 do
					if t > bags[i].ends then
						table.remove(bags, i)
					end
				end
				if #bags > 0 then
					for p in crew do
						collect(p)
					end
				end
			end)
			if not ok then
				warn("[CityLegends] CashTruck:", err)
				task.wait(1)
			end
		end
	end)
end

return CashTruck
