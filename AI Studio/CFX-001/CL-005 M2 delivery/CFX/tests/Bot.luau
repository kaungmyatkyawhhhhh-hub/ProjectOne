--!nonstrict
-- Bot: a scripted player for the Machine (TEST CODE). It only uses the public
-- input() API and reads public fields. Deterministic: no clocks, no random.
-- opts:
--   plan(seg, shipNo, attempt) -> array of columns (0 = aim off the grid: a refused drop), or nil to idle
--   door(choiceNo) -> "left" | "right"
--   answers(seg) -> { [q] = value } (questions left out stay unanswered)
--   final -> "left" | "right"
--   setup = { code, order, side }
--   trolleyAim(seg, shipNo, idx) -> boolean (optional): aim with the trolley instead of the container
--   hook(event, data)  optional: "drop" { col, trolleyCol, accepted, refused } is reported to the test
local Ship = require("../src/client/Core/Ship")

local Bot = {}
Bot.__index = Bot

function Bot.new(m, opts)
	return setmetatable({
		m = m,
		opts = opts,
		rec = nil,
		shipNo = 0,
		attempt = 0,
		idx = 1,
		steered = nil,
		lastState = nil,
		choiceNo = 0,
		answered = {},
	}, Bot)
end

local function planCenter(m, col)
	if col == 0 then
		return m.cfg.Quay.PickupX + 4 -- over the quay: off the grid
	end
	return m.ship.origin.X + m.cfg.Grid.ColumnSpacing * (col - 1)
end

function Bot:act()
	local m, o = self.m, self.opts
	local s = m.state
	local entered = (s ~= self.lastState)
	self.lastState = s
	if s ~= "CARRYING" then
		self.steered = nil -- a new container starts with the trolley sent to the quay
	end
	if s == "MOD_SETUP" then
		local su = o.setup or {}
		m:input("setup", "code", su.code or 1)
		m:input("setup", "order", su.order or "swingFirst")
		m:input("setup", "side", su.side or "left")
		m:input("start")
	elseif s == "CARRYING" then
		if self.seg ~= m.session.segment then
			self.seg = m.session.segment -- ship numbers count per segment
			self.shipNo = 0
			self.rec = nil
		end
		if m.record ~= self.rec then
			self.rec = m.record
			self.shipNo += 1
			self.attempt = m.record.attempts
			self.idx = 1
		elseif m.record.attempts ~= self.attempt then
			self.attempt = m.record.attempts
			self.idx = 1
		end
		local plan = o.plan(m.session.segment, self.shipNo, self.attempt)
		if plan == nil or plan[self.idx] == nil then
			return
		end
		local cx = planCenter(m, plan[self.idx])
		local byTrolley = o.trolleyAim ~= nil and o.trolleyAim(m.session.segment, self.shipNo, self.idx)
		if byTrolley and plan[self.idx] ~= 0 then
			cx += if plan[self.idx] >= 4 then -2.8 else 2.8 -- an impatient tester: the trolley is near the column's edge when the drop is pressed
		end
		if self.steered ~= cx then
			m:input("steer", cx)
			self.steered = cx
		end
		local cf = m.crane:containerCFrame()
		local aimX = if byTrolley then m.crane:state().x else cf.Position.X
		if math.abs(aimX - cx) < 0.4 then
			local origin = m.ship.origin
			local col = Ship.targetColumn(cf.Position.X - origin.X, m.cfg)
			local tcol = Ship.targetColumn(m.crane:state().x - origin.X, m.cfg)
			local ok, went = m:input("drop")
			if o.hook then
				o.hook("drop", { col = col, trolleyCol = tcol, accepted = ok and went, refused = ok and not went })
			end
			self.idx += 1
		end
	elseif s == "FAIL_PANEL" then
		m:input("retry")
	elseif s == "AWAIT_NEXT" then
		m:input("next")
	elseif s == "CHOICE" then
		if entered then
			self.choiceNo += 1
		end
		m:input("door", o.door(self.choiceNo))
	elseif s == "QUESTIONNAIRE" then
		local a = o.answers and o.answers(m.session.segment) or {}
		for q, v in a do
			if not self.answered[m.session.segment .. ":" .. q] then
				self.answered[m.session.segment .. ":" .. q] = true
				m:input("face", q, v)
				return
			end
		end
	elseif s == "FINAL_QUESTION" then
		if o.final then
			m:input("final", o.final)
		end
	end
end

-- Common plans.
Bot.BALANCED = { 2, 4, 3, 3, 2, 4, 3, 3 } -- M stays within -1..0
Bot.TOPPLE = { 5, 5, 5 }
Bot.UNSAFE4 = { 5, 4, 3, 3 } -- M = 3 with 4 placed
Bot.UNSAFE8 = { 5, 4, 3, 3, 3, 3, 2, 4 } -- M = 3 with 8 placed, never |M| >= 5

return Bot
