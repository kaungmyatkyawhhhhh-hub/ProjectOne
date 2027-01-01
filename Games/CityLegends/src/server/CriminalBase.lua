--[[
	CriminalBase (server, 1 Jan 2027, owner: "also make like a criminal base"). Numbers: shared/BaseData.lua, screen: client/BaseClient.lua.
	  doors    two roller doors that open by themselves for a robber who comes near, never for a police player outside. They stay
	           open a moment: a police car right behind him gets in too, and from inside they open for everybody
	  hidden   doors shut and no police player inside (attribute BaseSafe): nobody catches him through the wall (server/Crime).
	           "cool" = his stars run out faster (server/Police) and the bag may be paid; "wait" = a police player saw him go in, for BaseData.Wait s
	  the bag  Dropoff3: server/Bank pays it like at the other two, Rob.home puts the limited bonus on top and counts the trophy
	  home     attribute BaseHome: his first car of a visit stands here, and he gets up here after a fall (never with a bag, never
	           with a police player close by, never as a police player)
	Alone on a server all of it works the same. Saved: profile.Base = { Home, Kinds = { bank = 3 } }.
	Player attributes: BaseSafe, BaseHome, BaseNew (never brought a bag here), BaseBags ("bank=3;atm=12").
	Workspace: BaseDoor1/2 (true = open), BaseCop1/2 (a police player outside that door), Dropoff3.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local B = require(Shared:WaitForChild("BaseData"))
local Who = require(Shared:WaitForChild("Who"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Rob = require(script.Parent:WaitForChild("Rob"))

local Base = {}

local STEP = 0.1
local ctx: any
local event: RemoteEvent
local model: Instance? = nil

type Door = { x: number, open: boolean, shuts: number, wall: BasePart?, lamp: BasePart? }
local doors: { Door } = {}
local was: { [Player]: { inside: boolean, saw: number, hot: number, known: boolean, at: Vector3?, bay: CFrame? } } = {}

local function set(inst: Instance, name: string, value: any)
	if inst:GetAttribute(name) ~= value then
		inst:SetAttribute(name, value)
	end
end

local function stateOf(player: Player): any
	local w = was[player]
	if not w then
		w = { inside = false, saw = -math.huge, hot = 0, known = false }
		was[player] = w
	end
	return w
end

---------------------------------------------------------------------
-- What is saved
---------------------------------------------------------------------
local function saved(player: Player): any
	local profile: any = PlayerData.get(player)
	if not profile or profile.Loaded == false then
		return nil
	end
	if type(profile.Base) ~= "table" then
		profile.Base = {}
	end
	local b = profile.Base
	if type(b.Kinds) ~= "table" then
		b.Kinds = {}
	end
	return b
end

local function show(player: Player, b: any)
	local list, brought = {}, false
	for _, kind in B.Kinds do
		local n = b.Kinds[kind]
		if type(n) == "number" and n > 0 then
			table.insert(list, kind .. "=" .. math.floor(n))
			brought = brought or kind ~= "atm" -- (an ATM's money never comes here)
		end
	end
	set(player, "BaseBags", table.concat(list, ";"))
	set(player, "BaseNew", if brought then nil else true)
	set(player, "BaseHome", if b.Home == true then true else nil)
end

local function count(player: Player, kind: string)
	local b = saved(player)
	if b then
		local n = b.Kinds[kind]
		n = (if type(n) == "number" then n else 0) + 1
		b.Kinds[kind] = n
		event:FireClient(player, { kind = "trophy", id = kind, n = n, up = B.rank(n) > B.rank(n - 1) })
		show(player, b)
	end
end

-- the bag is being paid (Rob.payout): how much more it is worth here. kinds = the robberies it came from
local function home(player: Player, loot: number, kinds: { [string]: boolean }): number?
	local pos = Who.at(player, ctx.getCar)
	if not pos or not B.inside(pos) or player:GetAttribute("Officer") then
		return nil
	end
	for _, kind in B.Kinds do
		if kinds[kind] then
			count(player, kind)
		end
	end
	return math.min(B.Most, math.floor(loot * B.Bonus))
end

---------------------------------------------------------------------
-- The doors
---------------------------------------------------------------------
-- a robber: he did something in this visit and hasn't paid for it (attribute Criminal: server/Police, server/Round), or he has a bag
local function mayOpen(player: Player): boolean
	if player:GetAttribute("Officer") or player:GetAttribute("Lockup") then
		return false
	end
	return player:GetAttribute("Criminal") ~= nil or player:GetAttribute("Loot") ~= nil
end

local function move(i: number, open: boolean)
	local d = doors[i]
	d.open = open
	workspace:SetAttribute("BaseDoor" .. i, open)
	if d.wall then
		(d.wall :: BasePart).CanCollide = not open
	end
end

local function carPlaces(): { Vector3 }
	local list = {}
	for _, car in ctx.playerCars:GetChildren() do
		local root = if car:IsA("Model") then car.PrimaryPart else nil
		if root then
			table.insert(list, root.Position)
		end
	end
	return list
end

-- a bay nobody's car stands in
local function freeBay(): CFrame?
	local cars = carPlaces()
	for _, b in B.Bays do
		local at, free = B.from(b[1], 0, b[2]), true
		for _, p in cars do
			free = free and Vector3.new(p.X - at.X, 0, p.Z - at.Z).Magnitude > 9
		end
		if free then
			return B.toStreet(b[1], 0, b[2])
		end
	end
	return nil
end

local function step(now: number)
	local D = B.Door
	local wants, blocked, cops = { false, false }, { false, false }, { false, false }
	local copInside = false
	local function doorway(pos: Vector3)
		local x, y, z = B.to(pos)
		for i, d in doors do
			if math.abs(x - d.x) < D.Wide / 2 + 4 and math.abs(z - D.Z) < D.Clear and y > -4 and y < B.Top then
				blocked[i] = true
			end
		end
	end
	for _, player in Players:GetPlayers() do
		local w = stateOf(player)
		if not w.known then
			local b = saved(player)
			if b then
				w.known = true
				show(player, b)
			end
		end
		local pos = Who.at(player, ctx.getCar)
		w.at = pos
		if pos then
			local officer = player:GetAttribute("Officer") ~= nil
			local x, y, z = B.to(pos)
			doorway(pos)
			copInside = copInside or (officer and B.inside(pos))
			for i, d in doors do
				if y > -4 and y < B.Top and math.abs(x - d.x) < D.Half then
					if (z <= D.Z and z > D.Z - D.In) or (z > D.Z and z < D.Z + D.Out and mayOpen(player)) then
						wants[i] = true
					end
				end
			end
			-- (only the door he is nearest to: the other one is the way out)
			local i = if math.abs(x - doors[1].x) <= math.abs(x - doors[2].x) then 1 else 2
			if officer and not B.inside(pos) and Vector3.new(x - doors[i].x, 0, z - D.Z).Magnitude < B.Watch then
				cops[i] = true
			end
		end
	end
	for _, pos in carPlaces() do
		doorway(pos)
	end
	local shut = true
	for i, d in doors do
		if wants[i] then
			d.shuts = now + D.Stay
			if not d.open then
				move(i, true)
			end
		elseif d.open and now > d.shuts and not blocked[i] then
			move(i, false)
		end
		shut = shut and not d.open
		set(workspace, "BaseCop" .. i, if cops[i] then true else nil)
		if d.lamp then
			local color = if cops[i] then Color3.fromRGB(255, 58, 44) else Color3.fromRGB(120, 235, 150)
			if d.lamp.Color ~= color then
				d.lamp.Color = color
			end
		end
	end
	-- who is hidden, and where his next car comes out
	for _, player in Players:GetPlayers() do
		local w = stateOf(player)
		local inside = w.at ~= nil and B.inside(w.at)
		if not inside and player:GetAttribute("CopNear") then
			w.saw = now
		elseif inside and not w.inside then
			w.hot = if now - w.saw < B.Saw then now + B.Wait else 0
		end
		w.inside = inside
		local hidden = inside and shut and not copInside and not player:GetAttribute("Officer") and ((player:GetAttribute("Wanted") :: number?) or 0) > 0
		set(player, "BaseSafe", if hidden then (if now < w.hot then "wait" else "cool") else nil)
		-- (on his feet in here: the car he calls stands in a bay)
		local spots = ctx.spawnAt
		if inside and player.Character and not ctx.getCar(player) then
			if spots[player] == nil or spots[player] == w.bay then
				w.bay = freeBay()
				spots[player] = w.bay
			end
		elseif w.bay then
			if spots[player] == w.bay then
				spots[player] = nil
			end
			w.bay = nil
		end
	end
end

---------------------------------------------------------------------
-- The place you start from
---------------------------------------------------------------------
-- his first car of a visit (Main.server's startSpawnCFrame): only for a robber who asked for it, with nothing on his track
function Base.carStart(player: Player): CFrame?
	if not B.On or not model or not player:GetAttribute("BaseHome") or player:GetAttribute("Officer") or player:GetAttribute("Loot") or player:GetAttribute("Lockup") or ((player:GetAttribute("Wanted") :: number?) or 0) > 0 then
		return nil
	end
	return freeBay()
end

-- getting up without a car (Main.server's startFootCFrame). Wanted is fine: with a bag, or a police player close by, it isn't
function Base.footStart(player: Player?): CFrame?
	if not B.On or not model or not player or not player:GetAttribute("BaseHome") or player:GetAttribute("Officer") or player:GetAttribute("Loot") or player:GetAttribute("CopNear") or player:GetAttribute("Lockup") then
		return nil
	end
	return B.toStreet(B.Stand[1], 3.2, B.Stand[2])
end

local function homePrompt(m: Instance)
	local part = m:FindFirstChild("HomeSpot")
	if not part then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "BaseHome"
	prompt.ActionText = "Start here from now on" -- (each player's own words: client/BaseClient)
	prompt.ObjectText = "Hideout"
	prompt.HoldDuration = 0.4
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = part
	prompt.Triggered:Connect(function(player: Player)
		local b = if player:GetAttribute("Officer") then nil else saved(player)
		if b then
			b.Home = b.Home ~= true
			show(player, b)
			PlayerData.saveSoon(player)
			event:FireClient(player, { kind = "home", on = b.Home })
		end
	end)
end

function Base.init(c: any)
	ctx = c
	if not B.On or Config.activeMap() ~= "Yangon" then
		return
	end
	local root: any = Config.mapRoot()
	local marks = root and root:FindFirstChild("Landmarks")
	model = marks and marks:FindFirstChild("CriminalBase")
	if not model then
		warn("[CityLegends] CriminalBase: the building isn't in the map (tools/yangon/CriminalBase33.luau)")
		return
	end
	event = ctx.remote("RemoteEvent", "BaseEvent")
	for i, x in B.Doors do
		doors[i] = { x = x, open = false, shuts = 0, wall = (model :: any):FindFirstChild("DoorWall" .. i), lamp = (model :: any):FindFirstChild("Lookout" .. i) }
		move(i, false)
	end
	homePrompt(model :: Instance)
	Rob.home, Rob.count = home, count
	workspace:SetAttribute("Dropoff3", B.from(0, 1, 0))
	Players.PlayerRemoving:Connect(function(player)
		was[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(STEP)
			local ok, err = pcall(step, os.clock())
			if not ok then
				warn("[CityLegends] CriminalBase:", err)
				task.wait(1)
			end
		end
	end)
end

return Base
