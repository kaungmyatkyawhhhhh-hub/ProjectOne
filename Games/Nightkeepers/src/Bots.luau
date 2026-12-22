--!strict
-- ServerScriptService.NKServer.Bots: scripted players for balance runs (headless) and the NK_Bot test hook.
-- They only use sim:act and sim:setPos, the same doors as a real player. They walk in straight lines, one errand at a time.
local Bots = {}
Bots.__index = Bots

-- think = seconds between buying decisions, max = Hunters it places, upgrade = chance to upgrade instead of placing,
-- plan = saves for a sensible list, spotSkill = chance to use the best free spot, flare = chance per half second,
-- flareMin = enemies in range before it thinks of the Flare, first = seconds before the first Hunter,
-- react = seconds before it starts to run, run = share of WalkSpeed it really makes,
-- tree and bush = chance that it goes for a hiding boss or a sneaking monster
Bots.Profiles = {
	good = { think = { 1.5, 4 }, max = 14, upgrade = 0.6, plan = true, spotSkill = 0.85, flare = 0.4, flareMin = 9,
		first = { 1, 3 }, react = { 0.6, 1.5 }, run = 0.9, tree = 1, bush = 0.85 },
	average = { think = { 6, 16 }, max = 10, upgrade = 0.45, plan = false, spotSkill = 0.5, flare = 0.1, flareMin = 6,
		first = { 2, 5 }, react = { 1, 3 }, run = 0.8, tree = 0.9, bush = 0.5 },
	lazy = { think = { 9, 20 }, max = 6, upgrade = 0.15, plan = false, spotSkill = 0.3, flare = 0.012, flareMin = 1,
		first = { 3, 8 }, react = { 2, 6 }, run = 0.65, tree = 0.6, bush = 0.2 },
} :: { [string]: any }

-- a locked Hunter becomes a Scout
local PLAN = { "Scout", "Scout", "Lantern", "Boomer", "Archer", "Boomer", "Archer", "Lantern", "Boomer", "Scout", "Boomer", "Archer", "Scout", "Boomer" }

-- legal spots along the road, the ones that see most of it first; the same for every bot on this map
local known: { [any]: { Vector3 } } = setmetatable({}, { __mode = "k" }) :: any
local function spotsOf(cfg: any): { Vector3 }
	if known[cfg.Path] then
		return known[cfg.Path]
	end
	local list = {}
	local range = cfg.Hunters.Scout.Range[2]
	for d = 4, cfg.PathLength - 8, 5 do
		local at, dir = cfg.pointAt(d)
		for _, side in { -13, -9.6, 9.6, 13 } do
			local spot = cfg.nearestSpot(at + Vector3.new(-dir.Z, 0, dir.X) * side, {}, 4)
			if spot then
				local n = 0
				for d2 = 0, cfg.PathLength, 3 do
					if ((cfg.pointAt(d2)) - spot).Magnitude <= range then
						n += 1
					end
				end
				table.insert(list, { spot = spot, n = n, i = #list })
			end
		end
	end
	table.sort(list, function(a, b)
		return if a.n == b.n then a.i < b.i else a.n > b.n
	end)
	local out = {}
	for i, s in list do
		out[i] = s.spot
	end
	known[cfg.Path] = out
	return out
end

function Bots.new(sim: any, id: number, profile: string, seed: number?): any
	local self = setmetatable({}, Bots) :: any
	self.sim, self.id = sim, id
	self.p = Bots.Profiles[profile] or Bots.Profiles.good
	self.rng = if seed then Random.new(seed) else Random.new()
	self.nextThink, self.nextFlare = nil, 0
	self.goal = nil
	self.pos = sim.cfg.Spawn * Vector3.new(1, 0, 1)
	self.lastClock = sim.clock
	self.errand = nil -- { what, n, key, at }
	self.seen = {} -- hides and sneaks it already decided about
	self.walked = 0
	self.buys = {} -- clock of every buy, for the balance report
	return self
end

function Bots._range(self: any, r: { number }): number
	return self.rng:NextNumber(r[1], r[2])
end

function Bots._mine(self: any): { any }
	local list = {}
	for _, h in self.sim.hunters do
		if h.owner == self.id then
			table.insert(list, h)
		end
	end
	table.sort(list, function(a, b)
		return a.id < b.id
	end)
	return list
end

function Bots._freeSpot(self: any): Vector3?
	local cfg, others = self.sim.cfg, self.sim:spots()
	local list = spotsOf(cfg)
	if self.rng:NextNumber() < self.p.spotSkill then
		for _, spot in list do
			if cfg.canPlace(spot, others) then
				return spot
			end
		end
	end
	return cfg.nearestSpot(list[self.rng:NextInteger(1, #list)], others)
end

-- every option as { "Place", spot, kind, cost } or { "Upgrade", id, nil, cost }
function Bots._pick(self: any, coins: number?): any
	local cfg, rng = self.sim.cfg, self.rng
	local night = cfg.Night or 1
	local mine = self:_mine()
	local ups = {}
	for _, h in mine do
		local cost = cfg.Hunters[h.kind].Up[h.level]
		if cost and (not coins or cost <= coins) then
			table.insert(ups, { "Upgrade", h.id, nil, cost })
		end
	end
	local spot = if #mine < self.p.max then self:_freeSpot() else nil
	local place: any = nil
	if spot then
		if self.p.plan then
			local kind = PLAN[#mine + 1]
			if not kind or not cfg.unlocked(kind, night) then
				kind = "Scout"
			end
			place = { "Place", spot, kind, cfg.Hunters[kind].Cost }
		else
			local kinds = {}
			for _, k in cfg.HunterOrder do
				if cfg.unlocked(k, night) and (not coins or cfg.Hunters[k].Cost <= coins) then
					table.insert(kinds, k)
				end
			end
			if #kinds > 0 then
				local kind = kinds[rng:NextInteger(1, #kinds)]
				place = { "Place", spot, kind, cfg.Hunters[kind].Cost }
			end
		end
	end
	local early = self.p.plan and #mine < 4
	if #ups > 0 and not (early and place) and (not place or rng:NextNumber() < self.p.upgrade) then
		if self.p.plan then
			table.sort(ups, function(a, b)
				return if a[4] == b[4] then a[2] < b[2] else a[4] < b[4]
			end)
			return ups[1]
		elseif place or rng:NextNumber() < self.p.upgrade then
			return ups[rng:NextInteger(1, #ups)]
		end
		return nil
	end
	return place
end

function Bots._buy(self: any)
	local sim, me = self.sim, self.sim.players[self.id]
	if me.freeScout then
		sim:act(self.id, "Place", sim.cfg.FirstSpot, "Scout") -- where the arrow points
		return
	end
	if self.p.plan then
		local g = self.goal
		if not g or (g[1] == "Upgrade" and not sim.hunters[g[2]]) then
			g = self:_pick(nil)
			self.goal = g
		end
		if g and g[4] <= me.coins then
			self.goal = nil
			if sim:act(self.id, g[1], g[2], g[3]) then
				table.insert(self.buys, sim.clock)
			end
		end
	else
		local g = self:_pick(me.coins)
		if g and sim:act(self.id, g[1], g[2], g[3]) then
			table.insert(self.buys, sim.clock)
		end
	end
end

function Bots._flare(self: any)
	local sim, cfg = self.sim, self.sim.cfg
	if sim.clock < self.nextFlare then
		return
	end
	self.nextFlare = sim.clock + 0.5
	local me = sim.players[self.id]
	if sim.clock < me.flareReadyAt or self.rng:NextNumber() > self.p.flare then
		return
	end
	local n = 0
	for _, e in sim.enemies do
		-- a planner saves it for the boss once he is there
		if not e.hidden and not e.away and not sim:isExposed(e) and (not self.p.plan or not sim.boss or e == sim.boss) then
			for _, h in sim.hunters do
				if (h.pos - e.pos).Magnitude <= cfg.Hunters[h.kind].Range[h.level] then
					n += if e.kind == "Boss" then self.p.flareMin else 1
					break
				end
			end
		end
	end
	if n >= self.p.flareMin then
		sim:act(self.id, "Flare")
	end
end

-- something shakes: maybe run there and touch it. The boss goes before a bush.
function Bots._run(self: any, dt: number)
	local sim, cfg = self.sim, self.sim.cfg
	local function consider(what: string, n: number, key: any, chance: number)
		if not self.seen[key] then
			self.seen[key] = true
			if self.rng:NextNumber() < chance then
				self.errand = { what = what, n = n, key = key, at = sim.clock + self:_range(self.p.react) }
			end
		end
	end
	if sim.hiding then
		consider("Tree", sim.tree, "hide" .. sim.hideUntil, self.p.tree)
	end
	if not self.errand then
		for _, s in sim.sneaks do
			consider("Bush", s.bush, s, self.p.bush)
			if self.errand then
				break
			end
		end
	end
	local go = self.errand
	if not go then
		return
	end
	local still = if go.what == "Tree" then sim.hiding and sim.tree == go.n else false
	if go.what == "Bush" then
		for _, s in sim.sneaks do
			still = still or s == go.key
		end
	end
	if not still then
		self.errand = nil
		return
	end
	if sim.clock < go.at then
		return
	end
	local way = (if go.what == "Tree" then cfg.Trees else cfg.Bushes)[go.n] - self.pos
	if way.Magnitude <= cfg.FindRange * 0.7 then
		self.errand = nil
		sim:act(self.id, go.what, go.n)
		return
	end
	local step = math.min(way.Magnitude, cfg.WalkSpeed * self.p.run * dt)
	self.pos += way.Unit * step
	self.walked += step
	sim:setPos(self.id, self.pos)
end

function Bots.step(self: any)
	local sim = self.sim
	local me = sim.players[self.id]
	if not me or not me.active then
		return
	end
	local dt = sim.clock - self.lastClock
	self.lastClock = sim.clock
	if not me.pos then
		sim:setPos(self.id, self.pos)
	end
	if sim.phase ~= "Break" and sim.phase ~= "Wave" then
		return
	end
	if sim.phase == "Wave" then
		self:_flare()
		self:_run(dt)
	else
		self.errand = nil
	end
	if not self.nextThink then
		self.nextThink = sim.clock + self:_range(self.p.first)
	elseif sim.clock >= self.nextThink and not self.errand then
		self.nextThink = sim.clock + self:_range(self.p.think)
		self:_buy()
	end
end

return Bots
