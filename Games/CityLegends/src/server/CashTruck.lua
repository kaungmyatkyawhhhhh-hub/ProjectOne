--[[
	CashTruck (server, 26 Dec 2026): a van with cash drives down Kabar Aye Pagoda Road every few minutes (numbers:
	shared/RobData.Truck, way: shared/TruckPath, looks: client/TruckClient). Nobody sits in it to fight: the danger is the
	road at speed, the stars and the bag you carry.
	  * shoot at it from your car (server/Guns). The lock on its back doors jumps left, right, middle: a shot from the lane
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

local function hit(player: Player, power: number): (number, number, boolean)
	if openAt then
		return 0, T.Shots, false
	end
	-- (a quarter of a second ago counts too: his shot takes that long to get here)
	local car = Rob.rootOf(player)
	local good = car ~= nil and (TruckPath.lined(now(), car.Position) or TruckPath.lined(now() - 0.25, car.Position))
	if good then
		power *= T.SpotPower
	end
	local t = os.clock()
	if t - lastHit > T.Mend then
		strength = T.Shots
	end
	lastHit = t
	strength -= power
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
		end
	end
	return math.max(0, strength), T.Shots, good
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
			if ((player:GetAttribute("Loot") :: number?) or 0) >= Config.Bank.MaxLoot then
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

local function finish()
	workspace:SetAttribute("TruckStart", nil)
	workspace:SetAttribute("TruckOpen", nil)
	openAt = nil
end

local route = 0
local function start(t: number)
	route = route % #T.Routes + 1
	strength, lastHit, dropped, openAt = T.Shots, 0, 0, nil
	table.clear(crew)
	workspace:SetAttribute("TruckOpen", nil)
	workspace:SetAttribute("TruckRoute", route)
	workspace:SetAttribute("TruckStart", t + T.Warn)
end

function CashTruck.init(_ctx: any, police: any)
	Police = police
	if not Rob.on("Truck") or not Guns.on() or Config.activeMap() ~= "Yangon" then
		return
	end
	push = _ctx.remote("RemoteEvent", "TruckPush")
	Guns.target("truck", {
		at = function(): Vector3?
			local pos, _, sps = TruckPath.now(now())
			-- (not while it still waits, and not where the road passes a pagoda)
			return if pos and sps > 0 and not openAt and not HolyPlaces.at(pos) then pos + Vector3.new(0, 4, 0) else nil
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
	Players.PlayerRemoving:Connect(function(player)
		crew[player], lastPos[player] = nil, nil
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
		while true do
			task.wait(0.15)
			local t = now()
			local ok, err = pcall(function()
				if t >= nextAt then
					nextAt = t + T.Every
					workspace:SetAttribute("TruckNext", nextAt)
					start(t)
				end
				local pos, dir = TruckPath.now(t)
				if pos then
					if openAt and dropped < T.Bags and t >= openAt + 0.4 + dropped * T.BagEvery then
						drop(pos, dir)
					end
				elseif workspace:GetAttribute("TruckStart") then
					finish()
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
