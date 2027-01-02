--!strict
--[[
	WorkJanitor (server, 1 Jan 2027): cleaning the ground floor of Myanmar Plaza before the inspector comes (numbers:
	shared/WorkData.janitor). A spill: stand in it, the mop is in your hands; walking up and down is quicker. Litter: you pick it up by walking
	over it and throw it into a bin from a distance. Gum: bend down and hit it with the scraper, four times. In the
	middle of it somebody drops his drink: one spill more. Any order you like.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local D = Data.janitor
local Rules = require(Shared:WaitForChild("WorkRules"))

local Janitor = {}

local MID = Vector3.new(34813.7, 0, 27333.2)

function Janitor.bin(i: number): Vector3
	local p = D.Spots[D.Bins[i]]
	local out = Vector3.new(p.X - MID.X, 0, p.Z - MID.Z).Unit
	return p + Vector3.new(-out.Z, 0, out.X) * 7
end

function Janitor.new(w: any, e: any)
	local order = {}
	for i = 1, #D.Spots do
		order[i] = i
	end
	for i = #order, 2, -1 do
		local k = e.roll(1, i)
		order[i], order[k] = order[k], order[i]
	end
	local mess, n = {}, 0
	for _, kind in { "spill", "litter", "gum" } do
		for _ = 1, D.Each[kind] do
			n += 1
			local p = D.Spots[order[n]]
			table.insert(mess, { kind = kind, pos = p + Vector3.new(e.roll(-25, 25) / 10, 0, e.roll(-25, 25) / 10), left = if kind == "spill" then D.Mop elseif kind == "gum" then D.Gum.hits else 1 })
		end
	end
	w.task = { phase = "clean", mess = mess, ends = e.now + D.Time, freshAt = e.now + D.Time * D.Fresh.at, order = order, done = 0, missed = 0, needle = nil }
	w.lastPos = e.pos
end

local function done(w: any, e: any, m: any)
	local t = w.task
	m.left = 0
	t.done += 1
	e.pay(D.Pay.each, "work.janitor." .. m.kind)
	if t.done == #t.mess then
		e.pay(D.Pay.round + D.Pay.left * math.max(0, t.ends - e.now) + (if t.missed == 0 then D.Pay.clean else 0), "work.janitor.done")
		w.task = { phase = "rest", untilAt = e.now + D.Rest }
	end
end

local function nearGum(t: any, pos: Vector3): any
	for i, m in t.mess do
		if m.kind == "gum" and m.left > 0 and Rules.flat(pos, m.pos) < D.Reach then
			return m, i
		end
	end
	return nil
end

local function nearBin(pos: Vector3): Vector3?
	for i = 1, #D.Bins do
		local b = Janitor.bin(i)
		if Rules.flat(pos, b) < D.Throw.far then
			return b
		end
	end
	return nil
end

function Janitor.act(w: any, e: any, what: any, arg: any): any
	local t = w.task
	if what == "gum" and t.phase == "clean" and e.pos then
		local m = nearGum(t, e.pos)
		if not m or e.now < (t.gumAt or 0) then
			return { ok = false }
		end
		t.gumAt = e.now + D.Gum.gap
		m.left -= 1
		if m.left <= 0 then
			done(w, e, m)
		end
		return { ok = true }
	elseif what ~= "tap" or t.phase ~= "clean" or not t.needle or not e.pos then
		return { ok = false }
	end
	local N = t.needle
	local at = Rules.tap(arg, e.now, N.at, Data.Early, Data.Late)
	if not at then
		return { ok = false }
	end
	local good = math.abs(Rules.swing(at - N.at, D.Throw.time) - N.mid) <= D.Throw.half
	t.needle = nil -- (a new one comes with the next step)
	t.needleAt = e.now + 0.35
	local m, bin = t.holding, nearBin(e.pos)
	if not m or not bin then
		return { ok = false }
	end
	t.holding = nil
	if good then
		done(w, e, m)
		return { ok = true }
	end
	t.missed += 1
	m.pos = bin + Vector3.new(e.roll(-30, 30) / 10, 0, e.roll(-30, 30) / 10) -- (beside it: pick it up again)
	m.again = e.now + 0.8
	return { ok = false, wrong = true }
end

function Janitor.step(w: any, e: any): boolean
	local t = w.task
	if t.phase ~= "clean" then
		return false
	end
	if e.now > t.ends then
		w.task = { phase = "rest", untilAt = e.now + D.Rest, lost = true }
		e.send({ kind = "late" })
		return true
	end
	local pos = e.pos
	if not pos or math.abs(pos.Y - D.Spots[1].Y) > 9 then -- (another floor)
		w.lastPos = nil
		return false
	end
	local changed = false
	local went = if w.lastPos then math.min(Rules.flat(pos, w.lastPos), 30 * e.dt) else 0
	w.lastPos = pos
	for _, m in t.mess do
		if m.left > 0 and m ~= t.holding and Rules.flat(pos, m.pos) < D.Reach then
			if m.kind == "spill" then
				m.left -= math.max(went, D.MopStill * e.dt) -- (2 Jan 2027, owner: standing on it cleans as well)
				if m.left <= 0 then
					done(w, e, m)
				end
				changed = true
				if t ~= w.task then
					return true
				end
			elseif m.kind == "litter" and not t.holding and e.now > (m.again or 0) then
				t.holding = m
				changed = true
			end
		end
	end
	-- the needle that fits to where he stands
	if t.freshAt and e.now > t.freshAt then
		t.freshAt = nil
		local p = D.Spots[t.order[#t.mess + 1]]
		if p then
			table.insert(t.mess, { kind = "spill", pos = p, left = D.Mop })
			t.ends += D.Fresh.more
			e.send({ kind = "dropped" })
			changed = true
		end
	end
	local want = if t.holding and nearBin(pos) then "throw" else nil
	local have = t.needle and t.needle.what
	if want ~= have and (want == nil or e.now > (t.needleAt or 0)) then
		t.needle = if want then { what = want, at = e.now + 0.2, mid = 0.25 + e.roll(0, 50) / 100 } else nil
		changed = true
	end
	return changed
end

function Janitor.view(w: any): any
	local t = w.task
	if t.phase ~= "clean" then
		return { phase = t.phase, lost = t.lost }
	end
	local mess, holding = {}, 0
	for i, m in t.mess do
		mess[i] = { kind = m.kind, pos = m.pos, left = math.max(0, math.floor(m.left * 10) / 10) }
		if m == t.holding then
			holding = i
		end
	end
	return { phase = t.phase, mess = mess, holding = holding, ends = t.ends, done = t.done, needle = t.needle }
end

return Janitor
