--[[
	Guns (server, 26 Dec 2026): the made-up guns and the police's tools (numbers: shared/GunData.lua, screen: client/GunsClient.lua).
	  * (1 Jan 2027, owner) they are real Tools in player.Backpack: Roblox's own item bar. The player's game equips them; here is
	    looked at whether that may be, and if not it goes back into the bag
	  * owned and carried are two things. Owned = profile.Guns, bought once, for ever. Carried = what is in the bag now: a police
	    player always has GunData.Police (handcuffs, the Kite); everything else he takes in the gun store (both sides) or the
	    station's locker room (police), as often as he likes, for nothing. An arrest, a
	    death, a change of sides and leaving empty the bag; getting into a car doesn't
	  * in the hand only on foot and only where it may be: not at work, in a race, in the lockup, in the first drive, nor near a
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
	Saved: profile.Guns = { [id] = true }. Player attributes: Gun = the one in his hand, HasGun = carries one, GunBag = the ids he
	carries ("kite,monsoon"), Stunned / Cuffed = the server time it ends, Slow = share of his speed (client/Sprint).
	Remotes: GunCall (state, pick, all, reload), GunShot (a shot), GunPush (what it did), GunFx (other players' shots).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Who = require(Shared:WaitForChild("Who"))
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

-- next = no shot before that, whatever is out; ready[id] = that one is loaded again; taken = what he took in the store since his
-- bag was last emptied; tools = the Tools in his bag and hand
type State = { id: string, tool: Tool?, ammo: { [string]: number }, next: number, ready: { [string]: number }, taken: { [string]: boolean }, tools: { [string]: Tool }, officer: boolean }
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

-- may he carry it at all (the stun gun is only for the police)
local function mayTake(player: Player, id: string): boolean
	return only(id) and (not G.Guns[id].police or player:GetAttribute("Officer") ~= nil)
end

-- he carries it
local function has(player: Player, id: any): boolean
	if type(id) ~= "string" or not G.Guns[id] or not mayTake(player, id) then
		return false
	elseif player:GetAttribute("Officer") ~= nil and table.find(G.Police, id) then
		return true
	end
	local s = states[player]
	return s ~= nil and s.taken[id] == true and owned(player)[id] == true
end

local function stateOf(player: Player): State
	local s = states[player]
	if not s then
		s = { id = "kite", ammo = {}, next = 0, ready = {}, taken = {}, tools = {}, officer = player:GetAttribute("Officer") ~= nil }
		states[player] = s
	end
	if not has(player, s.id) then -- (client/GunsClient readBag picks the same)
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

local footRoot = Who.walking

-- why the gun stays put away (nil: it may come out)
local function refused(player: Player): string?
	local root = footRoot(player)
	if not root or player:GetAttribute("Lockup") or player:GetAttribute("OnPost") or FirstDrive.running(player) or Activities.isBusy(player) then
		return "no"
	end
	return if HolyPlaces.at(root.Position) then "holy" else nil
end

---------------------------------------------------------------------
-- The bag: Roblox's own item bar shows what is in player.Backpack
---------------------------------------------------------------------
local function make(id: string): Tool?
	local gun = G.Guns[id]
	local from = kit :: Instance
	local template = from:FindFirstChild(gun.model) or from:FindFirstChild(id) or (gun.stand and from:FindFirstChild(gun.stand))
	local tool: Tool
	if template then
		tool = template:Clone() -- (its name stays the model's: client/ToolFx goes by it)
	elseif gun.cuffs then -- (no model yet: with bare hands)
		tool = Instance.new("Tool")
		tool.Name, tool.RequiresHandle = id, false
	else
		return nil
	end
	tool.CanBeDropped, tool.ManualActivationOnly = false, true
	tool.TextureId, tool.ToolTip = G.Icons[id] or "", gun.name
	return tool
end

-- nothing in the hand any more (the Tool itself is where it belongs already)
local function empty(player: Player)
	local s = states[player]
	if s then
		s.tool = nil
	end
	if player:GetAttribute("Gun") then
		player:SetAttribute("Gun", nil)
	end
end

-- back into the bag
local function away(player: Player)
	local s = states[player]
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid") :: Humanoid?
	if s and s.tool and hum and s.tool.Parent == character then
		hum:UnequipTools()
	end
	empty(player)
end

-- what lies in his bag is what he carries: called when that changes, and for every new character (Roblox empties the bag then)
local function sync(player: Player)
	local s = stateOf(player)
	local list: { string } = {}
	for _, id in G.Hand do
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
	local character = player.Character
	local pack = player:FindFirstChildOfClass("Backpack")
	for id, tool in s.tools do
		local kept = table.find(list, id) and tool.Parent ~= nil and (tool.Parent == pack or tool.Parent == character)
		if not kept then
			if s.tool == tool then
				empty(player)
			end
			s.tools[id] = nil
			tool:Destroy()
		end
	end
	if not pack or not character then
		return -- (in the car: the next character gets them)
	end
	for _, id in list do
		if not s.tools[id] then
			local tool = make(id)
			if tool then
				s.tools[id] = tool
				tool.Parent = pack
			end
		end
	end
end

-- while one is out: may it still be? Nothing runs without one
local function watch(player: Player, tool: Tool)
	while true do
		task.wait(0.5)
		local s = states[player]
		if not s or s.tool ~= tool then
			return
		end
		local why = if tool.Parent ~= player.Character or not has(player, s.id) then "no" else refused(player)
		if why then
			away(player)
			if why == "holy" then
				push:FireClient(player, { kind = "holy" })
			end
			return
		end
	end
end

-- (1 Jan 2027, seen in a Play) his own game lets go of the hand grip to put a long gun to the shoulder, and that can reach the
-- server: the gun fell through the world and was lost. This grip is the server's own: nobody else can switch it off here
local function hold(tool: Tool, character: Model)
	local handle, hand = tool:FindFirstChild("Handle") :: BasePart?, character:FindFirstChild("RightHand") :: BasePart?
	if not handle or not hand or not handle:FindFirstChild("OffHand") then
		return
	end
	local mark = hand:FindFirstChild("RightGripAttachment") :: Attachment?
	local old = handle:FindFirstChild("ServerGrip")
	if old then
		old:Destroy()
	end
	local weld = Instance.new("Weld")
	weld.Name = "ServerGrip"
	weld.Part0, weld.Part1 = hand, handle
	weld.C0 = (if mark then mark.CFrame else CFrame.new()) * CFrame.Angles(-math.pi / 2, 0, 0) -- (where Roblox puts its RightGrip)
	weld.C1 = tool.Grip
	weld.Parent = handle
end

-- a Tool came into his hand (his own game does that, or take() below). Gives back true, or why it may not
local function inHand(player: Player, tool: Tool): any
	local s = stateOf(player)
	if s.tool == tool then
		return true
	end
	local id: string? = nil
	for k, t in s.tools do
		if t == tool then
			id = k
		end
	end
	local why = if not id or not has(player, id) then "no" else refused(player)
	if why or not id then
		task.defer(function() -- (Roblox is still busy putting it there)
			local character = player.Character
			local hum = character and character:FindFirstChildOfClass("Humanoid") :: Humanoid?
			if hum and tool.Parent == character then
				hum:UnequipTools()
			end
		end)
		return why
	end
	local gun = G.Guns[id]
	s.id, s.tool = id, tool
	s.ammo[id] = s.ammo[id] or gun.mag
	s.next = math.max(s.next, os.clock() + gun.draw - G.Early) -- (his first shots may be bunched up too)
	player:SetAttribute("Gun", id)
	hold(tool, player.Character :: Model)
	task.spawn(watch, player, tool)
	return true
end

-- from the store straight into the hand
local function take(player: Player, id: string): any
	local why = refused(player)
	local tool = states[player] and states[player].tools[id]
	if why or not tool then
		return why or "no"
	end
	local hum = (player.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid
	hum:EquipTool(tool)
	return inHand(player, tool)
end

local function follow(player: Player)
	local function body(character: Model)
		character.ChildAdded:Connect(function(tool)
			if tool:IsA("Tool") and not tool:GetAttribute("WorkTool") and player.Character == character and tool.Parent == character then
				local why = inHand(player, tool)
				if why ~= true then
					push:FireClient(player, { kind = if why == "holy" then "holy" else "no" })
				end
			end
		end)
		character.ChildRemoved:Connect(function(tool)
			local handle = tool:FindFirstChild("Handle")
			local mine = handle and handle:FindFirstChild("ServerGrip")
			if mine then
				mine:Destroy()
			end
			local s = states[player]
			if s and s.tool == tool then
				empty(player)
			end
		end)
		sync(player)
		task.delay(1, function() -- (should Roblox have put a new, empty bag there meanwhile)
			if player.Character == character then
				sync(player)
			end
		end)
		local hum = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5) :: any
		if hum then
			hum.Died:Connect(function()
				if player.Character == character then -- (not when he only gets into his car)
					stateOf(player).taken = {}
					sync(player)
				end
			end)
		end
	end
	player.CharacterAdded:Connect(body)
	if player.Character then
		body(player.Character)
	end
	-- a new side, or the lockup: he gives back what he took. What he owns waits in the store
	player:GetAttributeChangedSignal("Officer"):Connect(function()
		local s = stateOf(player)
		local now = player:GetAttribute("Officer") ~= nil
		if s.officer ~= now then -- (not for a better rank)
			s.officer, s.taken = now, {}
		end
		sync(player)
	end)
	player:GetAttributeChangedSignal("Lockup"):Connect(function()
		if player:GetAttribute("Lockup") then
			away(player)
			stateOf(player).taken = {}
			sync(player)
		end
	end)
	sync(player)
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
-- (2 Jan 2027) who an officer holds E on, and since when: GunCall "hold" when it begins, the shot when it is full
local holds: { [Player]: { who: Player, t: number } } = {}
local function letGo(officer: Player)
	local h = holds[officer]
	holds[officer] = nil
	if h and h.who.Parent then
		for _, o in holds do
			if o.who == h.who then
				return
			end
		end
		h.who:SetAttribute("Grabbed", nil)
	end
end

-- (1 Jan 2027) a wanted driver whose car stands: out of it. He could drive off while E was held. Then he stands beside his car and can run:
-- it is no arrest yet. His own game gets him out (client/OnFoot); one that doesn't obey is arrested where he sits
local function pullOut(officer: Player, root: BasePart): boolean
	local C = G.Guns.cuffs
	local function sits(p: Player): BasePart?
		local car = if p.Character then nil else ctx.getCar(p)
		local seat = car and not car:GetAttribute("Parked") and car.PrimaryPart
		if not seat or not Guns.foes(officer, p) or p:GetAttribute("Lockup") or (seat.Position - root.Position).Magnitude > C.pull then
			return nil
		end
		local v = seat.AssemblyLinearVelocity
		return if Vector3.new(v.X, 0, v.Z).Magnitude < C.pullUnder then seat else nil
	end
	for _, p in Players:GetPlayers() do
		if not cuffing[p] and sits(p) then
			cuffing[p] = officer
			push:FireClient(officer, { kind = "pulling" })
			task.delay(C.pullTime, function()
				local here = footRoot(officer)
				if not here or not sits(p) or not officer:GetAttribute("Officer") or officer:GetAttribute("Dazed") then
					cuffing[p] = nil
					push:FireClient(officer, { kind = "pullLost" })
					push:FireClient(p, { kind = "pullLost" })
					return
				end
				push:FireClient(officer, { kind = "pullDone" })
				push:FireClient(p, { kind = "out" })
				local till = os.clock() + C.pullWait
				while os.clock() < till and p.Parent and not p.Character do
					task.wait(0.1)
				end
				cuffing[p] = nil
				if p.Parent and officer.Parent and footRoot(officer) and sits(p) and Guns.onCuffed then
					Guns.onCuffed(officer, p)
				end
			end)
			return true
		end
	end
	return false
end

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
	local held = holds[officer]
	letGo(officer)
	if not held or os.clock() - held.t < C.hold - 0.3 or os.clock() - held.t > C.hold + 2 then
		return -- (E was not held)
	end
	local best: Player?, bestD = nil, C.range + 4 -- (for the way the message took: he may be running)
	for _, p in Players:GetPlayers() do
		local r = if Guns.foes(officer, p) and not p:GetAttribute("Lockup") and not cuffing[p] then footRoot(p) else nil
		local d = if r then (r.Position - root.Position).Magnitude else math.huge
		if r and d < bestD and clear(root.Position, r.Position, officer) then
			best, bestD = p, d
		end
	end
	local who = best
	if not who then
		if pullOut(officer, root) then
			return
		end
		push:FireClient(officer, { kind = "cuffNo", why = "far" })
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
		elseif Police.getWanted(who) > 0 then -- (else another officer was quicker)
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
	local s = stateOf(player) -- (from the car: the last one he had out)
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
-- The gun store (both sides) and the station's locker room (police)
---------------------------------------------------------------------
local shopAt = G.Store -- (the counter's real place: buildStore)

local function list(player: Player): any
	local police = player:GetAttribute("Officer") ~= nil
	local mine, carried = {}, {}
	for _, id in G.shop(police) do
		mine[id] = owned(player)[id] == true or has(player, id)
		carried[id] = has(player, id)
	end
	return { own = mine, has = carried, on = stateOf(player).id }
end

local function atShop(player: Player): boolean
	local root = footRoot(player)
	if not root or player:GetAttribute("Lockup") then
		return false
	elseif player:GetAttribute("Officer") ~= nil and (root.Position - G.Locker).Magnitude < G.LockerR + 6 then
		return true
	end
	return (root.Position - shopAt).Magnitude < G.StoreR + 6
end

-- his for ever
local function give(player: Player, id: string)
	owned(player)[id] = true
	PlayerData.saveSoon(player)
	ctx.note(player, "guns", 1)
end

local calls: { [string]: (Player, any) -> any } = {}

calls.state = function(player)
	return list(player)
end

-- the store: take one you own, or buy it
calls.pick = function(player, id)
	local gun = type(id) == "string" and table.find(G.shop(player:GetAttribute("Officer") ~= nil), id) and G.Guns[id]
	if not gun or Config.Guns.On ~= true or not atShop(player) then
		return { ok = false }
	end
	if not owned(player)[id] then
		local profile = PlayerData.get(player)
		if not profile or profile.Cash < gun.price then
			return { ok = false, why = "cash" }
		end
		if gun.price > 0 then
			PlayerData.addCash(player, -gun.price)
		end
		give(player, id)
	end
	local s = stateOf(player)
	s.taken[id] = true
	s.id = id
	sync(player)
	local res = list(player)
	res.ok = true
	res.out = take(player, id)
	return res
end

-- everything he owns into the bag
-- E goes down on him (arg = the player), or up again (nil)
calls.hold = function(player, who)
	letGo(player)
	if typeof(who) ~= "Instance" or not who:IsA("Player") or not Guns.foes(player, who) or who:GetAttribute("Lockup") or player:GetAttribute("Dazed") or player:GetAttribute("OffGuard") then
		return false
	end
	local C = G.Guns.cuffs
	local a, b = footRoot(player), Rob.rootOf(who)
	if not a or not b or not has(player, "cuffs") or (a.Position - b.Position).Magnitude > C.pull + 4 or (not who.Character and b.AssemblyLinearVelocity.Magnitude > C.pullUnder + 4) then
		return false
	end
	holds[player] = { who = who, t = os.clock() }
	who:SetAttribute("Grabbed", true)
	push:FireClient(who, { kind = if who.Character then "grab" else "pulled" })
	task.delay(C.hold + 2, function()
		local h = holds[player]
		if h and os.clock() - h.t >= C.hold + 2 then
			letGo(player)
		end
	end)
	return true
end

calls.all = function(player)
	if Config.Guns.On ~= true or not atShop(player) then
		return { ok = false }
	end
	local s = stateOf(player)
	for _, id in G.shop(player:GetAttribute("Officer") ~= nil) do
		if owned(player)[id] then
			s.taken[id] = true
		end
	end
	sync(player)
	local res = list(player)
	res.ok = true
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

local function key(name: string, words: string, reach: number, part: Instance): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = name
	prompt.ActionText = words
	prompt.ObjectText = ""
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = reach
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = part
	return prompt
end

local function builtStore(): Instance?
	local map = Config.mapRoot()
	local marks = map and map:FindFirstChild("Landmarks")
	return marks and marks:FindFirstChild("GunStore")
end

-- the counter of the built store (tools/guns/GunStore.luau: Landmarks.GunStore, part Counter), or while there is none the old crate
local function buildStore()
	local shop = builtStore()
	local part = shop and shop:FindFirstChild("Counter", true) :: BasePart?
	if part then
		shopAt = part.Position
	else
		local template = (kit :: Instance):FindFirstChild("Crate")
		if not template then
			return
		end
		local hit = workspace:Raycast(G.Store + Vector3.new(0, 20, 0), Vector3.new(0, -60, 0))
		local at = if hit then hit.Position else G.Store
		local m = template:Clone() :: Model
		m.Name = "GunCrate"
		local drop = workspace:GetAttribute("Dropoff")
		local face = if typeof(drop) == "Vector3" then Vector3.new(drop.X, at.Y, drop.Z) else at + Vector3.xAxis
		m:PivotTo(CFrame.lookAt(at, face))
		m.Parent = workspace
		part = m.PrimaryPart :: BasePart
	end
	key("GunStore", "Open the gun store", G.StoreR, part :: BasePart).Triggered:Connect(function(who: Player)
		if who:GetAttribute("Lockup") or not PlayerData.get(who) then
			return
		end
		if not who:GetAttribute("Officer") and not owned(who).kite then -- (his first: free, at once in his hand)
			give(who, "kite")
			stateOf(who).taken.kite = true
			sync(who)
			push:FireClient(who, { kind = "first", out = take(who, "kite") })
		else
			push:FireClient(who, { kind = "store", state = list(who) })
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
	key("GunLocker", "Open your locker", G.LockerR, part).Triggered:Connect(function(who: Player)
		if who:GetAttribute("Officer") then
			push:FireClient(who, { kind = "store", locker = true, state = list(who) })
		end
	end)
	part.Parent = workspace
end

---------------------------------------------------------------------
function Guns.init(c: any, police: any)
	if not (Config.Guns and Config.Guns.On) then -- (live before the rating form: no gun store in the street either)
		local shop = builtStore()
		if shop then
			shop:Destroy()
		end
	end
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
		buildStore()
		buildLocker()
		workspace:SetAttribute("GunCrate", shopAt) -- (its mark on the map: client/Minimap)
		ctx.goals.feature("guns")
	end
	Players.PlayerRemoving:Connect(function(player)
		letGo(player)
		states[player], shields[player], slows[player], safeAt[player], cuffing[player] = nil, nil, nil, nil, nil
	end)
	Players.PlayerAdded:Connect(follow)
	for _, player in Players:GetPlayers() do
		follow(player)
	end
end

return Guns
