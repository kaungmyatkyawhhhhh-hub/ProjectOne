--!strict
-- LTDServer.Sim: one match as plain data, no Instances, so it also runs headless. Times are sim seconds.
local Sim = {}
Sim.__index = Sim
function Sim.new(cfg: any, seed: number?): any
	return setmetatable({ cfg = cfg, rng = if seed then Random.new(seed) else Random.new(), clock = 0, phase = "Count", ends = cfg.CountTime, wave = 0,
		baseHP = cfg.BaseHP, players = {}, units = {}, nextUnit = 1, version = 0, enemies = {}, nextId = 1, queue = {}, at = 1, events = {}, shots = {},
		boss = nil, told = {}, bags = 0, powerAt = 0, bows = 0, bowTill = 0, result = "", earned = 0, most = 0 }, Sim) :: any
end
function Sim._fx(self: any, e: any)
	table.insert(self.events, e)
end
-- loadout = { [kind] = stars }
function Sim.join(self: any, id: number, loadout: any)
	local p = self.players[id]
	if p then
		p.on = true
	else
		self.players[id] = { on = true, coins = self.cfg.StartCoins + self.earned, load = loadout, kinds = {}, did = { Place = 0, Up = 0, Kill = 0, Wave = 0 } } -- did = for the daily goals
	end
end
function Sim.leave(self: any, id: number)
	if self.players[id] then
		self.players[id].on = false
	end
end
function Sim.count(self: any): number
	local n = 0
	for _, p in self.players do
		n += if p.on then 1 else 0
	end
	return math.max(1, n)
end
function Sim._did(self: any, what: string, n: number)
	for _, p in self.players do
		p.did[what] += if p.on then n else 0
	end
end
function Sim._pay(self: any, n: number)
	self.earned += n
	for _, p in self.players do
		p.coins += n
	end
end

-- returns ok, message for the player
function Sim.act(self: any, id: number, what: string, a: any, b: any): (boolean, string?)
	local p, cfg = self.players[id], self.cfg
	if not p or not p.on or self.result ~= "" then
		return false, nil
	end
	if what == "Place" then
		local def = type(b) == "string" and p.load[b] and cfg.Units[b]
		if not def or typeof(a) ~= "Vector3" then
			return false, nil
		end
		local all, mine, spots = 0, 0, {}
		for _, u in self.units do
			all += 1
			mine += if u.owner == id then 1 else 0
			table.insert(spots, u.pos)
		end
		if all >= cfg.UnitCap or mine >= math.ceil(cfg.UnitCap / self:count()) then
			return false, "No more room! Upgrade instead."
		elseif p.coins < def.Cost then
			return false, "Not enough coins!"
		end
		local pos = Vector3.new(a.X, 0, a.Z)
		local ok, why = cfg.canPlace(pos, spots)
		if not ok then
			return false, why
		end
		p.coins -= def.Cost
		p.kinds[b] = true
		p.did.Place += 1
		if self.phase == "Count" and not next(self.units) then
			self.ends = math.max(self.ends, self.clock + cfg.CountFrom)
		end
		self.units[self.nextUnit] = { id = self.nextUnit, kind = b, level = 1, star = p.load[b], owner = id, spent = def.Cost, pos = pos, cool = 0.2, stun = 0 }
		self.nextUnit += 1
		self.version += 1
		return true, nil
	end
	local u = type(a) == "number" and self.units[a]
	if what == "Unhat" then -- anyone may help
		if not u or not u.hat then
			return false, nil
		end
		self:_unhat(u)
		return true, nil
	end
	if what == "Bow" then -- you bow, he bows back and spills his water. Anyone may, the first one counts
		if not self.boss or self.bowTill <= self.clock then
			return false, nil
		end
		self.bowTill, self.boss.hop, self.boss.bent = 0, nil, self.clock + cfg.Bow.Time
		self.powerAt = math.max(self.powerAt, self.clock + cfg.Bow.Time + 1)
		self:_fx({ t = "spill", who = id })
		return true, nil
	end
	if not u or u.owner ~= id then
		return false, nil
	end
	if what == "Upgrade" then
		local cost = cfg.Units[u.kind].Up[u.level]
		if not cost then
			return false, "Max level!"
		elseif p.coins < cost then
			return false, "Not enough coins!"
		end
		p.coins -= cost
		u.spent += cost
		u.level += 1
		p.did.Up += 1
	elseif what == "Sell" then
		if self.wave == 0 then -- as if it never happened
			p.did.Place -= 1
			p.did.Up -= u.level - 1
		end
		p.coins += math.floor(u.spent * (if self.wave == 0 then 1 else cfg.SellBack)) -- before the first wave you can still change your mind
		self.units[a] = nil
	else
		return false, nil
	end
	self.version += 1
	return true, nil
end

function Sim._unhat(self: any, u: any)
	u.hat = nil
	self.version += 1
	self:_fx({ t = "unhat", id = u.id })
end
function Sim._spawn(self: any, kind: string, dist: number?)
	local cfg = self.cfg
	local def = cfg.Enemies[kind]
	local hp = def.HP * cfg.Tough * (if kind == "Boss" then cfg.BossGrowth ^ ((self.wave - 1) // cfg.Lap) else cfg.HPGrowth ^ (self.wave - 1)) * (1 + cfg.CoopHP * (self:count() - 1))
	local e = { id = self.nextId, kind = kind, k = table.find(cfg.KindOrder, kind), hp = hp, max = hp, dist = dist or 0, slow = 0, slowTill = 0 }
	self.nextId = self.nextId % 65000 + 1
	table.insert(self.enemies, e)
	if kind == "Boss" then
		local met = self.met
		self.met = true
		self.boss, self.bags, self.bows, self.bowTill, self.powerAt = e, 0, 0, 0, self.clock + (cfg.Whistle or cfg.Hop).First
		self.hatAt = self.clock + (if cfg.Throw then cfg.Throw.First else 0)
		self:_fx({ t = "boss", again = met or self.wave > cfg.Lap })
	end
end
function Sim._startWave(self: any)
	self.wave += 1
	self.phase, self.ends = "Wave", 0
	self.queue, self.at = {}, 1
	for _, g in self.cfg.Waves[self.wave] do
		for i = 0, g[2] - 1 do
			table.insert(self.queue, { at = self.clock + g[4] + i * g[3], kind = g[1] })
		end
	end
	table.sort(self.queue, function(a, b)
		return a.at < b.at
	end)
	self:_fx({ t = "wave", n = self.wave })
	if self.cfg.OmenWaves[self.wave] then
		self:_fx({ t = "omen", n = self.wave })
	end
end
function Sim.again(self: any): boolean -- a second chance: the wave that broke the base comes once more. Once in a match
	if self.result ~= "Lose" or self.used then
		return false
	end
	self.used, self.result, self.phase, self.ends = true, "", "Rest", self.clock + self.cfg.RestTime + 2
	self.baseHP, self.wave, self.enemies, self.queue, self.at, self.boss = math.ceil(self.cfg.BaseHP / 2), math.max(0, self.wave - 1), {}, {}, 1, nil
	for _, u in self.units do
		u.stun, u.hat = 0, nil
	end
	self.version += 1
	self:_fx({ t = "again" })
	return true
end
function Sim.fair(self: any, id: number): boolean -- may this run stand in the best list? Not with bought help: a second chance or a sixth kind of unit
	local n = 0
	for _ in self.players[id].kinds do
		n += 1
	end
	return not self.used and n <= self.cfg.Loadout
end
function Sim._finish(self: any, result: string)
	self.result, self.phase, self.ends = result, "Result", 0
	self.enemies, self.boss = {}, nil
end
-- seconds to show before the first wave: 3, 2, 1, else 0
function Sim.countdown(self: any): number
	local n = if self.phase == "Count" and next(self.units) then math.ceil(self.ends - self.clock) else 0
	return if n <= self.cfg.CountFrom then math.max(0, n) else 0
end
function Sim._trick(self: any, kind: string) -- the first time in a match: a hint
	if not self.told[kind] then
		self.told[kind] = true
		self:_fx({ t = "trick", kind = kind })
	end
end
function Sim._safe(self: any, e: any): boolean -- under water, or just getting up
	local hop = self.cfg.Hop
	return e.hp <= 0 or e.lies ~= nil and e.lies > self.clock or e.hop ~= nil and hop.Under == true and self.clock - e.hop >= hop.Crouch
end
function Sim._hit(self: any, e: any, dmg: number, slow: number?)
	e.hp -= dmg * (if e.bent and e.bent > self.clock then self.cfg.Bow.Harm else 1)
	if slow and slow >= (if e.slowTill > self.clock then e.slow else 0) then
		e.slow, e.slowTill = if e.kind == "Boss" then slow * 0.4 else slow, self.clock + 1.6
	end
	local dash = self.cfg.Enemies[e.kind].Dash
	if dash and not e.ran and e.hp > 0 then
		e.ran = true
		if e.slowTill <= self.clock then
			e.dashTill = self.clock + dash.Time
			self:_trick(e.kind)
		end
	end
end
function Sim._fire(self: any, u: any, dt: number)
	u.cool -= dt
	if u.cool > 0 or u.stun > self.clock or u.hat then
		return
	end
	local cfg = self.cfg
	local def = cfg.Units[u.kind]
	local lv, r2 = u.level, def.Range[u.level] ^ 2
	local first = nil
	for _, e in self.enemies do -- the one furthest along
		if not self:_safe(e) and (not first or e.dist > first.dist) and (e.pos.X - u.pos.X) ^ 2 + (e.pos.Z - u.pos.Z) ^ 2 <= r2 then
			first = e
		end
	end
	if not first then
		u.cool = 0.05
		return
	end
	u.cool = def.Rate[lv]
	local dmg = def.Damage[lv] * (1 + cfg.StarPower * (u.star - 1))
	local slow = def.Slow and def.Slow[lv]
	table.insert(self.shots, { u.id, first.id })
	if def.Kind == "one" then
		self:_hit(first, dmg, slow)
	else
		local at, reach = if def.Kind == "around" then u.pos else first.pos, if def.Kind == "around" then r2 else def.Splash ^ 2
		for _, e in self.enemies do
			if (e.pos.X - at.X) ^ 2 + (e.pos.Z - at.Z) ^ 2 <= reach and not self:_safe(e) then
				self:_hit(e, dmg, slow)
			end
		end
	end
end
function Sim.step(self: any, dt: number)
	if self.result ~= "" then
		return
	end
	self.clock += dt
	local cfg = self.cfg
	if self.phase ~= "Wave" then
		if self.clock >= self.ends and (self.wave > 0 or next(self.units)) then -- the first wave waits for the first unit
			self:_startWave()
		end
		return
	end
	while self.queue[self.at] and self.queue[self.at].at <= self.clock do
		self:_spawn(self.queue[self.at].kind)
		self.at += 1
	end
	for _, e in self.enemies do
		local go = cfg.Enemies[e.kind].Speed * (if e.slowTill > self.clock then 1 - e.slow elseif e.dashTill and e.dashTill > self.clock then cfg.Enemies[e.kind].Dash.Speed else 1)
		if e.hop then -- the hut: crouch, then a long jump along the road
			local t, hop = self.clock - e.hop, cfg.Hop
			go = if t < hop.Crouch then 0 else hop.Far / hop.Air
			if t >= hop.Crouch + hop.Air then
				e.hop = nil
			end
		end
		if e.bent and e.bent > self.clock or e.lies and e.lies > self.clock then
			go = 0
		end
		e.dist += go * dt
		e.pos = cfg.pointAt(e.dist)
	end
	self.most = math.max(self.most, #self.enemies)
	local boss = self.boss
	for _, u in self.units do
		if u.hat and (u.hat <= self.clock or not boss) then
			self:_unhat(u)
		end
		self:_fire(u, dt)
	end
	if boss and boss.hp > 0 then
		if cfg.Throw and self.clock >= self.hatAt then
			self.hatAt = self.clock + cfg.Throw.Every
			local best = nil
			for _, u in self.units do
				if not best or u.spent > best.spent or (u.spent == best.spent and u.id < best.id) then
					best = u
				end
			end
			if best then
				best.hat = self.clock + cfg.Throw.Time
				self.version += 1
				self:_fx({ t = "hat", id = best.id })
			end
		end
		if cfg.Hop and self.clock >= self.powerAt then
			self.powerAt = self.clock + cfg.Hop.Every
			if boss.dist + cfg.Hop.Far * 2 < cfg.PathLength then -- never jumps into the base
				boss.hop = self.clock
				self:_fx({ t = "hop" })
			end
		elseif cfg.Whistle and self.clock >= self.powerAt then
			self.powerAt = self.clock + cfg.Whistle.Every
			self:_fx({ t = "whistle" })
			for _, u in self.units do
				if (u.pos - boss.pos).Magnitude <= cfg.Whistle.Range then
					u.stun = self.clock + cfg.Whistle.Stun
				end
			end
		end
		local ask = cfg.Bow and cfg.Bow.At[self.bows + 1]
		if ask and boss.hp <= boss.max * ask and not boss.hop then
			self.bows += 1
			self.bowTill = self.clock + cfg.Bow.Open
			self:_fx({ t = "bow" })
		end
		local share = cfg.Bag.At[self.bags + 1]
		if share and boss.hp <= boss.max * share then
			self.bags += 1
			self:_fx({ t = "bag" })
			for i = 1, cfg.Bag.Count do
				self:_spawn(cfg.Bag.Kind, math.max(0, boss.dist + (3 - i * 1.6) * cfg.Scale))
				local e = self.enemies[#self.enemies]
				e.pos = cfg.pointAt(e.dist)
			end
		end
	end
	local keep, pay, torn, fallen = {}, 0, {}, 0
	for _, e in self.enemies do
		local rise = cfg.Enemies[e.kind].Rise
		if e.hp <= 0 and rise and not e.rose then -- a daruma: down, and up again
			e.rose, e.hp, e.lies = true, e.max * rise, self.clock + 0.9
			self:_fx({ t = "rise", id = e.id })
			self:_trick(e.kind)
			table.insert(keep, e)
		elseif e.hp <= 0 then
			fallen += 1
			pay += cfg.Enemies[e.kind].Coins
			if e.kind == "Boss" then
				self.boss = nil
				self:_fx({ t = "bossdown", d = e.dist })
			elseif cfg.Enemies[e.kind].Burst then
				table.insert(torn, e)
			end
		elseif e.dist >= cfg.PathLength then
			self.baseHP = math.max(0, self.baseHP - cfg.Enemies[e.kind].Leak)
			self:_fx({ t = "leak" })
		else
			table.insert(keep, e)
		end
	end
	self:_did("Kill", fallen)
	self.enemies = keep
	for _, e in torn do -- the big sack bursts: one hops ahead, one stays behind
		local burst = cfg.Enemies[e.kind].Burst
		for i = 1, burst[2] do
			self:_spawn(burst[1], math.clamp(e.dist + (i * 2 - 1 - burst[2]) * 2 * cfg.Scale, 0, cfg.PathLength - 1))
			local q = self.enemies[#self.enemies]
			q.pos = cfg.pointAt(q.dist)
		end
		self:_trick(e.kind)
	end
	if pay > 0 then
		self:_pay(pay)
	end
	if self.baseHP <= 0 then
		self:_finish("Lose")
	elseif #keep == 0 and self.at > #self.queue then
		self:_fx({ t = "clear", n = self.wave })
		self:_did("Wave", 1)
		if self.wave >= #cfg.Waves then
			self:_finish("Win")
		else
			self:_pay(cfg.WaveBonus)
			self.phase, self.ends = "Rest", self.clock + cfg.RestTime
		end
	end
end
-- the share of the time you still have to bow, 0 = nobody asks
function Sim.bowLeft(self: any): number
	return if self.boss and self.cfg.Bow then math.clamp(math.ceil((self.bowTill - self.clock) / self.cfg.Bow.Open * 40) / 40, 0, 1) else 0
end
-- f32 clock, u8 n, n x { u16 id, u8 kind, u16 dist*50, u8 hp, u8 1 = slowed, 2 = running, 3 = lies on the ground, 4 = bows }
function Sim.snapshot(self: any): buffer
	local n = math.min(#self.enemies, 120)
	local b = buffer.create(5 + n * 7)
	buffer.writef32(b, 0, self.clock)
	buffer.writeu8(b, 4, n)
	for i = 1, n do
		local e, o = self.enemies[i], 5 + (i - 1) * 7
		buffer.writeu16(b, o, e.id)
		buffer.writeu8(b, o + 2, e.k)
		buffer.writeu16(b, o + 3, math.clamp(e.dist * 50, 0, 65535))
		buffer.writeu8(b, o + 5, math.clamp(math.ceil(e.hp / e.max * 255), 0, 255))
		buffer.writeu8(b, o + 6, if e.lies and e.lies > self.clock then 3 elseif e.bent and e.bent > self.clock then 4 elseif e.slowTill > self.clock then 1 elseif e.dashTill and e.dashTill > self.clock then 2 else 0)
	end
	return b
end
return Sim
