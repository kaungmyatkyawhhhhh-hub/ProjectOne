--!strict
-- LTDServer: players, gold, crates, the boss prize, and the match (rules in Sim). This test version does not save between visits.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LTD = game:GetService("ReplicatedStorage"):WaitForChild("LTD")
local Cfg = require(LTD:WaitForChild("Config")) :: any
local Sim = require(script:WaitForChild("Sim")) :: any
local State, Act, Fx, Snap = LTD:WaitForChild("State"), LTD:WaitForChild("Act") :: RemoteEvent, LTD:WaitForChild("Fx") :: RemoteEvent, LTD:WaitForChild("Snap") :: UnreliableRemoteEvent
local Units = State:WaitForChild("Units")
local STEP, rng = 1 / 20, Random.new()
local sim: any, spare, ticks, version, empties, speed = nil, 0, 0, -1, 0, 1
local hold, skipped = 0, {} :: { [Player]: boolean } -- the match waits while the boss entrance plays
local calls: { [Player]: { n: number, at: number } } = {}

local function set(o: Instance, k: string, v: any)
	if o:GetAttribute(k) ~= v then
		o:SetAttribute(k, v)
	end
end
local function get(o: Instance, k: string): any
	return o:GetAttribute(k)
end
-- a copy of a unit: new, one more star, or gold when it is full
local function give(p: Player, kind: string): (boolean, number)
	local stars = get(p, "U_" .. kind) or 0
	if stars >= Cfg.MaxStars then
		set(p, "Gold", get(p, "Gold") + Cfg.CopyGold)
		return false, stars
	end
	set(p, "U_" .. kind, stars + 1)
	if stars == 0 then
		local n = 0
		for _, k in Cfg.UnitOrder do
			n += if get(p, "E_" .. k) then 1 else 0
		end
		set(p, "E_" .. kind, n < Cfg.Loadout)
	end
	return stars == 0, stars + 1
end
local function loadout(p: Player): any
	local l = {}
	for _, k in Cfg.UnitOrder do
		if get(p, "E_" .. k) then
			l[k] = get(p, "U_" .. k)
		end
	end
	return l
end
local function publish()
	for _, p in Players:GetPlayers() do
		local s = sim and sim.players[p.UserId]
		set(p, "Coins", if s then s.coins else 0)
	end
	if sim and version ~= sim.version then
		version = sim.version
		for _, c in Units:GetChildren() do
			if not sim.units[tonumber(c.Name)] then
				c:Destroy()
			end
		end
		for id, u in sim.units do
			local c = Units:FindFirstChild(tostring(id)) or Instance.new("Configuration")
			for _, k in { "pos", "kind", "level", "owner", "star", "spent" } do
				set(c, k, u[k])
			end
			c.Name = tostring(id)
			c.Parent = Units
		end
	end
	set(State, "Wave", if sim then sim.wave else 0)
	set(State, "BaseHP", if sim then math.ceil(sim.baseHP) else Cfg.BaseHP)
	set(State, "Boss", if sim and sim.boss then math.max(0, sim.boss.hp / sim.boss.max) else -1)
	set(State, "Speed", speed)
	set(State, "Result", if sim then sim.result else "")
	set(State, "Phase", if sim then sim.phase else "Ready")
end
local function endMatch()
	sim, version, hold = nil, -1, 0
	Units:ClearAllChildren()
	publish()
end
local function reward()
	for _, p in Players:GetPlayers() do
		if sim.players[p.UserId] then
			local win = sim.result == "Win"
			local gold = Cfg.WaveGold * (if win then #Cfg.Waves else sim.wave - 1) + (if win then Cfg.WinGold else 0)
			set(p, "Gold", get(p, "Gold") + gold)
			local drop, new, star = false, false, 0
			if win then
				set(p, "Wins", get(p, "Wins") + 1)
				set(p, "Miss", get(p, "Miss") + 1)
				if rng:NextNumber() < Cfg.DropChance or get(p, "Miss") >= Cfg.DropSure then
					drop = true
					set(p, "Miss", 0)
					new, star = give(p, "Silbon")
				end
			end
			Fx:FireClient(p, { { t = "end", win = win, gold = gold, wave = sim.wave, drop = drop, new = new, star = star } })
		end
	end
end
RunService.Heartbeat:Connect(function(dt)
	if not sim or sim.phase == "Result" or os.clock() < hold then
		return
	end
	if RunService:IsStudio() and workspace:GetAttribute("LTD_Speed") then
		speed = workspace:GetAttribute("LTD_Speed") :: number
	end
	spare += math.min(dt, 0.25) * speed
	local moved = false
	while spare >= STEP and sim.phase ~= "Result" do
		spare -= STEP
		ticks += 1
		moved = true
		sim:step(STEP)
	end
	if not moved then
		return
	end
	publish()
	if #sim.events > 0 then
		Fx:FireAllClients(sim.events)
		for _, e in sim.events do
			if e.t == "boss" then
				hold, skipped, spare = os.clock() + Cfg.BossScene, {}, 0
			end
		end
		sim.events = {}
	end
	if #sim.enemies > 0 or empties > 0 or sim.phase == "Result" then
		empties = if #sim.enemies > 0 then 3 else empties - 1
		if ticks % 2 == 0 or sim.phase == "Result" then
			Snap:FireAllClients(sim:snapshot(), sim.shots)
			sim.shots = {}
		end
	end
	if sim.phase == "Result" then
		reward()
	end
end)

local function openCrate(p: Player)
	if sim and sim.phase ~= "Result" or get(p, "Gold") < Cfg.CrateCost then
		return
	end
	set(p, "Gold", get(p, "Gold") - Cfg.CrateCost)
	local all = 0
	for _, o in Cfg.CrateOdds do
		all += o[2]
	end
	local roll, pick = rng:NextNumber() * all, Cfg.CrateOdds[1][1]
	for _, o in Cfg.CrateOdds do
		if roll < o[2] then
			pick = o[1]
			break
		end
		roll -= o[2]
	end
	local new, star = give(p, pick)
	Fx:FireClient(p, { { t = "crate", kind = pick, new = new, star = star } })
end
Act.OnServerEvent:Connect(function(p: Player, what: any, a: any, b: any)
	local c, now = calls[p] or { n = 0, at = 0 }, os.clock()
	calls[p] = c
	if now - c.at > 1 then
		c.n, c.at = 0, now
	end
	c.n += 1
	if c.n > 15 or type(what) ~= "string" or not get(p, "Gold") then
		return
	end
	if what == "Play" then
		if sim and sim.phase == "Result" then
			endMatch()
		end
		if not sim then
			sim, spare, speed, version, empties = Sim.new(Cfg), 0, 1, -1, 0
			for _, q in Players:GetPlayers() do
				sim:join(q.UserId, loadout(q))
			end
			publish()
		end
	elseif what == "Home" then
		if sim and sim.phase == "Result" then
			endMatch()
		end
	elseif what == "Skip" then -- goes on when everyone has skipped
		skipped[p] = true
		for _, q in Players:GetPlayers() do
			if not skipped[q] then
				return
			end
		end
		hold = 0
	elseif what == "Crate" then
		openCrate(p)
	elseif what == "Equip" and not (sim and sim.phase ~= "Result") and type(a) == "string" and Cfg.Units[a] and get(p, "U_" .. a) then
		local n = 0
		for _, k in Cfg.UnitOrder do
			n += if get(p, "E_" .. k) then 1 else 0
		end
		if get(p, "E_" .. a) then
			if n > 1 then
				set(p, "E_" .. a, false)
			end
		elseif n < Cfg.Loadout then
			set(p, "E_" .. a, true)
		end
	elseif what == "Speed" and sim then
		speed = if speed == 1 then 2 else 1
		publish()
	elseif sim then
		local ok, why = sim:act(p.UserId, what, a, b)
		if ok then
			publish()
		elseif why then
			Fx:FireClient(p, { { t = "deny", why = why } })
		end
	end
end)
local function join(p: Player)
	p.CharacterAdded:Connect(function(ch)
		(ch:WaitForChild("Humanoid") :: Humanoid).WalkSpeed = 24
	end)
	for k, v in { Coins = 0, Wins = 0, Miss = 0 } do
		set(p, k, v)
	end
	give(p, "Llanero")
	set(p, "Gold", Cfg.StartGold)
	if sim and sim.phase ~= "Result" then
		sim:join(p.UserId, loadout(p))
	end
end
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p)
	calls[p] = nil
	if sim then
		sim:leave(p.UserId)
	end
	if #Players:GetPlayers() <= 1 then
		endMatch()
	end
end)
endMatch()
for _, p in Players:GetPlayers() do
	task.spawn(join, p)
end
