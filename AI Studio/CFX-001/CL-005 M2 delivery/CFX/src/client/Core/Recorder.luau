--!nonstrict
-- Recorder: everything the end-of-session summary shows (assignment §10).
-- In memory only; nothing leaves the device. Pure logic, no Instances.
-- Groups: "tutorial", "swing", "rigid". Times are kept in whole steps and
-- converted to seconds only in summary().

local FrameStats = require("./FrameStats")

local Recorder = {}
Recorder.__index = Recorder

local GROUPS = { "tutorial", "swing", "rigid" }
Recorder.Groups = GROUPS

local function newGroup()
	return {
		completed = 0,
		abandoned = 0,
		drops = 0,
		refused = 0,
		shifted = 0,
		topples = 0,
		unsafe = 0,
		ticks = 0,
	}
end

function Recorder.new(config)
	local self = setmetatable({
		cfg = config,
		groups = { tutorial = newGroup(), swing = newGroup(), rigid = newGroup() },
		swingSeq = {}, -- one character per Swing-mode drop (not the tutorial): x = shifted, . = not
		doorPicks = { swing = 0, rigid = 0 },
		doorTicks = 0,
		freeTicks = { swing = 0, rigid = 0 },
		ratings = {}, -- [segment] = { mode = "swing"|"rigid", values = { fun, easy, more } }
		finalPick = nil, -- "swing" | "rigid"
		session = {
			code = nil,
			order = nil,
			side = nil,
			endReason = nil,
			lastSegment = nil,
			totalTicks = 0,
		},
		frames = FrameStats.new(config),
	}, Recorder)
	return self
end

function Recorder:setSetup(code, order, side)
	self.session.code, self.session.order, self.session.side = code, order, side
end

function Recorder:onDrop(group: string, shifted: boolean)
	local g = self.groups[group]
	g.drops += 1
	if shifted then
		g.shifted += 1
	end
	if group == "swing" then
		table.insert(self.swingSeq, if shifted then "x" else ".")
	end
end

function Recorder:onRefused(group: string)
	self.groups[group].refused += 1
end

function Recorder:onShipDone(group: string, outcome: string)
	local g = self.groups[group]
	if outcome == "completed" then
		g.completed += 1
	else
		g.abandoned += 1
	end
end

function Recorder:onFail(group: string, kind: string)
	local g = self.groups[group]
	if kind == "topple" then
		g.topples += 1
	else
		g.unsafe += 1
	end
end

-- One play-clock step spent in `group` (not on the door screen).
function Recorder:addTick(group: string)
	self.groups[group].ticks += 1
end

-- One play-clock step spent on a ship in the free-choice segment.
function Recorder:addFreeTick(mode: string)
	self.freeTicks[mode] += 1
end

function Recorder:addDoorTick()
	self.doorTicks += 1
end

function Recorder:onDoorPick(mode: string)
	self.doorPicks[mode] += 1
end

function Recorder:onRating(segment: number, mode: string, q: number, value: number)
	local r = self.ratings[segment]
	if r == nil then
		r = { mode = mode, values = {} }
		self.ratings[segment] = r
	end
	r.values[q] = value
end

function Recorder:onFinalPick(mode: string)
	self.finalPick = mode
end

function Recorder:onSegment(segment: number)
	self.session.lastSegment = segment
end

function Recorder:onSessionEnd(reason: string, totalTicks: number)
	self.session.endReason = reason
	self.session.totalTicks = totalTicks
end

-- Frame hooks (the M3 wiring calls these).
function Recorder:frame(dt: number, isPlay: boolean)
	self.frames:frame(dt, isPlay)
end

function Recorder:memory(mb: number, isPlay: boolean)
	self.frames:memory(mb, isPlay)
end

function Recorder:focusLost(now: number)
	self.frames:focusLost(now)
end

function Recorder:focusGained(now: number)
	self.frames:focusGained(now)
end

-- Number of x in a character list slice.
local function countShifted(seq, first, last)
	local n = 0
	for i = first, last do
		if seq[i] == "x" then
			n += 1
		end
	end
	return n
end

-- The summary as plain data (the panel renders it; tests compare it).
function Recorder:summary()
	local dt = self.cfg.Step
	local out = { session = {}, groups = {}, swingSeq = table.concat(self.swingSeq) }
	local s = self.session
	local fs = self.frames:summary()
	out.session = {
		code = s.code,
		order = s.order,
		side = s.side,
		endReason = s.endReason,
		lastSegment = s.lastSegment,
		totalSeconds = s.totalTicks * dt,
		focusLosses = fs.focusLosses,
		suspendedSeconds = fs.suspendedSeconds,
	}
	for _, name in GROUPS do
		local g = self.groups[name]
		out.groups[name] = {
			completed = g.completed,
			abandoned = g.abandoned,
			drops = g.drops,
			refused = g.refused,
			shifted = g.shifted,
			topples = g.topples,
			unsafe = g.unsafe,
			seconds = g.ticks * dt,
		}
	end
	local n = #self.swingSeq
	if n >= 16 then
		out.first8Shifted = countShifted(self.swingSeq, 1, 8)
		out.last8Shifted = countShifted(self.swingSeq, n - 7, n)
	end
	out.free = {
		doorPicks = { swing = self.doorPicks.swing, rigid = self.doorPicks.rigid },
		seconds = { swing = self.freeTicks.swing * dt, rigid = self.freeTicks.rigid * dt },
		doorSeconds = self.doorTicks * dt,
	}
	out.ratings = {}
	for _, seg in { 1, 2 } do
		local r = self.ratings[seg]
		out.ratings[seg] = {
			mode = if r then r.mode else nil,
			fun = r and r.values[1] or nil,
			easy = r and r.values[2] or nil,
			more = r and r.values[3] or nil,
		}
	end
	out.finalPick = self.finalPick
	out.performance = fs
	return out
end

local function show(v)
	return if v == nil then "-" else tostring(v)
end

local function fmtStats(label, st)
	local bins = {}
	for i, c in st.bins do
		bins[i] = tostring(c)
	end
	return ("%s: frames %d, avg %.1f FPS, 1%%-low %.1f FPS, mem max %.0f MB, p50/p95/p99 %.1f/%.1f/%.1f ms, bins [%s]"):format(
		label,
		st.frames,
		st.avgFps,
		st.lowFps,
		st.memMax or 0,
		st.p50,
		st.p95,
		st.p99,
		table.concat(bins, " ")
	)
end

-- Text lines of the scrolling summary panel.
function Recorder:render(): { string }
	local sm = self:summary()
	local s = sm.session
	local lines = {
		("Tester %s | order %s | Swing door %s | ended: %s | last segment %s"):format(
			show(s.code),
			show(s.order),
			show(s.side),
			show(s.endReason),
			show(s.lastSegment)
		),
		("Total time %.1f s | focus losses %d | suspended %.1f s"):format(s.totalSeconds, s.focusLosses, s.suspendedSeconds),
	}
	for _, name in GROUPS do
		local g = sm.groups[name]
		table.insert(
			lines,
			("%s: ships done %d, abandoned %d | drops %d, refused %d, shifted %d | topples %d, unsafe %d | %.1f s"):format(
				name,
				g.completed,
				g.abandoned,
				g.drops,
				g.refused,
				g.shifted,
				g.topples,
				g.unsafe,
				g.seconds
			)
		)
	end
	table.insert(lines, "Swing drops: " .. (if sm.swingSeq == "" then "-" else sm.swingSeq))
	if sm.first8Shifted ~= nil then
		table.insert(lines, ("first 8 shifted %d | last 8 shifted %d"):format(sm.first8Shifted, sm.last8Shifted))
	end
	local f = sm.free
	table.insert(
		lines,
		("Free choice: picks swing %d / rigid %d | seconds swing %.1f / rigid %.1f | door screens %.1f s"):format(
			f.doorPicks.swing,
			f.doorPicks.rigid,
			f.seconds.swing,
			f.seconds.rigid,
			f.doorSeconds
		)
	)
	for _, seg in { 1, 2 } do
		local r = sm.ratings[seg]
		table.insert(lines, ("Ratings after condition %d (%s): fun %s, crane easy %s, want more %s"):format(seg, show(r.mode), show(r.fun), show(r.easy), show(r.more)))
	end
	table.insert(lines, "Final pick: " .. show(sm.finalPick))
	table.insert(lines, fmtStats("All frames", sm.performance.all))
	table.insert(lines, fmtStats("Play frames", sm.performance.play))
	return lines
end

return Recorder
