--[[
	Guns (server, 26 Dec 2026): the made-up guns and the police's tools (numbers: shared/GunData.lua, screen: client/GunsClient.lua).
	  * the gun crate by the drop-off gives the Kite for nothing and sells the ladder for game cash (never Robux); the police buy
	    the same guns in the station's locker room. One list of owned guns for both sides
	  * every police player has handcuffs, a stun gun and the Kite (GunData.Police), as long as he has the job
	  * out only on foot and only where it may be: not at work, in a race, in the lockup, in the first drive, nor near a
	    pagoda, monastery, church, mosque or temple (shared/HolyPlaces). In the car it shoots only at the cash truck
	  * the player's game says "I shot that way"; everything else is decided here: is it out, is a bullet left, was the
	    last shot long enough ago, how far, is something in the way, what does it hit
	  * targets: things that register with Guns.target (an ATM, a glass case, a camera, the truck), and players: only a
	    police player and a wanted player, only each other. Everybody else can't be hit by anyone
	  * nobody is hurt: Crime fills the catch bar, Rob shakes the bag, an officer is dazed for a moment
	  * the stun gun makes somebody on foot slow for 2 s (never a fall), then he is safe from the next one for 6 s
	  * the handcuffs: close to somebody wanted who stands, is stunned or walks into a corner: 0.9 s, then Crime's arrest. The
	    catch bar goes on filling as before, with or without them
	  * Guns.slow(player, share, seconds) makes anybody on foot slow; who doesn't obey is put back (a changed game)
	Saved: profile.Guns = { [id] = true }. Player attributes: Gun = the one that is out, HasGun = has one, GunBag = the ids he has
	("kite,monsoon"), Stunned / Cuffed = the server time it ends, Slow = share of his speed (client/Sprint).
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
Guns.onOfficerHit = nil :: ((officer: Player, robber: Player, by: number?) -> ())? -- by = how much of the catch bar
Guns.onCuffed = nil :: ((officer: Player, robber: Player) -> ())? -- the handcuffs are shut: the arrest (server/Crime)

local ctx: any
local Police: any
local push: RemoteEvent
local fx: UnreliableRemoteEvent
local kit: Instance? = nil

-- next = no shot before that, whatever is out; ready[id] = that one is loaded again; asked = when he last took one out
type State = { id: string, tool: Tool?, ammo: { [string]: number }, next: number, ready: { [string]: number }, asked: number }
local states: { [Player]: State } = {}
local shields: { [Player]: number } = {}
local safeAt: { [Player]: number } = {} -- the stun gun does nothing to him before that
local cuffing: { [Player]: Player } = {} -- robber -> the officer who is putting the cuffs on him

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

-- the guns are off and only the police's handcuffs are there (Config.Guns.Cuffs)
local function only(id: any): boolean
	return Config.Guns.On == true or id == "cuffs"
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
	local gun = if type(id) == "string" then G.Guns[id] else nil
	if not gun or not only(id) then
		return false
	elseif player:GetAttribute("Officer") ~= nil and table.find(G.Police, id) then
		return true
	end
	return not gun.police and owned(player)[id] == true
end

-- what he has, for the weapon bar on his screen
local function bag(player: Player)
	local list: { string } = {}
	for _, id in { "cuffs", "stungun", table.unpack(G.Order) } do
		if has(player, id) then
			table.insert(list, id)
		end
	end
	local yes, words = if #list > 0 then true else nil, if #list > 0 then table.concat(list, ",") else nil
	if player:GetAttribute("HasGun") ~= yes then
		player:SetAttribute("HasGun", yes)
	end
	if player:GetAttribute("GunBag") ~= words then
		player:SetAttribute("GunBag", words)
	end
end

local function stateOf(player: Player): State
	local s = states[player]
	if not s then
		s = { id = "kite", ammo = {}, next = 0, ready = {}, asked = 0 }
		states[player] = s
	end
	if not has(player, s.id) then -- (the police's tools went back, or the first one he owns isn't the Kite)
		s.id = "kite"
		for _, id in G.Order do
			if has(player, id) then
				s.id = id
				break
			end
		end
		if not has(player, s.id) and has(player, "cuffs") then
			s.id = "cuffs"
		end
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
	local gun = G.Guns[id]
	local from = kit :: Instance
	local template = from:FindFirstChild(gun.model) or from:FindFirstChild(id) or (gun.stand and from:FindFirstChild(gun.stand))
	local hum = (player.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid
	local tool: Tool
	if template then
		tool = template:Clone()
	elseif gun.cuffs then -- (no model yet: with bare hands)
		tool = Instance.new("Tool")
		tool.Name, tool.RequiresHandle = id, false
	else
		return "no"
	end
	tool.CanBeDropped, tool.ManualActivationOnly = false, true
	s.id, s.tool = id, tool
	s.ammo[id] = s.ammo[id] or gun.mag
	s.next = math.max(s.next, os.clock() + gun.draw - G.Early) -- (his first shots may be bunched up too)
	hum:EquipTool(tool)
	player:SetAttribute("Gun", id)
	return true
end

-- everybody sees him load (client/ToolFx)
local function loading(tool: Tool?, gun: any)
	if tool then
		tool:SetAttribute("LoadTill", workspace:GetServerTimeNow() + gun.reload)
	end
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
-- may `a` hit `b`: a police player and one who is wanted or locked up, only each other (server/Punch has the same rule).
-- (somebody locked up has no gun, and only the stun gun and a fist work on him)
function Guns.foes(a: Player, b: Player): boolean
	local ao, bo = a:GetAttribute("Officer") ~= nil, b:GetAttribute("Officer") ~= nil
	if a == b or ao == bo then
		return false
	end
	local robber = if ao then b else a
	return Police.getWanted(robber) > 0 or robber:GetAttribute("Lockup") ~= nil
end

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- walks at `share` of his speed for so many seconds. His own game does it (attribute Slow: client/Sprint); one that doesn't
-- obey gets further than he could: back to where he was
type Slow = { share: number, till: number }
local slows: { [Player]: Slow } = {}
function Guns.slow(who: Player, share: number, seconds: number)
	local now = os.clock()
	local s = slows[who]
	if s then
		s.share, s.till = math.min(s.share, share), math.max(s.till, now + seconds)
		who:SetAttribute("Slow", s.share)
		return
	end
	local new: Slow = { share = share, till = now + seconds }
	slows[who] = new
	who:SetAttribute("Slow", share)
	task.spawn(function()
		local root = footRoot(who)
		local at = root and root.CFrame
		local room, last = G.Late, now -- studs he may still go
		while slows[who] == new and os.clock() < new.till do
			task.wait(0.1)
			local t = os.clock()
			room += G.Walk * new.share * 1.3 * (t - last)
			last = t
			root = footRoot(who)
			local moved = if root and at then flat(root.Position, at.Position) else 0
			if not root or not at or moved > 60 then -- (in a car, or something else moved him: a cell, a door)
				at = root and root.CFrame
			elseif moved > room then
				local body = who.Character :: Model
				body:PivotTo(CFrame.new(at.Position.X, root.Position.Y, at.Position.Z) * at.Rotation)
			else
				room -= moved
				at = root.CFrame
			end
		end
		if slows[who] == new then
			slows[who] = nil
			who:SetAttribute("Slow", nil)
		end
	end)
end

-- the stun gun's darts. Gives back false: he is still safe from the last one
local function stun(officer: Player, who: Player): boolean
	local gun, t = G.Guns.stungun, os.clock()
	local left = (safeAt[who] or 0) - t
	if left > 0 then
		push:FireClient(officer, { kind = "safe", seconds = math.ceil(left) })
		return false
	end
	safeAt[who] = t + gun.hold + gun.safe
	who:SetAttribute("Stunned", workspace:GetServerTimeNow() + gun.hold)
	Guns.slow(who, gun.slow, gun.hold)
	push:FireClient(who, { kind = "stunned" })
	task.delay(gun.hold, function()
		who:SetAttribute("Stunned", nil)
	end)
	return true
end

-- by = how much, in hits of the Kite (GunData.stopAt)
local function hitPlayer(shooter: Player, who: Player, by: number): (number, number)
	if who:GetAttribute("Officer") then
		if who:GetAttribute("Dazed") then
			return 0, G.Shield
		end
		local was = shields[who] or G.Shield
		local left = was - by
		shields[who] = left
		if left < 0.01 then
			shields[who] = nil
			who:SetAttribute("Dazed", true)
			push:FireClient(who, { kind = "dazed", seconds = G.Dazed })
			task.delay(G.Dazed, function()
				who:SetAttribute("Dazed", nil)
			end)
		elseif math.ceil(left) < math.ceil(was) then -- (a fast gun: not a word for every bullet)
			push:FireClient(who, { kind = "shield", left = math.ceil(left), max = G.Shield })
		end
		return math.max(0, left), G.Shield
	end
	if Guns.onOfficerHit then
		Guns.onOfficerHit(shooter, who, G.Catch * by)
	end
	Rob.shake(who, G.Shake * by)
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

---------------------------------------------------------------------
-- The handcuffs
---------------------------------------------------------------------
local function cuff(officer: Player, root: BasePart)
	local C = G.Guns.cuffs
	if officer:GetAttribute("Dazed") or officer:GetAttribute("OffGuard") then
		push:FireClient(officer, { kind = "cuffNo", why = "dazed" })
		return
	end
	for _, o in cuffing do
		if o == officer then
			return
		end
	end
	local best: Player?, bestD, fast = nil, C.range + 2, false -- (2 studs for the way the message took)
	for _, p in Players:GetPlayers() do
		local r = if Guns.foes(officer, p) and not p:GetAttribute("Lockup") and not cuffing[p] then footRoot(p) else nil
		local d = if r then (r.Position - root.Position).Magnitude else math.huge
		if r and d < bestD and clear(root.Position, r.Position, officer) then
			local v = r.AssemblyLinearVelocity
			if p:GetAttribute("Stunned") or Vector3.new(v.X, 0, v.Z).Magnitude < C.under then
				best, bestD = p, d
			else
				fast = true
			end
		end
	end
	local who = best
	if not who then
		push:FireClient(officer, { kind = "cuffNo", why = if fast then "fast" else "far" })
		return
	end
	cuffing[who] = officer
	who:SetAttribute("Cuffed", workspace:GetServerTimeNow() + C.time)
	Guns.slow(who, 0.01, C.time)
	push:FireClient(officer, { kind = "cuffing", who = who })
	push:FireClient(who, { kind = "cuffed" })
	task.delay(C.time, function()
		cuffing[who] = nil
		who:SetAttribute("Cuffed", nil)
		local a, b = footRoot(officer), footRoot(who)
		if a and b and (a.Position - b.Position).Magnitude < C.keep and officer:GetAttribute("Officer") and not officer:GetAttribute("Dazed") and Guns.foes(officer, who) and not who:GetAttribute("Lockup") then
			push:FireClient(officer, { kind = "cuffDone" })
			if Guns.onCuffed then
				Guns.onCuffed(officer, who)
			end
		elseif Police.getWanted(who) > 0 then -- (else the catch bar was quicker)
			push:FireClient(officer, { kind = "cuffLost" })
			push:FireClient(who, { kind = "cuffLost" })
		end
	end)
end

local function shoot(player: Player, dirAsked: any)
	local dir = clean(dirAsked)
	if not dir or not kit then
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
	if t < (s.ready[s.id] or 0) then
		return
	elseif gun.cuffs then
		if t >= s.next - G.Early then
			s.next = t + gun.gap
			cuff(player, root :: BasePart)
		end
		return
	end
	-- (every shot sent counts as a bullet, also one that comes too soon: his own count goes on, and the two must agree)
	s.ammo[s.id] = (s.ammo[s.id] or gun.mag) - 1
	if s.ammo[s.id] <= 0 then
		s.ammo[s.id] = gun.mag
		s.ready[s.id] = t + gun.reload - G.Early
		loading(s.tool, gun)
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
	for _, target in if gun.stun then {} :: { [any]: Target } else targets do
		if (not inCar or target.car) and (not target.may or target.may(player)) then
			try(target.at(), target.radius, math.min(gun.range, target.range or math.huge), target.model, target)
		end
	end
	if not inCar then
		for _, p in Players:GetPlayers() do
			if Guns.foes(player, p) and (gun.stun or not p:GetAttribute("Lockup")) then
				local r = if gun.stun then footRoot(p) else Rob.rootOf(p) -- (its darts don't go into a car)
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
			local who, dist = best :: Player, (to - from).Magnitude
			if gun.stun then
				if not stun(player, who) then
					return
				end
				left, max = 0, 1
			elseif math.random() < G.chance(gun, dist, if who.Character then 2 else 5) then
				left, max = hitPlayer(player, who, G.stopAt(gun, dist))
			else
				return -- (too far for this gun: beside him)
			end
		else
			left, max, good = (best :: Target).hit(player, gun.power)
		end
		push:FireClient(player, { kind = "hit", at = to, left = left, max = max, good = good, who = typeof(best) == "Instance" })
	end
end

---------------------------------------------------------------------
-- The gun crate (robbers) and the locker room (police)
---------------------------------------------------------------------
local function list(player: Player): any
	local mine = {}
	for _, id in G.Order do
		mine[id] = has(player, id)
	end
	return { own = mine, on = stateOf(player).id }
end

-- the police buy in the locker room, everybody else at the crate
local function atShop(player: Player): boolean
	local root = footRoot(player)
	if player:GetAttribute("Officer") ~= nil then
		return root ~= nil and (root.Position - G.Locker).Magnitude < G.LockerR + 6
	end
	return root ~= nil and (root.Position - G.Yard).Magnitude < G.YardR + 6
end

local function give(player: Player, id: string)
	owned(player)[id] = true
	stateOf(player).id = id
	bag(player)
	PlayerData.saveSoon(player)
	ctx.note(player, "guns", 1)
end

local calls: { [string]: (Player, any) -> any } = {}

calls.state = function(player)
	return list(player)
end

-- the shop: take one you have, or buy it
calls.pick = function(player, id)
	local gun = type(id) == "string" and table.find(G.Order, id) and G.Guns[id]
	if not gun or not atShop(player) or player:GetAttribute("Lockup") then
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

-- id = which one (nil: the last one)
calls.out = function(player, id)
	local s = stateOf(player)
	local want = if id == nil then s.id else id
	if not has(player, want) then
		return "none"
	end
	local before = s.asked
	if player:GetAttribute("Gun") and os.clock() - before < 0.1 then -- (each one is a new Tool)
		return "wait"
	end
	local res = out(player, want)
	if res == true then
		s.asked = os.clock()
	end
	return res
end

-- (27 Dec) the phone's RELOAD button
calls.reload = function(player, id)
	local s = stateOf(player)
	local gun = G.Guns[s.id]
	local t = os.clock()
	if id ~= s.id or not s.tool or gun.cuffs or gun.stun or t < (s.ready[id] or 0) or (s.ammo[id] or gun.mag) >= gun.mag then
		return false
	end
	s.ammo[id] = gun.mag
	s.ready[id] = t + gun.reload - G.Early
	loading(s.tool, gun)
	return true
end

calls.away = function(player)
	away(player)
	return true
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
			push:FireClient(who, { kind = "crate", state = list(who) })
		end
	end)
end

-- the lockers are the station's own (tools/jail_kit): here only the prompt between them and the bench
local function buildLocker()
	local part = Instance.new("Part")
	part.Name = "GunLocker"
	part.Size = Vector3.new(1, 1, 1)
	part.Position = G.Locker
	part.Transparency = 1
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "GunLocker"
	prompt.ActionText = "Open your locker"
	prompt.ObjectText = ""
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = G.LockerR
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = part
	part.Parent = workspace
	prompt.Triggered:Connect(function(who: Player)
		if who:GetAttribute("Officer") then
			push:FireClient(who, { kind = "crate", state = list(who) })
		end
	end)
end

---------------------------------------------------------------------
function Guns.init(c: any, police: any)
	if not (Config.Guns and (Config.Guns.On or Config.Guns.Cuffs)) or Config.activeMap() ~= "Yangon" then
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
	workspace:SetAttribute("GunReload", true) -- (the phone may show RELOAD: calls.reload)
	local shot: RemoteEvent = ctx.remote("RemoteEvent", "GunShot")
	shot.OnServerEvent:Connect(shoot)
	local call: RemoteFunction = ctx.remote("RemoteFunction", "GunCall")
	call.OnServerInvoke = function(player: Player, what: any, arg: any)
		local fn = if type(what) == "string" then calls[what] else nil
		return if fn then fn(player, arg) else false
	end
	if Config.Guns.On then
		buildCrate()
		buildLocker()
		workspace:SetAttribute("GunCrate", G.Yard)
		ctx.goals.feature("guns")
	end
	Players.PlayerRemoving:Connect(function(player)
		states[player], shields[player], slows[player], safeAt[player], cuffing[player] = nil, nil, nil, nil, nil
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
					bag(player)
				end
			end
		end
	end)
end

return Guns
