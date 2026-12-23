--!strict
-- LTDServer: players, gold, crates, the boss prize, and the match (rules in Sim). Progress is kept by Save.
local Players = game:GetService("Players")
local RunService, Lighting = game:GetService("RunService"), game:GetService("Lighting")
local LTD = game:GetService("ReplicatedStorage"):WaitForChild("LTD")
local Cfg = require(LTD:WaitForChild("Config")) :: any
local Sim = require(script:WaitForChild("Sim")) :: any
local Save, Best = require(script:WaitForChild("Save")) :: any, require(script:WaitForChild("Best")) :: any
local Paid, Codes = require(script:WaitForChild("Paid")) :: any, require(script:WaitForChild("Codes")) :: any
local Invite = require(script:WaitForChild("Invite")) :: any
if RunService:IsStudio() then
	Codes.List.TEST = { Gold = 25 }
end

local stats = (require(script:WaitForChild("Stats")) :: any).new(if RunService:IsStudio() then nil else game:GetService("AnalyticsService"))
local Goals = require(LTD:WaitForChild("Goals")) :: any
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
set(State, "Codes", next(Codes.List) ~= nil)
local function get(o: Instance, k: string): any
	return o:GetAttribute(k)
end
-- WHERE THIS SERVER IS. A public server is the lobby. A party that has picked a map gets a server of its own, there it chooses the gamemode.
-- Studio cannot travel: there one server is first the lobby, then the map
local Teleport = game:GetService("TeleportService")
local AWAY = game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0
local vote: any, party = nil, 1 -- the open choice, how many are on the way here
local going = {} :: { [Player]: number }
local function may(p: Player, what: any): boolean
	return Cfg.open(what, function(n)
		return get(p, n)
	end)
end
local function here(): { Player } -- everyone whose progress has loaded
	local l = {}
	for _, p in Players:GetPlayers() do
		if get(p, "Gold") then
			table.insert(l, p)
		end
	end
	return l
end
-- a legend, and the map to fight on with its light. All maps are always there, so a change is one move
local function choose(mode: string, place: string)
	local name, hard, endless = Cfg.mode(mode, place)
	Cfg.use(name, hard, place, endless)
	set(State, "Endless", Cfg.Endless)
	set(State, "Hard", Cfg.Hard)
	set(State, "Legend", name)
	local old, maps = workspace:FindFirstChild("Map"), LTD:WaitForChild("Maps")
	if old and get(State, "Map") == place then -- only another legend: nobody has to move
		return
	end
	if not old or get(old, "Map") ~= place then
		local map = maps:WaitForChild(place)
		if old then
			old.Name = get(old, "Map")
			old.Parent = maps
		end
		map.Name = "Map"
		map.Parent = workspace
	end
	for k, v in Cfg.Look.Light do
		(Lighting :: any)[k] = v
	end
	for _, q in { "Atmosphere", "Grade", "Bloom" } do
		for k, v in Cfg.Look[q] do
			(Lighting :: any)[q][k] = v
		end
	end
	local turn = CFrame.Angles(0, if place == "Lobby" then 0 else math.pi, 0); -- in the lobby you look at the gates
	(workspace :: any).SpawnLocation.CFrame = CFrame.new(Cfg.Spawn.X, 0.5, Cfg.Spawn.Z) * turn
	for _, p in Players:GetPlayers() do
		if p.Character then
			p.Character:PivotTo(CFrame.new(Cfg.Spawn + Vector3.new(0, 1, 0)) * turn)
		end
	end
	set(State, "Map", place)
end
-- a copy of a unit: new, one more star, or gold when it is full
local function slots(p: Player): number
	return Cfg.slots(function(k)
		return get(p, k)
	end)
end
local function give(p: Player, kind: string): (boolean, number, boolean)
	local stars = get(p, "U_" .. kind) or 0
	if stars >= Cfg.MaxStars then
		set(p, "Gold", get(p, "Gold") + Cfg.CopyGold)
		return false, stars, true
	end
	set(p, "U_" .. kind, stars + 1)
	if stars == 0 then
		local n = 0
		for _, k in Cfg.UnitOrder do
			n += if get(p, "E_" .. k) then 1 else 0
		end
		set(p, "E_" .. kind, n < slots(p))
	end
	return stars == 0, stars + 1, false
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
	set(State, "BossMax", if sim and sim.boss then sim.boss.max else 0)
	set(State, "Bow", if sim then sim:bowLeft() else 0)
	set(State, "Count", if sim then sim:countdown() else 0)
	set(State, "Speed", speed)
	set(State, "Result", if sim then sim.result else "")
	set(State, "Phase", if sim then sim.phase elseif vote then "Vote" else "Ready") -- Ready = the lobby
end
local function endMatch()
	sim, version, hold = nil, -1, 0
	Units:ClearAllChildren()
	publish()
end
-- THE GAMEMODE: everyone on the map says which legend. With only one open there is nothing to ask
local function offer(): { string } -- a friend who has opened one brings you along
	local list, all = {}, here()
	for _, m in Cfg.ModeOrder do
		for _, p in all do
			if Cfg.modeOpen(m, function(k)
				return get(p, k)
			end) then
				table.insert(list, m)
				break
			end
		end
	end
	return list
end
local function begin(mode: string)
	choose(mode, Cfg.Map)
	vote = nil
	set(State, "Options", "")
	sim, spare, speed, version, empties = Sim.new(Cfg), 0, 1, -1, 0
	for _, p in here() do -- the others join when their progress has loaded
		stats:step(p, "Map")
		p:SetAttribute("Vote", nil)
		sim:join(p.UserId, loadout(p))
	end
	publish()
end
local function ask()
	vote = vote or {} -- never looks like the lobby in between
	endMatch()
	local list = offer()
	if #list == 1 and #here() >= party then -- the others may still bring more to choose from
		begin(list[1])
		return
	end
	vote = { born = os.clock(), ends = os.clock() + Cfg.VoteTime, list = list }
	set(State, "Options", table.concat(list, ","))
	set(State, "VoteTime", Cfg.VoteTime)
	publish()
end
local function tally()
	local all, said, count = here(), 0, {} :: any
	for _, p in all do
		local v = get(p, "Vote")
		if v then
			said += 1
			count[v] = (count[v] or 0) + 1
		end
	end
	local now = os.clock()
	set(State, "VoteTime", math.max(0, math.ceil(vote.ends - now)))
	if #vote.list == 1 and (#all >= party or now - vote.born > 10) then
		begin(vote.list[1])
	elseif now >= vote.ends or said > 0 and said == #all and (#all >= party or now - vote.born > 10) then
		local best = vote.list[1] -- nobody said anything: the easiest
		for _, n in vote.list do
			if (count[n] or 0) > (count[best] or 0) or (count[n] or 0) == (count[best] or 0) and count[n] and rng:NextNumber() < 0.5 then
				best = n
			end
		end
		begin(best)
	end
end
-- TRAVEL. place = a map, or "Lobby"
local moving, tries = false, {} :: { [Player]: number }
local function travel(list: { Player }, place: string)
	if AWAY == (place == "Lobby") and not RunService:IsStudio() then
		local o = Instance.new("TeleportOptions")
		if place ~= "Lobby" then
			o.ShouldReserveServer = true
			o:SetTeleportData({ Map = place, N = #list })
		end
		for _, p in list do
			going[p], tries[p] = os.clock(), nil
			Fx:FireClient(p, { { t = "travel", map = place } })
		end
		local ok, why = pcall(Teleport.TeleportAsync, Teleport, game.PlaceId, list, o)
		if not ok then
			warn("LTD: travel failed: " .. tostring(why))
			for _, p in list do
				going[p] = nil
				Fx:FireClient(p, { { t = "stay" } })
			end
		end
	elseif not moving then
		moving = true
		Fx:FireAllClients({ { t = "travel", map = place } })
		task.wait(0.9)
		moving = false
		vote = if place == "Lobby" then nil else {}
		endMatch()
		choose(if place == "Lobby" then Cfg.Legend else Cfg.LegendOrder[1], place)
		if place == "Lobby" then
			publish()
		else
			ask()
		end
	end
end
Teleport.TeleportInitFailed:Connect(function(p: Player, result: Enum.TeleportResult, why: string, place: number, how: any)
	warn(`LTD: {p.UserId} could not travel: {result.Name} {why}`)
	local n = (tries[p] or 0) + 1
	if n <= 3 and (result == Enum.TeleportResult.Failure or result == Enum.TeleportResult.Flooded) then -- once more, to the server where the friends are
		going[p], tries[p] = os.clock(), n
		task.wait(if result == Enum.TeleportResult.Flooded then 5 else 2)
		if not p.Parent or pcall(Teleport.TeleportAsync, Teleport, place, { p }, how) then
			return
		end
	end
	going[p], tries[p] = nil, nil
	Fx:FireClient(p, { { t = "stay" } })
end)
-- THE GATES: stand on a pad, and after a short count everyone on it travels together
local pads = {} :: any
for _, m in Cfg.MapOrder do
	pads[m] = { on = {} :: { Player }, ends = 0, go = false }
end
local function gates()
	local all, now = if moving or Cfg.Map ~= "Lobby" then {} else here(), os.clock()
	local where = {} :: { [Player]: string }
	for m, q in pads do
		local stand, opened, asked = {}, false, false
		for _, p in all do
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			local d = root and (root.Position - Cfg.Lobby.Gates[m]) * Vector3.new(1, 0, 1)
			if d and d.Magnitude < Cfg.PadSize and not (going[p] and now - going[p] < 30) then
				table.insert(stand, p)
			end
		end
		local on = Cfg.fill(q.on, stand, Cfg.PadMax)
		for _, p in on do
			opened = opened or may(p, Cfg.Maps[m])
		end
		if not opened then
			for _, p in on do
				if not q.no or not q.no[p] then
					Fx:FireClient(p, { { t = "deny", why = `Beat {Cfg.Units[Cfg.Maps[m].Need].Name} first!` } })
				end
				asked = true
			end
			local no = {} :: any
			for _, p in on do
				no[p] = true
			end
			q.no = no
			on = {}
		end
		if #on == 0 then
			q.ends, q.go = now + Cfg.PadTime, false
		end
		for _, p in on do
			where[p] = m
		end
		q.on = on
		set(State, "N_" .. m, #on)
		set(State, "T_" .. m, if #on > 0 then math.max(0, math.ceil(q.ends - now)) else 0)
		if #on > 0 and (q.go or now >= q.ends) then
			q.ends, q.go = now + Cfg.PadTime, false
			task.spawn(travel, on, m)
		end
	end
	for _, p in Players:GetPlayers() do
		set(p, "Gate", where[p] or "")
	end
end
task.spawn(function()
	while true do
		task.wait(0.2)
		if vote and vote.list then
			tally()
		end
		gates()
	end
end)
-- DAILY GOALS (rules in Goals)
local function today(): number
	return os.time() // 86400
end
local function did(p: Player, what: string, n: number)
	for _, g in if n > 0 and get(p, "Gold") then Goals.count(p, what, n, today()) else {} do
		Fx:FireClient(p, { { t = "goal", text = g.Text } })
	end
end
local function credit(p: Player) -- what he did in this match since the last time
	local s = sim and sim.players[p.UserId]
	if s and sim.wave > 0 then
		s.told = s.told or {}
		for what, n in s.did do
			did(p, what, n - (s.told[what] or 0))
			s.told[what] = n
		end
	end
end
-- FRIENDS: 10% more gold for each friend in the same match (Config.together)
local pals = {} :: { [Player]: { [Player]: boolean } }
local function meet(p: Player) -- asks Roblox once who of the others is a friend
	pals[p] = pals[p] or {}
	for _, q in Players:GetPlayers() do
		if q ~= p and pals[p][q] == nil then
			local ok, yes = pcall(p.IsFriendsWithAsync, p, q.UserId)
			if ok and yes and p.Parent and q.Parent then
				pals[p][q], pals[q] = true, pals[q] or {}
				pals[q][p] = true
				for a, b in { [p] = q, [q] = p } do
					Fx:FireClient(a, { { t = "friend", name = b.DisplayName } })
				end
			end
		end
	end
end
local function pay(p: Player, gold: number): number
	local n = 0
	for q in pals[p] or {} do
		n += if q.Parent and sim and sim.players[q.UserId] then 1 else 0
	end
	return gold + Cfg.together(gold, n)
end
local function cash(p: Player): (number, boolean, number) -- Endless: the waves you beat are yours, however it ends. Gives the gold, if this is your best, and the best before
	local s = sim and sim.players[p.UserId]
	if not Cfg.Endless or not s or sim.wave == 0 or not get(p, "Gold") then
		return 0, false, 0
	end
	local gold, best = Paid.rest(s, pay(p, Cfg.gold(false, sim.wave))), get(p, "B_" .. Cfg.Legend) or 0
	set(p, "Gold", get(p, "Gold") + gold)
	stats:gold(p, gold, "Match")
	set(p, "B_" .. Cfg.Legend, math.max(best, sim.wave))
	if sim.wave > best and get(p, "Saves") and sim:fair(p.UserId) then
		task.spawn(Best.post, Best.store(Cfg.Legend), p.UserId, sim.wave)
	end
	return gold, sim.wave > best, best
end
-- INVITED FRIENDS (rules in Invite)
local okMail, mail = pcall(function()
	return game:GetService("DataStoreService"):GetDataStore(if RunService:IsStudio() then "LTD_StudioMail" else "LTD_Mail")
end)
local function letters(p: Player) -- friends of his who have played since the last time
	if okMail and get(p, "Saves") then
		local n, gold = Invite.claim(mail, p.UserId, p, Cfg)
		if n > 0 then
			stats:gold(p, gold, "Invite")
			Fx:FireClient(p, { { t = "guest", n = n, gold = gold } })
		end
	end
end
local function guest(p: Player) -- the first match of somebody who was invited
	local host, gold = Invite.played(p, Cfg)
	if host then
		stats:gold(p, gold, "Invite")
		Fx:FireClient(p, { { t = "guest", n = 0, gold = gold } })
		task.spawn(function()
			Invite.post(if okMail and get(p, "Saves") then mail else nil, host)
			local q = Players:GetPlayerByUserId(host)
			if q and get(q, "Gold") then
				letters(q)
			end
		end)
	end
end
local function reward()
	for _, p in Players:GetPlayers() do
		if sim.players[p.UserId] then
			local win = sim.result == "Win"
			credit(p)
			did(p, "Win", if win then 1 else 0)
			local gold, best, was = cash(p)
			if not Cfg.Endless then
				gold = Paid.rest(sim.players[p.UserId], pay(p, Cfg.gold(win, sim.wave)))
				set(p, "Gold", get(p, "Gold") + gold)
				stats:gold(p, gold, "Match")
			end
			stats:step(p, "Finished")
			if win then
				stats:step(p, "Won")
			end
			stats:match(p, { mode = if Cfg.Endless then "ENDLESS" elseif Cfg.Hard then "HARD" else Cfg.Legend, map = Cfg.Map, win = win, wave = sim.wave })
			local whole = Cfg.gold(win, sim.wave)
			guest(p)
			set(p, "Played", true) -- from now on home shows everything
			local drop, new, star, full, opens = false, false, 0, false, nil
			if win and not Cfg.Endless then
				local me, wins, miss = Cfg.Legend, "W_" .. Cfg.Legend, "M_" .. Cfg.Legend
				set(p, wins, get(p, wins) + 1)
				set(p, miss, get(p, miss) + Cfg.MissStep) -- hard counts double
				if Cfg.Hard then
					set(p, "H_" .. me, (get(p, "H_" .. me) or 0) + 1)
				end
				if rng:NextNumber() < Cfg.DropChance or get(p, miss) >= Cfg.DropSure then
					drop = true
					set(p, miss, 0)
					new, star, full = give(p, me)
				end
				for _, n in Cfg.LegendOrder do
					if Cfg.Legends[n].Need == me and get(p, wins) == 1 then
						opens = n
					end
				end
			end
			Fx:FireClient(p, { { t = "end", kind = Cfg.Legend, win = win, gold = sim.players[p.UserId].paid or gold, extra = pay(p, whole) - whole, best = best, was = was, wave = sim.wave, can = not win and not sim.used, drop = drop, new = new, star = star, full = full, opens = opens } })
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
			if e.t == "boss" and not e.again then
				hold, skipped, spare = os.clock() + Cfg.BossScene, {}, 0
			elseif e.t == "clear" then
				for _, p in here() do
					credit(p)
					if e.n == 3 then
						stats:step(p, "Wave 3")
					end
				end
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
		local last, picture = sim, sim:snapshot()
		for i = 1, 3 do -- no more pictures come after this one, and one can get lost
			task.delay(i * 0.2, function()
				if sim == last then
					Snap:FireAllClients(picture, {})
				end
			end)
		end
	end
end)

local function openCrate(p: Player)
	if sim and sim.phase ~= "Result" or get(p, "Gold") < Cfg.CrateCost then
		return
	end
	set(p, "Gold", get(p, "Gold") - Cfg.CrateCost)
	stats:gold(p, -Cfg.CrateCost, "Chest")
	stats:step(p, "Chest")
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
	local new, star, full = give(p, pick)
	did(p, "Chest", 1)
	Fx:FireClient(p, { { t = "crate", kind = pick, new = new, star = star, full = full } })
end
-- FOR ROBUX (Config.Shop, Paid)
local Market = game:GetService("MarketplaceService")
local function TESTSHOP(): boolean
	return RunService:IsStudio() and workspace:GetAttribute("LTD_Shop") == true
end
local function bought(p: Player, q: any, bill: string)
	if q.Pass then
		set(p, "P_" .. q.Key, true)
		Paid.pack(p, Cfg, function(kind)
			give(p, kind)
		end)
	else
		Paid.take(p, q.Key, bill)
	end
	Fx:FireClient(p, { { t = "bought", key = q.Key } })
end
local function owns(p: Player) -- asks Roblox. No answer: what the save says stays
	for _, q in Cfg.Shop do
		if q.Pass and q.Id > 0 then
			local ok, yes = pcall(Market.UserOwnsGamePassAsync, Market, p.UserId, q.Id)
			if ok and p.Parent then
				set(p, "P_" .. q.Key, if yes then true else nil)
			end
		end
	end
	if p.Parent then
		Paid.pack(p, Cfg, function(kind)
			give(p, kind)
		end)
	end
end
Market.PromptGamePassPurchaseFinished:Connect(function(p: Player, id: number, yes: boolean)
	for _, q in Cfg.Shop do
		if yes and q.Pass and q.Id == id and get(p, "Gold") and not get(p, "P_" .. q.Key) then
			bought(p, q, "")
		end
	end
end)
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
	if what == "Play" then -- again: the same map, choose the gamemode anew
		if sim and sim.phase == "Result" and not moving then
			party = #here() -- who is still here now
			ask()
		end
	elseif what == "Go" then -- PLAY in the lobby: straight to a map, without walking
		if Cfg.Map == "Lobby" and type(a) == "string" and Cfg.Maps[a] and may(p, Cfg.Maps[a]) and not (going[p] and os.clock() - going[p] < 30) then
			travel({ p }, a)
		end
	elseif what == "Start" then -- everyone on this pad goes now
		local q = pads[get(p, "Gate") or ""]
		if q then
			q.go = true
		end
	elseif what == "Vote" then
		if vote and vote.list and type(a) == "string" and table.find(vote.list, a) then
			p:SetAttribute("Vote", a)
		end
	elseif what == "Home" then
		if Cfg.Map ~= "Lobby" and not (going[p] and os.clock() - going[p] < 30) then
			credit(p)
			cash(p)
			travel({ p }, "Lobby")
		end
	elseif what == "Skip" then -- goes on when everyone has skipped
		skipped[p] = true
		for _, q in Players:GetPlayers() do
			if not skipped[q] then
				return
			end
		end
		hold = 0
	elseif what == "Music" then -- on or off, remembered for the next visit
		set(p, "NoMusic", not get(p, "NoMusic"))
	elseif what == "Crate" then
		openCrate(p)
	elseif what == "Gift" and not (sim and sim.phase ~= "Result") then
		local e = nil
		local g = Goals.takeGift(p, function(kind)
			local new, star, full = give(p, kind)
			e = { t = "crate", kind = kind, new = new, star = star, full = full, gift = true }
		end)
		if g then
			if g.Gold then
				stats:gold(p, g.Gold, "Gift")
			end
			Fx:FireClient(p, { e or { t = "gift", gold = g.Gold } })
		end
	elseif what == "Code" then
		local n, why = Codes.take(p, a, Codes.List, os.time())
		if n then
			stats:gold(p, n, "Code")
			stats:code(p, why)
		end
		Fx:FireClient(p, { { t = "code", gold = n, why = why } })
	elseif what == "Claim" then
		local n = Goals.claim(p, a, today())
		if n then
			stats:gold(p, n, "Goal")
		end
	elseif what == "Equip" and not (sim and sim.phase ~= "Result") and type(a) == "string" and Cfg.Units[a] and get(p, "U_" .. a) then
		local n = 0
		for _, k in Cfg.UnitOrder do
			n += if get(p, "E_" .. k) then 1 else 0
		end
		if get(p, "E_" .. a) then
			if Cfg.mayTakeOut(a, function(k)
				return get(p, k)
			end) then
				set(p, "E_" .. a, false)
			end
		elseif n < slots(p) then
			set(p, "E_" .. a, true)
		end
	elseif what == "Again" then -- a second chance, for the whole team
		if sim and sim.phase == "Result" and not moving and get(p, "Lives") > 0 and sim:again() then
			set(p, "Lives", get(p, "Lives") - 1)
			spare = 0
			publish()
		end
	elseif what == "Buy" and TESTSHOP() then -- in Studio nothing is for sale yet: it is simply given
		for _, q in Cfg.Shop do
			if q.Key == a and q.Id == 0 then
				bought(p, q, game:GetService("HttpService"):GenerateGUID(false))
			end
		end
	elseif what == "Speed" and sim then
		local fast = false -- one friend who has it is enough
		for _, q in here() do
			fast = fast or get(q, "P_Fast") == true
		end
		speed = Cfg.nextSpeed(speed, fast)
		publish()
	elseif sim then
		local ok, why = sim:act(p.UserId, what, a, b)
		if ok then
			stats:step(p, if what == "Place" then "Placed" elseif what == "Upgrade" then "Upgraded" else "")
			publish()
		elseif why then
			Fx:FireClient(p, { { t = "deny", why = why } })
		end
	end
end)
-- Studio has its own store, so a test can never touch a real player's progress
local okStore, store = pcall(function()
	return game:GetService("DataStoreService"):GetDataStore(if RunService:IsStudio() then "LTD_Studio" else "LTD_Players")
end)
local saver = Save.new(if okStore then store else nil)
if RunService:IsStudio() then
	saver.Tries = 1
end
local visits, dirty, saving = {} :: { [Player]: any }, {} :: { [Player]: boolean }, 0
local function flush(p: Player, close: boolean)
	local visit = visits[p]
	if not visit then
		return
	end
	local data = Save.pack(p, Cfg) -- before anything waits
	dirty[p] = nil
	if close then
		visits[p] = nil
	end
	saving += 1
	if not saver:write(visit, data, close) then
		warn(`LTD: progress of {p.UserId} was not saved`)
		if not close and visit.lost then -- another server has the save now: say so
			visits[p] = nil
			set(p, "Saves", false)
		elseif not close then
			dirty[p] = true
		end
	end
	saving -= 1
end
Market.ProcessReceipt = function(r: any): any -- granted only when it is in the save: else Roblox asks again, and Bills knows it
	local p = Players:GetPlayerByUserId(r.PlayerId)
	for _, q in Cfg.Shop do
		if p and not q.Pass and q.Id == r.ProductId and r.ProductId > 0 and visits[p] and get(p, "Gold") then
			local new = Paid.take(p, q.Key, r.PurchaseId)
			local visit = visits[p]
			saving += 1
			local ok = saver:write(visit, Save.pack(p, Cfg), false)
			saving -= 1
			if new then
				Fx:FireClient(p, { { t = "bought", key = q.Key } })
			end
			return if ok then Enum.ProductPurchaseDecision.PurchaseGranted else Enum.ProductPurchaseDecision.NotProcessedYet
		end
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end
task.spawn(function()
	while true do
		task.wait(20)
		for _, p in here() do -- midnight
			Goals.fresh(p, today())
		end
		for p in table.clone(dirty) do
			task.spawn(flush, p, false)
		end
	end
end)
task.defer(function() -- the best Endless players hang in the hall
	while true do
		if Cfg.Map == "Lobby" then
			for _, l in Cfg.LegendOrder do
				local list = Best.read(Best.store(l), 8, function(id)
					return Players:GetNameFromUserIdAsync(id)
				end)
				if list then
					set(State, "Top_" .. l, Best.pack(list))
				end
			end
		end
		task.wait(90)
	end
end)
game:BindToClose(function()
	for p in table.clone(visits) do
		task.spawn(flush, p, true)
	end
	local t = os.clock()
	while saving + Best.busy + Invite.busy > 0 and os.clock() - t < 28 do
		task.wait()
	end
end)
local function join(p: Player)
	p.CharacterAdded:Connect(function(ch)
		(ch:WaitForChild("Humanoid") :: Humanoid).WalkSpeed = 24
	end)
	set(p, "Coins", 0)
	local visit, why = saver:open(p.UserId, function()
		return p.Parent ~= nil
	end)
	if not p.Parent then -- left while loading: give the place back, change nothing
		if visit then
			saving += 1
			saver:write(visit, {}, true)
			saving -= 1
		end
		return
	end
	if not visit then
		warn(`LTD: progress of {p.UserId} did not load, this visit is not saved: {why}`)
	end
	local from = if visit then Invite.host(visit.data, p:GetJoinData().ReferredByPlayerId, p.UserId) else 0
	Save.apply(p, if visit then visit.data else {}, Cfg)
	if from > 0 then
		set(p, "Host", from)
	end
	Goals.fresh(p, today())
	if not visit then
		set(p, "Played", true) -- we do not know: show everything
	end
	set(p, "Saves", visit ~= nil)
	visits[p] = visit
	stats:step(p, "Joined")
	task.spawn(owns, p)
	task.spawn(letters, p)
	task.spawn(meet, p)
	p.AttributeChanged:Connect(function(k)
		if k ~= "Coins" and k ~= "Vote" and k ~= "Gate" and visits[p] then
			dirty[p] = true
		end
	end)
	if AWAY and vote and not vote.list then -- the first of the party is here: this is the map they picked
		local data = p:GetJoinData().TeleportData :: any
		local map = type(data) == "table" and Cfg.Maps[data.Map] and data.Map or Cfg.MapOrder[1]
		party = type(data) == "table" and tonumber(data.N) or 1
		choose(Cfg.LegendOrder[1], map)
		ask()
	elseif vote and vote.list then -- a friend can bring more to choose from
		vote.list = offer()
		set(State, "Options", table.concat(vote.list, ","))
	elseif sim and sim.phase ~= "Result" then
		sim:join(p.UserId, loadout(p))
	end
end
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p)
	credit(p)
	cash(p)
	task.spawn(flush, p, true)
	calls[p], going[p], tries[p], pals[p] = nil, nil, nil, nil
	for _, l in pals do
		l[p] = nil
	end
	if sim then
		sim:leave(p.UserId)
	end
	local left = 0
	for _, q in Players:GetPlayers() do
		left += if q ~= p then 1 else 0
	end
	if left == 0 and Cfg.Map ~= "Lobby" then
		vote = if AWAY then {} else nil -- a friend can still be on the way: he starts anew
		endMatch()
	end
end)
vote = if AWAY then {} else nil -- on a map, but nobody is here yet
choose(Cfg.LegendOrder[1], if AWAY then Cfg.MapOrder[1] else "Lobby")
endMatch()
for _, p in Players:GetPlayers() do
	task.spawn(join, p)
end
