--!strict
-- ServerScriptService.NKServer.Sim: the whole run as plain data (no Instances), so it also runs headless.
-- All times are sim seconds (sim.clock). NKServer turns them into server time and tells the Sim where players stand (setPos).
-- sim.events = Fx tables for clients, sim.notes = { name, playerId?, value, info? } for analytics. The caller empties both.
local Sim = {}
Sim.__index = Sim

export type Sim = any

local BOSS = "Boss"
local VISIT = "Visit" -- the boss on a short visit: never dies, never leaks, and a wave never waits for him
local SNEAKS = 2 -- slots; the second one is only used with three or more players

function Sim.new(cfg: any, seed: number?): Sim
	local self = setmetatable({}, Sim) :: any
	self.cfg = cfg
	self.rng = if seed then Random.new(seed) else Random.new()
	self.clock = 0
	self.phase = "Waiting"
	self.phaseEnds = 0
	self.wave = 0
	self.baseMax = cfg.BaseHP
	self.baseHP = cfg.BaseHP
	self.flareUntil = 0
	self.boss = nil
	self.visitAt = math.huge
	self.visitor = nil
	self.hiding = false
	self.hider = nil -- who hides now: the boss or the visitor
	self.hideUntil = 0
	self.tree = 0 -- his tree while he hides
	self.lastTree = 0
	self.sneaks = {} -- [slot] = { bush, enemy, till }
	self.sneakAt = 0
	self.lastBushes = {} -- the last three used, newest first
	self.tip = ""
	self.result = ""
	self.stars = 0
	self.players = {} -- [id] = { active, coins, freeScout, flareReadyAt, pos? }
	self.earned = 0 -- coins every player got so far; joiners get the same
	self.hunters = {} -- [id] = { id, kind, level, owner, spent, pos, cool }; ids are never used twice in a run
	self.nextHunter = 1
	self.huntersVersion = 0
	self.enemies = {}
	self.nextId = 1
	self.queue = {} -- { at, kind } spawns of this wave, in time order
	self.queueAt = 1
	self.skips = {}
	self.events = {}
	self.notes = {}
	self.stats = { firstKill = nil, flares = 0, treesRight = 0, treesMissed = 0, leaks = 0, leakBy = {},
		visitsFound = 0, visitsMissed = 0, visitsCut = 0, sneaks = 0, boos = 0, most = 0 }
	return self
end

function Sim._fx(self: Sim, e: any)
	table.insert(self.events, e)
end

function Sim._note(self: Sim, name: string, id: number?, value: number, info: string?)
	table.insert(self.notes, { name = name, id = id, value = value, info = info })
end

function Sim._setPhase(self: Sim, phase: string, length: number?)
	self.phase = phase
	self.phaseEnds = if length then self.clock + length else 0
	self.skips = {}
end

local function flat(a: Vector3, b: Vector3): number
	local x, z = a.X - b.X, a.Z - b.Z
	return math.sqrt(x * x + z * z)
end

-- PLAYERS -------------------------------------------------------------------

function Sim.activeCount(self: Sim): number
	local n = 0
	for _, p in self.players do
		if p.active then
			n += 1
		end
	end
	return n
end

-- A new player gets what everybody has earned so far; somebody who comes back gets the old purse.
function Sim.addPlayer(self: Sim, id: number)
	local p = self.players[id]
	if p then
		p.active = true
		return
	end
	self.players[id] = {
		active = true,
		coins = self.cfg.StartCoins + self.earned,
		freeScout = true,
		flareReadyAt = 0,
	}
end

function Sim.removePlayer(self: Sim, id: number)
	local p = self.players[id]
	if p then
		p.active = false
		p.pos = nil
		self:_checkSkips()
	end
end

-- where a player stands; nil while there is no character
function Sim.setPos(self: Sim, id: number, pos: Vector3?)
	local p = self.players[id]
	if p then
		p.pos = pos
	end
end

function Sim._near(self: Sim, p: any, spot: Vector3): boolean
	return p.pos ~= nil and flat(p.pos, spot) <= self.cfg.FindRange + self.cfg.FindSlack
end

function Sim._pay(self: Sim, coins: number)
	self.earned += coins
	-- a player who dropped out gets paid too, so coming back never leaves them poorer than a new joiner
	for _, p in self.players do
		p.coins += coins
	end
end

-- PHASES --------------------------------------------------------------------

function Sim.start(self: Sim)
	self:_setPhase("Peek", self.cfg.PeekTime)
end

function Sim._startWave(self: Sim)
	self.wave += 1
	self:_setPhase("Wave")
	self.queue = {}
	self.queueAt = 1
	local t = self.clock
	for _, g in self.cfg.Waves[self.wave] do
		t += g[4]
		for i = 1, g[2] do
			table.insert(self.queue, { at = t, kind = g[1] })
			if i < g[2] then
				t += if g[5] and i % g[5] == 0 then g[6] else g[3]
			end
		end
	end
	local visit = self.cfg.Visit
	self.visitAt = if visit and table.find(visit.Waves, self.wave) then self.clock + visit.At else math.huge
	self.sneakAt = self.clock + self.cfg.Sneak.First
	self:_fx({ t = "wave", n = self.wave })
end

function Sim._endPhase(self: Sim)
	if self.phase == "Peek" then
		self:_setPhase("Break", self.cfg.BreakTime)
	elseif self.phase == "Break" then
		-- the first night waits for the first Hunter, so a new player never loses hearts while reading
		if self.wave == 0 and next(self.hunters) == nil then
			self.phaseEnds = 0
			return
		end
		self:_startWave()
	end
end

-- the most useful thing to try next, as a key of Config.Tips
function Sim._pickTip(self: Sim): string
	local s, placed = self.stats, 0
	for _ in self.hunters do
		placed += 1
	end
	if s.leakBy[BOSS] then
		return if s.treesMissed > 0 then "Tree" else "Boss"
	elseif placed < 5 then
		return "Few"
	elseif s.flares < self.wave / 2 then
		return "Flare"
	end
	local worst, most = "Upgrade", s.leaks / 2
	for kind, n in s.leakBy do
		if n > most and self.cfg.Tips[kind] then
			worst, most = kind, n
		end
	end
	return worst
end

function Sim._finish(self: Sim, result: string)
	if self.result ~= "" then
		return
	end
	self.result = result
	if result == "Win" then
		local need = self.cfg.StarHearts or { 0.5, 0.9 }
		local share = self.baseHP / self.baseMax
		self.stars = if share >= need[2] then 3 elseif share >= need[1] then 2 else 1
	else
		self.tip = self:_pickTip()
	end
	self:_clearHide()
	self.visitor = nil
	self.sneaks = {}
	self.flareUntil = 0
	self.enemies = {}
	self:_setPhase("Result")
	for id, p in self.players do
		if p.active then
			self:_note("run_end", id, self.wave, result)
		end
	end
end

function Sim._checkSkips(self: Sim)
	if self.phase ~= "Peek" and self.phase ~= "Break" then
		return
	end
	local n = 0
	for id, p in self.players do
		if p.active then
			n += 1
			if not self.skips[id] then
				return
			end
		end
	end
	if n > 0 then
		self:_endPhase()
	end
end

-- PLAYER ACTIONS: returns ok, why (why is nil when the call was junk or came at a harmless wrong time) ---------

-- positions of all Hunters, as Config.canPlace and nearestSpot want them
function Sim.spots(self: Sim): { Vector3 }
	local list = {}
	for _, h in self.hunters do
		table.insert(list, h.pos)
	end
	return list
end

function Sim.act(self: Sim, id: number, what: any, a: any, b: any): (boolean, string?)
	local p = self.players[id]
	if type(what) ~= "string" or not p or not p.active then
		return false, nil
	end
	local cfg = self.cfg
	local building = self.phase ~= "Waiting" and self.phase ~= "Result"

	if what == "Place" then
		if not building or typeof(a) ~= "Vector3" or type(b) ~= "string" or not cfg.Hunters[b] then
			return false, nil
		end
		if not cfg.unlocked(b, cfg.Night or 1) then
			return false, "night"
		end
		-- with friends the Hunters are shared out, so nobody can fill the whole field
		local mine, all = 0, 0
		for _, h in self.hunters do
			all += 1
			mine += if h.owner == id then 1 else 0
		end
		if all >= cfg.HunterCap or mine >= math.ceil(cfg.HunterCap / self:activeCount()) then
			return false, "many"
		end
		local free = b == "Scout" and p.freeScout
		local cost = if free then 0 else cfg.Hunters[b].Cost
		if p.coins < cost then
			return false, "coins"
		end
		local pos = cfg.nearestSpot(a, self:spots())
		if not pos then
			return false, "spot"
		end
		if free then
			p.freeScout = false
		end
		p.coins -= cost
		local new = self.nextHunter
		self.nextHunter += 1
		self.hunters[new] = { id = new, kind = b, level = 1, owner = id, spent = cost, pos = pos, cool = 0 }
		self.huntersVersion += 1
		self:_fx({ t = "place", id = new, by = id })
		return true, nil
	elseif what == "Upgrade" or what == "Sell" then
		local h = if building and type(a) == "number" then self.hunters[a] else nil
		if not h then
			return false, nil
		end
		if what == "Sell" then
			-- anybody may upgrade a friend's Hunter; selling is for the owner, or for everybody once the owner left
			local owner = self.players[h.owner]
			if h.owner ~= id and owner and owner.active then
				return false, "owner"
			elseif self.wave == 0 then
				return false, "early" -- the first wave waits for a Hunter, so the first one stays
			end
			p.coins += math.floor(h.spent * cfg.SellBack)
			self.hunters[a] = nil
			self:_fx({ t = "sell", id = a, by = id })
		else
			local cost = cfg.Hunters[h.kind].Up[h.level]
			if not cost then
				return false, "max"
			elseif p.coins < cost then
				return false, "coins"
			end
			p.coins -= cost
			h.spent += cost
			h.level += 1
			self:_fx({ t = "upgrade", id = a, by = id })
		end
		self.huntersVersion += 1
		return true, nil
	elseif what == "Flare" then
		if self.phase ~= "Wave" then
			return false, nil
		elseif self.clock < p.flareReadyAt then
			return false, "cooldown"
		end
		p.flareReadyAt = self.clock + cfg.FlareCooldown
		-- a friend's Flare adds time instead of being wasted
		self.flareUntil = math.max(self.flareUntil, self.clock) + cfg.FlareTime
		self.stats.flares += 1
		self:_fx({ t = "flare", by = id })
		self:_note("flare_used", id, self.wave)
		return true, nil
	elseif what == "Tree" then
		-- the right tree shows itself, so another one is only somebody walking past
		if not self.hiding or a ~= self.tree then
			return false, nil
		elseif not self:_near(p, cfg.Trees[a]) then
			return false, "far"
		end
		local e = self.hider
		self:_fx({ t = "tree", n = a, by = id, coins = if e == self.visitor then e.stats.Coins else nil })
		self:_unhide()
		if e == self.visitor then
			self.stats.visitsFound += 1
			self:_note("visit_found", id, self.wave)
			e.away, e.found = true, true
			e.stunUntil = self.clock + cfg.Visit.Stun
			self:_pay(e.stats.Coins)
		else
			self.stats.treesRight += 1
			self:_note("boss_found", id, self.wave)
			e.stunUntil = self.clock + cfg.HideStun
			e.exposeUntil = self.clock + cfg.HideStun
		end
		return true, nil
	elseif what == "Bush" then
		for slot = 1, SNEAKS do
			local s = self.sneaks[slot]
			if s and s.bush == a then
				if not self:_near(p, cfg.Bushes[a]) then
					return false, "far"
				end
				self:_wake(slot, id)
				return true, nil
			end
		end
	elseif what == "Skip" then
		if self.phase == "Peek" or self.phase == "Break" then
			self.skips[id] = true
			self:_checkSkips()
			return true, nil
		end
	end
	return false, nil
end

-- SNEAKS --------------------------------------------------------------------

-- the monster comes out of its bush: by = the player who said BOO, or nil when nobody came
function Sim._wake(self: Sim, slot: number, by: number?)
	local s = self.sneaks[slot]
	self.sneaks[slot] = nil
	self.sneakAt = self.clock + self.cfg.Sneak.Gap
	s.enemy.hidden = false
	if by then
		local coins = self.cfg.Sneak.Coins + self.cfg.Sneak.CoinsPerWave * (self.wave - 1)
		s.enemy.stunUntil = self.clock + self.cfg.Sneak.Stun
		-- BOO! scares its friends on the road too
		for _, e in self.enemies do
			if e.kind ~= BOSS and not e.hidden and flat(e.pos, s.enemy.pos) <= self.cfg.Sneak.Scare then
				e.stunUntil = math.max(e.stunUntil, self.clock + self.cfg.Sneak.Stun)
			end
		end
		self.stats.boos += 1
		self:_pay(coins)
		self:_fx({ t = "boo", n = s.bush, by = by, id = s.enemy.id, coins = coins })
		self:_note("boo", by, self.wave)
	else
		self:_fx({ t = "sneak", n = s.bush, on = false, id = s.enemy.id })
	end
end

-- picks a player, then the bush nearest to them that a monster can reach
function Sim._startSneak(self: Sim, slot: number)
	local cfg = self.cfg
	local around = {}
	for _, p in self.players do
		if p.active and p.pos then
			table.insert(around, p.pos)
		end
	end
	if #around == 0 then
		return
	end
	local who = around[self.rng:NextInteger(1, #around)]
	local bush, enemy, best = 0, nil, math.huge
	for n, spot in cfg.Bushes do
		local d = flat(spot, who)
		-- not the last one, and not one the player already stands at: finding it takes a run
		if d < best and not table.find(self.lastBushes, n) and d > cfg.FindRange + 3 then
			local taken = false
			for other = 1, SNEAKS do
				taken = taken or (self.sneaks[other] ~= nil and self.sneaks[other].bush == n)
			end
			local reach = cfg.Sneak.Reach
			for _, e in self.enemies do
				local r = flat(e.pos, spot)
				if not taken and r <= reach and cfg.Sneak.Kinds[e.kind] and e.hp > 0 and not e.hidden and self.clock >= e.stunUntil then
					bush, enemy, best, reach = n, e, d, r
				end
			end
		end
	end
	if not enemy then
		return
	end
	enemy.hidden = true
	self.sneaks[slot] = { bush = bush, enemy = enemy, till = self.clock + cfg.Sneak.Time }
	table.insert(self.lastBushes, 1, bush)
	self.lastBushes[4] = nil
	self.stats.sneaks += 1
	self:_fx({ t = "sneak", n = bush, on = true, id = enemy.id })
end

function Sim._stepSneaks(self: Sim)
	local coming, open = self.queueAt <= #self.queue, 0
	for _, e in self.enemies do
		open += if e.hidden or e.away == true then 0 else 1
	end
	local alone = not coming and open == 0
	for slot = 1, SNEAKS do
		local s = self.sneaks[slot]
		if s then
			if alone then
				s.till = math.min(s.till, self.clock + self.cfg.Sneak.LastWait)
			end
			if self.clock >= s.till then
				-- somebody is nearly there: wait for them once
				local close = false
				for _, p in self.players do
					close = close or (p.active and p.pos ~= nil and flat(p.pos, self.cfg.Bushes[s.bush]) < self.cfg.Sneak.WaitFor)
				end
				if close and not alone and not s.waited then
					s.waited = true
					s.till = self.clock + 2
				else
					self:_wake(slot, nil)
				end
			end
		elseif (coming or open >= 2) and -- the last one walks: hiding again and again only makes everybody wait
			 not self.hiding and self.clock >= self.sneakAt and (slot == 1 or self:activeCount() >= 3) then
			self:_startSneak(slot)
		end
	end
end

-- ENEMIES -------------------------------------------------------------------

function Sim._spawn(self: Sim, kind: string)
	local cfg = self.cfg
	local e = cfg.Enemies[kind]
	local hp = e.HP * (1 + cfg.CoopHP * math.max(0, self:activeCount() - 1))
	if kind ~= BOSS then
		hp *= cfg.HPGrowth ^ (self.wave - 1)
	end
	hp = math.round(hp)
	local enemy = {
		id = self.nextId, kind = kind, kindIndex = table.find(cfg.KindOrder, kind) or 1, stats = e,
		hp = hp, max = hp, dist = 0, pos = (cfg.pointAt(0)),
		slow = 0, slowUntil = 0, stunUntil = 0, exposeUntil = 0, hidden = false,
	}
	self.nextId += 1
	table.insert(self.enemies, enemy)
	if kind == BOSS then
		enemy.hideIndex = 1
		self.boss = enemy
	elseif kind == VISIT then
		self.visitor = enemy
	end
end

function Sim._clearHide(self: Sim)
	self.hiding = false
	self.hideUntil = 0
	self.tree = 0
	if self.hider then
		self.hider.hidden = false
		self.hider = nil
	end
end

function Sim._unhide(self: Sim)
	self:_clearHide()
	self:_fx({ t = "unhide" })
end

function Sim._hide(self: Sim, e: any)
	self.hiding = true
	self.hider = e
	e.hidden = true
	self.hideUntil = self.clock + self.cfg.HideTime
	-- any tree but the last one
	local n = self.rng:NextInteger(1, #self.cfg.Trees - (if self.lastTree > 0 then 1 else 0))
	self.tree = if self.lastTree > 0 and n >= self.lastTree then n + 1 else n
	self.lastTree = self.tree
	self:_fx({ t = "hide", n = self.tree })
end

function Sim.isExposed(self: Sim, e: any): boolean
	return self.clock < self.flareUntil or self.clock < e.exposeUntil
end

function Sim._hurt(self: Sim, e: any, damage: number): number
	if e.hp <= 0 or e.hidden or e.away then
		return 0
	end
	if self:isExposed(e) then
		damage *= self.cfg.FlareMult
	end
	damage = math.max(1, math.round(damage))
	e.hp -= damage
	if e.kind == BOSS then
		-- stop exactly at the next hiding point, so a big hit can never jump over a hide
		local share = self.cfg.HideAt[e.hideIndex]
		if share and e.hp <= e.max * share then
			e.hp = math.max(1, math.ceil(e.max * share))
			e.hideIndex += 1
			self:_hide(e)
		end
	elseif e == self.visitor and e.hp <= e.max * self.cfg.Visit.HideShare then
		e.hp = math.ceil(e.max * self.cfg.Visit.HideShare)
		self:_hide(e)
	end
	if e.hp <= 0 then
		e.hp = 0
		if not self.stats.firstKill then
			self.stats.firstKill = self.clock
		end
		self:_pay(e.stats.Coins)
		self:_fx({ t = "die", id = e.id, coins = e.stats.Coins })
	end
	return damage
end

function Sim._shoot(self: Sim, h: any, dt: number)
	h.cool = math.max(0, h.cool - dt)
	if h.cool > 1e-6 then
		return
	end
	local s = self.cfg.Hunters[h.kind]
	local lv = h.level
	local best: any = nil
	for _, e in self.enemies do
		if e.hp > 0 and not e.hidden and not e.away and (not best or e.dist > best.dist) and flat(h.pos, e.pos) <= s.Range[lv] then
			best = e
		end
	end
	if not best then
		return
	end
	h.cool = s.Rate[lv]
	-- queued before the damage, so clients see the shot before its "die"
	local shot = { t = "shot", hunter = h.id, id = best.id, dmg = 0, big = self:isExposed(best) }
	self:_fx(shot)
	shot.dmg = self:_hurt(best, s.Damage[lv])
	local splash = s.Splash and s.Splash[lv]
	local slow = s.Slow and s.Slow[lv]
	if not splash and not slow then
		return
	end
	for _, e in self.enemies do
		if e == best or (splash and not e.hidden and flat(best.pos, e.pos) <= splash) then
			if slow and e.hp > 0 then
				e.slow = if self.clock < e.slowUntil then math.max(e.slow, slow) else slow
				e.slowUntil = self.clock + s.SlowTime
			end
			if e ~= best then
				self:_hurt(e, s.Damage[lv])
			end
		end
	end
end

function Sim._move(self: Sim, e: any, dt: number)
	if e.hidden or self.clock < e.stunUntil then
		return
	end
	local cfg = self.cfg
	if e.away then
		-- back out the way he came; at the entrance he is simply gone
		e.dist -= cfg.Visit.RunSpeed * dt
		e.pos = (cfg.pointAt(e.dist))
		if e.dist <= 0 then
			e.dist, e.hp = 0, 0
		end
		return
	end
	local speed = e.stats.Speed * (if self.clock < e.slowUntil then 1 - e.slow else 1)
	e.dist += speed * dt
	e.pos = (cfg.pointAt(e.dist))
	if e == self.visitor then
		if e.dist >= cfg.Visit.HideBy then
			self:_hide(e)
		end
	elseif e.dist >= cfg.PathLength then
		e.hp = 0
		e.gone = true
		local n = math.min(e.stats.Leak, self.baseHP)
		if e.kind == BOSS then
			n = self.baseHP
		end
		self.baseHP -= n
		self.stats.leaks += n
		self.stats.leakBy[e.kind] = (self.stats.leakBy[e.kind] or 0) + n
		self:_fx({ t = "leak", id = e.id, n = n })
	end
end

function Sim.step(self: Sim, dt: number)
	if self.phase == "Waiting" or self.phase == "Result" then
		return
	end
	self.clock += dt
	if self.phase ~= "Wave" then
		if self.clock >= self.phaseEnds then
			self:_endPhase()
		end
		return
	end

	local room = self.cfg.MaxAlive + (if self.visitor then 1 else 0)
	while self.queueAt <= #self.queue and self.queue[self.queueAt].at <= self.clock and #self.enemies < room do
		self:_spawn(self.queue[self.queueAt].kind)
		self.queueAt += 1
	end
	if self.clock >= self.visitAt then
		self.visitAt = math.huge
		self:_spawn(VISIT)
	end
	self.stats.most = math.max(self.stats.most, #self.enemies)

	if self.hiding and self.clock >= self.hideUntil then
		local e = self.hider
		local visit = e == self.visitor
		if visit then
			self.stats.visitsMissed += 1
			e.away = true
		else
			self.stats.treesMissed += 1
			e.hp = math.min(e.max, e.hp + math.round(e.max * self.cfg.HideHeal))
		end
		for id, p in self.players do
			if p.active then
				self:_note(if visit then "visit_missed" else "boss_missed", id, self.wave)
			end
		end
		self:_unhide()
	end
	self:_stepSneaks()

	for _, e in self.enemies do
		self:_move(e, dt)
	end
	if self.baseHP <= 0 then
		self:_finish("Lose")
		return
	end
	for _, h in self.hunters do
		self:_shoot(h, dt)
	end

	local boss = self.boss
	if boss and boss.hp <= 0 then
		-- the boss's helpers go with it
		for _, e in self.enemies do
			if e.hp > 0 then
				self:_fx({ t = "die", id = e.id, coins = 0 })
			end
		end
		self:_finish("Win")
		return
	end

	for i = #self.enemies, 1, -1 do
		if self.enemies[i].hp <= 0 then
			if self.enemies[i] == self.visitor then
				self.visitor = nil
			end
			table.remove(self.enemies, i)
		end
	end
	if #self.enemies == (if self.visitor then 1 else 0) and self.queueAt > #self.queue then
		if self.visitor then
			-- the wave never waits for a visitor
			if self.hiding then
				self.stats.visitsCut += 1
				self:_unhide()
			end
			self.visitor = nil
			table.clear(self.enemies)
		end
		self.visitAt = math.huge
		self:_pay(self.cfg.WaveBonus)
		if self.wave >= #self.cfg.Waves then
			self:_finish("Win")
		else
			self:_setPhase("Break", self.cfg.BreakTime)
		end
	end
end

-- SNAPSHOT (CONTRACT: f32 runClock, u8 n, n x { u16 id, u8 kind, u16 dist*50, u8 hp, u8 flags }) -------------

function Sim.snapshot(self: Sim): buffer
	local n = math.min(#self.enemies, 140) -- 985 bytes: an unreliable remote carries at most 1000
	local b = buffer.create(5 + n * 7)
	buffer.writef32(b, 0, self.clock)
	buffer.writeu8(b, 4, n)
	for i = 1, n do
		local e = self.enemies[i]
		local at = 5 + (i - 1) * 7
		local flags = 0
		if self.clock < e.slowUntil then
			flags += 1
		end
		if self:isExposed(e) then
			flags += 2
		end
		if e.hidden then
			flags += 4
		end
		if self.clock < e.stunUntil then
			flags += 8
		end
		if e.away then
			flags += 16
		end
		if e.found then
			flags += 32
		end
		buffer.writeu16(b, at, e.id % 65536)
		buffer.writeu8(b, at + 2, e.kindIndex)
		buffer.writeu16(b, at + 3, math.clamp(math.round(e.dist * 50), 0, 65535))
		buffer.writeu8(b, at + 5, math.clamp(math.ceil(e.hp / e.max * 255), 0, 255))
		buffer.writeu8(b, at + 6, flags)
	end
	return b
end

return Sim
