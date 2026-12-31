-- 16 (1 Jan 2027): the pace of the game. The hour's limit on deliveries, fares, race medals and pots; the next goal fits what the
-- player does; and a model of three new players: minutes to the first car they buy, five cars, the first supercar.
-- The money and prices are the game's own; how people play is a GUESS (marked EST). Vault: "2027-01-01 Game systems ..."
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
loaded.Store = { earnMult = function() return 1 end }
local AD, A, Cars, CD = require("ActivityData"), C.Activities, require("Cars"), require("CrimeData")

---------------- the limits
if A.JobHour then -- (nothing to test on an older version)
	require("Activities").init(ctx)
	local p = newPlayer(71, "Jumper")
	cars[p] = newCar("kio_ev6")
	local function call(w, a) return remotes.ActivityCall.OnServerInvoke(p, w, a) end
	PD.get(p).Cash = 0
	local from = R.now
	while R.now - from < 3500 do
		at(cars[p], AD.dispatch[2].pos)
		local r = call("jobStart", 2)
		local d = AD.dropPoints[r.dest]
		at(cars[p], d.pos)
		R.now = R.now + (flat(d.pos, AD.dispatch[2].pos) - 80) / 500 + 3.05
		call("jobFinish")
	end
	check("cheat", "deliveries by jumping, an hour: the limit, then a tenth", PD.get(p).Cash < A.JobHour * 1.7, money(PD.get(p).Cash))
	R.now = R.now + 3700
	PD.get(p).Cash = 0
	from = R.now
	local n = 0
	while R.now - from < 3500 do
		local race = AD.races[n % #AD.races + 1]
		at(cars[p], race.start) call("raceStart", race.id)
		for _, k in ipairs({ 7, 14, #race.checkpoints }) do R.run(5.3) at(cars[p], race.checkpoints[k]) end
		R.run(0.3) call("raceFinish", 16.2)
		n = n + 1
	end
	check("cheat", "races in hops, an hour: the limit, then a tenth", PD.get(p).Cash < A.RaceHour * 1.6, n .. " races, " .. money(PD.get(p).Cash))
	check("honest", "gold in every race, one after the other (100 s each): under the limit", 36 * A.RaceRewards.Gold < A.RaceHour, money(36 * A.RaceRewards.Gold))
	check("honest", "...and first of six friends every time: under the pots' limit", 36 * 6 * A.PotPerRacer * A.FriendBonus < A.PotHour, money(36 * 6 * A.PotPerRacer * A.FriendBonus))
end

---------------- the next goal
do
	loaded.Crates = { isWaiting = function() return false end }
	local G = require("Goals")
	if C.Goals.Path[1].pay then
		local p = newPlayer(72, "Goals")
		local prof = PD.get(p)
		prof.Loaded, prof.Level, prof.Owned, prof.Houses = true, 1, { kio_ev6 = true }, {}
		prof.Goals = { Done = {}, Stat = {}, Streak = { Day = 0, Last = 0 }, Tasks = { Date = os.date("!%Y-%m-%d"), List = {} } }
		local function next(heists, jobs, officer, done)
			prof.Goals.Stat = { heists = heists, jobs = jobs }
			prof.Goals.Done = {}
			for _, g in ipairs(C.Goals.Path) do if g.id == done then break end prof.Goals.Done[g.id] = true end
			p:SetAttribute("Officer", officer)
			return G.state(p).next.text
		end
		local a, b, c, d = next(5, 1, nil, "jobs10"), next(1, 5, nil, "jobs10"), next(0, 0, 1, "heist1"), next(0, 0, nil, "heist1")
		check("honest", "a robber is not sent to deliver ten parcels", a ~= "Finish 10 delivery jobs", a)
		check("honest", "...somebody who delivers is", b == "Finish 10 delivery jobs", b)
		check("honest", "a police player is not sent to rob", c ~= "Rob an ATM and reach the drop-off", c)
		check("honest", "...everybody else is", d == "Rob an ATM and reach the drop-off", d)
		p:SetAttribute("Officer", nil)
	end
end

---------------- the pace (EST = guess)
local BUSY = 0.75 -- EST: the share of the time that he earns; the rest is looking round, menus, loading
local SESSION = 90 -- EST: minutes a day
local J, E = C.Jobs, C.Economy
local local_ = {}
for _, s in ipairs(Cars.List) do if s.Source == "Local" and s.Price > 0 then local_[#local_ + 1] = s end end
table.sort(local_, function(a, b) return a.Price < b.Price end)
local super
for _, s in ipairs(local_) do if s.Class == "Supercar" and not super then super = s end end
local function mean(a, b) return (a + b) / 2 end
-- one turn of each work: seconds, cash, xp, what it counts for the goals
local function delivery(st)
	local dist, sps = 1800, C.mphToSps(st.h < 3 and 55 or 70) -- EST
	local left = dist / C.mphToSps(A.JobMph) + A.JobGrace - dist * 1.3 / sps - 8
	local r = 1
	for i, need in ipairs(J.RankXp) do if st.jobXp >= need then r = i end end
	st.jobXp = st.jobXp + 25 + 8
	return 83, (dist * A.JobPayPerStud + math.max(0, left) * A.JobTimeBonus) * J.RankMult[r] + 100 * J.RankMult[r] * 83 / 60, 80, { jobs = 1, paychecks = 83 / 60, miles = 0.6, cuts = 2 }
end
local function rob(st) -- two cash machines; every fourth time the bank (seconds: t11)
	st.rob = (st.rob or 0) + 1
	local good, slow = st.h < 2 and 0.65 or 0.9, st.h < 2 and 1.5 or 1.15 -- EST
	local boost = 1 + math.min(st.level, 50) * 0.02
	if st.rob % 4 == 0 then return 322 * slow, math.min(C.Bank.MaxLoot, 12 * mean(C.Bank.GrabMin, C.Bank.GrabMax) * boost * good), C.Bank.DeliverXp, { heists = 1, bank = 1, miles = 2, cuts = 6 } end
	return 150 * slow, 2 * mean(CD.Atm.Min, CD.Atm.Max) * boost * good * 1.1, C.Bank.DeliverXp, { heists = 1, miles = 0.6, cuts = 2 }
end
local function race(st)
	local m = st.h < 1 and "Bronze" or st.h < 6 and "Silver" or "Gold" -- EST
	return 110, A.RaceRewards[m], A.RaceXp[m], { races = 1, gold = m == "Gold" and 1 or 0, drifts = 1, miles = 1, cuts = 3 }
end
local PLAY = {
	{ "delivers", { delivery } },
	{ "robs", { rob } },
	{ "mixes", { delivery, delivery, rob, rob, race } },
	{ "only races", { race } },
}
local function play(works, save, hours, trace)
	local st = { t = 0, h = 0, level = 1, xp = 0, jobXp = 0, cash = E.StartingCash, stat = {}, done = {}, cars = 1, earned = 0 }
	local owned, out, i, days = {}, { bought = {} }, 0, 0
	local gifts, today = {}, 0
	local function add(n) st.cash = st.cash + n st.earned = st.earned + n end
	while st.h < hours do
		i = i + 1
		local s, cash, xp, what = works[(i - 1) % #works + 1](st)
		st.t = st.t + s / BUSY
		st.h = st.t / 3600
		add(cash)
		st.xp = st.xp + xp + s * 0.8
		for k, v in pairs(what) do st.stat[k] = (st.stat[k] or 0) + v end
		local min = st.t / 60
		local day = math.floor(min / SESSION)
		if day >= days then -- a new day: the streak, tasks (EST: two of three), the gifts start again
			days = day + 1
			gifts = {}
			local d = day % 7 + 1
			add(C.Goals.Streak[d] or C.Goals.StreakCarCash)
			local k = 0
			for _, t in ipairs(C.Goals.Tasks) do if k < 2 and (t.stat == "jobs" or t.stat == "miles") then k = k + 1 add(C.taskCash(t.cash, st.level)) end end
		end
		for k, g in ipairs(C.Rewards.Playtime) do if not gifts[k] and min - day * SESSION >= g.minutes then gifts[k] = true add(g.cash) end end
		st.stat.combo = math.min(12, 2 + min / 8) -- EST
		repeat
			local again = false
			while st.xp >= C.xpForLevel(st.level) do
				st.xp = st.xp - C.xpForLevel(st.level)
				st.level = st.level + 1
				add(C.levelReward(st.level) + C.Rewards.LevelCash * st.level + (st.level % 5 == 0 and C.Rewards.ChestCash * st.level or 0))
			end
			for _, g in ipairs(C.Goals.Path) do
				local have = g.stat == "level" and st.level or g.stat == "cars" and st.cars or st.stat[g.stat] or 0
				if g.stat == "customs" and st.cars > 1 then have = 1 end
				if not st.done[g.id] and g.need > 0 and have >= g.need then
					st.done[g.id] = true
					add(g.cash)
					st.xp = st.xp + g.xp
					again = true
					if trace then trace(min, g.text, g.cash) end
				end
			end
			for _, c in ipairs(local_) do
				if not save and not owned[c.Id] and st.cash >= c.Price then
					owned[c.Id] = true
					st.cash = st.cash - c.Price
					st.cars = st.cars + 1
					out.bought[#out.bought + 1] = min
					again = true
					if trace then trace(min, "BOUGHT " .. c.Name, -c.Price) end
				elseif not owned[c.Id] then break end
			end
			if save and not out.super and st.cash >= save.Price then out.super = st.h end
		until not again
		if not out.h1 and st.h >= 1 then out.h1 = st.earned end
		if not out.h3 and st.h >= 3 then out.h3 = st.earned end
		if out.super then break end
	end
	return out, st
end
info(string.format("first supercar: %s, %s", super.Name, money(super.Price)))
info("new player       in the 1st hour   per hour, 1st to 3rd   first car bought   5 cars     the supercar (saves for it)")
local first = {}
for _, w in ipairs(PLAY) do
	local a = play(w[2], nil, 60)
	local b = play(w[2], super, 100)
	first[w[1]] = a.bought[1]
	info(string.format("  %-13s  %9s      %9s            %3.0f min          %4.1f h     %4.1f h", w[1], money(a.h1), money((a.h3 - a.h1) / 2), a.bought[1], a.bought[4] / 60, b.super))
end
if os.getenv("TRACE") then play(PLAY[3][2], nil, 3, function(m, what, cash) info(string.format("   %5.1f min  %-45s %s", m, what, money(cash))) end) end
check("honest", "who mixes, delivers or robs buys his first car within 45 minutes", math.max(first.mixes, first.delivers, first.robs) <= 45)
check("honest", "...and not in the first 12: there is something to look forward to", math.min(first.mixes, first.delivers, first.robs) >= 12)
-- buying and selling back never pays, not even with the biggest brand discount
local most = C.Value.SellShare * (1 + C.Value.HistoryBonus)
check("cheat", "buy with the biggest discount, sell back: a loss", 1 - C.CarLevels.BrandMax > most, string.format("%.2f of the price paid, %.2f back at the most", 1 - C.CarLevels.BrandMax, most))
finish()
