--!nonstrict
-- Session: segments, clocks, cutoff and outcomes (assignment §8). Pure logic.
-- All time is counted in whole fixed steps (no float drift). The play clock
-- runs from startSegment() until stopClock(), fail panels included.
-- Outcomes are write-once: setOutcome() on a record that has one does nothing.

local Session = {}
Session.__index = Session

function Session.new(config)
	return setmetatable({
		cfg = config,
		dt = config.Step,
		setup = { code = 1, order = "swingFirst", side = "left" },
		segment = nil, -- 0..3 once started
		running = false, -- the play clock
		clockTicks = 0, -- play clock, steps
		totalTicks = 0, -- since START, steps
		records = {},
		ignoredWrites = 0, -- refused second outcome writes (must not change a record)
	}, Session)
end

local function ticks(self, seconds: number): number
	return math.floor(seconds / self.dt + 0.5)
end
Session.ticks = ticks

function Session:segmentInfo(i: number)
	return self.cfg.Session.Segments[i]
end

-- "swing" | "rigid" for the segment, nil for the free-choice segment.
function Session:modeFor(i: number): string?
	if i == 0 then
		return "swing"
	elseif i == 3 then
		return nil
	end
	local first = if self.setup.order == "swingFirst" then "swing" else "rigid"
	local other = if first == "swing" then "rigid" else "swing"
	return if i == 1 then first else other
end

function Session:startSegment(i: number)
	self.segment = i
	self.clockTicks = 0
	self.running = true
end

function Session:stopClock()
	self.running = false
end

-- One fixed step. The total always runs once the session started; the play clock only while running.
function Session:tick()
	self.totalTicks += 1
	if self.running then
		self.clockTicks += 1
	end
end

function Session:limitTicks(): number
	return ticks(self, self:segmentInfo(self.segment).Limit)
end

function Session:cutoffTicks(): number
	local info = self:segmentInfo(self.segment)
	return ticks(self, info.Limit + info.Grace) -- the tutorial has Grace 0: cutoff at the limit
end

-- NEW_SHIP / CHOICE guard: a new ship may start only before the limit.
function Session:canStartShip(): boolean
	return self.running and self.clockTicks < self:limitTicks()
end

function Session:cutoffDue(): boolean
	return self.running and self.clockTicks >= self:cutoffTicks()
end

function Session:newRecord(group: string, n: number)
	local rec = {
		id = #self.records + 1,
		group = group,
		n = n,
		outcome = nil,
		reason = nil,
		attempts = 1,
		writes = 0,
		drops = {},
	}
	table.insert(self.records, rec)
	return rec
end

-- Write-once (v1.3 C3). Returns true when this call wrote the outcome.
function Session:setOutcome(rec, outcome: string, reason: string?): boolean
	if rec == nil then
		return false
	end
	if rec.outcome ~= nil then
		self.ignoredWrites += 1
		return false
	end
	rec.outcome = outcome
	rec.reason = reason
	rec.writes += 1
	return true
end

-- SESSION_END: every record without an outcome becomes abandoned / sessionEnd.
function Session:finalize()
	for _, rec in self.records do
		if rec.outcome == nil then
			self:setOutcome(rec, "abandoned", "sessionEnd")
		end
	end
end

return Session
