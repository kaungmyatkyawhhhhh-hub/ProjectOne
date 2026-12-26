--[[
	Rob (server, 26 Dec 2026): what every robbery shares (numbers: shared/RobData.lua, screen: client/RobClient.lua).
	  lock     taps while the marker is on the green, as in the car jobs: Rob.openLock. The server knows where the marker is,
	           the player only sends when he tapped
	  bag      what is in it (attribute Loot) and what the way back costs: a crash, a police hit, and after a loud robbery
	           every second you are late. Attribute LootMelt = server time from which it loses value
	  shutter  a clock on a building (attribute Shutter_<id> = server time it is down). Still inside = the bag is gone
	  payout   the streak (one bag after the other without being caught) and the hour's limit
	Each part has its switch in Config.Robberies; all of it is decided here.
	Remotes: RobPush (to the client), RobCall ("tap", "letgo").
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local D = require(Shared:WaitForChild("RobData"))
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

local function footRoot(player: Player): BasePart?
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum or hum.Health <= 0 then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- on foot or in the car
function Rob.rootOf(player: Player): BasePart?
	local root = footRoot(player)
	local car = if root then nil else ctx.getCar(player)
	return root or (car and car.PrimaryPart)
end

---------------------------------------------------------------------
-- The lock
---------------------------------------------------------------------
-- kind = a row of RobData.Locks, at = where it is. good(k) = one tap was right (false: stop, e.g. the bag is full),
-- miss() = a wrong one, done() = all of them, letgo() = walked away or stopped. narrow = 1 or smaller: the green part
type Lock = {
	kind: string,
	at: Vector3,
	narrow: number?,
	good: ((number) -> boolean?)?,
	miss: () -> (),
	done: () -> (),
	letgo: (() -> ())?,
	k: number,
	t0: number,
	zone: number,
	last: number,
}
local locks: { [Player]: Lock } = {}

local function setStep(player: Player, l: Lock, k: number, wait: number)
	local row = D.Locks[l.kind]
	local half = row.half[k] * (l.narrow or 1)
	-- (never at the very start: the marker has to travel to it)
	l.k, l.t0, l.zone, l.last = k, now() + wait, rng:NextNumber(math.max(0.35, half + 0.02), 1 - half - 0.02), 0
	push:FireClient(player, { kind = "lock", k = k, n = #row.sweep, t0 = l.t0, zone = l.zone, half = half, sweep = row.sweep[k] })
end

local function closeLock(player: Player, l: Lock, letgo: boolean)
	if locks[player] ~= l then
		return
	end
	locks[player] = nil
	push:FireClient(player, { kind = "unlock" })
	if letgo and l.letgo then
		l.letgo()
	end
end

function Rob.openLock(player: Player, o: any): boolean
	if locks[player] or not footRoot(player) then
		return false
	end
	local l = o :: Lock
	locks[player] = l
	setStep(player, l, 1, 0.7)
	return true
end

function Rob.letgo(player: Player)
	local l = locks[player]
	if l then
		closeLock(player, l, true)
	end
end

-- t: when he tapped, by the server's clock (his game knows it too). Too old or from the future: not a tap
local function tap(player: Player, t: any): any
	local l = locks[player]
	local root = footRoot(player)
	if not l or not root or player:GetAttribute("Officer") or type(t) ~= "number" or t ~= t or t > now() + 0.15 or t < now() - 1.5 or t < l.t0 or t <= l.last then
		return false
	end
	local row = D.Locks[l.kind]
	if (root.Position - l.at).Magnitude > row.leash + 3 then
		return false
	end
	l.last = t
	if math.abs(D.mark(t, l.t0, row.sweep[l.k]) - l.zone) <= row.half[l.k] * (l.narrow or 1) + D.Slack then
		local go = if l.good then l.good(l.k) else true
		if locks[player] ~= l then
			return "good"
		elseif l.k == #row.sweep then
			closeLock(player, l, false)
			l.done()
		elseif go == false then
			closeLock(player, l, true)
		else
			setStep(player, l, l.k + 1, 0.45)
		end
		return "good"
	end
	l.miss()
	if locks[player] == l then
		setStep(player, l, l.k, 0.8)
	end
	return "miss"
end

---------------------------------------------------------------------
-- The bag
---------------------------------------------------------------------
type Bag = { full: number, crash: number, late: number, shot: number, lastHit: number, speed: number }
local bags: { [Player]: Bag } = {}

function Rob.drops(): { Vector3 }
	local list = {}
	for _, name in { "Dropoff", "Dropoff2" } do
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
	local at = now() + D.Grace + (if far < math.huge then far else 0) / D.Sps
	if at > ((player:GetAttribute("LootMelt") :: number?) or 0) then
		player:SetAttribute("LootMelt", at)
	end
end

function Rob.addLoot(player: Player, amount: number, cap: number, loud: boolean?): (number, number)
	local total, added = Luxe.addLoot(player, amount, cap)
	local b = bags[player]
	if not b then
		b = { full = 0, crash = 0, late = 0, shot = 0, lastHit = 0, speed = 0 }
		bags[player] = b
	end
	b.full += added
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
	if b and rideRoot(player) and os.clock() - b.lastHit >= D.HitGap then
		b.lastHit = os.clock()
		lose(player, b.full * D.Hit, "crash")
	end
end

-- a police player's hit
function Rob.shake(player: Player, share: number)
	local b = bags[player]
	if b then
		lose(player, b.full * share, "shot")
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
			caught(player)
			within[player] = nil;
			(player.Character :: Model):PivotTo(s.out)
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
local hours: { [number]: { at: number, paid: number } } = {} -- (by UserId: coming back doesn't start the hour again)

function Rob.breakStreak(player: Player)
	streaks[player] = nil
	player:SetAttribute("RobStreak", nil)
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
	local hour = hours[player.UserId]
	if not hour or os.clock() - hour.at > 3600 then
		hour = { at = os.clock(), paid = 0 }
		hours[player.UserId] = hour
	end
	local worth = math.floor(loot * mult)
	local cash = math.floor(math.min(worth, math.max(worth * 0.1, D.Hour - hour.paid)))
	hour.paid += cash
	local lines = {
		bag = if b then math.max(b.full, loot) else loot,
		crash = if b then b.crash else 0,
		late = if b then b.late else 0,
		shot = if b then b.shot else 0,
		streak = n,
		extra = math.floor(loot * mult) - loot,
		ends = if Rob.on("Streak") then now() + D.StreakTime else nil,
		limit = worth - cash,
	}
	Rob.empty(player)
	return cash, lines
end

---------------------------------------------------------------------
local function step(player: Player)
	watch(player)
	local l = locks[player]
	if l then
		local root = footRoot(player)
		local gone = player:GetAttribute("Lockup") or player:GetAttribute("Officer") or now() > l.t0 + D.LockTime
		if not root or (root.Position - l.at).Magnitude > D.Locks[l.kind].leash or gone then
			closeLock(player, l, true)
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
		if what == "tap" then
			return tap(player, arg)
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
		locks[player], bags[player], streaks[player], within[player] = nil, nil, nil, nil
		if l and l.letgo then
			l.letgo()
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
