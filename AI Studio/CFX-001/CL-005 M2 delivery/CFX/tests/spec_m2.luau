--!nonstrict
-- M2 tests: FrameStats, Session, Recorder, Machine and AT 1, 4-6, 9/18 (Machine path),
-- 10, 29 (Machine path), 30, 33, 34, 35a-b, 38, 39. Everything runs in Lune.
local fs = require("@lune/fs")

local T = require("./TestKit")
local Bot = require("./Bot")
local Config = require("../src/shared/Config")
local Machine = require("../src/client/Core/Machine")
local Session = require("../src/client/Core/Session")
local Recorder = require("../src/client/Core/Recorder")
local FrameStats = require("../src/client/Core/FrameStats")
local Ship = require("../src/client/Core/Ship")

local DT = Config.Step
local function ticks(seconds: number): number
	return math.floor(seconds / DT + 0.5)
end

-- Transitions seen by any test (AT33 coverage).
local COVER = {}
local function cover(m)
	for k, n in m.transitions do
		COVER[k] = (COVER[k] or 0) + n
	end
end

local function newMachine()
	return Machine.new(Config.copy())
end

local function stepN(m, n: number)
	for _ = 1, n do
		m:step()
	end
end

-- Bot plans -------------------------------------------------------------------

local function planner(goal: string, completeTutorial: boolean)
	return function(seg, shipNo, attempt)
		if seg == 0 then
			if goal == "TOPPLE" or goal == "FAIL_PANEL" then
				return if attempt == 1 then Bot.TOPPLE else Bot.BALANCED
			elseif goal == "UNSAFE" then
				return if attempt == 1 then Bot.UNSAFE4 else Bot.BALANCED
			elseif goal == "DROPPING" or goal == "SETTLE" or goal == "SAIL" or completeTutorial then
				return Bot.BALANCED
			end
			return nil
		end
		if goal == "AWAIT_NEXT" or goal == "SAIL" then
			return Bot.BALANCED
		elseif goal == "TOPPLE" or goal == "FAIL_PANEL" then
			return if attempt == 1 then Bot.TOPPLE else Bot.BALANCED
		elseif goal == "UNSAFE" then
			return if attempt == 1 then Bot.UNSAFE8 else Bot.BALANCED
		elseif completeTutorial and (goal == "DROPPING" or goal == "SETTLE" or goal == "CARRYING" or goal == "GRABBING") then
			return Bot.BALANCED
		end
		return nil
	end
end

-- Replays the bot from a fresh machine until `goal` is reached in a segment >= minSeg.
local function replay(goal: string, minSeg: number, completeTutorial: boolean?, setup)
	local m = newMachine()
	local bot = Bot.new(m, {
		plan = planner(goal, completeTutorial or false),
		door = function(n)
			return if n % 2 == 1 then "left" else "right"
		end,
		answers = function()
			return {}
		end,
		setup = setup or { code = 3, order = "swingFirst", side = "left" },
	})
	for _ = 1, 140000 do
		if m.state == goal and (m.session.segment or 0) >= minSeg then
			return m, bot
		end
		bot:act()
		m:step()
	end
	error(("never reached %s in segment >= %d (stopped in %s)"):format(goal, minSeg, m.state))
end

return function()
	----------------------------------------------------------------- FrameStats (AT35a-b)
	T.case("AT35a", "formulas on a known frame list: 99 x 20 ms + 1 x 100 ms", "avg 48.1 FPS, 1%-low 10.0 FPS", function()
		local list = {}
		for i = 1, 99 do
			list[i] = 20
		end
		list[100] = 100
		local st = FrameStats.compute(list, Config)
		T.eq(st.frames, 100, "frames")
		T.near(st.avgFps, 48.08, 0.05, "average FPS")
		T.near(st.lowFps, 10.0, 1e-9, "1%-low FPS")
		return ("avg %.2f, 1%%-low %.2f"):format(st.avgFps, st.lowFps)
	end)

	T.case("AT35a", "1%-low is the MEAN of the slowest ceil(1%) frames, not the slowest frame", "n = 250: ceil(2.5) = 3 frames", function()
		local list = {}
		for i = 1, 247 do
			list[i] = 20
		end
		list[248], list[249], list[250] = 60, 90, 150
		local st = FrameStats.compute(list, Config)
		T.near(st.lowFps, 1000 / ((60 + 90 + 150) / 3), 1e-9, "1%-low")
		T.truthy(math.abs(st.lowFps - 1000 / 150) > 1, "must differ from the slowest-frame value")
		return ("1%%-low %.3f (slowest-frame value would be %.3f)"):format(st.lowFps, 1000 / 150)
	end)

	T.case("AT35a", "the same list through the live path: warm-up frames are not measured", "10 s warm-up, then 100 frames measured", function()
		local f = FrameStats.new(Config)
		for _ = 1, 500 do
			f:frame(0.02, true) -- 10 s of warm-up
		end
		T.eq(f:summary().all.frames, 0, "frames during warm-up")
		for _ = 1, 99 do
			f:frame(0.02, true)
		end
		f:frame(0.1, true)
		local s = f:summary()
		T.eq(s.all.frames, 100, "measured frames")
		T.near(s.all.avgFps, 48.08, 0.05, "avg")
		T.near(s.all.lowFps, 10, 1e-9, "low")
		return "100 measured frames after the 10 s warm-up"
	end)

	T.case("AT35b", "a 300 ms stall with no focus loss is counted", "frame kept, in avg/1%-low/slowest bin, nothing suspended", function()
		local f = FrameStats.new(Config)
		for _ = 1, 500 do
			f:frame(0.02, false)
		end
		for _ = 1, 99 do
			f:frame(0.02, true)
		end
		f:frame(0.3, true)
		local s = f:summary()
		T.eq(s.all.frames, 100, "frames")
		T.near(s.all.lowFps, 1000 / 300, 1e-9, "1%-low = the stall")
		T.eq(s.all.bins[8], 1, "the stall is in the slowest bin")
		T.near(s.all.p99, 20, 1e-9, "p99 of 100 frames is the 99th value")
		T.eq(s.suspendedSeconds, 0, "suspended")
		T.eq(s.focusLosses, 0, "focus losses")
		T.eq(s.play.frames, 100, "play group")
		return "stall counted; suspended 0 s, focus losses 0"
	end)

	T.case("AT35", "focus loss: frames between release and regain are excluded and counted as suspended", "suspended = 5 s, 1 focus loss", function()
		local f = FrameStats.new(Config)
		for _ = 1, 600 do
			f:frame(0.02, true) -- past warm-up (12 s)
		end
		f:focusLost(100)
		f:frame(0.02, true) -- delivered while unfocused: excluded
		f:frame(0.02, true)
		f:focusGained(105)
		f:frame(5.02, true) -- the frame that spans the gap: excluded
		f:frame(0.02, true)
		local s = f:summary()
		T.near(s.suspendedSeconds, 5, 1e-9, "suspended seconds")
		T.eq(s.focusLosses, 1, "focus losses")
		T.eq(s.all.frames, 101, "frames: 100 before the loss + 1 after the regain")
		T.truthy(s.all.p99 < 100, "the spanning frame is not in the statistics")
		return "(the phone half, AT35c, is NOT RUN)"
	end)

	T.case("AT35", "percentiles are nearest-rank; the 8 bins hold every measured frame", "p50/p95/p99 and bin counts", function()
		local list = {}
		for i = 1, 100 do
			list[i] = i -- 1..100 ms
		end
		local st = FrameStats.compute(list, Config)
		T.eq(st.p50, 50, "p50")
		T.eq(st.p95, 95, "p95")
		T.eq(st.p99, 99, "p99")
		T.eq(#st.bins, 8, "bin count")
		local sum = 0
		for _, c in st.bins do
			sum += c
		end
		T.eq(sum, 100, "bins sum")
		-- edges 16.7 25 33.4 50 66.7 100 200: values 1..16 | 17..24 | 25..33 | 34..49 | 50..66 | 67..99 | 100 | none
		T.eq(st.bins[1], 16, "bin 1")
		T.eq(st.bins[2], 8, "bin 2")
		T.eq(st.bins[7], 1, "bin 7")
		T.eq(st.bins[8], 0, "bin 8")
		return "p50/p95/p99 = 50/95/99; bins 16 8 9 16 17 33 1 0"
	end)

	T.case("AT35", "memory max is kept per group and ignored during warm-up", "all vs play", function()
		local f = FrameStats.new(Config)
		f:memory(900, true) -- warm-up: ignored
		for _ = 1, 600 do
			f:frame(0.02, false)
		end
		f:memory(300, false)
		f:memory(250, true)
		local s = f:summary()
		T.eq(s.all.memMax, 300, "all")
		T.eq(s.play.memMax, 250, "play")
		return "all 300 MB, play 250 MB"
	end)

	----------------------------------------------------------------- Session
	T.case("unit", "Session: segment table, modes from the setup order, clocks in whole steps", "limits 120/300/300/240, graces 0/60/60/60", function()
		local s = Session.new(Config)
		T.eq(s:modeFor(0), "swing", "tutorial")
		T.eq(s:modeFor(1), "swing", "condition 1, swing first")
		T.eq(s:modeFor(2), "rigid", "condition 2")
		T.eq(s:modeFor(3), nil, "free choice")
		s.setup.order = "rigidFirst"
		T.eq(s:modeFor(1), "rigid", "condition 1, rigid first")
		T.eq(s:modeFor(2), "swing", "condition 2")
		s:startSegment(0)
		T.eq(s:limitTicks(), 7200, "tutorial limit")
		T.eq(s:cutoffTicks(), 7200, "tutorial cutoff = limit")
		s:startSegment(1)
		T.eq(s:limitTicks(), 18000, "condition limit")
		T.eq(s:cutoffTicks(), 21600, "condition cutoff = limit + grace")
		s:startSegment(3)
		T.eq(s:limitTicks(), 14400, "free limit")
		T.eq(s:cutoffTicks(), 18000, "free cutoff")
		return "ok"
	end)

	T.case("unit", "Session: setOutcome is write-once; finalize gives every open record abandoned/sessionEnd", "one write per record", function()
		local s = Session.new(Config)
		local a, b, c = s:newRecord("swing", 8), s:newRecord("swing", 8), s:newRecord("rigid", 8)
		T.eq(s:setOutcome(a, "completed"), true, "first write")
		T.eq(s:setOutcome(a, "abandoned", "cutoff"), false, "second write refused")
		T.eq(a.outcome, "completed", "completed stays")
		T.eq(a.writes, 1, "writes")
		T.eq(s.ignoredWrites, 1, "the refused write is counted, not applied")
		s:setOutcome(b, "abandoned", "cutoff")
		s:finalize()
		T.eq(b.reason, "cutoff", "cutoff reason kept")
		T.eq(c.outcome, "abandoned", "open record")
		T.eq(c.reason, "sessionEnd", "open record reason")
		for _, r in { a, b, c } do
			T.eq(r.writes, 1, "writes of " .. r.id)
		end
		return "completed kept; cutoff kept; open -> sessionEnd; 1 write each"
	end)

	----------------------------------------------------------------- Machine timings
	T.case("AT10/unit", "Machine: setup fields, START and the first ship", "MOD_SETUP -> NEW_SHIP, tutorial N = 4, Swing", function()
		local m = newMachine()
		T.eq(m.state, "MOD_SETUP", "initial state")
		T.eq(m:input("setup", "code", 13), false, "code 13 is out of range")
		T.eq(m:input("setup", "code", 7), true, "code 7")
		T.eq(m:input("setup", "order", "rigidFirst"), true, "order")
		T.eq(m:input("setup", "side", "right"), true, "side")
		T.eq(m:input("setup", "side", "up"), false, "bad side")
		stepN(m, 100)
		T.eq(m.state, "MOD_SETUP", "no time passes in MOD_SETUP")
		T.eq(m.session.totalTicks, 0, "clock not started")
		T.eq(m:input("start"), true, "start")
		T.eq(m.state, "NEW_SHIP", "after START")
		T.eq(m.N, 4, "tutorial N")
		T.eq(m.group, "tutorial", "group")
		T.eq(m.session.segment, 0, "segment")
		T.eq(m.session.records[1].n, 4, "record n")
		T.eq(m.recorder.session.code, 7, "recorded code")
		return "ok"
	end)

	T.case("unit", "Machine timings: ship in 2.0 s, grab = ease 0.2 + down 0.6 + up 0.4, settle 0.15 s", "exact step counts", function()
		local m = newMachine()
		m:input("start")
		local at = {}
		local last = m.state
		local n = 0
		while m.state ~= "CARRYING" and n < 2000 do
			m:step()
			n += 1
			if m.state ~= last then
				at[m.state] = n
				last = m.state
			end
		end
		T.eq(at.GRABBING, 120, "NEW_SHIP lasts 2.0 s")
		-- the trolley is already at the quay: travel ends on the first step, then the 12-step ease, 36 down, 24 up
		T.eq(at.CARRYING - at.GRABBING, 1 + 12 + 36 + 24, "GRABBING steps")
		T.eq(m.hoistY, Config.Hoist.UpCentreY, "container centre y after the hoist")
		T.eq(m.crane:state().L, Config.Rope.LLoaded, "attached: L = 11")
		T.eq(m.crane:state().theta, 0, "theta = 0 after the ease")
		return ("NEW_SHIP %d steps, GRABBING %d steps"):format(at.GRABBING, at.CARRYING - at.GRABBING)
	end)

	T.case("unit", "Machine: hoist goes down to y 8 then up to y 29 linearly; the length is 8.7 until attach", "hoistY samples", function()
		local m = newMachine()
		m:input("start")
		local minY, sawEmpty, sawLoadedLate = 1e9, false, false
		local prev = nil
		while m.state ~= "CARRYING" do
			m:step()
			if m.sub == "down" or m.sub == "up" then
				minY = math.min(minY, m.hoistY)
				local L = m.crane:state().L
				if m.sub == "down" then
					sawEmpty = sawEmpty or L == Config.Rope.LEmpty
				else
					sawLoadedLate = sawLoadedLate or L == Config.Rope.LLoaded
				end
				if prev ~= nil and m.sub == "down" then
					T.truthy(m.hoistY < prev, "descending")
				end
				prev = m.hoistY
			end
		end
		T.near(minY, Config.Hoist.DownCentreY, 1e-9, "lowest point")
		T.truthy(sawEmpty and sawLoadedLate, "L = 8.7 going down, 11 going up")
		return "min y = 8; L 8.7 down, 11 up"
	end)

	----------------------------------------------------------------- AT4, AT5, AT6, AT10
	local function dropInto(m, bot, col)
		-- helper for hand-driven tests: steer to the column centre, drop when the container is over it
		local cx = m.ship.origin.X + Config.Grid.ColumnSpacing * (col - 1)
		local n = 0
		while m.state ~= "CARRYING" and n < 3000 do
			m:step()
			n += 1
		end
		m:input("steer", cx)
		for _ = 1, 3000 do
			if math.abs(m.crane:containerCFrame().Position.X - cx) < 0.4 then
				return m:input("drop")
			end
			m:step()
		end
		error("could not reach column " .. col)
	end
	local function settle(m)
		local n = 0
		while m.state == "DROPPING" or (m.state == "SETTLE" and n < 5) do
			m:step()
			n += 1
		end
	end
	local function toSegment1()
		local m = newMachine()
		m:input("setup", "order", "swingFirst")
		m:input("start")
		-- tutorial: four balanced containers
		local bot = Bot.new(m, { plan = function(seg) return if seg == 0 then Bot.BALANCED else nil end, door = function() return "left" end })
		for _ = 1, 20000 do
			if m.session.segment == 1 and m.state == "CARRYING" then
				return m
			end
			bot:act()
			m:step()
		end
		error("never reached CARRYING in segment 1 (state " .. m.state .. ")")
	end

	T.case("AT4", "a full column is refused: the container stays hooked, no state change", "refused, still CARRYING, M unchanged", function()
		local m = toSegment1()
		T.eq(m.N, 8, "condition ships have N = 8")
		-- fill column 3 (weight 0): four tiers
		for tier = 1, 4 do
			local ok, went = dropInto(m, nil, 3)
			T.eq(went, true, "drop " .. tier .. " accepted")
			T.eq(m.lockedTier, tier, "tier " .. tier)
			while m.state ~= "CARRYING" do
				m:step()
			end
		end
		T.eq(m.heights[3], 4, "column 3 full")
		local fp = m:fingerprint()
		local refusedBefore = m.recorder.groups.swing.refused
		local ok, went = dropInto(m, nil, 3)
		T.eq(ok, true, "the drop input is accepted")
		T.eq(went, false, "but the drop itself is refused")
		T.eq(m.state, "CARRYING", "stays hooked")
		T.eq(m.crane:state().L, Config.Rope.LLoaded, "still loaded")
		T.eq(m.heights[3], 4, "no fifth container")
		T.eq(m.ship.M, 0, "M unchanged")
		T.eq(m.recorder.groups.swing.refused, refusedBefore + 1, "one refused drop recorded")
		T.eq(m.placed, 4, "placed unchanged")
		-- off the grid is refused too
		m:input("steer", -14)
		while m.crane:state().x > -13.9 do
			m:step()
		end
		local _, went2 = m:input("drop")
		T.eq(went2, false, "off the grid: refused")
		T.eq(m.recorder.groups.swing.refused, refusedBefore + 2, "two refused")
		cover(m)
		return "5th drop in a full column and a drop over the quay both refused"
	end)

	T.case("AT5", "balance M values 2, 4, 6 in column 5; |M| >= 5 topples to exactly -18 deg and holds", "M = 2/4/6, TOPPLE, roll -18 deg", function()
		local m = newMachine()
		m:input("start")
		local Ms = {}
		for i = 1, 3 do
			local _, went = dropInto(m, nil, 5)
			T.eq(went, true, "drop " .. i)
			while m.state == "DROPPING" do
				m:step()
			end
			Ms[i] = m.ship.M
			if i < 3 then
				while m.state ~= "CARRYING" do
					m:step()
				end
			end
		end
		T.eq(Ms[1], 2, "M after 1")
		T.eq(Ms[2], 4, "M after 2")
		T.eq(Ms[3], 6, "M after 3")
		T.eq(m.state, "SETTLE", "landing settles first")
		while m.state == "SETTLE" do
			m:step()
		end
		T.eq(m.state, "TOPPLE", "|M| >= 5")
		stepN(m, ticks(Config.Ship.ToppleSeconds))
		T.near(m.ship:state().roll, -math.rad(18), 1e-9, "roll at 0.6 s")
		local panelAt = 0
		while m.state == "TOPPLE" do
			m:step()
			panelAt += 1
		end
		T.eq(m.state, "FAIL_PANEL", "then the fail panel")
		T.eq(panelAt, ticks(Config.Machine.ToppleToPanelSeconds) - ticks(Config.Ship.ToppleSeconds), "panel after 1.5 s in total")
		T.near(m.ship:state().roll, -math.rad(18), 1e-9, "roll holds")
		T.eq(m.recorder.groups.tutorial.topples, 1, "topple counted")
		T.eq(m.record.outcome, nil, "no outcome yet: the ship has not sailed")
		cover(m)
		return "M 2, 4, 6 -> TOPPLE -> roll -18 deg held -> FAIL_PANEL"
	end)

	T.case("AT5", "M = -6 (column 1) topples the other way: +18 deg", "roll +18 deg", function()
		local m = newMachine()
		m:input("start")
		for _ = 1, 3 do
			dropInto(m, nil, 1)
			while m.state == "DROPPING" do
				m:step()
			end
			while m.state == "SETTLE" or (m.state ~= "CARRYING" and m.state ~= "TOPPLE") do
				m:step()
			end
		end
		T.eq(m.state, "TOPPLE", "topple")
		stepN(m, ticks(0.6))
		T.near(m.ship:state().roll, math.rad(18), 1e-9, "roll")
		return "+18 deg"
	end)

	T.case("AT5", "the topple threshold is exactly |M| = 5 (columns 5, 5, 4: M = 2, 4, 5)", "TOPPLE at M = 5, not at M = 4", function()
		local m = newMachine()
		m:input("start")
		local seen = {}
		for _, col in { 5, 5, 4 } do
			dropInto(m, nil, col)
			while m.state ~= "CARRYING" and m.state ~= "TOPPLE" do
				m:step()
			end
			table.insert(seen, ("M=%d %s"):format(m.ship.M, m.state))
		end
		T.eq(seen[2], "M=4 CARRYING", "M = 4 only warns")
		T.eq(seen[3], "M=5 TOPPLE", "M = 5 topples")
		return table.concat(seen, ", ")
	end)

	T.case("unit", "Machine: the container is detached (L = 8.7) at DROP and attached (L = 11) at the end of the next hoist", "length switch", function()
		local m = newMachine()
		m:input("start")
		dropInto(m, nil, 3)
		T.eq(m.state, "DROPPING", "dropping")
		T.eq(m.crane:state().L, Config.Rope.LEmpty, "detached at DROP")
		while m.state ~= "GRABBING" do
			m:step()
		end
		T.eq(m.crane:state().L, Config.Rope.LEmpty, "still empty on the way to the quay")
		while m.state ~= "CARRYING" do
			m:step()
		end
		T.eq(m.crane:state().L, Config.Rope.LLoaded, "attached after the hoist")
		return "8.7 at DROP, 11 at the end of the hoist"
	end)

	T.case("AT6", "unsafe sail: all placed with |M| >= 3 -> UNSAFE (rocks twice) -> FAIL_PANEL, no outcome", "M = 3 with 4 placed", function()
		local m = newMachine()
		m:input("start")
		for _, col in Bot.UNSAFE4 do
			dropInto(m, nil, col)
			while m.state ~= "CARRYING" and m.state ~= "UNSAFE" and m.state ~= "SAIL" do
				m:step()
			end
		end
		T.eq(m.ship.M, 3, "M = 3")
		T.eq(m.placed, 4, "all placed")
		T.eq(m.state, "UNSAFE", "not SAIL")
		T.eq(m.record.outcome, nil, "no outcome")
		T.eq(m.ship:state().rocking, true, "ship rocks")
		stepN(m, ticks(Config.Machine.UnsafeToPanelSeconds))
		T.eq(m.state, "FAIL_PANEL", "then the fail panel")
		T.eq(m.recorder.groups.tutorial.unsafe, 1, "unsafe fail counted")
		T.eq(m.recorder.groups.tutorial.completed, 0, "not completed")
		cover(m)
		return "UNSAFE, rocking, FAIL_PANEL after 1.5 s"
	end)

	T.case("AT6", "|M| = 2 with all placed sails: outcome completed is written on entry to SAIL", "SAIL, completed", function()
		local m = newMachine()
		m:input("start")
		for _, col in { 5, 3, 3, 3 } do
			dropInto(m, nil, col)
			while m.state ~= "CARRYING" and m.state ~= "UNSAFE" and m.state ~= "SAIL" do
				m:step()
			end
		end
		T.eq(m.ship.M, 2, "M = 2")
		T.eq(m.state, "SAIL", "sails")
		T.eq(m.record.outcome, "completed", "outcome on entry")
		T.eq(m.recorder.groups.tutorial.completed, 1, "counted")
		stepN(m, ticks(Config.Machine.SailSeconds))
		T.eq(m.state, "TRANSITION", "tutorial: one ship, then the get-ready screen")
		T.eq(m.recorder.session.lastSegment, 0, "last segment")
		cover(m)
		return "SAIL -> SEGMENT_END -> TRANSITION"
	end)

	T.case("AT10", "Retry: empty ship, M = 0, same N, attempt + 1, trolley at -14 with v = 0 and theta = 0; no Next-ship icon", "reset state", function()
		local m = newMachine()
		m:input("start")
		for _ = 1, 3 do
			dropInto(m, nil, 5)
			while m.state ~= "CARRYING" and m.state ~= "FAIL_PANEL" do
				m:step()
			end
		end
		T.eq(m.state, "FAIL_PANEL", "failed")
		local snap = m:snapshot()
		T.eq(snap.retryVisible, true, "Retry icon")
		T.eq(snap.nextIconVisible, false, "no Next-ship icon")
		T.eq(m:input("next"), false, "Next is not accepted on the fail panel")
		T.eq(m:input("retry"), true, "Retry")
		T.eq(m.state, "GRABBING", "back to GRABBING")
		T.eq(m.ship.M, 0, "M = 0")
		T.eq(m.ship:state().roll, 0, "roll = 0")
		T.eq(m.placed, 0, "placed = 0")
		T.eq(table.concat(m.heights, ","), "0,0,0,0,0", "empty ship")
		T.eq(m.N, 4, "same N")
		T.eq(m.record.attempts, 2, "attempt 2")
		T.eq(#m.session.records, 1, "same ship record")
		local c = m.crane:state()
		T.eq(c.x, -14, "trolley at -14")
		T.eq(c.v, 0, "v = 0")
		T.eq(c.theta, 0, "theta = 0")
		T.eq(c.thetaDot, 0, "thetaDot = 0")
		T.eq(m:snapshot().nextIconVisible, false, "still no Next-ship icon")
		-- and the ship can then be completed normally
		while m.state ~= "CARRYING" do
			m:step()
		end
		for _, col in Bot.BALANCED do
			if m.placed >= 4 then
				break
			end
			dropInto(m, nil, col)
			while m.state ~= "CARRYING" and m.state ~= "SAIL" do
				m:step()
			end
		end
		T.eq(m.state, "SAIL", "completed after the retry")
		T.eq(m.record.outcome, "completed", "outcome")
		T.eq(m.record.writes, 1, "one write")
		cover(m)
		return "empty ship, attempt 2, then completed"
	end)

	----------------------------------------------------------------- AT1, AT9/18, AT29 through the Machine
	local function dropColumns(seed: number, ticksToRun: number)
		-- scripted input log: an LCG picks the next target column and when to drop
		local m = newMachine()
		local state = seed
		local function rnd(): number
			state = (state * 1103515245 + 12345) % 2147483648
			return state / 2147483648
		end
		m:input("start")
		local out = {}
		local nextEvent = 0
		for i = 1, ticksToRun do
			if i >= nextEvent then
				nextEvent = i + 20 + math.floor(rnd() * 60)
				if m.state == "CARRYING" then
					if rnd() < 0.6 then
						local ok, went = m:input("drop")
						table.insert(out, went and ("D%d.%d"):format(m.lockedCol, m.lockedTier) or "R")
					else
						m:input("steer", Config.Gantry.TravelMinX + rnd() * (Config.Gantry.TravelMaxX - Config.Gantry.TravelMinX))
					end
				end
				if m.state == "FAIL_PANEL" then
					m:input("retry")
				end
			end
			m:step()
		end
		return table.concat(out, " "), m
	end

	T.case("AT1", "the same scripted input log run twice through the Machine gives identical drop columns", "identical strings, >= 6 drops", function()
		local a, ma = dropColumns(12345, 9000)
		local b = dropColumns(12345, 9000)
		local c = dropColumns(777, 9000)
		T.eq(a, b, "two runs")
		T.truthy(select(2, a:gsub("D", "")) >= 6, "enough drops to mean something: " .. a)
		T.truthy(a ~= c, "a different log gives a different result")
		cover(ma)
		return a
	end)

	T.case("AT9/18", "targeting through the Machine in rigid mode: 3.2499 -> col 1, 3.25 -> col 2, 16.5 -> col 4, -3.26 refused; landed CFrame = live SlotCF within 0.01", "columns and landing", function()
		local m = newMachine()
		m:input("setup", "order", "rigidFirst")
		m:input("start")
		local bot = Bot.new(m, { plan = function(seg) return if seg == 0 then Bot.BALANCED else nil end, door = function() return "left" end })
		while not (m.session.segment == 1 and m.state == "CARRYING") do
			bot:act()
			m:step()
		end
		T.eq(m.mode, "rigid", "rigid segment")
		local function at(gx: number)
			m:input("steer", gx)
			local n = 0
			while math.abs(m.crane:state().x - gx) > 1e-9 and n < 3000 do
				m:step()
				n += 1
			end
			return m:input("drop")
		end
		local _, went = at(-3.26)
		T.eq(went, false, "gx -3.26 is off the grid")
		T.eq(m.state, "CARRYING", "still hooked")
		local worst = 0
		for _, case in { { 3.2499, 1 }, { 3.25, 2 }, { 16.5, 4 } } do
			local ok, went2 = at(case[1])
			T.eq(went2, true, "gx " .. case[1] .. " accepted")
			T.eq(m.lockedCol, case[2], "gx " .. case[1])
			while m.state == "DROPPING" do
				m:step()
				if m.state == "SETTLE" then
					local live = m.ship:slotCF(m.lockedCol, m.lockedTier).Position
					local d = (m.dropCF.Position - live).Magnitude
					worst = math.max(worst, d)
					T.truthy(d <= 0.01, "landed CFrame vs live SlotCF: " .. d)
				end
			end
			while m.state ~= "CARRYING" do
				m:step()
			end
		end
		cover(m)
		return ("cols 1, 2, 4 and one refusal; worst landing error %.2e studs (limit 0.01). gx 29.25 is unreachable: the trolley clamps at 28 (module level: M1)"):format(worst)
	end)

	T.case("AT29", "through the Machine: Swing and Rigid trolleys move identically; Rigid keeps theta = 0 and has 0 shifted drops; a swing control shows a shifted drop", "identical x per step", function()
		local function carryingIn(order)
			local m = newMachine()
			m:input("setup", "order", order)
			m:input("start")
			local bot = Bot.new(m, { plan = function(seg) return if seg == 0 then Bot.BALANCED else nil end, door = function() return "left" end })
			while not (m.session.segment == 1 and m.state == "CARRYING") do
				bot:act()
				m:step()
			end
			return m
		end
		local ms, mr = carryingIn("swingFirst"), carryingIn("rigidFirst")
		T.eq(ms.mode, "swing", "swing machine")
		T.eq(mr.mode, "rigid", "rigid machine")
		ms:input("steer", 22)
		mr:input("steer", 22)
		local maxDx, maxThetaSwing, maxThetaRigid = 0, 0, 0
		for _ = 1, 600 do
			ms:step()
			mr:step()
			maxDx = math.max(maxDx, math.abs(ms.crane:state().x - mr.crane:state().x))
			maxThetaSwing = math.max(maxThetaSwing, math.abs(ms.crane:state().theta))
			maxThetaRigid = math.max(maxThetaRigid, math.abs(mr.crane:state().theta))
		end
		T.eq(maxDx, 0, "trolley x differs between the two modes")
		T.eq(maxThetaRigid, 0, "rigid theta")
		T.truthy(maxThetaSwing > 0.1, "swing theta moved: " .. maxThetaSwing)
		-- shifted drops while the trolley moves
		local function dropWhileMoving(m, expectShifted)
			m:input("steer", 14)
			for _ = 1, 600 do
				local cf = m.crane:containerCFrame()
				local col = Ship.targetColumn(cf.Position.X - m.ship.origin.X, m.cfg)
				local tcol = Ship.targetColumn(m.crane:state().x - m.ship.origin.X, m.cfg)
				if col ~= nil and (not expectShifted or col ~= tcol) and m.heights[col] < 4 and math.abs(m.crane:state().v) > 1 then
					m:input("drop")
					break
				end
				m:step()
			end
			while m.state ~= "SETTLE" and m.state ~= "CARRYING" do
				m:step()
			end
		end
		local mr2 = carryingIn("rigidFirst")
		dropWhileMoving(mr2, false)
		T.eq(mr2.state, "SETTLE", "rigid drop landed")
		T.eq(mr2.recorder.groups.rigid.shifted, 0, "rigid: shifted drops")
		T.eq(mr2.recorder.groups.rigid.drops, 1, "rigid drops")
		local ms2 = carryingIn("swingFirst")
		ms2:input("steer", 28)
		for _ = 1, 20 do
			ms2:step() -- let the swing build first
		end
		dropWhileMoving(ms2, true)
		T.eq(ms2.recorder.groups.swing.shifted, 1, "swing control: a drop with container column != trolley column is counted shifted")
		cover(ms)
		return ("trolley x identical over 600 steps; theta swing %.3f / rigid 0; rigid shifted 0, swing control shifted 1"):format(maxThetaSwing)
	end)

	----------------------------------------------------------------- AT30
	T.case("AT30", "static search: none of the banned services and no Remote* in src/", "0 hits", function()
		local banned = { "DataStoreService", "AnalyticsService", "MarketplaceService", "HttpService", "TeleportService", "MessagingService", "Remote" }
		local function scan(text: string): { string }
			local hits = {}
			for _, w in banned do
				if text:find(w, 1, true) then
					table.insert(hits, w)
				end
			end
			return hits
		end
		-- the scanner must catch each banned word (self-test)
		for _, w in banned do
			T.eq(#scan("local x = game:GetService('" .. w .. "')"), 1, "scanner misses " .. w)
		end
		local files = 0
		local function walk(dir: string)
			for _, name in fs.readDir(dir) do
				local path = dir .. "/" .. name
				if fs.isDir(path) then
					walk(path)
				else
					files += 1
					local hits = scan(fs.readFile(path))
					T.eq(#hits, 0, path .. " contains " .. table.concat(hits, ","))
				end
			end
		end
		walk("src")
		T.truthy(files >= 8, "scanned too few files: " .. files)
		return ("%d files scanned, 0 hits (scanner self-tested on all %d words)"):format(files, #banned)
	end)
	----------------------------------------------------------------- AT33: input walker
	local OBSERVABLE = {
		{ "MOD_SETUP", 0, false }, { "NEW_SHIP", 0, false }, { "GRABBING", 0, false }, { "CARRYING", 0, false },
		{ "DROPPING", 0, false }, { "SETTLE", 0, false }, { "TOPPLE", 0, false }, { "UNSAFE", 0, false },
		{ "FAIL_PANEL", 0, false }, { "SAIL", 0, false }, { "AWAIT_NEXT", 1, true }, { "CHOICE", 3, false },
		{ "QUESTIONNAIRE", 1, false }, { "TRANSITION", 0, false }, { "FINAL_QUESTION", 3, false }, { "SESSION_END", 3, false },
	}
	local INPUTS = {
		{ "steer", 5 }, { "drop" }, { "retry" }, { "next" }, { "door", "left" }, { "face", 1, 3 },
		{ "final", "left" }, { "setup", "code", 3 }, { "start" }, { "summary" },
	}
	-- the next state when the one permitted input is applied (nil = state unchanged)
	local EXPECT_NEXT = {
		MOD_SETUP = { "start", "NEW_SHIP" }, FAIL_PANEL = { "retry", "GRABBING" }, AWAIT_NEXT = { "next", "NEW_SHIP" },
		CHOICE = { "door", "NEW_SHIP" }, FINAL_QUESTION = { "final", "SESSION_END" },
	}

	T.case("AT33", "walker: every input in every observable state; only the §6-permitted pairs change anything", "16 states x 10 inputs", function()
		local checked, accepted, rejected = 0, 0, 0
		for _, g in OBSERVABLE do
			local goal, minSeg, complete = g[1], g[2], g[3]
			local m = replay(goal, minSeg, complete)
			T.eq(m.state, goal, "replay reached the state")
			for _, inp in INPUTS do
				local kind = inp[1]
				local allowed = Machine.Allowed[kind]
				local permitted = allowed ~= nil and allowed[goal] == true
				if not permitted then
					local before = m:fingerprint()
					local r = m:input(kind, inp[2], inp[3])
					T.eq(r, false, ("%s in %s must be ignored"):format(kind, goal))
					T.eq(m:fingerprint(), before, ("%s in %s changed something"):format(kind, goal))
					T.eq(m.state, goal, ("%s in %s changed the state"):format(kind, goal))
					rejected += 1
				end
				checked += 1
			end
			-- summary: only in TRANSITION, QUESTIONNAIRE, FINAL_QUESTION, SESSION_END
			if Machine.Allowed.summary[goal] then
				T.eq(m:input("summary"), true, "summary in " .. goal)
				T.eq(m.summaryOpen, true, "panel open")
				T.eq(m.state, goal, "summary does not change the state")
				accepted += 1
			end
			-- the one permitted state-changing input
			local e = EXPECT_NEXT[goal]
			if e then
				local ok = m:input(e[1], goal == "QUESTIONNAIRE" and 1 or (e[1] == "door" and "left" or (e[1] == "final" and "left" or nil)), nil)
				T.eq(ok, true, ("%s in %s must be accepted"):format(e[1], goal))
				T.eq(m.state, e[2], ("%s in %s -> %s"):format(e[1], goal, e[2]))
				accepted += 1
			elseif goal == "CARRYING" then
				local ok = m:input("steer", 5)
				T.eq(ok, true, "steer in CARRYING")
				T.eq(m.crane.target, 5, "steer sets the target")
				local ok2, went = m:input("drop")
				T.eq(ok2, true, "drop is accepted input")
				T.eq(went, false, "the container is over the quay at x = -14 or in transit: not over the grid")
				accepted += 2
			elseif goal == "QUESTIONNAIRE" then
				for q = 1, 3 do
					T.eq(m:input("face", q, 3), true, "face " .. q)
				end
				T.eq(m.state, "TRANSITION", "all three answered -> TRANSITION")
				accepted += 3
			end
			cover(m)
		end
		return ("%d (state, input) pairs: %d rejected without any change, %d accepted"):format(checked, rejected, accepted)
	end)

	T.case("AT33", "walker: invalid arguments of permitted inputs are ignored", "no change", function()
		local m = replay("QUESTIONNAIRE", 1, false)
		local before = m:fingerprint()
		T.eq(m:input("face", 4, 3), false, "question 4")
		T.eq(m:input("face", 1, 6), false, "rating 6")
		T.eq(m:input("face", 1, 2.5), false, "rating 2.5")
		T.eq(m:input("face", 0, 3), false, "question 0")
		T.eq(m:fingerprint(), before, "nothing changed")
		local c = replay("CHOICE", 3, false)
		local b2 = c:fingerprint()
		T.eq(c:input("door", "up"), false, "bad door")
		T.eq(c:fingerprint(), b2, "nothing changed")
		return "ok"
	end)

	----------------------------------------------------------------- AT34: cutoff, moderator end, app close in every state
	local PLAY = { NEW_SHIP = true, GRABBING = true, CARRYING = true, DROPPING = true, SETTLE = true, TOPPLE = true, UNSAFE = true, FAIL_PANEL = true, SAIL = true, AWAIT_NEXT = true, CHOICE = true }
	local function checkOutcomes(m, what: string)
		local nRecords, nOutcomes = #m.session.records, 0
		for _, r in m.session.records do
			T.truthy(r.outcome ~= nil, ("%s: record %d has no outcome"):format(what, r.id))
			T.eq(r.writes, 1, ("%s: record %d writes"):format(what, r.id))
			nOutcomes += 1
		end
		local g = m.recorder.groups
		local counted = 0
		for _, name in Recorder.Groups do
			counted += g[name].completed + g[name].abandoned
		end
		T.eq(counted, nRecords, what .. ": recorder counts one outcome per ship")
		return nRecords
	end

	T.case("AT34", "moderator end and app close injected in every state: exactly one outcome per ship, completed ships unchanged, no second write", "16 states x 2 injections, tutorial and condition ships", function()
		local runs, ships = 0, 0
		for _, g in OBSERVABLE do
			for _, how in { "moderatorEnd", "appClose" } do
				for variant = 1, (if g[1] == "MOD_SETUP" then 1 else 2) do
					local minSeg = if variant == 1 then g[2] else math.max(g[2], 1)
					local m = replay(g[1], minSeg, g[3] or variant == 2)
					local before = {}
					for _, r in m.session.records do
						before[r.id] = { outcome = r.outcome, reason = r.reason }
					end
					if how == "moderatorEnd" then
						T.eq(m:input("endSession"), g[1] ~= "SESSION_END", "endSession accepted in " .. g[1])
					else
						m:appClose()
					end
					T.eq(m.state, "SESSION_END", ("%s in %s: session ends"):format(how, g[1]))
					for _, r in m.session.records do
						local b = before[r.id]
						if b and b.outcome ~= nil then
							T.eq(r.outcome, b.outcome, ("%s in %s: a finished ship changed"):format(how, g[1]))
							T.eq(r.reason, b.reason, "reason changed")
						end
					end
					-- a second moderator end or close is a no-op
					local fp = m:fingerprint()
					m:input("endSession")
					m:appClose()
					T.eq(m:fingerprint(), fp, "second end changed something")
					ships += checkOutcomes(m, how .. " in " .. g[1])
					if g[1] ~= "SESSION_END" and how == "moderatorEnd" and m.record and before[m.record.id] and before[m.record.id].outcome == nil then
						T.eq(m.record.reason, "moderatorEnd", "the open ship gets moderatorEnd")
					end
					T.eq(m.recorder.session.endReason, if g[1] == "SESSION_END" then "completed" else how, "end reason")
					cover(m)
					runs += 1
				end
			end
		end
		return ("%d injections, %d ship records checked: one outcome and one write each"):format(runs, ships)
	end)

	T.case("AT34", "cutoff injected in every play state (tutorial and condition): the open ship is abandoned/cutoff, completed ships stay completed, no second write", "11 play states", function()
		local runs = 0
		for _, g in OBSERVABLE do
			if PLAY[g[1]] then
				for variant = 1, 2 do
					local minSeg = if variant == 1 then g[2] else math.max(g[2], 1)
					local m = replay(g[1], minSeg, g[3] or variant == 2)
					T.eq(m.session.running, true, "play clock runs in " .. g[1])
					local open = m.record
					local openBefore = open and open.outcome
					local before = {}
					for _, r in m.session.records do
						before[r.id] = r.outcome
					end
					m.session.clockTicks = m.session:cutoffTicks() - 1 -- mocked clock: one step before the cutoff
					m:step()
					T.truthy(m.state ~= g[1] or g[1] == "SESSION_END", "cutoff must leave " .. g[1])
					T.eq(m.session.running, false, "clock stopped after the cutoff")
					for _, r in m.session.records do
						T.eq(r.writes <= 1, true, "second write in " .. g[1])
						if before[r.id] ~= nil then
							T.eq(r.outcome, before[r.id], ("cutoff in %s changed a finished ship"):format(g[1]))
						end
					end
					if open and openBefore == nil then
						T.eq(open.outcome, "abandoned", "open ship in " .. g[1])
						T.eq(open.reason, "cutoff", "reason")
					end
					checkOutcomes(m, "cutoff in " .. g[1])
					cover(m)
					runs += 1
				end
			end
		end
		return ("%d cutoffs; the 5 states with the play clock stopped (TRANSITION, QUESTIONNAIRE, FINAL_QUESTION, SESSION_END, MOD_SETUP) have no cutoff and are covered by the first case"):format(runs)
	end)

	----------------------------------------------------------------- AT39: clocks
	T.case("AT39", "the tutorial abandons at exactly 2:00 (not at 1:59.98), a condition ship at exactly 6:00 (5:00 + 1:00 grace)", "step-exact cutoffs", function()
		local m = newMachine()
		m:input("start")
		for i = 1, 7199 do
			m:step()
		end
		T.eq(m.record.outcome, nil, "at 7199 steps")
		T.eq(m.session.running, true, "clock running")
		m:step()
		T.eq(m.record.outcome, "abandoned", "at 7200 steps")
		T.eq(m.record.reason, "cutoff", "reason")
		T.eq(m.state, "TRANSITION", "tutorial -> get ready")
		T.eq(m.session.totalTicks, 7200, "total time 2:00")
		stepN(m, ticks(20))
		T.eq(m.state, "NEW_SHIP", "transition lasts 20 s, then condition 1")
		T.eq(m.session.segment, 1, "segment")
		T.eq(m.session.clockTicks, 0, "play clock restarts")
		local rec = m.record
		stepN(m, 21599)
		T.eq(rec.outcome, nil, "at 21599 steps (5:59.98)")
		m:step()
		T.eq(rec.outcome, "abandoned", "at 21600 steps (6:00)")
		T.eq(m.state, "QUESTIONNAIRE", "then the questionnaire")
		cover(m)
		return "tutorial cutoff at step 7200, condition cutoff at step 21600"
	end)

	T.case("AT39", "no NEW_SHIP at or after the limit from any path (AWAIT_NEXT, CHOICE, door pick); one step before the limit it is allowed", "guard on every path", function()
		-- AWAIT_NEXT in condition 1: Next at limit -> SEGMENT_END; at limit - 1 -> NEW_SHIP
		for _, offset in { 1, 0 } do
			local m = replay("AWAIT_NEXT", 1, true)
			local limit = m.session:limitTicks()
			m.session.clockTicks = limit - offset
			local records = #m.session.records
			T.eq(m:input("next"), true, "next accepted")
			if offset == 1 then
				T.eq(m.state, "NEW_SHIP", "one step before the limit a ship may start")
				T.eq(#m.session.records, records + 1, "ship created")
			else
				T.eq(m.state, "QUESTIONNAIRE", "at the limit: SEGMENT_END -> QUESTIONNAIRE")
				T.eq(#m.session.records, records, "no ship created")
			end
			cover(m)
		end
		-- free choice: CHOICE entered at/after the limit, and a door picked at/after the limit
		for _, case in { { "next", 1 }, { "next", 0 }, { "door", 1 }, { "door", 0 } } do
			local m = replay("CHOICE", 3, false)
			local limit = m.session:limitTicks()
			if case[1] == "next" then
				-- a ship in seg 3 first, then AWAIT_NEXT at the limit
				m:input("door", "left")
				local bot = Bot.new(m, { plan = function() return Bot.BALANCED end, door = function() return "left" end })
				while m.state ~= "AWAIT_NEXT" do
					bot:act()
					m:step()
				end
				m.session.clockTicks = limit - case[2]
				local records = #m.session.records
				m:input("next")
				if case[2] == 1 then
					T.eq(m.state, "CHOICE", "next -> CHOICE one step before the limit")
				else
					T.eq(m.state, "FINAL_QUESTION", "at the limit the CHOICE guard sends the segment to its end")
					T.eq(#m.session.records, records, "no ship created")
				end
			else
				m.session.clockTicks = limit - case[2]
				local records = #m.session.records
				m:input("door", "right")
				if case[2] == 1 then
					T.eq(m.state, "NEW_SHIP", "door one step before the limit")
					T.eq(#m.session.records, records + 1, "ship created")
				else
					T.eq(m.state, "FINAL_QUESTION", "door at the limit: no ship")
					T.eq(#m.session.records, records, "no ship created")
				end
			end
			cover(m)
		end
		return "AWAIT_NEXT, CHOICE and door pick each checked at limit - 1 and at the limit"
	end)

	T.case("AT39", "free choice: door-screen time counts toward the 4:00; cutoff at 5:00", "door seconds and cutoff", function()
		local m = replay("CHOICE", 3, false)
		stepN(m, ticks(100))
		T.eq(m.session.clockTicks, ticks(100), "the clock runs on the door screen")
		T.near(m.recorder:summary().free.doorSeconds, 100, 1e-9, "door-screen seconds")
		m:input("door", "left")
		T.eq(m.state, "NEW_SHIP", "pick at 1:40")
		stepN(m, ticks(139.99))
		m.session.clockTicks = ticks(240) - 1
		m:step()
		T.eq(m.session.clockTicks, ticks(240), "limit reached with a ship in progress")
		T.truthy(m.record.outcome == nil, "the ship may finish during the grace")
		m.session.clockTicks = m.session:cutoffTicks() - 1
		m:step()
		T.eq(m.record.outcome, "abandoned", "cutoff at 5:00")
		T.eq(m.state, "FINAL_QUESTION", "then the final question")
		return "ok"
	end)

	T.case("AT39", "whole session <= 22:00: a tester who does nothing takes exactly the hard maximum", "total = 1320 s", function()
		local m = newMachine()
		m:input("start")
		local n = 0
		while m.state ~= "SESSION_END" and n < 100000 do
			m:step()
			n += 1
		end
		T.eq(m.state, "SESSION_END", "ends by itself")
		T.truthy(m.session.totalTicks <= ticks(Config.Session.HardMaxSeconds), "over 22:00: " .. m.session.totalTicks)
		T.eq(m.session.totalTicks, ticks(1320), "the idle worst case is exactly 22:00")
		T.eq(m.recorder.session.endReason, "completed", "end reason")
		for _, r in m.session.records do
			T.eq(r.outcome, "abandoned", "idle ships are abandoned")
		end
		checkOutcomes(m, "idle session")
		cover(m)
		return ("%d steps = %.1f s; %d ships all abandoned"):format(m.session.totalTicks, m.session.totalTicks * DT, #m.session.records)
	end)
	T.case("AT38", "Recorder: first-8 / last-8 boundaries, the 16-drop rule, and the tutorial staying out of the sequence", "exact counts at the boundaries", function()
		local function feed(seq: string)
			local r = Recorder.new(Config)
			r:onDrop("tutorial", true) -- never part of the Swing sequence
			r:onDrop("rigid", true)
			for i = 1, #seq do
				r:onDrop("swing", seq:sub(i, i) == "x")
			end
			return r:summary()
		end
		local s15 = feed(string.rep(".", 15))
		T.eq(s15.first8Shifted, nil, "15 drops: no first-8")
		T.eq(s15.last8Shifted, nil, "15 drops: no last-8")
		local s16 = feed(".......x" .. "x.......") -- 16 drops: first 8 = chars 1-8, last 8 = chars 9-16
		T.eq(s16.first8Shifted, 1, "16 drops: char 8 is in the first 8")
		T.eq(s16.last8Shifted, 1, "16 drops: char 9 is in the last 8")
		-- 20 drops: x at 1, 8, 9, 12, 13, 20. First 8 = 1..8, last 8 = 13..20; 9 and 12 are in neither.
		local seq = {}
		for i = 1, 20 do
			seq[i] = "."
		end
		for _, i in { 1, 8, 9, 12, 13, 20 } do
			seq[i] = "x"
		end
		local s20 = feed(table.concat(seq))
		T.eq(s20.swingSeq, table.concat(seq), "the sequence has only Swing drops, in order")
		T.eq(s20.first8Shifted, 2, "first 8: chars 1 and 8")
		T.eq(s20.last8Shifted, 2, "last 8: chars 13 and 20")
		T.eq(s20.groups.swing.drops, 20, "drops")
		T.eq(s20.groups.swing.shifted, 6, "shifted")
		T.eq(s20.groups.tutorial.shifted, 1, "the tutorial drop is counted in its own group")
		return "15: none; 16: 1/1; 20: 2/2"
	end)

	----------------------------------------------------------------- AT38: scripted full session vs an independent event log
	T.case("AT38", "scripted full session: every summary field equals a count from an independent event log (incl. first-8 / last-8, ratings, frame statistics)", "all fields equal", function()
		local m = newMachine()
		local ORDER, SIDE = "rigidFirst", "right" -- condition 1 = Rigid, condition 2 = Swing; the Swing door is on the right
		local answersBy = { [1] = { [1] = 5, [2] = 3 }, [2] = { [1] = 4, [2] = 2, [3] = 1 } }
		local FINAL = "right" -- = Swing
		local function modeOfDoor(n: number): string -- door(n): odd = left, even = right
			local side = if n % 2 == 1 then "left" else "right"
			return if side == SIDE then "swing" else "rigid"
		end
		-- the independent log ("W"): built only from what the script does and what the test observes
		local W = {
			g = {},
			seq = {},
			door = { swing = 0, rigid = 0 },
			doorTicks = 0,
			freeTicks = { swing = 0, rigid = 0 },
			total = 0,
			freeMode = nil,
			final = nil,
			ratings = {},
		}
		for _, name in { "tutorial", "swing", "rigid" } do
			W.g[name] = { completed = 0, abandoned = 0, drops = 0, refused = 0, shifted = 0, topples = 0, unsafe = 0, ticks = 0 }
		end
		local function wGroup(): string?
			local seg = m.session.segment
			if seg == nil then
				return nil
			elseif seg == 0 then
				return "tutorial"
			elseif seg == 3 then
				return W.freeMode
			end
			return if seg == 1 then "rigid" else "swing" -- order = rigidFirst
		end
		local function plan(seg, shipNo, attempt)
			if seg == 0 then
				return if attempt == 1 then Bot.UNSAFE4 else Bot.BALANCED
			elseif seg == 1 then
				if shipNo == 1 and attempt == 1 then
					return Bot.TOPPLE
				elseif shipNo == 2 then
					return { 0, 2, 4, 3, 3, 2, 4, 3, 3 } -- one refused drop (aimed over the quay), then a balanced ship
				elseif shipNo >= 5 then
					return nil -- the tester stops playing: the cutoff abandons this ship
				end
				return Bot.BALANCED
			elseif seg == 2 then
				if shipNo >= 4 then
					return nil
				end
				return if shipNo == 1 and attempt == 1 then Bot.UNSAFE8 else Bot.BALANCED
			end
			return Bot.BALANCED
		end
		local bot
		bot = Bot.new(m, {
			setup = { code = 7, order = ORDER, side = SIDE },
			plan = plan,
			trolleyAim = function(seg, shipNo, idx)
				return (seg == 2 or seg == 3) and idx % 4 == 0 -- some swing drops are made with the trolley over the column
			end,
			door = function(n)
				return if n % 2 == 1 then "left" else "right"
			end,
			answers = function(seg)
				return answersBy[seg] or {}
			end,
			final = FINAL,
			hook = function(ev, d)
				if ev ~= "drop" then
					return
				end
				local grp = wGroup()
				if d.accepted then
					W.g[grp].drops += 1
					local shifted = d.col ~= d.trolleyCol
					if shifted then
						W.g[grp].shifted += 1
					end
					if grp == "swing" then
						table.insert(W.seq, if shifted then "x" else ".")
					end
				elseif d.refused then
					W.g[grp].refused += 1
				end
			end,
		})
		-- independent frame log
		local frames = { all = {}, play = {} }
		local mem = { all = 0, play = 0 }
		local load, spanTick, focused = 0, nil, true
		local susp, losses = 0, 0
		local lcg = 99
		local function rnd()
			lcg = (lcg * 1103515245 + 12345) % 2147483648
			return lcg / 2147483648
		end
		local SHIP_STATES = { NEW_SHIP = true, GRABBING = true, CARRYING = true, DROPPING = true, SETTLE = true, TOPPLE = true, UNSAFE = true, FAIL_PANEL = true }
		local PLAYSET = { NEW_SHIP = true, GRABBING = true, CARRYING = true, DROPPING = true, SETTLE = true, TOPPLE = true, UNSAFE = true, FAIL_PANEL = true, SAIL = true, AWAIT_NEXT = true, CHOICE = true }
		local tick = 0
		while m.state ~= "SESSION_END" and tick < 200000 do
			tick += 1
			local s0 = m.state
			bot:act()
			local s1 = m.state
			if s0 == "CHOICE" and s1 == "NEW_SHIP" then
				W.freeMode = modeOfDoor(bot.choiceNo)
				W.door[W.freeMode] += 1
			end
			if s0 == "FINAL_QUESTION" and s1 == "SESSION_END" then
				W.final = if FINAL == SIDE then "swing" else "rigid"
			end
			local grp = wGroup()
			local playing = PLAYSET[s1] == true
			local isPlayFrame = playing
			if s1 ~= "MOD_SETUP" and s1 ~= "SESSION_END" then
				W.total += 1
			end
			if playing then
				if s1 == "CHOICE" then
					W.doorTicks += 1
				elseif grp then
					W.g[grp].ticks += 1
					if m.session.segment == 3 then
						W.freeTicks[grp] += 1
					end
				end
			end
			m:step()
			local s2 = m.state
			if s2 == "SAIL" and s1 ~= "SAIL" then
				W.g[grp].completed += 1
			elseif s2 == "TOPPLE" and s1 ~= "TOPPLE" then
				W.g[grp].topples += 1
			elseif s2 == "UNSAFE" and s1 ~= "UNSAFE" then
				W.g[grp].unsafe += 1
			end
			if SHIP_STATES[s1] and (s2 == "TRANSITION" or s2 == "QUESTIONNAIRE" or s2 == "FINAL_QUESTION") then
				W.g[grp].abandoned += 1 -- the cutoff abandoned the open ship
			end
			if s1 == "QUESTIONNAIRE" and m.session.segment ~= nil and answersBy[m.session.segment] then
				W.ratings[m.session.segment] = { mode = if m.session.segment == 1 then "rigid" else "swing", values = answersBy[m.session.segment] }
			end
			-- frames: 1/60 s, with occasional slow frames; focus lost once
			local dt = DT
			if tick % 97 == 0 then
				dt = 0.05
			end
			if tick % 1013 == 0 then
				dt = 0.3
			end
			if tick == 30000 then
				m.recorder:focusLost(1000)
				focused = false
				losses += 1
			end
			if not focused and tick >= 30120 then
				m.recorder:focusGained(1007.5)
				focused = true
				spanTick = tick
				susp += 7.5
			end
			m.recorder:frame(dt, m:isPlay())
			if focused and tick ~= spanTick then -- the frame that spans the suspension is excluded
				load += dt
				if load > 10 then
					local ms = dt * 1000
					table.insert(frames.all, ms)
					if m:isPlay() then
						table.insert(frames.play, ms)
					end
				end
			end
			if tick % 600 == 0 then
				local mb = 200 + (tick % 1000) / 10
				m.recorder:memory(mb, m:isPlay())
				if load > 10 then
					mem.all = math.max(mem.all, mb)
					if m:isPlay() then
						mem.play = math.max(mem.play, mb)
					end
				end
			end
		end
		T.eq(m.state, "SESSION_END", "the script ended the session")
		local sum = m.recorder:summary()
		-- session block
		T.eq(sum.session.code, 7, "tester code")
		T.eq(sum.session.order, ORDER, "order")
		T.eq(sum.session.side, SIDE, "swing door side")
		T.eq(sum.session.endReason, "completed", "end reason")
		T.eq(sum.session.lastSegment, 3, "last segment")
		T.near(sum.session.totalSeconds, W.total * DT, 1e-9, "total time")
		T.eq(sum.session.focusLosses, losses, "focus losses")
		T.near(sum.session.suspendedSeconds, susp, 1e-9, "suspended seconds")
		-- per mode
		for _, name in { "tutorial", "swing", "rigid" } do
			local a, b = sum.groups[name], W.g[name]
			for _, k in { "completed", "abandoned", "drops", "refused", "shifted", "topples", "unsafe" } do
				T.eq(a[k], b[k], ("%s.%s"):format(name, k))
			end
			T.near(a.seconds, b.ticks * DT, 1e-9, name .. ".seconds")
		end
		-- the script produced every kind of event, so the comparison means something
		local function dump()
			local parts = {}
			for _, name in { "tutorial", "rigid", "swing" } do
				local g = W.g[name]
				table.insert(parts, ("%s: done %d ab %d drops %d ref %d sh %d top %d uns %d"):format(name, g.completed, g.abandoned, g.drops, g.refused, g.shifted, g.topples, g.unsafe))
			end
			return table.concat(parts, " | ")
		end
		T.truthy(W.g.tutorial.unsafe == 1 and W.g.rigid.topples == 1 and W.g.swing.unsafe + W.g.swing.topples >= 1, "script covers unsafe, topple and a swing fail: " .. dump())
		T.truthy(W.g.rigid.refused >= 1, "script covers a refused drop")
		T.truthy(#W.seq >= 16, "script has >= 16 swing drops: " .. #W.seq)
		T.truthy(W.g.rigid.completed >= 1 and W.g.swing.completed >= 1 and W.g.tutorial.completed == 1, "completed ships: " .. dump())
		T.truthy(W.g.rigid.abandoned + W.g.swing.abandoned >= 2, "cutoff abandons")
		-- swing sequence and first-8 / last-8
		T.eq(sum.swingSeq, table.concat(W.seq), "swing drop sequence")
		local n = #W.seq
		local f8, l8 = 0, 0
		for i = 1, 8 do
			if W.seq[i] == "x" then
				f8 += 1
			end
			if W.seq[n - 8 + i] == "x" then
				l8 += 1
			end
		end
		T.truthy(f8 > 0 and l8 > 0 and f8 < 8 and l8 < 8, ("script gives a non-trivial first-8 / last-8 (%d, %d)"):format(f8, l8))
		T.eq(sum.first8Shifted, f8, "first 8 shifted")
		T.eq(sum.last8Shifted, l8, "last 8 shifted")
		-- free choice
		T.eq(sum.free.doorPicks.swing, W.door.swing, "door picks swing")
		T.eq(sum.free.doorPicks.rigid, W.door.rigid, "door picks rigid")
		T.near(sum.free.seconds.swing, W.freeTicks.swing * DT, 1e-9, "free seconds swing")
		T.near(sum.free.seconds.rigid, W.freeTicks.rigid * DT, 1e-9, "free seconds rigid")
		T.near(sum.free.doorSeconds, W.doorTicks * DT, 1e-9, "door-screen seconds")
		-- ratings and the final pick
		for seg = 1, 2 do
			local r, w = sum.ratings[seg], W.ratings[seg]
			T.eq(r.mode, w.mode, "rating mode " .. seg)
			T.eq(r.fun, w.values[1], "fun " .. seg)
			T.eq(r.easy, w.values[2], "easy " .. seg)
			T.eq(r.more, w.values[3], "want more " .. seg)
		end
		T.eq(sum.ratings[1].more, nil, "unanswered question is missing")
		T.eq(sum.finalPick, W.final, "final pick")
		-- frame statistics from the independent frame list
		local function independent(list)
			local out = { frames = #list }
			if #list == 0 then
				return out
			end
			local sorted = table.clone(list)
			table.sort(sorted)
			local total = 0
			for _, v in list do
				total += v
			end
			out.avg = #list / (total / 1000)
			local k = math.ceil(#list * 0.01 - 1e-9)
			local slow = 0
			for i = #list - k + 1, #list do
				slow += sorted[i]
			end
			out.low = 1000 / (slow / k)
			out.p50 = sorted[math.ceil(#list * 0.5 - 1e-9)]
			out.p95 = sorted[math.ceil(#list * 0.95 - 1e-9)]
			out.p99 = sorted[math.ceil(#list * 0.99 - 1e-9)]
			return out
		end
		for _, grpName in { "all", "play" } do
			local a, b = sum.performance[grpName], independent(frames[grpName])
			T.eq(a.frames, b.frames, grpName .. " frames")
			T.near(a.avgFps, b.avg, 1e-6, grpName .. " avg FPS")
			T.near(a.lowFps, b.low, 1e-6, grpName .. " 1%-low")
			T.near(a.p50, b.p50, 1e-9, grpName .. " p50")
			T.near(a.p95, b.p95, 1e-9, grpName .. " p95")
			T.near(a.p99, b.p99, 1e-9, grpName .. " p99")
			T.eq(a.memMax, mem[grpName], grpName .. " memory")
			local binSum = 0
			for _, c in a.bins do
				binSum += c
			end
			T.eq(binSum, a.frames, grpName .. " bins hold every frame")
		end
		T.truthy(sum.performance.play.frames < sum.performance.all.frames, "the play group is a subset")
		-- the panel text carries the same numbers
		local text = table.concat(m.recorder:render(), "\n")
		T.truthy(text:find(sum.swingSeq, 1, true) ~= nil, "panel shows the drop sequence")
		T.truthy(text:find("Tester 7", 1, true) ~= nil, "panel shows the tester code")
		cover(m)
		return ("%d steps (%.1f s); swing drops %d (first 8 shifted %d, last 8 %d); frames all %d / play %d"):format(
			tick,
			tick * DT,
			n,
			f8,
			l8,
			sum.performance.all.frames,
			sum.performance.play.frames
		)
	end)

	----------------------------------------------------------------- AT33 coverage: every §7/§8 transition was reached
	T.case("AT33", "every §7/§8 transition was reached by the tests above", "all expected edges seen", function()
		local expected = {
			"MOD_SETUP>NEW_SHIP", "NEW_SHIP>GRABBING", "NEW_SHIP>SEGMENT_END", "GRABBING>CARRYING", "CARRYING>DROPPING",
			"DROPPING>SETTLE", "SETTLE>TOPPLE", "SETTLE>DEPART_CHECK", "SETTLE>GRABBING", "DEPART_CHECK>UNSAFE",
			"DEPART_CHECK>SAIL", "TOPPLE>FAIL_PANEL", "UNSAFE>FAIL_PANEL", "FAIL_PANEL>RESET", "RESET>GRABBING",
			"SAIL>AWAIT_NEXT", "SAIL>SEGMENT_END", "AWAIT_NEXT>NEW_SHIP", "AWAIT_NEXT>CHOICE", "CHOICE>NEW_SHIP",
			"CHOICE>SEGMENT_END", "SEGMENT_END>TRANSITION", "SEGMENT_END>QUESTIONNAIRE", "SEGMENT_END>FINAL_QUESTION",
			"QUESTIONNAIRE>TRANSITION", "TRANSITION>NEW_SHIP", "TRANSITION>CHOICE", "FINAL_QUESTION>SESSION_END",
			-- cutoff from every play state, and moderator end / app close from every state
			"GRABBING>SEGMENT_END", "CARRYING>SEGMENT_END", "DROPPING>SEGMENT_END", "SETTLE>SEGMENT_END", "TOPPLE>SEGMENT_END",
			"UNSAFE>SEGMENT_END", "FAIL_PANEL>SEGMENT_END", "AWAIT_NEXT>SEGMENT_END",
		}
		-- DEPART_CHECK, RESET and SEGMENT_END take no time: nothing can be injected "in" them
		local INSTANT = { DEPART_CHECK = true, RESET = true, SEGMENT_END = true }
		for _, st in Machine.States do
			if st ~= "SESSION_END" and not INSTANT[st] then
				table.insert(expected, st .. ">SESSION_END")
			end
		end
		local missing = {}
		for _, e in expected do
			if not COVER[e] then
				table.insert(missing, e)
			end
		end
		T.eq(#missing, 0, "never reached: " .. table.concat(missing, ", "))
		return ("%d transitions, all reached"):format(#expected)
	end)

end
