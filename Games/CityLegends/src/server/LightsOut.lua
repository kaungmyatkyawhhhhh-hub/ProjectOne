--[[
	LightsOut (server, 31 Dec 2026): the CB Bank robbery without a held button (rules and numbers: shared/LightsOutData; screen:
	client/LightsOutClient). The clients move their own bodies; everything that is worth money is decided here, from where the
	body really is: what is taken, who is caught in a beam, both locks, the way out. No remote from the player: nothing to fake.
	One run for the bank, a bag for each player: a friend takes nothing away from you, he only makes the two locks easier.
	Attributes on workspace: LightsOut = "seed,start" while it runs; LightsOutLit = s of light added by mistakes; LightsOutVault =
	server time the vault door begins to swing; LightsOutKey = "which lock,until". On the player: InBlackout.
	Remote: LightsOutPush { kind = "took" | "caught" | "out" | "lost" | "full" }. Off switch: Config.Robberies.LightsOut.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Who = require(Shared:WaitForChild("Who"))
local D = require(Shared:WaitForChild("LightsOutData"))
local Rob = require(script.Parent:WaitForChild("Rob"))

local LightsOut = {}

-- what the bank gives: its frame, and what it does itself (noise, stars, the vault's door, the lock for the next)
export type Bank = {
	origin: Vector3, look: Vector3, front: CFrame, back: CFrame,
	noise: (Player) -> (), wanted: (Player) -> (), vault: () -> (), over: (seconds: number) -> (), free: () -> boolean,
}
type Man = {
	character: Model, got: number, trays: { [number]: boolean }, hands: { [number]: number }, nextHand: number,
	seen: number, calm: number, lift: number, lastAt: number, lastPos: Vector3, x: number, z: number, loud: boolean,
}
type Run = { plan: any, t0: number, men: { [Player]: Man }, extra: number, bolts: number, key: number?, keyAt: number, open: number?, empty: number, any: boolean, last: number, had: { [number]: any } }

local bank: Bank
local Police: any
local push: RemoteEvent
local prompt: ProximityPrompt
local run: Run? = nil
local rng = Random.new()

local function now(): number
	return workspace:GetServerTimeNow()
end

local function leave(r: Run, player: Player, kind: string)
	r.men[player] = nil
	if player.Parent then
		player:SetAttribute("InBlackout", nil)
		push:FireClient(player, { kind = kind, bag = player:GetAttribute("Loot") or 0 })
	end
end

local function lose(r: Run, player: Player)
	if player:GetAttribute("Loot") then
		Rob.empty(player)
		Rob.breakStreak(player)
	end
	leave(r, player, "lost")
end

-- he is one of them from the first thing he touches: who only stands in the bank isn't
local function join(r: Run, player: Player, x: number, z: number, pos: Vector3): Man?
	local m = r.men[player]
	if m or player:GetAttribute("Guide") or not Police.mayRob(player) then
		return m
	end
	-- (what he took stays taken when he goes out and comes in again, or leaves the game and comes back)
	local had = r.had[player.UserId] or { trays = {}, hands = {} }
	r.had[player.UserId] = had
	local man: Man = {
		character = player.Character :: Model, got = 0, trays = had.trays, hands = had.hands, nextHand = 0, seen = 0, calm = 0, lift = 0,
		lastAt = now(), lastPos = pos, x = x, z = z, loud = false,
	}
	r.men[player] = man
	player:SetAttribute("InBlackout", true)
	return man
end

-- somebody whose body jumps from one thing to the next gets nothing for it
local function person(m: Man, pos: Vector3): boolean
	return (pos - m.lastPos).Magnitude <= D.Fastest * (now() - m.lastAt) + 8
end

local function pay(r: Run, player: Player, m: Man, pos: Vector3, worth: { number }, what: any)
	local total, added = Rob.addLoot(player, rng:NextInteger(worth[1], worth[2]), Config.Bank.MaxLoot, m.loud, "bank")
	m.lastAt, m.lastPos, m.got = now(), pos, m.got + added
	r.any = true
	player:SetAttribute("BankLoot", true)
	what.kind, what.amount, what.total, what.full = "took", added, total, total >= Rob.cap(player)
	push:FireClient(player, what)
end

local function caught(r: Run, player: Player, m: Man, why: string)
	m.calm, m.seen = now() + D.Calm, 0
	r.extra += D.HitLight
	workspace:SetAttribute("LightsOutLit", r.extra)
	bank.noise(player)
	bank.wanted(player)
	m.loud = true
	Rob.loud(player)
	Rob.shake(player, D.Cost, "late")
	push:FireClient(player, { kind = "caught", why = why })
end

-- beams and cameras: only in the light, and only if it is a hit however late the server sees him
local function danger(r: Run, player: Player, m: Man, t: number, x: number, z: number, feet: number, dt: number)
	if now() < m.calm then
		return
	end
	local a, b = t - D.Lag[1], t - D.Lag[2]
	local cam = false
	if D.power(r.plan, a) == "light" and D.power(r.plan, b) == "light" then
		for _, v in r.plan.movers do
			if D.touch(v, a, x, z, feet) and D.touch(v, b, x, z, feet) then
				if v.kind == "beam" then
					caught(r, player, m, "beam")
					return
				end
				cam = true
			end
		end
	end
	m.seen = if cam then m.seen + dt else 0
	if m.seen >= D.SeeTime then
		caught(r, player, m, "cam")
	end
end

local function locks(r: Run, player: Player, x: number, z: number, pos: Vector3)
	if r.key and now() > r.keyAt + D.KeyTime then
		r.key = nil
		workspace:SetAttribute("LightsOutKey", nil)
	end
	for k, at in D.Keys do
		if D.near(at, x, z, D.KeyR) and r.key ~= k then
			local m = join(r, player, x, z, pos)
			if not m then
				return
			end
			if not r.key then
				r.key, r.keyAt = k, now()
				workspace:SetAttribute("LightsOutKey", k .. "," .. now() + D.KeyTime)
			elseif now() < r.keyAt + D.BoltTime then
				continue
			elseif person(m, pos) and r.bolts + 1 < D.Bolts then
				r.bolts += 1 -- (one bolt is out; the clock for the way back runs)
				r.key, r.keyAt = k, now()
				workspace:SetAttribute("LightsOutBolts", r.bolts)
				workspace:SetAttribute("LightsOutKey", k .. "," .. now() + D.KeyTime)
			elseif person(m, pos) then
				r.open = r.t0 + D.swing(r.plan, now() - r.t0)
				workspace:SetAttribute("LightsOutKey", nil)
				workspace:SetAttribute("LightsOutVault", r.open)
				task.delay(r.open - now(), function()
					if run == r then
						bank.vault()
					end
				end)
			end
			m.lastAt, m.lastPos = now(), pos
		end
	end
end

local function take(r: Run, player: Player, x: number, z: number, pos: Vector3)
	if (player:GetAttribute("Loot") or 0) >= Rob.cap(player) then
		return
	end
	local m = r.men[player]
	for i, at in r.plan.trays do
		local deep = i > D.HallTrays -- behind the round door
		if D.near(at, x, z, D.TrayR) and not (m and m.trays[i]) and not (deep and (not r.open or now() < r.open + D.Swing)) then
			m = join(r, player, x, z, pos)
			if m and not m.trays[i] and person(m, pos) then
				m.trays[i] = true
				pay(r, player, m, pos, if deep then D.VaultPay else D.TrayPay, { tray = i })
			end
			return
		end
	end
	if not r.open or now() < r.open + D.Swing then
		return
	end
	for i, at in D.Carts do
		if D.near(at, x, z, D.CartR) then
			m = join(r, player, x, z, pos)
			local n = if m then m.hands[i] or 0 else D.CartHands
			if m and n < D.CartHands and now() >= m.nextHand and person(m, pos) then
				m.hands[i] = n + 1
				m.nextHand = now() + D.HandTime
				pay(r, player, m, pos, D.HandPay, { cart = i, n = n + 1 })
			end
			return
		end
	end
end

local function step(r: Run, player: Player, t: number, dt: number)
	local m = r.men[player]
	local root = Who.foot(player)
	if not root then
		if m then
			lose(r, player) -- (fell over in there)
		end
		return
	end
	if player:GetAttribute("Officer") or player:GetAttribute("Lockup") then
		if m then
			leave(r, player, "lost") -- (Police.bust emptied the bag)
		end
		return
	end
	local pos = root.Position
	local x, z, y = D.own(bank.origin, bank.look, pos)
	if not D.inside(x, z) or y < -4 or y > 24 then
		if m then
			-- out of the front door while a person fits through (a moment late is fine). Anything else is not a way out
			local gap = D.gap(r.plan, t - 0.6, r.extra)
			local jumped = (pos - m.lastPos).Magnitude > D.Fastest * (now() - m.lastAt) + 30
			if z <= D.Hall.z0 and math.abs(m.x) < D.Door + 2 and m.z < D.Hall.z0 + 12 and gap >= D.Gap and not jumped then
				leave(r, player, "out")
			else
				lose(r, player)
			end
		end
		return
	end
	if m then
		if player.Character ~= m.character then
			lose(r, player)
			return
		end
		m.x, m.z = x, z
		danger(r, player, m, t, x, z, y - D.Stand, dt)
		-- the lift: it needs power, and so does its door
		m.lift = if D.atLift(x, z) and D.power(r.plan, t - D.Lag[1]) == "light" and m.got > 0 then m.lift + dt else 0
		if m.lift >= D.LiftTime then
			leave(r, player, "out")
			m.character:PivotTo(bank.back)
			return
		end
	end
	if not r.open then
		locks(r, player, x, z, pos)
	end
	take(r, player, x, z, pos)
end

-- the waiting chairs are real seats: a robber who only brushed one sat down in the middle of it all
local function seats(on: boolean)
	for _, p in workspace:GetPartBoundsInRadius(bank.origin, 75) do
		if p:IsA("Seat") then
			p.Disabled = not on
		end
	end
end

local function finish(r: Run)
	run = nil
	seats(true)
	for _, player in Players:GetPlayers() do
		local root = Who.foot(player)
		local inside = false
		if root then
			local x, z, y = D.own(bank.origin, bank.look, root.Position)
			inside = D.inside(x, z) and y > -4 and y < 24
		end
		if r.men[player] then
			lose(r, player)
		end
		if inside and now() - r.t0 >= r.plan.close then
			(player.Character :: Model):PivotTo(bank.front) -- (nobody is locked in, robber or not)
		end
	end
	for _, name in { "LightsOut", "LightsOutLit", "LightsOutVault", "LightsOutKey", "LightsOutBolts" } do
		workspace:SetAttribute(name, nil)
	end
	-- (it opens as often as before: OpenSeconds + CooldownSeconds from one start to the next)
	local B = Config.Bank
	local rest = if r.any or r.open then math.max(B.CooldownSeconds, B.OpenSeconds + B.CooldownSeconds - (now() - r.t0)) else D.Again
	bank.over(rest)
	prompt.Enabled = false
	task.delay(rest, function()
		prompt.Enabled = run == nil
	end)
end

local function start(player: Player)
	local root = Who.foot(player)
	if run or not prompt.Enabled or not root or player:GetAttribute("Guide") or not Police.mayRob(player) then
		return
	end
	if (player:GetAttribute("Loot") or 0) >= Rob.cap(player) then
		push:FireClient(player, { kind = "full" })
		return
	end
	if not bank.free() then -- (last: from here on the bank is his)
		return
	end
	local seed = rng:NextInteger(1, 2 ^ 30)
	local r: Run = { plan = D.plan(seed), t0 = now(), men = {}, extra = 0, bolts = 0, key = nil, keyAt = 0, open = nil, empty = now(), any = false, last = now(), had = {} }
	run = r
	seats(false)
	prompt.Enabled = false
	workspace:SetAttribute("LightsOut", string.format("%d,%.3f", seed, r.t0))
	local x, z = D.own(bank.origin, bank.look, root.Position)
	join(r, player, x, z, root.Position)
end

local function beat()
	local r = run
	if not r then
		return
	end
	local dt = now() - r.last
	r.last = now()
	local t = now() - r.t0
	for _, player in Players:GetPlayers() do
		local ok, err = pcall(step, r, player, t, dt)
		if not ok then
			warn("[CityLegends] LightsOut:", err)
			if r.men[player] then
				lose(r, player)
			end
		end
	end
	if next(r.men) then
		r.empty = now()
	end
	if t >= r.plan.close or now() > r.empty + 3 then
		finish(r)
	end
end

-- the grille's two leaves over the front door: every screen moves them by itself (client/LightsOutRoom), here they only are
local function grille()
	local gun = game:GetService("ServerStorage"):FindFirstChild("GunKit")
	local from = gun and gun:FindFirstChild("Shutter")
	for side = 1, 2 do
		local leaf = if from then from:Clone() else Instance.new("Part")
		leaf.Name = "LightsOutGrille" .. side
		leaf.Size = Vector3.new(D.Door, 6.6, 0.4)
		leaf.Position = D.world(bank.origin, bank.look, if side == 1 then -4 else 4, 3.3, D.Hall.z0 + 0.6)
		leaf.Transparency = 1
		leaf.Anchored, leaf.CanCollide, leaf.CanQuery, leaf.CanTouch = true, false, false, false
		leaf.Parent = workspace
	end
end

function LightsOut.isIn(player: Player): boolean
	return run ~= nil and run.men[player] ~= nil
end

function LightsOut.init(ctx: any, police: any, b: Bank)
	bank, Police = b, police
	push = ctx.remote("RemoteEvent", "LightsOutPush")
	workspace:SetAttribute("LightsOutAt", b.origin)
	workspace:SetAttribute("LightsOutLook", b.look)
	local box = Instance.new("Part")
	box.Name = "MainSwitch"
	box.Size = Vector3.one * 0.4
	box.Position = D.world(b.origin, b.look, D.Switch.x, 4.4, D.Switch.z)
	box.Transparency = 1
	box.Anchored, box.CanCollide, box.CanQuery, box.CanTouch, box.CastShadow = true, false, false, false, false
	prompt = Instance.new("ProximityPrompt")
	prompt.Name = "LightsOut"
	prompt.ActionText = "Switch off the power"
	prompt.ObjectText = "CB Bank"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = box
	box.Parent = workspace
	grille()
	prompt.Triggered:Connect(start)
	table.insert(Police.onBusted, function(player: Player)
		if run and run.men[player] then
			leave(run, player, "lost")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		if run then
			run.men[player] = nil
		end
	end)
	RunService.Heartbeat:Connect(beat)
end

return LightsOut
