--[[
	PlayerDots (server, 27 Dec 2026; owner: "make it so that u can see players on map"): where everybody is, for the round map
	and the big map (client/PlayerDots draws them, shared/DotData is the packet). The world streams in: a player far away has
	no body on your client. Off switch: Config.PlayerDots.On.
	  * once a second to everybody, twice a second to a player whose big map is open (remote DotsOpen: true / false; the first
	    one also says hello and gets the whole list)
	  * only who moved or changed side, and 2 s longer (a lost packet); nobody moves, or one player alone = nothing is sent
	  * the side: police = attribute Officer, prisoner = Lockup, wanted = Wanted above 0. A robber who shook the police off is
	    an ordinary player again, bag or not
	  * indoors (a roof close above and walls on three sides, on foot or in a slow car) his dot stays where he went in; the
	    prison is no secret
	Player attribute Dot = his number in the packets.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local DotData = require(Shared:WaitForChild("DotData"))

local PlayerDots = {}

local STEP = 0.5 -- s: the big map's beat; the round maps get every second one
local AGAIN = 4 -- steps a dot is still sent after its last change
local MOVED = 2 -- studs
local TURNED = 6 -- of 256
local GONE = 5 -- s without a car and a body (a car change takes less)
local SLOW = 20 -- studs/s: a faster car is not indoors
local ROOF, WALL = 30, 45 -- studs up and to the sides
local SIDES = { Vector3.new(WALL, 0, 0), Vector3.new(-WALL, 0, 0), Vector3.new(0, 0, WALL), Vector3.new(0, 0, -WALL) }

type Dot = { slot: number, x: number, z: number, h: number, flags: number, fresh: number, seen: number, at: Vector3?, inside: boolean }
local dots: { [Player]: Dot } = {}
local clients: { [Player]: { open: boolean, told: number } } = {}
local used: { [number]: boolean } = {}
local lastSlot, beat = 0, 0
local ctx: any
local event: UnreliableRemoteEvent
local call: RemoteEvent

-- (a slot that was just left comes back last: late packets name nobody)
local function newSlot(): number
	for _ = 1, 255 do
		lastSlot = lastSlot % 255 + 1
		if not used[lastSlot] then
			break
		end
	end
	used[lastSlot] = true
	return lastSlot
end

local function indoors(at: Vector3): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local skip: { Instance } = { ctx.playerCars }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(skip, p.Character)
		end
	end
	params.FilterDescendantsInstances = skip
	local from = at + Vector3.new(0, 1.5, 0)
	if not workspace:Raycast(from, Vector3.new(0, ROOF, 0), params) then
		return false
	end
	local n = 0
	for _, d in SIDES do
		if workspace:Raycast(from, d, params) then
			n += 1
		end
	end
	return n >= 3
end

local function sideOf(player: Player): (number, number)
	if player:GetAttribute("Officer") then
		return DotData.POLICE, 0
	elseif player:GetAttribute("Lockup") then
		return DotData.PRISON, 0
	end
	local stars = (player:GetAttribute("Wanted") :: number?) or 0
	return if stars > 0 then DotData.WANTED else DotData.FREE, stars
end

local function look(player: Player)
	local d = dots[player]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local foot = root ~= nil
	if not root then
		local car = ctx.getCar(player)
		root = car and car.PrimaryPart
	end
	local side, stars = sideOf(player)
	if not root then
		if d and d.flags < 128 and os.clock() - d.seen > GONE then
			d.flags, d.fresh = DotData.flags(side, stars, false, false, true), beat + AGAIN
		end
		return
	end
	local at = root.Position
	-- (the rays only when he moved)
	local was = d and d.at
	local inside = d ~= nil and d.inside
	if side == DotData.PRISON or not foot and root.AssemblyLinearVelocity.Magnitude > SLOW then
		inside = false
	elseif not was or (at - was).Magnitude >= MOVED then
		inside = indoors(at)
	end
	if not d then
		if inside then
			return -- (never seen outside yet)
		end
		d = { slot = newSlot(), x = 0, z = 0, h = 0, flags = -1, fresh = 0, seen = 0, at = nil, inside = false }
		dots[player] = d
		player:SetAttribute("Dot", d.slot)
	end
	d.seen, d.inside = os.clock(), inside
	if not was or (at - was).Magnitude >= MOVED then
		d.at = at
	end
	local flags = DotData.flags(side, stars, foot, inside, false)
	local new = flags ~= d.flags
	d.flags = flags
	if not inside then
		local x, z, h = math.floor(at.X + 0.5), math.floor(at.Z + 0.5), DotData.heading(root.CFrame.LookVector)
		local turn = math.abs((h - d.h + 128) % 256 - 128)
		if new or math.abs(x - d.x) >= MOVED or math.abs(z - d.z) >= MOVED or turn >= TURNED then
			d.x, d.z, d.h, new = x, z, h, true
		end
	end
	if new then
		d.fresh = beat + AGAIN
	end
end

local function step()
	beat += 1
	local list = Players:GetPlayers()
	if #list < 2 then
		return
	end
	local round = beat % 2 == 0
	local due = round
	for _, c in clients do
		due = due or c.open
	end
	if not due then
		return
	end
	local out: { Dot }, last = {}, nil :: Player?
	for _, p in list do
		look(p)
		local d = dots[p]
		if d and d.fresh >= beat and #out < DotData.MAX then
			table.insert(out, d)
			last = p
		end
	end
	if #out == 0 then
		return
	end
	local b = DotData.pack(beat, out)
	for client, c in clients do
		if (c.open or round) and not (#out == 1 and last == client) then
			event:FireClient(client, b)
		end
	end
end

local function tellAll(client: Player)
	local list = Players:GetPlayers()
	if #list < 2 then
		return
	end
	local out: { Dot } = {}
	for _, p in list do
		if not dots[p] then
			look(p)
		end
		if dots[p] and p ~= client and #out < DotData.MAX then
			table.insert(out, dots[p])
		end
	end
	if #out > 0 then
		call:FireClient(client, DotData.pack(beat, out))
	end
end

function PlayerDots.init(c: any)
	if not (Config.PlayerDots and Config.PlayerDots.On) then
		return
	end
	ctx = c
	event = ctx.remote("UnreliableRemoteEvent", "Dots")
	call = ctx.remote("RemoteEvent", "DotsOpen")
	call.OnServerEvent:Connect(function(player: Player, open: any)
		if type(open) ~= "boolean" or player.Parent == nil then
			return
		end
		local now = os.clock()
		local was = clients[player]
		clients[player] = { open = open, told = if was then was.told else -math.huge }
		if (open or not was) and now - clients[player].told >= 1 then
			clients[player].told = now
			tellAll(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		clients[player] = nil
		local d = dots[player]
		if d then
			used[d.slot] = nil
			dots[player] = nil
		end
	end)
	task.spawn(function()
		while true do
			task.wait(STEP)
			local ok, err = pcall(step)
			if not ok then
				warn("[CityLegends] PlayerDots:", err)
				task.wait(5)
			end
		end
	end)
end

return PlayerDots
