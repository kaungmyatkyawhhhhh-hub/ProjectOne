--[[
	Guns (server, 26 Dec 2026): two made-up guns (numbers: shared/GunData.lua, screen: client/GunsClient.lua).
	  * the gun crate by the drop-off gives the Kite for nothing and sells the Monsoon for game cash (never Robux)
	  * out only on foot and only where it may be: not at work, in a race, in the lockup, in the first drive, nor near a
	    pagoda, monastery, church, mosque or temple (shared/HolyPlaces). In the car it shoots only at the cash truck
	  * the player's game says "I shot that way"; everything else is decided here: is it out, is a bullet left, was the
	    last shot long enough ago, how far, is something in the way, what does it hit
	  * targets: things that register with Guns.target (an ATM, a glass case, a camera, the truck), and players: only a
	    police player and a wanted player, only each other. Everybody else can't be hit by anyone
	  * nobody is hurt: Crime fills the catch bar, Rob shakes the bag, an officer is dazed for a moment
	Saved: profile.Guns = { [id] = true }. Player attributes: Gun = the one that is out, HasGun = owns one.
	Remotes: GunCall (state, pick, out, away), GunShot (a shot), GunPush (what it did), GunFx (other players' shots).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local G = require(Shared:WaitForChild("GunData"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))
local FirstDrive = require(Shared:WaitForChild("FirstDrive"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Activities = require(script.Parent:WaitForChild("Activities"))
local Rob = require(script.Parent:WaitForChild("Rob"))

local Guns = {}
Guns.CatchBy = G.Catch
Guns.onOfficerHit = nil :: ((officer: Player, robber: Player) -> ())?

local ctx: any
local Police: any
local push: RemoteEvent
local fx: UnreliableRemoteEvent
local kit: Instance? = nil

type State = { id: string, tool: Tool?, ammo: { [string]: number }, next: number, ready: number }
local states: { [Player]: State } = {}
local shields: { [Player]: number } = {}

-- a thing to shoot at. at() = where it is now (nil: not there); hit(player, power) = what happens, gives back what is left
-- and what it had when whole; may(player) = he can shoot at it now; car = can be shot from a car
export type Target = {
	at: () -> Vector3?,
	radius: number,
	hit: (Player, number) -> (number, number, ...any), -- (third: true = a very good shot)
	may: ((Player) -> boolean)?,
	car: boolean?,
	model: Instance?,
	range: number?,
}
local targets: { [any]: Target } = {}

function Guns.on(): boolean
	return Config.Guns ~= nil and Config.Guns.On == true and kit ~= nil
end

function Guns.target(key: any, t: Target?)
	targets[key] = t :: any
end

local function owned(player: Player): { [string]: boolean }
	local profile = PlayerData.get(player) :: any
	if not profile then
		return {}
	end
	if type(profile.Guns) ~= "table" then
		profile.Guns = {}
	end
	return profile.Guns
end

local function has(player: Player, id: any): boolean
	return type(id) == "string" and G.Guns[id] ~= nil and (owned(player)[id] == true or (id == "kite" and player:GetAttribute("Officer") ~= nil))
end

local function stateOf(player: Player): State
	local s = states[player]
	if not s then
		s = { id = "kite", ammo = {}, next = 0, ready = 0 }
		states[player] = s
	end
	return s
end

local function footRoot(player: Player): BasePart?
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum or hum.Health <= 0 or hum.SeatPart then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- why the gun stays put away (nil: it may come out)
local function refused(player: Player): string?
	local root = footRoot(player)
	if not root or player:GetAttribute("Lockup") or player:GetAttribute("OnPost") or FirstDrive.running(player) or Activities.isBusy(player) then
		return "no"
	end
	return if HolyPlaces.at(root.Position) then "holy" else nil
end

local function away(player: Player)
	local s = states[player]
	if s and s.tool then
		s.tool:Destroy()
		s.tool = nil
	end
	if player:GetAttribute("Gun") then
		player:SetAttribute("Gun", nil)
	end
end

local function out(player: Player, id: string): any
	local why = refused(player)
	if why then
		return why
	end
	away(player)
	local s = stateOf(player)
	local template = (kit :: Instance):FindFirstChild(id)
	local hum = (player.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid
	if not template then
		return "no"
	end
	local tool = template:Clone() :: Tool
	tool.CanBeDropped, tool.ManualActivationOnly = false, true
	s.id, s.tool = id, tool
	s.ammo[id] = s.ammo[id] or G.Guns[id].mag
	hum:EquipTool(tool)
	player:SetAttribute("Gun", id)
	return true
end

local function clean(v: any): Vector3?
	if typeof(v) ~= "Vector3" or v.X ~= v.X or v.Y ~= v.Y or v.Z ~= v.Z or v.Magnitude < 0.5 or v.Magnitude > 2 then
		return nil
	end
	return v.Unit
end

---------------------------------------------------------------------
-- Players
---------------------------------------------------------------------
-- may `a` hit `b`: a police player and a wanted one, only each other
function Guns.foes(a: Player, b: Player): boolean
	if a == b or a:GetAttribute("Lockup") or b:GetAttribute("Lockup") then
		return false
	end
	local ao, bo = a:GetAttribute("Officer") ~= nil, b:GetAttribute("Officer") ~= nil
	return (ao and not bo and Police.getWanted(b) > 0) or (bo and not ao and Police.getWanted(a) > 0)
end

local function hitPlayer(shooter: Player, who: Player): (number, number)
	if who:GetAttribute("Officer") then
		if who:GetAttribute("Dazed") then
			return 0, G.Shield
		end
		local left = (shields[who] or G.Shield) - 1
		shields[who] = left
		if left <= 0 then
			shields[who] = nil
			who:SetAttribute("Dazed", true)
			push:FireClient(who, { kind = "dazed", seconds = G.Dazed })
			task.delay(G.Dazed, function()
				who:SetAttribute("Dazed", nil)
			end)
		else
			push:FireClient(who, { kind = "shield", left = left, max = G.Shield })
		end
		return left, G.Shield
	end
	if Guns.onOfficerHit then
		Guns.onOfficerHit(shooter, who)
	end
	Rob.shake(who, G.Shake)
	return 1, 1
end

---------------------------------------------------------------------
-- A shot
---------------------------------------------------------------------
local function clear(from: Vector3, to: Vector3, player: Player, ignore: Instance?): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local list: { Instance } = { ctx.playerCars }
	if ignore then
		table.insert(list, ignore)
	end
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(list, p.Character)
		end
	end
	params.FilterDescendantsInstances = list
	params.RespectCanCollide = true -- (glass and decoration without collision doesn't stop a shot)
	local hit = workspace:Raycast(from, to - from, params)
	return hit == nil or (hit.Position - to).Magnitude < 2.5
end

local function shoot(player: Player, dirAsked: any)
	local dir = clean(dirAsked)
	if not dir or not Guns.on() then
		return
	end
	local s = stateOf(player) -- (from the car nobody took it out first)
	local inCar = not player.Character
	local root: BasePart?
	if inCar then
		local car = ctx.getCar(player)
		root = car and not car:GetAttribute("Parked") and car.PrimaryPart
		if not root or not has(player, s.id) or player:GetAttribute("Officer") or not Police.mayRob(player) or FirstDrive.running(player) or Activities.isBusy(player) then
			return
		end
	else
		root = footRoot(player)
		if not root or not s.tool or s.tool.Parent ~= player.Character then
			return
		end
	end
	local gun = G.Guns[s.id]
	local t = os.clock()
	if t < s.ready then
		return
	end
	-- (every shot sent counts as a bullet, also one that comes too soon: his own count goes on, and the two must agree)
	s.ammo[s.id] = (s.ammo[s.id] or gun.mag) - 1
	if s.ammo[s.id] <= 0 then
		s.ammo[s.id] = gun.mag
		s.ready = t + gun.reload - G.Early
	end
	if t < s.next then
		return
	end
	s.next = math.max(t - G.Early, s.next) + gun.gap -- (late ones may catch up, but never more of them than `gap` allows)

	local from = (root :: BasePart).Position + Vector3.new(0, 1.5, 0)
	local best: any, bestA, bestAt = nil, math.huge, nil :: Vector3?
	local cone = G.Cone.touch + G.Slack
	local function try(at: Vector3?, radius: number, range: number, ignore: Instance?, what: any)
		if not at then
			return
		end
		local d = at - from
		local dist = d.Magnitude
		if dist > range + radius then
			return
		end
		local a = math.deg(math.acos(math.clamp(d.Unit:Dot(dir), -1, 1))) - math.deg(math.atan2(radius, math.max(dist, 1)))
		if a < cone and a < bestA and (dist < 6 or clear(from, at, player, ignore)) then
			best, bestA, bestAt = what, a, at
		end
	end
	for _, target in targets do
		if (not inCar or target.car) and (not target.may or target.may(player)) then
			try(target.at(), target.radius, math.min(gun.range, target.range or math.huge), target.model, target)
		end
	end
	if not inCar then
		for _, p in Players:GetPlayers() do
			if Guns.foes(player, p) then
				local r = Rob.rootOf(p)
				try(r and r.Position, if p.Character then 2 else 5, gun.range, nil, p)
			end
		end
	end
	local to = bestAt or from + dir * math.min(gun.range, 120)
	for _, p in Players:GetPlayers() do
		if p ~= player then
			local r = Rob.rootOf(p)
			if r and (r.Position - from).Magnitude < 320 then
				fx:FireClient(p, player, s.id, from, to)
			end
		end
	end
	if best then
		local left, max, good
		if typeof(best) == "Instance" then
			left, max = hitPlayer(player, best :: any)
		else
			left, max, good = (best :: Target).hit(player, gun.power)
		end
		push:FireClient(player, { kind = "hit", at = to, left = left, max = max, good = good, who = typeof(best) == "Instance" })
	end
end

---------------------------------------------------------------------
-- The crate
---------------------------------------------------------------------
local function list(player: Player): any
	local mine = {}
	for _, id in G.Order do
		mine[id] = has(player, id)
	end
	return { own = mine, on = stateOf(player).id }
end

local function atCrate(player: Player): boolean
	local root = footRoot(player)
	return root ~= nil and (root.Position - G.Yard).Magnitude < G.YardR + 6
end

local function give(player: Player, id: string)
	owned(player)[id] = true
	stateOf(player).id = id
	player:SetAttribute("HasGun", true)
	PlayerData.saveSoon(player)
	ctx.note(player, "guns", 1)
end

local calls: { [string]: (Player, any) -> any } = {}

calls.state = function(player)
	return list(player)
end

-- the crate's card: take one you have, or buy it
calls.pick = function(player, id)
	local gun = type(id) == "string" and G.Guns[id]
	if not gun or not atCrate(player) or player:GetAttribute("Officer") then
		return { ok = false }
	end
	if not has(player, id) then
		local profile = PlayerData.get(player)
		if not profile or profile.Cash < gun.price then
			return { ok = false, why = "cash" }
		end
		if gun.price > 0 then
			PlayerData.addCash(player, -gun.price)
		end
		give(player, id)
	end
	stateOf(player).id = id
	local res = list(player)
	res.ok = true
	res.out = out(player, id)
	return res
end

calls.out = function(player)
	local s = stateOf(player)
	if not has(player, s.id) then
		s.id = "kite"
	end
	if not has(player, s.id) then
		return "none"
	end
	return out(player, s.id)
end

calls.away = function(player)
	away(player)
	return true
end

-- the other gun, when you own both
calls.swap = function(player)
	local s = stateOf(player)
	for _, id in G.Order do
		if id ~= s.id and has(player, id) then
			return out(player, id)
		end
	end
	return false
end

local function buildCrate()
	local template = (kit :: Instance):FindFirstChild("Crate")
	local hit = workspace:Raycast(G.Yard + Vector3.new(0, 20, 0), Vector3.new(0, -60, 0))
	local at = if hit then hit.Position else G.Yard
	local part: BasePart
	if template then
		local m = template:Clone() :: Model
		m.Name = "GunCrate"
		local drop = workspace:GetAttribute("Dropoff")
		local face = if typeof(drop) == "Vector3" then Vector3.new(drop.X, at.Y, drop.Z) else at + Vector3.xAxis
		m:PivotTo(CFrame.lookAt(at, face))
		m.Parent = workspace
		part = m.PrimaryPart :: BasePart
	else
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "GunCrate"
	prompt.ActionText = "Take the gun"
	prompt.ObjectText = ""
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = G.YardR
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = part
	prompt.Triggered:Connect(function(who: Player)
		if who:GetAttribute("Officer") or who:GetAttribute("Lockup") then
			return
		end
		if not owned(who).kite then
			give(who, "kite")
			push:FireClient(who, { kind = "first", out = out(who, "kite") })
		else
			push:FireClient(who, { kind = "crate", state = list(who), cash = nil })
		end
	end)
end

---------------------------------------------------------------------
function Guns.init(c: any, police: any)
	if not (Config.Guns and Config.Guns.On) or Config.activeMap() ~= "Yangon" then
		return
	end
	ctx, Police = c, police
	kit = ServerStorage:FindFirstChild("GunKit")
	if not kit then
		warn("[CityLegends] Guns: ServerStorage.GunKit is missing: no guns")
		return
	end
	push = ctx.remote("RemoteEvent", "GunPush")
	fx = ctx.remote("UnreliableRemoteEvent", "GunFx")
	local shot: RemoteEvent = ctx.remote("RemoteEvent", "GunShot")
	shot.OnServerEvent:Connect(shoot)
	local call: RemoteFunction = ctx.remote("RemoteFunction", "GunCall")
	call.OnServerInvoke = function(player: Player, what: any, arg: any)
		local fn = if type(what) == "string" then calls[what] else nil
		return if fn then fn(player, arg) else false
	end
	buildCrate()
	workspace:SetAttribute("GunCrate", G.Yard)
	ctx.goals.feature("guns")
	Players.PlayerRemoving:Connect(function(player)
		states[player], shields[player] = nil, nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, player in Players:GetPlayers() do
				local s = states[player]
				if s and s.tool then
					local why = if s.tool.Parent ~= player.Character or not has(player, s.id) then "no" else refused(player) -- (the police's Kite goes back with the job)
					if why then
						away(player)
						if why == "holy" then
							push:FireClient(player, { kind = "holy" })
						end
					end
				end
				if PlayerData.get(player) then
					local yes = if has(player, "kite") then true else nil
					if player:GetAttribute("HasGun") ~= yes then
						player:SetAttribute("HasGun", yes)
					end
				end
			end
		end
	end)
end

return Guns
