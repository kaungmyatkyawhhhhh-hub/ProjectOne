--!nonstrict
-- Machine: the ship loop (assignment §7) on top of Session (§8) and Recorder (§10).
-- Pure logic: no Instances, no wait(). One step() = one fixed 1/60 s. All timings
-- come from Config and are counted in whole steps. Input outside its listed state is
-- ignored (§6): input() returns false and changes nothing.
--
-- States: MOD_SETUP NEW_SHIP GRABBING CARRYING DROPPING SETTLE DEPART_CHECK TOPPLE
-- UNSAFE FAIL_PANEL RESET SAIL AWAIT_NEXT CHOICE SEGMENT_END QUESTIONNAIRE TRANSITION
-- FINAL_QUESTION SESSION_END. DEPART_CHECK, RESET and SEGMENT_END take no time: they
-- are entered and left in the same step (visited/transitions still record them).

local Crane = require("./Crane")
local Ship = require("./Ship")
local Drop = require("./Drop")
local Session = require("./Session")
local Recorder = require("./Recorder")

local Machine = {}
Machine.__index = Machine

Machine.States = {
	"MOD_SETUP", "NEW_SHIP", "GRABBING", "CARRYING", "DROPPING", "SETTLE", "DEPART_CHECK", "TOPPLE",
	"UNSAFE", "FAIL_PANEL", "RESET", "SAIL", "AWAIT_NEXT", "CHOICE", "SEGMENT_END", "QUESTIONNAIRE",
	"TRANSITION", "FINAL_QUESTION", "SESSION_END",
}

-- §6 input rules: which input is allowed in which states.
Machine.Allowed = {
	steer = { CARRYING = true },
	drop = { CARRYING = true },
	retry = { FAIL_PANEL = true },
	next = { AWAIT_NEXT = true },
	door = { CHOICE = true },
	face = { QUESTIONNAIRE = true },
	final = { FINAL_QUESTION = true },
	setup = { MOD_SETUP = true },
	start = { MOD_SETUP = true },
	summary = { TRANSITION = true, QUESTIONNAIRE = true, FINAL_QUESTION = true, SESSION_END = true },
	-- endSession: every state (nothing left to end in SESSION_END)
}

function Machine.new(config)
	local self = setmetatable({
		cfg = config,
		dt = config.Step,
		state = "MOD_SETUP",
		t = 0, -- steps spent in the state
		sub = nil, -- GRABBING phase
		subT = 0,
		hoistY = nil,
		session = Session.new(config),
		recorder = Recorder.new(config),
		ship = Ship.new(config),
		crane = Crane.new(config),
		record = nil,
		group = nil,
		mode = nil,
		N = 0,
		placed = 0,
		heights = { 0, 0, 0, 0, 0 },
		shipsDone = 0,
		drop = nil,
		dropCF = nil,
		lockedCol = nil,
		lockedTier = nil,
		trolleyColAtDrop = nil,
		lastLanding = nil,
		lastRefusalStep = nil,
		answered = {},
		summaryOpen = false,
		visited = { MOD_SETUP = true },
		transitions = {},
	}, Machine)
	self.crane:setLength(config.Rope.LEmpty)
	return self
end

function Machine:_ticks(seconds: number): number
	return Session.ticks(self.session, seconds)
end

function Machine:_enter(state: string)
	local prev = self.state
	local key = prev .. ">" .. state
	self.transitions[key] = (self.transitions[key] or 0) + 1
	self.visited[state] = true
	self.state = state
	self.t = 0
	self.sub = nil
	self.summaryOpen = false
	local handler = self["_on" .. state]
	if handler then
		handler(self)
	end
end

function Machine:_setOutcome(rec, outcome: string, reason: string?)
	if rec ~= nil and rec.outcome == nil and self.session:setOutcome(rec, outcome, reason) then
		self.recorder:onShipDone(rec.group, outcome)
	end
end

function Machine:_resetShipState()
	self.ship:reset()
	self.heights = { 0, 0, 0, 0, 0 }
	self.placed = 0
end

function Machine:_startSegment(i: number)
	self.session:startSegment(i)
	self.recorder:onSegment(i)
	self.shipsDone = 0
	local info = self.session:segmentInfo(i)
	if info.Free then
		self.mode = nil
		self:_enter("CHOICE")
	else
		self.mode = self.session:modeFor(i)
		self:_enter("NEW_SHIP")
	end
end

-- Entry actions -------------------------------------------------------------

function Machine:_onNEW_SHIP()
	if not self.session:canStartShip() then
		self:_enter("SEGMENT_END") -- guard: a new ship only before the limit
		return
	end
	local seg = self.session.segment
	local info = self.session:segmentInfo(seg)
	self.group = if seg == 0 then "tutorial" else self.mode
	self.N = info.N
	self.record = self.session:newRecord(self.group, info.N)
	self:_resetShipState()
	self.crane:setSwingEnabled(self.mode == "swing")
	self.crane:setLength(self.cfg.Rope.LEmpty)
end

function Machine:_onGRABBING()
	self.sub = "travel"
	self.subT = 0
	self.hoistY = self.cfg.Gantry.TrolleyPivotY - self.cfg.Rope.LEmpty
	self.crane:setTarget(self.cfg.Quay.PickupX)
end

function Machine:_onDROPPING()
	self.crane:setLength(self.cfg.Rope.LEmpty) -- detach
end

function Machine:_onSETTLE()
	local col, tier = self.lockedCol, self.lockedTier
	local M = self.ship:addLanding(col)
	self.heights[col] += 1
	self.placed += 1
	local shifted = (col ~= self.trolleyColAtDrop)
	self.recorder:onDrop(self.group, shifted)
	table.insert(self.record.drops, { col = col, tier = tier, shifted = shifted, M = M })
	self.lastLanding = { col = col, tier = tier, M = M, shifted = shifted, cf = self.dropCF, slot = self.ship:slotCF(col, tier) }
	self.drop = nil
end

function Machine:_onDEPART_CHECK()
	if math.abs(self.ship.M) >= self.cfg.Ship.UnsafeM then
		self:_enter("UNSAFE")
	else
		self:_enter("SAIL")
	end
end

function Machine:_onTOPPLE()
	self.ship:topple()
	self.recorder:onFail(self.group, "topple")
end

function Machine:_onUNSAFE()
	self.ship:rockUnsafe()
	self.recorder:onFail(self.group, "unsafe")
end

function Machine:_onRESET()
	self.crane = Crane.new(self.cfg)
	self.crane:setSwingEnabled(self.mode == "swing")
	self.crane:setLength(self.cfg.Rope.LEmpty)
	self:_resetShipState()
	self.record.attempts += 1
	self:_enter("GRABBING")
end

function Machine:_onSAIL()
	self:_setOutcome(self.record, "completed", nil) -- on entry, before the animation
	self.shipsDone += 1
end

function Machine:_onCHOICE()
	if not self.session:canStartShip() then
		self:_enter("SEGMENT_END")
	end
end

function Machine:_onSEGMENT_END()
	self.session:stopClock()
	self.drop = nil
	local seg = self.session.segment
	if seg == 0 then
		self:_enter("TRANSITION")
	elseif seg == 3 then
		self:_enter("FINAL_QUESTION")
	else
		self.answered = {}
		self:_enter("QUESTIONNAIRE")
	end
end

function Machine:_onSESSION_END()
	self.drop = nil
	self.session:stopClock()
	for _, rec in self.session.records do
		self:_setOutcome(rec, "abandoned", "sessionEnd")
	end
	self.recorder:onSessionEnd(self.endReason or "completed", self.session.totalTicks)
end

function Machine:_endSession(reason: string)
	self.endReason = reason
	self:_enter("SESSION_END")
end

-- Cutoff: running animation stops, the current ship is abandoned (write-once keeps
-- a completed ship completed) and the session goes to SEGMENT_END.
function Machine:_cutoff()
	self.drop = nil
	self:_setOutcome(self.record, "abandoned", "cutoff")
	self:_enter("SEGMENT_END")
end

-- Fixed step ------------------------------------------------------------------

function Machine:step()
	local state = self.state
	if state == "MOD_SETUP" or state == "SESSION_END" then
		return
	end
	local session = self.session
	session:tick()
	if session.running then
		if state == "CHOICE" then
			self.recorder:addDoorTick()
		elseif self.group then
			self.recorder:addTick(self.group)
			if session.segment == 3 then
				self.recorder:addFreeTick(self.group)
			end
		end
	end
	self.crane:step()
	self.ship:step()
	if session:cutoffDue() then
		self:_cutoff()
		return
	end
	self.t += 1
	local fn = self["_step" .. state]
	if fn then
		fn(self)
	end
end

function Machine:_stepNEW_SHIP()
	if self.t >= self:_ticks(self.cfg.Machine.ShipInSeconds) then
		self:_enter("GRABBING")
	end
end

function Machine:_stepGRABBING()
	local crane, h, cfg = self.crane, self.cfg.Hoist, self.cfg
	if self.sub == "travel" then
		local st = crane:state()
		if st.x == cfg.Quay.PickupX and st.v == 0 then
			crane:easeToRest()
			self.sub = "ease"
		end
	elseif self.sub == "ease" then
		if not crane:state().easing then
			self.sub = "down"
			self.subT = 0
		end
	elseif self.sub == "down" then
		self.subT += 1
		local n = self:_ticks(h.DownSeconds)
		local y0 = cfg.Gantry.TrolleyPivotY - cfg.Rope.LEmpty
		self.hoistY = y0 + (h.DownCentreY - y0) * (self.subT / n)
		if self.subT >= n then
			crane:setLength(cfg.Rope.LLoaded) -- attach
			self.sub = "up"
			self.subT = 0
		end
	elseif self.sub == "up" then
		self.subT += 1
		local n = self:_ticks(h.UpSeconds)
		self.hoistY = h.DownCentreY + (h.UpCentreY - h.DownCentreY) * (self.subT / n)
		if self.subT >= n then
			self.hoistY = h.UpCentreY
			self:_enter("CARRYING")
		end
	end
end

function Machine:_stepDROPPING()
	local cf, done = self.drop:step()
	self.dropCF = cf
	if done then
		self:_enter("SETTLE")
	end
end

function Machine:_stepSETTLE()
	if self.t < self:_ticks(self.cfg.Machine.SettleSeconds) then
		return
	end
	if math.abs(self.ship.M) >= self.cfg.Ship.ToppleM then
		self:_enter("TOPPLE")
	elseif self.placed >= self.N then
		self:_enter("DEPART_CHECK")
	else
		self:_enter("GRABBING")
	end
end

function Machine:_stepTOPPLE()
	if self.t >= self:_ticks(self.cfg.Machine.ToppleToPanelSeconds) then
		self:_enter("FAIL_PANEL")
	end
end

function Machine:_stepUNSAFE()
	if self.t >= self:_ticks(self.cfg.Machine.UnsafeToPanelSeconds) then
		self:_enter("FAIL_PANEL")
	end
end

function Machine:_stepSAIL()
	if self.t < self:_ticks(self.cfg.Machine.SailSeconds) then
		return
	end
	if self.session.segment == 0 and self.shipsDone >= self.cfg.Machine.TutorialShips then
		self:_enter("SEGMENT_END")
	else
		self:_enter("AWAIT_NEXT")
	end
end

function Machine:_stepQUESTIONNAIRE()
	if self.t >= self:_ticks(self.cfg.Session.QuestionnaireSeconds) then
		self:_enter("TRANSITION") -- unanswered questions stay missing
	end
end

function Machine:_stepTRANSITION()
	if self.t >= self:_ticks(self.cfg.Session.TransitionSeconds) then
		self:_startSegment(self.session.segment + 1)
	end
end

function Machine:_stepFINAL_QUESTION()
	if self.t >= self:_ticks(self.cfg.Session.FinalSeconds) then
		self:_endSession("completed")
	end
end

-- Input -----------------------------------------------------------------------

local function modeOfSide(self, side: string): string?
	if side ~= "left" and side ~= "right" then
		return nil
	end
	return if side == self.session.setup.side then "swing" else "rigid"
end

-- kind: steer(x) drop() retry() next() door(side) face(q, value) final(side)
--       setup(field, value) start() endSession() summary()
-- Returns true when the input was accepted. A refused DROP is accepted input
-- (it returns true, false: the second value says the drop itself was refused).
function Machine:input(kind: string, a, b)
	local allowed = Machine.Allowed[kind]
	if allowed ~= nil and not allowed[self.state] then
		return false
	end
	local cfg = self.cfg
	if kind == "steer" then
		if type(a) ~= "number" then
			return false
		end
		self.crane:setTarget(a)
		return true
	elseif kind == "drop" then
		local cf = self.crane:containerCFrame()
		local origin = self.ship.origin
		local col = Ship.targetColumn(cf.Position.X - origin.X, cfg)
		if col == nil or self.heights[col] >= cfg.Grid.Tiers then
			self.recorder:onRefused(self.group)
			self.lastRefusalStep = self.session.totalTicks
			return true, false
		end
		self.lockedCol, self.lockedTier = col, self.heights[col] + 1
		self.trolleyColAtDrop = Ship.targetColumn(self.crane:state().x - origin.X, cfg)
		self.drop = Drop.new(cf, col, self.lockedTier, self.ship)
		self.dropCF = cf
		self:_enter("DROPPING")
		return true, true
	elseif kind == "retry" then
		self:_enter("RESET")
		return true
	elseif kind == "next" then
		if self.session:segmentInfo(self.session.segment).Free then
			self:_enter("CHOICE")
		else
			self:_enter("NEW_SHIP")
		end
		return true
	elseif kind == "door" then
		local mode = modeOfSide(self, a)
		if mode == nil then
			return false
		end
		self.recorder:onDoorPick(mode)
		self.mode = mode
		self:_enter("NEW_SHIP")
		return true
	elseif kind == "face" then
		if type(a) ~= "number" or a < 1 or a > cfg.Session.Questions or a ~= math.floor(a) then
			return false
		end
		if type(b) ~= "number" or b < 1 or b > 5 or b ~= math.floor(b) then
			return false
		end
		local seg = self.session.segment
		self.recorder:onRating(seg, self.session:modeFor(seg), a, b)
		self.answered[a] = true
		local all = true
		for q = 1, cfg.Session.Questions do
			all = all and self.answered[q] == true
		end
		if all then
			self:_enter("TRANSITION")
		end
		return true
	elseif kind == "final" then
		local mode = modeOfSide(self, a)
		if mode == nil then
			return false
		end
		self.recorder:onFinalPick(mode)
		self:_endSession("completed")
		return true
	elseif kind == "setup" then
		local s = self.session.setup
		if a == "code" and type(b) == "number" and b >= cfg.Session.CodeMin and b <= cfg.Session.CodeMax and b == math.floor(b) then
			s.code = b
		elseif a == "order" and (b == "swingFirst" or b == "rigidFirst") then
			s.order = b
		elseif a == "side" and (b == "left" or b == "right") then
			s.side = b
		else
			return false
		end
		return true
	elseif kind == "start" then
		local s = self.session.setup
		self.recorder:setSetup(s.code, s.order, s.side)
		self:_startSegment(0)
		return true
	elseif kind == "endSession" then
		if self.state == "SESSION_END" then
			return false
		end
		self:_setOutcome(self.record, "abandoned", "moderatorEnd")
		self:_endSession("moderatorEnd")
		return true
	elseif kind == "summary" then
		self.summaryOpen = not self.summaryOpen
		return true
	end
	return false
end

-- App close, injected in any state: the session ends, every ship without an
-- outcome gets abandoned / sessionEnd.
function Machine:appClose()
	if self.state ~= "SESSION_END" then
		self:_endSession("appClose")
	end
end

-- Views -----------------------------------------------------------------------

function Machine:isPlay(): boolean
	return self.session.running
end

function Machine:snapshot()
	local s = self.state
	return {
		state = s,
		sub = self.sub,
		segment = self.session.segment,
		mode = self.mode,
		group = self.group,
		running = self.session.running,
		clockSeconds = self.session.clockTicks * self.dt,
		totalSeconds = self.session.totalTicks * self.dt,
		M = self.ship.M,
		placed = self.placed,
		N = self.N,
		heights = table.clone(self.heights),
		attempts = self.record and self.record.attempts or nil,
		hoistY = self.hoistY,
		dropVisible = s == "CARRYING", -- DROP is enabled only in CARRYING
		nextIconVisible = s == "AWAIT_NEXT",
		retryVisible = s == "FAIL_PANEL",
		summaryOpen = self.summaryOpen,
	}
end

-- A string that changes when anything an input could change changes.
function Machine:fingerprint(): string
	local r = self.recorder
	local g = r.groups
	local parts = {
		self.state,
		tostring(self.sub),
		table.concat(self.heights, ","),
		tostring(self.ship.M),
		tostring(#self.session.records),
		tostring(self.record and self.record.outcome),
		tostring(self.record and self.record.attempts),
		tostring(self.crane.target),
		tostring(self.mode),
		tostring(self.summaryOpen),
		tostring(self.endReason),
		tostring(r.finalPick),
		tostring(self.session.setup.code) .. self.session.setup.order .. self.session.setup.side,
		tostring(self.session.segment),
	}
	for _, name in Recorder.Groups do
		local x = g[name]
		table.insert(parts, ("%d.%d.%d.%d.%d.%d.%d"):format(x.completed, x.abandoned, x.drops, x.refused, x.shifted, x.topples, x.unsafe))
	end
	for seg = 1, 2 do
		local rt = r.ratings[seg]
		if rt then
			table.insert(parts, table.concat(rt.values, "."))
		end
	end
	table.insert(parts, tostring(r.doorPicks.swing) .. tostring(r.doorPicks.rigid))
	return table.concat(parts, "|")
end

return Machine
