--[[
	Activities (server)
	Time-trial races, delivery jobs and Legends chips (owner, 2026-10-22: "make the game way more
	fun with exciting things to do that involve driving and others"). The client drives them; the
	server keeps the clock, checks you're really where you say, pays and saves.
	Racing other players (owner, 2026-10-30, Config.Activities): race lobbies at the race rings
	(several players start together and share a pot by place) and duels (challenge a driver next
	to you to a sprint across town). RacePush tells clients about lobbies, starts and results.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Who = require(Shared:WaitForChild("Who"))
local ActivityData = require(Shared:WaitForChild("ActivityData"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local CityLayout = require(Shared:WaitForChild("CityLayout"))
local HourCap = require(Shared:WaitForChild("HourCap"))
local FirstDrive = require(Shared:WaitForChild("FirstDrive"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Store = require(script.Parent:WaitForChild("Store")) -- (2x Cash / Premium on jobs; never on races or duels)

local A = Config.Activities

-- (1 Jan 2027) these three had no limit: a jumping car made $300,000 to $600,000 an hour
local jobHours, raceHours, potHours = HourCap.new(A.JobHour), HourCap.new(A.RaceHour), HourCap.new(A.PotHour)

local Activities = {}

type Run = { kind: string, first: boolean?, id: string?, t0: number, dest: number?, deadline: number?, dist: number?, cp: number, lobby: Lobby?, seen: Vector3?, seenAt: number? }
local runs: { [Player]: Run } = {}
local ctx: any
local Push: RemoteEvent? = nil

-- a race ring's lobby: players waiting, then racing together
type Lobby = {
	id: string,
	players: { Player },
	startAt: number,
	racers: number,
	finished: number,
	t0: number,
	friends: { [Player]: boolean },
	class: { [Player]: string }, -- each racer's car class at the start
	of: { [string]: number }, -- racers of each class
	done: { [string]: number }, -- and how many of them finished
}
local lobbies: { [string]: Lobby } = {}
-- (2026-11-04) lobbies out on the road: apart from `lobbies`, so a race never locks its ring
local racing: { [Lobby]: boolean } = {}
-- duels: two players racing to one junction
type Duel = { a: Player, b: Player, finish: Vector3, t0: number, winner: Player?, share: number }
local duels: { [Player]: Duel } = {}
local pending: { [Player]: { from: Player, at: number } } = {}
local lastAsk: { [Player]: number } = {}

-- (24 Dec, cheats) studs/s no car reaches: the fastest one with its best parts, setup and nitrous does 350 mph = 446
local FASTEST = 500
local JOB_STOPS = 3 -- s a delivery takes on top of that: pulling away and stopping again (a dream car: over 4)

local function where(player: Player): Vector3?
	return Who.at(player, ctx.getCar)
end

local function flatDist(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- (2026-11-06) the server sees a moving car a moment behind the player's screen, so the faster the
-- car, the more room at the finish: a fast car on a slow connection had its race thrown away
local function atFinish(player: Player, pos: Vector3, finish: Vector3, radius: number): boolean
	local car = ctx.getCar(player)
	local root = car and car.PrimaryPart
	local speed = if root then math.min(root.AssemblyLinearVelocity.Magnitude, 450) else 0 -- (the fastest car does ~350)
	return flatDist(pos, finish) <= radius + speed * A.FinishLag
end

-- (24 Dec, cheats) run.cp = the checkpoints the server has seen a racing car pass, in order. It looks 4 times a second
-- and takes the line from the last place to this one, SEEN_ROOM studs to each side and more the longer the line, so lag or a
-- gap in what the server sees misses none. A jump over SEEN_JUMP is a teleport, unless the car was on its way and had the
-- time to drive it (its connection was gone): in doubt it counts
local SEEN_ROOM, SEEN_JUMP = 250, 2000
local function watch(run: Run, race: ActivityData.Race, pos: Vector3)
	local now = os.clock()
	local from = run.seen or race.start
	local gap = now - (run.seenAt or run.t0)
	local jump = flatDist(from, pos)
	if jump > 1 then
		run.seen, run.seenAt = pos, now
	end
	if jump > SEEN_JUMP and run.cp < 2 then
		from = race.start -- (the trip from the ring to the start line isn't driving)
		jump = flatDist(from, pos)
	end
	if jump > SEEN_JUMP and (run.cp < 2 or jump > FASTEST * gap) then
		return
	end
	while run.cp < #race.checkpoints do
		local p = race.checkpoints[run.cp + 1]
		if flatDist(from, p) + flatDist(p, pos) > jump + SEEN_ROOM * 2 then
			return
		end
		run.cp += 1
	end
end

local function data(player: Player): { [string]: any }?
	local profile = PlayerData.get(player)
	if not profile then
		return nil
	end
	local act = (profile :: any).Activities
	if type(act) ~= "table" then
		act = {}
		;(profile :: any).Activities = act
	end
	if type(act.races) ~= "table" then
		act.races = {}
	end
	if type(act.chips) ~= "table" then
		act.chips = {}
	end
	return act
end

local function snapshot(player: Player): { [string]: any }
	local act = data(player) or { races = {}, chips = {} }
	-- (the map's own chips only: Yangon's are saved from 1001 on, ActivityData.chipBase)
	local chips = {}
	local base = ActivityData.chipBase or 0
	for k in act.chips do
		local n = tonumber(k)
		if n and n > base and n <= base + #ActivityData.chips then
			table.insert(chips, n - base)
		end
	end
	return { races = act.races, chips = chips }
end

local handlers: { [string]: (Player, any) -> any } = {}

handlers.state = function(player)
	return snapshot(player)
end

handlers.raceStart = function(player, id)
	local race = if type(id) == "string" then ActivityData.raceById[id] else nil
	local car = ctx.getCar(player)
	if not race or not car or player.Character then
		return { ok = false }
	end
	if ctx.isTowing(player) then
		return { ok = false, message = "Unhitch the trailer first" }
	end
	local pos = car.PrimaryPart and car.PrimaryPart.Position
	if not pos or flatDist(pos, race.start) > 45 then
		return { ok = false, message = "Drive to the start line" }
	end
	runs[player] = { kind = "race", id = race.id, t0 = os.clock(), cp = 0 }
	return { ok = true }
end

handlers.raceFinish = function(player, clientTime)
	local run = runs[player]
	if not run or run.kind ~= "race" or not run.id then
		return { ok = false }
	end
	runs[player] = nil
	local race = ActivityData.raceById[run.id]
	local pos = where(player)
	if not pos or not atFinish(player, pos, race.checkpoints[#race.checkpoints], A.CheckpointRadius * 2.5) then
		return { ok = false, message = "Not at the finish" }
	end
	local elapsed = os.clock() - run.t0
	-- the client's own clock is fairer (no network delay) but never faster than the server's by
	-- more than a moment, and nobody does the route at 260 mph
	local t = if type(clientTime) == "number" and clientTime == clientTime then math.clamp(clientTime, elapsed - 1.5, elapsed) else elapsed
	if t < race.length / Config.mphToSps(260) then
		return { ok = false, message = "Too fast" }
	end
	watch(run, race, race.checkpoints[#race.checkpoints])
	if run.cp < #race.checkpoints then
		warn("[CityLegends] race not counted:", player.Name, race.id, "checkpoints seen", run.cp, "of", #race.checkpoints)
		return { ok = false }
	end
	local medal = if t <= race.gold then "Gold" elseif t <= race.silver then "Silver" elseif t <= race.bronze then "Bronze" else "Finish"
	local act = data(player)
	local best = if act then act.races[race.id] else nil
	local newBest = type(best) ~= "number" or t < best
	if act and newBest then
		act.races[race.id] = math.floor(t * 100) / 100
	end
	local cash = raceHours:take(player.UserId, A.RaceRewards[medal], os.clock(), true)
	ctx.grantXp(player, A.RaceXp[medal], "race")
	ctx.note(player, "races", 1)
	if medal == "Gold" then
		ctx.note(player, "gold", 1)
		ctx.dropPart(player, "gold")
	end
	-- racing other players: the place, and its share of the pot
	local place, racers, pot = nil, 1, 0
	local class: string?, classPlace, classRacers = nil, 1, 1
	local l = if run.lobby and racing[run.lobby] then run.lobby else nil
	if l then
		l.finished += 1
		place = l.finished
		racers = l.racers
		if racers >= 2 then
			-- (24 Dec, with the cash packs: the pot is shared inside each car class, so no bought car takes a slower car's money)
			class = l.class[player] or "D"
			l.done[class] = (l.done[class] or 0) + 1
			classPlace, classRacers = l.done[class], l.of[class] or 1
			local share = A.PotShares[math.min(classPlace, #A.PotShares)]
			pot = math.floor(A.PotPerRacer * classRacers * share * (if l.friends[player] then A.FriendBonus else 1))
			pot = potHours:take(player.UserId, pot, os.clock(), true)
			ctx.note(player, "pvp", 1)
			if place == 1 then
				ctx.note(player, "pvpwins", 1)
			end
			for _, q in l.players do
				if q ~= player and q.Parent and Push then
					Push:FireClient(q, { kind = "finished", name = player.DisplayName, place = place })
				end
			end
		end
	end
	cash += pot
	PlayerData.addCash(player, cash)
	PlayerData.saveSoon(player)
	return { ok = true, time = t, medal = medal, cash = cash, best = if act then act.races[race.id] else t, newBest = newBest, place = place, racers = racers, class = class, classPlace = classPlace, classRacers = classRacers, pot = pot, friend = l ~= nil and l.friends[player] == true }
end

---------------------------------------------------------------------
-- Race lobbies
---------------------------------------------------------------------
-- a racer's car class and PI ({ "A", 661 }; with its parts) for the lobby card (2026-11-03)
local function carClass(player: Player): { any }?
	local car = ctx and ctx.getCar(player)
	local id = car and car:GetAttribute("CarId")
	if type(id) ~= "string" then
		return nil
	end
	local letter, _, pi = CarStats.classOf(id, CarStats.decodeParts(car:GetAttribute("Parts")))
	return { letter, pi }
end

local function lobbyList(): { [string]: any }
	local now = os.clock()
	local list = {}
	for l in racing do
		list[l.id] = { count = l.racers, startsIn = 0, racing = true, classes = {} }
	end
	-- (a lobby waiting at the ring shows over a race that's out on the road)
	for id, l in lobbies do
		local classes = {}
		for _, p in l.players do
			local c = carClass(p)
			if c then
				table.insert(classes, c)
			end
		end
		list[id] = { count = #l.players, startsIn = math.max(0, l.startAt - now), racing = false, classes = classes }
	end
	return list
end

local function broadcast()
	if Push then
		Push:FireAllClients({ kind = "lobbies", list = lobbyList() })
	end
end

local function leaveLobby(player: Player)
	for id, l in lobbies do
		local k = table.find(l.players, player)
		if k then
			table.remove(l.players, k)
			if #l.players == 0 then
				lobbies[id] = nil
			end
			broadcast()
		end
	end
end

-- (31 Dec) a race puts the car at its start line: with stars or the loot it was a free ride away from the police, as fast
-- travel would be (Main.server refuses with the same words)
local function onTheRun(player: Player): string?
	if ((player:GetAttribute("Wanted") :: number?) or 0) > 0 then
		return "Lose the police first"
	end
	return if player:GetAttribute("Loot") then "Not while you carry the loot" else nil
end

handlers.raceJoin = function(player, id)
	local race = if type(id) == "string" then ActivityData.raceById[id] else nil
	local car = ctx.getCar(player)
	if not race or not car or player.Character or runs[player] then
		return { ok = false }
	end
	if ctx.isTowing(player) then
		return { ok = false, message = "Unhitch the trailer first" }
	end
	local run = onTheRun(player)
	if run then
		return { ok = false, message = run }
	end
	local pos = car.PrimaryPart and car.PrimaryPart.Position
	if not pos or flatDist(pos, race.ring) > 45 then
		return { ok = false, message = "Drive into the race ring" }
	end
	local now = os.clock()
	local l = lobbies[race.id]
	if not l then
		l = { id = race.id, players = {}, startAt = now + A.LobbySeconds, racers = 0, finished = 0, t0 = 0, friends = {}, class = {}, of = {}, done = {} }
		lobbies[race.id] = l
	end
	if not table.find(l.players, player) then
		leaveLobby(player)
		table.insert(l.players, player)
		if #l.players >= A.LobbyMax then
			l.startAt = math.min(l.startAt, now + 2)
		end
	end
	broadcast()
	return { ok = true, startsIn = l.startAt - now, count = #l.players }
end

handlers.raceLeave = function(player)
	leaveLobby(player)
	return { ok = true }
end

-- where a racer lines up: alone in the middle of the road, with others in two lines behind the start
local function gridSpot(race: ActivityData.Race, i: number, count: number): CFrame
	local dir = Vector3.new(race.startDir.X, 0, race.startDir.Z).Unit
	local p = race.start
	if count >= 2 then
		local H = A.Hub
		local right = dir:Cross(Vector3.yAxis)
		p = p - dir * (((i - 1) // 2) * H.GridGap) + right * (if i % 2 == 1 then -H.GridSide else H.GridSide)
	end
	return CFrame.lookAt(p, p + dir)
end

-- a lobby whose time has come: everyone still in the ring goes to the start line and races (3-2-1 on
-- every screen at once)
local function startLobby(l: Lobby)
	local race = ActivityData.raceById[l.id]
	local racers = {}
	for _, p in l.players do
		local car = if p.Parent then ctx.getCar(p) else nil
		local pos = car and car.PrimaryPart and car.PrimaryPart.Position
		if pos and not p.Character and not runs[p] and flatDist(pos, race.ring) <= 45 then
			local run = onTheRun(p)
			if run then
				ctx.remote("RemoteEvent", "HouseFx"):FireClient(p, { kind = "toast", text = run, color = "warning" })
			else
				table.insert(racers, p)
			end
		end
	end
	lobbies[l.id] = nil
	if #racers == 0 then
		broadcast()
		return
	end
	racing[l] = true
	l.players = racers
	l.racers = #racers
	l.t0 = os.clock() + A.Hub.GridSeconds
	for _, p in racers do
		local c = carClass(p)
		local class = if c then c[1] else "D"
		l.class[p] = class
		l.of[class] = (l.of[class] or 0) + 1
	end
	for i, p in racers do
		runs[p] = { kind = "race", id = race.id, t0 = l.t0, cp = 0, lobby = l }
		local cf = gridSpot(race, i, #racers)
		task.spawn(function()
			-- (the road there reaches the player's game first)
			pcall(function()
				p:RequestStreamAroundAsync(cf.Position, 5)
			end)
			local r = runs[p]
			if Push and p.Parent and r and r.lobby == l then
				Push:FireClient(p, { kind = "go", id = race.id, racers = #racers, t0in = math.max(l.t0 - os.clock(), 3), grid = cf })
			end
		end)
	end
	broadcast()
	-- racing with a friend pays more (looked up after the start: it can take a moment)
	task.spawn(function()
		for _, p in racers do
			for _, q in racers do
				if p ~= q and not l.friends[p] then
					local ok, yes = pcall(function()
						return p:IsFriendsWith(q.UserId)
					end)
					if ok and yes then
						l.friends[p] = true
					end
				end
			end
		end
	end)
end

---------------------------------------------------------------------
-- Duels
---------------------------------------------------------------------
-- (24 Dec, cheats) two friends could repeat duels all day: the same two get full pay for PAIR_DUELS duels an hour, then a
-- tenth. By UserId: leaving and coming back doesn't start the hour again.
-- (26 Dec) set when the duel starts and sent with it: the card said $1,500 where a tenth was paid
local PAIR_DUELS = 3
local pairDuels: { [string]: { at: number, n: number } } = {}
local function pairOf(a: Player, b: Player): { at: number, n: number }
	local now = os.clock()
	for key, d in pairDuels do
		if now - d.at > 3600 then
			pairDuels[key] = nil
		end
	end
	local key = math.min(a.UserId, b.UserId) .. ":" .. math.max(a.UserId, b.UserId)
	local d = pairDuels[key] or { at = now, n = 0 }
	pairDuels[key] = d
	return d
end

local function freeDriver(p: Player): Vector3?
	local car = if p.Parent then ctx.getCar(p) else nil
	if not car or p.Character or runs[p] or FirstDrive.running(p) or ((p:GetAttribute("Wanted") :: number?) or 0) > 0 then
		return nil
	end
	return car.PrimaryPart and car.PrimaryPart.Position
end

-- a junction of the city grid far enough away, but not too far
-- (2026-11-04) in Monaco a race checkpoint: the old grid is 9,000 studs from the Riviera
local function pickFinish(from: Vector3): Vector3?
	local options = {}
	local function consider(p: Vector3)
		local d = flatDist(p, from)
		if d >= A.DuelMinDist and d <= A.DuelMaxDist then
			table.insert(options, p)
		end
	end
	if Config.monacoOnly() then
		for _, r in ActivityData.races do
			for _, p in r.checkpoints do
				consider(p)
			end
		end
	else
		for i = 0, Config.City.Blocks do
			for j = 0, Config.City.Blocks do
				consider(CityLayout.intersectionPos(i, j))
			end
		end
	end
	if #options == 0 then
		return nil
	end
	return options[math.random(1, #options)]
end

handlers.duelAsk = function(player, uid)
	local target = if type(uid) == "number" then Players:GetPlayerByUserId(uid) else nil
	local now = os.clock()
	if not target or target == player then
		return { ok = false }
	end
	if ctx.isTowing(player) or ctx.isTowing(target) then
		return { ok = false, message = "No duels with a trailer on" }
	end
	if lastAsk[player] and now - lastAsk[player] < 8 then
		return { ok = false, message = "Wait a moment before challenging again" }
	end
	local a, b = freeDriver(player), freeDriver(target)
	if not a or not b then
		return { ok = false, message = "You both need to be driving, free and clear of the police" }
	end
	if flatDist(a, b) > A.DuelRange then
		return { ok = false, message = "Get closer to them first" }
	end
	local p = pending[target]
	if p and now - p.at < A.DuelAskSeconds then
		return { ok = false, message = target.DisplayName .. " already has a challenge" }
	end
	lastAsk[player] = now
	pending[target] = { from = player, at = now }
	if Push then
		Push:FireClient(target, { kind = "duelAsk", from = player.DisplayName, fromId = player.UserId, seconds = A.DuelAskSeconds })
	end
	return { ok = true }
end

handlers.duelAnswer = function(player, yes)
	local p = pending[player]
	pending[player] = nil
	if not p or os.clock() - p.at > A.DuelAskSeconds + 1 then
		return { ok = false, message = "The challenge ran out" }
	end
	local from = p.from
	if yes == true and (ctx.isTowing(player) or ctx.isTowing(from)) then
		yes = false
	end
	if yes ~= true then
		if Push and from.Parent then
			Push:FireClient(from, { kind = "duelNo", name = player.DisplayName })
		end
		return { ok = true }
	end
	local a, b = freeDriver(from), freeDriver(player)
	if not a or not b then
		return { ok = false, message = "The race can't start: one of you isn't free" }
	end
	local finish = pickFinish((a + b) / 2)
	if not finish then
		return { ok = false, message = "No finish line from here" }
	end
	local share = if pairOf(from, player).n < PAIR_DUELS then 1 else 0.1
	local duel: Duel = { a = from, b = player, finish = finish, t0 = os.clock() + 3, share = share }
	for _, q in { from, player } do
		duels[q] = duel
		runs[q] = { kind = "duel", t0 = duel.t0, cp = 0 }
		if Push then
			Push:FireClient(q, { kind = "duelGo", finish = finish, vs = (if q == from then player else from).DisplayName, t0in = 3, pot = math.floor(A.DuelPot * share) })
		end
	end
	return { ok = true }
end

handlers.duelFinish = function(player)
	local run = runs[player]
	local duel = duels[player]
	if not run or run.kind ~= "duel" or not duel then
		return { ok = false }
	end
	local pos = where(player)
	if not pos or not atFinish(player, pos, duel.finish, A.CheckpointRadius * 2) or os.clock() < duel.t0 + 5 then
		return { ok = false, message = "Not at the finish" }
	end
	runs[player] = nil
	duels[player] = nil
	ctx.note(player, "pvp", 1)
	local other = if duel.a == player then duel.b else duel.a
	if not duel.winner then
		duel.winner = player
		pairOf(duel.a, duel.b).n += 1
		local pot = math.floor(A.DuelPot * duel.share)
		PlayerData.addCash(player, pot)
		ctx.grantXp(player, 250 * duel.share, "duel")
		ctx.note(player, "pvpwins", 1)
		if Push and other.Parent then
			Push:FireClient(other, { kind = "duelLost", name = player.DisplayName })
		end
		return { ok = true, place = 1, cash = pot, time = os.clock() - duel.t0 }
	end
	local share = duel.share
	local second = math.floor(A.DuelSecondCash * share)
	PlayerData.addCash(player, second)
	ctx.grantXp(player, 80 * share, "duel")
	return { ok = true, place = 2, cash = second, time = os.clock() - duel.t0 }
end

handlers.cancel = function(player)
	runs[player] = nil
	duels[player] = nil
	leaveLobby(player)
	return { ok = true }
end

local NEW_LEVEL, NEW_GRACE = 5, 40 -- (24 Nov) new players' extra delivery time (not in Config: its size limit)

-- (25 Dec) a new player's first parcel is already in the car: no dispatch to find first (it lay behind them)
local function firstJob(player: Player, car: any): any
	local dest, drop = FirstDrive.drop(ActivityData.dropPoints)
	local pos = car and car.PrimaryPart and car.PrimaryPart.Position
	if not (dest and drop and pos) or player.Character or not FirstDrive.running(player) or flatDist(pos, drop) > 2500 then
		return { ok = false }
	end
	local dist = math.min(flatDist(pos, drop), FirstDrive.DIST)
	local limit = dist / Config.mphToSps(A.JobMph) + A.JobGrace + NEW_GRACE
	runs[player] = { kind = "job", first = true, t0 = os.clock(), dest = dest, deadline = os.clock() + limit, dist = dist, cp = 0, extra = NEW_GRACE }
	ctx.track.once(player, "Onboarding", 6)
	return { ok = true, dest = dest, limit = limit }
end

-- (26 Dec, kid sim: with nothing on after the first parcel kids left) the next one is in the car at once too, straight on
-- down the same road: a normal delivery, only while the new player's guide shows the next goal (step 4)
local function nextJob(player: Player, car: any): any
	local dest, drop = FirstDrive.drop(ActivityData.dropPoints, FirstDrive.NEXT)
	local pos = car and car.PrimaryPart and car.PrimaryPart.Position
	local dist = if drop and pos then flatDist(pos, drop) else 0
	if not dest or player.Character or player:GetAttribute("Guide") ~= 4 or Activities.isBusy(player) or dist < 400 or dist > 2500 then
		return { ok = false }
	end
	dist = math.min(dist, FirstDrive.NEXT_DIST)
	local limit = dist / Config.mphToSps(A.JobMph) + A.JobGrace + NEW_GRACE
	runs[player] = { kind = "job", t0 = os.clock(), dest = dest, deadline = os.clock() + limit, dist = dist, cp = 0, extra = NEW_GRACE }
	return { ok = true, dest = dest, limit = limit }
end

handlers.jobStart = function(player, which)
	if which == "first" then
		return firstJob(player, ctx.getCar(player))
	elseif which == "next" then
		return nextJob(player, ctx.getCar(player))
	end
	local d = if type(which) == "number" then ActivityData.dispatch[which] else nil
	local car = ctx.getCar(player)
	if not d or not car or player.Character then
		return { ok = false }
	end
	local pos = car.PrimaryPart and car.PrimaryPart.Position
	if not pos or flatDist(pos, d.pos) > 40 then
		return { ok = false, message = "Drive to the dispatch point" }
	end
	local options = {}
	for k, p in ActivityData.dropPoints do
		if flatDist(p.pos, d.pos) >= A.JobMinDistance then
			table.insert(options, k)
		end
	end
	if #options == 0 then
		return { ok = false }
	end
	local dest = options[math.random(1, #options)]
	if player:GetAttribute("Guide") then
		-- (24 Nov, the new-player guide: the first parcel goes to the nearest drop)
		table.sort(options, function(x, y)
			return flatDist(ActivityData.dropPoints[x].pos, d.pos) < flatDist(ActivityData.dropPoints[y].pos, d.pos)
		end)
		dest = options[1]
	end
	local dist = flatDist(ActivityData.dropPoints[dest].pos, d.pos)
	-- (24 Nov, kid sim: a "Too late" early on loses new players) below NEW_LEVEL: NEW_GRACE more seconds, not paid as time bonus
	local profile = PlayerData.get(player) :: any
	local extra = if profile and (tonumber(profile.Level) or 1) < NEW_LEVEL then NEW_GRACE else 0
	local limit = dist / Config.mphToSps(A.JobMph) + A.JobGrace + extra
	runs[player] = { kind = "job", t0 = os.clock(), dest = dest, deadline = os.clock() + limit, dist = dist, cp = 0, extra = extra }
	ctx.track.once(player, "Onboarding", 6)
	return { ok = true, dest = dest, limit = limit }
end

handlers.jobFinish = function(player)
	local run = runs[player]
	if not run or run.kind ~= "job" or not run.dest then
		return { ok = false }
	end
	local drop = ActivityData.dropPoints[run.dest]
	local pos = where(player)
	if not pos or flatDist(pos, drop.pos) > 40 then
		return { ok = false, message = "Not at the drop point" }
	end
	runs[player] = nil
	local now = os.clock()
	if not run.first and now - run.t0 < ((run.dist :: number) - 80) / FASTEST + JOB_STOPS then -- (80: both rings; the first parcel pays once a save)
		return { ok = false, message = "Too fast" } -- (24 Dec, cheats) quicker than any car: not driven
	end
	if now > (run.deadline :: number) + 1 and not run.first then -- (25 Dec: nobody fails their first delivery)
		return { ok = true, late = true, cash = 0 }
	end
	local left = (run.deadline :: number) - now
	local base = jobHours:take(player.UserId, (run.dist :: number) * A.JobPayPerStud + math.max(0, left - (run.extra or 0)) * A.JobTimeBonus, os.clock())
	local cash = math.floor(base * Store.earnMult(player, "job") * (if player:GetAttribute("DoublePay") == true then 2 else 1))
	PlayerData.addCash(player, cash)
	ctx.grantXp(player, 80, "job")
	ctx.note(player, "jobs", 1)
	-- (2026-11-18) on the Delivery job: its rank / Double Pay share and job XP (server/Jobs.lua)
	local extra = if ctx.jobs then ctx.jobs.task(player, "delivery", cash) else 0
	return { ok = true, cash = cash + extra, left = left }
end

handlers.chip = function(player, index)
	local k = tonumber(index)
	local pos = if k then ActivityData.chips[k] else nil
	local here = where(player)
	local act = data(player)
	-- (2026-11-04) 40, was 16: the server sees a moving car a moment behind the player's screen
	if not (pos and here and act) or (pos - here).Magnitude > 40 then
		return { ok = false }
	end
	local base = ActivityData.chipBase or 0
	local key = tostring(k + base)
	if act.chips[key] then
		return { ok = false, have = true }
	end
	act.chips[key] = true
	-- (this map's chips only, 2026-11-14)
	local count = 0
	for kk in act.chips do
		local n = tonumber(kk)
		if n and n > base and n <= base + #ActivityData.chips then
			count += 1
		end
	end
	local cash = A.ChipCash + (if count >= #ActivityData.chips then A.ChipAllBonus else 0)
	PlayerData.addCash(player, cash)
	ctx.note(player, "chips", 1)
	PlayerData.saveSoon(player)
	return { ok = true, cash = cash, count = count, total = #ActivityData.chips }
end

-- in a race, a delivery or a duel (the menu's fast travel waits until it's over)
function Activities.isBusy(player: Player): boolean
	return runs[player] ~= nil or duels[player] ~= nil
end

-- in a race or a duel: no trailer then (jobs are fine)
function Activities.isRacing(player: Player): boolean
	local run = runs[player]
	return (run ~= nil and run.kind ~= "job") or duels[player] ~= nil
end

function Activities.init(c: any)
	ctx = c
	Push = ctx.remote("RemoteEvent", "RacePush")
	local call: RemoteFunction = ctx.remote("RemoteFunction", "ActivityCall")
	call.OnServerInvoke = function(player: Player, what: any, arg: any)
		local h = if type(what) == "string" then handlers[what] else nil
		if not h then
			return { ok = false }
		end
		return h(player, arg)
	end
	Players.PlayerRemoving:Connect(function(player)
		runs[player] = nil
		duels[player] = nil
		pending[player] = nil
		lastAsk[player] = nil
		leaveLobby(player)
	end)
	Players.PlayerAdded:Connect(function(player)
		if Push then
			Push:FireClient(player, { kind = "lobbies", list = lobbyList() })
		end
	end)
	-- lobbies start, and finish when everyone's through (or time's up); duels time out
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.25 then
			return
		end
		acc = 0
		local now = os.clock()
		for _, l in lobbies do
			if now >= l.startAt then
				startLobby(l)
			end
		end
		for p, run in runs do
			local pos = if run.kind == "race" and now >= run.t0 then where(p) else nil
			if pos then
				watch(run, ActivityData.raceById[run.id :: string], pos)
			end
		end
		for l in racing do
			local still = 0
			for _, p in l.players do
				local r = runs[p]
				if r and r.lobby == l then
					still += 1
				end
			end
			if still == 0 or now > l.t0 + ActivityData.raceById[l.id].bronze * 3 + 10 then
				racing[l] = nil
				broadcast()
			end
		end
		for p, duel in duels do
			if now > duel.t0 + A.DuelTimeout then
				duels[p] = nil
				if runs[p] and runs[p].kind == "duel" then
					runs[p] = nil
				end
				if Push and p.Parent then
					Push:FireClient(p, { kind = "duelEnd" })
				end
			end
		end
	end)
	-- the goals that need racing other players can show from now on
	if ctx.goals then
		ctx.goals.feature("pvp")
	end
end

return Activities
