--!strict
--[[
	WorkCafe (server, 1 Jan 2027): the cafe under the LED ring of The Central (numbers: shared/WorkData.cafe). One guest after
	the other: put the order into the glass in the right order, pour to the line, carry it to the lit table. A wrong one empties
	the glass. Glasses in a row without a slip: the tip grows and the pour gets quicker. server/Work.lua calls it.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local D = Data.cafe
local Rules = require(Shared:WaitForChild("WorkRules"))

local Cafe = {}

function Cafe.new(w: any, e: any)
	local drink, tbl
	repeat
		drink = e.roll(1, #D.Menu)
	until drink ~= w.lastDrink
	repeat
		tbl = e.roll(1, #D.Tables)
	until tbl ~= w.lastTable
	w.lastDrink, w.lastTable = drink, tbl
	w.row = w.row or 0
	w.task = { phase = "make", drink = drink, table = tbl, done = 0, t0 = e.now, slips = 0, guest = e.roll(1, 1000000) }
end

local function atCounter(e: any): boolean
	return e.pos ~= nil and Rules.flat(e.pos, D.Work) < D.Reach
end

local function pourTime(row: number): number
	return math.max(D.Pour.least, D.Pour.time - D.Pour.faster * math.min(row, 6))
end
Cafe.pourTime = pourTime

local function newPour(w: any, e: any)
	local t = w.task
	t.phase, t.pourAt, t.line, t.pourTime = "pour", e.now + D.Pour.gap, 0.6 + e.roll(0, 24) / 100, pourTime(w.row)
end

function Cafe.act(w: any, e: any, what: any, arg: any): any
	local t = w.task
	if what == "put" and t.phase == "make" then
		if not atCounter(e) then
			return { ok = false, say = "work.cafe.back" }
		end
		local need = D.Menu[t.drink].parts
		if need[t.done + 1] ~= arg then
			t.done, t.slips, w.row = 0, t.slips + 1, 0
			return { ok = false, wrong = true }
		end
		t.done += 1
		if t.done == #need then
			newPour(w, e)
		end
		return { ok = true }
	elseif what == "tap" and t.phase == "pour" then
		local at = Rules.tap(arg, e.now, t.pourAt, Data.Early, Data.Late)
		if not at or not atCounter(e) then
			return { ok = false }
		end
		local off = math.abs(Rules.fill(at - t.pourAt, t.pourTime) - t.line)
		if off > D.Pour.good then
			t.slips, w.row = t.slips + 1, 0
			newPour(w, e)
			return { ok = false, wrong = true }
		end
		t.best = off <= D.Pour.best
		t.phase, t.carryAt = "carry", e.now
		return { ok = true, best = t.best }
	end
	return { ok = false }
end

function Cafe.step(w: any, e: any): boolean
	local t = w.task
	if t.phase == "pour" and e.now > t.pourAt + t.pourTime + Data.Late then -- (it ran over)
		t.slips, w.row = t.slips + 1, 0
		newPour(w, e)
		e.send({ kind = "over" })
		return true
	elseif t.phase == "carry" and e.pos and Rules.flat(e.pos, D.Tables[t.table]) < D.Serve then
		local P, parts = D.Pay, #D.Menu[t.drink].parts
		local far = Rules.flat(D.Work, D.Tables[t.table])
		if e.now - t.carryAt < math.max(0, far - D.Serve) / 60 then
			return false -- (quicker than legs)
		end
		local tip = P.tip * Rules.quick(e.now - t.t0, 5 + parts * 1.5 + far / 16)
		if t.slips == 0 then
			w.row += 1
		end
		local sum = P.base + P.part * parts + (if t.best then P.best else 0) + tip + P.far * far
		e.pay(sum * (1 + P.row * math.min(math.max(w.row - 1, 0), P.rowMost)), "work.cafe.done")
		w.task = { phase = "rest", untilAt = e.now + D.Rest }
		return true
	end
	return false
end

-- what his own game may know (the whole order: it is on the ticket)
function Cafe.view(w: any): any
	local t = w.task
	return { phase = t.phase, drink = t.drink, table = t.table, done = t.done, pourAt = t.pourAt, pourTime = t.pourTime, line = t.line, row = w.row, guest = t.guest }
end

return Cafe
