--[[
	Rob (server, 26 Dec 2026): what every robbery shares (numbers: shared/RobData.lua, screen: client/RobClient.lua).
	  lock     the place's hand game (shared/HandData.lua, screen: client/HandGames.lua): Rob.openLock. The server makes it and
	           judges every movement the player's game sends
	  bag      what is in it (attribute Loot) and what the way back costs: a crash, a police hit, and after a loud robbery
	           every second you are late. Attribute LootMelt = server time from which it loses value
	  shutter  a clock on a building (attribute Shutter_<id> = server time it is down). Still inside = the bag is gone, and who is
	           wanted goes to the prison (27 Dec: with one player on the server nobody else could catch him)
	  payout   the streak (one bag after the other without being caught) and the hour's limit
	Each part has its switch in Config.Robberies; all of it is decided here.
	Remotes: RobPush (to the client), RobCall ("hand", "letgo").
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local HourCap = require(Shared:WaitForChild("HourCap"))
local Who = require(Shared:WaitForChild("Who"))
local D = require(Shared:WaitForChild("RobData"))
local Shop = require(Shared:WaitForChild("Shop"))
local BaseData = require(Shared:WaitForChild("BaseData"))
local H = require(Shared:WaitForChild("HandData"))
local Luxe = require(script.Parent:WaitForChild("Luxe"))

local Rob = {}

local STEP = 0.25
local rng = Random.new()
local ctx: any
local Police: any
local push: RemoteEvent

local function now(): number
	return workspace:GetServerTimeNow()
end

function Rob.on(part: string): boolean
	return Config.Robberies ~= nil and Config.Robberies[part] == true
end

function Rob.tell(player: Player, m: any)
	push:FireClient(player, m)
end

local footRoot = Who.foot

-- on foot or in the car
function Rob.rootOf(player: Player): BasePart?
	local root = footRoot(player)
	local car = if root then nil else ctx.getCar(player)
	return root or (car and car.PrimaryPart)
end

---------------------------------------------------------------------
-- The lock
---------------------------------------------------------------------
-- kind = a row of HandData.Kinds, at = where it is, part = the thing itself (his camera goes there), dir = the way its face looks (nil: toward him). good(k) = the k-th note or
-- handful is his (false: stop, e.g. the bag is full), miss() = a noise, done(n) = finished, letgo(n) = walked away or stopped;
-- n = how many he has. narrow = 1 or smaller: harder. hands = handfuls on the cart
type Lock = {
	kind: string,
	at: Vector3,
	dir: Vector3?,
	part: BasePart?,
	narrow: number?,
	hands: number?,
	good: ((number) -> boolean?)?,
	miss: () -> (),
	done: (number) -> (),
	letgo: ((number) -> ())?,
	k: number,
	t0: number,
	p: any, -- the game itself
	n: number, -- notes or handfuls so far
	taps: number,
	last: number, -- his last movement (s from t0)
	alive: number, -- ...and by the server's clock
	heard: number,
	used: { [number]: boolean },
}
local locks: { [Player]: Lock } = {}

local function setStep(player: Player, l: Lock, k: number, wait: number)
	l.k, l.t0, l.last, l.taps, l.used = k, now() + wait, 0, 0, {}
	l.alive = l.t0
	l.p = H.new(l.kind, rng, k, l.narrow, l.hands)
	local row = H.Kinds[l.kind]
	push:FireClient(player, { kind = "lock", what = l.kind, game = row.game, k = k, n = row.steps, t0 = l.t0, p = l.p, at = l.at, dir = l.dir, part = l.part })
end

local function closeLock(player: Player, l: Lock, letgo: boolean)
	if locks[player] ~= l then
		return
	end
	locks[player] = nil
	push:FireClient(player, { kind = "unlock", done = not letgo or l.n > 0 })
	if letgo then
		if l.letgo then
			l.letgo(l.n)
		end
	else
		l.done(l.n)
	end
end

function Rob.openLock(player: Player, o: any): boolean
	if locks[player] or not footRoot(player) then
		return false
	end
	local l = o :: Lock
	l.n, l.heard = 0, 0
	locks[player] = l
	if Rob.onOpen then
		Rob.onOpen(player) -- (27 Dec: server/Round.lua)
	end
	setStep(player, l, 1, 0.8)
	return true
end

function Rob.letgo(player: Player)
	local l = locks[player]
	if l then
		closeLock(player, l, true)
	end
end

-- a noise: not twice in a moment
local function noise(l: Lock): string
	if now() - l.heard >= 0.7 then
		l.heard = now()
		l.miss()
	end
	return "miss"
end

-- this step is right: the next one, or the end
local function step1(player: Player, l: Lock): string
	if locks[player] == l then
		if l.k >= H.Kinds[l.kind].steps then
			closeLock(player, l, false)
		else
			setStep(player, l, l.k + 1, 0.5)
		end
	end
	return "good"
end

-- one more note or handful; false = no more for him here
local function more(player: Player, l: Lock): boolean
	l.n += 1
	if l.good and l.good(l.n) == false then
		closeLock(player, l, true)
	end
	return locks[player] == l
end

-- what his hand did. a.t = when, by the server's clock (his game knows it too): too old or from the future counts for nothing
local function hand(player: Player, a: any): any
	local l = locks[player]
	local root = footRoot(player)
	if not l or not root or player:GetAttribute("Officer") or type(a) ~= "table" then
		return false
	end
	local t = a.t
	if type(t) ~= "number" or t ~= t or t > now() + 0.15 or t < now() - 1.5 or t < l.t0 or (root.Position - l.at).Magnitude > H.Kinds[l.kind].leash + 3 then
		return false
	end
	local dt, game = t - l.t0, H.Kinds[l.kind].game
	l.alive = now()
	if game == "catch" then
		local said = H.catch(l.p, a.i, dt)
		if not said or l.used[a.i] then
			return false
		end
		l.used[a.i] = true
		if said == "red" then
			return noise(l)
		end
		more(player, l)
		return "good"
	elseif game == "grab" then
		if type(a.taps) ~= "table" or #a.taps > 40 then
			return false
		end
		local said: any = "good"
		for _, at in a.taps do
			if type(at) ~= "number" or not (at >= l.last + H.Quickest) or at > dt + 0.01 or at < dt - 1.5 then
				continue
			end
			l.last = at
			local look = H.seen(l.p, at)
			if look then
				said = "miss"
				if not l.used[look] then -- (each look sees him once)
					l.used[look] = true
					l.miss()
				end
			else
				l.taps += 1
				if l.taps % H.Taps == 0 and not more(player, l) then
					break
				end
				if l.taps >= l.p.taps then
					closeLock(player, l, false)
					break
				end
			end
			if locks[player] ~= l then
				break
			end
		end
		return said
	elseif a.loud then
		return noise(l) -- (turned too fast, or the cutter slipped)
	elseif game == "dial" then
		local said = H.dial(l.p, a.turned, dt)
		return if said == "good" then step1(player, l) elseif said then noise(l) else false
	end
	return if H.trace(l.p, a.path, dt) then step1(player, l) else false
end

---------------------------------------------------------------------
-- The bag
---------------------------------------------------------------------
type Bag = { full: number, crash: number, late: number, shot: number, lastHit: number, speed: number, kinds: { [string]: boolean } }
local bags: { [Player]: Bag } = {}

function Rob.drops(): { Vector3 }
	local list = {}
	for _, name in { "Dropoff", "Dropoff2", "Dropoff3" } do -- (3 = the base: server/CriminalBase)
		local p = workspace:GetAttribute(name)
		if typeof(p) == "Vector3" then
			table.insert(list, p)
		end
	end
	return list
end

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- the noise is out: time enough to drive to the nearest drop-off, then the bag loses value
function Rob.loud(player: Player)
	if not Rob.on("Risk") or not player:GetAttribute("Loot") then
		return
	end
	local root = Rob.rootOf(player)
	local far = math.huge
	for _, p in Rob.drops() do
		far = math.min(far, if root then flat(root.Position, p) else 0)
	end
	-- (1 Jan 2027) a first bag is shown the way to the base (client/BankClient): the time for that way
	local base = workspace:GetAttribute("Dropoff3")
	if root and typeof(base) == "Vector3" and player:GetAttribute("BaseNew") then
		local d = flat(root.Position, base)
		far = if d < BaseData.FirstFar then math.max(far, d) else far
	end
	local at = now() + D.Grace + (if far < math.huge then far else 0) / D.Sps
	if at > ((player:GetAttribute("LootMelt") :: number?) or 0) then
		player:SetAttribute("LootMelt", at)
	end
end

-- how much fits into his bag; the Bigger Bag (shared/Shop.Robber) holds a part more. What an hour pays stays the same for everybody
function Rob.cap(player: Player, base: number?): number
	local most = base or Config.Bank.MaxLoot
	return if player:GetAttribute("BigBag") == true then math.floor(most * (1 + Shop.BagMore)) else most
end

-- kind = which robbery (BaseData.Kinds: the trophies)
function Rob.addLoot(player: Player, amount: number, cap: number, loud: boolean?, kind: string?): (number, number)
	local total, added = Luxe.addLoot(player, amount, Rob.cap(player, cap))
	local b = bags[player]
	if not b then
		b = { full = 0, crash = 0, late = 0, shot = 0, lastHit = 0, speed = 0, kinds = {} }
		bags[player] = b
	end
	b.full += added
	if kind and added > 0 then
		b.kinds[kind] = true
	end
	if loud then
		Rob.loud(player)
	end
	return total, added
end

function Rob.empty(player: Player)
	bags[player] = nil
	player:SetAttribute("Loot", nil)
	player:SetAttribute("LootMelt", nil)
	player:SetAttribute("BankLoot", nil)
end

-- takes `amount` out, never under the floor
local function lose(player: Player, amount: number, why: string)
	local b = bags[player]
	local loot = (player:GetAttribute("Loot") :: number?) or 0
	if not b or loot <= 0 or not Rob.on("Risk") then
		return
	end
	local left = math.max(math.min(loot, math.ceil(b.full * D.Floor)), math.floor(loot - amount))
	local lost = loot - left
	if lost <= 0 then
		return
	end
	player:SetAttribute("Loot", left)
	;(b :: any)[why] += lost
	if why ~= "late" then
		push:FireClient(player, { kind = "lose", amount = lost, why = why })
	end
end

-- the car he is in, at the wheel or beside a friend
local function rideRoot(player: Player): BasePart?
	local character = player.Character
	if character then
		local hum = character:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		return seat and seat.AssemblyRootPart
	end
	local car = ctx.getCar(player)
	return car and car.PrimaryPart
end

-- a crash with the bag in the car: the player's game reports it (Main.server's Crash), the loop below sees the hard ones
function Rob.hit(player: Player)
	local b = bags[player]
	if b and Rob.on("CrashCost") and rideRoot(player) and os.clock() - b.lastHit >= D.HitGap then
		b.lastHit = os.clock()
		lose(player, b.full * D.Hit, "crash")
	end
end

-- a police player's hit
-- (1 Jan 2027, server/Trolley) so many dollars out of the bag, quietly
function Rob.take(player: Player, amount: number)
	lose(player, amount, "late")
end

function Rob.shake(player: Player, share: number, why: string?) -- (why "late": the light of the Sedona Drop, quietly)
	local b = bags[player]
	if b then
		lose(player, b.full * share, why or "shot")
	end
end

---------------------------------------------------------------------
-- The shutter
---------------------------------------------------------------------
type Shutter = { cf: CFrame, size: Vector3, out: CFrame, door: BasePart?, up: CFrame?, ends: number, falling: boolean, onShut: (() -> ())? }
local shutters: { [string]: Shutter } = {}

-- cf, size = the building's inside; out = where you stand when it caught you; doorCF, doorSize = the opening it closes
function Rob.addShutter(id: string, o: { cf: CFrame, size: Vector3, out: CFrame, doorCF: CFrame, doorSize: Vector3, onShut: (() -> ())? })
	local kit = game:GetService("ServerStorage"):FindFirstChild("GunKit")
	local template = kit and kit:FindFirstChild("Shutter")
	local door: BasePart? = nil
	if template and template:IsA("BasePart") then
		local p = template:Clone()
		p.Name = "RobShutter_" .. id
		p.Size = o.doorSize
		p.Anchored, p.CanCollide, p.CanQuery = true, false, false
		p.CFrame = o.doorCF * CFrame.new(0, o.doorSize.Y, 0)
		p.Transparency = 1
		p.Parent = workspace
		door = p
	end
	shutters[id] = { cf = o.cf, size = o.size, out = o.out, door = door, up = o.doorCF * CFrame.new(0, o.doorSize.Y, 0), ends = 0, falling = false, onShut = o.onShut }
end

function Rob.inside(id: string, pos: Vector3): boolean
	local s = shutters[id]
	if not s then
		return false
	end
	local p, h = s.cf:PointToObjectSpace(pos), s.size / 2
	return math.abs(p.X) < h.X and math.abs(p.Y) < h.Y and math.abs(p.Z) < h.Z
end

-- the clock starts (it never gets longer by starting it again)
function Rob.startShutter(id: string, seconds: number)
	local s = shutters[id]
	if s and Rob.on("Shutter") and s.ends == 0 then
		s.ends = now() + seconds
		workspace:SetAttribute("Shutter_" .. id, s.ends)
	end
end

function Rob.shutterLeft(id: string): number?
	local s = shutters[id]
	return if s and s.ends > 0 then s.ends - now() else nil
end

function Rob.moveShutter(id: string, by: number)
	local s = shutters[id]
	if s and s.ends > 0 and not s.falling then
		s.ends += by
		workspace:SetAttribute("Shutter_" .. id, s.ends)
	end
end

local function slide(s: Shutter, down: boolean, seconds: number)
	local d = s.door
	if d and s.up then
		d.Transparency = 0
		TweenService:Create(d, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { CFrame = if down then s.up * CFrame.new(0, -d.Size.Y, 0) else s.up }):Play()
		d.CanCollide = down
	end
end

-- in a building whose shutter is on its way down
function Rob.trapped(player: Player): string?
	local root = footRoot(player)
	for id, s in shutters do
		if root and s.ends > 0 and Rob.inside(id, root.Position) then
			return id
		end
	end
	return nil
end

local function caught(player: Player)
	Rob.letgo(player)
	if player:GetAttribute("Loot") then
		Rob.empty(player)
		Rob.breakStreak(player)
		push:FireClient(player, { kind = "locked" })
	end
end

-- the only way out is the door: falling over or being somewhere else all at once in there costs the bag too
local within: { [Player]: { id: string, pos: Vector3 } } = {}
local function watch(player: Player)
	local was = within[player]
	local id = Rob.trapped(player)
	local root = Rob.rootOf(player)
	if was and not id and (not root or (root.Position - was.pos).Magnitude > 60) and not player:GetAttribute("Lockup") then
		caught(player)
	end
	within[player] = if id and root then { id = id, pos = root.Position } else nil
	if player:GetAttribute("Trapped") ~= id then
		player:SetAttribute("Trapped", id) -- (the clock on the screen: client/BankClient)
	end
end

local function shut(id: string, s: Shutter)
	workspace:SetAttribute("Shutter_" .. id, nil)
	for _, player in Players:GetPlayers() do
		local root = footRoot(player)
		if root and Rob.inside(id, root.Position) then
			within[player] = nil
			if Police.getWanted(player) > 0 and Police.lock then
				Rob.letgo(player)
				Rob.empty(player)
				Rob.breakStreak(player)
				Police.bust(player, nil, "shutter")
			else
				caught(player)
				local character = player.Character :: Model
				character:PivotTo(s.out)
			end
		end
	end
	if s.onShut then
		s.onShut()
	end
	task.delay(D.ShutterOpen, function()
		slide(s, false, 2)
		task.wait(2.1)
		if s.door then
			s.door.Transparency = 1
		end
		s.ends, s.falling = 0, false
	end)
end

---------------------------------------------------------------------
-- The streak and the pay
---------------------------------------------------------------------
local streaks: { [Player]: { n: number, ends: number } } = {}
local jumps: { [Player]: { at: number, near: boolean, used: boolean? } } = {} -- paid a moment ago: NEXT may bring him on (Rob.jump)
local hours = HourCap.new(D.Hour)

function Rob.breakStreak(player: Player)
	streaks[player] = nil
	player:SetAttribute("RobStreak", nil)
end

-- (1 Jan 2027, server/CriminalBase) handed in at the base: what is put on top (limited), nil anywhere else
Rob.home = nil :: ((Player, number, { [string]: boolean }) -> number?)?

Rob.onPaid = nil :: ((Player, number) -> ())? -- (1 Jan 2027, server/Heat)

-- (1 Jan 2027, owner: "when robbing atm, they should get the cash instantly") money without a bag: what of `worth` he gets, the same
-- hour's limit as a bag. The caller puts it into his cash, and says Rob.pocketed once when the robbery is over: the bounty, the trophy
function Rob.pocket(player: Player, worth: number): number
	return hours:take(player.UserId, worth, os.clock(), true)
end
Rob.count = nil :: ((Player, string) -> ())? -- (server/CriminalBase: one more of that robbery on the base's wall)
function Rob.pocketed(player: Player, sum: number, kind: string)
	if Rob.onPaid then
		Rob.onPaid(player, sum)
	end
	if Rob.count then
		Rob.count(player, kind)
	end
end

-- the bag is at the drop-off: what it is worth now, and the card's lines
function Rob.payout(player: Player, loot: number): (number, any)
	local b = bags[player]
	local n, mult = 1, 1
	if Rob.on("Streak") then
		local s = streaks[player]
		n = if s and now() < s.ends then s.n + 1 else 1
		mult = D.Streak[math.min(n, #D.Streak)]
		streaks[player] = { n = n, ends = now() + D.StreakTime }
		player:SetAttribute("RobStreak", n)
	end
	local gift = if Rob.home then Rob.home(player, loot, if b then b.kinds else {}) or 0 else 0
	local worth = math.floor(loot * mult) + gift
	local cash = hours:take(player.UserId, worth, os.clock(), true)
	local lines = {
		bag = if b then math.max(b.full, loot) else loot,
		crash = if b then b.crash else 0,
		late = if b then b.late else 0,
		shot = if b then b.shot else 0,
		streak = n,
		extra = math.floor(loot * mult) - loot,
		home = gift,
		ends = if Rob.on("Streak") then now() + D.StreakTime else nil,
		limit = worth - cash,
		full = (if b then b.full else loot) >= Config.Bank.MaxLoot, -- (client/OffersClient: the one quiet offer)
	}
	if Rob.onPaid then
		Rob.onPaid(player, cash) -- (the bounty: server/Heat)
	end
	Rob.empty(player)
	jumps[player] = { at = os.clock(), near = false }
	return cash, lines
end

-- (27 Dec, Config.Robberies.Jump) NEXT on the pay card: where he and his car come out { place, way it looks }, or nil.
-- Main.server's FastTravel does it. Once after each pay (and once "the card is up": go = false). His stars stay on him; with a
-- police player anywhere near him or near the place he drives there himself. Somebody came out there just now: a car further back
local cameOut: { [string]: { at: number, n: number } } = {}
function Rob.jump(player: Player, id: string, go: boolean): { Vector3 }?
	local spot = (D.Jump :: any)[id]
	local j = jumps[player]
	if not spot or not Rob.on("Jump") or not j or j.used or os.clock() - j.at > D.JumpTime or (j.near and not go) then
		return nil
	end
	if player:GetAttribute("CopNear") or workspace:GetAttribute("Rob_" .. id) then
		return nil
	end
	local root = Rob.rootOf(player)
	for _, o in Players:GetPlayers() do
		local r = if o:GetAttribute("Officer") then Rob.rootOf(o) else nil
		if r and (flat(r.Position, spot[1]) < D.JumpCop or (root and flat(r.Position, root.Position) < D.JumpCop)) then
			return nil
		end
	end
	if not go then
		j.near = true
		return spot
	end
	j.used = true
	local c = cameOut[id]
	c = { at = os.clock(), n = if c and os.clock() - c.at < 20 then (c.n + 1) % 4 else 0 }
	cameOut[id] = c
	return { spot[1] - spot[2] * (24 * c.n), spot[2] }
end

-- (31 Dec) he was refused after all ("Get in your car first"): NEXT is still his
function Rob.jumpBack(player: Player)
	local j = jumps[player]
	if j then
		j.used = nil
	end
end

---------------------------------------------------------------------
local function step(player: Player)
	watch(player)
	local l = locks[player]
	if l then
		local root = footRoot(player)
		local gone = player:GetAttribute("Lockup") or player:GetAttribute("Officer") or now() > l.alive + D.LockTime or now() > l.t0 + D.LockMost
		if not root or (root.Position - l.at).Magnitude > H.Kinds[l.kind].leash or gone then
			closeLock(player, l, true)
		elseif l.p.ends and now() > l.t0 + l.p.ends + 0.3 then
			closeLock(player, l, false) -- (the last note is down)
		end
	end
	local b = bags[player]
	if not b then
		return
	end
	if not player:GetAttribute("Loot") then
		bags[player] = nil
		player:SetAttribute("LootMelt", nil)
		return
	end
	local root = rideRoot(player)
	if root then
		local vel = root.AssemblyLinearVelocity
		local v = Vector3.new(vel.X, 0, vel.Z).Magnitude
		if b.speed - v > D.HitDrop * STEP then
			Rob.hit(player)
		end
		b.speed = v
	else
		b.speed = 0
	end
	if (player:GetAttribute("InTrolley") or player:GetAttribute("InBlackout")) and player:GetAttribute("LootMelt") then
		Rob.loud(player) -- (still inside the bank: the drive hasn't begun)
	end
	local melt = player:GetAttribute("LootMelt")
	if type(melt) == "number" and now() > melt then
		lose(player, b.full * D.Melt * STEP, "late")
	end
end

function Rob.init(c: any, police: any)
	ctx, Police = c, police
	push = ctx.remote("RemoteEvent", "RobPush")
	local call: RemoteFunction = ctx.remote("RemoteFunction", "RobCall")
	call.OnServerInvoke = function(player: Player, what: any, arg: any)
		if what == "hand" then
			return hand(player, arg)
		elseif what == "letgo" then
			Rob.letgo(player)
		end
		return true
	end
	table.insert(Police.onBusted, function(player: Player)
		Rob.letgo(player)
		Rob.breakStreak(player)
		bags[player] = nil
		player:SetAttribute("LootMelt", nil)
	end)
	Players.PlayerRemoving:Connect(function(player)
		local l = locks[player]
		locks[player], bags[player], streaks[player], within[player], jumps[player] = nil, nil, nil, nil, nil
		if l and l.letgo then
			l.letgo(l.n)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(STEP)
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(step, player)
				if not ok then
					warn("[CityLegends] Rob:", err)
				end
			end
			for id, s in shutters do
				if s.ends > 0 and not s.falling and now() > s.ends - 3 then
					s.falling = true
					slide(s, true, 3)
					task.delay(math.max(0, s.ends - now()), shut, id, s)
				end
			end
		end
	end)
end

return Rob
