--[[
	Trolley (server, 1 Jan 2027): "The last shutter", the CB Bank branch in The Central (rules and numbers: shared/TrolleyData; screen:
	client/TrolleyClient). The clients move their own bodies; what is worth money is decided here, from where the body really is:
	blocks, which shutter he came through and how far it was open, the doors, who is shut in. The only word from a player is
	"leave the trolley", and that only costs him.
	One run for the branch, blocks for each player of his own: a friend takes nothing away from you.
	Attributes on workspace: Trolley = "seed,start,alarm" while it runs (alarm 0 = still silent). On the player: InTrolley (in the
	rooms), Push = share of his speed behind the trolley (client/Sprint), Blocks = "n/cap" on it.
	Remotes: TrolleyPush { kind = "in" | "took" | "out" | "car" | "left" | "stuck" | "lost" | "full"
	| "seen" (by a camera or the line: amount = what the blocks he lost were worth) | "slipped" (out, and nobody had seen him) | "police" }, TrolleyCall (let go of it).
	The room: workspace.CentralBank, made by tools/yangon/CentralBank33.luau. Without it this stays off. Off: Config.Robberies.Trolley.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Who = require(Shared:WaitForChild("Who"))
local D = require(Shared:WaitForChild("TrolleyData"))
local Rob = require(script.Parent:WaitForChild("Rob"))

local Trolley = {}

type Cart = { character: Model, model: Model?, n: number, cap: number, worth: number, out: boolean, pays: { number } }
type Man = { character: Model, room: number, x: number, z: number, nextAt: number, lastAt: number, lastPos: Vector3, had: { [number]: boolean }, calm: number }
type Run = { seed: number, plan: any, t0: number, alarm: number?, by: Player, men: { [Player]: Man }, had: { [number]: any }, any: boolean, empty: number }

local ctx: any
local Police: any
local push: RemoteEvent
local run: Run? = nil
local carts: { [Player]: Cart } = {}
local doors: { [number]: { prompt: ProximityPrompt, out: CFrame, into: CFrame } } = {}
local closed = false
local rng = Random.new()

local function now(): number
	return workspace:GetServerTimeNow()
end

---------------------------------------------------------------------
-- the trolley: welded to him, no weight, everybody sees how full it is
---------------------------------------------------------------------
local function drop(player: Player)
	local c = carts[player]
	carts[player] = nil
	if c and c.model then
		c.model:Destroy()
	end
	if player.Parent then
		player:SetAttribute("Push", nil)
		player:SetAttribute("Blocks", nil)
	end
end

local function kit(name: string, size: Vector3): BasePart
	local box = ReplicatedStorage:FindFirstChild("HandKit")
	local from = box and box:FindFirstChild(name)
	local p: any
	if from and from:IsA("BasePart") then
		p = from:Clone()
	else
		p = Instance.new("Part")
		p.Size = size
	end
	p.Name = name
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
	return p
end

local function weld(model: Model, root: BasePart, p: BasePart, off: CFrame)
	p:PivotTo(root.CFrame * off)
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = root, p
	w.Parent = p
	p.Parent = model
end

-- (HandKit.Cart: the pivot is 3.2 over the floor, its long side is x; he pushes it along its long side)
local CART = CFrame.new(0, 0.2, -4.6) * CFrame.Angles(0, -math.pi / 2, 0) -- (its red handle towards him)
local function stack(c: Cart, root: BasePart)
	local m = c.model
	if not m then
		m = Instance.new("Model")
		m.Name = "Trolley"
		c.model = m
		weld(m, root, kit("Cart", Vector3.new(5.9, 4, 3.3)), CART)
		m.Parent = c.character
		return
	end
	if c.n % 2 == 0 then
		return -- (two blocks are one bundle on it)
	end
	local i = c.n // 2 -- four on a layer
	local b = kit("Bundle", Vector3.new(2.28, 0.53, 1.06))
	weld(m, root, b, CART * CFrame.new(-1.25 + 2.5 * (i % 2), 0.3 + 0.55 * (i // 4), -0.6 + 1.2 * (i // 2 % 2)))
end

-- the block on top falls off
local function unstack(c: Cart)
	local m = c.model
	local top: any = nil
	for _, p in if m then m:GetChildren() else {} do
		if p.Name == "Bundle" then
			top = p
		end
	end
	if top then
		top:Destroy()
	end
end

local function shows(player: Player, c: Cart)
	player:SetAttribute("Push", D.push(c.n))
	player:SetAttribute("Blocks", c.n .. "/" .. c.cap)
end

-- he lets go of it: what fits in his hands stays his
local function leaveIt(player: Player, kind: string)
	local c = carts[player]
	if not c then
		return
	end
	local loot = (player:GetAttribute("Loot") :: number?) or 0
	if c.worth > 0 and loot > 0 then
		Rob.shake(player, math.min(1, c.worth * (1 - D.Keep) / loot), "late")
	end
	drop(player)
	push:FireClient(player, { kind = kind, bag = player:GetAttribute("Loot") or 0 })
end

---------------------------------------------------------------------
-- in and out
---------------------------------------------------------------------
local function leave(r: Run, player: Player, kind: string)
	r.men[player] = nil
	if player.Parent then
		player:SetAttribute("InTrolley", nil)
		push:FireClient(player, { kind = kind, bag = player:GetAttribute("Loot") or 0 })
	end
end

local function place(player: Player, cf: CFrame)
	local character = player.Character
	if character then
		character:PivotTo(cf)
	end
end

local function lose(r: Run, player: Player)
	drop(player)
	if player:GetAttribute("Loot") then
		Rob.empty(player)
		Rob.breakStreak(player)
	end
	leave(r, player, "lost")
	place(player, doors[0].out)
end

local function tell(r: Run)
	workspace:SetAttribute("Trolley", string.format("%d,%.3f,%.3f", r.seed, r.t0, r.alarm or 0))
end

local function wanted(player: Player, cap: number)
	local stars = if cap == D.Front.cap then D.Front.stars else D.Goods.stars
	Police.setWanted(player, math.max(Police.getWanted(player), stars), "central")
end

local function alarm(r: Run, who: Player)
	if r.alarm then
		return
	end
	r.alarm = now()
	tell(r)
	Police.robbed("central", who, "CB Bank, The Central", D.Pos)
	for player in r.men do
		local c = carts[player]
		wanted(player, if c then c.cap else D.Goods.cap)
		Rob.loud(player)
	end
end

local function goIn(r: Run, player: Player, line: number)
	local cap = if line == 0 then D.Front.cap else D.Goods.cap
	local at = doors[line].into
	local x, z = D.own(at.Position)
	drop(player)
	r.men[player] = {
		character = player.Character :: Model, room = D.section(x), x = x, z = z, nextAt = now() + 0.6, lastAt = now(), lastPos = at.Position, had = {}, calm = now() + 1.5,
	}
	r.had[player.UserId] = true
	player:SetAttribute("InTrolley", true)
	place(player, at)
	local c: Cart = { character = player.Character :: Model, model = nil, n = 0, cap = cap, worth = 0, out = false, pays = {} }
	carts[player] = c
	local root = Who.foot(player)
	if root then
		stack(c, root)
	end
	shows(player, c)
	push:FireClient(player, { kind = "in", line = line, cap = cap })
	if r.alarm then
		wanted(player, cap)
	elseif line == 0 then
		alarm(r, player)
	end
end

local function pressed(player: Player, line: number)
	local root = Who.foot(player)
	if closed or not root or player:GetAttribute("Guide") or player:GetAttribute("Lockup") or carts[player] then
		return
	end
	local r = run
	if r then
		local t = if r.alarm then now() - r.alarm else nil
		if D.gap(r.plan, line, t) < D.WithCart or r.men[player] then
			return
		end
		if player:GetAttribute("Officer") then
			place(player, doors[line].into) -- (police: in after them, nothing else)
			push:FireClient(player, { kind = "cop" })
			for robber in r.men do
				push:FireClient(robber, { kind = "police" })
			end
			return
		end
		if r.had[player.UserId] then
			return -- (once a round)
		end
	end
	if not Police.mayRob(player) then
		return
	end
	if ((player:GetAttribute("Loot") :: number?) or 0) >= Rob.cap(player) then
		push:FireClient(player, { kind = "full" })
		return
	end
	if not r then
		local seed = rng:NextInteger(1, 2 ^ 30)
		r = { seed = seed, plan = D.plan(seed), t0 = now(), alarm = nil, by = player, men = {}, had = {}, any = false, empty = now() } :: Run
		run = r
		Trolley.seats(false)
		tell(r :: Run)
	end
	goIn(r :: Run, player, line)
end

---------------------------------------------------------------------
-- every beat
---------------------------------------------------------------------
local function take(r: Run, player: Player, m: Man, c: Cart, x: number, z: number, pos: Vector3)
	local loot = (player:GetAttribute("Loot") :: number?) or 0
	if now() < m.nextAt or c.n >= c.cap or loot >= Rob.cap(player) then
		return
	end
	for i, b in r.plan.blocks do
		if not m.had[i] and b.room == m.room and (b.x - x) ^ 2 + (b.z - z) ^ 2 <= D.Reach ^ 2 then
			-- (somebody whose body jumps from one to the next gets nothing for it)
			if (pos - m.lastPos).Magnitude > D.Fastest * (now() - m.lastAt) + 8 then
				m.nextAt = now() + 1
				m.lastAt, m.lastPos = now(), pos
				return
			end
			m.had[i] = true
			m.nextAt, m.lastAt, m.lastPos = now() + D.Every, now(), pos
			local total, added = Rob.addLoot(player, b.pay, Config.Bank.MaxLoot, r.alarm ~= nil, "bank")
			player:SetAttribute("BankLoot", true)
			c.n += 1
			c.worth += added
			table.insert(c.pays, added)
			r.any = true
			local root = Who.foot(player)
			if root then
				stack(c, root)
			end
			shows(player, c)
			push:FireClient(player, { kind = "took", i = i, n = c.n, cap = c.cap, red = b.red, amount = added, total = total, full = c.n >= c.cap or total >= Rob.cap(player) })
			return
		end
	end
end

-- the camera's circle or the line on the floor touched him: the alarm; when it rings already, the blocks on top
local function seen(r: Run, player: Player, m: Man, x: number, z: number, y: number)
	local at = now()
	local t = at - r.t0
	local feet = y - D.Stand
	if at < m.calm or not D.touch(r.plan, x, z, feet, t - D.Late[1]) then
		return
	end
	local e = D.touch(r.plan, x, z, feet, t - D.Late[2])
	if not e then
		return
	end
	m.calm = at + D.Calm
	local lost = 0
	local c = carts[player]
	if r.alarm and c and c.n > 0 then
		local pay = 0
		for _ = 1, math.min(D.Cost, c.n) do
			pay += table.remove(c.pays) or 0
			c.n -= 1
			if c.n % 2 == 0 then
				unstack(c)
			end
		end
		local was = (player:GetAttribute("Loot") :: number?) or 0
		Rob.take(player, pay)
		lost = was - ((player:GetAttribute("Loot") :: number?) or 0)
		c.worth = math.max(0, c.worth - lost)
		shows(player, c)
	end
	local first = not r.alarm
	alarm(r, player)
	push:FireClient(player, { kind = "seen", by = e.kind, lost = lost, first = first })
end

-- through a line: only through its free opening, and only as far as it was still open a moment ago. false = that was no way
local function through(r: Run, player: Player, line: number, along: number, t: number?): boolean
	local gx, gz, half, byX = D.gate(r.plan, line)
	local gap = D.gap(r.plan, line, if t then t - D.Lag else nil)
	if math.abs(along - (if byX then gz else gx)) > half + 1 or gap < D.Slide then
		return false
	end
	if carts[player] and gap < D.WithCart then
		leaveIt(player, "stuck")
	end
	return true
end

local function step(r: Run, player: Player, m: Man, t: number?)
	local root = Who.foot(player)
	if not root or player.Character ~= m.character then
		lose(r, player)
		return
	end
	if player:GetAttribute("Officer") or player:GetAttribute("Lockup") then
		drop(player)
		leave(r, player, "lost")
		return
	end
	local pos = root.Position
	local x, z, y = D.own(pos)
	if not D.inside(x, z, y) then
		lose(r, player) -- (the doors are the only way: fast travel, a fall, a cheat)
		return
	end
	local room = D.section(x)
	if room ~= m.room then
		local line = math.min(room, m.room)
		if math.abs(room - m.room) > 1 or not through(r, player, line, z, t) then
			lose(r, player)
			return
		end
		m.room = room
	end
	m.x, m.z = x, z
	seen(r, player, m, x, z, y)
	local c = carts[player]
	if r.alarm and ((player:GetAttribute("WantedLeft") :: number?) or 0) < D.HoldStars then
		wanted(player, if c then c.cap else D.Goods.cap) -- (the alarm rings: the stars don't run out while he is still in the bank)
	end
	if c then
		take(r, player, m, c, x, z, pos)
	end
	if D.trapped(r.plan, room, t) then
		lose(r, player)
		return
	end
	local door = D.atDoor(x, z)
	if door and now() - r.t0 > 1 and through(r, player, door, if door == 0 then x else z, t) then
		c = carts[player]
		if c then
			c.out = true
		end
		leave(r, player, "out")
		place(player, doors[door].out)
		if r.alarm then
			Rob.loud(player) -- (from here on the way back counts)
		elseif player:GetAttribute("Loot") and c and c.n > 0 then
			-- nobody saw him: two stars, a moment later. There is always a way home to win
			task.delay(4, function()
				if player.Parent and player:GetAttribute("Loot") and not player:GetAttribute("Lockup") then
					Police.setWanted(player, math.max(Police.getWanted(player), D.SlipStars), "central")
					Rob.loud(player)
					Police.robbed("central", player, "CB Bank, The Central", D.Pos)
				end
			end)
			push:FireClient(player, { kind = "slipped" })
		end
	end
end

-- outside with the trolley: into a car = loaded
local function outside(player: Player, c: Cart)
	local root = Who.foot(player)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if (not player.Character and ctx.getCar(player)) or (root and hum and hum.SeatPart) then
		drop(player)
		push:FireClient(player, { kind = "car", bag = player:GetAttribute("Loot") or 0 })
	elseif player.Character ~= c.character or not root or not player:GetAttribute("Loot") then
		drop(player)
	end
end

-- (a robber who only brushed a bench sat down in the middle of it all. Not the seats of cars)
function Trolley.seats(on: boolean)
	for _, p in workspace:GetPartBoundsInRadius(D.Pos, 130) do
		if p:IsA("Seat") and p.Anchored then
			p.Disabled = not on
		end
	end
end

local function finish(r: Run)
	run = nil
	Trolley.seats(true)
	for player in r.men do
		lose(r, player)
	end
	for _, player in Players:GetPlayers() do -- (police who ran in, or anybody: nobody is locked in)
		local root = Who.foot(player)
		if root then
			local x, z, y = D.own(root.Position)
			if D.inside(x, z, y) then
				place(player, doors[0].out)
			end
		end
	end
	workspace:SetAttribute("Trolley", nil)
	local B = Config.Bank
	local rest = if r.any then math.max(B.CooldownSeconds, B.OpenSeconds + B.CooldownSeconds - (now() - r.t0)) else D.Again
	closed = true
	for _, d in doors do
		d.prompt.Enabled = false
	end
	workspace:SetAttribute("Rob_central", now() + rest)
	task.delay(rest, function()
		closed = false
		workspace:SetAttribute("Rob_central", nil)
		for _, d in doors do
			d.prompt.Enabled = true
		end
	end)
end

local function beat()
	for player, c in carts do
		if c.out or not run then
			outside(player, c)
		end
	end
	local r = run
	if not r then
		return
	end
	if not r.alarm and now() - r.t0 > D.QuietMost then
		alarm(r, r.by)
	end
	local t = if r.alarm then now() - r.alarm else nil
	for player, m in r.men do
		local ok, err = pcall(step, r, player, m, t)
		if not ok then
			warn("[CityLegends] Trolley:", err)
			if r.men[player] then
				lose(r, player)
			end
		end
	end
	for line, d in doors do
		d.prompt.Enabled = D.gap(r.plan, line, t) >= D.WithCart
	end
	if next(r.men) then
		r.empty = now()
	end
	if (t and t >= r.plan.close) or now() > r.empty + 2 then
		finish(r)
	end
end

---------------------------------------------------------------------
-- where you come out: on the ground that is really there
local function ground(x: number, z: number): Vector3
	local from = D.world(x, 6, z)
	local hit = workspace:Raycast(from, Vector3.new(0, -12, 0), RaycastParams.new())
	return (if hit then hit.Position else D.world(x, -0.5, z)) + Vector3.new(0, 3.2, 0)
end

local function door(line: number, words: string, name: string, x: number, z: number, outAt: Vector3, outLook: Vector3, inAt: Vector3, inLook: Vector3)
	local box = Instance.new("Part")
	box.Name = "TrolleyDoor" .. line
	box.Size = Vector3.one * 0.4
	box.Position = D.world(x, 4, z)
	box.Transparency = 1
	box.Anchored, box.CanCollide, box.CanQuery, box.CanTouch, box.CastShadow = true, false, false, false, false
	local p = Instance.new("ProximityPrompt")
	p.Name = name
	p.ActionText = words
	p.ObjectText = "CB Bank"
	p.HoldDuration = 0
	p.MaxActivationDistance = 11
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = Enum.KeyCode.E
	p.Parent = box
	box.Parent = workspace
	doors[line] = { prompt = p, out = CFrame.lookAt(outAt, outAt + outLook), into = CFrame.lookAt(inAt, inAt + inLook) }
	p.Triggered:Connect(function(player: Player)
		pressed(player, line)
	end)
end

-- (only for the offline test: he stands in that room)
function Trolley.test(player: Player, room: number)
	local m = run and run.men[player]
	if m then
		m.room = room
	end
end

function Trolley.isIn(player: Player): boolean
	return run ~= nil and run.men[player] ~= nil
end

function Trolley.init(c: any, police: any)
	if Config.activeMap() ~= "Yangon" or not Rob.on("Trolley") then
		return
	end
	if not workspace:FindFirstChild("CentralBank", true) then
		warn("[CityLegends] Trolley: workspace.CentralBank is missing (tools/yangon/CentralBank33.luau): no robbery in The Central")
		workspace:SetAttribute("Rob_central", now() + 1e6) -- (grey on the maps)
		return
	end
	ctx, Police = c, police
	push = ctx.remote("RemoteEvent", "TrolleyPush")
	local call: RemoteEvent = ctx.remote("RemoteEvent", "TrolleyCall")
	call.OnServerEvent:Connect(function(player: Player)
		leaveIt(player, "left")
	end)
	local f, g, r = D.Front, D.Goods, D.Room
	door(0, "Storm the bank", "TrolleyFront", f.x, -0.8, ground(f.x, -6), -D.In, D.world(f.x, D.Stand, r.z0 + 5), D.In)
	door(5, "Sneak in by the goods door", "TrolleyGoods", g.x + 2.4, g.z, ground(g.x + 8, g.z), D.Along, D.world(r.x1 - 6, D.Stand, g.z), -D.Along)
	table.insert(Police.onBusted, function(player: Player)
		drop(player)
		if run and run.men[player] then
			leave(run, player, "lost")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		drop(player)
		if run then
			run.men[player] = nil
		end
	end)
	RunService.Heartbeat:Connect(beat)
end

return Trolley
